"""Whale, dolphin and the small fish of the open sea (art/blue_swim0..2), for pelagic.gdshader: x forward, water at y 0.
python tools/swimmers.py   then   bake.gd -- blue_swim"""
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import v,rgb
from carve import limb,ball,join,cut,carve,lay,mix,vface
def two(P,C):C=[np.asarray(rgb(c),float) for c in C];vface(P,C);vface(P[::-1],C[::-1])
def tube(P,X,Yc,W,U,D,k=.8):
    x=np.clip(P[:,0],X[0],X[-1]);y=P[:,1]-np.interp(x,X,Yc);w=np.interp(x,X,W);h=np.where(y>0,np.interp(x,X,U),np.interp(x,X,D));return (np.sqrt((P[:,2]/w)**2+(y/h)**2+((P[:,0]-x)/.05)**2)-1)*np.minimum(w,h)*k
def whale():
    X=[-1.30,-1.05,-.70,-.30,.10,.45,.78,1.02,1.12];f=lambda P:body(P)
    def body(P):
        d=tube(P,X,[.02,.0,-.01,-.02,-.02,-.02,-.02,-.03,-.03],[.030,.055,.125,.215,.290,.300,.250,.150,.06],[.035,.065,.125,.185,.215,.205,.150,.085,.04],[.035,.060,.130,.215,.285,.290,.230,.130,.05])
        d=d+.0075*np.cos(np.arctan2(P[:,2],-P[:,1]-.02)*19)*(P[:,1]<-.07)*(P[:,0]>.05)          # throat folds
        d=join(d,limb(P,(-.30,.155,0),(-.52,.165,0),.045,.012),.05);d=join(d,limb(P,(.62,.155,0),(.98,.075,0),.020,.012),.03)   # hump, ridge before the blowhole
        for s in(-1,1):d=join(d,ball(P,(.63,.02,s*.265),(.05,.035,.03)),.03)
        return d
    def hue(m,n):
        t=np.clip((-.045-m[:,1]-.08*np.clip(m[:,0]-.1,0,1)+.05)/.09,0,1);c=mix('2c4a63','4d7592',np.clip(n[:,1]*.6+.35,0,1));c=c*(.90+.16*np.sin(m[:,0]*23+m[:,2]*31)[:,None]*(m[:,1]>0)[:,None]*.6);return c*(1-t[:,None])+mix('a9bfc6','e6eee9',-n[:,1]*.5+.5)*t[:,None]
    lay(carve(body,(-1.45,-.42,-.45),(1.25,.32,.45),.030,760),hue,0,.03)
    for s in(-1,1):
        # Long flippers, white below and at the edge; flukes with a notch
        a,b,c,d,e=v(.40,-.10,s*.24),v(.14,-.13,s*.27),v(-.12,-.15,s*.60),v(-.30,-.12,s*.88),v(.02,-.10,s*.62)
        for P,C in(((a,e,c,b),('3b5f7a','d4dfe0','5d8298','2c4a63')),((e,d,c),('d4dfe0','f0f4ee','7fa0ae'))):two(list(P),C)
        o=v(-1.24,.03,0)
        for P,C in(((o,o+v(-.02,.01,s*.26),o+v(-.20,.02,s*.30),o+v(-.13,.01,0)),('3b5f7a','4d7592','2c4a63','2c4a63')),((o+v(-.02,.01,s*.26),o+v(-.16,.04,s*.52),o+v(-.30,.05,s*.58),o+v(-.20,.02,s*.30)),('4d7592','6a93aa','d4dfe0','2c4a63'))):two(list(P),C)
        lay(carve(lambda P:ball(P,(.645,.028,s*.292),.016),(.6,-.02,min(s*.26,s*.33)),(.69,.07,max(s*.26,s*.33)),.006,16),'0d1820')
    for x,z in((.60,.022),(.60,-.022)):two([v(x-.03,.192,z-.01),v(x+.03,.186,z-.010),v(x+.03,.186,z+.010),v(x-.03,.192,z+.01)],['101c26']*4)
    g=np.random.default_rng(4)
    for i in range(16):   # barnacles
        x=g.uniform(.55,1.0);z=g.uniform(-.12,.12);y=.20-.17*max(0,x-.6)**1.2-.9*z*z;o=v(x,y-.012,z);r=g.uniform(.010,.020);P=[o+v(r*cos(a),0,r*sin(a)) for a in(0,2.1,4.2)];t=o+v(0,r*1.3,0)
        for k in range(3):two([P[k],P[(k+1)%3],t],['9fb0a8','9fb0a8','e6e8d8'])
