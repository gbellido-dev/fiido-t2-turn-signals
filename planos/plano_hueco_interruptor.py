# Plano del hueco del interruptor (interruptor_retrovisor.scad), en el marco de la cápsula
S = 12.0  # px por mm
cav_x, cav_y, cav_len, panel_t, plug_len, wall, bush_d = 14, 9, 18, 3, 4, 3.2, 6.6
pod_w = 24; pod_h2 = cav_y + 2*wall; L = panel_t + cav_len + plug_len
plug_tol, cable_d, plug_end, lip_len, lip_w = 0.15, 5, 1.6, 3, 1.2
o = []
def P(x): return x*S
def line(x1,y1,x2,y2,cls="v"): o.append(f'<line x1="{x1}" y1="{y1}" x2="{x2}" y2="{y2}" class="{cls}"/>')
def rect(x,y,w,h,cls="v",r=0): o.append(f'<rect x="{x}" y="{y}" width="{w}" height="{h}" rx="{r}" class="{cls}"/>')
def circ(cx,cy,d,cls="v"): o.append(f'<circle cx="{cx}" cy="{cy}" r="{d/2}" class="{cls}"/>')
def text(x,y,t,cls="t",anchor="middle",rot=0):
    tr=f' transform="rotate({rot} {x} {y})"' if rot else ''
    o.append(f'<text x="{x}" y="{y}" class="{cls}" text-anchor="{anchor}"{tr}>{t}</text>')
def fmt(v): return (f"{v:.2f}".rstrip('0').rstrip('.')).replace('.',',')
def dimh(x1,x2,y,yref,label=None):
    for x in (x1,x2): line(x,yref,x,y+(6 if y>yref else -6),"ext")
    o.append(f'<line x1="{x1}" y1="{y}" x2="{x2}" y2="{y}" class="dim" marker-start="url(#a)" marker-end="url(#a)"/>')
    text((x1+x2)/2, y-5, label or fmt(abs(x2-x1)/S))
def dimv(y1,y2,x,xref,label=None):
    for y in (y1,y2): line(xref,y,x+(6 if x>xref else -6),y,"ext")
    o.append(f'<line x1="{x}" y1="{y1}" x2="{x}" y2="{y2}" class="dim" marker-start="url(#a)" marker-end="url(#a)"/>')
    text(x-5,(y1+y2)/2, label or fmt(abs(y2-y1)/S),rot=-90)

W,H = 1600, 1010
# ---- Vista 1: frontal (panel) ----
ox, oy = 120, 170
text(ox-60, oy-70, "1 · FRONTAL (lado palanca)", "h", "start")
rect(ox,oy,P(pod_w),P(pod_h2),"v",P(3.5))
rect(ox+P(wall+ (pod_w-2*wall-cav_x)/2),oy+P(wall),P(cav_x),P(cav_y),"hid")
cx, cy = ox+P(pod_w)/2, oy+P(pod_h2)/2
circ(cx,cy,P(bush_d)); line(cx-P(6),cy,cx+P(6),cy,"ax"); line(cx,cy-P(6),cx,cy+P(6),"ax")
dimh(ox,ox+P(pod_w),oy-25,oy)
dimv(oy,oy+P(pod_h2),ox-25,ox)
o.append(f'<line x1="{cx+P(bush_d)/2*0.7}" y1="{cy+P(bush_d)/2*0.7}" x2="{cx+P(9)}" y2="{oy+P(pod_h2)+45}" class="ld"/>')
text(cx+P(9)+4, oy+P(pod_h2)+60, "Ø6,6 pasante (bush_d)", "t", "start")
text(ox+P(pod_w)/2, oy+P(pod_h2)+100, "exterior aproximado: la cápsula se funde con la tapa", "n")

