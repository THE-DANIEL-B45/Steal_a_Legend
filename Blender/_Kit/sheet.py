"""blender -b --factory-startup -P sheet.py -- <folder with the 4 transparent renders> <output folder> <NAME> <file prefix> <TITLE> <title colour> <label colour>
Writes the four views on the studio background and the combined reference sheet."""
import bpy, sys, os
import numpy as np

SRC, OUT, N, PREFIX, TITLE, C1, C2 = sys.argv[sys.argv.index('--') + 1:][:7]
VIEWS = ('HERO', 'FRONT', 'SIDE', 'BACK')
W, H = 2688, 1512


def load(p):
    i = bpy.data.images.load(p)
    w, h = i.size
    x = np.empty(w * h * 4, dtype=np.float32)
    i.pixels.foreach_get(x)
    return x.reshape(h, w, 4)[::-1].copy()


def save(a, p):
    a = np.dstack([a[..., :3], np.ones(a.shape[:2])]).astype(np.float32)[::-1]
    i = bpy.data.images.new('o', a.shape[1], a.shape[0])
    i.pixels.foreach_set(np.ascontiguousarray(a).ravel())
    i.filepath_raw, i.file_format = p, 'PNG'
    i.save()


def backdrop(w, h):
    y, x = np.mgrid[0:h, 0:w]
    d = np.hypot((x / w - .5) * 1.1, y / h - .45)
    return np.array([.925, .932, .945]) - np.clip(d, 0, 1)[..., None] * .07


def shadow(bg, cx, cy, rx, ry, k):
    y, x = np.mgrid[0:bg.shape[0], 0:bg.shape[1]]
    bg *= (1 - k * np.exp(-(((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2) * 1.6))[..., None]


def over(bg, im, x, y):
    x, y = int(x), int(y)
    h, w = im.shape[:2]
    X0, Y0, X1, Y1 = max(x, 0), max(y, 0), min(x + w, bg.shape[1]), min(y + h, bg.shape[0])
    c = im[Y0 - y:Y1 - y, X0 - x:X1 - x]
    bg[Y0:Y1, X0:X1] = c[..., :3] * c[..., 3:] + bg[Y0:Y1, X0:X1] * (1 - c[..., 3:])


def resize(im, s):
    k = max(1, int(1 / s))                       # average first, so small views stay clean
    h, w = im.shape[0] // k * k, im.shape[1] // k * k
    p = im[:h, :w].copy()
    p[..., :3] *= p[..., 3:]
    p = p.reshape(h // k, k, w // k, k, 4).mean((1, 3))
    s *= k
    h, w = p.shape[:2]
    X, Y = np.meshgrid((np.arange(int(w * s)) + .5) / s - .5, (np.arange(int(h * s)) + .5) / s - .5)
    X, Y = np.clip(X, 0, w - 1.01), np.clip(Y, 0, h - 1.01)
    x, y = X.astype(int), Y.astype(int)
    fx, fy = (X - x)[..., None], (Y - y)[..., None]
    o = (p[y, x] * (1 - fx) + p[y, x + 1] * fx) * (1 - fy) + (p[y + 1, x] * (1 - fx) + p[y + 1, x + 1] * fx) * fy
    o[..., :3] /= np.maximum(o[..., 3:], 1e-5)
    return o


def box(im):
    a = im[..., 3] > .1
    r, c = np.where(a.any(1))[0], np.where(a.any(0))[0]
    return r[0], r[-1] + 1, c[0], c[-1] + 1


ims = {v: load(os.path.join(SRC, f'{N}_{v}.png')) for v in VIEWS}
for v, im in ims.items():
    h, w = im.shape[:2]
    t, b, l, r = box(im)
    bg = backdrop(w, h)
    shadow(bg, (l + r) / 2, b - (h * .05 if v == 'HERO' else 6), (r - l) * .42, h * (.045 if v == 'HERO' else .012), .24)
    over(bg, im, 0, 0)
    save(bg, os.path.join(OUT, f'{PREFIX}_{v.title()}.png'))

sc = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
cd = bpy.data.cameras.new('c')
cam = bpy.data.objects.new('c', cd)
sc.collection.objects.link(cam)
cd.type, cd.ortho_scale = 'ORTHO', W / 100
cam.location = (0, 0, 10)
sc.camera = cam


def mat(hexc):
    m = bpy.data.materials.new(hexc)
    if not m.node_tree:
        m.use_nodes = True
    nt = m.node_tree
    nt.nodes.clear()
    e = nt.nodes.new('ShaderNodeEmission')
    c = [int(hexc[i:i + 2], 16) / 255 for i in (0, 2, 4)]
    e.inputs[0].default_value = [x / 12.92 if x <= .04045 else ((x + .055) / 1.055) ** 2.4 for x in c] + [1]
    nt.links.new(e.outputs[0], nt.nodes.new('ShaderNodeOutputMaterial').inputs[0])
    return m


def text(s, cx, cy, size, col, font):
    c = bpy.data.curves.new('t', 'FONT')
    c.body, c.size, c.align_x, c.align_y = s, size, 'CENTER', 'CENTER'
    if os.path.exists(font):
        c.font = bpy.data.fonts.load(font, check_existing=True)
    c.materials.append(mat(col))
    o = bpy.data.objects.new('t', c)
    o.location = (cx, cy, .3)
    sc.collection.objects.link(o)


# layout: the hero view is larger; the other three share one scale and one ground line
crop = {}
for v in VIEWS:
    t, b, l, r = box(ims[v])
    crop[v] = ims[v][t:b, l:r]
GROUND, GAP = 1240, 46
wide = {v: crop[v].shape[1] for v in VIEWS}
s_o = min((W - 120 - 3 * GAP) / (wide['HERO'] * 1.35 + sum(wide[v] for v in VIEWS[1:])), 700 / max(crop[v].shape[0] for v in VIEWS[1:]))
s_h = min(s_o * 1.35, 960 / crop['HERO'].shape[0])
tot = wide['HERO'] * s_h + sum(wide[v] for v in VIEWS[1:]) * s_o
gap = (W - tot) / 5
x, centre = gap, {}
sheet = backdrop(W, H)
for v in VIEWS:
    im = resize(crop[v], s_h if v == 'HERO' else s_o)
    h, w = im.shape[:2]
    centre[v] = x + w / 2
    g = GROUND + (50 if v == 'HERO' else 0)
    shadow(sheet, centre[v], g - (34 if v == 'HERO' else 4), w * .42, 46 if v == 'HERO' else 13, .22)
    over(sheet, im, x, g - h)
    x += w + gap
text(TITLE, 0, 6.35, 1.0, C1, r'C:\Windows\Fonts\ariblk.ttf')
for v in VIEWS:
    text(v, (centre[v] - W / 2) / 100, -6.45, .42, C2, r'C:\Windows\Fonts\arialbd.ttf')
sc.render.engine = 'CYCLES'
sc.cycles.samples = 16
sc.view_settings.view_transform = 'Standard'
sc.render.film_transparent = True
sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = W, H, 100
sc.render.image_settings.color_mode = 'RGBA'
sc.render.filepath = os.path.join(SRC, 'labels.png')
bpy.ops.render.render(write_still=True)
over(sheet, load(sc.render.filepath), 0, 0)
save(sheet, os.path.join(OUT, f'{PREFIX}_Reference_Sheet.png'))
print('SHEET OK')
