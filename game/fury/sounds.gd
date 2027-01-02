extends Node
# Every sound of the game by name: variations, level, pitch spread, bus, priority and voice limits.
# Files are res://art/snd/<name>_<n>, made by tools/soundlab/effects.py at a common loudness.
# name: [variations, level dB, pitch spread, bus, priority, shortest gap s, most at once]
const FX="Effects"
const UI="Interface"
const AIR="Ambience"
const BANK={
    "gun0":[3,-5.,.05,FX,6,.045,5],"gun1":[4,-9.,.07,FX,5,.045,5],"gun2":[3,-5.,.05,FX,6,.045,4],"gun3":[3,-5.,.05,FX,6,.045,4],
    "gem1":[2,-12.,.04,FX,4,.12,2],"gem2":[2,-10.,.04,FX,4,.12,2],"gem3":[2,-8.,.04,FX,5,.12,2],"gun_far":[4,-7.,.08,FX,3,.07,5],
    "gun4":[2,-6.,.05,FX,6,.045,4],"gun5":[2,-7.,.06,FX,6,.045,4],"gun6":[2,-7.,.07,FX,6,.045,4],"gun7":[2,-1.5,.04,FX,8,.09,3],
    "skip":[3,-10.,.08,FX,4,.05,4],"bubble":[2,-8.,.06,FX,5,.12,2],"pop":[2,-10.,.10,FX,4,.06,3],"burst":[2,-2.,.05,FX,8,.12,2],
    "conch":[1,-4.,.02,FX,8,1.5,1],"rewind":[1,-2.,.0,FX,9,1.,1],"starfall":[1,-6.,.03,FX,7,.5,1],
    "broadside":[3,-1.5,.04,FX,9,.15,2],"boom":[2,-1.,.05,FX,9,.12,3],"thump":[3,-6.,.06,FX,7,.1,3],
    "wood":[5,-9.,.09,FX,4,.05,5],"wood_big":[4,-6.,.07,FX,6,.09,3],"iron":[4,-11.,.08,FX,4,.06,4],"iron_big":[3,-8.,.05,FX,6,.12,2],
    "snap":[4,-11.,.10,FX,4,.07,4],"flyby":[3,-9.,.08,FX,4,.12,3],"splash":[5,-11.,.10,FX,3,.06,5],"splash_big":[3,-8.,.07,FX,5,.12,3],"wash":[3,-10.,.08,FX,2,.25,2],
    "creak":[4,-13.,.08,FX,2,.5,2],"scrape":[3,-6.,.07,FX,6,.35,2],"ram":[3,-3.,.05,FX,8,.12,2],"wreck":[2,-6.,.06,FX,6,.25,3],"sink":[2,-9.,.07,FX,3,.4,3],
    "bow":[4,-12.,.08,FX,3,.05,4],"arrow":[4,-13.,.10,FX,3,.05,4],"sail":[3,-9.,.07,FX,3,.2,2],"rope":[3,-9.,.07,FX,3,.12,2],
    "heave":[3,-13.,.05,FX,3,1.2,1],"cheer":[2,-9.,.04,FX,6,2.,1],"board":[2,-4.,.04,FX,8,.4,1],"rake":[2,-5.,.05,FX,7,.4,1],
    "ports":[3,-8.,.06,FX,7,.18,3],"incoming":[2,-11.,.06,FX,7,.18,3],"charge":[2,-7.,.05,FX,8,.5,2],"alarm":[1,-9.,.0,FX,8,4.,1],
    "boss0":[2,-3.5,.03,FX,9,1.,1],"boss1":[2,-3.5,.03,FX,9,1.,1],"boss2":[2,-3.5,.03,FX,9,1.,1],"boss3":[2,-4.,.03,FX,9,1.,1],
    "boss4":[2,-4.,.03,FX,9,1.,1],"boss5":[2,-3.5,.03,FX,9,1.,1],"boss6":[2,-3.5,.03,FX,9,1.,1],"boss7":[2,-3.5,.03,FX,9,1.,1],
    "boss_card":[1,-3.,.0,FX,9,2.,1],"boss_hurt":[1,-5.,.05,FX,8,.4,1],
    "ready":[1,-6.,.0,FX,7,.6,1],"dash":[2,-9.,.06,FX,4,.4,1],"heal":[1,-10.,.02,FX,4,1.,1],"shield":[1,-8.,.02,FX,5,.6,1],
    "crate":[3,-6.,.03,FX,6,.1,2],"coin":[5,-9.,.05,FX,5,.05,4],"purse":[1,-6.,.02,UI,7,.2,1],"gem":[1,-7.,.02,UI,6,.15,1],
    "tap":[4,-5.,.04,UI,5,.03,2],"back":[2,-5.,.03,UI,5,.05,1],"page":[3,-7.,.05,UI,4,.08,1],"switch":[1,-5.,.02,UI,5,.05,1],"tick":[2,-5.,.04,UI,3,.04,2],
    "denied":[1,-4.,.02,UI,7,.12,1],"seat":[3,-4.,.05,UI,6,.08,2],"paper":[2,-4.,.04,UI,6,.15,1],"stamp":[1,-2.,.0,UI,8,.2,1],
    "hammer":[3,-3.,.0,UI,8,.1,2],"quench":[1,-5.,.03,UI,7,.3,1],"thud":[1,-4.,.05,UI,6,.08,2],
    "reveal0":[1,-3.,.0,UI,8,.2,1],"reveal1":[1,-3.,.0,UI,8,.2,1],"reveal2":[1,-3.,.0,UI,9,.2,1],"reveal3":[1,-2.,.0,UI,9,.2,1],
    "grow":[1,-3.,.0,UI,8,.4,1],"depart":[1,-3.,.0,UI,8,1.,1],"dawn":[1,-5.,.0,UI,7,2.,1],"statue":[2,-5.,.02,UI,6,.4,1],
    "gull":[5,-9.,.06,AIR,1,1.5,2],"dolphin":[3,-5.,.06,AIR,4,.5,2],"thunder":[3,-4.,.05,AIR,7,1.5,2],
    "sea0":[2,-6.,.03,AIR,1,3.,1],"sea1":[2,-6.,.03,AIR,1,3.,1],"sea2":[2,-6.,.03,AIR,1,3.,1],"sea3":[2,-6.,.03,AIR,1,3.,1],
    "sea4":[2,-6.,.03,AIR,1,3.,1],"sea5":[2,-6.,.03,AIR,1,3.,1],"sea6":[2,-6.,.03,AIR,1,3.,1],"sea7":[2,-6.,.03,AIR,1,3.,1]}
