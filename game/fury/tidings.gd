extends RefCounted
# News from the open water. Twice a voyage the sea offers two things at once, one off
# each bow. They lie far enough apart that you sail for one and let the other go.
# r.calls holds what is out there now; feel.gd draws the marks, this file the things.
const GOLD=Color("ffd25e")
const MINT=Color("8dffc9")
const FROST=Color("bfefff")
const PALE=Color("d3b8ff")
# Two for every sea.
const OFFERS=[["drift","bottle"],["pod","rafts"],["storm","save"],["icelock","narwhal"],["vent","fireship"],["wisp","bells"],["gates","pearl"],["rival","spiral"],["fallen","shoal"],["stray","stars"],["moth","buttons"],["nib","crosses"]]
const WORDS={"drift":"Rương trôi theo dòng","bottle":"Chai thư giữa biển","pod":"Đàn cá voi bị săn","rafts":"Người trôi dạt","storm":"Ô bão có kho báu","save":"Tàu buôn sắp chìm",
    "icelock":"Thùng hàng kẹt băng","narwhal":"Kỳ lân biển dẫn đường","vent":"Miệng lửa phun vàng","fireship":"Tàu cháy sắp nổ","wisp":"Đèn ma dẫn lối","bells":"Ba chuông sương",
    "gates":"Ba cổng đền","pearl":"Ngọc biển","rival":"Kẻ cướp thùng hàng","spiral":"Miệng vực đầy vàng",
    "fallen":"Ngôi sao còn ấm","shoal":"Đàn sứa dẫn lối","stray":"Sao chổi lạc đường","stars":"Nối ba vì sao","moth":"Bướm giấy dẫn đường","buttons":"Ba chiếc cúc áo","nib":"Ngòi bút đi lạc","crosses":"Ba dấu X đỏ"}
const LIFE={"drift":26.,"bottle":26.,"pod":30.,"rafts":30.,"storm":28.,"save":17.,"icelock":28.,"narwhal":28.,"vent":26.,"fireship":17.,"wisp":28.,"bells":28.,"gates":26.,"pearl":28.,"rival":26.,"spiral":26.,"fallen":26.,"shoal":28.,"stray":28.,"stars":26.,"moth":28.,"buttons":26.,"nib":28.,"crosses":26.}
# Where the tusk leaves the narwhal's head.
const HORN=Vector3(.9,.05,0.)
var dice=RandomNumberGenerator.new()

func times(g):
    var r=g.r
    if r.kind=="demo":return []
    if r.kind=="deep":return range(40,3600,62)
    if r.stop<2 and r.kind=="story":return [44.]
    return [35.,112.,190.] if g.boss_trip else [35.,122.]

func tick(g,dt):
    var r=g.r
    if not r.has("calls"):
        r.calls=[]
        r.calls_done=0
        r.call_index=0
        dice.seed=4001+maxi(0,r.stop)*37+r.day
    var plan=times(g)
    if r.boss or r.has("fall"):
        r.calls.clear()
        return
    if r.call_index<plan.size() and r.time>=plan[r.call_index]:
        if r.fork or not r.calls.is_empty():
            # Never on top of another choice.
            if r.time>plan[r.call_index]+20.:r.call_index+=1
        else:
            offer(g,OFFERS[r.zone][r.stop%2] if r.stop<2 and r.kind=="story" else "")
            r.call_index+=1
    for c in r.calls.duplicate():
        if r.time>c.until:
            close(g,c)
            continue
        call("do_"+c.act,g,c,dt)

func clear_spot(g,p,room=3.):return g.constrain(p,room).distance_to(p)<.05

func spot(g,turn,far,room=3.):
    var way=g.player.v.angle() if g.player.v.length()>1. else g.player.dir
    for k in 14:
        var at=g.player.p+Vector2.from_angle(way+turn+ceilf(k*.5)*.17*(1. if k%2 else -1.))*far
        if clear_spot(g,at,room):return at
    return g.constrain(g.player.p+Vector2.from_angle(way+turn)*far,room)

func offer(g,only=""):
    var list=[only] if only!="" else OFFERS[g.r.zone].duplicate()
    var side=1. if dice.randf()<.5 else -1.
    for i in list.size():launch(g,list[i],spot(g,(.35 if list.size()==1 else 1.1)*side*(1. if i==0 else -1.),18.,4.))
    if only!="":g.say(WORDS[only])
    else:g.say(WORDS[list[0]]+"  ·  "+WORDS[list[1]])

