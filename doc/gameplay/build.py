"""Dựng hồ sơ gameplay Pirate Fury: dữ liệu + chữ -> HTML -> PDF (Edge headless) -> kiểm tra.

Chạy lại cho bản mới:
  1. Cập nhật VERSION, PROTO và chạy dump.gd để lấy bảng số mới (lệnh ở đầu dump.gd).
  2. Sửa chữ trong noi_dung.py (mỗi trang là một lời gọi page(...)).
  3. python build.py
"""
import html, json, os, re, subprocess, sys
from PIL import Image

VERSION = "1.0.4"
GAME = "Pirate Fury: Ship Battle"
PROTO = r"C:\Users\Winka\AppData\Local\Temp\claude\s\276385552806\scratchpad\proto"
WORK = r"F:\ship-work\gameplay_doc"
OUT = rf"C:\Users\Winka\Projects\ship\output\pdf\Pirate-Fury-{VERSION}-Tong-quan-gameplay.pdf"
EDGE = r"C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe"
DPI = 210          # độ nét của ảnh trong PDF
ART = os.path.join(PROTO, "game", "art")
IMG = os.path.join(WORK, "img")
os.makedirs(IMG, exist_ok=True)
FACTS = json.load(open(os.path.join(WORK, "facts.json"), encoding="utf-8"))

# ---- ảnh -------------------------------------------------------------------------------------
PLACES = {
    "tour": os.path.join(PROTO, "tmp", "tour"),      # ảnh màn hình có sẵn của game
    "king": os.path.join(WORK, "kings"),             # đòn của trùm, lời mời trên biển
    "probe": os.path.join(WORK, "probes"),           # khoảnh khắc trong trận
    "sea9": r"F:\ship-work\sea9_tmp_files\pics",
    "paint": os.path.join(ART, "paint"),
    "ui": os.path.join(ART, "ui"),
}
made = {}

def picture(src, w, h=None, crop=None, cls="", alpha=False, pos=.5):
    """Ảnh rộng w pt, cao h pt. crop = (trái, trên, phải, dưới) theo tỉ lệ 0..1; phần thừa được cắt cân."""
    place, name = src.split("/", 1)
    file = os.path.join(PLACES[place], name + ("" if "." in name else ".png"))
    key = (src, w, h, crop, pos)
    if key not in made:
        m = Image.open(file)
        m = m.convert("RGBA" if alpha else "RGB")
        if crop:
            m = m.crop((int(crop[0]*m.width), int(crop[1]*m.height), int(crop[2]*m.width), int(crop[3]*m.height)))
        high = h or w*m.height/m.width
        want = w/high
        if m.width/m.height > want:
            cut = int(m.height*want); x = (m.width-cut)//2
            m = m.crop((x, 0, x+cut, m.height))
        else:
            cut = int(m.width/want); y = int((m.height-cut)*pos)
            m = m.crop((0, y, m.width, y+cut))
        size = (min(m.width, round(w*DPI/72)), min(m.height, round(high*DPI/72)))
        m = m.resize(size, Image.LANCZOS)
        out = re.sub(r"[^a-z0-9]+", "_", f"{src}_{w}_{h}_{crop}_{pos}".lower()) + (".png" if alpha else ".jpg")
        m.save(os.path.join(IMG, out), **({} if alpha else {"quality": 80, "optimize": True}))
        made[key] = (out, high)
    out, high = made[key]
    return f'<img class="{cls}" src="img/{out}" style="width:{w}pt;height:{high:.1f}pt" alt="">'

def figure(src, w, h=None, caption="", crop=None, pos=.5):
    return f'<figure style="width:{w}pt">{picture(src, w, h, crop, pos=pos)}<figcaption>{caption}</figcaption></figure>'

def icon(name, size=16):
    return picture("ui/"+name, size, size, cls="ic", alpha=True)

def mark(name, size=18):
    return picture("paint/"+name, size, size, cls="ic", alpha=True)

