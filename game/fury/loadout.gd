extends RefCounted

const Coral=preload("res://fury/coral.gd")
const Lang=preload("res://fury/lang.gd")
const FILE="user://fury-port-v1.cfg"
const HULLS=["Thuyền Gỗ", "Hải Ưng", "Tê Giác", "Ong Chúa", "Song Kình", "Pháo Đài", "Phi Ngư", "Thiết Giáp", "Hải Tặc", "Lôi Điểu", "Hỏa Long", "U Linh", "Dạ Xoa", "Hải Thần", "Quy Thuyền", "Đô Đốc", "Long Vương", "Cá Đao", "Nộm Rơm", "Lốc Xoáy", "Bạch Hổ", "Kỳ Lân", "Chu Tước", "Đồng Hồ", "Chợ Nổi"]
const MODEL=[8, 0, 1, 3, 5, 2, 0, 1, 3, 7, 6, 4, 3, 5, 2, 7, 6, 0, 1, 4, 1, 2, 5, 1, 3]
const ARCHERS=[2, 6, 3, 4, 5, 2, 8, 2, 4, 5, 3, 6, 5, 4, 2, 6, 3, 4, 3, 3, 4, 4, 4, 4, 3]
const LIFE=[2, 2, 4, 3, 3, 4, 2, 5, 3, 2, 3, 2, 2, 3, 5, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4]
const SPEED=[3, 5, 3, 2, 3, 1, 5, 2, 3, 4, 3, 4, 4, 3, 1, 2, 2, 4, 3, 3, 3, 3, 3, 3, 2]
const PAIRS=[1, 1, 1, 1, 1, 3, 1, 2, 2, 1, 2, 1, 2, 2, 3, 2, 3, 1, 2, 2, 2, 2, 2, 2, 1]
const SLOTS=["T", "S", "B", "T", "TS", "TU", "B", "B", "BT", "BS", "T", "TS", "BS", "TS", "BT", "BTSU", "BSU", "S", "T", "S", "ST", "TS", "BS", "SB", "TB"]
# Length between deck stems in fictional metres. Spars, blades, turrets
# and figureheads overhang the hull. One simulation unit is five metres.
const DECK=[6.22, 7.1965, 5.4095, 5.6175, 6.594, 6.22, 6.676, 6.054, 6.3655, 6.3235, 6.4075, 6.262, 5.804, 6.5735, 5.264, 6.9895, 6.3245, 7.3, 5.098, 6.012, 6.137, 6.2825, 6.677, 6.0745, 5.9085]
const LENGTH=[22,28,29,27,31,36,23,32,31,29,32,29,28,34,32,37,38,25,26,30,30,31,32,31,30]
const GROWTH=[.74,.80,.87,.935,1.]
const ROMAN=["I","II","III","IV","V"]

static func meters(id,rank):
    return LENGTH[id]*GROWTH[rank-1]

static func hull_scale(id,rank):
    return meters(id,rank)/(5.*DECK[id])

# Keep two usable broadsides on a new hull. Light ships earn a second
# pair at V, medium ships at III and heavy ships gain pairs at II and IV.
static func gun_tier(id,pair):
    if pair==0:return 1
    if pair==1:return [5,3,2][PAIRS[id]-1]
    return 4 if PAIRS[id]==3 else 99

static func pairs(id,rank):
    return 1+int(rank>=gun_tier(id,1))+int(rank>=gun_tier(id,2))

static func tool_tier(id,tool):
    if tool=="U":return 5 if tool in SLOTS[id] else 99
    var tools=SLOTS[id].replace("U","")
    var index=tools.find(tool)
    if index>=0:return [1,3,4][index]
    # Single-utility hulls unlock a second fitting separately from their guns.
    if tools.length()==1 and tool==("B" if tools=="S" else "S"):
        return 3 if PAIRS[id]==1 else 4
    return 99

static func sockets(id,rank):
    var result=""
    for tool in ["B","T","S","U"]:
        if rank>=tool_tier(id,tool):result+=tool
    return result

static func slot_count(id,rank):
    return 2*pairs(id,rank)+1+sockets(id,rank).length()

func slot_open(slot):
    if slot in [0,1,2]:return true
    if not coral:return false
    if slot==10:return "U" in sockets(hull,tiers[hull])
    return slot>=3 and slot<=6 and slot-1<2*pairs(hull,tiers[hull])

