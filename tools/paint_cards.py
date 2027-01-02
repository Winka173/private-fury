"""Turns a raw shot of the game into a painted card: broad flat strokes, edges kept, light and dark drawn apart, a glow, a vignette.
Tones: gold, ice, ember, storm, deep."""
import sys,numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as blur,uniform_filter,zoom
def strokes(a,r):
    """Kuwahara with eight soft sectors along the picture's own grain."""
    l=a.mean(-1);g=lambda x:blur(x,2.2);gx=np.gradient(l,axis=1);gy=np.gradient(l,axis=0);e,f,h=g(gx*gx),g(gx*gy),g(gy*gy);ang=.5*np.arctan2(2*f,e-h)+np.pi/2;H,W=l.shape;Y,X=np.mgrid[:H,:W];best=np.zeros_like(a);tot=np.zeros((H,W,1))
    for k in range(8):
        t=ang+k*np.pi/4;s=np.zeros_like(a);q=np.zeros_like(a);n=0
        for d in np.linspace(.5,r,5):
            for w in(-.32,0,.32):
                u=np.cos(t+w)*d*(1.5 if k%4==0 else .8);v=np.sin(t+w)*d*(1.5 if k%4==0 else .8);c=a[np.clip((Y+v).round().astype(int),0,H-1),np.clip((X+u).round().astype(int),0,W-1)];s+=c;q+=c*c;n+=1
        m=s/n;var=np.maximum(q/n-m*m,0).sum(-1,keepdims=True);w=1/(1+(var*4000)**2.5);best+=m*w;tot+=w
    return best/np.maximum(tot,1e-9)
TONE={'gold':((1.10,.98,.80),(.16,.24,.42)),'ice':((1.02,1.06,1.10),(.10,.22,.46)),'ember':((1.18,.90,.72),(.20,.08,.18)),'storm':((.98,1.0,1.10),(.08,.10,.30)),'deep':((.96,1.08,1.06),(.04,.18,.26))}
def paint(a,tone,r=6):
    hi,lo=TONE[tone];a=strokes(strokes(a,r),r*.6);l=a.mean(-1,keepdims=True);c=np.clip((a-.5)*1.16+.5,0,1);c=c*(np.array(hi)*l+(1-l))+np.array(lo)*(1-l)**3*.30;s=c.mean(-1,keepdims=True);c=s+(c-s)*1.20
    b=np.clip(c-.72,0,1);c=c+np.stack([blur(b[...,k],14) for k in range(3)],-1)*.9;sharp=c-np.stack([blur(c[...,k],1.6) for k in range(3)],-1);c=c+sharp*.7
    H,W=c.shape[:2];Y,X=np.mgrid[-1:1:H*1j,-1:1:W*1j];return np.clip(c*(1-.42*np.clip(np.hypot(X*.85,Y*.95)-.45,0,1)[...,None]),0,1)
SKY={'gold':('2f6fb4','ffd9a0','ffb45c'),'ice':('12305e','5fd6c0','8ff0d0'),'ember':('1c0c18','c2451e','ff8a2a')}
def heaven(a,tone):
    """The empty sky of a fortress shot: found from the top edge, painted over with light, rays and banks of cloud."""
    from scipy.ndimage import label,binary_erosion,binary_closing
    if tone not in SKY:return a
    H,W=a.shape[:2];l=blur(a.mean(-1),1.);flat=np.hypot(*np.gradient(l))<.0075;grey=(np.ptp(a,-1)<.30)&(a[...,2]>=a[...,0]-.02);lab,n=label(binary_erosion(flat&grey,iterations=2));ids=set(np.unique(lab[:6]))-{0};m=np.isin(lab,list(ids));m=binary_closing(np.pad(m,8,'edge'),iterations=6)[8:-8,8:-8]
    from scipy.ndimage import binary_dilation
    m=blur(binary_dilation(m,iterations=3).astype(float),1.0)[...,None]
    hx=lambda c:np.array(list(bytes.fromhex(c)))/255.;top,low,sun=map(hx,SKY[tone]);Y,X=np.mgrid[:H,:W];y=np.clip(Y/(H*.34),0,1)[...,None];s=top*(1-y)+low*y;cx,cy=W*.5,H*.10;r=np.hypot(X-cx,(Y-cy)*1.2);g=np.random.default_rng(4);ang=np.arctan2(Y-cy,X-cx)
    s=s+sun*np.exp(-(r/(W*.22))**2)[...,None]*.55+sun*(np.clip(np.sin(ang*17+1)*np.sin(ang*7),0,1)*np.exp(-r/(W*.35)))[...,None]*.25
    n1=blur(g.normal(size=(H,W)),(9,46));n1/=n1.std();n2=blur(g.normal(size=(H,W)),(22,90));n2/=n2.std();c=n1*.5+n2;k=np.clip((c-.35)/.5,0,1)[...,None];edge=np.clip((np.roll(c,7,0)-c)*1.4,0,1)[...,None]
    if tone=='ice':
        band=np.exp(-((Y-H*(.07+.035*np.sin(X/W*7.)+.012*np.sin(X/W*23)))/(H*.035))**2)*(.75+.25*np.sin(X/W*24+np.sin(X/W*9)*2));s=s+np.array([.25,.95,.70])*band[...,None]*.75;k*=.35
    s=s*(1-k*.55)+(low*.55+.35*sun+.12)*k*.55+sun*edge*k*.5;return a*(1-m)+np.clip(s,0,1)*m
# The part of each shot that makes the picture: left, top, right, bottom of 1440x1080
CARDS={'fort0':('gold',(54,0,1386,999)),'fort1':('ice',(54,0,1386,999)),'fort2':('ember',(54,0,1386,999)),'fleet0':('gold',(60,150,1200,1005)),'fleet1':('storm',(180,80,1420,1010)),'fleet2':('deep',(190,80,1430,1010)),'chief0':('gold',(40,60,1400,1080)),'chief1':('storm',(40,0,1400,1020)),'chief2':('deep',(40,0,1400,1020))}
if __name__=='__main__':
    # python tools/paint_cards.py [names]   from tmp/look/raw_<name>.png (siege_shots, fleet_shots SHOT=card) to game/art/paint
    import pathlib
    root=pathlib.Path(__file__).resolve().parents[1]
    for name in sys.argv[1:] or CARDS:
        tone,box=CARDS[name];im=Image.open(root/('tmp/look/raw_%s.png'%name)).convert('RGB').resize((1440,1080),Image.LANCZOS).crop(box);im=im.resize((1440,1080),Image.LANCZOS);a=np.asarray(im,float)/255
        Image.fromarray((paint(heaven(a,tone) if name.startswith('fort') else a,tone)*255).astype('u1')).resize((960,720),Image.LANCZOS).save(root/('game/art/paint/%s.png'%name));print(name,flush=True)
