"""Packed size of all audio, from Godot's import results."""
import re
from pathlib import Path
from dsp import ART
kinds={}
for p in list((ART/"snd").glob("*.import"))+list((ART/"score").glob("*.import")):
    d=re.search(r'^path="res://(.*)"',p.read_text(),re.M).group(1)
    k="music" if p.parent.name=="score" else ("samples" if ".wav" in p.name else "long effects")
    kinds[k]=kinds.get(k,0)+(ART.parent/d).stat().st_size
print("SIZE",{k:round(v/1e6,2) for k,v in kinds.items()},"total %.2f MB"%(sum(kinds.values())/1e6))