# Sold for diamonds only: no stage and no feat ever opens these. Their place in OPEN is out of reach on purpose.
const PREMIUM={20:300,21:400,22:500}
# Sold in the yard for gold once their stage is won. Winning it only opens the sale.
const GOLDEN={23:3600,24:900}
const OPEN=[0, 2, 12, 23, 24, 27, -1, 18, 20, 34, 45, 60, -2, 70, -3, 75, 80, 48, -4, 55, 999, 999, 999, 40, 8]
const NAMES=["Nhặt nhạnh", "Mắt ưng", "Da tê giác", "Đàn ong", "Hộ tống", "Hai mạn", "Mưa tên", "Trả đòn", "Cờ đen", "Đạn tích điện", "Kho thuốc nổ", "Bóng ma", "Liều mạng", "Thủy triều", "Mai rùa", "Hiệu lệnh", "Ngọc rồng", "Lưỡi mạn", "Thế thân", "Xoay tít", "Vồ mồi", "Điềm lành", "Tái sinh", "Điểm chuông", "Hàng rơi"]
const SKILLS=["Kiện hàng ở gần tự trôi về tàu", "Pháo bắn xa hơn một phần tư", "Mỗi cú húc hồi 2% máu", "Cứ 6 giây thả một thuyền lửa", "Hai tàu con đỡ đạn và bắn cùng", "Cứ loạt pháo thứ tư, cả hai mạn cùng bắn", "Cung thủ bắn nhanh gấp đôi", "Trúng đạn xong, loạt pháo kế đau gấp đôi", "Tàu địch ở gần hoảng sợ, bắn chậm hẳn", "Cứ viên pháo thứ sáu làm tê liệt tàu trúng phải", "Tàu nào bị hạ cũng nổ lan sang tàu bên cạnh", "Cứ 8 giây tan vào sương 2 giây, đạn xuyên qua", "Máu càng thấp, pháo bắn càng nhanh", "Cứ 8 giây, một con sóng đập vào tàu gần nhất", "Cứ ba viên trúng hông, một viên bật ngược lại", "Kỹ năng nạp nhanh gấp rưỡi", "Mỗi tàu bị hạ hồi 2% máu", "Hai mạn có lưỡi, quệt vào tàu nào chém tàu đó", "Cứ 9 giây thả một tàu giả hút đạn rồi nổ", "Quay lái nhanh gấp rưỡi tàu khác", "Phát pháo đầu tiên vào mỗi tàu đau gấp ba", "Vàng mỗi chuyến đi +25%", "Một lần mỗi chuyến, chìm rồi sống lại với 35% máu", "Cứ 12 giây, mọi khẩu pháo bắn thêm một loạt", "Thả hàng làm bẫy sau đuôi"]
# What the button does on each ship: the name that is called out, and one line of words. The rules are in fury/skills.gd.
const SALVO_NAMES=["Vá tàu", "Cất cánh", "Lao húc", "Tràn mật", "Gọi kình", "Mưa cối", "Sóng lật", "Đóng giáp", "Cướp sạch", "Sấm rền", "Hơi rồng", "Hồn thuyền", "Khát máu", "Mắt xoáy", "Khói mù", "Tổng công kích", "Long hống", "Phóng cưa", "Hình nhân", "Mắt bão", "Hổ gầm", "Hồng vận", "Cánh lửa", "Ngưng giờ", "Mua chuộc"]
const SALVOS=["Hồi ngay 35% máu", "Bay lên tránh đạn 4 giây, đáp xuống nện sóng quanh tàu", "Phi thẳng 3 giây, húc xuyên tàu chắn đường", "Mật loang giữ chân địch, trúng đòn đau gấp rưỡi", "Hai cá kình trồi lên húc hai tàu khỏe nhất", "Mười hai quả cối dội xuống mọi tàu trong tầm", "Sóng lớn hất văng mọi tàu quanh mình", "8 giây chỉ nhận một phần tư sát thương", "Móc sáu tàu gần nhất, tàu nào chìm thì kiện bay về", "Sét đánh tám tàu gần nhất", "Phun lửa vào tàu gần nhất 4 giây", "Gọi bốn tàu ma bắn giúp 9 giây", "Hút máu năm tàu gần nhất để hồi máu cho tàu mình", "Mở xoáy nước nghiền cụm địch đông nhất", "Khói phủ quanh tàu 7 giây, đạn địch lạc hướng", "Mười tám viên dội vào một chỗ", "Tiếng gầm đóng băng mọi tàu địch 3 giây", "Phóng bốn lưỡi cưa ra hai mạn rồi quay về", "Buộc vía sáu tàu 7 giây, đánh một tàu cả sáu cùng đau", "Bắn tỏa ba vòng đạn ra mọi hướng", "Địch ở gần khiếp vía, quay đầu bỏ chạy", "Trong 7 giây, mọi phát pháo đau gấp đôi", "Rải lửa trên nước dọc hai mạn", "Cả trận chậm lại 3 giây, riêng tàu này thì không", "Ba tàu gần nhất nhận vàng, bắn giúp 8 giây"]
const TRAITS=["Nhặt nhạnh  ·  Kiện hàng ở gần tự trôi về tàu", "Mắt ưng  ·  Pháo bắn xa hơn một phần tư", "Da tê giác  ·  Mỗi cú húc hồi 2% máu", "Đàn ong  ·  Cứ 6 giây thả một thuyền lửa", "Hộ tống  ·  Hai tàu con đỡ đạn và bắn cùng", "Hai mạn  ·  Cứ loạt pháo thứ tư, cả hai mạn cùng bắn", "Mưa tên  ·  Cung thủ bắn nhanh gấp đôi", "Trả đòn  ·  Trúng đạn xong, loạt pháo kế đau gấp đôi", "Cờ đen  ·  Tàu địch ở gần hoảng sợ, bắn chậm hẳn", "Đạn tích điện  ·  Cứ viên pháo thứ sáu làm tê liệt tàu trúng phải", "Kho thuốc nổ  ·  Tàu nào bị hạ cũng nổ lan sang tàu bên cạnh", "Bóng ma  ·  Cứ 8 giây tan vào sương 2 giây, đạn xuyên qua", "Liều mạng  ·  Máu càng thấp, pháo bắn càng nhanh", "Thủy triều  ·  Cứ 8 giây, một con sóng đập vào tàu gần nhất", "Mai rùa  ·  Cứ ba viên trúng hông, một viên bật ngược lại", "Hiệu lệnh  ·  Kỹ năng nạp nhanh gấp rưỡi", "Ngọc rồng  ·  Mỗi tàu bị hạ hồi 2% máu", "Lưỡi mạn  ·  Hai mạn có lưỡi, quệt vào tàu nào chém tàu đó", "Thế thân  ·  Cứ 9 giây thả một tàu giả hút đạn rồi nổ", "Xoay tít  ·  Quay lái nhanh gấp rưỡi tàu khác", "Vồ mồi  ·  Phát pháo đầu tiên vào mỗi tàu đau gấp ba", "Điềm lành  ·  Vàng mỗi chuyến đi +25%", "Tái sinh  ·  Một lần mỗi chuyến, chìm rồi sống lại với 35% máu", "Điểm chuông  ·  Cứ 12 giây, mọi khẩu pháo bắn thêm một loạt", "Hàng rơi  ·  Thả hàng làm bẫy sau đuôi"]
const GUN=["Đại bác","Liên thanh","Pháo chùm","Súng cối","Pháo nảy","Pháo tạc đạn"]
# Stages won before each one is found.
const GUN_AT=[0,1,11,21,26,46]
const POWER=[10.,3.,4.,22.,10.5,26.]
const RELOAD=[3.4,1.,3.4,6.,3.4,10.]
const REACH=[18.,14.,10.,18.,16.,17.]
# Nearer than this a gun cannot be laid. Speed of its shot, as the gunner leads the target.
const NEAR=[0.,0.,0.,0.,0.,5.]
const PACE=[15.5,21.,15.5,9.,12.5,8.2]
const UNIQUE=["Vòi dầu cháy","Bình sương giá","Neo Vua Hải Tặc","Thủy lôi Mẹ","Gương Tiên Cá","Cờ Đầu Lâu","Cột điện","Thùng độc","Hàm Cá Mập","Vòi Mực Kraken","Pháo sương Hải Long","Súng phun lửa Phượng Hoàng","Đèn U Linh","Đinh Ba Sấm","Vảy Leviathan","La Bàn Ngược","Ốc Tù Và","Mảnh Sao"]
const DETAILS=["Một viên thẳng","Đạn nhỏ liên tục","Năm viên hình quạt","Đạn cầu nổ lan","Nảy trên mặt nước, trúng hai tới ba tàu","Nổ văng mảnh, mỗi mảnh nổ thêm một lần"]
# --- the one number of the power make-up -----------------------------------------------
# Until January 2027 a crate raised a gun by 32% up to three times, closed loops and boarding sank ships outright, and blows from
# ahead of a ruler counted 38% more. All of that is gone, and the guns carry its worth themselves: every gun of the player, on
# every ship and in every kind of voyage, hits this much harder. Nothing else was retuned. See tools/grades_test.gd.
const FORCE=1.9
static func power_of(gun,rank,branch):return FORCE*POWER[gun]*MULT[rank]*(1.25 if rank==3 and not branch else 1.)
const QUALITY=["Thường","Lam","Tím","Cam"]
const MULT=[1.,2.,3.5,5.]
const UNLOCK=[3,6,10,-1,-2,-3,15,25,20,30,40,50,60,70,80,0,0,100]
# Those not tied to a stage or a feat: how each is earned. See coral.gd, owns().
const HOW={15:"Mở rương sao Ác mộng đầu tiên",16:"Thắng một trận Đại hải chiến"}
const DESC=["Đốt cụm tàu", "Đóng băng mục tiêu và tàu bên cạnh", "Quét neo quanh thân tàu, hất lệch địch", "Nổ tách thành 5 quả mìn con", "Cứ 4 giây phản lại một viên đạn địch", "Tàu yếu đầu hàng và nộp kiện", "Phóng sét qua 3 mục tiêu", "Đầu độc cả cụm", "Đâm chìm tự lấy kiện", "Trói bằng xúc tu và gây độc", "Đóng băng diện rộng", "Quạt lửa bám lâu ở phía mũi", "Tàu chìm quay lại giúp 10 giây", "Sét lan qua 7 mục tiêu", "Vảy bọc thân tàu, máu +15%", "Một lần mỗi chuyến: sắp chìm thì quay lại 3 giây", "Cá voi trồi lên húc tàu địch nhiều máu nhất", "Mỗi 8 giây một ngôi sao rơi trúng tàu nhiều máu nhất"]
# The bow sets reach and rhythm.
const BOW=["Cung vừa","Cung ngắn","Trường cung"]
const BOW_AT=[0,5,12]
const BOW_ORDER=[1,0,2]
const COST=[12,56,120,0]
const COLORS=["dc9e4a","337f96","d18a39","efa629","3bc6cf","a46b47","5cd8cf","8a9fad","ce453c","6ea6eb","e95020","5effcc","ae70df","3382cf","4db08c","eac064","fd7b35","4ed5eb","e6bd67","8b8cfa","f3f0e8","22ad7c","e2361f","d79a3c","18a39b"]
var tiers=[]
var extra=[]
var preset=[]
var fork=[0,0,0,0,0,0]
var bow=0
var arrow_grade=0
var records=[0,0,0,0]
var skins=0
var skin=0
# Flags, wakes and prow ornaments, kept the way sails are: a bit for each one bought, and the one in use. See fury/trim.gd.
const Trim=preload("res://fury/trim.gd")
var flags=0
var flag=0
var wakes=0
var wake=0
var prows=0
var prow=0
# One captain leads the whole fleet. A bit for each one hired; -1 while nobody has the helm.
const CAPTAINS=[["Lão Bạch","Năm giây không trúng đạn thì tàu hồi máu dần"],["Tay Móc","Vàng mỗi chuyến +20%"],["Bà Đồng","Kinh nghiệm tàu +25%"],["Cô Ba Lửa","Cứ tám phát pháo có một phát đau gấp đôi"],["Gió Đông","Tàu chạy nhanh hơn 8%"],["Út Nỏ","Cung thủ bắn nhanh gấp rưỡi"],["Ba Trâu","Húc tàu địch đau gấp rưỡi"],["Cụ Hải Đăng","Sét, sóng và lửa trên biển đau bớt một phần ba"],["Bảy Nhanh","Ra khơi với kỹ năng nạp sẵn"],["Tư Lưới","Đánh trùm đau hơn 12%"],["Dì Hai Bếp","Mỗi kiện hồi thêm 3% máu"],["Chín Mạng","Một lần mỗi chuyến, sắp chìm thì hồi ngay 25% máu"]]
const CAPTAIN_FEE=[0,40,40,80,80,80,40,40,80,120,40,120]
var captains=1
var captain=-1
var cycle=preload("res://fury/calendar.gd").new()
var coral
var hull=0
var left_handed=false
var sound=true
# The language, see fury/lang.gd. "english" stays for the saves and tools that ask for it.
var lang="vi"
var english:bool:
    get:return lang!="vi"
    set(v):lang="en" if v else "vi"
