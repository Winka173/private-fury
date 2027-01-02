extends RefCounted

# Each stop sets a coastline, orientation, enemy interval, blueprint focus
# and ordered encounters. All numbers are provisional for playtesting.
const FILE="user://fury-coral-v1.cfg"
enum { WRECK, GOLD, CONVOY, CYCLONE, POWDER }
const EVENTS=["Tàu mắc cạn","Tàu kho báu","Đoàn buôn","Mắt xoáy","Kho thuốc súng"]
const ROUTES=[
    ["Cửa vịnh",1,.12,8.0,0,[WRECK,GOLD]],
    ["Bãi cát vàng",3,.85,7.8,1,[GOLD,WRECK]],
    ["Bến dầu",2,1.32,7.5,0,[CONVOY,POWDER]],
    ["Đường buôn",6,2.01,7.1,1,[GOLD,CONVOY]],
    ["Eo gió",5,2.48,6.9,0,[CYCLONE,WRECK]],
    ["Rạn sương",4,.37,6.7,1,[WRECK,CYCLONE]],
    ["Hạm đội đỏ",2,3.71,6.5,0,[POWDER,CONVOY]],
    ["Lạch ngầm",5,4.33,6.2,1,[CYCLONE,GOLD]],
    ["Tiền đồn",6,5.73,6.0,0,[CONVOY,CYCLONE]],
    ["Vua Hải Tặc",3,3.45,5.9,1,[GOLD,POWDER,CONVOY]],
    ["Cánh buồm lạ",4,1.280,6.70,0,[CONVOY,POWDER]],
    ["Bãi xương",3,3.680,6.58,1,[CYCLONE,GOLD]],
    ["Lạch cá kiếm",2,6.079,6.46,2,[POWDER,CYCLONE]],
    ["Sườn đá",1,2.199,6.34,0,[WRECK,GOLD]],
    ["Đảo sấm",6,4.599,6.22,1,[GOLD,CYCLONE]],
    ["Cửa hẹp",5,0.719,6.10,2,[CONVOY,WRECK]],
    ["Mũi săn",4,3.119,5.98,0,[CYCLONE,CONVOY]],
    ["Bến hoang",3,5.519,5.86,1,[POWDER,WRECK]],
    ["Biển đỏ",2,1.639,5.74,2,[WRECK,CONVOY]],
    ["Cá Mập Khổng Lồ",1,4.039,5.62,0,[GOLD,POWDER,GOLD]],
    ["Gió đổi chiều",1,0.159,6.60,3,[POWDER,CONVOY]],
    ["Vành đai thép",6,2.559,6.48,0,[WRECK,POWDER]],
    ["Đảo tổ ong",5,4.959,6.36,1,[GOLD,CONVOY]],
    ["Dòng song sinh",4,1.079,6.24,2,[CONVOY,POWDER]],
    ["Đầm độc",3,3.479,6.12,3,[CYCLONE,GOLD]],
    ["Vách chắn",2,5.879,6.00,0,[POWDER,CYCLONE]],
    ["Trạm pháo",1,1.999,5.88,1,[WRECK,GOLD]],
    ["Sóng chéo",6,4.399,5.76,2,[GOLD,CYCLONE]],
    ["Vòng xoáy",5,0.519,5.64,3,[CONVOY,WRECK]],
    ["Kraken",4,2.919,5.52,0,[CYCLONE,CONVOY,POWDER]],
    ["Cảng tuyết",4,5.319,6.50,2,[GOLD,WRECK]],
    ["Lưỡi băng",3,1.439,6.38,3,[CONVOY,CYCLONE]],
    ["Thung lũng trắng",2,3.839,6.26,0,[CYCLONE,WRECK]],
    ["Đảo kính",1,6.239,6.14,1,[POWDER,CONVOY]],
    ["Băng trôi",6,2.359,6.02,2,[WRECK,POWDER]],
    ["Cực quang",5,4.759,5.90,3,[GOLD,CONVOY]],
    ["Hồ sâu",4,0.879,5.78,0,[CONVOY,POWDER]],
    ["Cửa bắc",3,3.278,5.66,1,[CYCLONE,GOLD]],
    ["Răng rồng",2,5.678,5.54,2,[POWDER,CYCLONE]],
    ["Hải Long Băng",1,1.798,5.42,3,[WRECK,GOLD,CYCLONE]],
    ["Bãi tro",1,4.198,6.40,1,[CYCLONE,POWDER]],
    ["Đá nóng",6,0.318,6.28,2,[POWDER,GOLD]],
    ["Lưỡi xuyên",5,2.718,6.16,3,[WRECK,CYCLONE]],
    ["Vịnh lửa",4,5.118,6.04,0,[GOLD,WRECK]],
    ["Dung nham",3,1.238,5.92,1,[CONVOY,CYCLONE]],
    ["Sông lưu huỳnh",2,3.638,5.80,2,[CYCLONE,WRECK]],
    ["Bến than",1,6.038,5.68,3,[POWDER,CONVOY]],
    ["Rừng cột đá",6,2.158,5.56,0,[WRECK,POWDER]],
    ["Tổ lửa",5,4.558,5.44,1,[GOLD,CONVOY]],
    ["Phượng Hoàng Lửa",4,0.678,5.32,2,[CONVOY,POWDER,GOLD]],
    ["Sương xám",4,3.078,6.30,0,[WRECK,CONVOY]],
    ["Cảng câm",3,5.478,6.18,1,[GOLD,POWDER]],
    ["Tháp đổ",2,1.598,6.06,2,[CONVOY,GOLD]],
    ["Con tàu mất tích",1,3.998,5.94,3,[CYCLONE,POWDER]],
    ["Vầng trăng khuyết",6,0.118,5.82,0,[POWDER,GOLD]],
    ["San hô đen",5,2.518,5.70,1,[WRECK,CYCLONE]],
    ["Đèn lạc",4,4.918,5.58,2,[GOLD,WRECK]],
    ["Vịnh quên",3,1.038,5.46,3,[CONVOY,CYCLONE]],
    ["Nghĩa địa tàu",2,3.438,5.34,0,[CYCLONE,WRECK]],
    ["Chiến Hạm U Linh",1,5.838,5.22,1,[POWDER,CONVOY,POWDER]],
    ["Trụ đá",1,1.958,6.20,3,[CONVOY,WRECK]],
    ["Đền sóng",6,4.358,6.08,0,[CYCLONE,CONVOY]],
    ["Mạch vàng",5,0.477,5.96,1,[POWDER,WRECK]],
    ["Cổng ngọc",4,2.877,5.84,2,[WRECK,CONVOY]],
    ["Tháp triều",3,5.277,5.72,3,[GOLD,POWDER]],
    ["Hành lang đá",2,1.397,5.60,0,[CONVOY,GOLD]],
    ["Cầu nước",1,3.797,5.48,1,[CYCLONE,POWDER]],
    ["Bến vương miện",6,6.197,5.36,2,[POWDER,GOLD]],
    ["Điện sâu",5,2.317,5.24,3,[WRECK,CYCLONE]],
    ["Hải Thần",4,4.717,5.12,0,[GOLD,WRECK,CONVOY]],
    ["Tầng tối",4,0.837,6.10,2,[POWDER,CYCLONE]],
    ["Vách vực",3,3.237,5.98,3,[WRECK,GOLD]],
    ["Dòng ngược",2,5.637,5.86,0,[GOLD,CYCLONE]],
    ["Rãnh đen",1,1.757,5.74,1,[CONVOY,WRECK]],
    ["Thềm sâu",6,4.157,5.62,2,[CYCLONE,CONVOY]],
    ["Màn đêm",5,0.277,5.50,3,[POWDER,WRECK]],
    ["Nanh biển",4,2.677,5.38,0,[WRECK,CONVOY]],
    ["Đáy đại dương",3,5.077,5.26,1,[GOLD,POWDER]],
    ["Bình minh cuối",2,1.197,5.14,2,[CONVOY,GOLD]],
    ["Leviathan",1,3.597,5.02,3,[CYCLONE,POWDER,GOLD]],
    ["Bờ sao rơi",3,0.418,6.00,0,[GOLD,WRECK]],
    ["Vệt sáng đầu",5,2.818,5.88,1,[CONVOY,CYCLONE]],
    ["Đài thiên văn",2,5.218,5.76,2,[WRECK,POWDER]],
    ["Rạn phát sáng",6,1.338,5.64,3,[CYCLONE,GOLD]],
    ["Sứa Chúa",4,3.738,5.52,0,[CONVOY,WRECK,POWDER]],
    ["Hố thiên thạch",1,6.138,5.40,1,[POWDER,CONVOY]],
    ["Dòng ngân hà",5,2.258,5.28,2,[GOLD,CYCLONE]],
    ["Lưới sao",3,4.658,5.16,3,[WRECK,CONVOY]],
    ["Đảo biết bơi",6,0.778,5.04,0,[CYCLONE,POWDER]],
    ["Rùa Đảo",2,3.178,4.92,1,[GOLD,CONVOY,WRECK]],
    ["Cửa trời",3,0.212,5.70,0,[WRECK,GOLD]],
    ["Bãi mây",5,2.612,5.60,1,[CYCLONE,CONVOY]],
    ["Ba hồi chuông",1,5.012,5.50,2,[POWDER,WRECK]],
    ["Cầu sao gãy",6,1.132,5.40,3,[GOLD,CYCLONE]],
    ["Bọ Cạp Thiên Yết",4,3.532,5.30,0,[WRECK,CONVOY,POWDER]],
    ["Chòm sao vắng",2,5.932,5.20,1,[CONVOY,GOLD]],
    ["Vùng nửa tối",5,2.052,5.12,2,[POWDER,CYCLONE]],
    ["Mười vết cháy",3,4.452,5.04,3,[GOLD,CONVOY]],
    ["Rìa nhật thực",6,0.572,4.96,0,[CYCLONE,POWDER]],
    ["Kẻ Nuốt Sao",2,2.972,4.90,1,[WRECK,GOLD,CONVOY]],
    ["Cổ chai",4,5.372,5.60,0,[WRECK,GOLD]],
    ["Cây cọ giấy",3,1.492,5.52,1,[CONVOY,CYCLONE]],
    ["Nhà thờ Đê Khâu",6,3.892,5.44,2,[POWDER,WRECK]],
    ["Que diêm cuối",1,0.012,5.36,3,[GOLD,CONVOY]],
    ["Con Tàu Mô Hình",5,2.412,5.28,0,[WRECK,CYCLONE,GOLD]],
    ["Nước cờ bỏ dở",2,4.812,5.20,1,[CONVOY,POWDER]],
    ["Chiếc đồng hồ ngủ",4,0.932,5.12,2,[CYCLONE,GOLD]],
    ["Chìa khóa không cửa",6,3.332,5.04,3,[WRECK,CONVOY]],
    ["Con mắt sau kính",3,5.732,4.96,0,[POWDER,CYCLONE]],
    ["Nhà Sưu Tầm",5,1.852,4.90,1,[GOLD,WRECK,CONVOY]],
    ["Nét bút đầu tiên",3,4.252,5.60,2,[CONVOY,GOLD]],
    ["Mép giấy quăn",1,0.372,5.52,3,[WRECK,CYCLONE]],
    ["Hoa gió cũ",6,2.772,5.44,0,[POWDER,CONVOY]],
    ["Lọ mực đổ",4,5.172,5.36,1,[GOLD,WRECK]],
    ["Quái Vật Lề Giấy",2,1.292,5.28,2,[CYCLONE,CONVOY,GOLD]],
    ["Nếp gấp giữa trang",5,3.692,5.20,3,[WRECK,POWDER]],
    ["Rừng chép tay",3,6.092,5.12,0,[CONVOY,GOLD]],
    ["Vệt tẩy trắng",1,2.212,5.04,1,[CYCLONE,WRECK]],
    ["Góc giấy cháy",6,4.612,4.96,2,[POWDER,CONVOY]],
    ["Người Vẽ Hải Đồ",4,0.732,4.90,3,[GOLD,CYCLONE,CONVOY]]
]
const GIFTS=["Liên thanh","Hải Ưng","Vòi dầu cháy","+4 bản vẽ Liên thanh","+4 bản vẽ Đại bác","Bình sương giá","+6 bản vẽ Đại bác","+6 bản vẽ Liên thanh","+8 bản vẽ Đại bác","Neo Vua Hải Tặc",
    "Pháo chùm","Tê Giác","Phao mồi","Pháo mũi","Cột điện","+6 bản vẽ Pháo chùm","Buồm dày","+6 bản vẽ Liên thanh","+6 bản vẽ Pháo chùm","Hàm Cá Mập",
    "Súng cối","+7 bản vẽ Đại bác","Ong Chúa","Song Kình","Thùng độc","Pháo nảy","Pháo Đài","+7 bản vẽ Pháo chùm","+7 bản vẽ Pháo nảy","Vòi Mực Kraken",
    "+8 bản vẽ Pháo chùm","+8 bản vẽ Súng cối","+8 bản vẽ Đại bác","+8 bản vẽ Pháo nảy","+8 bản vẽ Pháo chùm","+8 bản vẽ Súng cối","+8 bản vẽ Đại bác","+8 bản vẽ Pháo nảy","+8 bản vẽ Pháo chùm","Pháo sương Hải Long",
    "+9 bản vẽ Liên thanh","+9 bản vẽ Pháo chùm","+9 bản vẽ Pháo nảy","+9 bản vẽ Đại bác","+9 bản vẽ Pháo nảy","Pháo tạc đạn","+9 bản vẽ Súng cối","+9 bản vẽ Đại bác","+9 bản vẽ Pháo tạc đạn","Súng phun lửa Phượng Hoàng",
    "+10 bản vẽ Đại bác","+10 bản vẽ Liên thanh","+10 bản vẽ Pháo nảy","+10 bản vẽ Pháo tạc đạn","+10 bản vẽ Đại bác","+10 bản vẽ Liên thanh","+10 bản vẽ Pháo tạc đạn","+10 bản vẽ Pháo nảy","+10 bản vẽ Pháo tạc đạn","Đèn U Linh",
    "Phẩm Cam và nhánh súng","+11 bản vẽ Pháo tạc đạn","+11 bản vẽ Pháo nảy","+11 bản vẽ Pháo tạc đạn","+11 bản vẽ Súng cối","+11 bản vẽ Đại bác","+11 bản vẽ Pháo tạc đạn","+11 bản vẽ Pháo nảy","+11 bản vẽ Súng cối","Đinh Ba Sấm",
    "+12 bản vẽ Pháo chùm","+12 bản vẽ Pháo tạc đạn","+12 bản vẽ Pháo nảy","+12 bản vẽ Pháo tạc đạn","+12 bản vẽ Pháo chùm","+12 bản vẽ Súng cối","+12 bản vẽ Pháo nảy","+12 bản vẽ Pháo tạc đạn","+12 bản vẽ Pháo chùm","Vảy Leviathan và Biển Vô Tận",
    "+13 bản vẽ Đại bác","+13 bản vẽ Pháo tạc đạn","+13 bản vẽ Pháo nảy","+13 bản vẽ Súng cối","+13 bản vẽ Đại bác","+13 bản vẽ Liên thanh","+13 bản vẽ Pháo tạc đạn","+13 bản vẽ Pháo nảy","+13 bản vẽ Đại bác","+13 bản vẽ Liên thanh",
    "+14 bản vẽ Pháo nảy","+14 bản vẽ Pháo tạc đạn","+14 bản vẽ Pháo chùm","+14 bản vẽ Súng cối","+14 bản vẽ Đại bác","+14 bản vẽ Pháo nảy","+14 bản vẽ Pháo chùm","+14 bản vẽ Pháo tạc đạn","+14 bản vẽ Đại bác","Mảnh Sao và Buồm Sao Mẹ",
    "+15 bản vẽ Đại bác","+15 bản vẽ Pháo nảy","+15 bản vẽ Pháo tạc đạn","+15 bản vẽ Súng cối","+15 bản vẽ Pháo tạc đạn","+15 bản vẽ Pháo nảy","+15 bản vẽ Pháo chùm","+15 bản vẽ Pháo tạc đạn","+15 bản vẽ Đại bác","Mũi Nút Chai",
    "+16 bản vẽ Pháo chùm","+16 bản vẽ Pháo nảy","+16 bản vẽ Pháo tạc đạn","+16 bản vẽ Pháo tạc đạn","+16 bản vẽ Pháo chùm","+16 bản vẽ Pháo nảy","+16 bản vẽ Đại bác","+16 bản vẽ Pháo tạc đạn","+16 bản vẽ Pháo nảy","Sóng Nét Mực"]
