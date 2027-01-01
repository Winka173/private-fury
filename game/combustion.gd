extends RefCounted
const PLUMES=360
const JETS=132
var ash
var tongues
var shimmer
var mirage
var distortions=0
var plume_material
var flame_material
var emissions={}
var cursor=0
var used=0
var active=0
var clock=0.
var breeze=0.
var gust=0.
var quality=0

func setup(g):
    var quad=QuadMesh.new()
    quad.size=Vector2.ONE
    mirage=ShaderMaterial.new()
    mirage.shader=preload("res://mirage.gdshader")
    mirage.render_priority=-1
    mirage.set_shader_parameter("plume",preload("res://art/squall.png"))
    shimmer=g.artillery.batch(g,quad,mirage,12,true)
    plume_material=ShaderMaterial.new()
    plume_material.shader=preload("res://convection.gdshader")
    plume_material.set_shader_parameter("turbulence",preload("res://art/squall.png"))
    plume_material.render_priority=2
    flame_material=ShaderMaterial.new()
    flame_material.shader=preload("res://flame.gdshader")
    flame_material.set_shader_parameter("turbulence",preload("res://art/squall.png"))
    flame_material.render_priority=4
    ash=g.artillery.batch(g,quad,plume_material,PLUMES,true)
    tongues=g.artillery.batch(g,BoxMesh.new(),flame_material,JETS,true)

func clear():
    limited_until=-1.
    crowded=false
    emissions.clear()
    used=0
    cursor=0
    ash.visible_instance_count=0
    tongues.visible_instance_count=0

var crowded=false
var limited_until=-1.
func begin(g):
    if clock>g.clock:clear()
    clock=g.clock
    breeze=g.wildlife.wind
    gust=g.wildlife.gust
    quality=g.d.quality
    var constrained=quality<=1 or (not g.ui.desktop and g.d.adaptive)
    if constrained and g.views.size()>=12:
        var burning=0
        for ship in g.views.values():
            if ship.node.visible and ship.get("smolder",0.)>.23:burning+=1
        if burning>=5 or g.meter.scale<g.meter.base-.06:limited_until=clock+1.2
    crowded=constrained and g.views.size()>=12 and clock<limited_until
    flame_material.set_shader_parameter("steps",([5,7,9,12] if crowded else [6,9,13,18])[quality])
    active=0
    distortions=0
    mirage.set_shader_parameter("clock",clock)
    for mat in [plume_material,flame_material]:
        mat.set_shader_parameter("clock",clock)
        mat.set_shader_parameter("night",g.tides.night)
    for id in emissions.keys():
        if clock-emissions[id]>.8:emissions.erase(id)

# Structural damage and temperature do not step to full intensity on a hit.
# Store these on the hull so resuming a voyage preserves a developing fire.
func develop(ship,dt):
    var loss=clampf(1.-float(ship.hp)/maxi(1,ship.max),0.,1.)
    var wear=ship.get("weathering",0.)
    ship.weathering=move_toward(wear,loss,dt*(.41 if loss>wear else .23))
    var heat=ship.get("smolder",0.)
    var target=smoothstep(.14,.72,ship.weathering)
    if ship.get("burn",0.)>0.:target=maxf(target,.78)
    ship.smolder=move_toward(heat,target,dt*(.34 if target>heat else .23))

func haze(p,width,power):
    if quality<2 or power<.17 or distortions>=shimmer.instance_count:return
    shimmer.set_instance_transform(distortions,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*width),p))
    shimmer.set_instance_custom_data(distortions,Color(power,0.,0.,0.))
    distortions+=1

func feed(id,p,size,energy,smoke=0.):
    if size<.01 or maxf(energy,smoke)<.01 or p.y<.04:return
    var wind=Vector3(cos(breeze),0.,sin(breeze))
    var speed=.96+gust*1.34
    var scale=size*sqrt(energy)
    # Flames remain at the moving deck. Smoke retains the wind vector and point at birth.
    if energy>.01 and active<JETS:
        haze(p,3.8*scale,energy)
        var phase=fposmod(id*2.71828,37.)
        var shape=Basis.IDENTITY.scaled(Vector3.ONE*scale)
        tongues.set_instance_transform(active,Transform3D(shape,p))
        tongues.set_instance_custom_data(active,Color(phase,wind.x*speed,wind.z*speed,energy))
        active+=1
    if clock<emissions.get(id,-1.):return
    var seed=id*1.26+clock*6.2
    var rate=[.32,.23,.154,.128][quality]*(1.29 if crowded else 1.)
    emissions[id]=clock+rate*(1.+.14*sin(seed))
    scale=size*sqrt(maxf(smoke,energy))
    var origin=p+Vector3(.21*cos(seed),.63,.21*sin(seed))*scale
    var width=.64+.46*scale+.12*sin(seed*3.)
    ash.set_instance_transform(cursor,Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*width),origin))
    ash.set_instance_custom_data(cursor,Color(clock,wind.x*speed,wind.z*speed,maxf(energy,smoke)))
    used=mini(PLUMES,used+1)
    cursor=(cursor+1)%PLUMES

func finish():
    shimmer.visible_instance_count=distortions
    tongues.visible_instance_count=active
    ash.visible_instance_count=used

