# The two stars of the sea chart: game/art/ui/star.png and star_off.png.
import math,sys
from PIL import Image,ImageDraw,ImageFilter,ImageChops
N=512
def pts(r,inner=.52,cy=.53):
    return [(N/2+math.cos(-math.pi/2+k*math.pi/5)*r*(1 if k%2==0 else inner),N*cy+math.sin(-math.pi/2+k*math.pi/5)*r*(1 if k%2==0 else inner)) for k in range(10)]
def mask(r,soft):
    # Blur and cut again: the points come out rounded.
    m=Image.new('L',(N,N));ImageDraw.Draw(m).polygon(pts(r),fill=255)
    return m.filter(ImageFilter.GaussianBlur(soft)).point(lambda v:max(0,min(255,(v-112)*8)))
def ramp(a,b):
    g=Image.new('RGB',(1,N))
    for y in range(N):
        t=min(1,max(0,(y/N-.1)/.78));g.putpixel((0,y),tuple(round(a[i]+(b[i]-a[i])*t) for i in range(3)))
    return g.resize((N,N))
def make(path,rim,body,facet,shine):
    out=Image.new('RGBA',(N,N))
    out.paste(Image.new('RGB',(N,N),rim),mask=mask(250,13))
    inner=mask(208,11);out.paste(ramp(*body),mask=inner)
    p=pts(208);c=(N/2,N*.53);f=Image.new('L',(N,N));d=ImageDraw.Draw(f)
    for k in range(0,10,2):d.polygon([c,p[k],p[k+1]],fill=facet)
    out.paste(Image.new('RGB',(N,N),(110,52,0) if shine else (0,0,0)),mask=ImageChops.multiply(f,inner))
    if shine:
        h=Image.new('L',(N,N));d=ImageDraw.Draw(h)
        for k in range(0,10,2):d.polygon([c,p[k],p[k-1]],fill=70)
        out.paste(Image.new('RGB',(N,N),(255,255,225)),mask=ImageChops.multiply(h,inner))
    out.resize((128,128),Image.LANCZOS).save(path)
make(sys.argv[1]+'/star.png',(74,38,6),((255,226,110),(247,158,28)),75,True)
make(sys.argv[1]+'/star_off.png',(112,138,150),((22,46,58),(14,34,44)),60,False)
