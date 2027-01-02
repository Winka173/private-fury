extends RefCounted
# Offline rotations use UTC. No online leaderboard reads these local totals.
const GOALS=["Hạ 18 tàu","Dùng kỹ năng 4 lần","Nhặt 12 kiện"]
const LAWS=["Giảm hồi máu","Địch dày giáp","Địch bắn nhanh"]
var day=-1
var claims=0
var week=-1
# The sail of the season that is no longer held. Who had earned it keeps it.
var sail=false
var shards=0
var awoken=0
var start=-1
var visited=0
var played=0

func load_from(f):
    for k in fields():
        var value=f.get_value("cycle",k,get(k))
        if value is int and k!="sail":set(k,maxi(-1,value))
        if k=="sail" and value is bool:sail=value

func fields():
    return ["day","claims","week","sail","shards","awoken","start","visited","played"]

func save_to(f):
    for k in fields():f.set_value("cycle",k,get(k))

func roll(now):
    if start<0:start=now
    if now-start in [0,1,7]:visited|=1<<(now-start)
    if now>day:
        day=now
        claims=0
    week=int((day+3)/7)

func part():
    return week%3

func level(contract):
    return 40+((day*3+contract*11)%4)*10+(day+contract*5)%9

func gun(contract):
    return (day+contract)%4

func allowed(contract):
    return not (claims & (1<<contract))

func enhance(id):
    if id<0 or id>=18 or shards<3 or awoken & (1<<id):return false
    awoken|=1<<id
    shards-=3
    return true

func prepare(g):
    var r=g.r
    r.contract=-1
    if not r.kind.begins_with("order"):return
    r.contract=r.kind.to_int()
    r.cycle=week

func complete(g,won):
    var r=g.r
    var i=r.contract
    if not won or r.day!=day or not allowed(i):return
    if not [r.kills>=18,r.salvos>=4,r.boxes>=12][i]:
        r.gifts.append("Chưa đạt mục tiêu")
        return
    claims|=1<<i
    r.order_done=true
    r.blue[gun(i)]+=24
    r.gifts.append("24 bản vẽ "+g.Dock.GUN[gun(i)])
