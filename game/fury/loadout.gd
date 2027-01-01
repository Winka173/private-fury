extends RefCounted

const Coral=preload("res://fury/coral.gd")
const Lang=preload("res://fury/lang.gd")
const FILE="user://fury-port-v1.cfg"
const HULLS=["Thuyền Gỗ", "Hải Ưng", "Tê Giác", "Ong Chúa", "Song Kình", "Pháo Đài", "Phi Ngư", "Thiết Giáp", "Hải Tặc", "Lôi Điểu", "Hỏa Long", "U Linh", "Dạ Xoa", "Hải Thần", "Quy Thuyền", "Đô Đốc", "Long Vương", "Cá Đao", "Nộm Rơm", "Lốc Xoáy", "Bạch Hổ", "Kỳ Lân", "Chu Tước", "Đồng Hồ", "Chợ Nổi"]
const MODEL=[8, 0, 1, 3, 5, 2, 0, 1, 3, 7, 6, 4, 3, 5, 2, 7, 6, 0, 1, 4, 1, 2, 5, 1, 3]
const ARCHERS=[2, 6, 3, 4, 5, 2, 8, 2, 4, 5, 3, 6, 5, 4, 2, 6, 3, 4, 3, 3, 4, 4, 4, 4, 3]
const LIFE=[2, 2, 5, 3, 3, 4, 1, 5, 3, 2, 3, 2, 2, 3, 5, 3, 4, 3, 3, 3, 3, 3, 3, 3, 4]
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
const NAMES=["Chắp vá", "Lướt gió", "Lao sừng", "Đàn ong", "Hộ tống", "Xoay pháo", "Rẽ sóng", "Vỏ sắt", "Cướp boong", "Gọi sấm", "Kho thuốc nổ", "Bóng ma", "Liều mạng", "Thủy triều", "Mai rùa", "Hiệu lệnh", "Long hống", "Lưỡi mạn", "Thế thân", "Bão đạn", "Vồ mồi", "Điềm lành", "Tái sinh", "Điểm chuông", "Hàng rơi"]
const SKILLS=["Kiện đầu tăng hai cấp", "Lướt sát 3 lần để bay", "Lái thẳng 2 giây để đâm xuyên tàu nhỏ", "Thả thuyền lửa mỗi 8 giây và khi khép vòng", "Hai tàu đỡ đạn và bắn khi lướt sát", "Bẻ lái gấp khai hỏa cả hai mạn", "Bẻ lái gấp lật tàu nhỏ", "Đạn vào mũi giảm nửa sát thương", "Khép vòng cướp kiện từ tàu yếu", "Khép vòng giật sét cả cụm", "Tàu chìm khi khép vòng nổ lan", "Bẻ lái ẩn mình và để bóng bắn thay", "Lướt sát bắn nhanh hơn, máu thấp gấp đôi", "Khép vòng tạo xoáy hút địch", "Lướt sát hông phản đạn", "Nạp Bão pháo nhanh gấp rưỡi", "Cứ hạ 5 tàu thì mọi tàu địch choáng", "Lướt sượt chém địch và né va chạm", "Bẻ lái để lại tàu giả phát nổ", "Khép vòng bắn tỏa mọi hướng", "Húc bằng mũi mạnh gần gấp đôi", "Vàng mỗi chuyến đi +25%", "Một lần mỗi chuyến, chìm rồi sống lại với 35% máu", "Cứ 12 giây, mọi khẩu pháo bắn thêm một loạt", "Thả hàng làm bẫy sau đuôi, vàng mỗi chuyến +15%"]
# What the salvo button adds on each hull, beside the nine shells.
const SALVO_NAMES=["Vá tàu", "Cất cánh", "Lao húc", "Vỡ tổ", "Hợp kích", "Toàn mạn", "Sóng lật", "Khiên sắt", "Cướp sạch", "Sấm rền", "Biển lửa", "Hồn thuyền", "Cuồng nộ", "Mắt xoáy", "Thu mai", "Tổng công kích", "Long hống", "Lướt chém", "Hình nhân", "Mắt bão", "Hổ gầm", "Mưa vàng", "Cánh lửa", "Ngưng giờ", "Đổ chợ"]
const SALVOS=["Bão pháo  ·  Vá lại 15% thân tàu", "Bão pháo  ·  Bay lên gần 3 giây", "Bão pháo  ·  Lao húc xuyên tàu nhỏ 2 giây", "Bão pháo  ·  Thả sáu thuyền lửa", "Bão pháo  ·  Hai tàu hộ tống bắn dồn 4 giây", "Bão pháo  ·  Nạp đầy pháo, bắn nhanh 4 giây", "Bão pháo  ·  Sóng lớn hất văng và đóng băng địch", "Bão pháo  ·  Dựng khiên 4 giây", "Bão pháo  ·  Cướp ngay mọi tàu yếu trong tầm", "Bão pháo  ·  Sét đánh sáu tàu gần nhất", "Bão pháo  ·  Đạn rơi nổ lan thành biển lửa", "Bão pháo  ·  Ẩn mình, gọi ba bóng tàu bắn thay", "Bão pháo  ·  Nạp đầy pháo, bắn nhanh 6 giây", "Bão pháo  ·  Mở xoáy nước hút địch vào chỗ đạn rơi", "Bão pháo  ·  Dựng khiên, bật ngược đạn quanh tàu", "Bão pháo  ·  Bắn hai loạt liên tiếp", "Bão pháo  ·  Làm choáng mọi tàu địch 2,5 giây", "Bão pháo  ·  Lướt nhanh, không trúng đạn 2,5 giây", "Bão pháo  ·  Thả ba tàu giả hút đạn rồi nổ", "Bão pháo  ·  Bắn tỏa 24 viên ra mọi hướng", "Bão pháo  ·  Gầm vang, địch ở gần choáng 2 giây", "Bão pháo  ·  Tàu chìm vì loạt pháo này rơi thêm vàng", "Bão pháo  ·  Rải lửa trên nước dọc hai mạn", "Bão pháo  ·  Cả trận chậm lại 3 giây, riêng tàu này thì không", "Bão pháo  ·  Hất cả khoang hàng xuống biển làm bẫy"]
const TRAITS=["Chắp vá  ·  Kiện đầu tăng hai cấp", "Lướt gió  ·  Lướt sát 3 lần để bay", "Lao sừng  ·  Lái thẳng 2 giây để đâm xuyên tàu nhỏ", "Đàn ong  ·  Thả thuyền lửa mỗi 8 giây và khi khép vòng", "Hộ tống  ·  Hai tàu đỡ đạn và bắn khi lướt sát", "Xoay pháo  ·  Bẻ lái gấp khai hỏa cả hai mạn", "Rẽ sóng  ·  Bẻ lái gấp lật tàu nhỏ", "Vỏ sắt  ·  Đạn vào mũi giảm nửa sát thương", "Cướp boong  ·  Khép vòng cướp kiện từ tàu yếu", "Gọi sấm  ·  Khép vòng giật sét cả cụm", "Kho thuốc nổ  ·  Tàu chìm khi khép vòng nổ lan", "Bóng ma  ·  Bẻ lái ẩn mình và để bóng bắn thay", "Liều mạng  ·  Lướt sát bắn nhanh hơn, máu thấp gấp đôi", "Thủy triều  ·  Khép vòng tạo xoáy hút địch", "Mai rùa  ·  Lướt sát hông phản đạn", "Hiệu lệnh  ·  Nạp Bão pháo nhanh gấp rưỡi", "Long hống  ·  Cứ hạ 5 tàu thì mọi tàu địch choáng", "Lưỡi mạn  ·  Lướt sượt chém địch và né va chạm", "Thế thân  ·  Bẻ lái để lại tàu giả phát nổ", "Bão đạn  ·  Khép vòng bắn tỏa mọi hướng", "Vồ mồi  ·  Húc bằng mũi mạnh gần gấp đôi", "Điềm lành  ·  Vàng mỗi chuyến đi +25%", "Tái sinh  ·  Một lần mỗi chuyến, chìm rồi sống lại với 35% máu", "Điểm chuông  ·  Cứ 12 giây, mọi khẩu pháo bắn thêm một loạt", "Hàng rơi  ·  Thả hàng làm bẫy sau đuôi, vàng mỗi chuyến +15%"]
const GUN=["Đại bác","Liên thanh","Pháo chùm","Súng cối","Pháo nảy","Pháo cá kiếm","Pháo bong bóng","Pháo tạc đạn"]
# Stages won before each one is found.
const GUN_AT=[0,1,11,21,26,36,46,56]
const POWER=[10.,3.,4.,22.,10.5,19.,13.,26.]
const RELOAD=[3.4,1.,3.4,6.,3.4,5.4,4.2,10.]
const REACH=[18.,14.,10.,18.,16.,18.,13.,17.]
# Nearer than this a gun cannot be laid. Speed of its shot, as the gunner leads the target.
const NEAR=[0.,0.,0.,0.,0.,0.,0.,5.]
const PACE=[15.5,21.,15.5,9.,12.5,9.,8.,8.2]
const UNIQUE=["Vòi dầu cháy","Bình sương giá","Neo Vua Hải Tặc","Thủy lôi Mẹ","Gương Tiên Cá","Cờ Đầu Lâu","Cột điện","Thùng độc","Hàm Cá Mập","Vòi Mực Kraken","Pháo sương Hải Long","Súng phun lửa Phượng Hoàng","Đèn U Linh","Đinh Ba Sấm","Vảy Leviathan","La Bàn Ngược","Ốc Tù Và","Mảnh Sao"]
const DETAILS=["Một viên thẳng","Đạn nhỏ liên tục","Năm viên hình quạt","Đạn cầu nổ lan","Nảy trên mặt nước, trúng hai tới ba tàu","Cá kiếm lặn rồi đuổi theo địch","Nhấc tàu nhỏ khỏi mặt nước","Nổ văng mảnh, mỗi mảnh nổ thêm một lần"]
const QUALITY=["Thường","Lam","Tím","Cam"]
const MULT=[1.,2.,3.5,5.]
const UNLOCK=[3,6,10,-1,-2,-3,15,25,20,30,40,50,60,70,80,0,0,100]
# Those not tied to a stage or a feat: how each is earned. See coral.gd, owns().
const HOW={15:"Mở rương sao Ác mộng đầu tiên",16:"Thắng một trận Đại hải chiến"}
const DESC=["Đốt cụm tàu","Đóng băng mục tiêu và tàu bên cạnh","Quét neo quanh thân tàu, hất lệch địch","Nổ tách thành 5 quả mìn con","Lướt sát để phản đạn","Tàu yếu đầu hàng và nộp kiện","Phóng sét qua 3 mục tiêu","Đầu độc cả cụm","Đâm chìm tự lấy kiện","Trói bằng xúc tu và gây độc","Đóng băng diện rộng","Quạt lửa bám lâu ở phía mũi","Tàu chìm quay lại giúp 10 giây","Sét lan qua 7 mục tiêu","Kiện nâng pháo tới cấp 4","Một lần mỗi chuyến: sắp chìm thì quay lại 3 giây","Cá voi trồi lên húc tàu địch nhiều máu nhất","Mỗi 8 giây một ngôi sao rơi trúng tàu nhiều máu nhất"]
const ARROW=["Tên thường","Tên móc","Tên xuyên"]
# The bow sets reach and rhythm, the arrow what it does. Any bow takes any arrow.
const BOW=["Cung thường","Cung ngắn","Trường cung"]
const BOW_AT=[0,5,12]
const BOW_ORDER=[1,0,2]
const COST=[12,56,120,0]
const COLORS=["dc9e4a","337f96","d18a39","efa629","3bc6cf","a46b47","5cd8cf","8a9fad","ce453c","6ea6eb","e95020","5effcc","ae70df","3382cf","4db08c","eac064","fd7b35","4ed5eb","e6bd67","8b8cfa","f3f0e8","22ad7c","e2361f","d79a3c","18a39b"]
var tiers=[]
var extra=[]
var tuning=[]
var preset=[]
var fork=[0,0,0,0,0,0,0,0]
var arrow=0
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
const CAPTAINS=[["Lão Bạch","Thân tàu +10%"],["Tay Móc","Vàng mỗi chuyến +20%"],["Bà Đồng","Kinh nghiệm tàu +25%"],["Cô Ba Lửa","Sát thương pháo +8%"],["Gió Đông","Tốc độ +6%"]]
const CAPTAIN_FEE=[0,40,40,80,80]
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
var prints=[0,0,0,0,0,0,0,0]
var grade=[0,0,0,0,0,0,0,0]
var voyages=0
var wins=0
var path=FILE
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
        tuning.append([0,0,0,0,0,0,0,0,0,0,0,0])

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
        # Saves from the days of four guns hold shorter lists. What they hold still counts.
        if not array is Array or array.size()>list.size() or array.size()<(4 if key in ["prints","grade"] else list.size()):continue
        for i in array.size():
            if array[i] is int:
                if coral and key in ["wood","eagle"]:
                    if available(i,array[i]):list[i]=array[i]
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
    f.set_value("dock","shop",shop)
    f.set_value("dock","wood",kits[0])
    f.set_value("dock","eagle",kits[1])
    if coral:
        coral.store_state(f)
        cycle.save_to(f)
        duties.save_to(f)
        goals.save_to(f)
        for k in ["kits","extra","tiers","levels","xp","tuning","fork","arrow","arrow_grade","bow","records","preset","skins","skin","captains","captain","flags","flag","wakes","wake","prows","prow"]:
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
        "season":return int(cycle.sail)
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
    if OPEN[i]<0:return ["Thắng với 5 vòng","Thắng với 30 lướt sát","Thắng trùm bằng tàu 2 ô pháo","Hạ 5 tàu trong một vòng"][-OPEN[i]-1]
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
    tuning[hull]=preset[2].duplicate()