def ship(i, w=40, tier=5):
    """Hình tàu hoặc trùm trong bảng hình của game: chín cột, mười ba hàng."""
    key = ("fleet", i, tier, w)
    if key not in made:
        sheet = Image.open(os.path.join(ART, "fury_fleet.png")).convert("RGBA")
        at = i+80 if i >= 20 else i+20*(tier-1)
        cw, ch = sheet.width/9, sheet.height/13
        m = sheet.crop((int(at % 9*cw), int(at//9*ch), int((at % 9+1)*cw), int((at//9+1)*ch)))
        box = m.getchannel("A").point(lambda a: 255 if a > 20 else 0).getbbox()
        m = m.crop(box)
        m.thumbnail((round(w*DPI/72), round(w*DPI/72)), Image.LANCZOS)
        out = f"fleet_{i}_{tier}_{w}.png"
        m.save(os.path.join(IMG, out))
        made[key] = (out, m.width*72/DPI, m.height*72/DPI)
    out, a, b = made[key]
    return f'<img class="ic" src="img/{out}" style="width:{a:.1f}pt;height:{b:.1f}pt" alt="">'

# ---- khối chữ ---------------------------------------------------------------------------------
def table(head, rows, widths=None, cls=""):
    cols = "".join(f'<col style="width:{w}pt">' for w in widths) if widths else ""
    top = "".join(f"<th>{c}</th>" for c in head)
    body = "".join("<tr>"+"".join(f"<td>{c}</td>" for c in r)+"</tr>" for r in rows)
    return f'<table class="{cls}"><colgroup>{cols}</colgroup><thead><tr>{top}</tr></thead><tbody>{body}</tbody></table>'

def note(title, text, tone=""):
    return f'<div class="note {tone}"><b>{title}</b><p>{text}</p></div>'

def cols(*parts, widths=None, gap=18):
    w = " ".join(f"{x}pt" if x else "1fr" for x in widths) if widths else " ".join(["1fr"]*len(parts))
    return f'<div class="cols" style="grid-template-columns:{w};gap:{gap}pt">' + "".join(f"<div>{p}</div>" for p in parts) + "</div>"

def steps(rows):
    return '<div class="steps">' + "".join(f'<div><i>{n}</i><p><b>{a}</b><br>{b}</p></div>' for n, (a, b) in enumerate(rows, 1)) + "</div>"

def strip(rows):
    return '<div class="strip">' + "".join(f"<div><b>{a}</b><span>{b}</span></div>" for a, b in rows) + "</div>"

def num(n):
    return f"{n:,}".replace(",", ".")

def dec(x, digits=1):
    return f"{x:.{digits}f}".rstrip("0").rstrip(".").replace(".", ",") if x % 1 else str(int(x))

# ---- trang -------------------------------------------------------------------------------------
pages = []      # [id, mục, html]
toc = []        # [mã trang, nhãn trong mục lục]

def page(pid, section, title, lead, body, source, label=None):
    pages.append([pid, section, title, lead, body, source])
    if label:
        toc.append([pid, label])

def raw_page(pid, body, cls=""):
    pages.append([pid, None, cls, None, body, None])

def number(pid):
    return [p[0] for p in pages].index(pid)+1

def ref(pid, text="trang {}"):
    """Chỗ dẫn sang trang khác; số trang được điền khi dựng xong."""
    return f'<a class="ref" href="#{pid}">' + text.replace("{}", "{{%s}}" % pid) + "</a>"

def render():
    total = len(pages)
    out = []
    for n, (pid, section, title, lead, body, source) in enumerate(pages, 1):
        if section is None:
            out.append(f'<section class="page {title}" id="{pid}">{body}</section>')
            continue
        out.append(f'''<section class="page" id="{pid}">
<header><span class="tag">{section}</span><span class="name">PIRATE FURY&nbsp;&nbsp;/&nbsp;&nbsp;{VERSION}</span></header>
<h1>{title}</h1><p class="lead">{lead}</p>
<main>{body}</main>
<footer><a href="#muc-luc">MỤC LỤC</a><span>{source}</span><b>{n:02d} / {total}</b></footer></section>''')
    text = "\n".join(out)
    return re.sub(r"\{\{([a-z0-9-]+)\}\}", lambda m: str(number(m.group(1))), text)

def font(name, file, weight):
    uri = "file:///"+os.path.join(ART, file).replace("\\", "/")
    return f'@font-face{{font-family:"{name}";src:url("{uri}");font-weight:{weight}}}'

CSS = font("Lora", "Lora.ttf", "400 700")+font("BVN", "BeVietnamPro.ttf", 400)+font("BVN", "BeVietnamPro-SemiBold.ttf", 600)+font("Bevan", "Bevan.ttf", 400)+open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "style.css"), encoding="utf-8").read()

def build():
    doc = f'<!doctype html><html lang="vi"><head><meta charset="utf-8"><title>{GAME} {VERSION}: tổng quan gameplay</title><style>{CSS}</style></head><body>{render()}</body></html>'
    src = os.path.join(WORK, "dossier.html")
    open(src, "w", encoding="utf-8").write(doc)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    tmp = os.path.join(WORK, "dossier.pdf")
    if os.path.exists(tmp):
        os.remove(tmp)
    subprocess.run([EDGE, "--headless=new", "--disable-gpu", "--no-pdf-header-footer", "--allow-file-access-from-files",
                    f"--user-data-dir={os.path.join(WORK, 'edge')}", f"--print-to-pdf={tmp}", "file:///"+src.replace("\\", "/")],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=180)
    check(tmp)

def check(tmp):
    """Soát như thợ sắp chữ: số trang, chữ tràn, liên kết mục lục, phông."""
    import pymupdf
    d = pymupdf.open(tmp)
    bad = []
    if len(d) != len(pages):
        bad.append(f"PDF có {len(d)} trang, nguồn có {len(pages)}")
    for n, p in enumerate(d, 1):
        if pages[min(n, len(pages))-1][1] is None:
            continue
        low = 0
        for x0, y0, x1, y1, text, *_ in p.get_text("blocks"):
            if y0 < 804:
                low = max(low, y1)
            if y1 > 792 and y0 < 804 or x1 > 562 or x0 < 38:
                bad.append(f"trang {n}: tràn {[round(v) for v in (x0, y0, x1, y1)]} {text[:40]!r}")
        for im in p.get_image_info():
            low = max(low, im["bbox"][3])
            if im["bbox"][3] > 794 or im["bbox"][2] > 562:
                bad.append(f"trang {n}: ảnh tràn {[round(v) for v in im['bbox']]}")
        if low < 640:
            bad.append(f"trang {n}: trống từ {low:.0f} pt")
    links = {}
    for n, p in enumerate(d, 1):
        for l in p.get_links():
            if l.get("page", -1) < 0:
                name = l.get("nameddest") or l.get("uri")
                bad.append(f"trang {n}: liên kết lạ {name}")
            elif n == 2:
                links[round(l["from"].y0)] = l["page"]+1
    want = [number(t[0]) for t in toc]
    got = [v for k, v in sorted(links.items())][:len(want)]
    if got != want:
        bad.append(f"mục lục trỏ {got}, cần {want}")
    d.set_metadata({"title": f"{GAME} {VERSION}: tổng quan gameplay", "author": "", "subject": "Hồ sơ gameplay", "creator": "doc/gameplay/build.py"})
    d.save(OUT, garbage=4, deflate=True)
    print(f"{len(d)} trang, {os.path.getsize(OUT)/1e6:.1f} MB, {len(bad)} lỗi")
    for b in bad:
        print(" -", b)

if __name__ == "__main__":
    sys.stdout.reconfigure(encoding="utf-8")
    sys.modules["build"] = sys.modules["__main__"]
    import noi_dung  # noqa: F401  (mỗi trang tự ghi tên khi được nạp)
    build()