# ---- Vista 2: sección longitudinal ----
ox2, oy2 = 640, 170
text(ox2-40, oy2-70, "2 · SECCIÓN A-A (por el eje, de lado)", "h", "start")
# paredes (rayado) y hueco
rect(ox2,oy2,P(L),P(pod_h2),"cut")
rect(ox2-1,oy2+P(wall),P(L-panel_t)+1,P(cav_y),"hole")
# agujero casquillo
rect(ox2+P(L-panel_t)-1,oy2+P(pod_h2/2-bush_d/2),P(panel_t)+2,P(bush_d),"hole")
line(ox2+P(L-panel_t),oy2+P(wall),ox2+P(L-panel_t),oy2+P(pod_h2/2-bush_d/2))
line(ox2+P(L-panel_t),oy2+P(pod_h2/2+bush_d/2),ox2+P(L-panel_t),oy2+P(wall+cav_y))
rect(ox2,oy2,P(L),P(pod_h2),"v")
# zona tapón
line(ox2+P(plug_len),oy2+P(wall),ox2+P(plug_len),oy2+P(wall+cav_y),"hid")
text(ox2+P(plug_len)/2, oy2+P(pod_h2)+125, "tapón 4", "n"); line(ox2+P(plug_len)/2, oy2+P(pod_h2)+110, ox2+P(plug_len)/2, oy2+P(pod_h2)-P(wall), "ld")
# interruptor de referencia (punteado)
bx = ox2+P(L-panel_t)
rect(bx-P(10),oy2+P(pod_h2/2-4),P(10),P(8),"ref")
rect(bx-P(10+5),oy2+P(pod_h2/2)-P(0.6),P(5),P(1.2),"ref"); text(bx-P(12.5), oy2+P(pod_h2/2)-12, "patillas 5", "r")
text(bx-P(5), oy2+P(pod_h2/2)+5, "cuerpo 10", "r")
line(ox2+P(L/2), oy2-P(1)+0, ox2+P(L/2), oy2+P(pod_h2)+P(1),"ax0")
# cotas
dimh(ox2,ox2+P(L),oy2-25,oy2)
dimh(ox2+P(L-panel_t),ox2+P(L),oy2+P(pod_h2)+28,oy2+P(pod_h2))
dimh(ox2,ox2+P(L-panel_t),oy2+P(pod_h2)+58,oy2+P(pod_h2)+P(0))
dimh(ox2+P(plug_len),ox2+P(L-panel_t),oy2+P(pod_h2)+88,oy2+P(pod_h2), fmt(cav_len)+" (cav_len)")
dimv(oy2+P(wall),oy2+P(wall+cav_y),ox2+P(L)+30,ox2+P(L))
dimv(oy2,oy2+P(wall),ox2+P(L)+70,ox2+P(L))
dimv(oy2+P(pod_h2/2-bush_d/2),oy2+P(pod_h2/2+bush_d/2),ox2-30,ox2)
text(ox2-12, oy2+P(pod_h2)-4, "← detrás", "n", "end")
text(ox2+P(L)+20, oy2+P(pod_h2/2)+75, "palanca →", "n", "start")

# ---- Vista 3: trasera ----
ox3, oy3 = 120, 690
text(ox3-60, oy3-70, "3 · TRASERA (por donde entra el interruptor)", "h", "start")
rect(ox3,oy3,P(pod_w),P(pod_h2),"cut",P(3.5))
hx = ox3+P((pod_w-cav_x)/2)
rect(hx,oy3+P(wall),P(cav_x),P(cav_y),"hole")
rect(ox3,oy3,P(pod_w),P(pod_h2),"v",P(3.5)); rect(hx,oy3+P(wall),P(cav_x),P(cav_y),"v")
circ(ox3+P(pod_w)/2,oy3+P(pod_h2)/2,P(bush_d),"hid")
rect(ox3+P(pod_w/2-6.5),oy3+P(pod_h2/2-4),P(13),P(8),"ref")
dimh(hx,hx+P(cav_x),oy3-25,oy3+P(wall), fmt(cav_x)+" (cav_x)")
dimv(oy3+P(wall),oy3+P(wall+cav_y),ox3-25,hx, fmt(cav_y)+" (cav_y)")
dimh(ox3,hx,oy3+P(pod_h2)+30,oy3+P(pod_h2))
dimh(ox3,ox3+P(pod_w),oy3+P(pod_h2)+65,oy3+P(pod_h2))
text(ox3+P(pod_w)+15, oy3+P(pod_h2/2), "← interruptor 13 × 8", "r", "start")

