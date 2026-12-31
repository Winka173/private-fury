"""Generate the game meshes. Run bake.gd after generating."""
import sys
from geometry import R,save
from coast import town,tropics,crate,rotor
from fleet import frigate,galley,junk

recipes={
    'azure':lambda:frigate(False),'galley':galley,'scarlet':junk,'admiral':lambda:frigate(True),
    'rotor':rotor,'port':lambda:town(6.35,True),'village':lambda:town(5.9,False),
    'lagoon':lambda:tropics(5.1,'lagoon'),'arch':lambda:tropics(3.25,'arch'),
    'palm':lambda:tropics(2.45,'palm'),'cargo':lambda:(crate(),save('cargo'))
}
for name in sys.argv[1:] or recipes:
    R.seed(name)
    recipes[name]()

