import numpy as np
from PIL import Image,ImageFilter
from scipy.ndimage import gaussian_filter,distance_transform_edt
import os,glob
U='../proto/game/art/ui/';os.makedirs(U,exist_ok=True);rng=np.random.default_rng(4);K=3
def sdf(w,h,r,inset=0):
    y,x=np.mgrid[0:h*K,0:w*K]/K+.5/K
    qx=abs(x-w/2)-(w/2-inset-r);qy=abs(y-h/2)-(h/2-inset-r)
    return np.hypot(np.maximum(qx,0),np.maximum(qy,0))+np.minimum(np.maximum(qx,qy),0)-r
def cov(d):return np.clip(.5-d*K/1.4,0,1)
def light(H,k=1.,spec=.5,gl=24):
    gy,gx=np.gradient(H*K);n=np.dstack([-gx*k,-gy*k,np.ones_like(H)]);n/=np.linalg.norm(n,axis=2,keepdims=True)
    L=np.array([-.45,-.72,.62]);L/=np.linalg.norm(L);d=np.clip(n@L,0,1);h=L+np.array([0,0,1.]);h/=np.linalg.norm(h)
    return d,np.clip(n@h,0,1)**gl*spec
def bump(d,w):# rounded ridge where 0<-d<w
    t=np.clip(-d/w,0,1);return np.sqrt(np.clip(1-(2*t-1)**2,0,1))*w*.5
def streak(h,w,a,b,amp):
    n=gaussian_filter(rng.normal(size=(h*K,w*K)),(a*K,b*K));return n/n.std()*amp
def comp(base,rgb,a):
    a=a[...,None];base[...,:3]=rgb*a+base[...,:3]*(1-a);base[...,3:]=a+base[...,3:]*(1-a)
def save(im,name,w,h):
    a=np.clip(im,0,1);p=a.copy();p[...,:3]*=p[...,3:]
    q=np.asarray(Image.fromarray((p*255).astype('uint8'),'RGBA').resize((w,h),Image.BOX)).astype(float)/255
    q[...,:3]/=np.maximum(q[...,3:],1e-3);Image.fromarray((np.clip(q,0,1)*255).astype('uint8'),'RGBA').save(U+name+'.png')
def C(h):return np.array([int(h[i:i+2],16)/255 for i in(0,2,4)])
def ridge(im,d,wd,col,spec=.8,noise=None):
    m=cov(d)*cov(-d-wd);H=bump(d,wd);l,s=light(H,1.25,spec);t=l*1.25+.12
    if noise is not None:t=t+noise
    comp(im,col*t[...,None]+s[...,None]*np.array([1,.93,.75]),m)
def shadow(im,w,h,r,ins,off,blur,a):
    m=gaussian_filter(np.roll(cov(sdf(w,h,r,ins)),int(off*K),0),blur*K);comp(im,np.zeros(3)+.01,m*a)
BR=C('c98f3e');BD=C('8d5a24')
def wood(w,h,col,vert=False):
    n=streak(h,w,1.1,26,.13) if not vert else streak(h,w,26,1.1,.13);f=streak(h,w,.35,12,.055) if not vert else streak(h,w,12,.35,.055)
    return col*(1+n+f)[...,None]
