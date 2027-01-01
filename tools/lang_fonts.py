"""Writes game/art/lang/*.ttf: Noto fonts (SIL OFL) cut down to the characters the
translations use. Run after adding strings:  python tools/lang_fonts.py [source folder]
The full fonts are fetched once from github.com/google/fonts into the source folder
(default: tmp/noto). Needs fonttools."""
import io, pathlib, sys, urllib.request
from fontTools import subset
from fontTools.ttLib import TTFont
from fontTools.varLib import instancer

ROOT = pathlib.Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
from lang_check import labels

OUT = ROOT / "game" / "art" / "lang"
BASE = "https://raw.githubusercontent.com/google/fonts/main/ofl/"
# name: (folder, file, languages, ranges kept)
FONTS = {
    "NotoSans": ("notosans", "NotoSans%5Bwdth%2Cwght%5D.ttf", ["ru"], [(0x400, 0x52F), (0x2116, 0x2116)]),
    "NotoSansThai": ("notosansthai", "NotoSansThai%5Bwdth%2Cwght%5D.ttf", ["th"], [(0x0E00, 0x0E7F), (0x200B, 0x200D), (0x25CC, 0x25CC)]),
    "NotoSansJP": ("notosansjp", "NotoSansJP%5Bwght%5D.ttf", ["ja"], [(0x3000, 0x30FF), (0x4E00, 0x9FFF), (0xFF00, 0xFFEF), (0x2190, 0x27BF)]),
    "NotoSansKR": ("notosanskr", "NotoSansKR%5Bwght%5D.ttf", ["ko"], [(0x1100, 0x11FF), (0x3130, 0x318F), (0xAC00, 0xD7A3)]),
}
WEIGHTS = {"text": 600, "heavy": 850}


def fetch(source, url, name):
    path = source / name
    if not path.exists():
        urllib.request.urlretrieve(url, path)
    return path


def main():
    source = pathlib.Path(sys.argv[1] if len(sys.argv) > 1 else ROOT / "tmp" / "noto")
    source.mkdir(parents=True, exist_ok=True)
    OUT.mkdir(parents=True, exist_ok=True)
    # The names of the languages show in every language.
    names = [line for line in (ROOT / "game" / "fury" / "lang.gd").read_text(encoding="utf-8").splitlines() if line.startswith("const NAMES")][0]
    total = 0
    for name, (folder, file, langs, ranges) in FONTS.items():
        text = names
        for lang in langs:
            text += "".join(labels(ROOT / "game" / "fury" / "lang" / (lang + ".gd")).values())
        want = {ord(c) for c in text if any(a <= ord(c) <= b for a, b in ranges)}
        # Thai shaping takes letters apart (sara am), so its block goes in whole.
        if name == "NotoSansThai":
            want |= set(range(0x0E01, 0x0E3B)) | set(range(0x0E3F, 0x0E5C))
        # Digits, punctuation and Latin letters, for names inside a line.
        want |= set(range(0x20, 0x7F)) | {0xA0, 0xB7, 0xD7, 0x2013, 0x2014, 0x2018, 0x2019, 0x201C, 0x201D, 0x2026, 0x203A, 0x2039, 0x200B}
        full = fetch(source, BASE + folder + "/" + file, name + ".ttf")
        fetch(source, BASE + folder + "/OFL.txt", name + "-OFL.txt")
        options = subset.Options()
        # Thai needs every shaping rule; the others only the usual ones.
        if name == "NotoSansThai":
            options.layout_features = ["*"]
        else:
            options.drop_tables += ["vhea", "vmtx", "BASE"]
        # Copyright and licence names stay in the font.
        options.name_IDs = [0, 1, 2, 3, 4, 5, 6, 13, 14]
        options.notdef_outline = True
        options.hinting = False
        font = TTFont(full)
        cutter = subset.Subsetter(options)
        cutter.populate(unicodes=want)
        cutter.subset(font)
        buffer = io.BytesIO()
        font.save(buffer)
        for weight, value in WEIGHTS.items():
            buffer.seek(0)
            cut = TTFont(buffer)
            pin = {axis.axisTag: (value if axis.axisTag == "wght" else axis.defaultValue) for axis in cut["fvar"].axes}
            cut = instancer.instantiateVariableFont(cut, pin)
            path = OUT / ("%s-%s.ttf" % (name, weight))
            cut.save(path)
            total += path.stat().st_size
        (OUT / (name + "-OFL.txt")).write_bytes((source / (name + "-OFL.txt")).read_bytes())
    print("LANGFONTS %d files, %.2f MB" % (2 * len(FONTS), total / 1e6))


if __name__ == "__main__":
    main()