# Names from before the new set, so older calls keep working.
const OLD={"stick36":"tap","iron36":"seat","rope36":"rope","timber33":"thud","loot":"coin","level":"reveal1","warning":"denied","wreck":"creak",
    "gust33":"sail","broadside34":"broadside","cannon36":"gun0","cannon":"gun0","bow36":"bow","ram36":"ram","thunder":"thunder","crash":"wood_big","salvo":"broadside","rupture34":"boom",
    # The Starfall Sea and its rulers speak with voices already recorded.
    "sea8":"sea6","boss8":"boss7","boss9":"boss6",
    # So do those of the Sky Sea.
    "sea9":"sea3","boss10":"boss1","boss11":"boss7",
    # And those of the Sea in a Bottle.
    "sea10":"sea0","boss12":"boss0","boss13":"boss6",
    # And those of the Living Chart.
    "sea11":"sea3","boss14":"boss2","boss15":"boss6"}
const BEDS={"sea_open":-3.,"sea_port":-3.,"hull":-7.,"rain":-6.}
const VOICES=18

var g
var ready_clips={}
var waiting=[]
var pool=[]
var info=[]
var gaps={}
var last_take={}
var beds={}
var bed_want={}
var asleep=false
var count=0
var refused=0

func setup(host):
    g=host
    process_mode=Node.PROCESS_MODE_ALWAYS
    for i in VOICES:
        var a=AudioStreamPlayer.new()
        add_child(a)
        pool.append(a)
        info.append({"key":"","prio":0,"at":0.})
    for key in BEDS:
        var a=AudioStreamPlayer.new()
        a.stream=load("res://art/snd/%s.ogg"%key)
        a.stream.loop=true
        a.bus=AIR
        a.volume_db=-60.
        add_child(a)
        beds[key]=a
        bed_want[key]=0.
    for key in BANK:
        for i in BANK[key][0]:waiting.append([key,i])

