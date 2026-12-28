"""blender -b --factory-startup -P sheet_mythical_chimera.py -- <folder with the 4 transparent renders>
Writes the four views on the studio background and the combined reference sheet, with a soft bloom on the emerald energy."""
import bpy, sys, os
import numpy as np

SRC = sys.argv[sys.argv.index('--') + 1]
OUT = os.path.dirname(os.path.abspath(__file__))
N = 'Mythical_Chimera'
VIEWS = ('HERO', 'FRONT', 'SIDE', 'BACK')
W, H = 2688, 1512
SPAN = {'HERO': 7.1, 'FRONT': 5.7, 'SIDE': 7.6, 'BACK': 5.7}      # studs across each render


def load(p):
    i = bpy.data.images.load(p)
    w, h = i.size
    x = np.empty(w * h * 4, dtype=np.float32)
    i.pixels.foreach_get(x)
    return x.reshape(h, w, 4)[::-1].copy()


def save(a, p):
    a = np.dstack([np.clip(a[..., :3], 0, 1), np.ones(a.shape[:2])]).astype(np.float32)[::-1]
    i = bpy.data.images.new('o', a.shape[1], a.shape[0])
    i.pixels.foreach_set(np.ascontiguousarray(a).ravel())
    i.filepath_raw = p
    i.file_format = 'PNG'
    i.save()


def backdrop(w, h):
    y, x = np.mgrid[0:h, 0:w]
    d = np.hypot((x / w - .5) * 1.1, y / h - .45)
    return np.array([.925, .935, .948]) - np.clip(d, 0, 1)[..., None] * np.array([.07, .065, .055])


def over(bg, im, x, y):
    x, y = int(x), int(y)
    h, w = im.shape[:2]
    X0, Y0, X1, Y1 = max(x, 0), max(y, 0), min(x + w, bg.shape[1]), min(y + h, bg.shape[0])
    c = im[Y0 - y:Y1 - y, X0 - x:X1 - x]
    bg[Y0:Y1, X0:X1] = c[..., :3] * c[..., 3:] + bg[Y0:Y1, X0:X1] * (1 - c[..., 3:])


