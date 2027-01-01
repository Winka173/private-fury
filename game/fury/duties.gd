extends RefCounted
# Small reasons to come back to port: a gift a day for seven days, three jobs a day and three a week.
# Kinds of gift: 0 gold, 1 diamonds.
const GIFTS=[[0,300],[1,5],[0,600],[1,8],[0,1000],[1,12],[1,40]]
# What is counted, how many, and the words.
const DAILY=[["kills",25,"Hạ 25 tàu địch"],["grazes",15,"Lướt sát 15 viên đạn"],["wins",2,"Thắng 2 chuyến"],["boxes",8,"Nhặt 8 kiện đồ"],["trips",3,"Ra khơi 3 chuyến"],["gold",500,"Kiếm 500 vàng"]]
const WEEKLY=[["kills",200,"Hạ 200 tàu địch"],["wins",12,"Thắng 12 chuyến"],["kings",3,"Hạ 3 trùm biển"],["gold",5000,"Kiếm 5.000 vàng"]]
const DAY_GEMS=3
const WEEK_GEMS=10
var step=0        # the next gift of the seven
var gift_day=-1   # the day the last gift was taken
var day=-1
var week=-1
var done=[0,0,0]
var paid=[0,0,0]
var week_done=[0,0,0]
var week_paid=[0,0,0]

func roll(now):
	if now!=day:
		day=now
		done=[0,0,0]
		paid=[0,0,0]
	var w=int((now+3)/7)
	if w!=week:
		week=w
		week_done=[0,0,0]
		week_paid=[0,0,0]

# Job i of the day or of the week: the sets turn with the calendar, never the same three twice running.
func job(i,weekly=false):
	if weekly:return WEEKLY[(week+i)%WEEKLY.size()]
	return DAILY[(day+2*i)%DAILY.size()]

func have(i,weekly=false):return (week_done if weekly else done)[i]
func taken(i,weekly=false):return (week_paid if weekly else paid)[i]==1
func ready(i,weekly=false):return not taken(i,weekly) and have(i,weekly)>=job(i,weekly)[1]

# A voyage has ended: every job counts what it brought.
func tally(now,got):
	roll(now)
	for i in 3:
		done[i]=mini(job(i)[1],done[i]+int(got.get(job(i)[0],0)))
		week_done[i]=mini(job(i,true)[1],week_done[i]+int(got.get(job(i,true)[0],0)))

func claim(i,weekly=false):
	if i<0 or i>2 or not ready(i,weekly):return 0
	(week_paid if weekly else paid)[i]=1
	return WEEK_GEMS if weekly else DAY_GEMS

func gift_ready(now):return gift_day!=now

# The gift of the day, as [kind, amount], or an empty list when today's is taken.
func claim_gift(now):
	if not gift_ready(now):return []
	var gift=GIFTS[step]
	step=(step+1)%GIFTS.size()
	gift_day=now
	return gift

# How many things wait to be collected.
func waiting(now):
	roll(now)
	var n=int(gift_ready(now))
	for i in 3:n+=int(ready(i))+int(ready(i,true))
	return n

func fields():return ["step","gift_day","day","week","done","paid","week_done","week_paid"]

func save_to(f):
	for k in fields():f.set_value("duties",k,get(k))

func load_from(f):
	for k in fields():
		var value=f.get_value("duties",k,get(k))
		if value is int and get(k) is int:set(k,clampi(value,-1,GIFTS.size()-1) if k=="step" else maxi(-1,value))
		elif value is Array and get(k) is Array and value.size()==3 and value.all(func(n):return n is int):set(k,value.map(func(n):return maxi(0,n)))
	step=maxi(0,step)