func launch(g,id,p):
    var act={"narwhal":"follow","wisp":"follow","bells":"gates","fallen":"drift","shoal":"follow","stray":"follow","stars":"gates","moth":"follow","buttons":"gates","nib":"follow","crosses":"gates"}.get(id,id)
    var c={"id":id,"act":act,"p":p,"born":g.r.time,"until":g.r.time+LIFE[id],"got":0.,"tone":GOLD,"dir":g.player.p.direction_to(p).angle(),"items":[]}
    var course=Vector2.from_angle(c.dir)
    match act:
        "bottle":c.tone=FROST
        "pod":
            c.tone=MINT
            c.dir+=.9 if dice.randf()<.5 else -.9
            c.size=4.
        "rafts":
            c.tone=MINT
            for i in 3:c.items.append(g.constrain(p+Vector2.from_angle(i*TAU/3.+c.dir)*3.6,1.4))
        "storm":
            c.size=6.
            c.field=g.kings.field(g,p,6.4,"storm",LIFE[id])
            for i in 3:c.items.append(p+Vector2.from_angle(i*TAU/3.+1.)*2.7)
        "save":c.tone=MINT
        "icelock":
            c.tone=FROST
            for i in 6:g.kings.field(g,p+Vector2.from_angle(i*TAU/6.)*2.7,.95,"floe",LIFE[id])
        "follow":c.tone=FROST if id=="narwhal" else (MINT if id=="shoal" else (GOLD if id in ["stray","moth","nib"] else PALE))
        "vent":c.next=g.r.time+3.
        "gates":
            c.tone=PALE if id=="bells" else (GOLD if id=="stars" else MINT)
            for i in 3:c.items.append(g.constrain(p+course*i*6.+course.orthogonal()*[0.,3.6,-1.4][i],1.8))
        "rival":
            var foe=g.deploy(1,p)
            foe.bullion=g.r.time+LIFE[id]
            foe.max=roundi(foe.max*1.7)
            foe.hp=foe.max
            c.foe=foe.id
            c.quiet=true
        "spiral":
            c.size=5.
            c.field=g.kings.field(g,p,8.,"whirl",LIFE[id],1.5)
            for i in 7:c.items.append(p+Vector2.from_angle(i*.95)*(6.2-i*.72))
    g.r.calls.append(c)
    return c

# Taking one side means letting the other go.
func take(g,c):
    if c.has("taken"):return
    c.taken=true
    for other in g.r.calls:
        if other!=c and not other.has("taken"):other.until=minf(other.until,g.r.time+5.)

func close(g,c):
    if c.has("field"):c.field.until=minf(c.field.until,g.r.time+.6)
    g.r.calls.erase(c)

func pay(g,c,gold,plans=0,life=0.):
    var r=g.r
    var amount=roundi(gold*(1.+.22*r.zone))
    r.gold+=amount
    if plans:r.blue[g.Coral.focus(r.stop)]+=plans
    if life>0.:g.heal(roundi(g.player.max*life))
    g.gain_charge(20.,"loop")
    r.calls_done+=1
    g.dock.goals.see("sea_"+c.id)
    var note="+%d vàng"%amount
    if plans:note+="  ·  +%d bản vẽ"%plans
    g.effect(c.p,"heal",note)
    g.signal_wave(c.p,4.5,"ffe08a")
    if g.sfx:g.sfx[3].play()
    close(g,c)

func coin(g,p,life=14.):
    g.r.loot.append({"id":0,"p":g.constrain(p,1.),"count":1,"dropped":g.r.time,"gun":0,"plans":0,"elite":false,"hold":0.,"coin":g.r.time+life})

func near(g,p,d):return g.player.p.distance_to(p)<d

func do_drift(g,c,dt):
    # The current carries it off. Cut the corner instead of chasing astern.
    var away=g.player.p.direction_to(c.p)
    if near(g,c.p,10.):
        take(g,c)
        c.p=g.constrain(c.p+(away+away.orthogonal()*.7).normalized()*3.3*dt,1.4)
    if near(g,c.p,2.1):pay(g,c,34,2)

