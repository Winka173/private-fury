"""Loose things of the Starfall Sea: the boulder the Island Turtle throws and the falling star.
blender -b --factory-startup --python tools/starbeasts.py
Then: godot --headless --path game --script res://bake.gd -- titan_rock titan_star
The two rulers are in tools/beast_jelly.py (with her young and her sting arm) and tools/beast_turtle.py."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from sculpt import *
def small():
    # A boulder off the turtle's back, moss still on it
    f=Field();[f.ball(c,r,k,tag(HIDE),.12) for c,r,k in(((0,0,0),(.62,.50,.55),'a39a86'),((.28,.16,.20),(.40,.36,.36),'b8ae98'),((-.30,-.10,-.18),(.38,.36,.40),'8d8472'))];save('titan_rock',dye(f.mesh(170,.07),lambda p,n,c:'7fb04c' if n[1]>.72 else None))
    # A falling star. The tail points up along +y.
    q=[blob((0,0,0),(.52,.52,.52),'ffe28a',tag(EYE),9,6)]
    for j in range(5):a=j*tau/5;q.append(rod((.30*cos(a),0,.30*sin(a)),(.92*cos(a),.10,.92*sin(a)),.20,.01,'fff2c0',tag(EYE),4))
    for w,l,c in((.50,2.6,'ffb83e'),(.34,4.2,'ffd877'),(.18,6.0,'fff3cc')):q.append(rod((0,.1,0),(0,l,0),w,.01,c,tag(EYE),7))
    save('titan_star',join(q))
small()