# Stages whose crates hold plans for one of the two later guns instead of the gun in ROUTES. The voyage itself is the same.
const SEAM={28:4,33:4,37:4,42:4,44:4,52:4,57:4,62:4,67:4,72:4,76:4,82:4,87:4,90:4,95:4,101:4,105:4,111:4,115:4,118:4,48:5,53:5,56:5,58:5,61:5,63:5,66:5,71:5,73:5,77:5,81:5,86:5,91:5,97:5,102:5,104:5,107:5,112:5,113:5,117:5}
static func focus(stop):return SEAM.get(stop,ROUTES[stop][4])
# What a crate with this gun in it pays in plans.
static func plan(stop,gun):return focus(stop) if stop>=0 and gun==ROUTES[stop][4] else gun
# One gun after another, of those the captain has.
static func turn(port,n):
    var have=range(port.GUN.size()).filter(func(i):return i<4 or port.available(0,i))
    return have[n%have.size()]
# The kinds of fury/foes.gd each sea brings besides its own fleet, in turn. Every sea shows
# one or two for the first time. The first stage of a sea starts with the first in its row; "from" in foes.gd holds back the other.
const FOES=[["flyer"],["croc","flyer"],["miner","volt","croc"],["whaler","breaker","miner"],["mortar","spitter","whaler"],["lantern","volt","whaler","miner"],["ray","siren","mortar"],["eel","angler","ray","breaker"],["comet","spitter","eel","whaler","ray"],
    ["owl","comet","chime","ray","breaker","eel","flyer","volt","siren","lantern","mortar","angler","whaler","spitter","miner","croc"],
    ["paper","tin","chime","ray","comet","volt","breaker","flyer","eel","mortar","siren","whaler"],
    ["squid","kite","paper","tin","chime","ray","comet","volt","breaker","flyer","mortar","eel"]]
