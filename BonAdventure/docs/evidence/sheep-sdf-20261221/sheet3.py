"""Three labelled rows: the design, the older sheep, the new sheep. python sheet3.py olddir newdir out.png font.ttf"""
import sys, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont
here = os.path.dirname(os.path.abspath(__file__)); OLD, NEW, OUT, FONT = sys.argv[1:5]
S = 2; LAB, HEAD, ROW, W = 330, 76, 392, 1990; BG, INK = (253, 241, 231), (110, 15, 18)
X = dict(front34=198, front=542, side=950, back=1351, rear34=1760)
def font(n, w): f = ImageFont.truetype(FONT, int(n * S)); f.set_variation_by_axes([w, 100][:len(f.get_variation_axes())]) if w and hasattr(f, 'get_variation_axes') else None; return f
def F(n, w=600):
    try: return font(n, w)
    except OSError: return ImageFont.truetype(FONT, int(n * S))
out = Image.new('RGB', ((LAB + W) * S, (HEAD + ROW * 3 + 16) * S), BG); d = ImageDraw.Draw(out)
ref = Image.open(here + '/reference.png').convert('RGB').crop((14, 168, 1985, 560))
out.paste(ref.resize((ref.width * S, ref.height * S), Image.LANCZOS), ((LAB + 14) * S, HEAD * S))
for i, RD in enumerate((OLD, NEW), 1):
    for n, cx in X.items():
        a = np.asarray(Image.open(f'{RD}/{n}.png').convert('RGBA').resize((470 * S, 400 * S), Image.LANCZOS)).astype(float) / 255
        x, y = int((LAB + cx - 235) * S), int((HEAD + ROW * i - 16) * S); h, w = a.shape[:2]
        lum = a[..., :3].max(-1, keepdims=True); al = a[..., 3:]; sh = np.clip(1 - lum / .22, 0, 1) * (al < .985)
        yy, xx = np.mgrid[0:h, 0:w] / S; e = np.hypot((xx - 235) / 195, (yy - 366) / 34)[..., None]      # soft oval ground shadow, as on the design
        fall = np.clip((1 - e) / .55, 0, 1); al = al * (1 - sh) + np.clip(al * 1.7, 0, .75) * sh * fall
        col = a[..., :3] * (1 - sh) + sh * np.array([232, 176, 134]) / 255
        x1 = min(x + w, out.width); y1 = min(y + h, out.height); al, col = al[:y1 - y, :x1 - x], col[:y1 - y, :x1 - x]
        box = (x, y, x1, y1); b = np.asarray(out.crop(box)).astype(float) / 255
        out.paste(Image.fromarray(((b * (1 - al) + col * al) * 255).round().astype(np.uint8)), box[:2])
d = ImageDraw.Draw(out)
for n, t in dict(front34='Front 3/4', front='Front', side='Side', back='Back', rear34='Rear 3/4').items():
    d.text(((LAB + X[n]) * S, 42 * S), t, INK, F(27), anchor='mm')
for i, (t, u) in enumerate((('Design', 'The blueprint'), ('Opus 5.5', '30 November'), ('Opus 5.6', '21 December'))):
    y = (HEAD + ROW * i) * S
    if i: d.line([(30 * S, y), (out.width - 30 * S, y)], (240, 205, 180), 2 * S)
    d.rounded_rectangle([30 * S, y + 150 * S, 290 * S, y + 226 * S], 38 * S, fill=INK if i == 2 else (255, 220, 196))
    d.text((160 * S, y + 188 * S), t, (255, 244, 234) if i == 2 else INK, F(42), anchor='mm'); d.text((160 * S, y + 250 * S), u, INK, F(22, 500), anchor='mm')
out.save(OUT)