func do_bottle(g,c,_dt):
    if not c.has("map"):
        if not near(g,c.p,2.1):return
        take(g,c)
        c.map=true
        c.until=g.r.time+30.
        c.tone=GOLD
        # The letter names a beach within reach. Without one it names a place at sea.
        var best=null
        var score=INF
        for land in g.islands:
            var mid=Vector2(land[0],land[1])
            var gap=g.player.p.distance_to(mid)-land[2]
            if gap<8. or gap>40. or gap>=score:continue
            score=gap
            best=mid+mid.direction_to(g.player.p)*(land[2]+1.7)
        c.p=g.constrain(best,1.3) if best!=null else spot(g,.5,17.)
        c.until+=maxf(0.,score*.2) if best!=null else 0.
        g.effect(g.player.p,"heal","Hải đồ")
        g.say("Kho báu trên bãi  ·  Theo dấu vàng")
    elif near(g,c.p,2.7):pay(g,c,46,4)

func do_pod(g,c,dt):
    c.p=g.constrain(c.p+Vector2.from_angle(c.dir)*2.7*dt,2.)
    c.dir+=sin(g.r.time*.5)*.12*dt
    if not near(g,c.p,6.6):return
    take(g,c)
    if not c.has("hunters"):
        c.hunters=true
        for side in [-1.,1.]:g.deploy(2,c.p+Vector2.from_angle(c.dir+side*2.2)*12.)
    c.got+=dt
    # The wake of a pod carries a ship.
    g.grant("pod",.3)
    if c.got>=6.5:pay(g,c,24,2,.10)

func collect(g,c,reach):
    for at in c.items.duplicate():
        if not near(g,at,reach):continue
        take(g,c)
        c.items.erase(at)
        g.effect(at,"heal","")
        if g.sfx and not g.sfx[3].playing:g.sfx[3].play()
        return at
    return null

func do_rafts(g,c,_dt):
    var at=collect(g,c,2.2)
    if at!=null:
        g.heal(roundi(g.player.max*.035))
        if c.items.is_empty():pay(g,c,26,2,.03)
    if not c.items.is_empty():c.p=c.items[0]

func do_storm(g,c,_dt):
    var at=collect(g,c,1.9)
    if at!=null:
        g.r.gold+=6+g.r.zone
        if c.items.is_empty():
            pay(g,c,36,4)
            return
    # The warned circles are struck by the bolt itself, not just by spray.
    for z in g.r.zones:
        if z.has("bolt") and not z.has("lit") and z.end-g.r.time<.06:
            z.lit=true
            g.r.links.append([z.p+Vector2(1.4,-8.),z.p,g.r.time+.22])
    if near(g,c.p,7.5) and g.r.time>=c.get("next",0.):
        c.next=g.r.time+.85
        g.danger((g.player.p+g.player.v*.55) if dice.randf()<.55 else c.p+Vector2.from_angle(dice.randf()*TAU)*dice.randf()*5.,1.5,1.25,18)
        g.r.zones[-1].bolt=true

func do_save(g,c,dt):
    if not near(g,c.p,4.3):
        c.got=maxf(0.,c.got-dt*.5)
        return
    take(g,c)
    c.got+=dt
    if c.got>=1.8:pay(g,c,30,2,.12)

func do_icelock(g,c,_dt):
    if near(g,c.p,5.):take(g,c)
    if near(g,c.p,1.9):pay(g,c,34,4)

func do_follow(g,c,dt):
    c.dir+=sin(g.r.time*.9+c.born)*.85*dt
    var to=c.p+Vector2.from_angle(c.dir)*dt*(4.5 if near(g,c.p,8.) else 1.1)
    if not clear_spot(g,to,1.6):c.dir+=2.*dt
    c.p=g.constrain(to,1.5)
    if near(g,c.p,5.4):
        take(g,c)
        c.got+=dt
        if int(c.got/1.2)>int((c.got-dt)/1.2):coin(g,c.p)
        if c.got>=6.:pay(g,c,30,3)

func do_vent(g,c,_dt):
    for z in g.r.zones:
        if z.has("column") and z.p==c.p and not z.has("lit") and z.end-g.r.time<.06:
            z.lit=true
            g.effect(c.p,"burst")
            g.effects[-1].look="crash"
            g.feel.shake=maxf(g.feel.shake,.2)
    if near(g,c.p,7.):take(g,c)
    if g.r.time<c.next:return
    c.next=g.r.time+3.
    c.got+=1.
    g.danger(c.p,2.6,1.5,22)
    g.r.zones[-1].column=true
    var turn=dice.randf()*TAU
    for i in 3:coin(g,c.p+Vector2.from_angle(turn+i*TAU/3.)*dice.randf_range(3.5,5.5),9.)
    if c.got>=6.:pay(g,c,16,2)