# The end of the chart. What opens at the end of the eighth sea (GATE) stays there.
const STAGES=120
const GATE=80
# From the Starfall Sea on every sea has a second ruler half way. The first nine rulers are counted by sea, the others
# after them in the order they were added: the Jellyfish Queen, the Star Scorpion, the Star Eater, the Model Ship,
# the Collector, the Margin Beast, the Chartmaker. A new sea adds two lines to LAIRS, two numbers to MEETING and two models to FIGURES; the rest follows.
const MID_KING=84
const QUEEN=9
const LAIRS={9:84,10:94,11:99,12:104,13:109,14:114,15:119}
const KINGS=16
# In the order they are met.
const MEETING=[0,1,2,3,4,5,6,7,9,8,10,11,12,13,14,15]
# Each of them standing still, in the order of the rulers: for the poster, the lawn and the icons.
const FIGURES=["tier_corsair_5","titan0","titan1","titan2","titan3","tier_ghost_5","titan4","titan5","titan7","titan6","titan8","titan9","tier_model_5","jar_bust","titan11","chart_bust"]
static func is_boss(stop):return stop%10==9 or stop in LAIRS.values()
static func king_of(stop):
    for king in LAIRS:
        if LAIRS[king]==stop:return king
    return int(stop/10)
static func lair(king):return LAIRS.get(king,king*10+9)
# The medal of a sea belongs to the ruler at its end. Rulers half way carry none.
static func medal_of(king):return int(lair(king)/10) if lair(king)%10==9 else -1
const BOOK=preload("res://logbook.gd")
const WATER=["Vùng nước êm","Gió ngược · tàu truy đuổi","Bão · đoàn hộ vệ","Băng trôi · giáp dày","Tro nóng · hỏa lực kép","Sương mù · phục kích","Thủy triều · tàu sửa chữa","Dòng xiết · hỏa lực ba lớp","Đêm sao rơi · tránh vệt sáng","Mây bình minh · ở ngoài bóng tối","Chai bị nghiêng · quay mũi vào sóng","Ngòi bút vẽ trước mũi tàu · tránh nét mực"]
const BOSS_GIFT=[2,8,9,10,11,12,13,14]
const PARTS=[["Đuôi","Pháo","Mũi"],["Đuôi","Vây","Hàm"],["Vòi","Mắt","Mỏ"],["Đuôi","Vảy","Sừng"],["Cánh","Lõi","Mỏ"],["Đuôi","Đèn","Mũi"],["Sóng","Giáp","Đinh ba"],["Đuôi","Lõi","Hàm"]]
const FEATS=["Húc 5 lần bằng mũi tàu","Tung 10 Bão pháo","Hạ 3 tàu kho báu"]
const GOALS=[5,10,3]
const REWARDS=["Thủy lôi Mẹ","Gương Tiên Cá","Cờ Đầu Lâu"]
var cleared=0
var selected=0
var losses=0
var lost_at=-1
var diamonds=0
var crowns=0
var medals=per_sea()
var daily_day=-1
var daily_best=0
var daily_wins=0
var depth=0
var feats=[0,0,0]
# Stages won again at the harder mark, one flag a stage.
var elite=[]
const ELITE_GEMS=[2,6]
# Best time (seconds) at each of the three fortresses, zero while it stands. Rulers beaten and time of the short and the long hunt, and the week each was last paid in full.
var fort_best=[0,0,0]
var hunt_best=[0,0,0,0]
var hunt_week=[-1,-1]
# Best time at each of the three sea battles, zero until won, and the day each last paid its daily reward.
var fleet_best=[0,0,0]
var fleet_day=[-1,-1,-1]