def button(name,w,h,kind):
    im=np.zeros((h*K,w*K,4));shadow(im,w,h,15,7,4,3,.75);y=np.mgrid[0:h*K,0:w*K][0]/(h*K)
    d=sdf(w,h,14,6)
    lip={'gold':'5a3310','green':'1d4a1c','wood':'150c07','red':'3e0d08','off':'0c1216'}[kind]
    d2=sdf(w,h,14,6);comp(im,C(lip),cov(d2))
    f=np.roll(d,-int(5*K),0);f=np.maximum(f,d) # face sits above its lip
    face=cov(f);br=streak(h,w,.5,30,.035)
    if kind=='gold':b=(C('ffd98a')*(1-y)[...,None]+C('c07a28')*y[...,None])*(1+br)[...,None]
    if kind=='green':b=(C('9fe05c')*(1-y)[...,None]+C('3f8f32')*y[...,None])*(1+streak(h,w,6,6,.03))[...,None]
    if kind=='red':b=(C('e0603f')*(1-y)[...,None]+C('8c2417')*y[...,None])*(1+streak(h,w,6,6,.03))[...,None]
    if kind=='wood':b=wood(w,h,C('5b3820'))*(1.18-.45*y)[...,None]
    if kind=='off':b=wood(w,h,C('2b3338'))*(1.05-.3*y)[...,None]
    comp(im,b,face)
    inner=f+3.5;g=np.exp(-((f+5.5)/2.2)**2)*np.clip(1-y*2.1,0,1)
    comp(im,np.ones(3),face*g*(.60 if kind!='wood' else .22))
    comp(im,np.zeros(3),face*np.exp(-((f+3)/4.)**2)*np.clip(y*2.2-1,0,1)*.38)
    if kind in('green','red','gold'):comp(im,np.ones(3),cov(f+8)*np.clip(1-y*2.35,0,1)*(.20))
    ridge(im,f,3.4 if kind!='off' else 2.2,{'gold':C('f2bf62'),'green':BR,'wood':BR,'red':BR,'off':C('4a565c')}[kind],.8)
    save(im,'btn_'+kind,w,h)
for k in('gold','green','wood','red','off'):button(k,128,96,k)
def rivet(im,w,h,cx,cy,r):
    y,x=np.mgrid[0:h*K,0:w*K]/K+.5/K;d=np.hypot(x-cx,y-cy)-r
    comp(im,np.zeros(3),gaussian_filter(np.roll(cov(d-1.2),int(2*K),0),1.5*K)*.7)
    H=np.sqrt(np.clip(r*r-(d+r)**2,0,None));l,s=light(H,1.,.9,18);comp(im,C('e0a850')*(l*1.15+.12)[...,None]+s[...,None],cov(d))
def frame():
    w=h=256;im=np.zeros((h*K,w*K,4));shadow(im,w,h,20,8,5,6,.8);d=sdf(w,h,18,9)
    y,x=np.mgrid[0:h*K,0:w*K]/K
    ho=wood(w,h,C('63391d'));ve=wood(w,h,C('5a331a'),True)
    side=(np.minimum(x,w-x)<np.minimum(y,h-y))[...,None];wd=np.where(side,ve,ho)
    t=np.clip(-d/26,0,1);sh=.62+.62*np.sin(np.pi*np.clip(t,0,1))**.7;comp(im,wd*sh[...,None],cov(d))
    miter=np.exp(-((np.minimum(x,w-x)-np.minimum(y,h-y))/1.1)**2);comp(im,np.zeros(3),cov(d)*miter*.55)
    q=d+26;yy=(y/h)
    ena=(C('0d3040')*(1.25-.55*yy)[...,None])*(1+streak(h,w,9,9,.03))[...,None];comp(im,ena,cov(q))
    comp(im,np.zeros(3),cov(q)*np.exp(-((q)/11)**2)*.72)
    ridge(im,d,5,BR);ridge(im,q+4 -4,4.5,BR)
    # corner plates
    a=np.minimum(x,w-x);b=np.minimum(y,h-y);c=np.maximum(np.maximum(a,b)-62,(np.minimum(a,b)-37));c=np.maximum(c,d+1);cc=np.maximum(c,-(np.hypot(a-62,b-62)-27))
    H=np.clip(-cc,0,3.5);l,s=light(gaussian_filter(H,.5*K),1.2,.7);comp(im,np.zeros(3),gaussian_filter(cov(cc-1),2*K)*.5);comp(im,C('b77d33')*((l*1.25+.1)*(1+streak(h,w,1,8,.05)))[...,None]+s[...,None]*.8,cov(cc))
    for cx in(24,w-24):
        for cy in(24,h-24):rivet(im,w,h,cx,cy,6.5)
    for cx,cy in((51,22),(22,51)):
        for fx in(0,1):
            for fy in(0,1):rivet(im,w,h,w-cx if fx else cx,h-cy if fy else cy,3.6)
    save(im,'frame',w,h)