def dolphin():
    X=[-1.30,-1.0,-.60,-.15,.25,.55,.80,.90]
    def body(P):
        d=tube(P,X,[0,0,.01,.02,.02,.01,0,0],[.025,.055,.13,.215,.235,.20,.12,.06],[.03,.07,.15,.22,.235,.20,.13,.07],[.03,.065,.13,.20,.225,.19,.12,.06]);d=join(d,limb(P,(.82,-.045,0),(1.20,-.055,0),.062,.034),.05);return cut(d,limb(P,(.92,-.058,.07),(1.3,-.065,.06),.008,.008),.0)
    def hue(m,n):
        y=m[:,1]+.05*np.sin(m[:,0]*3.4);c=mix('33658c','6ba6c8',np.clip(n[:,1]*.6+.35,0,1));side=np.clip((.03-y)/.06,0,1)[:,None];low=np.clip((-.07-y)/.05,0,1)[:,None];return (c*(1-side)+geo.rgb('9fc6d8')*side)*(1-low)+geo.rgb('f2f7f4')*low
    lay(carve(body,(-1.4,-.35,-.35),(1.35,.4,.35),.028,420),hue,0,.03)
    two([v(.10,.22,0),v(-.20,.50,0),v(-.34,.50,0),v(-.24,.20,0)],['33658c','2a5578','2a5578','33658c'])
    for s in(-1,1):
        two([v(.40,-.08,s*.17),v(.14,-.16,s*.44),v(.02,-.16,s*.46),v(.14,-.09,s*.18)],['33658c','2a5578','6ba6c8','33658c']);two([v(-1.22,.01,0),v(-1.36,.02,s*.34),v(-1.50,.03,s*.42),v(-1.38,.01,s*.04)],['33658c','2a5578','6ba6c8','2a5578'])
        lay(carve(lambda P:ball(P,(.66,.03,s*.175),.022),(.6,-.02,min(s*.14,s*.21)),(.72,.08,max(s*.14,s*.21)),.008,14),'0d1820')
def fish():
    S=[(-.92,.03,.05),(-.60,.07,.12),(-.10,.155,.26),(.42,.17,.28),(.80,.11,.18),(1.02,.03,.05)];n=6;P=[[v(x,h*cos(tau*(k+.5)/n),w*sin(tau*(k+.5)/n)) for k in range(n)] for x,w,h in S];top,mid,low=rgb('1d5f74'),rgb('57c0c4'),rgb('e9f2cf');tone=lambda k:(top,mid,low,low,mid,top)[k%n]
    for A,B in zip(P,P[1:]):
        for k in range(n):m=(k+1)%n;vface([A[k],A[m],B[m],B[k]],[tone(k),tone(m),tone(m),tone(k)])
    two([v(-.86,0,0),v(-1.30,.30,0),v(-1.14,0,0)],['57c0c4','ffcf5a','1d5f74']);two([v(-.86,0,0),v(-1.14,0,0),v(-1.30,-.30,0)],['57c0c4','1d5f74','ffcf5a']);two([v(.45,.27,0),v(-.05,.46,0),v(-.45,.16,0)],['1d5f74','ffcf5a','1d5f74'])
    for s in(-1,1):two([v(.34,-.04,s*.16),v(.02,-.06,s*.42),v(.08,-.08,s*.16)],['57c0c4','ffcf5a','57c0c4'])
for i,f in enumerate((dolphin,whale,fish)):f();geo.save('blue_swim%d'%i)
