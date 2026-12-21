"""Compose renders under the blueprint at the same scale. python sheet.py renderdir out.png [scale]"""
import sys, os
import numpy as np
from PIL import Image
here = os.path.dirname(os.path.abspath(__file__)); RD, OUT = sys.argv[1:3]; S = float(sys.argv[3]) if len(sys.argv) > 3 else 1
ref = Image.open(here + '/reference.png').convert('RGB')
top = ref.crop((0, 165, 2000, 565)).resize((int(2000 * S), int(400 * S)), Image.LANCZOS)
out = Image.new('RGB', (int(2000 * S), int(800 * S)), (253, 241, 231)); out.paste(top, (0, 0))
for n, cx in dict(front34=198, front=542, side=950, back=1351, rear34=1760).items():
    p = f'{RD}/{n}.png'
    if not os.path.exists(p): continue
    a = np.asarray(Image.open(p).convert('RGBA').resize((int(470 * S), int(400 * S)), Image.LANCZOS)).astype(float) / 255
    x, y = int((cx - 235) * S), int(400 * S) + int(-13 * S)
    x0 = max(x, 0); b = np.asarray(out).astype(float) / 255; h = a.shape[0]
    a = a[:, x0 - x:]; a = a[:min(h, b.shape[0] - y), :b.shape[1] - x0]
    lum = a[..., :3].max(-1, keepdims=True); al = a[..., 3:]
    sh = np.clip(1 - lum / .22, 0, 1) * (al < .985)          # shadow catcher pixels -> peach
    col = a[..., :3] * (1 - sh) + sh * np.array([236, 172, 120]) / 255; r = b[y:y + a.shape[0], x0:x0 + a.shape[1]]
    b[y:y + a.shape[0], x0:x0 + a.shape[1]] = r * (1 - al) + col * al
    out = Image.fromarray((b * 255).astype(np.uint8))
out.save(OUT)
