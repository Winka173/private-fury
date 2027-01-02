extends Node
# Google Play Games: the only script that touches it. Achievements and two leaderboards, nothing else.
# Without the plugin, without ids below, or while the player is not signed in, every call here does nothing and nothing is shown.
const Goals=preload("res://fury/goals.gd")
# Play Console ids (the "CgkI..." strings). Empty means not created yet. The list to create: tools/play_games.gd writes it.
const BADGES={
	"sea0":"CgkI9KTTxY4JEAIQAw","sea1":"CgkI9KTTxY4JEAIQBA","sea2":"CgkI9KTTxY4JEAIQBQ","sea3":"CgkI9KTTxY4JEAIQBg","sea4":"CgkI9KTTxY4JEAIQBw","sea5":"CgkI9KTTxY4JEAIQCA","sea6":"CgkI9KTTxY4JEAIQCQ","sea7":"CgkI9KTTxY4JEAIQCg","sea8":"CgkI9KTTxY4JEAIQCw","sea9":"","sea10":"","sea11":"","elite":"CgkI9KTTxY4JEAIQDA",
	"trips":"CgkI9KTTxY4JEAIQDQ","wins":"CgkI9KTTxY4JEAIQDg","kills":"CgkI9KTTxY4JEAIQDw","gold":"CgkI9KTTxY4JEAIQEA","rich":"CgkI9KTTxY4JEAIQEQ","kings":"CgkI9KTTxY4JEAIQEg","crowns":"CgkI9KTTxY4JEAIQEw","swift":"CgkI9KTTxY4JEAIQFA","hale":"CgkI9KTTxY4JEAIQFQ","fleet":"CgkI9KTTxY4JEAIQFg",
	"prize":"CgkI9KTTxY4JEAIQFw","tier":"CgkI9KTTxY4JEAIQGA","heavy":"CgkI9KTTxY4JEAIQGQ","level":"CgkI9KTTxY4JEAIQGg","grades":"CgkI9KTTxY4JEAIQGw","arrows":"CgkI9KTTxY4JEAIQHA","uniques":"CgkI9KTTxY4JEAIQHQ","awake":"CgkI9KTTxY4JEAIQHg","crew":"CgkI9KTTxY4JEAIQHw","sails":"CgkI9KTTxY4JEAIQIA",
	"graze":"CgkI9KTTxY4JEAIQIQ","graze_run":"CgkI9KTTxY4JEAIQIg","loops":"CgkI9KTTxY4JEAIQIw","loop_run":"CgkI9KTTxY4JEAIQJA","salvos":"CgkI9KTTxY4JEAIQJQ","boards":"CgkI9KTTxY4JEAIQJg","rams":"CgkI9KTTxY4JEAIQJw","boxes":"CgkI9KTTxY4JEAIQKA","calls":"CgkI9KTTxY4JEAIQKQ","treasures":"CgkI9KTTxY4JEAIQKg",
	"chains":"CgkI9KTTxY4JEAIQKw","intact":"CgkI9KTTxY4JEAIQLA","rough":"CgkI9KTTxY4JEAIQLQ","daily":"CgkI9KTTxY4JEAIQLg","day_score":"CgkI9KTTxY4JEAIQLw","deep":"CgkI9KTTxY4JEAIQMA","orders":"CgkI9KTTxY4JEAIQMQ","weekly":"CgkI9KTTxY4JEAIQMg","tickets":"CgkI9KTTxY4JEAIQMw","gifts":"CgkI9KTTxY4JEAIQNA",
	"jobs":"CgkI9KTTxY4JEAIQNQ","album":"CgkI9KTTxY4JEAIQNg",
	"stars":"","perfect":"","night":"","chimes":"","wares":"",
	"skips":"","fished":"","lifted":"","burst3":"","rewinds":"",
	# Not created on the Play Console yet.
	"rush":"","rush_full":"","forts":"","siege":"","siege_fast":"","armada":"","rescues":""}