# Player settings. The campaign port owns them. Missing keys keep these defaults.
var volume=80
var music=60
var detail=0
var calm=-1
var seen=0
var haptics=true
# Real-money goods and the adverts of the day. See fury/market.gd.
var shop={"no_ads":false,"starter":false,"day":0,"free":0,"rounds":0,"ships":0,"coins":0,"dragon":false,"captain":false}
var kits=[[0,1,0],[2,3,1]]
var gold=0
var prints=[0,0,0,0,0,0]
var grade=[0,0,0,0,0,0]
var voyages=0
var wins=0
var path=FILE
# Two guns left the game in 2027. Saves from before count eight of them: the last one moves up, and what was put into the two
# that are gone comes back as gold, once. "refund" is what the port still has to tell about it.
const PLAN_GOLD=15
var refund=0
var moved=false
func gun_now(n):return (5 if n==7 else 0) if n>4 and moved else n
func settle_guns(f):
    moved=not f.has_section_key("dock","guns")
    if not moved:return
    var had=f.get_value("dock","prints",[])
    var rank=f.get_value("dock","grade",[])
    var worth=0
    for i in [5,6]:
        if had is Array and had.size()>i and had[i] is int:worth+=maxi(0,had[i])
        if rank is Array and rank.size()>i and rank[i] is int:
            for k in clampi(rank[i],0,3):worth+=COST[k]
    refund=mini(worth,100000)*PLAN_GOLD
    gold+=refund
