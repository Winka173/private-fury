"""Outline, shade and size the raw renders.  python tools/ui_art/post.py RAW_DIR
Icons that fill a hand's width of a 1440 px screen are kept at 640, the rest at 320."""
import numpy as np,glob,os,sys,pathlib
from PIL import Image,ImageEnhance
from scipy.ndimage import gaussian_filter,distance_transform_edt
U=pathlib.Path(__file__).resolve().parents[2]/'game/art/ui'
LARGE='hammer scroll chest0 chest1 gun0 gun1 gun2 gun3 gun4 gun5 gun6 gun7'.split()
for f in glob.glob(sys.argv[1]+'/*.png'):
    n=os.path.basename(f)[:-4];im=Image.open(f).convert('RGBA');k=im.size[0]/512;size=640 if n in LARGE else 320;a=np.asarray(im)[...,3]/255.
    rgb=ImageEnhance.Contrast(ImageEnhance.Color(im.convert('RGB')).enhance(1.18)).enhance(1.10);c=np.asarray(rgb)/255.;c=np.clip(c*1.10,0,1)
    out=np.clip(6.5*k-distance_transform_edt(a<.5),0,1);sh=gaussian_filter(np.roll(out,int(9*k),0),7*k)*.55
    A=np.maximum(out,sh);A=a+A*(1-a);R=(c*a[...,None]+np.array([.025,.03,.045])*(1-a)[...,None]*np.maximum(out,sh)[...,None])/np.maximum(A,1e-3)[...,None]
    Image.fromarray((np.dstack([np.clip(R,0,1),A])*255).astype('uint8')).resize((size,size),Image.LANCZOS).save(U/(n+'.png'))
    if n.startswith('gun'):
        g=np.dstack([np.ones_like(c),a]);Image.fromarray((g*255).astype('uint8')).resize((size//2,size//2),Image.LANCZOS).save(U/(n+'_hot.png'))
