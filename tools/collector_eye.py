"""The eye of the Collector, painted: art/eye_skin.jpg (socket, lids, brow), eye_ball.jpg (the white and its veins), eye_iris.png, eye_lash.png.
python tools/collector_eye.py   then import. bottle_glass.gdshader puts them together, moves the lid and the gaze.
Frame of the skin: x -2.1..2.1, y 1.75..-1.45, the pupil at 0. The line of the lids is the same as in the shader."""
import numpy as np,pathlib
from PIL import Image,ImageDraw,ImageFilter
from scipy.ndimage import gaussian_filter as blur
OUT=pathlib.Path(__file__).resolve().parents[1]/'game/art';g=np.random.default_rng(13)
W,H=1024,780;X,Y=np.meshgrid(np.linspace(-2.1,2.1,W),np.linspace(1.75,-1.45,H));S=W/4.2
ss=lambda a,b,x:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(b-a),0,1))
def up(x):u=np.clip(abs(x)/1.42,0,1);return .70*(1-u**2.2)+.06*x
def low(x):u=np.clip(abs(x)/1.42,0,1);return -.50*(1-u**2.4)+.06*x
def noise(s,n=1,wx=1.):
    o=0
    for k in range(n):q=blur(g.normal(size=(H,W)),(s/2**k,s/2**k*wx));o=o+q/q.std()/2**k
    return o
# ---- form: a height, lit by the candle from the right and the window from the upper left
r=np.hypot(X/1.5,(Y-.08)/1.02);h=.55*np.exp(-r**2*1.1)                                   # the ball under the lids
h+=.42*np.exp(-((Y-1.15-.10*np.cos(X*1.2))/.30)**2)*(1-.25*ss(1.2,2.1,X))                # brow bone
h-=.22*np.exp(-((Y-.80+.10*X*X*.4)/.15)**2)*np.exp(-(X/1.7)**4)                          # hollow above the lid
h+=.22*np.exp(-((Y+.92+.10*X-.16*X*X)/.17)**2)*np.exp(-(X/1.15)**4)                      # the bag under the eye
h+=.55*np.exp(-((X+2.35)/.52)**2)                                                        # side of the nose
def groove(f,w,d,x0,x1,soft=.25):
    global h;m=ss(x0-soft,x0+soft,X)*(1-ss(x1-soft,x1+soft,X));q=Y-f;w=w*1.5;d=d*.62;h-=d*m*np.exp(-(q/w)**2);h+=d*.45*m*np.exp(-((q+w*1.7)/(w*1.5))**2)
groove(up(X)+.20+.03*np.sin(X*5),.030,.105,-1.25,1.30)                                    # crease of the lid
groove(up(X)+.34+.05*X,.022,.035,-.7,1.35);groove(low(X)-.16,.022,.045,-1.15,1.2);groove(low(X)-.30+.06*X,.026,.055,-1.2,.9);groove(low(X)-.52+.10*X,.030,.060,-1.25,.6);groove(low(X)-.74+.16*X,.032,.045,-1.2,.2)
for k,(a,c) in enumerate(((.42,.10),(.20,.03),(-.02,-.05),(-.25,-.12),(-.46,-.20))):groove(.08+a*(X-1.2)*1.0+c+.035*np.sin(X*6+k),.018,.040,1.42+.05*(k%2),1.98,.12)     # crow's feet
for k in range(6):groove(1.52+.045*k+.05*np.sin(X*2.3+k)-.05*X*X*.3,.016,.022,-1.8+.2*k,.2+.3*k)
h+=.0007*noise(1.8)+.0012*noise(6,2)+.0012*noise(3,1,4.)                                     # pores and crepe
gy,gx=np.gradient(h*S*.72);n=np.stack([-gx,gy,np.ones_like(h)],-1);n/=np.linalg.norm(n,axis=-1,keepdims=True)
L=lambda *q:np.clip(n@(np.array(q)/np.linalg.norm(q)),0,1)
key,fill=L(.75,.35,.62),L(-.60,.70,.55);rim=np.clip(1-n[...,2],0,1)
al=np.array([.93,.68,.54])*np.ones((H,W,1));t=noise(26,2);al=al*(1+.045*t[...,None]);red=np.clip(np.exp(-((Y-low(X)+.10)/.16)**2)+.8*np.exp(-((Y-up(X)-.08)/.11)**2),0,1)*np.exp(-(X/1.7)**6)
al=al*(1-red[...,None])+np.array([.84,.47,.40])*red[...,None];bag=np.exp(-((Y+.86)/.22)**2)*np.exp(-(X/1.2)**4)*.45;al=al*(1-bag[...,None])+np.array([.70,.48,.50])*bag[...,None]
for _ in range(16):
    x,y=g.uniform(-2,2),g.choice([g.uniform(.95,1.7),g.uniform(-1.4,-.8)]);q=np.exp(-(((X-x)**2+(Y-y)**2)/g.uniform(.02,.055)**2))*g.uniform(.15,.4);al*=(1-q[...,None]*np.array([.35,.5,.55]))
