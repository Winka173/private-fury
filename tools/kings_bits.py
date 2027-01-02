"""Loose things of the rulers: three turns of the Leviathan's back (art/king_coil0..2), the boulder of the turtle (titan_rock), a puff of dust.
python tools/kings_bits.py   then   bake.gd -- king_ , titan_rock .  Coils go through abyss_coil.gdshader: alpha 255 hide, 120 fin, 60 belly."""
from math import sin,cos,pi,tau
import numpy as np
import geometry as geo
from geometry import v,rgb,X,Y,Z
from carve import carve,lay,mix,hewn,rough,ball,join,cut,vface
unit=lambda q:q/max(1e-9,np.linalg.norm(q))
def coil(k):
    """k 0: behind the shoulders, thick, a sail of a fin. 1: the middle. 2: near the tail, low and thin, a whip at its end."""
    wide,high,fat,lean,sail=((2.55,2.35,.86,.10,1.15),(2.15,1.85,.66,-.22,.85),(2.35,1.25,.46,.34,.60))[k];n,m=26,12;g=np.random.default_rng(k+3)
    T=np.linspace(-.16,1.16,n);c=lambda t:v(-wide*cos(pi*t)*(1+.06*sin(3*t)),high*sin(pi*t)**.9-.45 if 0<t<1 else -.45-1.6*min(abs(t),abs(t-1)),lean*sin(2*pi*t)*1.3)
    R=[fat*(1.12-.34*t-.10*abs(2*t-1))*(1+.045*sin(t*31)) for t in T]
    if k==2:R=[r*(1-.60*max(0,t-.45)/.7) for r,t in zip(R,T)]
    F=[unit(c(min(t+.01,1.3))-c(t-.01)) for t in T];N=[unit(v(0,-.2,0)*0+c(t)-v(0,-.45-.5,0)) for t in T];B=[unit(np.cross(f,q)) for f,q in zip(F,N)];N=[np.cross(b,f) for b,f in zip(B,F)];N=[q*np.sign(q@(c(t)-v(0,-.9,0))) for q,t in zip(N,T)]
    pt=lambda i,j:c(T[i])+R[i]*(N[i]*cos(tau*j/m)*1.06+B[i]*sin(tau*j/m)*.90)
    back,side,flank,belly,gold=rgb('3b1f86'),rgb('5a37b4'),rgb('7d5cd0'),rgb('d9b9e8'),rgb('b98a3a')
    def hue(i,j):
        a=abs(((j/m+.5)%1)-.5)*2;q=back*(1-min(1,a/.45))+side*min(1,a/.45) if a<.45 else (side*(1-(a-.45)/.25)+flank*(a-.45)/.25 if a<.70 else belly);s=.90+.16*((i+j)%2)
        if i%5==2 and a<.62:q=gold*(1.1-.5*a)
        return q*s*g.uniform(.95,1.05)
    for i in range(n-1):
        for j in range(m):
            q=[pt(i,j),pt(i+1,j),pt(i+1,j+1),pt(i,j+1)];C=[hue(i,j),hue(i+1,j),hue(i+1,j+1),hue(i,j+1)];a=abs(((j+.5)/m+.5)%1-.5)*2;f=np.cross(q[1]-q[0],q[2]-q[0])@(sum(q)/4-c(T[i]));q,C=(q,C) if f>0 else (q[::-1],C[::-1]);vface(q,C,60 if a>.70 else 255)
    # Scutes along the spine and the sail between its rays
    L=[];
    for i in range(4,n-4):
        t=T[i];o=c(t)+N[i]*R[i]*.98;h=sail*(.35+.65*max(0,sin(pi*t))**1.3)*(1. if i%2 else .78)*g.uniform(.9,1.08);e=o+N[i]*h-F[i]*h*.55;L.append((o,e,h))
        for s in(-1,1):b=B[i]*R[i]*.13*s;q=[o-F[i]*.16+b,o+F[i]*.16,e];C=[rgb('cbb2ee'),rgb('a98ad8'),rgb('fff2ff')];vface(q if s>0 else q[::-1],C if s>0 else C[::-1],255);vface(q[::-1] if s>0 else q,C[::-1] if s>0 else C,255)
    for (o,e,h),(p,f,l) in zip(L,L[1:]):
        w=(o+p)/2+((e+f)/2-(o+p)/2)*.66;P=[o,p,f,w,e];C=[rgb('5b2b9a'),rgb('5b2b9a'),rgb('e06ad0'),rgb('b04cc0'),rgb('e06ad0')]
        for q,d in(((0,1,3),0),((1,2,3),0),((0,3,4),0)):vface([P[x] for x in q],[C[x] for x in q],120);vface([P[x] for x in q][::-1],[C[x] for x in q][::-1],120)
    # Side fins, and glowing spots along the flank
    for i in((8,16) if k<2 else (9,)):
        for s in(-1,1):
            o=c(T[i])+B[i]*s*R[i]*.86;q=[o-F[i]*.30,o+F[i]*.28,o+B[i]*s*fat*1.1-F[i]*.55+Y*.10,o+B[i]*s*fat*.75-F[i]*.75];C=[rgb('5b2b9a'),rgb('7a3ab0'),rgb('ff8ae0'),rgb('c060d0')];vface(q,C,120);vface(q[::-1],C[::-1],120)
    for i in range(4,n-4,2):
        for s in(-1,1):o=c(T[i])+(N[i]*-.10+B[i]*s*.915)*R[i]*1.02;d=.055*fat/.66;q=[o+F[i]*d*1.5,o+N[i]*d,o-F[i]*d*1.5,o-N[i]*d];C=[rgb('ffd0ff')]*4;vface(q,C,20);vface(q[::-1],C,20)
    geo.save('king_coil%d'%k)
