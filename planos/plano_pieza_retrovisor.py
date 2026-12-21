import re, math, sys
D = dict(zip("pan_y pan_z L pod_w pod_h face_y cl_bot cover_top scr_sp head_sink plate_y tilt panel_t cav_len plug_len cav_x cav_y bush_d scr_d head_d leg_d".split(),
  [7.50709, -36.9081, 25, 24, 7.7, 9.5, -21, 25, 32, 3, 4.5, -15, 3, 18, 4, 14, 9, 6.6, 5.5, 13, 9]))
def paths(f):
    s = open(f).read()
    return re.findall(r'<path d="([^"]+)"', s, re.S)
def bbox(f):
    vb = list(map(float, re.search(r'viewBox="([^"]+)"', open(f).read()).group(1).split()))
    return vb
o = []
def line(x1,y1,x2,y2,cls="v"): o.append(f'<line x1="{x1:.1f}" y1="{y1:.1f}" x2="{x2:.1f}" y2="{y2:.1f}" class="{cls}"/>')
def text(x,y,t,cls="t",anchor="middle",rot=0):
    tr=f' transform="rotate({rot} {x:.1f} {y:.1f})"' if rot else ''
    o.append(f'<text x="{x:.1f}" y="{y:.1f}" class="{cls}" text-anchor="{anchor}"{tr}>{t}</text>')
def fmt(v): return (f"{v:.1f}".rstrip('0').rstrip('.')).replace('.',',')
class View:
    def __init__(s, ox, oy, S): s.ox, s.oy, s.S = ox, oy, S
    def p(s, u, v): return (s.ox + s.S*u, s.oy - s.S*v)      # modelo (u, v) -> px
    def shape(s, f, cls):
        for d in paths(f):
            def conv(m):
                u, w = float(m.group(1)), float(m.group(2))     # el SVG de OpenSCAD ya tiene w = -v
                return f"{s.ox + s.S*u:.2f},{s.oy + s.S*w:.2f}"
            d2 = re.sub(r'(-?[\d.]+),(-?[\d.]+)', conv, d)
            o.append(f'<path d="{d2}" class="{cls}"/>')
    def dimv(s, v1, v2, u_at, u_ref, label=None, side=-1):
        x = s.p(u_at,0)[0]; xr = s.p(u_ref,0)[0]
        y1 = s.p(0,v1)[1]; y2 = s.p(0,v2)[1]
        for y in (y1,y2): line(xr, y, x + side*6, y, "ext")
        o.append(f'<line x1="{x:.1f}" y1="{y1:.1f}" x2="{x:.1f}" y2="{y2:.1f}" class="dim" marker-start="url(#a)" marker-end="url(#a)"/>')
        text(x + (-6 if side<0 else 16), (y1+y2)/2, label or fmt(abs(v2-v1)), rot=-90)
    def dimh(s, u1, u2, v_at, v_ref, label=None, side=1):
        y = s.p(0,v_at)[1]; yr = s.p(0,v_ref)[1]
        x1 = s.p(u1,0)[0]; x2 = s.p(u2,0)[0]
        for x in (x1,x2): line(x, yr, x, y + side*6, "ext")
        o.append(f'<line x1="{x1:.1f}" y1="{y:.1f}" x2="{x2:.1f}" y2="{y:.1f}" class="dim" marker-start="url(#a)" marker-end="url(#a)"/>')
        text((x1+x2)/2, y - 6, label or fmt(abs(u2-u1)))
    def axis(s, u1, v1, u2, v2):
        a = s.p(u1,v1); b = s.p(u2,v2); line(*a, *b, "ax")
    def note(s, u, v, t, dx, dy, anchor="start"):
        a = s.p(u,v); line(a[0], a[1], a[0]+dx, a[1]+dy, "ld"); text(a[0]+dx+(4 if anchor=="start" else -4), a[1]+dy+5, t, "t", anchor)

pts = [tuple(map(float, m)) for d in paths("side.svg") for m in re.findall(r'(-?[\d.]+),(-?[\d.]+)', d)]
ZMIN = -max(p[1] for p in pts); YMIN = min(p[0] for p in pts)
W, H = 1700, 1150
S = 8.0
t = math.radians(D['tilt']); ax = (math.cos(t), math.sin(t))      # eje del interruptor en (Y, Z)
pc = (D['pan_y'], D['pan_z'])
rear = (pc[0] - D['L']*ax[0], pc[1] - D['L']*ax[1])

