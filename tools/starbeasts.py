"""Loose things of the Starfall Sea: the falling star. The boulder of the Island Turtle is in tools/kings_bits.py.
blender -b --factory-startup --python tools/starbeasts.py
Then: godot --headless --path game --script res://bake.gd -- titan_star
The two rulers are in tools/beast_jelly.py (with her young and her sting arm) and tools/beast_turtle.py."""
import sys
from pathlib import Path
sys.path.insert(0,str(Path(__file__).parent))
from sculpt import *
def small():
    # A falling star. The tail points up along +y.
    q=[blob((0,0,0),(.52,.52,.52),'ffe28a',tag(EYE),9,6)]
    for j in range(5):a=j*tau/5;q.append(rod((.30*cos(a),0,.30*sin(a)),(.92*cos(a),.10,.92*sin(a)),.20,.01,'fff2c0',tag(EYE),4))
    for w,l,c in((.50,2.6,'ffb83e'),(.34,4.2,'ffd877'),(.18,6.0,'fff3cc')):q.append(rod((0,.1,0),(0,l,0),w,.01,c,tag(EYE),7))
    save('titan_star',join(q))
small()
