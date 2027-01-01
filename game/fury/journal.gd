extends RefCounted

# A bounded local log. Only the player can distinguish an invitation to
# replay from a spontaneous replay, so record the action, never its intent.
const LIMIT=10
const PATHS=["Êm","Dữ","Tự vào luồng êm"]
var entries=[]
var pending=false
var hist=PackedInt32Array()
var count=0
var slow=0
var peak=0
var previous=0
var total=0
var opening=[]
var side=false

func restore(f):
    var rows=f.get_value("journal","entries",[])
    if rows is not Array:return
    entries.clear()
    for entry in rows.slice(-LIMIT):
        if entry is not Dictionary or entry.get("version")!=1:continue
        var valid=true
        for key in ["hull","result","duration","kills","grazes","loops","boxes","first","pickup","boss","fps","p95","peak","slow","next","salvos"]:
            if entry.get(key) is not int:valid=false
        for key in ["kit","path","stamp","reward"]:
            if entry.get(key) is not String:valid=false
        if entry.get("left") is not bool:valid=false
        if valid and entry.hull>=0 and entry.hull<25 and entry.next in [0,1,2] and entry.result in [0,1,2]:
            entries.append(entry)
    pending=false

func begin(g):
    if pending and entries:
        entries.back().next=1 if g.mode=="result" else 2
    pending=false
    var kit=g.dock.kits[g.pilot]
    opening=[g.Dock.GUN[kit[0]],g.Dock.GUN[kit[1]],g.Dock.UNIQUE[kit[2]] if kit[2]>=0 else "Ô trống"]
    side=g.dock.left_handed
    hist.resize(1001)
    hist.fill(0)
    count=0
    peak=0
    total=0
    slow=0
    previous=0

func sample(now):
    # Use elapsed wall time. Exclude time in the port, pause or loading.
    if previous:
        var us=now-previous
        var ms=roundi(us*.001)
        total+=us
        count+=1
        peak=maxi(peak,ms)
        hist[mini(ms,1000)]+=1
        if us>100000:slow+=1
    previous=now

func percentile():
    var n=ceili(count*.95)
    for i in hist.size():
        n-=hist[i]
        if n<=0:return i
    return 0

func record(g,outcome):
    var r=g.r
    var branches=[]
    for i in r.chosen.size():
        branches.append(PATHS[2 if i in r.skipped else r.chosen[i]])
    var reward=[]
    for i in r.blue.size():
        if r.blue[i]:reward.append("%s ×%d"%[g.Dock.GUN[i],r.blue[i]])
    var now=Time.get_datetime_dict_from_system()
    var stamp="%02d/%02d %02d:%02d"%[now.day,now.month,now.hour,now.minute]
    if r.has("siege"):stamp+="  ·  Công phá pháo đài"
    elif r.has("armada"):stamp+="  ·  Đại hải chiến"
    elif r.has("rulers"):stamp+="  ·  Săn vua liên tiếp"
    elif r.get("stop",-1)>=0:stamp+="  ·  Ải %d"%(r.stop+1)
    entries.append({"version":1,"stamp":stamp,"hull":g.pilot,"left":side,
        "kit":"  /  ".join(opening),"result":outcome,"duration":int(r.time),"kills":r.kills,
        "grazes":r.grazes,"loops":r.loops,"boxes":r.boxes,"first":int(r.get("first_sink",-1)),
        "pickup":int(r.get("first_pickup",-1)),"boss":int(r.get("boss_at",-1)),"salvos":r.salvos,
        "reward":"  ·  ".join(reward) if outcome!=2 and reward else "Chưa mang về bản vẽ",
        "path":"  ›  ".join(branches) if branches else ("–" if r.has("siege") or r.has("rulers") or r.has("armada") else "Chưa tới ngã rẽ"),
        "fps":roundi(1000000.*count/maxi(1,total)),"p95":percentile(),"peak":peak,"slow":slow,"next":0})
    if entries.size()>LIMIT:entries.pop_front()
    pending=outcome!=2
    previous=0

