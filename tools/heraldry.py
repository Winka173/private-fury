"""Vector badges for the captain's chart. Units are 100 x 100 per badge."""
from pathlib import Path
from math import cos,sin,pi
out=Path(__file__).resolve().parents[1]/"game/art"
ink="#1e2031"
colors={"sun":("#fff8a8","#ffae25","#a44915"),"iron":("#f6ffff","#8ebcd3","#35425c"),"oak":("#e79749","#ac5324","#552431"),"flame":("#ff9770","#ed433b","#852236"),"sea":("#a9fff7","#21c9de","#155794"),"paper":("#fffed2","#f6cf80","#b66b36"),"blue":("#417292","#1b405a","#132038"),"jade":("#dbff8c","#3bd591","#14756c")}
def paint(c):return f'url(#{c})' if c in colors else c
def p(d,c='sun',w=3,stroke=ink):return f'<path d="{d}" fill="{paint(c)}" stroke="{stroke}" stroke-width="{w}"/>'
def o(x,y,r,c,w=3,stroke=ink):return f'<circle cx="{x}" cy="{y}" r="{r}" fill="{paint(c)}" stroke="{stroke}" stroke-width="{w}"/>'
def turn(a,s):return f'<g transform="rotate({a} 50 50)">{s}</g>'
def star(x,y,r):
    return f'<g transform="translate({x} {y}) scale({r/10})">'+p('M0 -10 L2 -2 10 0 2 2 0 10 -2 2 -10 0 -2 -2Z','#fffbc1',0)+'</g>'
def badge(s):
    i=len(items)
    items.append(f'<g transform="translate({i%4*100} {i//4*100})">{s}</g>')
items=[]
badge(p("M8 23L32 14 62 23 87 13 94 76 67 86 39 77 12 87Z","paper",4)+p("M32 15L39 77M62 23L67 86","none",2,"#ba793f")+p("M18 34L24 28 34 37 31 44 20 48Z M45 54L50 42 64 40 58 51Z","jade",1)+p("M25 65 Q37 43 51 61T78 36","none",3,"#834c32")+p("M69 32L84 47M84 30L69 48","none",6,"#da372d")+star(26,32,7))
badge(p("M47 13V77M27 56L52 51 83 57","none",5)+p("M42 17L13 61 42 56Z","paper")+p("M52 23Q75 24 86 58L54 51Z","flame")+p("M46 10L69 16 46 23Z","sun")+p("M8 65L53 69 94 60 79 83 24 85Z","oak",4)+p("M10 65L55 69 93 60 88 68 52 77 15 72Z","sun",2)+p("M9 89Q23 77 37 85T66 84T94 85","none",5,"#73eaff")+star(73,39,8))
badge(p("M19 44H81V85H19Z","paper",4)+p("M9 45L47 10 92 44 85 53 49 25 16 55Z","flame",4)+p("M29 85V56H50V85Z","oak")+p("M59 56H73V72H59Z","sea")+p("M12 85H90","none",6)+p("M58 14V8H74V28Z","iron")+o(43,70,2,"sun",1))
badge(turn(39,p("M44 28H56V90H44Z","oak",4)+p("M19 14H69L86 24V36H22Z","iron",4)+p("M24 18H62V23H24Z","#ffffff",0)+p("M42 13H58V38H42Z","sun"))+turn(-40,p("M45 38L40 23 48 9 53 27 63 11 66 29 56 43 55 90H44Z","iron",4))+star(17,25,9))
badge(p("M19 93Q23 68 50 66T82 93Z","blue",4)+p("M34 72L50 92 68 71 56 67H45Z","flame")+o(50,47,23,"paper",4)+p("M18 45Q15 35 7 22L23 24Q49 -6 77 24L93 21 81 45Q50 35 18 45Z","blue",4)+p("M12 25L21 40Q50 31 79 40L88 25","none",4,"#ffc453")+o(50,24,8,"sun",2)+o(41,51,3,ink,0)+p("M50 50L72 41M50 50Q59 65 66 44Z",ink,3)+p("M32 61Q48 67 60 63L52 77 44 75Z","oak",2)+star(51,22,6))
badge(o(50,50,39,"sun",4)+o(50,50,31,"blue")+''.join(turn(a,p("M50 12L57 50H43Z","paper",2)+p("M50 12L57 50H50Z","flame",1)) for a in range(0,360,90))+o(50,50,9,"sea")+star(48,47,6))
badge(p("M24 14L82 8 88 75 28 91 13 81 10 23Z","oak",4)+p("M17 74L85 63 88 79 24 90Q12 90 17 74Z","paper")+p("M15 17L82 8 86 65 19 78Z","flame",3)+p("M26 16L30 75","none",5,"#ffc24b")+p("M48 14L51 71 64 84 70 72 62 15Z","blue",2)+o(55,41,15,"sun")+star(55,41,11))
badge(''.join(turn(a,p("M40 22V7H60V22Z","sun",3)) for a in range(0,360,45))+o(50,50,34,"sun",3)+o(50,50,21,"oak")+o(50,50,14,"blue")+star(28,31,9))
badge(p("M10 43Q10 18 34 17H68Q90 18 90 43V79L11 83Z","oak",4)+p("M12 49H89V60H12Z M19 23L29 19V82H19Z M72 19L82 22V81H72Z","sun",2)+p("M41 46H61V66H41Z","sun")+o(51,54,3,ink,0)+star(29,26,12)+star(84,62,8))
badge(o(50,50,38,"sun",5)+o(50,50,29,"oak",2)+o(50,50,24,"sun",0)+p("M50 30L64 48 50 70 36 48Z","paper",2,"#c87c1c")+star(73,26,11))
badge(p("M7 36L26 15H74L93 36 50 87Z","sea",4)+p("M9 36H91M27 16L36 36 50 84 65 36 73 16M36 36L50 16 65 36","none",2,"#1b6e93")+p("M27 18L36 35 49 18Z","#dfffff",0)+star(69,30,13))
badge(p("M29 49V33A21 21 0 1 1 71 33V49","none",17)+p("M29 49V33A21 21 0 1 1 71 33V49","none",9,"#e5e7eb")+p("M18 42H82V86H18Z","sun",4)+o(50,61,7,ink,0)+p("M45 76L50 60 55 76Z",ink))
badge(''.join(turn(j*45,p("M46 44L45 10Q50 1 55 10L54 44Z","oak",3)) for j in range(8))+o(50,50,30,"none",13)+o(50,50,30,"none",7,"#ffbe51")+o(50,50,13,"sun")+o(50,50,6,"iron"))
badge(p("M50 5L64 32 94 36 72 57 78 88 50 74 22 88 28 57 6 36 36 32Z","sun",4)+p("M50 12L50 52 36 38 15 38 40 35Z","#fff3a3",0))
badge(o(50,19,11,"sun")+o(50,19,5,"blue",1)+p("M44 30H56V73Q74 72 77 60L69 61 87 43 98 67 88 62Q79 82 50 93 22 82 13 62L3 67 13 43 31 61 23 60Q26 72 44 73Z","sun")+p("M25 32H75V42H25Z","paper"))
badge(turn(38,p("M43 85V41H57V85Z","oak",4)+p("M33 46H67V57H33Z","sun")+p("M40 46V19L50 4 60 19V46Z","iron"))+turn(-38,p("M43 85V41H57V85Z","oak",4)+p("M33 46H67V57H33Z","sun")+p("M40 46V19L50 4 60 19V46Z","iron"))+o(50,64,9,"sun"))
defs=''.join(f'<linearGradient id="{n}" x2="0%" y2="100%"><stop stop-color="{a}"/><stop offset="0.52" stop-color="{b}"/><stop offset="1" stop-color="{c}"/></linearGradient>' for n,(a,b,c) in colors.items())
(out/'badges.svg').write_text('<svg xmlns="http://www.w3.org/2000/svg" width="800" height="800" viewBox="0 0 400 400" stroke-linecap="round" stroke-linejoin="round"><defs>'+defs+'</defs>'+''.join(items)+'</svg>',encoding='utf-8')