# ---- Tapón ----
ox4, oy4 = 1180, 200
text(ox4-40, oy4-100, "4 · TAPÓN (desde dentro y en corte)", "h", "start")
pw, ph = cav_x-2*plug_tol, cav_y-2*plug_tol           # labio por fuera
iw, ih = pw-2*lip_w, ph-2*lip_w                        # labio por dentro
rect(ox4,oy4,P(pod_w),P(pod_h2),"v",P(3.5))
rect(ox4+P((pod_w-pw)/2),oy4+P((pod_h2-ph)/2),P(pw),P(ph),"v")
rect(ox4+P((pod_w-iw)/2),oy4+P((pod_h2-ih)/2),P(iw),P(ih),"v")
circ(ox4+P(pod_w/2),oy4+P(pod_h2/2),P(cable_d))
dimh(ox4,ox4+P(pod_w),oy4-25,oy4); dimv(oy4,oy4+P(pod_h2),ox4-25,ox4)
dimh(ox4+P((pod_w-pw)/2),ox4+P((pod_w+pw)/2),oy4+P(pod_h2)+30,oy4+P((pod_h2+ph)/2))
text(ox4+P(pod_w/2), oy4+P(pod_h2)+75, f"labio {fmt(pw)} × {fmt(ph)}, pared {fmt(lip_w)} · cable Ø{cable_d}", "t")
ax, ay = ox4, oy4+P(pod_h2)+150
base = ay+P(lip_len)
dpath = f"M{ax},{base} L{ax+P(pod_w)},{base} L{ax+P(pod_w)},{base+P(plug_len-3.5)} Q{ax+P(pod_w)},{base+P(plug_len)} {ax+P(pod_w-3.5)},{base+P(plug_len)} L{ax+P(3.5)},{base+P(plug_len)} Q{ax},{base+P(plug_len)} {ax},{base+P(plug_len-3.5)} Z"
o.append(f'<path d="{dpath}" class="cut"/>')
for x0 in ((pod_w-pw)/2, (pod_w+pw)/2-lip_w):
    rect(ax+P(x0),ay,P(lip_w),P(lip_len)+1,"cut")
rect(ax+P((pod_w-iw)/2),base-1,P(iw),P(plug_len-plug_end)+1,"hole")
rect(ax+P((pod_w-cable_d)/2),base+P(plug_len-plug_end)-1,P(cable_d),P(plug_end)+2,"hole")
o.append(f'<path d="{dpath}" class="v"/>')
for x0 in ((pod_w-pw)/2, (pod_w+pw)/2-lip_w):
    rect(ax+P(x0),ay,P(lip_w),P(lip_len),"v")
