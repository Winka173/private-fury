"""Dock props and jointed port workers. All meshes share the fleet material."""
from coast import *
R.seed(2027)
lamp()
save("life_lamp")
for i,coat in enumerate(["354968","a0432a","317064"]):
    rod((0,.21,0),(0,.47,0),.081,coat,9,.112)
    rod((0,.25,0),(0,.28,0),.094,"552722",10)
    rod((0,.41,0),(0,.46,0),.116,cream,10)
    rod((0,.46,0),(0,.62,0),.082,"c98655",10,.087)
    rod((0,.59,0),(0,.632,0),.131,"352926",12)
    rod((0,.62,0),(0,.689,0),.092,cream if i==0 else coat,10)
    for s in [-1,1]:
        rod((0,.432,.106*s),(.09,.298,.095*s),.046,coat)
        rod((.09,.298,.095*s),(.154,.325,.09*s),.036,"c98655")
    if i==1:
        with at((.18,.27,0),0,.265):crate()
    save("life_worker"+str(i))
rod((0,.0,0),(0,-.195,0),.041,"433c42",7,.034)
box((.024,-.191,0),(.131,.059,.074),"361e12")
save("life_leg")
skiff()
with at((-.72,.24,0),.05,.48):crate()
with at((-.28,.24,.112),-.21,.42):crate()
post(.12,0,.18,2.083,.039,timber)
for j in range(7):
    a,b=j/7,(j+1)/7.
    def pt(t,y):return (.12+.32*sin(t*pi),.72+t*1.15,y*(.73-.24*t))
    face("ba6c36" if j in [0,6] else "efdbb5",pt(a,-1),pt(b,-1),pt(b,1),pt(a,1))
rod((.12,1.88,-.61),(.12,1.88,.61),.03,timber)
face("ac3525",(.12,2.08,0),(.12,1.92,0),(-.53,2.03,0))
save("life_ferry")
for j in range(3):
    for k in range(6):
        with at((rand(-1.8,1.8),rand(-.04,.08),rand(-1.28,1.28)),rand(0,pi)):
            box((0,0,0),(rand(.51,1.33),.105,.16),pick(["623929","96643e","5d4633","ac6942"]))
            box((-.11,.06,0),(.07,.018,.161),"322620")
    save("life_flotsam"+str(j))