# --- the three tiers of a stage ---------------------------------------------------
# The same stages three times over: as they are, fifteen levels harder, thirty levels harder.
# A tier of a sea opens when all ten of its stages are won on the tier below.
# Nightmare has two rules of its own: crates do not mend the hull, and a crowned ship comes in every leg.
const GRADES=["Bình thường","Tinh anh","Ác mộng"]
const GRADE_RUN=["story","elite","night"]
const GRADE_LEVEL=[0,15,30]
const NIGHT_GEMS=[3,8]
const NIGHT_RULE=["Kiện đồ không vá thân tàu","Mỗi chặng thêm một tàu tinh nhuệ"]
const GRADE_LOCK=["","Thắng đủ 10 ải Bình thường ở vùng này để mở Tinh anh","Thắng đủ 10 ải Tinh anh ở vùng này để mở Ác mộng"]
# One star each, kept for good once earned. They need not come from the same voyage.
const STAR=["Thắng ải","Thân tàu quá nửa","Không cứu hộ"]
# A chest for every ten stars of one sea on one tier, as [kind, amount]: 0 gold, 1 diamonds.
const CHEST=[[[0,300],[1,2],[1,4]],[[0,500],[1,3],[1,6]],[[0,800],[1,4],[1,8]]]
var stars=[]         # tier -> stage -> three bits
var chests=[]        # tier -> sea -> three bits