ao=np.clip(.86+(h-blur(h,26))*1.9,.42,1.12)[...,None]
col=al*(np.array([1.06,.86,.66])*key[...,None]**1.15*.98+np.array([.46,.56,.70])*fill[...,None]*.46+np.array([.17,.12,.13]))*ao
half=lambda q:(n@(np.array(q)/np.linalg.norm(q)+np.array([0,0,1])))/np.linalg.norm(np.array(q)/np.linalg.norm(q)+np.array([0,0,1]))
col+=np.array([1.,.80,.52])*(np.clip(half((.75,.35,.62)),0,1)**38)[...,None]*.16+np.array([.6,.75,.9])*(np.clip(half((-.6,.7,.55)),0,1)**30)[...,None]*.10
edge=np.exp(-((Y-up(X))/.035)**2)*(abs(X)<1.44);col=col*(1-.35*edge[...,None])+np.array([.62,.30,.25])*.35*edge[...,None];wet=np.exp(-((Y-low(X)-.012)/.022)**2)*(abs(X)<1.35);col+=wet[...,None]*np.array([.52,.44,.38])*.55
im=Image.fromarray((np.clip(col,0,1)**.92*255).astype('u1')).resize((W*2,H*2),Image.LANCZOS)
def strand(d,p,a,l,bend,w,c,n=9,s=1.,of=(2.1,1.75),sc=S*2):
    q=np.array(p,float);P=[q.copy()]
    for i in range(n):q=q+l/n*np.array([np.cos(a),np.sin(a)]);a+=bend/n;P.append(q.copy())
    P=[((x+of[0])*sc,(of[1]-y)*sc) for x,y in P]
    for i in range(n):d.line([P[i],P[i+1]],fill=c,width=max(1,round(w*(1-(i/n)**1.6*.85))))
# ---- brow: long silver hairs, shadow first
sh=Image.new('L',im.size,0);d=ImageDraw.Draw(sh);hairs=[]
for _ in range(1500):
    x=g.uniform(-1.62,1.72);m=1.17-.15*x*x*.55+.10*x*.6;t=g.normal()*.5;y=m+t*.17*(1-.35*max(0,x));a=(1.15-.72*(x+1.6)/3.2*1.25)+g.normal()*.34-(t*.5);hairs.append((x,y,a,g.uniform(.16,.50)*(1+.35*np.sin(x*3.1+1)),g.uniform(-1.1,-.1),t,g.random()))
for x,y,a,l,b,t,u in hairs[::2]:strand(d,(x+.02,y-.05),a,l,b,5,150)
im=Image.composite(Image.new('RGB',im.size,(62,34,26)),im,sh.filter(ImageFilter.GaussianBlur(7)).point(lambda v:int(v*.75)));d=ImageDraw.Draw(im)
for x,y,a,l,b,t,u in sorted(hairs,key=lambda q:-q[5]+q[6]*1.2):
    k=u;warm=ss(.1,1.7,np.float64(x));c=np.array([118,112,116])*(1-k)+np.array([236,234,232])*k;c=c*(1-.35*warm)+np.array([255,214,160])*(.35*warm)*(.55+.45*k);strand(d,(x,y),a,l,b,g.choice([2,3,3,4]),tuple(int(v) for v in np.clip(c,0,255)))
im.resize((W,H),Image.LANCZOS).save(OUT/'eye_skin.jpg',quality=93)
# ---- the white: a ball, veins from the corners, the pink corner by the nose
BW,BH=768,360;U,V=np.meshgrid(np.linspace(-1.5,1.5,BW),np.linspace(.78,-.62,BH));z=np.sqrt(np.clip(1-(U/1.75)**2-(V/1.35)**2,.02,1));nn=np.stack([U/1.75,V/1.35,z],-1)
lit=lambda *q:np.clip(nn@(np.array(q)/np.linalg.norm(q)),0,1)[...,None];c=np.array([.92,.88,.82])*(.30+np.array([1.,.86,.66])*lit(.6,.35,.7)*.62+np.array([.55,.68,.85])*lit(-.6,.7,.5)*.30);c*=(1-.38*ss(.75,1.45,abs(U)))[...,None]*np.array([1,.93,.90])**ss(.6,1.4,abs(U))[...,None]
im=Image.fromarray((np.clip(c,0,1)*255).astype('u1')).resize((BW*3,BH*3),Image.LANCZOS);ov=Image.new('L',im.size,0);d=ImageDraw.Draw(ov)
def vein(p,a,l,w,k=0):
    q=np.array(p,float);st=.02
    for i in range(int(l/st)):
        a+=g.normal()*.28;e=q+st*np.array([np.cos(a),np.sin(a)]);d.line([((q[0]+1.5)*BW,(.78-q[1])*BW),((e[0]+1.5)*BW,(.78-e[1])*BW)],fill=int(200*(1-i*st/l*.7)),width=max(1,round(w*(1-i*st/l))));q=e
        if k<2 and g.random()<.11:vein(q,a+g.choice([-1,1])*.6,(l-i*st)*.6,w*.6,k+1)