line(ax+P((pod_w-iw)/2),base,ax+P((pod_w-iw)/2),base+P(plug_len-plug_end)); line(ax+P((pod_w+iw)/2),base,ax+P((pod_w+iw)/2),base+P(plug_len-plug_end))
line(ax+P((pod_w-iw)/2),base+P(plug_len-plug_end),ax+P((pod_w-cable_d)/2),base+P(plug_len-plug_end))
line(ax+P((pod_w+cable_d)/2),base+P(plug_len-plug_end),ax+P((pod_w+iw)/2),base+P(plug_len-plug_end))
line(ax+P((pod_w-cable_d)/2),base+P(plug_len-plug_end),ax+P((pod_w-cable_d)/2),base+P(plug_len)); line(ax+P((pod_w+cable_d)/2),base+P(plug_len-plug_end),ax+P((pod_w+cable_d)/2),base+P(plug_len))
dimv(ay,base,ax+P(pod_w)+28,ax+P((pod_w+pw)/2), fmt(lip_len))
dimv(base,base+P(plug_len),ax+P(pod_w)+28,ax+P(pod_w), fmt(plug_len))
dimv(base+P(plug_len-plug_end),base+P(plug_len),ax-25,ax+P((pod_w-iw)/2), fmt(plug_end))
text(ax+P(pod_w/2), base+P(plug_len)+40, "por fuera sigue la forma de la cápsula", "n")
text(ax+P(pod_w/2), base+P(plug_len)+60, f"holgura del labio {fmt(plug_tol)} por lado (plug_tol)", "n")

# ---- tabla ----
tx, ty = 640, 720
rows = [("cav_x","14","ancho del hueco: interruptor 13 + 0,5 por lado"),
        ("cav_y","9","alto del hueco: interruptor 8 + 0,5 por lado"),
        ("cav_len","18","del panel al tapón (cuerpo + patillas + soldaduras)"),
        ("panel_t","3","grosor del panel (lo que aprieta la tuerca)"),
        ("bush_d","6,6","agujero del casquillo (1/4\" o M6)"),
        ("wall","3,2","pared arriba/abajo del hueco")]
text(tx, ty-12, "Parámetros (mm) · interruptor_retrovisor.scad", "h", "start")
for i,(a,b,c) in enumerate(rows):
    y = ty+18+i*26
    text(tx, y, a, "m", "start"); text(tx+110, y, b, "m", "start"); text(tx+170, y, c, "t", "start")
text(tx, ty+18+6*26+8, "Punteado rojo: interruptor supuesto (cuerpo 13 × 8 × 10, patillas 5, casquillo 6,35), SIN la tuerca interior: el cuerpo apoya en el panel.", "n", "start")
text(40, H-20, "Escala 12:1 en pantalla · cotas en mm · Fiido T2 – mando de intermitentes sobre la abrazadera del retrovisor", "n", "start")

svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">
<defs>
<marker id="a" viewBox="0 0 10 10" refX="5" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,1 L10,5 L0,9 z" fill="#1d4e89"/></marker>
<pattern id="hatch" width="7" height="7" patternTransform="rotate(45)" patternUnits="userSpaceOnUse"><line x1="0" y1="0" x2="0" y2="7" stroke="#7d8794" stroke-width="1.2"/></pattern>
</defs>
<style>
.v{{fill:none;stroke:#1f2933;stroke-width:2.2}} .hid{{fill:none;stroke:#1f2933;stroke-width:1.3;stroke-dasharray:7 4}}
.cut{{fill:url(#hatch);stroke:none}} .hole{{fill:#ffffff;stroke:none}}
.ref{{fill:none;stroke:#c0392b;stroke-width:1.3;stroke-dasharray:3 3}}
.ax{{stroke:#555;stroke-width:1;stroke-dasharray:14 4 2 4}} .ax0{{stroke:none}}
.ext{{stroke:#1d4e89;stroke-width:0.9}} .dim{{stroke:#1d4e89;stroke-width:1.1}} .ld{{stroke:#1d4e89;stroke-width:1}}
text{{font-family:DejaVu Sans,Arial,sans-serif}}
.t{{font-size:17px;fill:#1d4e89}} .h{{font-size:20px;font-weight:bold;fill:#1f2933}} .n{{font-size:14px;fill:#555}}
.r{{font-size:13px;fill:#c0392b}} .m{{font-size:16px;font-family:DejaVu Sans Mono,monospace;fill:#1f2933}}
</style>
<rect width="100%" height="100%" fill="#fff"/>
{chr(10).join(o)}
</svg>'''
open('hueco_interruptor_retrovisor.svg','w').write(svg)