static func per_sea():
    var row=[]
    row.resize(int(STAGES/10))
    row.fill(0)
    return row

static func grade_of(kind):return maxi(0,GRADE_RUN.find(kind))
static func grade_gems(grade,stop):return [0,ELITE_GEMS[int(is_boss(stop))],NIGHT_GEMS[int(is_boss(stop))]][grade]

func won_at(grade,stop):
    if grade==0:return stop<cleared
    return elite[stop]==1 if grade==1 else stars[2][stop]&1==1

# A win always holds the first star, also one from before there were stars.
func star_bits(grade,stop):return stars[grade][stop]|int(won_at(grade,stop))

func star_count(grade,stop):
    var bits=star_bits(grade,stop)
    return (bits&1)+(bits>>1&1)+(bits>>2&1)

func sea_stars(grade,sea):
    var n=0
    for i in 10:n+=star_count(grade,sea*10+i)
    return n

func sea_wins(grade,sea):
    return range(sea*10,sea*10+10).filter(func(i):return won_at(grade,i)).size()

func grade_open(grade,sea):return grade==0 or sea_wins(grade-1,sea)==10

# What was won before the tiers were opened sea by sea can still be sailed again.
func can_sail(grade,stop):
    if stop<0 or stop>=STAGES:return false
    if grade==0:return stop<=cleared
    return grade_open(grade,int(stop/10)) or won_at(grade,stop)

