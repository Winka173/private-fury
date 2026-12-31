"""Tileable shader data for turbulent spray and combustion, generated from a fixed seed."""
import numpy as np
from pathlib import Path
from scipy.ndimage import gaussian_filter
from PIL import Image
rng=np.random.default_rng(76432)
def field(base):
    out=np.zeros((512,512))
    for j in range(7):
        src=gaussian_filter(rng.normal(size=out.shape), max(.4,base/2**j),mode="wrap")
        out+=src/src.std()*(.71**j)
    return out/out.std()
planes=np.stack([field(22),field(9),field(38)],axis=2)
Image.fromarray(np.clip(128+planes*52,0,255).astype(np.uint8)).save(Path(__file__).resolve().parents[1]/"game/art/squall.png")

