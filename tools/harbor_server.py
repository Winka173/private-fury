"""Private companion service. Bind to loopback. Put HTTPS in front for remote clients."""
import argparse
import base64
import hashlib
import json
import re
import secrets
import sqlite3
import time
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path

MAX_BODY = 3_000_000

class RequestError(Exception):
    def __init__(self, status, message):
        self.status = status
        super().__init__(message)

def label(raw):
    name = " ".join(str(raw).split())
    if not 2 <= len(name) <= 22 or not all(c.isalnum() or c in " _-." for c in name):
        raise RequestError(400, "Dùng 2–22 chữ, số, khoảng trắng hoặc _ - .")
    return name

def digest(key):
    return hashlib.sha256(key.encode()).digest()

def initialize(path):
    db = sqlite3.connect(path)
    db.executescript("""
        PRAGMA journal_mode=WAL;
        CREATE TABLE IF NOT EXISTS captains(
          id INTEGER PRIMARY KEY, name TEXT NOT NULL, guild INTEGER,
          revision INTEGER DEFAULT 0, data TEXT, cleared INTEGER DEFAULT 0,
          record INTEGER DEFAULT 0, updated INTEGER DEFAULT 0);
        CREATE TABLE IF NOT EXISTS devices(token BLOB PRIMARY KEY, owner INTEGER);
        CREATE TABLE IF NOT EXISTS codes(code BLOB PRIMARY KEY, owner INTEGER UNIQUE, expiry INTEGER);
        CREATE TABLE IF NOT EXISTS guilds(id INTEGER PRIMARY KEY, name TEXT, normalized TEXT UNIQUE);
    """)
    db.close()

def issue(db, owner):
    token = secrets.token_urlsafe(32)
    db.execute("INSERT INTO devices VALUES (?,?)", (digest(token), owner))
    return token

def call(db, action, token, body):
    db.row_factory = sqlite3.Row
    db.execute("BEGIN IMMEDIATE")
    now = int(time.time())
    response = {}
    if action == "register":
        uid = db.execute("INSERT INTO captains(name) VALUES (?)", (label(body.get("name","")),)).lastrowid
        response["token"] = issue(db, uid)
    elif action == "link":
        code = digest(str(body.get("code","")).strip().upper())
        found = db.execute("SELECT owner FROM codes WHERE code=? AND expiry>?",(code,now)).fetchone()
        if not found:
            raise RequestError(400, "Mã ghép máy không đúng hoặc đã hết hạn.")
        uid = found[0]
        db.execute("DELETE FROM codes WHERE code=?", (code,))
        response["token"] = issue(db, uid)
    else:
        row = db.execute("SELECT owner FROM devices WHERE token=?", (digest(token),)).fetchone()
        if not row:
            raise RequestError(401,"Thiết bị chưa ghép với máy chủ này.")
        uid = row[0]
    if action == "pair":
        code = secrets.token_hex(6).upper()
        db.execute("DELETE FROM codes WHERE owner=? OR expiry<=?",(uid,now))
        db.execute("INSERT INTO codes VALUES (?,?,?)",(digest(code),uid,now+300))
        response["code"] = code
    elif action == "revoke":
        db.execute("DELETE FROM devices WHERE owner=? AND token<>?",(uid,digest(token)))
        db.execute("DELETE FROM codes WHERE owner=?",(uid,))
    elif action == "upload":
        data = body.get("data")
        if not isinstance(data,str) or len(data)<16 or len(data)>MAX_BODY-1024:
            raise RequestError(400, "Kích thước bản lưu không hợp lệ.")
        try:
            base64.b64decode(data, validate=True)
        except ValueError:
            raise RequestError(400,"Lỗi định dạng.")
        for key, cap in (("cleared",80), ("record",2**31-1), ("revision",2**31-1)):
            if type(body.get(key)) is not int or not 0 <= body[key] <= cap:
                raise RequestError(400,"Chỉ số không hợp lệ.")
        ok = db.execute("""UPDATE captains SET revision=revision+1, data=?, cleared=?, record=?, updated=?
            WHERE id=? AND revision=?""", (data,body["cleared"],body["record"],now,uid,body["revision"])).rowcount
        if not ok:
            raise RequestError(409,"Máy khác đã lưu. Tải bản mới trước khi ghi tiếp.")
    elif action == "download":
        saved = db.execute("SELECT data FROM captains WHERE id=?",(uid,)).fetchone()[0]
        if not saved:
            raise RequestError(404,"Chưa có bản lưu trên máy chủ.")
        response["data"] = saved
    elif action in ("create","join","leave"):
        old = db.execute("SELECT guild FROM captains WHERE id=?",(uid,)).fetchone()[0]
        gid = None
        if action != "leave":
            if old is not None:
                raise RequestError(400,"Hãy rời bang hiện tại trước.")
            name = label(body.get("name",""))
            group = db.execute("SELECT id FROM guilds WHERE normalized=?",(name.casefold(),)).fetchone()
            if action == "create":
                if group:
                    raise RequestError(409,"Tên bang đã dùng.")
                gid = db.execute("INSERT INTO guilds(name,normalized) VALUES (?,?)",(name,name.casefold())).lastrowid
            elif not group:
                raise RequestError(404,"Không tìm thấy bang.")
            else:
                gid = group[0]
        db.execute("UPDATE captains SET guild=? WHERE id=?",(gid,uid))
        db.execute("DELETE FROM guilds WHERE id=? AND NOT EXISTS (SELECT 1 FROM captains WHERE guild=?)",(old,old))
    elif action not in ("register","link","status"):
        raise RequestError(404,"Lệnh không hợp lệ.")
    me = db.execute("""SELECT c.id,c.name,COALESCE(g.name,'') guild,c.revision,c.cleared,c.record,c.updated
              FROM captains c LEFT JOIN guilds g ON c.guild=g.id WHERE c.id=?""",(uid,)).fetchone()
    response["me"] = dict(me)
    response["board"] = [list(row) for row in db.execute("""SELECT c.name, c.cleared, c.record, COALESCE(g.name,'')
         FROM captains c LEFT JOIN guilds g ON g.id=c.guild WHERE c.revision>0
         ORDER BY c.cleared DESC,c.record DESC,c.updated,c.id LIMIT 10""")]
    response["members"] = [list(row) for row in db.execute("""SELECT name,cleared,record FROM captains
         WHERE guild=(SELECT guild FROM captains WHERE id=?) ORDER BY cleared DESC,record DESC,id LIMIT 10""",(uid,))]
    return response