func all_stars():
    var n=0
    for grade in 3:
        for i in STAGES:n+=star_count(grade,i)
    return n

# Stages with all three stars, each tier counted for itself.
func full_stars():
    var n=0
    for grade in 3:
        for i in STAGES:n+=int(star_bits(grade,i)==7)
    return n

func chest_taken(grade,sea,k):return chests[grade][sea]>>k&1==1
func chest_ready(grade,sea,k):return not chest_taken(grade,sea,k) and sea_stars(grade,sea)>=10*(k+1)
func chests_waiting(grade,sea):return range(3).filter(func(k):return chest_ready(grade,sea,k)).size()

# Opens every chest of this sea that is earned. Returns what was inside.
func open_chests(port,grade,sea):
    var got=[0,0]
    for k in 3:
        if not chest_ready(grade,sea,k):continue
        chests[grade][sea]|=1<<k
        var prize=CHEST[grade][k]
        got[prize[0]]+=prize[1]
    port.gold+=got[0]
    diamonds+=got[1]
    return got

# After a voyage: the stars it earned, and the prize of a first win on the two higher tiers.
func grade_voyage(g,won):
    var r=g.r
    var grade=grade_of(r.kind)
    r.star_was=star_bits(grade,r.stop)
    r.star_now=0
    if not won:return
    r.star_now=1|(2 if g.player.hp*2>g.player.max else 0)|(0 if r.get("revived",false) else 4)
    var first=not won_at(grade,r.stop)
    stars[grade][r.stop]|=r.star_now
    if grade==0 or not first:return
    if grade==1:elite[r.stop]=1
    var gems=grade_gems(grade,r.stop)
    diamonds+=gems
    r.gifts.append("+%d kim cương"%gems)

func restore_grades(file):
    for row in [["stars",stars],["chests",chests]]:
        var kept=file.get_value("coral",row[0],[])
        if not kept is Array:continue
        for grade in mini(3,kept.size()):
            if not kept[grade] is Array:continue
            for i in mini(row[1][grade].size(),kept[grade].size()):
                if kept[grade][i] is int:row[1][grade][i]=kept[grade][i]&7

func _init():
    elite.resize(STAGES)
    elite.fill(0)
    for grade in 3:
        stars.append([])
        stars[grade].resize(STAGES)
        stars[grade].fill(0)
        chests.append(per_sea())

func restore(file):
    for key in ["cleared","selected","losses","lost_at","diamonds","crowns","daily_day","daily_best","daily_wins","depth"]:
        var n=file.get_value("coral",key,get(key))
        if n is int:set(key,clampi(n,-1 if key in ["lost_at","daily_day"] else 0,281474976710655))
    cleared=mini(cleared,STAGES)
    selected=mini(selected,mini(STAGES-1,cleared))
    var saved=file.get_value("coral","medals",[])
    # Saves from the days of eight or nine seas hold shorter lists. What they hold still counts.
    if saved is Array and saved.size()>=8:
        for i in mini(medals.size(),saved.size()):
            if saved[i] is int:medals[i]=saved[i]
    medals[0]=crowns
    var marks=file.get_value("coral","elite",[])
    if marks is Array and marks.size()>=80:
        for i in mini(STAGES,marks.size()):
            if marks[i] is int:elite[i]=clampi(marks[i],0,1)
    restore_grades(file)
    for key in ["fort_best","hunt_best","hunt_week","fleet_best","fleet_day"]:
        var kept=file.get_value("coral",key,[])
        var mine=get(key)
        if kept is Array and kept.size()==mine.size():
            for i in kept.size():
                if kept[i] is int:mine[i]=maxi(-1 if key in ["hunt_week","fleet_day"] else 0,kept[i])
    var progress=file.get_value("coral","feats",[])
    if progress is Array and progress.size()==3:
        for i in 3:
            if progress[i] is int:feats[i]=clampi(progress[i],0,GOALS[i])

func store_state(file):
    file.set_value("coral","medals",medals)
    for key in ["cleared","selected","losses","lost_at","diamonds","crowns","daily_day","daily_best","daily_wins","depth","feats","elite","stars","chests","fort_best","hunt_best","hunt_week","fleet_best","fleet_day"]:
        file.set_value("coral",key,get(key))

