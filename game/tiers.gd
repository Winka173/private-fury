extends RefCounted
# Picture quality on phones. 0 Low, 1 Medium, 2 High (2K: at least 1440 pixels across, 4x MSAA).
# The GPU name picks the first tier. The frame meter may step it down for good on a slow phone.
const NAMES=["Thấp","Vừa","Cao"]
const WIDTH=[720.,1080.,1440.]
const PORT_WIDTH=[900.,1200.,1440.]
const FPS=[30,60,60]
const DETAIL=[0,1,2]
const FILE="user://graphics.cfg"
# -1 lets the device choose. Otherwise the captain's own pick, never overruled.
var choice=-1
var level=-1
var slow=0
var stored=true

static func grade(gpu:String,memory:float,cores:int) -> int:
    var name=gpu.to_lower()
    var number=0
    for part in name.replace("-"," ").replace("("," ").split(" ",false):
        var digits=part.trim_prefix("g").trim_prefix("a")
        if digits.is_valid_int() and digits.to_int()>9:
            number=digits.to_int()
            break
    var rank=1
    if "adreno" in name:rank=2 if number>=730 else (1 if number>=640 else 0)
    elif "immortalis" in name:rank=2
    elif "mali" in name:rank=2 if number in [710,715,720,725,925,1] else (1 if number in [76,77,78,610,615,620,625] else 0)
    elif "apple" in name:rank=2 if number==0 or number>=14 else 1
    elif "xclipse" in name:rank=2 if number>=920 or number==0 else 1
    elif "powervr" in name or "videocore" in name or "swiftshader" in name or "llvmpipe" in name:rank=0
    elif "geforce" in name or "radeon" in name or "rtx" in name:rank=2
    elif cores>=8 and memory>7.:rank=1
    # Little memory or few cores rule out the large buffers whatever the GPU is called.
    if memory>0. and memory<3.4:rank=0
    elif memory>0. and memory<5.4:rank=mini(rank,1)
    if cores<6:rank=mini(rank,1)
    return rank

func detect():
    var memory=float(OS.get_memory_info().get("physical",0))/1073741824.
    return grade(RenderingServer.get_video_adapter_name(),memory,OS.get_processor_count())

func restore(test):
    stored=not test
    level=detect()
    if test:return
    var file=ConfigFile.new()
    if file.load(FILE)!=OK:return
    choice=clampi(int(file.get_value("picture","choice",-1)),-1,2)
    var cap=int(file.get_value("picture","cap",2))
    level=choice if choice>=0 else clampi(mini(level,cap),0,2)

func keep():
    if not stored:return
    var file=ConfigFile.new()
    file.set_value("picture","choice",choice)
    file.set_value("picture","cap",level)
    file.save(FILE)

# Called before the shared settings run, so shaders and particles follow the tier.
func settle(g):
    if level<0:restore(g.test)
    g.d.quality=DETAIL[level]

func apply(g):
    var view=g.get_viewport()
    var w=float(maxi(1,g.get_window().size.x))
    var docked=g.mode=="home"
    var goal=(PORT_WIDTH if docked else WIDTH)[level]
    # High is supersampled on a 1080 screen. The lower tiers never exceed the panel.
    view.scaling_3d_scale=clampf(goal/w,.5,1.34 if level==2 else 1.)
    view.msaa_3d=[Viewport.MSAA_2X,Viewport.MSAA_2X,Viewport.MSAA_4X][level]
    Engine.max_fps=FPS[level]
    g.meter.reset(view.scaling_3d_scale)

func pick(g,id):
    choice=id
    level=id if id>=0 else detect()
    keep()
    g.apply_settings()

# The resolution is already at its floor and frames are still late.
func step_down(g):
    if choice>=0 or level<=0:return false
    level-=1
    keep()
    g.apply_settings()
    return true