func do_fireship(g,c,_dt):
    var left=c.until-g.r.time
    if not c.has("empty") and near(g,c.p,2.9):
        take(g,c)
        c.empty=true
        c.p_paid=true
        g.r.gold+=20+5*g.r.zone
        g.r.blue[g.Coral.focus(g.r.stop)]+=3
        g.r.calls_done+=1
        g.dock.goals.see("sea_fireship")
        g.effect(c.p,"heal","+3 bản vẽ")
        if g.sfx:g.sfx[3].play()
    if left<2. and not c.has("fuse"):
        c.fuse=true
        g.danger(c.p,4.4,left-.05,30)
    if left<.08 and not c.has("blown"):
        c.blown=true
        g.effect(c.p,"wreck")
        g.battery.wave(g,c.p,3.)
        for e in g.enemies.duplicate():
            if e.hp>0 and not e.boss and e.p.distance_to(c.p)<6.:g.hit(e,520.*g.strength(),0)

func do_gates(g,c,_dt):
    if c.items.is_empty():return
    if near(g,c.items[0],2.4):
        take(g,c)
        var at=c.items.pop_front()
        g.signal_wave(at,3.,"d9c4ff")
        g.powder.emit(g,"metal",at,-8.,1.5+.2*(2-c.items.size()))
        c.until=maxf(c.until,g.r.time+9.)
        if c.items.is_empty():
            pay(g,c,30,3)
            g.gain_charge(30.,"loop")
            return
    c.p=c.items[0]

func shut(g,c):return fposmod(g.r.time-c.born,3.6)>2.1

func do_pearl(g,c,_dt):
    if near(g,c.p,6.):take(g,c)
    if shut(g,c):
        if near(g,c.p,1.9) and g.r.time>=c.get("bite",0.):
            c.bite=g.r.time+1.5
            g.damage(9.)
            g.player.v=c.p.direction_to(g.player.p)*5.
        return
    if near(g,c.p,2.):pay(g,c,42,3)

func do_rival(g,c,_dt):
    for e in g.enemies:
        if e.id!=c.foe:continue
        c.p=e.p
        return
    if g.r.time<c.until-1. and g.r.treasures>0:g.r.calls_done+=1
    close(g,c)

func do_spiral(g,c,_dt):
    var at=collect(g,c,1.7)
    if at!=null:g.r.gold+=4+g.r.zone
    if near(g,c.p,1.8):pay(g,c,40,4)

# ---- pictures

# Small things the model library has no shape for, put together from plain solids.
var made={}
func solid(kind,low,high,tall,at,tone,turn=Vector3.ZERO,squash=Vector3.ONE):
    var mesh
    if kind=="tube":
        mesh=CylinderMesh.new()
        mesh.bottom_radius=low
        mesh.top_radius=high
        mesh.height=tall
        mesh.radial_segments=9
        mesh.rings=1
    else:
        mesh=SphereMesh.new()
        mesh.radius=low
        mesh.height=low*(2. if kind=="ball" else 1.)
        mesh.is_hemisphere=kind=="dome"
        mesh.radial_segments=12
        mesh.rings=5
    return [mesh,Transform3D(Basis.from_euler(turn)*Basis.from_scale(squash),at),tone]

