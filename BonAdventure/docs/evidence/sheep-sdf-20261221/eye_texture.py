"""eye.png: the sheep's left eye (outer side = right half of the picture)."""
import sys
from PIL import Image, ImageDraw, ImageFilter
S = 4; N = 512 * S
def E(d, cx, cy, rx, ry, c): d.ellipse([(cx - rx) * N, (cy - ry) * N, (cx + rx) * N, (cy + ry) * N], fill=c)
im = Image.new('RGB', (N, N), (38, 24, 18)); d = ImageDraw.Draw(im)
E(d, .53, .53, .455, .445, (255, 250, 244))                # white, showing as an outer crescent
E(d, .375, .495, .43, .50, (30, 19, 15))                    # iris ring
g = im.copy(); q = ImageDraw.Draw(g); E(q, .375, .60, .34, .34, (62, 38, 26)); g = g.filter(ImageFilter.GaussianBlur(26 * S))
m = Image.new('L', (N, N), 0); E(ImageDraw.Draw(m), .375, .505, .375, .435, 255); im.paste(g, (0, 0), m.filter(ImageFilter.GaussianBlur(5 * S)))
m = Image.new('L', (N, N), 0); E(ImageDraw.Draw(m), .385, .56, .215, .235, 255); im.paste((9, 6, 6), (0, 0, N, N), m.filter(ImageFilter.GaussianBlur(6 * S)))
m = Image.new('L', (N, N), 0); E(ImageDraw.Draw(m), .33, .29, .105, .095, 255); im.paste((255, 255, 255), (0, 0, N, N), m.filter(ImageFilter.GaussianBlur(3 * S)))
im.resize((512, 512), Image.LANCZOS).save(sys.argv[1])
