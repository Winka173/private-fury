extends RefCounted
# How each creature and each ruler leaves. Poses are asked for by abyss47.gd, the rest by combat.gd and kings.gd.
# No gunpowder in a living thing: it sinks with its breath, rolls over, or comes apart into what it was made of.
const SINK="sink"
const ROLL="roll"
const BURST="burst"
const END={"ray":SINK,"siren":SINK,"eel":SINK,"angler":SINK,"croc":ROLL,"spitter":ROLL,"flyer":BURST,"comet":BURST,"owl":BURST}
const RED=Color("c8433a")
const FOAM=Color("eefaff")

static func beast(g,foe):
    var s=g.artillery.pyre.shows
    var kind=foe.get("foe","arm" if foe.model=="beast1" else "shark")
    s.show("bye_"+END.get(kind,ROLL if kind=="shark" else SINK),g.to3(foe.p,.2),2.2,{"who":kind,"size":foe.size,"dir":foe.dir})

# Where the body goes while it does so. a: 0 to 1.
static func lie(body,a):
    var size=body.node.scale.x
    if not body.has("home"):body.home=body.node.scale
    size=body.home.x
    match END.get(body.foe,ROLL):
        SINK:
            # Limp, tail first, the head is the last thing to be seen.
            var fall=pow(smoothstep(.16,1.,a),1.3)
            body.node.position=body.origin+Vector3.UP*size*(.55*sin(PI*minf(1.,a*3.2))+minf(body.deep,2.)*smoothstep(.0,.2,a))+Vector3.DOWN*size*5.4*fall
            body.node.rotation=Vector3(.16*sin(a*9.)*(1.-a),body.yaw+.25*a,.75*smoothstep(.1,.7,a))
        BURST:
            body.node.position=body.origin+Vector3.UP*size*1.1*smoothstep(0.,.12,a)
            body.node.rotation=Vector3(0.,body.yaw+7.*a,0.)
            body.node.scale=body.home*maxf(.001,(1.+.28*smoothstep(0.,.07,a))*(1.-smoothstep(.07,.13,a)))
        _:
            var roll=smoothstep(.02,.34,a)
            body.node.position=body.origin+Vector3.UP*size*(1.5*sin(PI*minf(1.,a*3.))+.5*roll+minf(body.deep,2.)*roll)+Vector3.DOWN*size*6.*pow(smoothstep(.55,1.,a),1.4)
            body.node.rotation=Vector3(roll*2.7,body.yaw+.5*a,-.5*smoothstep(.55,1.,a))

# The rulers. Every body has 3.9 seconds.
static func rest(body,a):
    if not body.has("home"):body.home=body.node.scale
    var size=body.home.x
    var node=body.node
    match body.beast:
        "shark":
            # Belly up, a last turn, then down by the head.
            var roll=smoothstep(.06,.30,a)
            node.position=body.origin+Vector3.UP*size*(1.5*sin(PI*minf(1.,a*3.4))+.9*roll)+Vector3.DOWN*size*6.5*pow(smoothstep(.52,1.,a),1.5)
            node.rotation=Vector3(PI*roll,body.yaw+.3*a,1.0*smoothstep(.50,.95,a))
        "kraken":
            # It goes limp, leans back and is pulled under by its own weight.
            node.position=body.origin+Vector3.DOWN*size*(.5*smoothstep(0.,.2,a)+6.2*pow(smoothstep(.30,1.,a),1.3))
            node.rotation=Vector3(.10*sin(a*16.)*(1.-a),body.yaw,.62*smoothstep(.10,.8,a))
            node.scale=body.home*Vector3(1.+.16*a,1.-.22*smoothstep(0.,.4,a),1.+.16*a)
        "dragon":
            # Frozen from the heart. On the last beat there is no dragon any more, only ice.
            body.ice=smoothstep(0.,.30,a)*1.3
            node.position=body.origin+Vector3(.05*sin(a*260.)*float(a>.2),.2*size*smoothstep(0.,.2,a),0.)
            node.rotation=Vector3(0.,body.yaw,0.)
            node.scale=body.home*(1. if a<.445 else .001)
        "phoenix":
            # She burns up in the air and comes down as embers.
            node.position=body.origin+Vector3.UP*size*1.6*smoothstep(0.,.35,a)
            node.rotation=Vector3(0.,body.yaw+5.*a*a,0.)
            node.scale=body.home*maxf(.001,1.-smoothstep(.22,.47,a))
        "seagod":
            # He does not fall: the sea he is made of takes him back, standing.
            node.position=body.origin+Vector3.DOWN*size*7.4*pow(smoothstep(.10,.92,a),1.25)
            node.rotation=Vector3(.03*sin(a*12.),body.yaw,-.10*a)
        "leviathan":
            # Wound down by its own whirlpool.
            node.position=body.origin+Vector3.DOWN*size*6.4*pow(smoothstep(.18,1.,a),1.3)
            node.rotation=Vector3(.35*smoothstep(.1,.6,a),body.yaw+9.*a*a,-.9*smoothstep(.25,.9,a))
        "turtle":
            # An island that founders: a long list, then level, then gone.
            node.position=body.origin+Vector3.DOWN*size*5.6*pow(smoothstep(.34,1.,a),1.5)
            node.rotation=Vector3(.42*smoothstep(.05,.45,a)*(1.-.6*smoothstep(.6,1.,a)),body.yaw,-.12*smoothstep(.3,.7,a))
        "jelly":
            # The bell empties like a sail without wind.
            var soft=smoothstep(.04,.45,a)
            node.scale=body.home*Vector3(1.+.34*soft,1.-.58*soft,1.+.34*soft)
            node.position=body.origin+Vector3.DOWN*size*4.8*pow(smoothstep(.42,1.,a),1.3)
            node.rotation=Vector3(.12*sin(a*10.),body.yaw+.3*a,0.)
        "scorpion":
            # It was a constellation. The body goes out and the stars stay for a moment.
            node.position=body.origin+Vector3.UP*size*.5*a
            node.rotation=Vector3(0.,body.yaw,0.)
            node.scale=body.home*maxf(.001,1.-smoothstep(.40,.47,a))
        _:return false
    return true

const LIVING=[1,2,3,4,6,7,8,9,10]
# One beat of a ruler's fall. True when its own ending is used instead of blasts.
static func ruler(g,f,at,last):
    if f.zone not in LIVING and f.zone!=5:return false
    var s=g.artillery.pyre.shows
    if f.beat==0:s.show("fall%d"%f.zone,g.to3(f.p,0.),4.1,{"size":f.size,"dir":f.dir,"from":g.to3(f.p,0.)})
    g.powder.at(g,"splash_big" if last else "splash",at,0. if last else -4.,.7)
    return true