func owns(item):
    if item<0:return true
    if item<3:return cleared>=[3,6,10][item]
    if item<6:return feats[item-3]>=GOALS[item-3]
    # The first star chest opened on Nightmare, and the first sea battle won.
    if item==15:return chests[2].any(func(bits):return bits>0)
    if item==16:return fleet_best.any(func(t):return t>0)
    if item==17:return cleared>=100
    return item<15 and cleared>=[15,25,20,30,40,50,60,70,80][item-6]

func crown(zone,hull):
    return 1<<hull

func today():
    return int(Time.get_unix_time_from_system()/86400.)

func title():
    if daily_wins>=30:return "Chúa Tể Đại Dương"
    if daily_wins>=7:return "Chinh Phục Bảy Biển"
    return "Hoa Tiêu" if daily_wins else ""

func special(g,won):
    var r=g.r
    if r.kind=="day":
        if r.day<daily_day:return
        if daily_day!=r.day:
            daily_day=r.day
            daily_best=0
        var first=daily_best<10000
        var score=mini(9999,r.kills*40+r.boxes*20+r.salvos*60+int(r.time))+(10000 if won else 0)
        daily_best=maxi(score,daily_best)
        r.score=score
        if won and first:
            daily_wins+=1
            if daily_wins in [1,7,30]:r.gifts.append(title())
            r.gold+=120
            r.blue[r.stop%4]+=6
        r.gifts.append("Điểm %d  ·  Kỷ lục %d"%[score,daily_best])
    elif r.has("rulers"):g.chase.settle(g,self,won)
    elif r.has("siege"):g.siege.settle_up(g,self,won)
    elif r.has("armada"):g.armada.settle_up(g,self,won)
    elif r.kind=="deep":
        if r.floor-1>depth:
            if depth<5 and r.floor>5:r.gifts.append("Mở buồm Ánh Trăng")
            depth=r.floor-1
        r.gifts.append("Vượt %d tầng  ·  Kỷ lục %d"%[r.floor-1,depth])


func gift(level):
    var text=GIFTS[level]
    if level+1 in [18,20,34,45,48,55,60,70,75,80]:
        text+="  ·  "+{18:"Thiết Giáp",20:"Hải Tặc",34:"Lôi Điểu",45:"Hỏa Long",48:"Cá Đao",55:"Lốc Xoáy",60:"U Linh",70:"Hải Thần",75:"Đô Đốc",80:"Long Vương"}[level+1]
    if level+1 in [5,12]:text+="  ·  "+{5:"Cung ngắn",12:"Trường cung"}[level+1]
    return text

const TIPS={28:"Pháo nảy trúng cả hàng tàu  ·  Săn ở ải 29",48:"Tạc đạn quét hạm đội dàn rộng  ·  Săn ở ải 49",58:"Tạc đạn quét hạm đội dàn rộng  ·  Săn ở ải 59",12:"Trường cung bắn trước khi địch tới gần  ·  Đổi ở ô Cung"}
func tip(level):
    if TIPS.has(level):return TIPS[level]
    if level>=10:
        return ["Pháo chùm chặn tàu đâm  ·  Săn ở ải 12","Súng cối phá hộ vệ  ·  Săn ở ải 21","Súng cối hạ giáp dày từ xa  ·  Săn ở ải 21","Trường cung bắn trước khi địch tới gần  ·  Đổi ở ô Cung","Liên thanh hạ phục binh  ·  Săn ở ải 2","Diệt tàu sửa trước  ·  Dùng Đèn U Linh từ ải 60","Đinh Ba Sấm trị cụm tàu  ·  Nhận ở ải 70","Rời vệt sáng trước khi sao chạm nước","Vòng qua bóng tối, đừng chạy ngang giữa","Nước rút về đâu, quay mũi về đó","Nét đứt là chỗ sắp bị tẩy, mũi tên là gió"][int(level/10)-1]
    if level==0:return "Lái ngang mục tiêu để cả hai Đại bác luân phiên bắn"
    if level<3:return "Liên thanh hạ tàu nhỏ nhanh  ·  Săn bản vẽ ở ải 2"
    if level<6:return "Vòi dầu cháy trị nhóm hộ tống  ·  Nhận ở ải 3"
    return "Bình sương giá giữ chân địch cho Đại bác  ·  Ải 6"

func inherit_kit(port,h):
    var src=port.hull
    port.kits[h]=port.kits[src].duplicate()
    port.extra[h]=port.extra[src].duplicate()
    if h==1:port.kits[h][1]=1
    for i in range(port.pairs(src,port.tiers[src])*2,6):
        port.extra[h][i-2]=port.kits[h][i%2]
    if "U" not in port.SLOTS[h]:port.extra[h][7]=-1

