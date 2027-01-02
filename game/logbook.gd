extends RefCounted

const SEAS=["Vịnh San Hô","Quần Đảo Hoang","Mắt Bão","Biển Băng","Hỏa Ngục","Biển Ma","Atlantis","Vực Thẳm","Biển Sao Rơi","Biển Trời","Biển Trong Chai","Hải Đồ Sống"]
const BOSSES=["Vua Hải Tặc","Cá Mập Khổng Lồ","Kraken","Hải Long Băng","Phượng Hoàng Lửa","Chiến Hạm U Linh","Hải Thần","Leviathan","Rùa Đảo","Sứa Chúa","Bọ Cạp Thiên Yết","Kẻ Nuốt Sao","Con Tàu Mô Hình","Nhà Sưu Tầm","Quái Vật Lề Giấy","Người Vẽ Hải Đồ"]
const HULL=["Hải Ưng","Thiết Giáp","Pháo Đài","Hải Tặc","U Linh","Hải Thần","Long Vương","Đô Đốc","Thuyền gỗ"]
# Maximum guns bearing on one side, archers per flight. Indexed by HULL, including the starter.
const ARMS=[Vector2i(3,4),Vector2i(5,2),Vector2i(7,1),Vector2i(4,5),Vector2i(2,6),
    Vector2i(4,3),Vector2i(6,3),Vector2i(6,4),Vector2i(1,1)]
static func arms(hull,rank):
    var base=ARMS[hull]
    return Vector2i(base.x+(1 if rank>=3 and hull!=8 else 0),base.y)
const GIFT=["Tốc độ +25%","Máu +60%","Hỏa lực +30%","Chí mạng và vàng","Hút máu khi hạ địch","Phép +60%","Đánh quái +60%","Hộ tống từ đầu","Một pháo, một cung"]
const HOUSE=["Pháo đài","Xưởng tàu","Lò rèn","Quán rượu","Chợ nổi","Hải đăng","Bến cá","Học viện","Bảo tàng","Vườn dừa"]
const SERVICE=["Máu","Hỏa lực","Giáp","Chí mạng","Vàng nhặt","Tầm hút","Vàng mỗi giờ","Kinh nghiệm","Sát thương trùm","Trang trí"]
const UNLOCK=["Xưởng tàu","Lò rèn & trang bị","Chiêu mộ","Đội thủy thủ","Tiến hóa","Tàu hộ tống","Học viện","Khế ước","Cộng hưởng","Săn trùm • Cổ vật • Vô tận"]
const CREW=["Lam","Hồng","Dạ","Erik","Liên","Nereus","Sóc","Kha","Sương","Freya","Minh","Iris","Sơn","Thạch","Ảnh","Bjorn","Bạch","Nami","Hải","Yến","Vân","Liv","Đào","Mira"]
const CLAN=["Hải quân","Hải tặc","U linh","Bắc Hải","Viễn Đông","Atlantis"]
const SLOT=["Pháo","Thân","Giáp","Buồm","Bánh lái","Tượng"]
const ATTR=["Công","Máu","Giáp","Tốc độ","Chí mạng","Phép"]
const RELIC=["Mạng thứ hai","Răng nanh +20% công","Xúc tu gọi viện binh","Băng vĩnh cửu","Tro ấm hồi máu","Ngọc hút hồn","Thủy triều +40% phép","Mắt vực +50% máu"]
const RARE=["Thường","Lục","Lam","Tím","Cam","Đỏ"]
const SPECIAL=[
    "Mở trận với đại bác cấp 2","Thêm 5 vàng mỗi rương","Hồi 24 máu mỗi 12 lần hạ","Mở trận với Băng hà","Thêm 1 lượt đổi bài","Mở trận với Sấm sét",
    "Sát thương đâm tăng 70%","Thêm 1 lượt loại bài","Né thành công hút đồ","Kéo dài đóng băng 30%","Tăng tốc sau khi né","Gọi sóng mỗi 15 giây",
    "Bắn ba phát mỗi 8 giây","Rương cho thêm 12 XP","Tạo khiên khi còn 25% máu","Giảm 20% sát thương vùng","Vệt nước tồn tại thêm 2 giây","Mở trận với Vòi rồng",
    "Đánh trùm tăng 18%","Mỗi sự kiện thưởng 40 vàng","Hút đồ mỗi 22 giây","Vỡ băng gây thêm sát thương","Giảm thời gian hồi né","Tăng tầm đánh phép"
]
const OUTPOST=["Đảo Bình Minh","Đảo Thợ Rèn","Bến Hoa Tiêu","Đảo Thủy Triều"]
const STAGES=["Tiền tiêu","Gió ngược","Đội hình chữ V","Săn tàu cứu viện","Khu mìn","Tầm nhìn hẹp","Đoàn tàu thép","Triều dâng","Vệ binh tinh nhuệ","Kỳ hạm"]
const RULES=["Phá tiền đồn và thu chiến lợi phẩm","Gió lớn, đổi hướng liên tục","Địch đánh chéo từ hai cánh","Tàu tiếp tế hồi máu đồng đội","Tránh mìn trôi theo dòng nước","Sương mù rút ngắn tầm bắn","Thiết giáp che chắn đoàn tàu","Dòng chảy đổi chiều theo đợt","Hai đợt tinh anh trước trùm","Trùm mạnh hơn, thắng mở Vô tận"]
const FILE="user://captain2"
var d={"estate":0,"adaptive":true,"hud_size":1,"music":60,"keys":[KEY_W,KEY_A,KEY_S,KEY_D,KEY_SPACE,KEY_TAB,KEY_P,KEY_R],"charts":[],"cinema":true,"flashes":true,"shake":true,"volume":80,"cap":1,"fullscreen":false,"intro":false,"gold":0,"gem":0,"xp":0,"clear":0,"stars":{},"day":"","week":0,"today":0,"boss":false,"weekly":0,"free":true,"claimed":[],"record":0,"history":[],"hull":8,"rank":[0,0,0,0,0,0,0,0,1],"dye":0,"build":[1,0,0,0,0,0,0,0,0,0],"plots":{},"time":0,"crew":{},"team":[],"bag":[],"wear":[-1,-1,-1,-1,-1,-1],"serial":0,"relics":[],"relic":-1,"labels":false,"quality":2,"samples":0,"density":0,"sound":true,"kills":0,"wins":0,"secrets":[],"records":[],"isles":{},"decor":[],"flag":0,"events":0,"huntwins":0,"loops":0,"evolutions":[],"combinations":[],"log":[],"hardwins":0,"daykills":0,"dayevents":0,"weekboss":0}
var path=FILE
var pending={}

