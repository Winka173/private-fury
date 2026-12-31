"""Do the circles of the fight match the drawn shore?  python tools/shores_fit.py
For all 48 islands: how far land reaches out of the circles, how far a blocked spot lies from the nearest land,
and the size of any pocket that lets a skiff in where a ship cannot follow (hulls would jam there)."""
import sys,numpy as np
from PIL import Image,ImageDraw
from scipy.ndimage import distance_transform_edt as edt,binary_fill_holes
import isles
U=20;N=26*U;bad=0
for name in ['%d_%s'%(z,k) for z in range(8) for k in isles.KINDS]:
    # The land as built, before light() drops what the camera never sees.
    p,_=isles.draw(int(name[0]),isles.KINDS.index(name[2:]));b={'r':isles.D['r'],'lobes':[[a,-e,q] for a,e,q in isles.D['lobes']]}
    p=p[(p[:,:,1].max(1)>.03)&(p[:,:,1].mean(1)<.75)];im=Image.new('L',(N,N));d=ImageDraw.Draw(im)
    for t in p:d.polygon([(13*U+q[0]*U,13*U+q[2]*U) for q in t],fill=255,outline=255)
    land=binary_fill_holes(np.asarray(im)>0);yy,xx=np.mgrid[:N,:N];x=(xx+.5)/U-13;y=(yy+.5)/U-13
    c=[[0,0,b['r']]]+b['lobes'];kind=name[2:]
    if kind in('port','village','lagoon'):c=c+[[0,b['r']+1.55,1.38]]
    block=np.zeros((N,N),bool)
    for a in c:block|=np.hypot(x-a[0],y-a[1])<a[2]
    m=edt(~block)/U*land;k=np.unravel_index(m.argmax(),m.shape);out=m.max();far=(edt(~land)/U)[block].max();D=edt(~block)/U;trap=((D>.76)&(edt(D<=1.5)/U>1.1)).sum()/U**2;ok=out<.75 and far<.95 and trap<.5;bad+=not ok
    if not ok or '-v' in sys.argv:print(name,'pocket %.2f'%trap,'land outside %.2f  water blocked %.2f'%(out,far),'worst at x %.1f d %.1f,'%(x[k],-y[k]),len(c),'circles')
print('SHORES 48','islands, off:',bad)