func shape(id):
    if made.has(id):return made[id]
    var parts=[]
    match id:
        "bottle":
            var glass=Color("7fd6a8")
            parts=[solid("tube",.26,.26,.8,Vector3.ZERO,glass),solid("tube",.26,.1,.26,Vector3(0.,.53,0.),glass),solid("tube",.1,.1,.26,Vector3(0.,.78,0.),glass),
                solid("tube",.12,.12,.14,Vector3(0.,.95,0.),Color("b07a43")),solid("tube",.275,.275,.34,Vector3(0.,-.03,0.),Color("fff1cf"))]
        "horn":parts=[solid("tube",.085,.01,1.15,Vector3(.5,0.,0.),Color("fff6de"),Vector3(0.,0.,-PI*.5))]
        "bell":
            var wood=Color("6b4a31")
            var brass=Color("ffcf52")
            parts=[solid("tube",.72,.6,.26,Vector3(0.,.05,0.),Color("9a6a3e")),solid("tube",.07,.07,1.7,Vector3(-.5,.9,0.),wood),solid("tube",.07,.07,1.7,Vector3(.5,.9,0.),wood),
                solid("tube",.07,.07,1.2,Vector3(0.,1.72,0.),wood,Vector3(0.,0.,PI*.5)),solid("tube",.46,.36,.14,Vector3(0.,.98,0.),brass),solid("tube",.34,.24,.42,Vector3(0.,1.24,0.),brass),solid("dome",.24,0.,0.,Vector3(0.,1.44,0.),brass),solid("ball",.1,0.,0.,Vector3(0.,.88,0.),Color("8a5a20"))]
        "pillar":
            var stone=Color("f3ead2")
            parts=[solid("tube",.62,.54,.34,Vector3(0.,.1,0.),Color("cdbf9e")),solid("tube",.36,.3,2.3,Vector3(0.,1.35,0.),stone),solid("tube",.34,.52,.26,Vector3(0.,2.6,0.),stone),solid("ball",.26,0.,0.,Vector3(0.,2.92,0.),MINT)]
        "shell":
            parts=[solid("dome",1.,0.,0.,Vector3(0.,.12,0.),Color("c98bd6"),Vector3(PI,0.,0.),Vector3(1.,.42,1.15)),solid("tube",.9,.9,.04,Vector3(0.,.13,0.),Color("e08fb8"),Vector3.ZERO,Vector3(1.,1.,1.15))]
        "lid":
            parts=[solid("dome",1.,0.,0.,Vector3(1.,0.,0.),Color("b06fc4"),Vector3.ZERO,Vector3(1.,.5,1.15)),solid("tube",.9,.9,.04,Vector3(1.,.01,0.),Color("ffd0e6"),Vector3.ZERO,Vector3(1.,1.,1.15))]
        "gem":parts=[solid("ball",.4,0.,0.,Vector3(0.,.45,0.),Color("fffbee"))]
    var st=SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for part in parts:
        var data=part[0].get_mesh_arrays()
        st.set_color(Color(part[2],0.))
        for i in data[Mesh.ARRAY_INDEX]:
            st.set_normal((part[1].basis.inverse().transposed()*data[Mesh.ARRAY_NORMAL][i]).normalized())
            st.add_vertex(part[1]*data[Mesh.ARRAY_VERTEX][i])
    made[id]=st.commit()
    return made[id]

func put(g,key,id,p,s,h,angle=0.):
    var node=g.kings.stand(g,key,"cargo",p,s,h,angle)
    if node.mesh!=shape(id):node.mesh=shape(id)
    return node