var journal=preload("res://fury/journal.gd").new()
var duties=preload("res://fury/duties.gd").new()
var goals=preload("res://fury/goals.gd").new()

func campaign():
    coral=Coral.new()
    path=Coral.FILE
    kits=[]
    for i in HULLS.size():
        kits.append([0,0,-1])
        tiers.append(1)
        levels.append(1)
        xp.append(0)
        extra.append([0,0,0,0,0,0,0,-1])

func available(slot,item):
    if slot in [2,10]:return item>=0 and item<UNIQUE.size() and (coral.owns(item) if coral else item<2)
    return item>=0 and item<(GUN.size() if coral else 4) and (not coral or coral.cleared>=GUN_AT[item])

func restore():
    if not path:return
    var f=ConfigFile.new()
    if f.load(path)!=OK:return
    journal.restore(f)
    if coral:coral.restore(f)
    for key in ["gold","voyages","wins","hull"]:
        var n=f.get_value("dock",key,0)
        if n is int:set(key,maxi(0,n))
    if coral:settle_guns(f)
    # Bought ships count as owned, so the shop is read before the fleet.
    var kept=f.get_value("dock","shop",{})
    if kept is Dictionary:
        for key in shop:
            if typeof(kept.get(key))==typeof(shop[key]):shop[key]=kept[key]
    if coral:
        cycle.load_from(f)
        duties.load_from(f)
        restore_fleet(f)
        if not owned(hull):hull=0
    else:hull=mini(1,hull)
    for key in ["left_handed","sound"]:
        var value=f.get_value("dock",key,get(key))
        if value is bool:set(key,value)
    # A save from before the other languages knows only English or not.
    var spoken=f.get_value("dock","lang","")
    var old=f.get_value("dock","english") if f.has_section_key("dock","english") else null
    if spoken is String and spoken in Lang.CODES:lang=spoken
    elif old is bool:english=old
    for row in [["volume",100],["music",100],["detail",3],["calm",1],["seen",255]]:
        var n=f.get_value("settings",row[0],get(row[0]))
        if n is int:set(row[0],clampi(n,-1 if row[0]=="calm" else 0,row[1]))
    var shaking=f.get_value("settings","haptics",haptics)
    if shaking is bool:haptics=shaking
    for key in ["prints","grade","wood","eagle"]:
        var array=f.get_value("dock",key,[])
        var list=prints if key=="prints" else (grade if key=="grade" else kits[int(key=="eagle")])
        if array is Array and array.size()==8 and key in ["prints","grade"]:array=array.slice(0,5)+[array[7]]
        # Saves from the days of four guns hold shorter lists. What they hold still counts.
        if not array is Array or array.size()>list.size() or array.size()<(4 if key in ["prints","grade"] else list.size()):continue
        for i in array.size():
            if array[i] is int:
                if coral and key in ["wood","eagle"]:
                    var fitted=gun_now(array[i]) if i<2 else array[i]
                    if available(i,fitted):list[i]=fitted
                    continue
                if coral and key=="grade":
                    grade[i]=clampi(array[i],0,grade_cap())
                    continue
                var cap=10000000 if key=="prints" else (1 if key=="grade" or i==2 and key in ["wood","eagle"] else 3)
                list[i]=clampi(array[i],0,cap)
    if coral:
        goals.load_from(f,self)
        # Read last: what is earned is counted from everything above.
        for kind in [Trim.FLAG,Trim.WAKE,Trim.PROW]:
            var size=Trim.ITEMS[kind].size()
            for pair in [[BOUGHT[kind],(1<<size)-1],[WORN[kind],size-1]]:
                var n=f.get_value("fleet",pair[0],0)
                if n is int:set(pair[0],clampi(n,0,pair[1]))
            if not has_trim(kind,get(WORN[kind])):set(WORN[kind],0)