frame()
def tile():
    w=h=96
    im=np.zeros((h*K,w*K,4));d=sdf(w,h,13,4);y=np.mgrid[0:h*K,0:w*K][0]/(h*K)
    comp(im,np.ones(3)*(1.0-.38*y)[...,None],cov(d));comp(im,np.zeros(3),cov(d)*np.exp(-(d/7)**2)*.55);save(im,'tile',w,h)
    im=np.zeros((h*K,w*K,4));shadow(im,w,h,13,4,2,2,.5);im[...,3]*=(1-cov(d+3));ridge(im,d,4.5,np.ones(3)*.86,.55);save(im,'rim',w,h)
    im=np.zeros((h*K,w*K,4));shadow(im,w,h,14,3,3,3,.6);im[...,3]*=(1-cov(d+4));ridge(im,d,7.,np.ones(3)*.86,.6);save(im,'rim_bold',w,h)
tile()
def plaque():
    w,h=224,96;im=np.zeros((h*K,w*K,4));shadow(im,w,h,10,8,5,4,.8);d=sdf(w,h,10,8);y=np.mgrid[0:h*K,0:w*K][0]/(h*K)
    comp(im,wood(w,h,C('7a4a26'))*(1.2-.5*y)[...,None],cov(d));comp(im,np.zeros(3),cov(d)*np.exp(-(d/8)**2)*.45);ridge(im,d,4.5,BR)
    for cx in(24,w-24):rivet(im,w,h,cx,48,5.5)
    save(im,'plaque',w,h)
plaque()
def track():
    w,h=64,28;im=np.zeros((h*K,w*K,4));d=sdf(w,h,11,2);comp(im,C('04121a'),cov(d));comp(im,np.zeros(3),cov(d)*np.clip(1-np.mgrid[0:h*K,0:w*K][0]/(h*K)*2,0,1)*.7);ridge(im,d,3.,BD,.5);save(im,'track',w,h)
    w,h=48,20;im=np.zeros((h*K,w*K,4));d=sdf(w,h,8,1);y=np.mgrid[0:h*K,0:w*K][0]/(h*K);comp(im,np.ones(3)*(1.-.45*y)[...,None],cov(d));comp(im,np.ones(3),cov(d+3)*np.exp(-((y-.27)/.11)**2)*.75);im[...,:3]=np.minimum(im[...,:3],1);save(im,'fill',w,h)
track()
def disc():
    w=h=160;im=np.zeros((h*K,w*K,4));shadow(im,w,h,70,9,4,4,.8);d=sdf(w,h,70,9);y=np.mgrid[0:h*K,0:w*K][0]/(h*K)
    comp(im,C('0f3546')*(1.3-.7*y)[...,None],cov(d));comp(im,np.zeros(3),cov(d)*np.exp(-((d+9)/9)**2)*.6);ridge(im,d,10,BR);save(im,'disc',w,h)
disc()
def pill():
    w,h=128,56;im=np.zeros((h*K,w*K,4));shadow(im,w,h,20,5,2,3,.7);d=sdf(w,h,20,5);y=np.mgrid[0:h*K,0:w*K][0]/(h*K);comp(im,C('0a2430')*(1.2-.5*y)[...,None],cov(d)*.95);ridge(im,d,3.4,BR);save(im,'pill',w,h)
pill()
# parchment and rays
w,h=512,512
n=sum(gaussian_filter(rng.normal(size=(h,w)),s,mode='wrap')*s*k for s,k in((2,.5),(9,1.),(40,1.6)));n/=n.std()
p=C('dcbd86')*(1+.055*n)[...,None];Image.fromarray((np.clip(p,0,1)*255).astype('uint8')).save(U+'parchment.png')
y,x=np.mgrid[0:512,0:512]-255.5;a=np.arctan2(y,x);r=np.hypot(x,y)/256
ra=(np.clip(np.sin(a*9)*.5+.5,0,1)**1.6*.7+np.clip(np.sin(a*23+1)*.5+.5,0,1)**3*.4)*np.clip(1-r,0,1)**1.1
Image.fromarray(np.dstack([np.full((512,512,3),255,'uint8'),(np.clip(ra,0,1)*255).astype('uint8')])).save(U+'rays.png')
gl=np.clip(1-r,0,1)**2;Image.fromarray(np.dstack([np.full((512,512,3),255,'uint8'),(gl*255).astype('uint8')])).resize((256,256)).save(U+'glow.png')
