"""blender -b --factory-startup -P sheet_harpy_humanoid.py -- <folder with the 4 transparent renders>
Writes the four views on the studio background and the combined reference sheet."""
import bpy, sys, os, math
import numpy as np

SRC = sys.argv[sys.argv.index('--') + 1]
OUT = os.path.dirname(os.path.abspath(__file__))
N = 'Harpy_Humanoid'
VIEWS = ('HERO', 'FRONT', 'SIDE', 'BACK')
W, H = 2688, 1512


def load(p):
    i = bpy.data.images.load(p)
    w, h = i.size
    x = np.empty(w * h * 4, dtype=np.float32)
    i.pixels.foreach_get(x)
    return x.reshape(h, w, 4)[::-1].copy()   # top-down


def save(a, p):
    a = np.dstack([a[..., :3], np.ones(a.shape[:2])]).astype(np.float32)[::-1]
    i = bpy.data.images.new('o', a.shape[1], a.shape[0])
    i.pixels.foreach_set(np.ascontiguousarray(a).ravel())
    i.filepath_raw = p
    i.file_format = 'PNG'
    i.save()


def backdrop(w, h):
    """Neutral light-gray studio panel."""
    y, x = np.mgrid[0:h, 0:w]
    d = np.hypot((x / w - .5) * 1.1, y / h - .45)
    return np.array([.880, .880, .890]) - np.clip(d, 0, 1)[..., None] * .05


def shadow(bg, cx, cy, rx, ry, k):
    y, x = np.mgrid[0:bg.shape[0], 0:bg.shape[1]]
    d = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
    bg *= (1 - k * np.exp(-d * 1.6))[..., None]


def over(bg, im, x, y):
    x, y = int(x), int(y)
    h, w = im.shape[:2]
    X0, Y0, X1, Y1 = max(x, 0), max(y, 0), min(x + w, bg.shape[1]), min(y + h, bg.shape[0])
    c = im[Y0 - y:Y1 - y, X0 - x:X1 - x]
    bg[Y0:Y1, X0:X1] = c[..., :3] * c[..., 3:] + bg[Y0:Y1, X0:X1] * (1 - c[..., 3:])


def resize(im, s):
    h, w = im.shape[:2]
    X, Y = np.meshgrid((np.arange(int(w * s)) + .5) / s - .5, (np.arange(int(h * s)) + .5) / s - .5)
    X, Y = np.clip(X, 0, w - 1.01), np.clip(Y, 0, h - 1.01)
    x, y = X.astype(int), Y.astype(int)
    fx, fy = (X - x)[..., None], (Y - y)[..., None]
    p = im.copy()
    p[..., :3] *= p[..., 3:]
    o = (p[y, x] * (1 - fx) + p[y, x + 1] * fx) * (1 - fy) + (p[y + 1, x] * (1 - fx) + p[y + 1, x + 1] * fx) * fy
    o[..., :3] /= np.maximum(o[..., 3:], 1e-5)
    return o


ims = {v: load(os.path.join(SRC, f'{N}_{v}.png')) for v in VIEWS}
for v, im in ims.items():
    h, w = im.shape[:2]
    bg = backdrop(w, h)
    shadow(bg, w * .5, h * .975, w * .2, h * .012, .22)
    over(bg, im, 0, 0)
    save(bg, os.path.join(OUT, 'Renders', f'{N}_{v}.png'))

# ---- banner and labels, drawn by Blender on a transparent film
sc = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
cd = bpy.data.cameras.new('c')
cam = bpy.data.objects.new('c', cd)
sc.collection.objects.link(cam)
cd.type, cd.ortho_scale = 'ORTHO', W / 100
cam.location = (0, 0, 10)
sc.camera = cam
fb = r'C:\Windows\Fonts\georgiab.ttf'
fs = r'C:\Windows\Fonts\arialbd.ttf'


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


def plate(cx, cy, w, h, z, col, tip):
    w, h = w / 2, h / 2
    p = [(-w, h), (w, h), (w + tip, 0), (w, -h), (-w, -h), (-w - tip, 0)]
    me = bpy.data.meshes.new('p')
    me.from_pydata([(cx + x, cy + y, z) for x, y in p], [], [list(range(6))[::-1]])
    me.materials.append(mat(col))
    sc.collection.objects.link(bpy.data.objects.new('p', me))


def text(s, cx, cy, size, z, col, font, off=0, align='CENTER'):
    c = bpy.data.curves.new('t', 'FONT')
    c.body, c.size, c.align_x, c.align_y, c.offset = s, size, align, 'CENTER', off
    if os.path.exists(font):
        c.font = bpy.data.fonts.load(font, check_existing=True)
    c.materials.append(mat(col))
    o = bpy.data.objects.new('t', c)
    o.location = (cx, cy, z)
    sc.collection.objects.link(o)


text('HUMANOID HARPY', -13.0, 6.70, .92, .3, '2a1a4a', r'C:\Windows\Fonts\ariblk.ttf', align='LEFT')
text('Harpy_Humanoid.blend  |  Root: Harpy_Root  |  1.5 studs', -12.95, 6.02, .36, .3, '1c1a18', r'C:\Windows\Fonts\arial.ttf', align='LEFT')
CX = {'HERO': 3.58, 'FRONT': 10.14, 'SIDE': 16.72, 'BACK': 23.28}
for v, lab in zip(VIEWS, ('HERO (3/4)', 'FRONT', 'SIDE', 'BACK')):
    text(lab, CX[v] - W / 200, -6.92, .50, .3, '15121c', fs)
sc.render.engine = 'CYCLES'
sc.cycles.samples = 16
sc.view_settings.view_transform = 'Standard'
sc.render.film_transparent = True
sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = W, H, 100
sc.render.image_settings.color_mode = 'RGBA'
sc.render.filepath = os.path.join(SRC, 'labels.png')
bpy.ops.render.render(write_still=True)

sheet = np.ones((H, W, 3)) * np.array([.948, .960, .978])
PW, PT, PB = 636, 220, 1394      # panels
PPS = 435                        # pixels per stud
for v in VIEWS:
    x0 = int(CX[v] * 100 - PW / 2)
    panel = backdrop(PW, PB - PT)
    shadow(panel, PW / 2, PB - PT - 92, 160, 20, .30)
    r = resize(ims[v], PPS * 1.7 / ims[v].shape[1])
    a = r[..., 3].max(axis=0).nonzero()[0]
    over(panel, r, PW / 2 - (a[0] + a[-1]) / 2, 560 - r.shape[0] / 2)
    sheet[PT:PB, x0:x0 + PW] = panel
over(sheet, load(sc.render.filepath), 0, 0)
save(sheet, os.path.join(OUT, f'{N}_Reference_Sheet.png'))
