"""Cut real recordings to the game's effect names.

Sources are the free recordings listed in tools/SOUND-CREDITS.md, kept outside the repository.
Each target keeps the file name, format and loudness of the synthesized clip it replaces, so no game code changes.
Usage: python -I real.py <source folder> <game/art/snd> [name filter]
"""
import glob, io, json, os, subprocess, sys
import numpy as np
from scipy.io import wavfile
from scipy.ndimage import maximum_filter1d

FF = r"C:/Users/Winka/AppData/Local/Programs/Python/Python311/Lib/site-packages/imageio_ffmpeg/binaries/ffmpeg-win-x86_64-v7.1.exe"
RATE = 44100

# target: list of (category, source id, event number). One entry per numbered variant.
ONE = {
    "gun0": [("cannon", "187767", 0), ("cannon", "675611", 0), ("cannon", "702245", 0)],
    "gun1": [("musket", "234869", 0), ("musket", "538795", 0), ("musket", "347647", 0), ("musket", "593908", 0)],
    "gun2": [("cannon", "702245", 0), ("musket", "675622", 0), ("cannon", "486026", 0)],
    "gun3": [("mortar", "854478", 0), ("mortar", "187542", 0), ("mortar", "529239", 0)],
    "gun_far": [("cannon_far", "372086", 0), ("cannon_far", "640700", 0), ("cannon_far", "613669", 0), ("cannon_far", "675120", 0)],
    "broadside": [("cannon", "187767", 0), ("cannon", "486026", 0), ("cannon", "867030", 0)],
    "boom": [("explosion", "186969", 0), ("explosion", "539968", 0)],
    "wreck": [("explosion", "186965", 0), ("explosion", "132929", 0)],
    "sink": [("ship_sink", "213566", 0), ("ship_sink", "423959", 0)],
    "wood": [("wood_hit", "562189", 0), ("wood_hit", "536777", 0), ("wood_hit", "723974", 0), ("wood_hit", "569694", 0), ("wood_hit", "630400", 0)],
    "wood_big": [("wood_hit", "553886", 0), ("wood_hit", "487142", 0), ("wood_hit", "487142", 1), ("wood_hit", "569694", 0)],
    "ram": [("wood_hit", "553886", 0), ("wood_hit", "487142", 0), ("wood_hit", "630400", 0)],
    "splash": [("water_splash", "321490", 0), ("water_splash", "442773", 0), ("water_splash", "693542", 0), ("water_splash", "693541", 0), ("water_splash", "321490", 1)],
    "splash_big": [("water_splash", "442773", 0), ("water_splash", "693542", 0), ("water_splash", "693541", 0)],
    "creak": [("wood_creak", "456814", 0), ("wood_creak", "675785", 0), ("wood_creak", "397620", 0), ("wood_creak", "450255", 0)],
    "rope": [("wood_creak", "397620", 1), ("wood_creak", "450255", 1), ("wood_creak", "675785", 1)],
    "gull": [("gull", "496203", 0), ("gull", "496203", 1), ("gull", "166707", 0), ("gull", "683400", 0), ("gull", "861350", 0)],
    "thunder": [("thunder", "672776", 0), ("thunder", "534023", 0), ("thunder", "338088", 0)],
    "sail": [("sail", "428336", 0), ("sail", "428337", 0), ("sail", "244982", 0)],
    "coin": [("coin", "842172", 0), ("coin", "368203", 0), ("coin", "558991", 0), ("coin", "629985", 0), ("coin", "629985", 1)],
    "crate": [("chest", "573654", 0), ("chest", "146805", 0), ("wood_hit", "562189", 0)],
    "cheer": [("crowd_cheer", "274510", 0), ("crowd_cheer", "393402", 0)],
    "hammer": [("hammer", "270588", 0), ("hammer", "270589", 0), ("hammer", "342542", 0)],
    "page": [("paper", "394790", 0), ("paper", "346835", 0), ("paper", "682757", 0)],
    "paper": [("paper", "484968", 0), ("paper", "682757", 1)],
    "tap": [("ui_wood", "405723", 0), ("ui_wood", "434518", 0), ("ui_wood", "494476", 0), ("ui_wood", "405723", 0)],
    "iron": [("impact_metal", "812592", 0), ("impact_metal", "140714", 0), ("impact_metal", "842169", 0), ("impact_metal", "842169", 1)],
    "iron_big": [("impact_metal", "329515", 0), ("impact_metal", "842169", 0), ("impact_metal", "812592", 0)],
    "flyby": [("whoosh", "683096", 0), ("whoosh", "427823", 0), ("whoosh", "391444", 0)],
    "dash": [("whoosh", "257713", 0), ("whoosh", "59988", 0)],
    "boss1": [("monster", "497056", 0), ("monster", "222523", 0)],
    "boss2": [("monster", "341173", 0), ("monster", "837799", 0)],
    "boss3": [("monster", "466830", 0), ("monster", "442964", 0)],
    "boss4": [("monster", "85568", 0), ("monster", "478180", 0)],
    "boss5": [("monster", "329519", 0), ("monster", "643741", 0)],
    "boss6": [("monster", "204965", 0), ("monster", "341173", 1)],
    "boss7": [("monster", "837799", 1), ("monster", "222523", 1)],
}
# beds that loop: target file -> (category, source id, seconds)
LOOP = {
    "sea_open": ("ocean_loop", "518669", 30.),
    "sea_port": ("harbor_loop", "254130", 22.),
    "rain": ("rain_loop", "242889", 20.),
    "wind": ("wind_loop", "210220", 22.),
}