func save():
    if not path:return OK
    var f=ConfigFile.new()
    for key in ["gold","voyages","wins","hull","left_handed","sound","english","lang","prints","grade"]:
        f.set_value("dock",key,get(key))
    for key in ["volume","music","detail","calm","seen","haptics"]:f.set_value("settings",key,get(key))
    if coral:f.set_value("dock","guns",GUN.size())
    f.set_value("dock","shop",shop)
    f.set_value("dock","wood",kits[0])
    f.set_value("dock","eagle",kits[1])
    if coral:
        coral.store_state(f)
        cycle.save_to(f)
        duties.save_to(f)
        goals.save_to(f)
        for k in ["kits","extra","tiers","levels","xp","fork","arrow_grade","bow","records","preset","skins","skin","captains","captain","flags","flag","wakes","wake","prows","prow"]:
            f.set_value("fleet",k,get(k))
    f.set_value("journal","entries",journal.entries)
    return f.save(path)

func owned(i):
    if i<0 or i>=OPEN.size():return false
    if not coral:return i<2
    if ((int(shop.ships)>>i)&1)==1:return true
    if PREMIUM.has(i) or GOLDEN.has(i):return false
    return records[-OPEN[i]-1]>=1 if OPEN[i]<0 else coral.cleared>=OPEN[i]