var damaged_primary=false

func snapshot(filename):
    var f=FileAccess.open(filename,FileAccess.READ)
    if not f or f.get_length()<8 or f.get_32()!=f.get_length()-4:return {}
    f.seek(0)
    var state=f.get_var()
    if state is Dictionary and state.get("data") is Dictionary and state.get("run") is Dictionary and state.data.has("clear"):
        return state
    return {}

func restore():
    damaged_primary=false
    # A complete temporary file can be left between the two renames.
    for suffix in ["",".tmp",".bak"]:
        var state=snapshot(path+suffix)
        if state.is_empty():
            if suffix=="":damaged_primary=true
            continue
        d.merge(state.data,true)
        pending=state.run
        if suffix==".tmp":commit()
        break
    calendar()

func commit():
    var dir=DirAccess.open("user://")
    if dir.file_exists(path):
        if damaged_primary:
            if dir.remove(path)!=OK:return false
        else:
            if dir.file_exists(path+".bak") and dir.remove(path+".bak")!=OK:return false
            if dir.rename(path,path+".bak")!=OK:return false
    if dir.rename(path+".tmp",path)!=OK:return false
    damaged_primary=false
    return true

func save(run={}):
    if path=="":return
    if damaged_primary and snapshot(path+".tmp") and not commit():return
    var f=FileAccess.open(path+".tmp",FileAccess.WRITE)
    if not f:return
    f.store_var({"data":d,"run":run})
    f.flush()
    if f.get_error()!=OK:return
    f.close()
    commit()

