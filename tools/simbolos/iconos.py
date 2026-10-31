# Definición de los iconos de Radget: rejilla 24x24, trazo 2, extremos redondos.
# Operaciones:
#  ("path", segs, mode)  segs: ("M",x,y) ("L",x,y) ("A",cx,cy,r,a1,a2,ccw) ("C",x1,y1,x2,y2,x,y) ("Z",)
#                        mode: "s" trazo, "f" relleno, "fs" relleno y trazo
#  ("circle", cx, cy, r, mode)
#  ("rbox", x, y, w, h, r, mode)
import math
def P(*pts, close=False, mode="s"):
    s=[("M",)+pts[0]]+[("L",)+p for p in pts[1:]]
    if close: s.append(("Z",))
    return ("path", s, mode)
def L(x1,y1,x2,y2): return P((x1,y1),(x2,y2))
def C(cx,cy,r,mode="s"): return ("circle",cx,cy,r,mode)
def dot(cx,cy,r=1.25): return ("circle",cx,cy,r,"f")
def R(x,y,w,h,r,mode="s"): return ("rbox",x,y,w,h,r,mode)
def head(x,y,ang,ln=4.5,spread=40):
    # punta de flecha en (x,y) apuntando en la dirección ang (grados, y hacia abajo)
    a1=math.radians(ang+180-spread); a2=math.radians(ang+180+spread)
    p1=(round(x+ln*math.cos(a1),2),round(y+ln*math.sin(a1),2)); p2=(round(x+ln*math.cos(a2),2),round(y+ln*math.sin(a2),2))
    return P(p1,(x,y),p2)
def pt(cx,cy,r,a): return (round(cx+r*math.cos(math.radians(a)),2), round(cy+r*math.sin(math.radians(a)),2))

FILE=[P((6,3),(14,3),(19,8),(19,21),(6,21),close=True), P((14,3),(14,8),(19,8))]
EYE=[("path",[("M",2,12),("C",5.5,5.5,18.5,5.5,22,12),("C",18.5,18.5,5.5,18.5,2,12),("Z",)],"s"), C(12,12,3)]
def gear():
    pts=[]
    for k in range(8):
        a=k*45
        pts += [pt(12,12,7,a-13), pt(12,12,9.6,a-8), pt(12,12,9.6,a+8), pt(12,12,7,a+13)]
    return [P(*pts,close=True), C(12,12,3)]
rs, re_ = -60, 240
ICONS = [
 ("File", FILE),
 ("New", FILE+[L(12.5,11,12.5,17), L(9.5,14,15.5,14)]),
 ("Folder", [P((3,6),(9,6),(11,8.5),(21,8.5),(21,19),(3,19),close=True)]),
 ("Open", [P((19,11),(19,8.5),(11,8.5),(9,6),(3,6),(3,19),(19,19),(22,11),(6.5,11),(3,19))]),
 ("Save", [P((4,4),(16,4),(20,8),(20,20),(4,20),close=True), P((7,20),(7,14),(17,14),(17,20)), P((8,4),(8,8),(15,8),(15,4))]),
 ("Cut", [C(6.5,18,3), C(17.5,18,3), L(8.6,15.8,16.5,4), L(15.4,15.8,7.5,4)]),
 ("Copy", [R(9,9,11,11,2), P((9,15),(5,15),(4,14),(4,5),(5,4),(14,4),(15,5),(15,9))]),
 ("Paste", [P((9,5),(6,5),(5,6),(5,20),(6,21),(18,21),(19,20),(19,6),(18,5),(15,5)), R(9,3,6,4,1)]),
 ("Undo", [("path",[("M",10,20),("L",14,20),("A",14,14.5,5.5,90,-90,True),("L",4,9)],"s"), head(4,9,180)]),
 ("Redo", [("path",[("M",14,20),("L",10,20),("A",10,14.5,5.5,90,270,False),("L",20,9)],"s"), head(20,9,0)]),
 ("Delete", [L(3,6,21,6), P((9,6),(9,3.5),(15,3.5),(15,6)), P((5,6),(6,21),(18,21),(19,6)), L(10,10.5,10,16.5), L(14,10.5,14,16.5)]),
 ("Add", [L(12,5,12,19), L(5,12,19,12)]),
 ("Remove", [L(5,12,19,12)]),
 ("Close", [L(6,6,18,18), L(18,6,6,18)]),
 ("Check", [P((4,12.5),(9.5,18),(20,6))]),
 ("Search", [C(10.5,10.5,6.5), L(15.3,15.3,20.5,20.5)]),
 ("Edit", [P((4,20),(5,15.5),(15.5,5),(19,8.5),(8.5,19),close=True), L(13,7.5,16.5,11)]),
 ("Refresh", [("path",[("A",12,12,8,30,330,False)],"s"), head(*pt(12,12,8,330), 330+90, 5, 45)]),
 ("ArrowUp", [L(12,19,12,5), P((6,11),(12,5),(18,11))]),
 ("ArrowDown", [L(12,5,12,19), P((6,13),(12,19),(18,13))]),
 ("ArrowLeft", [L(19,12,5,12), P((11,6),(5,12),(11,18))]),
 ("ArrowRight", [L(5,12,19,12), P((13,6),(19,12),(13,18))]),
 ("ChevronUp", [P((6,15),(12,9),(18,15))]),
 ("ChevronDown", [P((6,9),(12,15),(18,9))]),
 ("ChevronLeft", [P((15,6),(9,12),(15,18))]),
 ("ChevronRight", [P((9,6),(15,12),(9,18))]),
 ("Home", [P((3,11),(12,3),(21,11)), P((5.5,9),(5.5,21),(18.5,21),(18.5,9)), P((10,21),(10,15),(14,15),(14,21))]),
 ("Info", [C(12,12,9), L(12,11,12,16.5), dot(12,7.8)]),
 ("Warning", [P((12,3.5),(21.5,20),(2.5,20),close=True), L(12,9.5,12,14), dot(12,17)]),
 ("Error", [C(12,12,9), L(9,9,15,15), L(15,9,9,15)]),
 ("Help", [C(12,12,9), ("path",[("A",12,9.5,2.8,-180,30,False),("L",12,13.3)],"s"), dot(12,16.8)]),
 ("Settings", gear()),
 ("Menu", [L(4,6,20,6), L(4,12,20,12), L(4,18,20,18)]),
 ("Eye", EYE),
 ("EyeOff", EYE+[L(4,4,20,20)]),
 ("Lock", [R(5,11,14,10,2), ("path",[("M",8,11),("L",8,8),("A",12,8,4,180,360,False),("L",16,11)],"s"), dot(12,16)]),
 ("Play", [P((7,4.5),(19.5,12),(7,19.5),close=True,mode="fs")]),
 ("Pause", [R(6,5,4,14,1,"fs"), R(14,5,4,14,1,"fs")]),
 ("Stop", [R(6,6,12,12,2,"fs")]),
 # añadidos después (al final, para no cambiar los números de los anteriores)
 ("LockOpen", [R(5,11,14,10,2), ("path",[("M",8,11),("L",8,7),("A",12,7,4,180,360,False),("L",16,8)],"s"), dot(12,16)]),
 ("More", [dot(5,12,1.75), dot(12,12,1.75), dot(19,12,1.75)]),
]