items=[]
for k in range(24):
    clan=k%6
    row=k//6
    uniform=['blue','flame','jade','iron','sun','sea'][clan]
    scarf=['flame','sun','blue','sea','jade','iron'][clan]
    skin=['#f6bf83','#c48255','#96dbbc','#ffce9d','#edb37f','#8ccee5'][clan]
    hair=['#412233','#6e3232','#34485b','#efb562','#1c2336','#236575'][clan]
    shape=p('M16 94Q18 67 50 65T85 94Z',uniform)+p('M31 72L50 92 68 72 50 65Z',scarf)
    if row in (1,3):
        shape+=p('M24 31Q18 67 11 75L33 85 45 67 69 85 87 76 75 31Z',hair)
    shape+=o(25,53,7,skin)+o(75,53,7,skin)+p('M24 29H76V51Q77 76 49 79Q23 77 24 51Z',skin)
    shape+=p('M23 58L19 32 29 20 71 19 81 35 75 57 67 39 56 43 60 34 31 43Z',hair)
    shape+=o(39,53,3,ink,1)+o(62,53,3,ink,1)
    shape+=p(['M45 66Q51 70 59 64','M46 66Q53 72 61 64','M44 67Q49 62 57 66','M46 65H54'][row],'none',2.6)
    if row==2:shape+=p('M50 61Q57 56 70 68L53 66 50 64 44 67 28 67Q39 55 50 61Z',hair,1.6)+p('M33 72L50 86 68 72 50 76Z',hair,1.7)
    if clan==0:shape+=p('M23 36L13 19Q50 -2 87 19L77 36Z','paper')+p('M20 29Q50 21 80 29L79 38Q50 46 21 38Z','blue')
    if clan==1:shape+=p('M21 40Q25 2 55 9Q77 9 81 34Z','flame')+p('M69 35L92 28 81 41 92 51 72 47Z','flame')+p('M27 33L69 56 M51 50Q60 70 71 49Z',ink)
    if clan==2:shape+=p('M16 58Q8 20 53 5Q91 26 84 57L70 42 50 29 30 44Z','jade')+p('M24 38L50 24 78 38','none',4,'#6eefd9')
    if clan==3:shape+=p('M21 36Q24 8 51 9T79 36Z','iron')+p('M25 25Q11 27 6 9Q0 37 25 41ZM75 25Q90 27 95 9Q99 37 75 41Z','paper')+p('M21 28H79V39H21Z','oak')
    if clan==4:shape+=p('M6 32L49 5 94 32Q52 42 6 32Z','paper')+p('M6 32Q52 42 94 32','none',5,'#bf3d28')
    if clan==5:shape+=p('M22 43L14 13 36 25 49 4 64 23 86 13 77 44 50 34Z','sun')
    shape+=o(50,28,8,scarf,2)+star(49,26,5)
    if row==3:shape+=p('M26 58Q50 68 74 58L65 76 48 83 34 76Z',uniform)
    badge(shape)
(out/'crew.svg').write_text('<svg xmlns="http://www.w3.org/2000/svg" width="800" height="1200" viewBox="0 0 400 600" stroke-linecap="round" stroke-linejoin="round"><defs>'+defs+'</defs>'+''.join(items)+'</svg>',encoding='utf-8')