func calendar():
    var day=Time.get_date_string_from_system()
    var week=floori((Time.get_unix_time_from_datetime_string(day)/86400.+3.)/7.)
    if week!=d.week:
        d.week=week
        d.weekly=0
        d.claimed.erase(1)
        d.claimed.erase(9)
        d.weekboss=0
    if day!=d.day:
        d.day=day
        d.today=0
        d.free=true
        d.boss=false
        d.claimed.erase(0)
        d.claimed.erase(7)
        d.claimed.erase(8)
        d.daykills=0
        d.dayevents=0
    if not d.time:d.time=int(Time.get_unix_time_from_system())

func outposts():
    return 1+int(d.clear>=10)+int(d.clear>=20)+int(d.clear>=30)

func stationed(at):
    var total=0
    for id in 10:
        if d.isles.get(id,0)==at:total+=d.build[id]
    return total

func hourly():
    return 5+10*d.build[6]+3*d.build[4]+stationed(3)*4

func income(collect=false):
    var now=int(Time.get_unix_time_from_system())
    var amount=floori(clamp(now-d.time,0,43200)*hourly()/3600.)
    if collect and amount:
        d.gold+=amount
        d.time=now
    return amount

func pay(price,gems=false):
    var key="gem" if gems else "gold"
    if d[key]<price:return false
    d[key]-=price
    return true

func stage(n):
    return "%d-%d"%[1+int(n/10.),1+n%10]

# All store quotes and payments use the same progression table.
func hull_cost(i):
    return [400+i*165,200,670,2500,5200,0][d.rank[i]]
const GROUNDS=["Bến thương hồ","Hải đăng phía đông","Phố cảng"]
const INVEST=[18000,42000,68000]
func expand():
    if d.estate>=3 or d.clear<10 or not pay(INVEST[d.estate]):return false
    d.estate+=1
    return true

func building_cost(i):
    return [95,255,780,2450,5300,0][d.build[i]]
func crew_cost(i):
    return [250,420,900,1800,3450,0][d.crew.get(i,0)]
func equipment_cost(x):
    return 40+20*x.lvl+3*x.lvl*x.lvl

func recruit(id):
    d.crew[id]=min(5,d.crew.get(id,0)+1)
    return CREW[id]+"   ★ "+str(d.crew[id])


func forge(tier,slot=-1):
    d.serial+=1
    var item={"id":d.serial,"slot":randi()%6 if slot<0 else slot,"tier":min(5,tier),"lvl":0,"set":randi()%6,"sub":[],"locked":false}
    roll(item)
    d.bag.append(item)
    return item

func roll(item):
    item.sub.clear()
    for i in min(4,item.tier):item.sub.append(randi()%6)

func fuse(item):
    if item.tier==5:return false
    var spare=[]
    for x in d.bag:
        if x.tier==item.tier and x.id!=item.id and not x.locked and not x.id in d.wear:spare.append(x)
    if spare.size()<2:return false
    for i in 2:d.bag.erase(spare[i])
    item.tier+=1
    roll(item)
    return true

func synergy():
    var tiers=[0,0,0,0,0,0]
    if d.clear>=9:
        for id in d.team:tiers[id%6]+=1
    for i in 6:tiers[i]=int(tiers[i]/2.)
    return tiers

func stats():
    var h=d.hull
    var s=[d.build[1]*3,d.build[0]*4,d.build[2]*2,0,d.build[3]*2,0]
    var clans=[0,0,0,0,0,0]
    var sets=clans.duplicate()
    for x in d.bag:
        if x.id in d.wear:
            s[x.slot]+=4+4*x.tier+x.lvl
            for sub in x.sub:s[sub]+=2
            if x.tier==5:s[x.slot]+=15
            sets[x.set]+=1
    for id in d.team:
        var boost=d.crew[id]*(4 if id==d.team[0] else 2)
        clans[id%6]+=1
        s[[0,4,1,2,3,5][id%6]]+=boost
    for i in 6:
        s[i]+=int(sets[i]/2.)*10
        if d.clear>=9:s[[0,4,1,2,3,5][i]]+=int(clans[i]/2.)*10
    s[0]+=floori(sqrt(d.xp/40.))+10*(d.rank[h]-1)+(30 if h==2 else 0)+(20 if d.relic==1 else 0)
    s[1]+=15*(d.rank[h]-1)+(60 if h==1 else 0)+(50 if d.relic==7 else 0)
    s[2]+=synergy()[0]*8
    s[0]+=2*stationed(1)
    s[3]+=stationed(2)
    if h==0:s[3]+=25
    if h==3:s[4]+=20
    if h==5:s[5]+=60
    if d.relic==6:s[5]+=40
    return s

