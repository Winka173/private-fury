extends RefCounted
# Wall time between frames, including stalls. Never use the clamped combat dt.
var enabled=false
var label=""
var samples=PackedFloat32Array()
var last=0
var elapsed=0.
var slow=0
var fast=0
var base=1.
var scale=1.
var previous_request=0
var input_ms=-1.

func reset(value:float):
    last=0
    elapsed=0.
    slow=0
    fast=0
    base=value
    scale=value
    samples.clear()
    label=""
    previous_request=0
    input_ms=-1.

func mark_input():
    if enabled and not previous_request and not RenderingServer.frame_post_draw.is_connected(finish_input):
        previous_request=Time.get_ticks_usec()
        RenderingServer.frame_post_draw.connect(finish_input,CONNECT_ONE_SHOT)

func finish_input():
    if previous_request:
        input_ms=(Time.get_ticks_usec()-previous_request)*.001
        previous_request=0

# True when the scale has nothing left to give.
var stuck=0
# Separate entry and exit thresholds keep the renderer from bouncing between scales.
func tune(mean_ms:float,p95:float,target:float):
    slow=slow+1 if mean_ms>target*1.21 and p95>target*1.24 else 0
    fast=fast+1 if mean_ms<target*1.045 and p95<target*1.16 else 0
    if slow>=3:
        var least=maxf(minf(base,.5),base*.72)
        stuck=stuck+1 if scale<=least+.001 else 0
        scale=maxf(least,scale-.075)
        slow=0
    elif fast>=9:
        scale=minf(base,scale+.05)
        stuck=0
        fast=0

func sample(g):
    var adaptive=not g.ui.desktop and g.d.adaptive
    if g.mode=="home" and not is_equal_approx(scale,base):
        g.get_viewport().scaling_3d_scale=base
        reset(base)
    if g.mode!="play" or g.ui.cover or g.reveal or g.finale>0. or not (enabled or adaptive):
        if last:
            last=0
            samples.clear()
            label=""
            input_ms=-1.
            elapsed=0.
            fast=0
            slow=0
        return
    var now=Time.get_ticks_usec()
    var us=now-last
    last=now
    if us==now:return
    elapsed+=us*.000001
    samples.append(us*.001)
    if elapsed<1.:return
    samples.sort()
    var mean=elapsed*1000./samples.size()
    var p95=samples[ceili(.95*samples.size())-1]
    if adaptive:
        var old=scale
        tune(mean,p95,1000./maxi(30,Engine.max_fps))
        if stuck>=2 and g.has_method("set_tier"):
            stuck=0
            if g.tiers.step_down(g):return
        if absf(old-scale)>.001:g.get_viewport().scaling_3d_scale=scale
    if enabled:
        var device="PAD" if g.controls.gamepad else ("PC" if g.ui.desktop else "CHẠM")
        label="%d FPS    P95 %.1f ms    3D %d%%    %s"%[roundi(1000./mean),p95,roundi(100.*scale),device]
        if input_ms>=0.:label+=" %.1f ms"%input_ms
    samples.clear()
    elapsed=0.
