extends RefCounted
# Offline rotations use UTC. No online leaderboard reads these local totals.
const GOALS=["Hạ 18 tàu","Lướt sát 10 lần","Nhặt 12 kiện"]
const LAWS=["Giảm hồi máu","Gió ngược","Địch bắn nhanh"]
const SEA_LAWS=["Gió thuận","Độc triều","Vàng dạt bờ","Mưa đạn"]
var day=-1
var claims=0
var week=-1
var awarded=-1
var season=-1
var tickets=0
var sail=false
var shards=0
var awoken=0
var lifetime=0
var start=-1
var visited=0
var played=0

func load_from(f):
    for k in fields():
        var value=f.get_value("cycle",k,get(k))
        if value is int and k!="sail":set(k,maxi(-1,value))
        if k=="sail" and value is bool:sail=value

func fields():
    return ["day","claims","week","awarded","season","tickets","sail","shards","awoken","lifetime","start","visited","played"]

func save_to(f):
    for k in fields():f.set_value("cycle",k,get(k))

func roll(now):
    if start<0:start=now
    if now-start in [0,1,7]:visited|=1<<(now-start)
    if now>day:
        day=now
        claims=0
    week=int((day+3)/7)
    if season!=int(week/6):
        season=int(week/6)
        tickets=0

func target():
    return week%8

func part():
    return week%3

func level(contract):
    if contract==3:return target()*10+9
    if contract==4:return 70+(day+week)%9
    return 40+((day*3+contract*11)%4)*10+(day+contract*5)%9

func gun(contract):
    return (day+contract)%4

func allowed(contract):
    if contract==3:return awarded!=week
    return contract==4 or not (claims & (1<<contract))

func enhance(id):
    if id<0 or id>=15 or shards<3 or awoken & (1<<id):return false
    awoken|=1<<id
    shards-=3
    return true

func prepare(g):
    var r=g.r
    r.contract=-1
    if not r.kind.begins_with("order"):return
    r.contract=r.kind.to_int()
    r.cycle=week
    if r.contract==3:
        r.marked_part=part()
        r.claimed_part=false
    if r.contract==4:
        r.weather=week%4
        if r.weather==0:r.stats[3]+=17

func complete(g,won):
    var r=g.r
    var i=r.contract
    if not won or r.day!=day or not allowed(i):return
    if i<3:
        if not [r.kills>=18,r.grazes>=10,r.boxes>=12][i]:
            r.gifts.append("Chưa đạt mục tiêu")
            return
        claims|=1<<i
        r.blue[gun(i)]+=24
        r.gifts.append("24 bản vẽ "+g.Dock.GUN[gun(i)])
    elif i==3:
        if not r.claimed_part:
            r.gifts.append("Chưa phá đúng bộ phận")
            return
        awarded=week
        shards+=3
        r.gifts.append("3 mảnh thức tỉnh")
    else:
        var amount=1+int(r.boxes>=12)+int(r.grazes>=10)
        tickets+=amount
        lifetime+=amount
        r.gifts.append("%d vé mùa"%amount)
        if tickets>=12 and not sail:
            sail=true
            r.gifts.append("Buồm Tinh Vân")