# ---------- 1. Sección por el centro (lateral) ----------
v1 = View(430, 330, S)
text(60, 60, "1 · SECCIÓN POR EL CENTRO (vista lateral, a lo largo del manillar)", "h", "start")
v1.shape("side.svg", "sil"); v1.shape("sec.svg", "cut"); v1.shape("capsec.svg", "cut2")
# referencias
v1.axis(-22, 16, 14, 16); v1.axis(-22, -16, 14, 16-32)
a = v1.p(-21, D['cl_bot']); b = v1.p(0, D['cl_bot']); line(*a, *b, "ph"); text(a[0]-4, a[1]+5, "borde inferior abrazadera", "n", "end")
a = v1.p(0, 28); b = v1.p(0, -56); line(*a, *b, "ph"); text(b[0], b[1]+16, "apoyo de las cabezas (Y = 0)", "n")
v1.axis(pc[0] + 6*ax[0], pc[1] + 6*ax[1], rear[0] - 3*ax[0], rear[1] - 3*ax[1])
# cotas verticales
zmin = ZMIN
v1.dimv(zmin, D['cover_top'], -24, -18, side=-1)
v1.dimv(16, D['cover_top'], 15, D['face_y'], side=1)
v1.dimv(-16, 16, 15, D['face_y'], fmt(D['scr_sp'])+" entre tornillos", side=1)
v1.dimv(D['pan_z'], -16, 21, D['face_y'], side=1)
v1.dimv(D['cl_bot'], -16, -12, -6, side=-1)
# cotas horizontales
v1.dimh(YMIN, D['face_y'], -52, zmin, side=1)
v1.dimh(0, D['plate_y'], 30, 25, side=-1)
v1.dimh(D['plate_y'], D['face_y'], 30, 25, side=-1)
v1.dimh(0, D['pan_y'], -46, -40, fmt(D['pan_y']), side=1)
# notas
v1.note(D['face_y']-1.5, 16+5, f"Ø{fmt(D['head_d'])} × {fmt(D['head_sink'])} / Ø{fmt(D['scr_d'])}", 60, -40)
v1.note(D['plate_y']/2, -16-4.5, f"patas Ø{fmt(D['leg_d'])} sobre los asientos", 120, 70)
v1.note(pc[0]+1, pc[1]-2, f"panel {fmt(D['panel_t'])} · casquillo Ø{fmt(D['bush_d'])}", 60, 70)
v1.note(rear[0]+8*ax[0], rear[1]+8*ax[1], "hueco del interruptor", -110, 50, "end")
v1.note(rear[0]+2*ax[0]+0, rear[1]+2*ax[1]-6, f"tapón (rayado inverso): {fmt(D['plug_len'])} + labio 3", -200, 90, "start")
a = v1.p(*pc); text(a[0]+90, a[1]-30, "eje palanca 15° hacia abajo", "t", "start")
a = v1.p(D['face_y']+2, D['cl_bot']-1); 
text(v1.p(-4, -62)[0], v1.p(0,-62)[1]+20, "← hacia delante de la bici          hacia el ciclista →", "n")
text(80, v1.p(0,-62)[1]+60, f"Cápsula: {fmt(D['pod_w'])} de ancho × {fmt(2*D['pod_h'])} de alto × {fmt(D['L'])} de largo a lo largo del eje de la palanca", "t", "start")
text(80, v1.p(0,-62)[1]+88, f"Hueco del interruptor: {fmt(D['cav_x'])} × {fmt(D['cav_y'])}, {fmt(D['cav_len'])} desde el panel hasta el tapón + {fmt(D['plug_len'])} del tapón (detalle en el plano del hueco)", "t", "start")

# ---------- 2. Frontal (desde el ciclista) ----------
v2 = View(980, 330, S)
text(860, 60, "2 · FRONTAL (desde el ciclista)", "h", "start")
v2.shape("front.svg", "sil2")
for z in (16, -16):
    c = v2.p(0, z); o.append(f'<circle cx="{c[0]:.1f}" cy="{c[1]:.1f}" r="{S*D["scr_d"]/2:.1f}" class="v"/>')
    o.append(f'<circle cx="{c[0]:.1f}" cy="{c[1]:.1f}" r="{S*D["head_d"]/2:.1f}" class="v"/>')
    v2.axis(-16, z, 16, z)