const BOUGHT=["skins","flags","wakes","prows"]
const WORN=["skin","flag","wake","prow"]

# The sails came first and keep their own places in the save.
static func trim_bit(kind,n):
    return 1<<(n if kind else (n-2 if n<4 else n-3))

# How far an earned piece has come.
func trim_count(kind,n):
    var rule=Trim.rule(kind,n)
    if rule.is_empty() or not coral:return 0
    match rule[1]:
        "cleared":return coral.cleared
        "hunted":return goals.RUSH_SAIL if cycle.sail else goals.value(self,"rush")
    return goals.value(self,rule[1])

func has_trim(kind,n):
    if n==0:return true
    if n<0 or n>=Trim.ITEMS[kind].size():return false
    var rule=Trim.rule(kind,n)
    if rule:return trim_count(kind,n)>=rule[2]
    return (get(BOUGHT[kind])&trim_bit(kind,n))!=0

func trim_short(kind,n):
    return maxi(0,Trim.price(kind,n)-(gold if Trim.currency(kind,n)=="coin" else coral.diamonds)) if coral else 0

func buy_trim(kind,n):
    if not coral or has_trim(kind,n) or n>=Trim.ITEMS[kind].size() or Trim.rule(kind,n) or trim_short(kind,n)>0:return false
    if Trim.currency(kind,n)=="coin":gold-=Trim.price(kind,n)
    else:coral.diamonds-=Trim.price(kind,n)
    set(BOUGHT[kind],get(BOUGHT[kind])|trim_bit(kind,n))
    return true

