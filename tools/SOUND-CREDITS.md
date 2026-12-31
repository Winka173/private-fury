# Sound credits

Every sound and every note in `game/art/snd` and `game/art/score` is original and made by the scripts in `tools/soundlab`.
No recording, sample library or existing tune was used, so there is no third-party licence to carry.

| Part | Made by |
| --- | --- |
| Score (port, eight seas in three layers, win, lose, unlock) | `music.py`, `players.py` |
| Effects, interface, creatures, ambience | `effects.py` |
| Filters, rooms, loudness (ITU-R BS.1770), limiter, file output | `dsp.py` |

Rebuild: `cd tools/soundlab && python music.py && python effects.py`, then let Godot import.
Check files: `python check.py`, `python tune_check.py`, `python size.py`. Check the game: `tools/sound_check.gd` (headless). Record the mix: `tools/sound_clip.gd`, then `clip.py`.

Methods read before writing the synthesis:
- Extended Karplus-Strong strings, J. O. Smith: https://ccrma.stanford.edu/~jos/pasp/Extended_Karplus_Strong_Algorithm.html
- Explosion model with a Friedlander pulse, Sound Design Toolkit: https://sdt.lim.di.unimi.it/docs/API/v2.2-078/group__gases.html
- Loudness measurement: https://www.itu.int/dms_pubrec/itu-r/rec/bs/R-REC-BS.1770-5-202311-I!!MSW-E.docx
- Loudness for portable games: https://audiokinetic.com/en/mastering-a-game-with-wwise-part1
- Work rhythms of sea shanties: https://www.rmg.co.uk/stories/topics/what-sea-shanty
