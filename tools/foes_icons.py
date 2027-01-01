"""After foes_icons.gd: fewer colours in each cell, so the two sheets of enemies take half the room. python tools/foes_icons.py"""
import pathlib
from PIL import Image
art=pathlib.Path(__file__).resolve().parents[1]/'game/art'
for name,colours in (('fury_foes.png',64),('fury_foes_big.png',96)):
    a=Image.open(art/name).convert('RGBA');w=a.height
    for i in range(a.width//w):
        cell=a.crop((i*w,0,i*w+w,w));a.paste(cell.quantize(colours,Image.Quantize.FASTOCTREE,dither=Image.Dither.NONE).convert('RGBA'),(i*w,0))
    a.save(art/name,optimize=True);print(name,(art/name).stat().st_size)