func put_trim(kind,n):
    if not has_trim(kind,n):return false
    set(WORN[kind],n)
    return true

func has_captain(i):return i>=0 and i<CAPTAINS.size() and ((captains>>i)&1)==1

func hire_captain(i):
    if not coral or i<0 or i>=CAPTAINS.size() or has_captain(i) or coral.diamonds<CAPTAIN_FEE[i]:return false
    coral.diamonds-=CAPTAIN_FEE[i]
    captains|=1<<i
    captain=i
    return true

# Any ship not yet earned can be bought with diamonds: dearer the later it would have come.
func gem_price(i):
    if PREMIUM.has(i):return PREMIUM[i]
    return 150 if OPEN[i]<0 else int(ceil((40+2*OPEN[i])/10.))*10

func on_sale(i):
    return GOLDEN.has(i) and coral!=null and coral.cleared>=OPEN[i]

func buy_ship(i):
    if GOLDEN.has(i):
        if owned(i) or not on_sale(i) or gold<GOLDEN[i]:return false
        gold-=GOLDEN[i]
        shop.ships=int(shop.ships)|(1<<i)
        coral.inherit_kit(self,i)
        muster()
        return true
    if not coral or owned(i) or coral.diamonds<gem_price(i):return false
    coral.diamonds-=gem_price(i)
    shop.ships=int(shop.ships)|(1<<i)
    # No stage will ever fit these out, so they take the guns of the ship you sail.
    if PREMIUM.has(i):coral.inherit_kit(self,i)
    muster()
    return true

func requirement(i):
    if PREMIUM.has(i):return "Chỉ mua bằng kim cương"
    if GOLDEN.has(i):return "Mở bán sau ải %02d"%OPEN[i]
    if OPEN[i]<0:return ["Thắng với 10 cú húc mũi","Thắng khi còn dưới một phần tư máu","Thắng trùm bằng tàu 2 ô pháo","Thắng và hạ 5 tàu trong một hơi"][-OPEN[i]-1]
    return "Qua ải %02d"%OPEN[i]

func has_bow(i):return i>=0 and i<BOW.size() and (i==0 or (coral!=null and coral.cleared>=BOW_AT[i]))

func grade_cap():
    return 3 if coral and coral.cleared>=61 else (2 if coral and coral.cleared>=21 else 1)

func tier_cap():
    # The fifth tier opens ten stages early, so the last sea can be met at its own level.
    return (5 if coral.cleared>=70 else 1+int(coral.cleared/20)) if coral else 1

func price(i):
    return [0,420,1100,2400,4500,0][tiers[i]]*(.5 if tiers.max()>tiers[i] else 1.)

func tier_up(i):
    if not owned(i) or tiers[i]>=tier_cap() or gold<price(i):return false
    gold-=int(price(i))
    tiers[i]+=1
    # The new cap lets a ship that was held back join the fleet at once.
    muster()
    return true

# Ship levels, one to eighty. A tier opens the next stretch, as a breakthrough does.
# Hull and gunnery follow the level; the tier keeps guns, fittings and size.
const CAPS=[20,40,60,70,80]
var levels=[]
var xp=[]

static func life_at(i,level):
    # 3.6 times the first hull at level 80, as the fifth tier used to give.
    return roundi((300+60*LIFE[i])*(1.+.0329*(level-1)))

func health(i):
    return life_at(i,levels[i])

func level_cap(i):
    return CAPS[clampi(tiers[i],1,5)-1]

func level_need(level):
    return 40+12*level

func gain_xp(i,amount):
    var before=levels[i]
    xp[i]+=amount
    while levels[i]<level_cap(i) and xp[i]>=level_need(levels[i]):
        xp[i]-=level_need(levels[i])
        levels[i]+=1
    if levels[i]>=level_cap(i):xp[i]=0
    return levels[i]-before

# A ship behind the best one learns at half price.
func train_price(i):
    return ceili((level_need(levels[i])-xp[i])*(.5 if levels.max()>levels[i] else 1.))

func train(i):
    if not owned(i) or levels[i]>=level_cap(i) or gold<train_price(i):return false
    gold-=train_price(i)
    xp[i]=0
    levels[i]+=1
    muster()
    return true

