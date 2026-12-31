"""Joins the rows of isles_sheet.gd.  python tools/isles_sheet.py tmp/look/name out.jpg"""
import sys
from PIL import Image
a=sys.argv[1];W=Image.new('RGB',(2400,8*400))
for z in range(8):
    p=Image.open(f'{a}_{z}0.png').convert('RGB');q=Image.open(f'{a}_{z}1.png').convert('RGB')
    W.paste(p.crop((60,20,2340,620)).resize((1520,400),3),(0,z*400));W.paste(q.crop((540,20,1860,620)).resize((880,400),3),(1520,z*400))
W.save(sys.argv[2],quality=90)