for s in(-1,1):
    for k in range(16):vein((s*1.45,.06*s+g.uniform(-.30,.30)),(0 if s<0 else np.pi)+g.uniform(-.4,.4),g.uniform(.35,.85),g.uniform(3,7))
im=Image.composite(Image.new('RGB',im.size,(186,52,44)),im,ov.filter(ImageFilter.GaussianBlur(1.6)).point(lambda v:int(v*.80))).resize((BW,BH),Image.LANCZOS);c=np.asarray(im,float)/255
k=np.exp(-(((U+1.36)/.13)**2+((V+.10)/.12)**2)**1.5)[...,None];c=c*(1-k)+np.array([.80,.38,.34])*k*(1+.25*np.exp(-(((U+1.34)/.03)**2+((V+.06)/.03)**2)))[...,None]
Image.fromarray((np.clip(c,0,1)*255).astype('u1')).save(OUT/'eye_ball.jpg',quality=93)
# ---- iris: fibres that run to the pupil, a gold collar, a dark limb
N=512;A,B=np.meshgrid(np.linspace(-1,1,N),np.linspace(1,-1,N));R=np.hypot(A,B);T=np.arctan2(B,A)
def fib(n,seed,warp):
    q=np.random.default_rng(seed).random((7,n));t=(T/(2*np.pi)%1)*n+warp*np.sin(R*9+T*3);i=np.floor(t).astype(int);f=t-i;f=f*f*(3-2*f);k=np.clip(R*6,0,5.99);j=k.astype(int);w=k-j;return ((q[j,i%n]*(1-f)+q[j,(i+1)%n]*f)*(1-w)+(q[j+1,i%n]*(1-f)+q[j+1,(i+1)%n]*f)*w)
f=.5*fib(150,1,.8)+.3*fib(64,2,.5)+.2*fib(300,3,1.2);f=np.clip((f-.5)*2.1+.5,0,1)[...,None]
c=np.array([.08,.26,.38])*(1-f)+np.array([.62,.90,.96])*f;c=c*(1-.35*ss(.45,.9,R)[...,None]);gold=(np.exp(-((R-.40-.05*(f[...,0]-.5)*2)/.11)**2))[...,None];c=c*(1-gold*.85)+(np.array([.72,.40,.10])*(1-f)+np.array([1.,.83,.42])*f)*gold*.85
for i in range(9):a=g.uniform(0,6.28);q=.55+.2*g.random();c*=(1-.55*np.exp(-(((A-q*np.cos(a))**2+(B-q*np.sin(a))**2)/.05**2)))[...,None]   # crypts
c*=(1-.85*ss(.80,.985,R))[...,None];c*=(.62+.60*np.clip(.5-.45*B-.35*A,0,1))[...,None]      # light comes through from the far side
c*=(1-ss(.335,.285,R))[...,None];c+=np.array([.01,.012,.02]);a=1-ss(.94,.995,R)
Image.fromarray((np.dstack([np.clip(c,0,1),a])*255).astype('u1')).save(OUT/'eye_iris.png')
# ---- lashes along the edge of the lid: x -1.6..1.6, y 0 at the root to 1 at the tip
LW,LH=1024,256;im=Image.new('RGBA',(LW*2,LH*2),(90,70,66,0));d=ImageDraw.Draw(im)
for i in range(230):
    x=-1.38+2.78*((i+g.random())/230);u=(x+.1)/1.45;l=g.uniform(.55,.95)*(1-.35*abs(u));a=np.pi/2-.62*u+g.normal()*.10;k=g.random()**1.5;c=np.array([54,40,40])*(1-k)+np.array([206,202,204])*k
    q=np.array([x,0.]);P=[q.copy()];b=-.75*np.sign(u+.02)*abs(u)**.5-g.uniform(-.2,.2)
    for j in range(12):q=q+np.array([np.cos(a)*.42*l/12,np.sin(a)*l/12]);a+=b/12;P.append(q.copy())
    P=[((x+1.6)/3.2*LW*2,(1-y)*LH*2) for x,y in P]
    for j in range(12):d.line([P[j],P[j+1]],fill=(*[int(v) for v in c],255),width=max(1,round(9*(1-(j/12)**1.3*.9))))
im.resize((LW,LH),Image.LANCZOS).save(OUT/'eye_lash.png')
for n in('eye_skin.jpg','eye_ball.jpg','eye_iris.png','eye_lash.png'):print(n,(OUT/n).stat().st_size//1024,'KB')