class Handler(BaseHTTPRequestHandler):
    def log_message(self,*args):
        pass
    def do_POST(self):
        try:
            self.connection.settimeout(8)
            if not re.fullmatch("/v1/[a-z]+",self.path):
                raise RequestError(404,"Địa chỉ không đúng.")
            size=int(self.headers.get("Content-Length","0"))
            if not 0 < size <= MAX_BODY:
                raise RequestError(413,"Bản lưu quá lớn.")
            body=json.loads(self.rfile.read(size))
            if not isinstance(body,dict):
                raise ValueError
            db=sqlite3.connect(self.server.database,timeout=5)
            try:
                with db:
                    result=call(db,self.path[4:],self.headers.get("Authorization","").removeprefix("Bearer "),body)
            finally:
                db.close()
            status=200
        except RequestError as err:
            result, status = {"error":str(err)}, err.status
        except (ValueError, RecursionError, UnicodeError):
            result, status = {"error":"Lỗi dữ liệu."},400
        except sqlite3.Error:
            result, status = {"error":"Máy chủ bận, hãy thử lại."},503
        payload=json.dumps(result,ensure_ascii=False).encode()
        self.send_response(status)
        self.send_header("Content-Type","application/json; charset=utf-8")
        self.send_header("Content-Length",str(len(payload)))
        self.send_header("Cache-Control","no-store")
        self.end_headers()
        self.wfile.write(payload)

def server(path, port):
    initialize(path)
    sock=ThreadingHTTPServer(("127.0.0.1",port), Handler)
    sock.database=str(path)
    return sock

if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("--db",default=str(Path.home()/"sanho-harbor.sqlite3"))
    parser.add_argument("--port",type=int,default=8765)
    args=parser.parse_args()
    with server(args.db,args.port) as app:
        print("Harbor is listening on http://127.0.0.1:%d" % app.server_port,flush=True)
        app.serve_forever()