func missions():
    return [["Ngày • Thắng một trận",d.today,1,10],["Tuần • Thắng 10 trận",d.weekly,10,50],["Chính • Mở Săn trùm",d.clear,10,80],["Thợ săn",d.kills,500,45],["Bí mật • Mở tuyệt kỹ",d.secrets.size(),1,30],["Sưu tập cổ vật",d.relics.size(),8,120],["Chinh phục Vực Thẳm",d.clear,80,300],
        ["Ngày • Hạ tàu",d.daykills,75,5],["Ngày • Sự kiện",d.dayevents,2,8],["Tuần • Săn trùm",d.weekboss,4,25],
        ["Kỹ sư • Tiến hóa",d.evolutions.size(),8,75],["Nhà thám hiểm",d.events,30,35],["Khép vòng",d.loops,15,30],["Ác mộng",d.hardwins,5,55],
        ["Thuyền trưởng",d.crew.size(),12,50],["Đội tàu",8-d.rank.count(0),8,65],["Sống sót Vô tận",d.record,900,65],
        ["Định cư • Đảo Thợ Rèn",stationed(1),3,20],["Bậc thầy tổ hợp",d.combinations.size(),6,45],["Thợ săn trùm",d.huntwins,15,50],["Khai phá quần đảo",outposts(),4,50]]

func log_run(r):
    var completed=r.done-r.get("prev_done",0)
    d.events+=completed
    d.dayevents+=completed
    d.daykills+=r.kills-r.bankkills
    d.loops+=r.get("loops",0)-r.get("prev_loops",0)
    r.prev_done=r.done
    r.prev_loops=r.get("loops",0)

func settle(r,win):
    calendar()
    var n=r.n
    var stage_key=stage(n)+"."+str(r.diff)
    var amount=r.gold if win else r.safe+int((r.gold-r.safe)*.5)
    var gems=0
    var stars=0
    var note=""
    var xp=(r.kills+10)*(2 if win and d.today<3 else 1)
    d.kills+=r.kills
    log_run(r)
    d.xp+=xp
    if win:
        amount+=100+5*n+40*r.diff
        if not d.today:amount*=3
        d.today+=1
        d.weekly+=1
        d.wins+=1
        if r.diff==2:d.hardwins+=1
        if r.hunt:
            d.huntwins+=1
            d.weekboss+=1
        gems=3+r.diff
        if not d.boss:
            d.boss=true
            gems+=8
            forge(2)
        if not r.hunt:
            stars=1+int(not r.revived)+int(r.done>0)
            if n==d.clear:
                d.clear+=1
                if n<10:note="Mở   "+UNLOCK[n]
                if n==0:
                    d.rank[0]=1
                    d.hull=0
                if n==2:recruit(0)
                if n==4:recruit(4)
                if n in [9,19,29]:note="Mở "+OUTPOST[int((n+1)/10.)]
                if n%10==9:recruit(r.zone%6+6)
                if n%10==9 and d.rank[r.zone]==0:d.rank[r.zone]=1
                gems+=10
            gems+=max(0,stars-d.stars.get(stage_key,0))*2
            d.stars[stage_key]=max(stars,d.stars.get(stage_key,0))
        if r.hunt or n%10==9:
            if not r.zone in d.relics:
                d.relics.append(r.zone)
                note+=(("   •   " if note else "")+"Cổ vật   "+RELIC[r.zone])
                if d.relic<0:d.relic=r.zone
            else:gems+=5
        forge(min(4,r.diff+randi()%2+int(n/30.)))
    d.gold+=amount
    d.gem+=gems
    return report(r,amount,gems,xp,stars,note)

func report(r,amount,gems,xp,stars,note):
    var label=("%s   •   +%d vàng   •   +%d KC   •   +%d XP"%[stage(r.n),amount,gems,xp])
    d.charts.push_front(r.track.duplicate(true))
    if d.charts.size()>10:d.charts.pop_back()
    d.history.push_front(label)
    if d.history.size()>10:d.history.pop_back()
    return [label,"★".repeat(stars)+"  "+note]

