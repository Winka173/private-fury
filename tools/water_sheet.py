"""Strips and before/after pairs from the frames of tools/water_look.gd.
python water_sheet.py strip <folder> <word> <out.jpg> [x0 y0 x1 y1 cols width]      crop in parts of the frame
python water_sheet.py pair <before.jpg> <after.jpg> <out.jpg> [x0 y0 x1 y1]          at 100 percent"""
import sys,glob,re
from PIL import Image
def cut(p,box):im=Image.open(p).convert('RGB');w,h=im.size;return im.crop((int(box[0]*w),int(box[1]*h),int(box[2]*w),int(box[3]*h)))
def lay(cells,cols,out,gap=6):
    w,h=cells[0].size;rows=-(-len(cells)//cols);sheet=Image.new('RGB',(w*cols+gap*(cols-1),h*rows+gap*(rows-1)),(12,14,18))
    for i,c in enumerate(cells):sheet.paste(c,((i%cols)*(w+gap),(i//cols)*(h+gap)))
    sheet.save(out,quality=92);print(out,sheet.size)
a=sys.argv
if a[1]=='strip':
    f=sorted(glob.glob('%s/%s_[0-9]*.jpg'%(a[2],a[3])),key=lambda p:int(re.findall(r'_(\d+)\.jpg',p)[0]))
    box=[float(x) for x in a[5:9]] or [0,.12,1,.72];cols=int(a[9]) if len(a)>9 else 4;wide=int(a[10]) if len(a)>10 else 480
    lay([(lambda c:c.resize((wide,wide*c.size[1]//c.size[0]),Image.LANCZOS))(cut(p,box)) for p in f],cols,a[4])
else:
    box=[float(x) for x in a[5:9]] or [0,.2,1,.6];lay([cut(a[2],box),cut(a[3],box)],2,a[4],12)