v2.axis(0, 29, 0, -47)
v2.dimh(-12, 12, 31, 25, side=-1)
v2.dimv(-16, 16, 18, 12, fmt(32), side=1)
v2.dimv(16, D['cover_top'], 18, 12, side=1)
v2.dimv(zmin, D['cover_top'], -24, -12, side=-1)
v2.note(3.5, 16+3.5, f"Ø{fmt(D['head_d'])} × {fmt(D['head_sink'])} / Ø{fmt(D['scr_d'])}", 120, -60)
v2.note(0, D['pan_z']+3.3, f"casquillo Ø{fmt(D['bush_d'])} (palanca)", 120, 40)
c = v2.p(0, D['pan_z']); o.append(f'<circle cx="{c[0]:.1f}" cy="{c[1]:.1f}" r="{S*D["bush_d"]/2:.1f}" class="v"/>')
v2.dimv(D['pan_z'], -16, -18, -3.3, side=-1)

# ---------- 3. Planta (desde arriba) ----------
v3 = View(1420, 300, S)
text(1300, 60, "3 · PLANTA (desde arriba)", "h", "start")
v3.shape("top.svg", "sil2")
v3.dimh(-12, 12, 16, D['face_y'], side=-1)
v3.dimv(YMIN, D['face_y'], 17, 12, side=1)
text(v3.p(0, 14)[0], v3.p(0, 14)[1]-40, "ciclista ↑", "n")

# ---------- tabla ----------
tx, ty = 860, 975
rows = [("Tornillos", "M5, unos 6,5 mm más largos que los originales"),
        ("Distancia entre tornillos", "32 mm (medida)"),
        ("Cápsula del interruptor", f"debajo de la abrazadera, {fmt(-D['cl_bot']-0)} − … 2 mm de holgura bajo su borde"),
        ("Hueco del interruptor", "14 × 9 mm, 18 mm hasta el tapón + 4 del tapón"),
        ("Ancho de la pieza", "24 mm (abrazadera 19 + 2,5 por lado)"),
        ("Impresión", "de lado, con este perfil apoyado en la cama; brim")]
rows[2] = ("Cápsula del interruptor", "justo debajo de la abrazadera, con 2 mm de holgura")
text(tx, ty-14, "Resumen", "h", "start")
for i,(a,b) in enumerate(rows):
    y = ty + 20 + i*26
    text(tx, y, a, "m", "start"); text(tx+260, y, b, "t", "start")
text(40, H-20, "Cotas en mm · escala 8:1 en pantalla · interruptor_retrovisor.scad · Fiido T2", "n", "start")

svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{W}" height="{H}" viewBox="0 0 {W} {H}">
<defs>
<marker id="a" viewBox="0 0 10 10" refX="5" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse"><path d="M0,1 L10,5 L0,9 z" fill="#1d4e89"/></marker>
<pattern id="hatch" width="7" height="7" patternTransform="rotate(45)" patternUnits="userSpaceOnUse"><rect width="7" height="7" fill="#eef1f5"/><line x1="0" y1="0" x2="0" y2="7" stroke="#8792a0" stroke-width="1.2"/></pattern>
<pattern id="hatch2" width="7" height="7" patternTransform="rotate(-45)" patternUnits="userSpaceOnUse"><rect width="7" height="7" fill="#f6efe4"/><line x1="0" y1="0" x2="0" y2="7" stroke="#a08c6e" stroke-width="1.2"/></pattern>
</defs>
<style>
.v{{fill:none;stroke:#1f2933;stroke-width:1.8}}
.cut{{fill:url(#hatch);stroke:#1f2933;stroke-width:2.2;fill-rule:evenodd}}
.cut2{{fill:url(#hatch2);stroke:#1f2933;stroke-width:2.2;fill-rule:evenodd}}
.sil{{fill:#ffffff;stroke:#1f2933;stroke-width:1.2;stroke-dasharray:6 4}}
.sil2{{fill:#eef1f5;stroke:#1f2933;stroke-width:2.2;fill-rule:evenodd}}
.ax{{stroke:#666;stroke-width:1;stroke-dasharray:14 4 2 4}}
.ph{{stroke:#999;stroke-width:1;stroke-dasharray:4 4}}
.ext{{stroke:#1d4e89;stroke-width:0.9}} .dim{{stroke:#1d4e89;stroke-width:1.1}} .ld{{stroke:#1d4e89;stroke-width:1}}
text{{font-family:DejaVu Sans,Arial,sans-serif}}
.t{{font-size:16px;fill:#1d4e89}} .h{{font-size:20px;font-weight:bold;fill:#1f2933}} .n{{font-size:14px;fill:#555}}
.m{{font-size:16px;font-weight:bold;fill:#1f2933}}
</style>
<rect width="100%" height="100%" fill="#fff"/>
{chr(10).join(o)}
</svg>'''
open(sys.argv[1], 'w').write(svg)