def decode(path, channels=1):
    raw = subprocess.run([FF, "-v", "error", "-i", path, "-f", "f32le", "-ac", str(channels), "-ar", str(RATE), "-"], capture_output=True).stdout
    x = np.frombuffer(raw, dtype=np.float32).astype(np.float64)
    return x.reshape(-1, channels) if channels > 1 else x

def envelope(x, ms=10.):
    n = max(1, int(RATE * ms / 1000.))
    return np.sqrt(np.convolve(x * x, np.ones(n) / n, mode="same"))

def events(x):
    env = envelope(x)
    top = env.max()
    found = []
    work = env.copy()
    for _ in range(8):
        i = int(work.argmax())
        if work[i] < .22 * top: break
        found.append(i)
        work[max(0, i - int(.4 * RATE)):i + int(.4 * RATE)] = 0.
    return env, found

def one_shot(x, which, want):
    env, found = events(x)
    peak = found[min(which, len(found) - 1)]
    level = env[peak]
    start = peak
    floor = max(0, peak - int(.25 * RATE))
    while start > floor and env[start] > .06 * level: start -= 1
    start = max(0, start - int(.008 * RATE))
    # the tail ends where it stays under 2 % of the peak, or at the length asked for
    end = min(len(x), start + int(want * RATE))
    # ... "stays" means a quarter of a second with nothing in it: a splash has a gap between the slap and the spray
    ahead = maximum_filter1d(env[peak:end], int(.25 * RATE), origin=-int(.125 * RATE) + 1, mode="constant")
    quiet = np.nonzero(ahead < .03 * level)[0]
    if len(quiet): end = min(end, peak + int(quiet[0]) + int(.06 * RATE))
    y = x[start:end].copy()
    fade = max(int(.012 * RATE), int(len(y) * .30))
    y[-fade:] *= .5 + .5 * np.cos(np.linspace(0., np.pi, fade))
    rise = min(len(y), int(.003 * RATE))
    y[:rise] *= np.linspace(0., 1., rise)
    return y

def loop(x, seconds):
    cross = int(1.5 * RATE)
    n = min(int(seconds * RATE), len(x) - cross - int(.1 * len(x)))
    a = int(.08 * len(x))
    seg = x[a:a + n + cross].copy()
    w = np.sin(np.linspace(0., np.pi / 2., cross))
    if seg.ndim > 1: w = w[:, None]
    seg[:cross] = seg[:cross] * w + seg[n:n + cross] * np.sqrt(1. - w * w)
    return seg[:n]

def rms(x):
    flat = np.abs(x).reshape(-1)
    live = flat[flat > 10 ** (-50 / 20.)]
    return float(np.sqrt(np.mean(live ** 2))) if len(live) else 1e-6

def match(y, old):
    y = y * (rms(old) / rms(y))
    top = np.abs(y).max()
    if top > .89:
        # real recordings carry sharper peaks than the synthesis: round them off, then fit under -1 dB
        y = np.tanh(y / top * 1.6) / np.tanh(1.6) * min(top, 1.25)
        y *= .89 / max(.89, np.abs(y).max())
    return y

def centroid(y):
    m = y.mean(axis=1) if y.ndim > 1 else y
    s = np.abs(np.fft.rfft(m[:RATE * 2] * np.hanning(min(len(m), RATE * 2))))
    f = np.fft.rfftfreq(min(len(m), RATE * 2), 1. / RATE)
    return float((s * f).sum() / max(1e-9, s.sum()))

def write(path, y):
    pcm = np.clip(y * 32767., -32767, 32767).astype(np.int16)
    if path.endswith(".wav"):
        wavfile.write(path, RATE, pcm)
        return
    tmp = path + ".tmp.wav"
    wavfile.write(tmp, RATE, pcm)
    subprocess.run([FF, "-v", "error", "-y", "-i", tmp, "-c:a", "libvorbis", "-q:a", "5", path], check=True)
    os.remove(tmp)

def source(root, category, ident):
    hits = glob.glob(os.path.join(root, "sfx", category, ident + "_*"))
    if not hits: raise SystemExit("no source %s/%s" % (category, ident))
    return hits[0]

def main():
    root, out = sys.argv[1], sys.argv[2]
    only = sys.argv[3] if len(sys.argv) > 3 else ""
    used = {}
    for name, rows in ONE.items():
        if only and only not in name: continue
        for i, (category, ident, which) in enumerate(rows):
            target = [p for p in glob.glob(os.path.join(out, "%s_%d.*" % (name, i))) if not p.endswith(".import")]
            if not target:
                print("no target", name, i)
                continue
            old = decode(target[0])
            src = source(root, category, ident)
            want = max(len(old) / RATE * 1.5, .25)
            y = match(one_shot(decode(src), which, want), old)
            write(target[0], y)
            used[os.path.basename(target[0])] = os.path.basename(src)
            print("%-16s %5.2fs <- %-44s %5.2fs peak %.2f centre %5.0f Hz" % (os.path.basename(target[0]), len(old) / RATE, os.path.basename(src)[:44], len(y) / RATE, np.abs(y).max(), centroid(y)))
    for name, (category, ident, seconds) in LOOP.items():
        if only and only not in name: continue
        target = [p for p in glob.glob(os.path.join(out, name + ".*")) if not p.endswith(".import")][0]
        old = decode(target, 2)
        src = source(root, category, ident)
        y = match(loop(decode(src, 2), seconds), old)
        write(target, y)
        used[os.path.basename(target)] = os.path.basename(src)
        print("%-16s %5.2fs <- %-44s %5.2fs peak %.2f centre %5.0f Hz" % (os.path.basename(target), len(old) / RATE, os.path.basename(src)[:44], len(y) / RATE, np.abs(y).max(), centroid(y)))
    json.dump(used, io.open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "real_used.json"), "w", encoding="utf-8"), indent=1, sort_keys=True)

main()
