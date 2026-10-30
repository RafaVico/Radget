import math, sys
sys.path.insert(0,'/tmp/claude-0/sym')
from iconos import ICONS
def f(v): 
    s=('%.2f'%v).rstrip('0').rstrip('.')
    return s if s not in ('-0','') else '0'
def apt(cx,cy,r,a): return (cx+r*math.cos(math.radians(a)), cy+r*math.sin(math.radians(a)))

# ---------- SVG ----------
def svg_op(op, col):
    k=op[0]
    if k=="path":
        d=[]; started=False
        for s in op[1]:
            if s[0]=="M": d.append(f"M{f(s[1])} {f(s[2])}"); started=True
            elif s[0]=="L": d.append(f"L{f(s[1])} {f(s[2])}")
            elif s[0]=="C": d.append("C"+" ".join(f(v) for v in s[1:]))
            elif s[0]=="Z": d.append("Z")
            elif s[0]=="A":
                _,cx,cy,r,a1,a2,ccw=s
                x1,y1=apt(cx,cy,r,a1); x2,y2=apt(cx,cy,r,a2)
                d.append(("L" if started else "M")+f"{f(x1)} {f(y1)}"); started=True
                span=abs(a2-a1); large=1 if span>180 else 0; sweep=0 if ccw else 1
                d.append(f"A{f(r)} {f(r)} 0 {large} {sweep} {f(x2)} {f(y2)}")
        return paint(f'<path d="{" ".join(d)}"', op[2], col)
    if k=="circle":
        _,cx,cy,r,m=op; return paint(f'<circle cx="{f(cx)}" cy="{f(cy)}" r="{f(r)}"', m, col)
    if k=="rbox":
        _,x,y,w,h,r,m=op; return paint(f'<rect x="{f(x)}" y="{f(y)}" width="{f(w)}" height="{f(h)}" rx="{f(r)}"', m, col)
def paint(el,m,col):
    fill = col if "f" in m else "none"
    stroke = f'stroke="{col}" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"' if "s" in m else 'stroke="none"'
    return f'{el} fill="{fill}" {stroke}/>'
def svg(name, ops, size=24, col="#222"):
    body="".join(svg_op(o,col) for o in ops)
    return f'<svg xmlns="http://www.w3.org/2000/svg" width="{size}" height="{size}" viewBox="0 0 24 24">{body}</svg>'

# ---------- PureBasic ----------
def pb_op(op):
    k=op[0]; L=[]
    if k=="path":
        started=False
        for s in op[1]:
            if s[0]=="M": L.append(f"MovePathCursor({f(s[1])}, {f(s[2])})"); started=True
            elif s[0]=="L": L.append(f"AddPathLine({f(s[1])}, {f(s[2])})")
            elif s[0]=="C": L.append("AddPathCurve("+", ".join(f(v) for v in s[1:])+")")
            elif s[0]=="Z": L.append("ClosePath()")
            elif s[0]=="A":
                _,cx,cy,r,a1,a2,ccw=s
                fl=[]
                if started: fl.append("#PB_Path_Connected")
                if ccw: fl.append("#PB_Path_CounterClockwise")
                L.append(f"AddPathCircle({f(cx)}, {f(cy)}, {f(r)}, {f(a1)}, {f(a2)}" + (", "+" | ".join(fl) if fl else "") + ")")
                started=True
        L.append(pb_paint(op[2]))
    elif k=="circle":
        _,cx,cy,r,m=op; L.append(f"AddPathCircle({f(cx)}, {f(cy)}, {f(r)})"); L.append(pb_paint(m))
    elif k=="rbox":
        _,x,y,w,h,r,m=op; L.append(f"SymRoundBox({f(x)}, {f(y)}, {f(w)}, {f(h)}, {f(r)})"); L.append(pb_paint(m))
    return L
def pb_paint(m):
    return {"s":"SymStroke()","f":"FillPath()","fs":"FillPath(#PB_Path_Preserve) : SymStroke()"}[m]
def pb_cases():
    out=[]
    for name,ops in ICONS:
        out.append(f"    Case #RadSymbol_{name}")
        for op in ops:
            out.append("      " + " : ".join(pb_op(op)))
    return "\n".join(out)