func restore_fleet(f):
    for k in ["records","tiers","fork","kits","extra","tuning"]:
        var raw=f.get_value("fleet",k,[])
        var dst=get(k)
        if raw is not Array:continue
        for i in mini(raw.size(),dst.size()):
            if dst[i] is int:
                if raw[i] is int:dst[i]=clampi(raw[i],1 if k=="tiers" else 0,tier_cap() if k=="tiers" else 1)
            elif raw[i] is Array:
                for j in mini(raw[i].size(),dst[i].size()):
                    var v=raw[i][j]
                    if v is not int:continue
                    if k=="tuning":dst[i][j]=clampi(v,0,2) if coral.cleared>=31 else 0
                    elif k=="extra" and j in [4,5,6]:dst[i][j]=int(v==1 and coral.cleared>=[14,13,17][j-4])
                    elif available(j if k=="kits" else (10 if j==7 else 0),v):dst[i][j]=v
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
    for k in ["arrow","arrow_grade","bow","skins","skin"]:
        var n=f.get_value("fleet",k,0)
        if n is int:set(k,clampi(n,0,{"arrow":2 if coral.cleared>=43 else (1 if coral.cleared>=16 else 0),"arrow_grade":grade_cap(),"bow":2,"skins":127,"skin":10}[k]))
    if not has_bow(bow):bow=0
    var mates=f.get_value("fleet","captains",1)
    if mates is int:captains=clampi(mates,0,31)|1
    var mate=f.get_value("fleet","captain",-1)
    if mate is int and mate>=-1 and mate<CAPTAINS.size() and (mate<0 or has_captain(mate)):captain=mate
    var raw=f.get_value("fleet","preset",[])
    if raw is Array and raw.size()==3:
        var valid=true
        for i in 3:
            if raw[i] is not Array or raw[i].size()!=[3,8,12][i]:
                valid=false
                break
            for j in raw[i].size():
                var v=raw[i][j]
                if v is not int:valid=false
                elif i==2:valid=valid and v in [0,1,2]
                elif i==1 and j in [4,5,6]:valid=valid and v in [0,1]
                elif (i==0 and j==2) or (i==1 and j==7):valid=valid and (v==-1 or available(2,v))
                else:valid=valid and available(0,v)
        if valid:preset=raw