func settle(g,won):
    var r=g.r
    if r.contract>=0:
        g.dock.cycle.complete(g,won)
        return
    if r.kind in GRADE_RUN and r.stop>=0:grade_voyage(g,won)
    if r.kind!="story":
        special(g,won)
        return
    var level=r.stop
    var counts=[r.rams,r.salvos,r.treasures]
    for i in 3:
        var was=feats[i]
        feats[i]=mini(GOALS[i],was+counts[i])
        if was<GOALS[i] and feats[i]==GOALS[i]:r.gifts.append(REWARDS[i])
    if not won:
        losses=losses+1 if lost_at==level else 1
        lost_at=level
        return
    for i in 4:
        if not g.dock.records[i] and [r.rams>=10,g.player.hp*4<g.player.max,g.boss_trip and r.units.size()==2,r.record_streak>=5][i]:
            g.dock.records[i]=1
            inherit_kit(g.dock,[6,12,14,18][i])
            r.gifts.append(g.Dock.HULLS[[6,12,14,18][i]])
    losses=0
    lost_at=-1
    if level==cleared:
        cleared+=1
        selected=mini(STAGES-1,cleared)
        r.gifts.append(GIFTS[level])
        for i in [1,2]:
            if cleared==g.Dock.BOW_AT[i]:r.gifts.append(g.Dock.BOW[i])
        if level in [3,4,6,7,8]:r.blue[ROUTES[level][4]]+=[0,0,0,4,4,0,6,6,8,0][level]
        if level>=10 and GIFTS[level].begins_with("+"):r.blue[focus(level)]+=5+r.zone
        for i in range(1,20):
            if cleared==g.Dock.OPEN[i]:
                inherit_kit(g.dock,i)
                if g.Dock.HULLS[i] not in r.gifts:r.gifts.append(g.Dock.HULLS[i])
        for i in g.Dock.GOLDEN:
            if cleared==g.Dock.OPEN[i]:r.gifts.append("Mở bán "+g.Dock.HULLS[i])
        if level==2:
            for kit in g.dock.kits:
                if kit[2]<0:kit[2]=0
    var flag=crown(r.zone,g.dock.hull)
    if level%10==9 and not (medals[r.zone] & flag):
        medals[r.zone]|=flag
        crowns=medals[0]
        diamonds+=5
        r.blue[0]+=4
        r.blue[1]+=4
        r.gifts.append("5 kim cương và 8 bản vẽ")

func begin_event(g):
    var r=g.r
    var id=ROUTES[r.stop][5][r.stage-1]
    var pos=g.free_water(-1. if r.stage%2 else 1.)
    var focus=ROUTES[r.stop][4]
    r.prize_at=INF
    match id:
        GOLD:
            var ship=g.deploy(1,g.offshore())
            ship.bullion=r.time+30.
            ship.manifest=focus
            g.say("Tàu kho báu  ·  Hạ trong 30 giây")
        WRECK:
            r.loot.append({"id":7,"p":pos,"count":1,"dropped":r.time,"gun":focus,"plans":4,"rescue":true})
            g.signal_wave(pos,2.,"94ffdf")
            g.say("Tàu mắc cạn  ·  Cứu người để hồi 65 máu" if r.kind!="night" else "Tàu mắc cạn  ·  Cứu người để lấy bản vẽ")
        CONVOY:
            var heading=g.offshore()
            var trader=g.deploy(4,heading)
            trader.merchant=true
            trader.manifest=focus
            trader.max=roundi(45*pow(1.35,r.zone))
            trader.hp=trader.max
            for sign_x in [-1,1]:
                var escort=g.deploy(0,heading+Vector2(sign_x*3.,0.))
                escort.guard_id=trader.id
            g.say("Đoàn buôn  ·  Hạ tàu buôn để lấy 5 bản vẽ")
        CYCLONE:
            r.extra_vortex=[pos,r.time+17.,true,r.time]
            r.loot.append({"id":7,"p":pos,"count":1,"dropped":r.time,"gun":focus,"plans":5,"cache":true})
            g.say("Mắt xoáy  ·  Đưa địch vào dòng hút")
        POWDER:
            var heading=g.offshore()
            for i in 5:
                var boat=g.deploy(1,g.player.p+(heading-g.player.p).rotated((i-2)*.085))
                boat.magazine=r.time+40.
                boat.manifest=focus
            g.say("Kho thuốc súng  ·  Nổ liên hoàn 5 tàu để lấy vàng")

func current(g,dt):
    var r=g.r
    var whirl=r.extra_vortex
    if whirl==null:return
    if r.time>=whirl[1]:
        r.extra_vortex=null
        return
    var p=whirl[0]
    for e in g.enemies:
        if e.hp>0 and e.p.distance_to(p)<8.:g.entrain(e,p,dt,.57)
    # One opened by a ship grinds what it holds: the fifth number is the blow, twice a second.
    if whirl.size()>4 and r.time>=r.get("grind_at",0.):
        r.grind_at=r.time+.5
        for e in g.enemies.duplicate():
            if e.hp>0 and e.p.distance_to(p)<4.5:g.hit(e,whirl[4])
    var offset=g.player.p-p
    if whirl[2] and offset.length()<8. and not g.buff("aloft"):
        var flow=offset.orthogonal()*.34-offset*.23
        g.player.p=g.navigate(g.player,g.player.p+flow*dt)
