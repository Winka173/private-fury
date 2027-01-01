extends RefCounted
# The royal hunt: rulers one after another, nothing in between. The hull and the better guns carry over.
# After each ruler comes a short rest (mode "breather"): a page that shows who is next, while the next sea is laid out behind it.
const SHORT=5
const GATES={5:50,10:90}            # stages won: enough rulers for the hunt have then been met
const LEVELS={5:[42,2.],10:[72,2.]} # the first ruler's level, and how much each next one adds
const PATCH=.25                     # share of the hull mended in a rest
const FIERCE=[4.6,2.7]               # how hard every blow lands here, in the short hunt and in the long one
const REST=7.                       # the rest ends by itself after this many seconds
const COMING=4.2                    # from the start of a sea to its ruler
const SHARDS={5:2,10:3}             # full reward, once a week for each hunt
const GEMS={5:5,10:10}

static func is_kind(kind):return str(kind).begins_with("hunt")
static func size_of(kind):return 10 if str(kind)=="hunt10" else SHORT
static func open(story,many):return story!=null and story.cleared>=GATES[many]
static func fresh(story,many,week):return story.hunt_week[int(many==10)]!=week

# Every week another order, the same for everybody. Only rulers the captain has beaten; the strongest of them comes last.
static func order(story,many,week):
    var met=range(story.BOOK.BOSSES.size()).filter(func(k):return story.cleared>story.lair(k))
    var last=met.reduce(func(a,b):return a if story.lair(a)>story.lair(b) else b)
    var dice=RandomNumberGenerator.new()
    dice.seed=week*7919+many
    met.erase(last)
    for i in range(met.size()-1,0,-1):
        var j=dice.randi_range(0,i)
        var keep=met[i]
        met[i]=met[j]
        met[j]=keep
    return met.slice(0,many-1)+[last]

func level(many,i):return int(LEVELS[many][0]+LEVELS[many][1]*i)
func on(g):return g.r.has("rulers")

func begin(g,list):
    var r=g.r
    r.rulers={"list":list,"at":0,"won":0,"came":r.time+COMING,"patched":0,"from":0,"waited":0.,"built":true,"took":[]}
    r.limit=INF
    r.fierce=FIERCE[int(list.size()>SHORT)]
    settle_sea(g)
    r.boost.fill(1)

func settle_sea(g):
    var r=g.r
    var h=r.rulers
    r.level_foe=level(h.list.size(),h.at)
    r.prize_at=INF
    r.stream_at=INF
    r.next_wave=INF
    r.call_index=99
    r.sea_at=INF
    r.fork=[]
    r.erase("stream")
    r.fog=false
    g.enemies.clear()

func schedule(g):
    var r=g.r
    var h=r.rulers
    if r.boss or r.time<h.came:return
    r.boss=true
    r.boss_at=r.time
    g.deploy(8,g.offshore(11.),true)
    g.say(g.Book.BOSSES[h.list[h.at]]+" đang tới")

# A ruler has gone down. What he was worth is kept whatever comes after.
func beaten(g):
    var r=g.r
    var h=r.rulers
    var king=h.list[h.at]
    h.won+=1
    h.took.append([king,r.time-r.boss_at])
    r.gold+=40+6*int(r.zone)
    r.blue[g.Coral.turn(g.dock,king+h.at)]+=3
    r.boss=false
    r.erase("fall")
    if h.won>=h.list.size():
        g.finish(true)
        return
    h.from=g.player.hp
    g.player.hp=mini(g.player.max,g.player.hp+roundi(g.player.max*PATCH))
    h.patched=g.player.hp-h.from
    h.at+=1
    h.waited=0.
    h.built=false
    g.phase("breather")

func next_king(g):return g.r.rulers.list[mini(g.r.rulers.at,g.r.rulers.list.size()-1)]

# The page is up. One frame later the sea behind it changes; the captain sails on when ready, or when the sand has run.
func rest(g,dt):
    var h=g.r.rulers
    h.waited+=dt
    if not h.built and h.waited>.25:move_on(g)
    if h.waited>=REST:resume(g)

func resume(g):
    if g.mode!="breather":return
    if not g.r.rulers.built:move_on(g)
    g.phase("play")

func move_on(g):
    var r=g.r
    var h=r.rulers
    h.built=true
    g.kings.drop_body()
    g.stop_index=g.Coral.lair(h.list[h.at])
    r.stop=g.stop_index
    for key in ["sea","way_out","beacon","mines_laid","shafts","extra","stream","sweep","blaze","wares","surge","shades","pieces","eclipse"]:r.erase(key)
    for key in ["zones","hazards","mines","loot","links","barrage","signals"]:r[key].clear()
    r.extra_vortex=null
    r.boats=r.boats.filter(func(b):return b.get("behavior","")=="wing")
    g.shots.clear()
    g.storm=0.
    var me=g.player
    me.p=Vector2(0.,1.4)
    me.v=Vector2.ZERO
    me.dir=-PI*.5
    me.smolder=0.
    me.burn=0.
    for b in r.boats:b.p=me.p+Vector2(3.*b.side,0.)
    var zoom=g.zoom
    g.chart()
    g.zoom=zoom
    settle_sea(g)
    g.render_map()
    g.met_boss=-1
    g.boss_age=99.
    h.came=r.time+COMING
    # Two crates ahead: the guns grow a little from ruler to ruler.
    for i in 2:r.loot.append({"id":7,"p":g.constrain(me.p+Vector2(i*3.6-1.8,-7.-2.*i),1.45),"count":1,"dropped":r.time,"gun":(h.at+i)%4,"plans":1,"elite":false,"hold":0.})
    g.visuals(0.)

# Rewards beyond the gold and plans picked up on the way.
func settle(g,story,won):
    var r=g.r
    var h=r.rulers
    var many=h.list.size()
    var slot=int(many==10)
    var spent=int(r.time)
    r.rank_score=h.won*10000+maxi(0,3600-spent)
    if h.won>story.hunt_best[slot*2] or h.won==story.hunt_best[slot*2] and h.won>0 and spent<story.hunt_best[slot*2+1]:
        story.hunt_best[slot*2]=h.won
        story.hunt_best[slot*2+1]=spent
        r.gifts.append("Kỷ lục mới")
    if won and fresh(story,many,r.cycle):
        story.hunt_week[slot]=r.cycle
        g.dock.cycle.shards+=SHARDS[many]
        story.diamonds+=GEMS[many]
        r.gifts.append("+%d kim cương"%GEMS[many])
        r.gifts.append("%d mảnh thức tỉnh"%SHARDS[many])
