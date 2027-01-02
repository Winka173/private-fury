"""Checks game/fury/lang/*.gd against game/fury/english.gd.
python tools/lang_check.py [--list]   one line a language, then LANG failed=N.
--list also prints every missing key with its English, ready to be translated."""
import json, re, sys, pathlib

sys.stdout.reconfigure(encoding="utf-8")
GAME = pathlib.Path(__file__).resolve().parent.parent / "game"
PAIR = re.compile(r'("(?:\\.|[^"\\])*")\s*:\s*("(?:\\.|[^"\\])*")')
VIET = re.compile("[ăđơưĩũĂĐƠƯĨŨẠ-ỹ]")
MARKS = re.compile(r"%[ds%]|\n|·")
NUMBER = re.compile(r"\d+(?:[.,]\d+)*")
# Names the translations may keep in their English or Vietnamese form.
KEPT = {"PIRATE FURY", "Kraken", "Leviathan", "Atlantis", "Yaksha", "Qilin"}


def labels(path):
    text = re.sub(r"^\s*#.*$", "", path.read_text(encoding="utf-8"), flags=re.M)
    return {json.loads(k): json.loads(v) for k, v in PAIR.findall(text)}


def covered():
    """Characters each game font can draw, with its fallbacks."""
    from fontTools.ttLib import TTFont
    art = GAME / "art"
    result = {}
    for weight, names in (("text", ["BeVietnamPro", "BeVietnamPro-SemiBold", "Lora"]), ("heavy", ["Bevan"])):
        extra = set()
        for f in (art / "lang").glob("*-%s.ttf" % weight):
            extra |= set(TTFont(f).getBestCmap())
        for name in names:
            result[name] = extra | set(TTFont(art / (name + ".ttf")).getBestCmap())
    return result


def main():
    english = labels(GAME / "fury" / "english.gd")
    keys = sorted((k for k in english if len(k) < 90), key=len, reverse=True)
    # Whole words only, as in fury/lang.gd.
    edge = r"(?!(?<=[^\W\d_])[^\W\d_])"
    pattern = re.compile(edge + "(?:" + "|".join(map(re.escape, keys)) + ")" + edge)
    fonts = covered()
    failed = 0
    for path in sorted((GAME / "fury" / "lang").glob("*.gd")):
        table = dict(english)
        own = labels(path)
        table.update(own)
        wrong = []
        missing = [k for k in english if k not in own]
        # A lang file may also key a joined phrase ("Nâng "+gun) to fix its grammar:
        # not stale if it is made only of English keys.
        parts = re.compile("|".join(re.escape(k.strip()) for k in sorted(english, key=len, reverse=True) if k.strip()))
        stale = [k for k in own if k not in english and re.search(r"[^\W\d_]", parts.sub("", k))]
        for key, value in own.items():
            if key not in english:
                continue
            en = english[key]
            if not value.strip() and en.strip():
                wrong.append(("empty", key, value))
            if sorted(MARKS.findall(en)) != sorted(MARKS.findall(value)):
                wrong.append(("marks", key, value))
            if set(NUMBER.findall(en)) - set(NUMBER.findall(value)):
                wrong.append(("numbers", key, value))
            if (en[:1] == " ") != (value[:1] == " ") or (en[-1:] == " ") != (value[-1:] == " "):
                wrong.append(("spaces", key, value))
            if value == en and len(re.findall("[A-Za-z]{2,}", en)) > 1 and en not in KEPT:
                wrong.append(("english", key, value))
            if VIET.search(value):
                wrong.append(("vietnamese", key, value))
            # Text is translated on its way to the screen, sometimes twice.
            if pattern.sub(lambda m: table[m.group()], value) != value:
                wrong.append(("twice", key, value))
            for font, have in fonts.items():
                lost = [c for c in value if ord(c) not in have and c != "\n"]
                if lost:
                    wrong.append(("glyph " + font + " " + "".join(lost), key, value))
                    break
        bad = len(missing) + len(wrong)
        failed += bad
        print("%s: %d entries, missing %d, stale %d, wrong %d" % (path.stem, len(own), len(missing), len(stale), len(wrong)))
        for what, key, value in wrong[:8]:
            print("   %s: %r -> %r" % (what, key[:60], value[:60]))
        if "--list" in sys.argv:
            for key in missing:
                print("   missing %s  # %s" % (json.dumps(key, ensure_ascii=False), english[key]))
        elif missing:
            print("   missing, first: %s (--list shows all)" % " | ".join(k[:30] for k in missing[:3]))
    print("LANG failed=%d" % failed)
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
