extends RefCounted
# Written by tools/atlas_world.py
const L=46.
const HALF=24.
const WHIRL=Vector3(2.4,28.6,6.4)
const CHASM=Vector4(0.0,38.6,8.6,5.4)
# The lane after this many stops swings round the hole in the sea.
const ROUND=80
const BYPASS=[Vector2(-5.40,352.20),Vector2(-10.20,356.80),Vector2(-10.90,362.40),Vector2(-7.60,367.60)]
const STOPS=[
    [Vector2(-2.00,3.60),Vector2(3.60,7.20),Vector2(6.60,11.00),Vector2(1.40,14.70),Vector2(-4.60,18.30),Vector2(-6.60,22.00),Vector2(-0.80,25.60),Vector2(5.20,29.20),Vector2(4.60,32.80),Vector2(-1.20,37.00)],
    [Vector2(1.00,49.60),Vector2(-4.80,53.20),Vector2(-5.40,57.00),Vector2(1.20,60.70),Vector2(6.40,64.30),Vector2(4.20,68.00),Vector2(-2.60,71.60),Vector2(-6.60,75.20),Vector2(-2.40,78.80),Vector2(2.60,83.00)],
    [Vector2(-2.00,95.60),Vector2(3.60,98.80),Vector2(6.80,102.80),Vector2(1.80,106.60),Vector2(-4.00,109.60),Vector2(-7.00,113.80),Vector2(-7.40,118.60),Vector2(-6.20,123.40),Vector2(-2.40,127.40),Vector2(4.00,129.80)],
    [Vector2(-1.00,141.60),Vector2(4.80,145.20),Vector2(5.60,149.00),Vector2(-0.60,152.70),Vector2(-6.20,156.30),Vector2(-4.80,160.00),Vector2(1.60,163.60),Vector2(6.80,167.20),Vector2(2.40,170.80),Vector2(-2.60,175.00)],
    [Vector2(1.00,187.60),Vector2(-4.60,191.20),Vector2(-6.60,195.00),Vector2(-2.00,198.70),Vector2(4.20,202.30),Vector2(6.60,206.00),Vector2(3.00,209.60),Vector2(-3.40,213.20),Vector2(-6.40,216.80),Vector2(-1.80,221.00)],
    [Vector2(-2.00,233.60),Vector2(4.20,237.20),Vector2(6.80,241.00),Vector2(2.60,244.70),Vector2(-3.40,248.30),Vector2(-7.00,252.00),Vector2(-3.00,255.60),Vector2(3.40,259.20),Vector2(6.40,262.80),Vector2(0.60,267.00)],
    [Vector2(1.40,279.60),Vector2(-4.40,283.20),Vector2(-6.60,287.00),Vector2(-0.80,290.70),Vector2(5.00,294.30),Vector2(6.40,298.00),Vector2(0.60,301.60),Vector2(-5.40,305.20),Vector2(-4.60,308.80),Vector2(1.40,313.00)],
    [Vector2(-1.00,325.40),Vector2(4.60,328.60),Vector2(6.40,332.00),Vector2(0.80,335.00),Vector2(-5.20,337.60),Vector2(-6.60,341.20),Vector2(-1.00,343.80),Vector2(5.00,346.20),Vector2(7.60,349.80),Vector2(1.00,350.60)],
    [Vector2(-4.80,372.60),Vector2(1.20,375.80),Vector2(6.40,379.20),Vector2(3.20,383.00),Vector2(-3.20,386.40),Vector2(-6.60,390.20),Vector2(-1.60,393.80),Vector2(4.80,397.20),Vector2(5.40,401.00),Vector2(-1.20,405.00)],
    [Vector2(4.20,417.40),Vector2(-1.80,421.00),Vector2(-6.40,424.60),Vector2(-3.40,428.40),Vector2(3.40,431.80),Vector2(6.80,435.80),Vector2(2.20,439.60),Vector2(-4.40,442.80),Vector2(-5.60,446.60),Vector2(0.60,451.00)],
    [Vector2(-1.40,463.60),Vector2(3.60,467.20),Vector2(5.60,471.00),Vector2(0.40,474.20),Vector2(-5.20,477.20),Vector2(-5.80,481.20),Vector2(-0.40,484.20),Vector2(5.20,487.20),Vector2(5.40,491.20),Vector2(0.00,495.40)],
    [Vector2(2.00,509.80),Vector2(-3.80,513.00),Vector2(-6.20,516.80),Vector2(-1.00,520.00),Vector2(5.20,523.00),Vector2(6.40,526.80),Vector2(1.00,530.20),Vector2(-5.00,533.40),Vector2(-5.60,537.40),Vector2(0.40,542.00)],
]