func draw(g):
    var r=g.r
    if g.mode not in ["play","pause"] or not r.has("calls"):return
    var bob=.08*sin(g.clock*2.2)
    var k=g.kings
    for c in r.calls:
        if c.p.distance_squared_to(g.player.p)>1100.:continue
        var out=1.-smoothstep(c.until-.8,c.until,r.time)
        var n=c.id
        var fade_drop=-2.*(1.-out)
        match c.id:
            "drift":
                k.stand(g,n,"cargo",c.p,1.25,.05+bob+fade_drop,g.clock*.3)
                k.stand(g,n+"w","life_flotsam0",c.p,.7,.02,g.clock*.1)
            "fallen":
                var node=k.stand(g,n,"titan_star",c.p,.85,.35+bob+fade_drop)
                node.basis=Basis(Vector3.UP,g.clock*.5)*Basis.from_scale(Vector3(1.,.22,1.)*1.1)
                node.material_override=k.living(g,"jelly")
                k.stand(g,n+"w","life_flotsam0",c.p,.7,.02,g.clock*.1)
            "shoal":
                for i in 5:
                    var a=i*TAU/5.+g.clock*.5
                    var node=k.stand(g,n+str(i),"titan_jelly_mini",c.p+Vector2.from_angle(a)*(1.5 if i else 0.),[1.15,.7,.85,.65,.8][i]*(1.+.06*sin(g.clock*4.+i)),.55+.2*sin(g.clock*1.8+i*1.3)+fade_drop,a)
                    node.material_override=k.living(g,"jelly")
                if int(g.clock*9.)!=int(c.get("foam",0.)*9.):g.surface.stamp(c.p,Vector2.from_angle(c.dir),1.7,1.3,2.,.7)
                c.foam=g.clock
            "stray":
                # A young comet that cannot find its way home.
                var node=k.stand(g,n,"titan_comet",c.p,1.05,.7+.25*sin(g.clock*2.6)+fade_drop,c.dir)
                node.rotation.x=.25*sin(g.clock*3.1)
                node.material_override=k.living(g,"jelly")
                if int(g.clock*9.)!=int(c.get("foam",0.)*9.):g.effect(c.p-Vector2.from_angle(c.dir)*.9,"hit")
                c.foam=g.clock
            "moth":
                # Folded out of a page that had a map on it.
                var node=k.stand(g,n,"jar_moth",c.p,1.,1.5+.30*sin(g.clock*3.)+fade_drop,c.dir)
                node.scale=Vector3(1.,1.,.35+.75*absf(sin(g.clock*8.)))*1.15
                node.rotation.x=.18*sin(g.clock*2.2)
            "nib":
                # It ran off in the middle of a word, and writes on as it goes.
                var node=g.kings.map.prop(g,n,"chart_quill",c.p,.05+.12*absf(sin(g.clock*11.))+fade_drop,.42,c.dir)
                node.rotation=Vector3(-.25+.14*sin(g.clock*9.),-c.dir+.5,-.34+.10*sin(g.clock*13.))
                if int(g.clock*12.)!=int(c.get("foam",0.)*12.):g.surface.stamp(c.p,Vector2.from_angle(c.dir+.8*sin(g.clock*9.)),1.3,.9,2.,.95)
                c.foam=g.clock
            "crosses":
                for i in c.items.size():
                    var node=k.stand(g,n+str(i),"chart_cross",c.items[i],.86+.05*sin(g.clock*4.+i),.10+bob+fade_drop,g.clock*.22+i*1.1)
                    node.rotation.x=.08*sin(g.clock*1.6+i)
            "buttons":
                for i in c.items.size():
                    var node=k.stand(g,n+str(i),"jar_button",c.items[i],1.2,.12+bob+fade_drop,g.clock*.3+i*2.)
                    node.rotation.x=.10*sin(g.clock*1.7+i)
            "stars":
                for i in c.items.size():
                    var node=k.stand(g,n+str(i),"sky_mother",c.items[i],.55+.08*sin(g.clock*3.+i),1.1+bob,0.)
                    node.rotation=Vector3(0.,g.clock*.7+i,PI*.5)
                    node.material_override=k.sky.glow(GOLD if i==0 else Color("b9a8ff"))
                    if i:k.sky.bar(g,n+"b%d"%i,g.to3(c.items[i-1],1.),g.to3(c.items[i],1.),.07,Color("d8ccff"))
            "bottle":
                if c.has("map"):
                    k.stand(g,n+"x","cargo",c.p,1.15,.35,.4)
                    k.stand(g,n+"y","deco2",c.p+Vector2(1.,.2),1.1,.3)
                else:
                    var node=put(g,n+"b","bottle",c.p,1.25,.12+bob,g.clock*.4)
                    node.rotation.z=.95+.2*sin(g.clock*1.7)
                    k.stand(g,n+"w","life_flotsam1",c.p,.6,.02,g.clock*.12)
            "pod":
                var axis=Vector2.from_angle(c.dir)
                for i in 3:
                    var a=g.clock*1.1+i*2.1
                    var at=c.p+axis*[1.6,-1.8,-1.][i]+axis.orthogonal()*[0.,2.1,-2.3][i]
                    var node=k.stand(g,n+str(i),"atlas_whale",at,[.95,.72,.6][i],-.35+.42*sin(a)+fade_drop*2.,c.dir)
                    node.rotation.z=.16*cos(a)
                    if int(g.clock*8.)!=int(c.get("foam",0.)*8.):g.surface.stamp(at-axis*1.8,axis,2.6,2.,2.,.7)
                    if sin(a)>.985 and g.clock>c.get("blow",0.):
                        c.blow=g.clock+.6
                        g.effect(at+axis*1.2,"spout")
                        g.effects[-1].caliber=.7
                c.foam=g.clock
            "rafts":
                for i in c.items.size():
                    k.stand(g,n+str(i),"life_flotsam%d"%(i%3),c.items[i],.8,.05,i*1.3)
                    k.stand(g,n+"m%d"%i,"life_worker%d"%(i%3),c.items[i],1.25,.12+bob,g.clock*.5+i)
            "storm":
                for i in c.items.size():k.stand(g,n+str(i),"cargo",c.items[i],.95,.1+bob,i)
                if g.clock>c.get("flash",0.) and c.p.distance_to(g.player.p)<16.:
                    c.flash=g.clock+dice.randf_range(.5,1.3)
                    var at=c.p+Vector2.from_angle(randf()*TAU)*randf()*5.
                    r.links.append([at+Vector2(randf()-.5,-6.),at,r.time+.16])
            "save":
                var node=k.stand(g,n,"tier_wood_3",c.p,.62,-.25-.5*smoothstep(c.born,c.until,r.time)+fade_drop,c.dir+1.2)
                node.rotation.x=.42+.05*sin(g.clock*1.6)
                node.rotation.z=.2
                k.stand(g,n+"w","life_flotsam2",c.p+Vector2(1.6,1.),.7,.02,.5)
                k.stand(g,n+"f","life_ferry",c.p+Vector2(-2.1,1.1),.45,.03+bob,.6)
            "icelock":k.stand(g,n,"cargo",c.p,1.3,.08+bob+fade_drop,.5)
            "narwhal","wisp":
                if c.id=="narwhal":
                    var a=g.clock*2.4
                    var node=k.stand(g,n,"blue_swim0",c.p,1.35,-.1+.45*sin(a)+fade_drop,c.dir)
                    node.rotation.z=.35*cos(a)
                    var horn=put(g,n+"h","horn",c.p,1.35,0.,c.dir)
                    horn.transform=node.transform*Transform3D(Basis.IDENTITY,HORN)
                else:
                    k.stand(g,n,"life_lamp",c.p,1.5,.5+.25*sin(g.clock*2.),0.)
                if int(g.clock*9.)!=int(c.get("foam",0.)*9.):g.surface.stamp(c.p,Vector2.from_angle(c.dir),1.7,1.3,2.,.7)
                c.foam=g.clock
            "vent":
                g.artillery.pyre.shows.vent(g,c,n)
                if g.clock>c.get("puff",0.):
                    c.puff=g.clock+.5
                    g.powder.emit(g,"wash",c.p,-22.,.7,.4)
            "fireship":
                var node=k.stand(g,n,"tier_fire_2",c.p,.62,-.05+bob*.5,c.dir+1.4)
                node.rotation.x=.12
                if not c.has("empty"):k.stand(g,n+"c","cargo",c.p+Vector2(.4,1.7),.95,.08+bob,.7)
                if g.clock>c.get("puff",0.):
                    c.puff=g.clock+.34
                    g.effect(c.p+Vector2.from_angle(randf()*TAU)*.7,"hit")
                    g.effects[-1].merge({"contact":true,"surface":g.battery.OAK,"axis":Vector2.from_angle(randf()*TAU),"h":.8})
            "bells","gates":
                for i in c.items.size():
                    var at=c.items[i]
                    if c.id=="bells":
                        var node=put(g,n+str(i),"bell",at,1.1,.02+bob,(i-1)*.4)
                        node.rotation.x=.12*sin(g.clock*2.3+i)
                    else:
                        var side=(Vector2.from_angle(c.dir).orthogonal())*2.3
                        for j in 2:put(g,n+"%d_%d"%[i,j],"pillar",at+side*(1. if j else -1.),.9,-.1,j)
            "pearl":
                var closed=shut(g,c)
                k.stand(g,n,"blue_reef0",c.p,.95,-.1,.3)
                # Its mouth faces the camera. The clam gapes while the pearl can be taken and snaps shut before it bites.
                c.gape=move_toward(c.get("gape",1.),0. if closed else 1.,.09)
                put(g,n+"s","shell",c.p,1.1,.1,PI*.5)
                var lid=put(g,n+"l","lid",c.p-Vector2(0.,1.1),1.1,.3,PI*.5)
                lid.rotation.z=1.15*c.gape
                if c.gape>.1:put(g,n+"g","gem",c.p,1.1,.12)
            "spiral":
                for i in c.items.size():k.stand(g,n+str(i),"cargo",c.items[i],.55,.02+.06*sin(g.clock*2.+i),g.clock)
                k.stand(g,n+"g","cargo",c.p,1.25,-.12+bob,g.clock*1.4)
