# Añade numeración, lista de piezas y pasos de montaje al render de la vista explotada.
# Uso: python3 etiquetas_explotada.py render.png salida.png
import sys
from PIL import Image, ImageDraw, ImageFont
im = Image.open(sys.argv[1]).convert('RGB')
W,H = im.size
canvas = Image.new('RGB', (W, H+250), (248,248,248)); canvas.paste(im, (0,0))
d = ImageDraw.Draw(canvas)
fb = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 24)
f = ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf', 21)
blue = (29,78,137); dark=(31,41,51)
items = [
 ((250,560), (120,880), "Abrazadera del retrovisor (la que ya tienes)"),
 ((1000,330), (820,50), "Pieza impresa (interruptor_retrovisor.stl)"),
 ((1210,105), (1300,40), "2 tornillos M5, unos 6,5 mm más largos que los originales"),
 ((790,640), (760,860), "Interruptor ON-OFF-ON 13 × 8 (quita su tuerca interior)"),
 ((1160,612), (1290,720), "Tuerca del interruptor"),
 ((560,650), (520,860), "Tapón con salida de cable (interruptor_retrovisor_tapon.stl)"),
]
def badge(q, n, r=18):
    d.ellipse((q[0]-r,q[1]-r,q[0]+r,q[1]+r), fill=(255,255,255), outline=blue, width=3)
    d.text(q, str(n), fill=blue, font=fb, anchor="mm")
for i,(p,q,t) in enumerate(items,1):
    d.line([p,q], fill=blue, width=2); d.ellipse((p[0]-5,p[1]-5,p[0]+5,p[1]+5), fill=blue)
    badge(q, i, 20)
y0 = H+5
d.text((40,y0), "Piezas", fill=dark, font=fb)
for i,(p,q,t) in enumerate(items,1):
    y = y0+45+(i-1)*32
    badge((58,y), i, 14); d.text((84,y), t, fill=blue, font=f, anchor="lm")
x1 = 780
d.text((x1,y0), "Montaje", fill=dark, font=fb)
steps = ["1. Mete el interruptor (4) por detrás de la cápsula,",
         "    hasta que apoye en el panel, y aprieta la tuerca (5).",
         "2. Pasa el cable por el tapón (6) ANTES de soldar.",
         "    Suelda, pon silicona y encaja el tapón.",
         "3. Quita los tornillos de la abrazadera (1) y monta",
         "    la pieza (2) con los tornillos largos (3)."]
for k,sx in enumerate(steps):
    d.text((x1, y0+45+k*32), sx, fill=blue, font=f, anchor="lm")
canvas.save(sys.argv[2])