def rock():
    def f(P):
        d=hewn(P,(0,0,0),(.72,.56,.60),15,4);d=join(d,hewn(P,(.34,.14,.18),(.36,.34,.34),11,9),.03);d=cut(d,-(.0+np.abs((P-np.array([.1,0,0]))@np.array([.6,.5,-.62]))-.022)*1.+0*P[:,0]-.0,.02) if False else d;return d+.035*rough(P,.26,5)
    def hue(m,n):
        c=mix('5d564c','a8a08c',np.clip(n[:,1]*.45+.5,0,1));moss=(n[:,1]+.35*np.sin(m[:,0]*7+m[:,2]*5)>.55);c=np.where(moss[:,None],mix('4c7a34','86b04a',np.clip(m[:,1]+.3,0,1)),c);wet=m[:,1]<-.28;return np.where(wet[:,None],c*.62,c)
    lay(carve(f,(-1,-.9,-1),(1.1,.9,1.),.045,360),hue,0,.06)
    g=np.random.default_rng(2)
    for i in range(7):   # roots and grass torn out with it
        a=i*.9;o=v(.45*cos(a),-.34,.42*sin(a));e=o+v(.18*cos(a),-.34-.12*(i%3),.18*sin(a));w=v(-sin(a),0,cos(a))*.035;[vface(q,[rgb('6b4a2c'),rgb('6b4a2c'),rgb('3c2a1a')],0) for q in([o-w,o+w,e],[o+w,o-w,e])]
    geo.save('titan_rock')
def puff():
    n,m=12,7;p=lambda i,j:v(sin(pi*j/m)*cos(tau*i/n),cos(pi*j/m),sin(pi*j/m)*sin(tau*i/n))
    for j in range(m):
        for i in range(n):vface([p(i,j),p(i+1,j),p(i+1,j+1),p(i,j+1)],[rgb('b9ab90')]*4,255)
    geo.save('king_dust')
for k in range(3):coil(k)
rock();puff()