def resize(im, s):
    h, w = im.shape[:2]
    p = im.copy()
    p[..., :3] *= p[..., 3:]
    if s < .75:                               # average pairs first, so thin lines survive
        p = (p[0:h // 2 * 2:2, 0:w // 2 * 2:2] + p[1:h // 2 * 2:2, 0:w // 2 * 2:2] + p[0:h // 2 * 2:2, 1:w // 2 * 2:2] + p[1:h // 2 * 2:2, 1:w // 2 * 2:2]) / 4
        h, w, s = h // 2, w // 2, s * 2
    X, Y = np.meshgrid((np.arange(int(w * s)) + .5) / s - .5, (np.arange(int(h * s)) + .5) / s - .5)
    X, Y = np.clip(X, 0, w - 1.01), np.clip(Y, 0, h - 1.01)
    x, y = X.astype(int), Y.astype(int)
    fx, fy = (X - x)[..., None], (Y - y)[..., None]
    o = (p[y, x] * (1 - fx) + p[y, x + 1] * fx) * (1 - fy) + (p[y + 1, x] * (1 - fx) + p[y + 1, x + 1] * fx) * fy
    o[..., :3] /= np.maximum(o[..., 3:], 1e-5)
    return o


def faded(im):
    """the floor shadow fades out before the border"""
    h, w = im.shape[:2]
    f = np.minimum(np.minimum(np.arange(w), np.arange(w)[::-1])[None, :] / w, np.minimum(np.arange(h), np.arange(h)[::-1])[:, None] / h) / .16
    f = np.clip(f, 0, 1)
    dark = (im[..., :3].max(-1) < .02) & (im[..., 3] < .97)
    im[..., 3] = np.where(dark, im[..., 3] * f * f * (3 - 2 * f) * .6, im[..., 3])
    return im


def bloom(bg, im, x, y, px):
    """light around the energy: px = pixels per stud"""
    g = np.clip((im[..., 1] - im[..., 0] - .18) / .3, 0, 1) * np.clip((im[..., 1] - .6) / .3, 0, 1) * im[..., 3]
    h, w = g.shape
    fy, fx = np.fft.fftfreq(h)[:, None], np.fft.rfftfreq(w)[None, :]
    F = np.fft.rfft2(g)
    b = sum(k * np.fft.irfft2(F * np.exp(-2 * (np.pi * r * px) ** 2 * (fx ** 2 + fy ** 2)), (h, w)) for r, k in ((.03, .28), (.09, .30)))
    b = np.clip(b, 0, 1)[..., None]
    x, y = int(x), int(y)
    X0, Y0, X1, Y1 = max(x, 0), max(y, 0), min(x + w, bg.shape[1]), min(y + h, bg.shape[0])
    c = b[Y0 - y:Y1 - y, X0 - x:X1 - x]
    r = bg[Y0:Y1, X0:X1]
    bg[Y0:Y1, X0:X1] = r * (1 - c) + np.maximum(r, np.array([.30, 1., .68])) * c * .55 + np.array([.26, .98, .64]) * c * .45


ims = {v: faded(load(os.path.join(SRC, f'{N}_{v}.png'))) for v in VIEWS}
auras = {v: load(os.path.join(SRC, f'{N}_{v}_AURA.png')) for v in VIEWS}
os.makedirs(os.path.join(OUT, 'Renders'), exist_ok=True)
for v, im in ims.items():
    bg = backdrop(im.shape[1], im.shape[0])
    over(bg, auras[v], 0, 0)
    over(bg, im, 0, 0)
    bloom(bg, im, 0, 0, im.shape[1] / SPAN[v])
    save(bg, os.path.join(OUT, 'Renders', f'{N}_{v}.png'))

# ---- title and labels, drawn by Blender on a transparent film
sc = bpy.context.scene
for o in list(bpy.data.objects):
    bpy.data.objects.remove(o)
cd = bpy.data.cameras.new('c')
cam = bpy.data.objects.new('c', cd)
sc.collection.objects.link(cam)
cd.type, cd.ortho_scale = 'ORTHO', W / 100
cam.location = (0, 0, 10)
sc.camera = cam
BLACK = BOLD = r'C:\Windows\Fonts\arialbd.ttf'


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


def text(s, cx, cy, size, z, col, font, off=0):
    c = bpy.data.curves.new('t', 'FONT')
    c.body, c.size, c.align_x, c.align_y, c.offset = s, size, 'CENTER', 'CENTER', off
    if os.path.exists(font):
        c.font = bpy.data.fonts.load(font, check_existing=True)
    c.materials.append(mat(col))
    o = bpy.data.objects.new('t', c)
    o.location = (cx, cy, z)
    sc.collection.objects.link(o)


for i, (s, y, size) in enumerate((('MYTHICAL', 5.72, 1.2), ('CHIMERA', 4.55, 1.75))):
    for off, dy, z, c in ((.07, -.12, 0, '0c3a28'), (.07, 0, .1, '0f4a33'), (.04, 0, .2, 'd9a441'), (.0, -.03, .3, '1f9a5c'), (-.008, .02, .4, '4fd98a')):
        text(s, 0, y + dy, size, z + i * .6, c, BLACK, off)
plate(0, 6.62, 2.9, .62, 2, '0f4a33', .34)
plate(0, 6.62, 2.8, .50, 2.1, '2fae6c', .28)
text('UNCOMMON', 0, 6.62, .40, 2.2, 'f2fff6', BOLD)
text('Mythical_Chimera_Uncommon.blend | Root: Mythical_Chimera_Root | 4.8 studs', 0, 3.42, .34, 0, '2a2c33', r'C:\Windows\Fonts\arial.ttf')
CX = {'HERO': 4.75, 'FRONT': 11.2, 'SIDE': 17.95, 'BACK': 24.75}
for v, lab in zip(VIEWS, ('HERO (3/4)', 'FRONT', 'SIDE', 'BACK')):
    text(lab, CX[v] - W / 200, -6.25, .46, 0, '43101a', BOLD)
sc.render.engine = 'CYCLES'
sc.cycles.samples = 16
sc.view_settings.view_transform = 'Standard'
sc.render.film_transparent = True
sc.render.resolution_x, sc.render.resolution_y, sc.render.resolution_percentage = W, H, 100
sc.render.image_settings.file_format = 'PNG'
sc.render.image_settings.color_mode = 'RGBA'
sc.render.filepath = os.path.join(SRC, 'labels.png')
bpy.ops.render.render(write_still=True)

sheet = backdrop(W, H)
for v in ('BACK', 'SIDE', 'FRONT', 'HERO'):
    im = ims[v]
    ppu = 128         # pixels per stud
    r = resize(im, ppu * SPAN[v] / im.shape[1])
    mid = {'FRONT': .25, 'BACK': -.25}.get(v, 0) * ppu
    # MID z of the cameras is 2.35 studs above the floor line
    x, y = CX[v] * 100 - r.shape[1] / 2 + mid, 1215 - 2.35 * ppu - r.shape[0] / 2
    over(sheet, resize(auras[v], ppu * SPAN[v] / im.shape[1]), x, y)
    over(sheet, r, x, y)
    bloom(sheet, r, x, y, ppu)
over(sheet, load(sc.render.filepath), 0, 0)
save(sheet, os.path.join(OUT, f'{N}_Reference_Sheet.png'))