const BOARDS={"daily":"CgkI9KTTxY4JEAIQNw","deep":"CgkI9KTTxY4JEAIQOA"}
# Play Games counts at most this many steps in one achievement.
const MOST=10000
const FILE="user://league.cfg"
var g
var fake=false       # a test switches this on: every id is there and every call is written down
var calls=[]
var plugin=null
var signed=false
var sent={}          # our id -> steps Play Games already has, as far as this phone knows
var queue=[]
var beat=0.

func badge(id):return "fake_"+id if fake else str(BADGES.get(id,""))
func board(id):return "fake_"+id if fake else str(BOARDS.get(id,""))
func configured():return fake or (BADGES.values()+BOARDS.values()).any(func(v):return v!="")
func ready():return fake or (signed and configured())
func has_badges():return ready() and (fake or BADGES.values().any(func(v):return v!=""))
func has_board(id):return ready() and board(id)!=""

func setup(game):
	g=game
	if g.test or OS.get_name()!="Android" or not configured() or not Engine.has_singleton("GodotPlayGameServices"):return
	var hub=get_node_or_null("/root/GodotPlayGameServices")
	if hub==null or hub.initialize()!=OK:return
	plugin=hub.android_plugin
	# Answers come on Android's own thread.
	plugin.userAuthenticated.connect(func(yes):call_deferred("on_signed",yes))
	# Play Games signs the player in by itself when the game opens. This only asks how that went.
	plugin.isAuthenticated()

func on_signed(yes):
	signed=yes
	queue.clear()
	if not yes:return
	recall()
	show_all()
	# Best scores made while there was no network.
	var port=g.story_port
	var story=port.coral
	score("deep",story.depth)
	if story.daily_day==story.today():score("daily",story.daily_best)

# What was sent is remembered on this phone, and everything is sent again once a week in case a call was lost.
# The plugin could tell what the account already has, but it downloads every picture each time it is asked.
func recall():
	sent.clear()
	var f=ConfigFile.new()
	if f.load(FILE)!=OK or f.get_value("league","week",-1)!=week():return
	var kept=f.get_value("league","sent",{})
	if kept is Dictionary:sent=kept

func remember():
	if fake:return
	var f=ConfigFile.new()
	f.set_value("league","week",week())
	f.set_value("league","sent",sent)
	f.save(FILE)

func week():return int(Time.get_unix_time_from_system()/604800.)

# Steps are the player's own numbers, divided by ten or more when the goal is too large for Play Games.
static func shrink(d):
	var k=1
	while d[5].back()/k>MOST:k*=10
	return k

static func steps(d):return int(d[5].back()/shrink(d))

func step(id,have):
	var d=Goals.row(id)
	if not ready() or d.is_empty() or badge(id)=="":return
	var n=mini(steps(d),int(have/shrink(d)))
	if n<=sent.get(id,0):return
	sent[id]=n
	post(["unlockAchievement",badge(id)] if steps(d)==1 else ["setAchievementSteps",badge(id),n])

func show_all():
	if not ready():return
	var port=g.story_port
	for d in Goals.DEEDS:step(d[0],port.goals.value(port,d[4]))
	remember()

func score(id,n):
	if has_board(id) and n>0:post(["submitScore",board(id),int(n)])

# After every voyage of the campaign port.
func voyage_over():
	if not ready() or g.dock!=g.story_port:return
	show_all()
	if g.r.kind=="day":score("daily",g.r.get("score",0))
	elif g.r.kind=="deep":score("deep",g.r.floor-1)
	# No boards for these yet: score() does nothing while BOARDS has no id for them.
	elif g.r.has("rank_score"):score("siege" if g.r.has("siege") else ("armada" if g.r.has("armada") else g.r.kind),g.r.rank_score)

func open_badges():
	if has_badges():post(["showAchievements"],true)

func open_board(id):
	if has_board(id):post(["showLeaderboard",board(id)],true)

# Calls leave a few a second: a first sign-in can have fifty of them. What the player asked for goes at once.
func post(what,now=false):
	if fake:calls.append(what)
	elif now:plugin.callv(what[0],what.slice(1))
	else:queue.append(what)

func _process(dt):
	beat+=dt
	if beat<.25 or queue.is_empty() or plugin==null:return
	beat=0.
	var what=queue.pop_front()
	plugin.callv(what[0],what.slice(1))