var age=10.
func now():return age

# A few files a frame, so the port opens at once and the first shot never hitches.
func _process(dt):
    age+=dt
    for i in mini(3,waiting.size()):
        var x=waiting.pop_front()
        clip(x[0],x[1])
    for key in beds:
        var a=beds[key]
        var want=bed_want[key] if g.d.sound and not asleep else 0.
        var level=move_toward(db_to_linear(a.volume_db),want*db_to_linear(BEDS[key]),dt*.7)
        a.volume_db=linear_to_db(maxf(.001,level))
        if level>.002 and not a.playing:a.play()
        elif level<=.002 and a.playing:a.stop()

func clip(key,i):
    var id="%s_%d"%[key,i]
    if not ready_clips.has(id):
        var path="res://art/snd/"+id
        ready_clips[id]=load(path+(".wav" if ResourceLoader.exists(path+".wav") else ".ogg"))
    return ready_clips[id]

func take(key):
    var n=BANK[key][0]
    var i=randi()%n
    if n>1 and i==last_take.get(key,-1):i=(i+1+randi()%(n-1))%n
    last_take[key]=i
    return clip(key,i)

# Picks a voice from any pool: free first, then the least important and oldest. -1 when the crowd matters more.
func choose(players,notes,key):
    var row=BANK[key]
    var t=now()
    if t-gaps.get(key,-9.)<row[5]:return -1
    var same=0
    var free=-1
    var oldest=-1
    var weak=-1
    for i in players.size():
        if not players[i].playing:
            if free<0:free=i
            continue
        if notes[i].key==key:
            same+=1
            if oldest<0 or notes[i].at<notes[oldest].at:oldest=i
        if weak<0 or notes[i].prio<notes[weak].prio or notes[i].prio==notes[weak].prio and notes[i].at<notes[weak].at:weak=i
    var pick=free
    if same>=row[6]:pick=oldest
    elif free<0:pick=weak if notes[weak].prio<=row[4] else -1
    if pick<0:
        refused+=1
        return -1
    gaps[key]=t
    notes[pick]={"key":key,"prio":row[4],"at":t}
    count+=1
    return pick

func real(key):return OLD.get(key,key)

func play(key,level=0.,pitch=1.):
    key=real(key)
    if not g.d.sound or asleep or not BANK.has(key):return
    var i=choose(pool,info,key)
    if i<0:return
    var row=BANK[key]
    var a=pool[i]
    a.stop()
    a.stream=take(key)
    a.bus=row[3]
    a.volume_db=row[1]+level
    a.pitch_scale=clampf(pitch*(1.+randf_range(-row[2],row[2])),.4,2.5)
    a.play()
    return a

# The forge: three blows in rising order.
func strike(n):
    var a=play("hammer",0.)
    if a:
        a.stream=clip("hammer",clampi(n,0,2))
        a.pitch_scale=1.
        a.play()

func hush():
    for a in pool:a.stop()
    for key in beds:
        bed_want[key]=0.
        beds[key].stop()
        beds[key].volume_db=-60.

func _notification(what):
    if g==null:return
    if what==NOTIFICATION_APPLICATION_PAUSED or (what==NOTIFICATION_APPLICATION_FOCUS_OUT and OS.has_feature("mobile")):sleep(true)
    elif what==NOTIFICATION_APPLICATION_RESUMED or what==NOTIFICATION_APPLICATION_FOCUS_IN:sleep(false)
    elif what==NOTIFICATION_PREDELETE:g=null

# Nothing sounds while another app is in front.
func sleep(on):
    if asleep==on:return
    asleep=on
    AudioServer.set_bus_mute(0,on or not g.d.sound)
    for a in pool+beds.values()+g.score.tracks+g.powder.voices+[g.artillery.gust]:a.stream_paused=on

# Stand-in for the nine numbered players older code still calls.
class Cue extends RefCounted:
    var bank
    var key
    var volume_db=0.
    var last=-9.
    var playing:
        get:return bank.now()-last<.35
    func _init(b,k):
        bank=b
        key=k
    func play():
        last=bank.now()
        if key!="":bank.play(key)
    func stop():pass