# The fleet sails together: no ship you own is more than ten levels behind the best, up to its own cap.
func muster():
    var best=levels.max()
    for i in levels.size():
        if owned(i):levels[i]=maxi(levels[i],mini(level_cap(i),best-10))
        if levels[i]>=level_cap(i):xp[i]=0

func speed_bonus(i,t):
    return (SPEED[i]-3)*9+3*(t-1)

func upgrade(gun):
    var rank=grade[gun]
    if not available(0,gun) or rank>=grade_cap() or prints[gun]<COST[rank]:return false
    prints[gun]-=COST[rank]
    grade[gun]+=1
    return true

func gun_at(idx):
    return kits[hull][idx] if idx<2 else extra[hull][idx-2]

func guns_for(id,rank):
    var guns=kits[id].slice(0,2)
    if coral:guns.append_array(extra[id].slice(0,pairs(id,rank)*2-2))
    return guns

func active_guns():
    return guns_for(hull,tiers[hull] if coral else 1)

func apply_template():
    if not preset:return
    kits[hull]=preset[0].duplicate()
    extra[hull]=preset[1].duplicate()

func restore_fleet(f):
    for k in ["records","tiers","fork","kits","extra"]:
        var raw=f.get_value("fleet",k,[])
        var dst=get(k)
        if raw is not Array:continue
        if k=="fork" and moved and raw.size()==8:raw=raw.slice(0,5)+[raw[7]]
        for i in mini(raw.size(),dst.size()):
            if dst[i] is int:
                if raw[i] is int:dst[i]=clampi(raw[i],1 if k=="tiers" else 0,tier_cap() if k=="tiers" else 1)
            elif raw[i] is Array:
                for j in mini(raw[i].size(),dst[i].size()):
                    var v=raw[i][j]
                    if v is not int:continue
                    if k=="extra" and j in [4,5,6]:dst[i][j]=int(v==1 and coral.cleared>=[14,13,17][j-4])
                    else:
                        if j!=(2 if k=="kits" else 7):v=gun_now(v)
                        if available(j if k=="kits" else (10 if j==7 else 0),v):dst[i][j]=v
    # A save from before levels puts every ship where its voyage stands.
    var ranks=f.get_value("fleet","levels",[])
    var learnt=f.get_value("fleet","xp",[])
    for i in levels.size():
        if ranks is Array and i<ranks.size() and ranks[i] is int:levels[i]=clampi(ranks[i],1,level_cap(i))
        # A ship added since this save was written starts at level 1, like any ship not yet owned.
        elif ranks is Array and ranks.size()>=20 and i>=ranks.size():levels[i]=1
        else:levels[i]=mini(coral.cleared+1,level_cap(i))
        if learnt is Array and i<learnt.size() and learnt[i] is int:xp[i]=clampi(learnt[i],0,level_need(levels[i])-1)
    muster()
    for k in ["arrow_grade","bow","skins","skin"]:
        var n=f.get_value("fleet",k,0)
        if n is int:set(k,clampi(n,0,{"arrow_grade":grade_cap(),"bow":2,"skins":127,"skin":10}[k]))
    if not has_bow(bow):bow=0
    var mates=f.get_value("fleet","captains",1)
    if mates is int:captains=clampi(mates,0,(1<<CAPTAINS.size())-1)|1
    var mate=f.get_value("fleet","captain",-1)
    if mate is int and mate>=-1 and mate<CAPTAINS.size() and (mate<0 or has_captain(mate)):captain=mate
    var raw=f.get_value("fleet","preset",[])
    # A template from before held a third list, of barrels and aims. It is left out.
    if raw is Array and raw.size() in [2,3]:
        var valid=true
        var kept=[]
        for i in 2:
            if raw[i] is not Array or raw[i].size()!=[3,8][i]:
                valid=false
                break
            kept.append([])
            for j in raw[i].size():
                var v=raw[i][j]
                if v is not int:
                    valid=false
                    break
                if i==1 and j in [4,5,6]:valid=valid and v in [0,1]
                elif (i==0 and j==2) or (i==1 and j==7):valid=valid and (v==-1 or available(2,v))
                else:
                    v=gun_now(v)
                    valid=valid and available(0,v)
                kept[i].append(v)
        if valid:preset=kept
