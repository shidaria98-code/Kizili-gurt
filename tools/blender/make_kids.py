# Kizili-gurt: реалистичные дети (мальчик и девочка) для Blender 5.x
# Запуск в консоли Blender:
#   exec(open('/Users/dariashiliaeva/Documents/Kizili-gurt/tools/blender/make_kids.py').read())
import bpy, bmesh, math, os, sys, traceback
import numpy as np
from mathutils import Vector, Matrix, Euler, Quaternion

REPO = '/Users/dariashiliaeva/Documents/Kizili-gurt'
OUT = REPO + '/project/assets/heroes'
PREV = REPO + '/tools/blender/preview'
os.makedirs(OUT, exist_ok=True); os.makedirs(PREV, exist_ok=True)
R = math.radians

# ---------------------------------------------------------------- цвета
def hexc(h):
    h = h.lstrip('#'); return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
def lin(c):
    f = lambda v: v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4
    return (f(c[0]), f(c[1]), f(c[2]), 1)

MATS = dict(skin='f0c3a0', hair='5a3a22', brow='4a2f1d', cloth='3b6fb8', trim='c8282c', under='f4ecd6',
            denim='3f5575', shoe='3b2a22', sole='e9e2d0', eye_white='f7f4ee', iris='7a6a45', pupil='15110f',
            ski='c8a15a', pole='6c7a86', metal='9aa3aa', lip='b4605a')
def mat(name):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree
    n = next((x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED'), None) or nt.nodes.new('ShaderNodeBsdfPrincipled')
    out = next((x for x in nt.nodes if x.type == 'OUTPUT_MATERIAL'), None) or nt.nodes.new('ShaderNodeOutputMaterial')
    if not out.inputs['Surface'].links: nt.links.new(n.outputs['BSDF'], out.inputs['Surface'])
    c = hexc(MATS[name]); n.inputs['Base Color'].default_value = lin(c); n.inputs['Roughness'].default_value = .9
    m.diffuse_color = (c[0], c[1], c[2], 1)
    return m

# ---------------------------------------------------------------- скелет (ребёнок ~1.40 м, ноги в -Z, лицо к -Y)
SK = {  # имя: (родитель, голова, хвост, радиус для весов)
    'root':   (None, (0, 0, 0), (0, 0, .1), .05),
    'hips':   ('root', (0, 0, .72), (0, 0, .80), .105),
    'spine':  ('hips', (0, 0, .80), (0, 0, .96), .105),
    'chest':  ('spine', (0, 0, .96), (0, 0, 1.12), .115),
    'neck':   ('chest', (0, 0, 1.10), (0, 0, 1.17), .045),
    'head':   ('neck', (0, 0, 1.17), (0, 0, 1.42), .12),
}
for s, x in (('L', 1), ('R', -1)):
    SK['upper_arm.' + s] = ('chest', (x * .115, 0, 1.08), (x * .14, 0, .85), .038)
    SK['forearm.' + s] = ('upper_arm.' + s, (x * .14, 0, .85), (x * .15, 0, .66), .03)
    SK['hand.' + s] = ('forearm.' + s, (x * .15, 0, .66), (x * .152, -.004, .565), .034)
    SK['thigh.' + s] = ('hips', (x * .07, 0, .72), (x * .075, 0, .38), .058)
    SK['shin.' + s] = ('thigh.' + s, (x * .075, 0, .38), (x * .07, 0, .085), .042)
    SK['foot.' + s] = ('shin.' + s, (x * .07, 0, .085), (x * .07, -.11, .035), .04)

HS = 1.2
HC = Vector((0, 0, 1.285))          # центр головы
HR = (.085 * HS, .094 * HS, .094 * HS)

def make_armature():
    d = bpy.data.armatures.new('Armature'); a = bpy.data.objects.new('Armature', d)
    bpy.context.collection.objects.link(a)
    bpy.context.view_layer.objects.active = a; a.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    E = d.edit_bones
    for n, (p, h, t, r) in SK.items():
        b = E.new(n); b.head = h; b.tail = t
    # веки: кости в глазах
    for s, x in (('L', 1), ('R', -1)):
        b = E.new('lid.' + s); c = EYE[s]; b.head = c; b.tail = c + Vector((0, 0, .014))
    for n, (p, h, t, r) in SK.items():
        if p: E[n].parent = E[p]
    for s in 'LR': E['lid.' + s].parent = E['head']
    bpy.ops.object.mode_set(mode='OBJECT')
    return a

# ---------------------------------------------------------------- вес по близости к костям
SEG = {}
def seg_tables():
    for n, (p, h, t, r) in SK.items():
        SEG[n] = (np.array(h, dtype=float), np.array(t, dtype=float), r)
seg_tables()
BONE_ORDER = list(SK.keys())

def weights_for(P, skirt=None):
    """P: Nx3 numpy. Возвращает N x B матрицу весов."""
    N = len(P); B = len(BONE_ORDER)
    W = np.zeros((N, B))
    for bi, n in enumerate(BONE_ORDER):
        if n == 'root': continue
        h, t, r = SEG[n]
        ab = t - h; L2 = float(ab @ ab)
        u = np.clip(((P - h) @ ab) / L2, 0, 1)
        d = np.linalg.norm(P - (h + np.outer(u, ab)), axis=1)
        W[:, bi] = np.exp(-(np.maximum(0, d - r) / (.5 * r + .008)) ** 2)
    # руки не должны тянуть туловище: у корпуса (|x| мал) обнуляем руки
    ix = {n: i for i, n in enumerate(BONE_ORDER)}
    inner = np.abs(P[:, 0]) < .095
    for s in 'LR':
        for n in ('upper_arm.', 'forearm.', 'hand.'):
            W[inner & (P[:, 2] > .86), ix[n + s]] *= .05
    # шея/голова — не тянуть выше подбородка вниз и наоборот
    W[P[:, 2] > 1.175, ix['chest']] *= .0
    W[P[:, 2] > 1.175, ix['spine']] *= .0
    W[P[:, 2] > 1.175, ix['hips']] *= .0
    if skirt:
        zw, zh = skirt  # талия, подол
        k = np.clip((zw - P[:, 2]) / (zw - zh), 0, 1) * .62
        sx = np.clip(P[:, 0] / .05, -1, 1)
        for s, sgn in (('L', 1), ('R', -1)):
            share = k * np.clip(.5 + .5 * sgn * sx, 0, 1)
            W[:, ix['thigh.' + s]] = np.where(P[:, 2] < zw, share * 2.2, W[:, ix['thigh.' + s]])
        below = P[:, 2] < zw
        W[below, ix['hips']] = 1.0 - (k * 1.0)[below]
        for s in 'LR':
            W[below, ix['shin.' + s]] = 0.; W[below, ix['foot.' + s]] = 0.
        for n in BONE_ORDER:
            if n not in ('hips', 'thigh.L', 'thigh.R'): W[below, ix[n]] = 0. if n not in ('spine', 'chest') else W[below, ix[n]] * .3
    s = W.sum(axis=1, keepdims=True); s[s < 1e-6] = 1
    W = W / s
    # оставить 4 сильнейших
    if B > 4:
        idx = np.argsort(W, axis=1)[:, :-4]
        np.put_along_axis(W, idx, 0, axis=1)
        s = W.sum(axis=1, keepdims=True); s[s < 1e-6] = 1; W = W / s
    return W

parts = []      # все объекты модели
def register(me, name, mt, skirt=None, rigid=None, colors=None, lid=None):
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob)
    for p in me.polygons: p.use_smooth = True
    if mt: me.materials.append(mat(mt))
    P = np.array([v.co[:] for v in me.vertices]).reshape(-1, 3)
    for n in BONE_ORDER: ob.vertex_groups.new(name=n)
    for s in 'LR': ob.vertex_groups.new(name='lid.' + s)
    if rigid:
        g = ob.vertex_groups[rigid]; g.add(list(range(len(P))), 1.0, 'REPLACE')
    elif lid:
        g = ob.vertex_groups['lid.' + lid]; g.add(list(range(len(P))), 1.0, 'REPLACE')
    else:
        W = weights_for(P, skirt)
        for bi, n in enumerate(BONE_ORDER):
            col = W[:, bi]; nz = np.nonzero(col > .01)[0]
            g = ob.vertex_groups[n]
            for i in nz: g.add([int(i)], float(col[i]), 'REPLACE')
    if colors is not None:
        ca = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT')
        for i, c in enumerate(colors): ca.data[i].color = (c[0], c[1], c[2], 1)
    ob.name = name
    parts.append(ob)
    return ob

# ---------------------------------------------------------------- генераторы форм
def skin_mesh(name, verts, edges, subdiv=2):
    """verts: [(x,y,z, rx, ry)], первая — корень."""
    bm = bmesh.new()
    lay = bm.verts.layers.skin.verify()
    vs = []
    for i, v in enumerate(verts):
        bv = bm.verts.new(v[:3]); bv[lay].radius = (v[3], v[4]); vs.append(bv)
        if i == 0: bv[lay].use_root = True
    for a, b in edges: bm.edges.new((vs[a], vs[b]))
    me = bpy.data.meshes.new(name + '_s'); bm.to_mesh(me); bm.free()
    ob = bpy.data.objects.new(name + '_tmp', me); bpy.context.collection.objects.link(ob)
    md = ob.modifiers.new('Skin', 'SKIN'); md.branch_smoothing = .6; md.use_smooth_shade = True
    sd = ob.modifiers.new('Sub', 'SUBSURF'); sd.levels = subdiv; sd.render_levels = subdiv
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    out = bpy.data.meshes.new_from_object(ob.evaluated_get(dg))
    bpy.data.objects.remove(ob, do_unlink=True); bpy.data.meshes.remove(me)
    out.name = name
    return out

def cut_faces(me, pred, thickness=0.0):
    bm = bmesh.new(); bm.from_mesh(me)
    kill = [f for f in bm.faces if pred(f.calc_center_median())]
    if kill: bmesh.ops.delete(bm, geom=kill, context='FACES')
    bm.verts.ensure_lookup_table()
    loose = [v for v in bm.verts if not v.link_faces]
    if loose: bmesh.ops.delete(bm, geom=loose, context='VERTS')
    if thickness:
        bmesh.ops.solidify(bm, geom=list(bm.faces), thickness=thickness)
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    return me

def lathe(name, prof, seg=48, a0=0., a1=2 * math.pi, fold=0., folds=9, center=(0, 0), close_top=False):
    """prof: [(z, rx, ry)] — кольца сверху вниз. Часть окружности a0..a1."""
    bm = bmesh.new(); rings = []
    full = abs((a1 - a0) - 2 * math.pi) < 1e-6
    n = seg if full else seg + 1
    for (z, rx, ry) in prof:
        ring = []
        for i in range(n):
            a = a0 + (a1 - a0) * i / seg
            k = 1 + fold * math.sin(folds * a) * ((prof[0][0] - z) / max(1e-6, prof[0][0] - prof[-1][0]))
            ring.append(bm.verts.new((center[0] + math.sin(a) * rx * k, center[1] + math.cos(a) * ry * k, z)))
        rings.append(ring)
    for j in range(len(rings) - 1):
        for i in range(n if full else n - 1):
            try: bm.faces.new((rings[j][i], rings[j][(i + 1) % n], rings[j + 1][(i + 1) % n], rings[j + 1][i]))
            except ValueError: pass
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    return me

def ellipsoid_mesh(name, c, s, rot=None, seg=20, rings=12):
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=1.0)
    Rm = rot.to_matrix().to_4x4() if rot else Matrix.Identity(4)
    M = Matrix.Translation(Vector(c)) @ Rm @ Matrix.Diagonal((s[0], s[1], s[2], 1))
    bmesh.ops.transform(bm, matrix=M, verts=bm.verts)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); return me

def merge_meshes(name, mesh_list):
    bm = bmesh.new()
    for m in mesh_list: bm.from_mesh(m)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for m in mesh_list: bpy.data.meshes.remove(m)
    return me

def tube(name, pts, radii, seg=14):
    """гибкая трубка по ломаной (косы, трость, лыжные палки)."""
    bm = bmesh.new(); rings = []
    pts = [Vector(p) for p in pts]
    for i, p in enumerate(pts):
        tdir = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        up = Vector((0, 1, 0)) if abs(tdir.y) < .9 else Vector((1, 0, 0))
        a = tdir.cross(up).normalized(); b = tdir.cross(a).normalized()
        ring = [bm.verts.new(p + (a * math.cos(2 * math.pi * k / seg) + b * math.sin(2 * math.pi * k / seg)) * radii[i]) for k in range(seg)]
        rings.append(ring)
    for j in range(len(rings) - 1):
        for k in range(seg):
            bm.faces.new((rings[j][k], rings[j][(k + 1) % seg], rings[j + 1][(k + 1) % seg], rings[j + 1][k]))
    bmesh.ops.contextual_create(bm, geom=rings[0]); bmesh.ops.contextual_create(bm, geom=rings[-1])
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free(); return me

# ---------------------------------------------------------------- тело (кожа-модификатор)
def body_mesh(girl):
    V = []; E = []
    def add(x, y, z, rx, ry, parent=None):
        V.append((x, y, z, rx, ry))
        i = len(V) - 1
        if parent is not None: E.append((parent, i))
        return i
    k = 1.0 if girl else 1.03
    pel = add(0, 0, .74, .108 * k, .084)
    wai = add(0, 0, .86, .094 * k, .072, pel)
    che = add(0, 0, .99, .116 * k, .082, wai)
    nbs = add(0, 0, 1.095, .088 * k, .064, che)
    nek = add(0, .003, 1.14, .051, .05, nbs)
    nt2 = add(0, .006, 1.20, .05, .049, nek)
    for s, x in (('L', 1), ('R', -1)):
        sh = add(x * .118, 0, 1.075, .043, .045, nbs)
        el = add(x * .14, .004, .85, .031, .032, sh)
        wr = add(x * .15, -.002, .665, .023, .02, el)
        pm = add(x * .152, -.006, .625, .031, .0135, wr)     # ладонь
        for j, fx in enumerate((-.0105, -.0035, .0035, .0105)):   # 4 пальца
            fl = (.9, 1.0, .95, .8)[j]
            kn = add(x * (.152 + fx * 1.0), -.008, .60, .0085, .0085, pm)
            md = add(x * (.152 + fx * 1.15), -.016, .600 - .027 * fl, .0078, .0078, kn)
            tp = add(x * (.152 + fx * 1.2), -.026, .600 - .047 * fl, .0068, .0068, md)
        th = add(x * (.152 - .026), -.012, .63, .010, .010, wr)           # большой палец
        t2 = add(x * (.152 - .034), -.027, .603, .0092, .0092, th)
        t3 = add(x * (.152 - .036), -.036, .587, .0078, .0078, t2)
        hp = add(x * .07, 0, .735, .074, .076, pel)
        kn_ = add(x * .075, -.004, .385, .054, .054, hp)
        cf = add(x * .073, .006, .24, .05, .052, kn_)
        an = add(x * .071, 0, .098, .034, .034, cf)
        hl = add(x * .071, .02, .05, .029, .03, an)
        bl = add(x * .071, -.06, .038, .035, .022, hl)
        ts = add(x * .071, -.108, .03, .03, .017, bl)
    return skin_mesh('Body', V, E, 2)

# ---------------------------------------------------------------- голова с чертами лица
def gs(ux, uz, cx, cz, sx, sz, amp):
    return amp * math.exp(-((ux - cx) / sx) ** 2 - ((uz - cz) / sz) ** 2)

def face_disp(ux, uy, uz):
    """смещение вдоль нормали (м) для точки на единичной сфере (только передняя полусфера uy<0)."""
    if uy > -.1: return 0.
    f = min(1., (-uy - .1) / .5)
    d = 0.
    d += gs(ux, uz, 0, .02, .12, .24, .006)                    # переносица
    d += gs(ux, uz, 0, -.19, .11, .08, .014)                   # кончик носа
    for s in (-1, 1):
        d += gs(ux, uz, s * .2, -.25, .07, .055, .005)        # крылья носа
        d += gs(ux, uz, s * .11, -.31, .04, .03, -.003)     # ноздри
        d += gs(ux, uz, s * .43, .12, .19, .15, -.0065)        # глазницы
        d += gs(ux, uz, s * .42, .31, .24, .065, .0038)        # надбровья
        d += gs(ux, uz, s * .52, -.30, .22, .19, .0075)        # щёки
        d += gs(ux, uz, s * .24, -.50, .055, .05, -.0022)      # уголки рта
        d += gs(ux, uz, s * .12, -.41, .07, .05, .0012)
    d += gs(ux, uz, 0, -.465, .2, .042, .0052)                 # верхняя губа
    d += gs(ux, uz, 0, -.55, .19, .05, .003)                  # нижняя губа
    d += gs(ux, uz, 0, -.505, .3, .012, -.0042)                # линия рта
    d += gs(ux, uz, 0, -.64, .15, .04, -.002)                 # ямка под губой
    d += gs(ux, uz, 0, -.84, .24, .11, .003)                   # подбородок
    d += gs(ux, uz, 0, -.37, .06, .03, -.0015)                 # желобок
    return d * f * HS

HEAD_U = []
def head_mesh():
    seg, rings = 168, 112
    HEAD_U.clear()
    bm = bmesh.new(); bm.loops.layers.uv.new('UVMap'); bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=1.0, calc_uvs=True)
    cols = []
    for v in bm.verts:
        ux, uy, uz = v.co.x, v.co.y, v.co.z
        HEAD_U.append((ux, uy, uz))
        # уменьшаем челюсть, делаем лицо плоскостнее
        t = max(0., -uz)
        wx = 1 - .09 * t ** 1.5
        wy = 1 - .05 * t
        front = max(0., -uy)
        fl = 1 - .09 * front * math.exp(-(ux / .75) ** 2) * (1 if uz > -.9 else .3)
        x = HR[0] * ux * wx; y = HR[1] * uy * wy * (fl if uy < 0 else 1.); z = HR[2] * uz * (.92 if uz < 0 else 1.)
        # нормаль эллипсоида
        n = Vector((ux / HR[0], uy / HR[1], uz / HR[2])).normalized()
        dsp = face_disp(ux, uy, uz)
        # затылок чуть выступает, макушка скруглена
        v.co = Vector((x, y, z)) + n * dsp + HC
        # цвет вершины
        base = np.array(hexc(MATS['skin']))
        bl = 0.; lipw = 0.; shade = 0.
        if uy < -.15:
            for s in (-1, 1):
                bl += gs(ux, uz, s * .53, -.26, .22, .17, .55)
                shade += gs(ux, uz, s * .42, .13, .2, .13, .22)
            bl += gs(ux, uz, 0, -.19, .1, .07, .32)
            def ell(cx, cz, wx_, hz_):
                d = math.sqrt(((ux - cx) / wx_) ** 2 + ((uz - cz) / hz_) ** 2)
                return min(1., max(0., (1.0 - d) / .35))
            lipw = max(ell(0, -.478, .2, .03), ell(0, -.54, .165, .036))
        c = base * (1 - shade * .55) + np.array((.92, .36, .32)) * bl * .5
        c = c * (1 - lipw * .8) + np.array(hexc(MATS['lip'])) * lipw * .8
        if uy < -.15:
            # линия рта, ноздри, складка у век, подглазья: мягкие тёмные акценты
            ml = gs(ux, uz, 0, -.505, .3, .011, 1.) * (1 - max(0., min(1., (abs(ux) - .3) / .08)))
            nos = sum(gs(ux, uz, s * .11, -.31, .035, .026, 1.) for s in (-1, 1))
            crease = sum(gs(ux, uz, s * .42, .20, .2, .028, 1.) for s in (-1, 1))
            under = sum(gs(ux, uz, s * .42, -.02, .17, .05, 1.) for s in (-1, 1))
            dark = np.array((.42, .16, .15))
            c = c * (1 - min(1., ml * .75 + nos * .6)) + dark * min(1., ml * .75 + nos * .6)
            c = c * (1 - crease * .18) + np.array((.6, .3, .28)) * crease * .18
            c = c * (1 - under * .1) + np.array((.7, .5, .6)) * under * .1
        cols.append(tuple(np.clip(c, 0, 1)))
    me = bpy.data.meshes.new('Head'); bm.to_mesh(me); bm.free()
    # порядок вершин сохраняется
    return me, cols


def gauss(ux, uz, cx, cz, sx, sz):
    return math.exp(-((ux - cx) / sx) ** 2 - ((uz - cz) / sz) ** 2)

def add_expression(ob):
    """формы лица: smile, sad, open (рот), для бровей up, frown"""
    me = ob.data
    base = [v.co.copy() for v in me.vertices]
    ob.shape_key_add(name='Basis', from_mix=False)
    def make(name, fn):
        sk = ob.shape_key_add(name=name, from_mix=False)
        for i, (ux, uy, uz) in enumerate(HEAD_U):
            if uy > -.15: continue
            d = fn(ux, uy, uz)
            if d is not None: sk.data[i].co = base[i] + Vector(d)
    def smile(ux, uy, uz):
        sgn = 1 if ux > 0 else -1
        g = gauss(abs(ux), uz, .2, -.51, .13, .075)
        c = gauss(abs(ux), uz, .42, -.32, .2, .14)
        return (sgn * .0045 * HS * g, -.002 * HS * g, (.011 * g + .005 * c) * HS)
    def sad(ux, uy, uz):
        g = gauss(abs(ux), uz, .2, -.52, .12, .07)
        return (0, 0, -.008 * HS * g)
    def opn(ux, uy, uz):
        g = gauss(ux, uz, 0, -.57, .22, .12) * (1 if uz < -.5 else .45)
        up = gauss(ux, uz, 0, -.465, .16, .04)
        return (0, 0, (-.017 * g + .002 * up) * HS)
    make('smile', smile); make('sad', sad); make('open', opn)
    return ob

def add_brow_keys(ob):
    me = ob.data
    base = [v.co.copy() for v in me.vertices]
    xs = [abs(v.x) for v in base]; x0, x1 = min(xs), max(xs)
    ob.shape_key_add(name='Basis', from_mix=False)
    up = ob.shape_key_add(name='up', from_mix=False)
    fr = ob.shape_key_add(name='frown', from_mix=False)
    for i, b in enumerate(base):
        t = (abs(b.x) - x0) / max(1e-6, x1 - x0)          # 0 — у переносицы, 1 — у виска
        up.data[i].co = b + Vector((0, 0, .009 * HS))
        fr.data[i].co = b + Vector((0, 0, (-.007 * (1 - t) + .003 * t) * HS))
    up.value = 0.; fr.value = 0.

def surface_point(ux, uz, disp=True):
    """точка поверхности головы на передней стороне по (ux,uz) единичной сферы."""
    uy = -math.sqrt(max(0., 1 - ux * ux - uz * uz))
    t = max(0., -uz); wx = 1 - .09 * t ** 1.5; wy = 1 - .05 * t
    front = max(0., -uy); fl = 1 - .09 * front * math.exp(-(ux / .75) ** 2)
    p = Vector((HR[0] * ux * wx, HR[1] * uy * wy * fl, HR[2] * uz * (.92 if uz < 0 else 1.)))
    n = Vector((ux / HR[0], uy / HR[1], uz / HR[2])).normalized()
    return p + n * (face_disp(ux, uy, uz) if disp else 0.) + HC, n

EYE = {}
for _s, _x in (('L', 1), ('R', -1)):
    _p, _n = surface_point(_x * .43, .11)
    EYE[_s] = _p - _n * .0042

# ---------------------------------------------------------------- лицо текстурой
TEX_W, TEX_H = 4096, 2048

def raster_unit_coords(me):
    """для каждого текселя UV находим точку единичной сферы (ux,uy,uz) по сетке головы."""
    uvl = me.uv_layers.active.data
    U = np.zeros((TEX_H, TEX_W, 3), np.float32); M = np.zeros((TEX_H, TEX_W), bool)
    HU = np.array(HEAD_U, np.float32)
    for poly in me.polygons:
        idx = list(poly.loop_indices); vs = [me.loops[i].vertex_index for i in idx]
        uv = np.array([(uvl[i].uv[0] * TEX_W, (1 - uvl[i].uv[1]) * TEX_H) for i in idx], np.float32)
        for tri in ((0, 1, 2), (0, 2, 3)) if len(idx) == 4 else ((0, 1, 2),):
            p = uv[list(tri)]; q = HU[[vs[t] for t in tri]]
            x0 = int(max(0, math.floor(p[:, 0].min()) - 1)); x1 = int(min(TEX_W - 1, math.ceil(p[:, 0].max()) + 1))
            y0 = int(max(0, math.floor(p[:, 1].min()) - 1)); y1 = int(min(TEX_H - 1, math.ceil(p[:, 1].max()) + 1))
            if x1 < x0 or y1 < y0: continue
            gx, gy = np.meshgrid(np.arange(x0, x1 + 1) + .5, np.arange(y0, y1 + 1) + .5)
            d = (p[1, 1] - p[2, 1]) * (p[0, 0] - p[2, 0]) + (p[2, 0] - p[1, 0]) * (p[0, 1] - p[2, 1])
            if abs(d) < 1e-9: continue
            l1 = ((p[1, 1] - p[2, 1]) * (gx - p[2, 0]) + (p[2, 0] - p[1, 0]) * (gy - p[2, 1])) / d
            l2 = ((p[2, 1] - p[0, 1]) * (gx - p[2, 0]) + (p[0, 0] - p[2, 0]) * (gy - p[2, 1])) / d
            l3 = 1 - l1 - l2
            m = (l1 >= -.02) & (l2 >= -.02) & (l3 >= -.02)
            val = l1[..., None] * q[0] + l2[..., None] * q[1] + l3[..., None] * q[2]
            sub = U[y0:y1 + 1, x0:x1 + 1]; msub = M[y0:y1 + 1, x0:x1 + 1]
            sub[m] = val[m]; msub[m] = True
    for _ in range(8):                       # заливаем щели на швах
        for sh, ax in ((1, 0), (-1, 0), (1, 1), (-1, 1)):
            Ur = np.roll(U, sh, ax); Mr = np.roll(M, sh, ax)
            fill = (~M) & Mr
            U[fill] = Ur[fill]; M |= fill
    return U

def paint_face(U):
    ux, uy, uz = U[..., 0], U[..., 1], U[..., 2]
    def G(cx, cz, sx, sz, amp=1.): return amp * np.exp(-((ux - cx) / sx) ** 2 - ((uz - cz) / sz) ** 2)
    def ell(cx, cz, wx_, hz_, soft=.3):
        d = np.sqrt(((ux - cx) / wx_) ** 2 + ((uz - cz) / hz_) ** 2)
        return np.clip((1 - d) / soft, 0, 1)
    front = np.clip((-uy - .1) / .3, 0, 1)
    base = np.array(hexc(MATS['skin']), np.float32)
    c = np.broadcast_to(base, ux.shape + (3,)).copy()
    def mix(col, w):
        nonlocal c
        w = np.clip(w, 0, 1)[..., None]; c = c * (1 - w) + np.array(col, np.float32) * w
    # лёгкая тень в глазницах и под бровями
    for s in (-1, 1):
        mix((.62, .36, .30), G(s * .42, .16, .2, .13, .30) * front)
        mix((.66, .40, .36), G(s * .43, -.03, .17, .045, .22) * front)          # подглазья
        mix((.64, .30, .28), G(s * .42, .205, .21, .026, .30) * front)           # складка века
        mix((.93, .38, .34), G(s * .55, -.26, .2, .16, .50) * front)             # румянец
        mix((.45, .17, .15), G(s * .11, -.31, .032, .022, .9) * front)           # ноздри
    mix((.93, .42, .38), G(0, -.19, .1, .07, .30) * front)                       # кончик носа
    mix((.52, .24, .22), G(0, -.255, .09, .03, .35) * front)                     # тень под носом
    # губы
    up = ell(0, -.478, .17, .024, .45); lo = ell(0, -.54, .14, .031, .45)
    lip = np.array(hexc(MATS['lip']), np.float32)
    mix(tuple(lip * 1.05), np.maximum(up, lo) * .62 * front)
    mix((.98, .74, .70), G(0, -.56, .07, .012, .55) * front)                      # блик на нижней губе
    # линия рта: тёмная, с лёгким изгибом уголков вверх
    ml_z = -.508 + .028 * (ux / .26) ** 2
    ml = np.exp(-((uz - ml_z) / .008) ** 2) * np.clip(1 - (np.abs(ux) - .2) / .08, 0, 1)
    mix((.40, .14, .14), ml * .85 * front)
    for s in (-1, 1): mix((.55, .25, .23), G(s * .24, -.5, .03, .02, .6) * front)  # уголки рта
    mix((.70, .46, .42), G(0, -.395, .045, .03, .30) * front)                   # желобок над губой
    # едва заметные веснушки
    rng = np.random.default_rng(3)
    fr = (rng.random(ux.shape) > .997).astype(np.float32)
    fr = fr * G(0, -.2, .45, .15, 1.) * front
    mix((.72, .48, .36), fr * .35)
    return np.clip(c, 0, 1)

def make_face_material(me):
    U = raster_unit_coords(me)
    img_arr = paint_face(U)
    rgba = np.ones((TEX_H, TEX_W, 4), np.float32); rgba[..., :3] = img_arr
    rgba = rgba[::-1].copy()                      # у Blender строка 0 — снизу
    path = '%s/face_%s.jpg' % (PREV, FACE_TAG[0])
    img = bpy.data.images.new('face_' + FACE_TAG[0], TEX_W, TEX_H, alpha=False)
    img.colorspace_settings.name = 'sRGB'
    img.pixels.foreach_set(rgba.ravel())
    img.filepath_raw = path; img.file_format = 'JPEG'
    sc_ = bpy.context.scene; sc_.render.image_settings.quality = 92
    img.save()
    m = bpy.data.materials.new('face'); m.use_nodes = True
    nt = m.node_tree
    bsdf = next(x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED')
    tx = nt.nodes.new('ShaderNodeTexImage'); tx.image = img
    nt.links.new(tx.outputs['Color'], bsdf.inputs['Base Color'])
    bsdf.inputs['Roughness'].default_value = .8
    m.diffuse_color = (*hexc(MATS['skin']), 1)
    return m

FACE_TAG = ['girl']

def eyes_parts():
    for s, x in (('L', 1), ('R', -1)):
        c = EYE[s]; r = .0136
        me = ellipsoid_mesh('ew', c, (r, r, r), None, 24, 16); register(me, 'EyeW_' + s, 'eye_white', rigid='head')
        me = ellipsoid_mesh('ir', c + Vector((0, -r * .93, 0)), (r * .62, r * .18, r * .62), None, 20, 10); register(me, 'Iris_' + s, 'iris', rigid='head')
        me = ellipsoid_mesh('pu', c + Vector((0, -r * 1.03, 0)), (r * .26, r * .1, r * .26), None, 16, 8); register(me, 'Pupil_' + s, 'pupil', rigid='head')
        me = ellipsoid_mesh('hl', c + Vector((x * -r * .22, -r * 1.08, r * .22)), (r * .09, r * .05, r * .09), None, 8, 6); register(me, 'Glint_' + s, 'eye_white', rigid='head')
        # верхнее веко (двигается костью lid) и нижнее (неподвижно)
        up = ellipsoid_mesh('lu', c, (r * 1.11, r * 1.11, r * 1.11), None, 24, 16)
        up = cut_faces(up, lambda p: not (p.z - c.z > r * .35 and p.y - c.y < r * .3))
        register(up, 'LidU_' + s, 'skin', lid=s, colors=[hexc(MATS['skin'])] * len(up.vertices))
        lo = ellipsoid_mesh('ll', c, (r * 1.08, r * 1.08, r * 1.08), None, 24, 16)
        lo = cut_faces(lo, lambda p: not (p.z - c.z < -r * .55 and p.y - c.y < r * .3))
        register(lo, 'LidL_' + s, 'skin', rigid='head', colors=[hexc(MATS['skin'])] * len(lo.vertices))
        # бровь
        pts = []; rads = []
        for k in range(9):
            t = k / 8.
            ux = x * (.2 + .46 * t); uz = .352 + .05 * math.sin(math.pi * min(1., t * 1.15)) - .018 * t * t
            p, n = surface_point(ux, uz, False); pts.append(p + n * .0042); rads.append(.0027 * (1 - .6 * t) + .0006)
        br = tube('br', pts, rads, 8)
        register(br, 'Brow_' + s, 'brow', rigid='head')
        # ресницы: тонкая дуга
        lash = ellipsoid_mesh('la', c + Vector((0, -r * .5, r * .78)), (r * 1.0, r * .35, r * .09), Euler((R(-18), 0, 0)), 16, 6)
        register(lash, 'Lash_' + s, 'pupil', lid=s)

def ears_nose_parts():
    for s, x in (('L', 1), ('R', -1)):
        me = ellipsoid_mesh('ear', (x * (HR[0] * .985), HR[1] * .06 + HC.y, HC.z - .008), (.0075, .021, .031), Euler((0, R(-14) * x, R(-6) * x)), 20, 12)
        register(me, 'Ear_' + s, 'skin', rigid='head', colors=[hexc(MATS['skin'])] * len(me.vertices))

# ---------------------------------------------------------------- волосы, шапки
def hair_cap(name, girl, hl_front=.05, hl_side=-.01, hl_back=-.075, grow=.011, flare=0., clumps=.0035, part=0.):
    """оболочка вокруг головы выше линии роста (размеры заданы для головы без HS).
    Нижняя кромка: вершины ниже линии роста сдвигаются на неё, поэтому линия волос гладкая."""
    def lim_of(ux, uy):
        fr = hl_front + .01 * abs(ux) - part * .02 * ux
        if uy < 0:
            wf = min(1., (-uy / .7)) ** 1.4
            return HC.z + (hl_side + (fr - hl_side) * wf) * HS
        wb = min(1., uy / .7)
        return HC.z + (hl_side + (hl_back - hl_side) * wb) * HS
    def lowf(ux, uy, uz):
        return HC.z + HR[2] * uz - lim_of(ux, uy)
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=176, v_segments=112, radius=1.0)
    below = []
    for v in bm.verts:
        ux, uy, uz = v.co.x, v.co.y, v.co.z
        if lowf(ux, uy, uz) < 0 and uz < .98:
            ph = math.atan2(uy, ux); lo, hi = uz, 1.0
            for _ in range(24):
                mid = (lo + hi) / 2; rr = math.sqrt(max(0., 1 - mid * mid))
                if lowf(rr * math.cos(ph), rr * math.sin(ph), mid) < 0: lo = mid
                else: hi = mid
            rr = math.sqrt(max(0., 1 - hi * hi))
            below.append((v.index, (rr * math.cos(ph), rr * math.sin(ph), hi), True))
    snapped = {i for i, _, _ in below}
    # грани, у которых все вершины были ниже линии, убираем; остальные вершины подтягиваем к линии
    kill = [f for f in bm.faces if all(v.index in snapped for v in f.verts)]
    bm.verts.ensure_lookup_table()
    for i, p, _ in below:
        bm.verts[i].co = Vector(p)
    bmesh.ops.delete(bm, geom=kill, context='FACES')
    loose = [v for v in bm.verts if not v.link_faces]
    if loose: bmesh.ops.delete(bm, geom=loose, context='VERTS')
    for v in bm.verts:
        ux, uy, uz = v.co.x, v.co.y, v.co.z
        z = HC.z + HR[2] * uz
        k = 1 + grow * HS / HR[2] + clumps * HS / HR[2] * math.sin(ux * 13 + uy * 7) * math.cos(uz * 11)
        t = max(0., (HC.z - z) / (.1 * HS)) if flare else 0.
        k = k * (1 + flare * t)
        v.co = Vector((HR[0] * ux * k, HR[1] * uy * k + .004, HR[2] * uz * k)) + HC
    bmesh.ops.solidify(bm, geom=list(bm.faces), thickness=.004 * HS)
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    return me

def sc(m):
    for v in m.vertices: v.co = HC + (v.co - HC) * HS
    return m

def hair_locks(n, hl_front, hl_side, hl_back, flare=0., seed=1, rad=.0088, ph_min=.04, ph_max=.75, part=0., grow=.011):
    """пряди: трубки вдоль меридианов от макушки до линии роста волос, поверх оболочки."""
    rnd = np.random.RandomState(seed)
    cz = HC.z
    def lim_of(ux, uy):
        fr = hl_front + .01 * abs(ux) - part * .02 * ux
        if uy < 0:
            wf = min(1., (-uy / .7)) ** 1.4
            return cz + (hl_side + (fr - hl_side) * wf) * HS
        wb = min(1., uy / .7)
        return cz + (hl_side + (hl_back - hl_side) * wb) * HS
    out = []
    for i in range(n):
        th = rnd.uniform(0, 2 * math.pi); ph0 = rnd.uniform(ph_min, ph_max)
        ph_end = ph0
        for k in range(1, 120):
            ph = ph0 + k * .02
            if ph > 2.7: break
            ux = math.sin(ph) * math.sin(th); uy = math.sin(ph) * math.cos(th)
            if cz + HR[2] * math.cos(ph) < lim_of(ux, uy) + .004 * HS: break
            ph_end = ph
        if ph_end - ph0 < .15: continue
        pts = []; rads = []
        sw = rnd.uniform(-.14, .14); ph_off = rnd.uniform(0, 6.28)
        for j in range(8):
            t = j / 7.
            ph = ph0 + (ph_end - ph0) * t
            thj = th + sw * math.sin(t * 3.14159 * 1.5 + ph_off)
            ux = math.sin(ph) * math.sin(thj); uy = math.sin(ph) * math.cos(thj); uz = math.cos(ph)
            rr = 1.0 + grow * HS / HR[2] + .004 + .035 * math.sin(math.pi * min(1., t * 1.05)) * .6
            z = cz + HR[2] * uz
            if flare: rr *= 1 + flare * max(0., (cz - z) / (.1 * HS))
            pts.append(Vector((HR[0] * ux * rr, HR[1] * uy * rr + .004, HR[2] * uz * rr)) + HC)
            rads.append(rad * HS * (1 - .75 * t ** 2.2) + .0012)
        out.append(tube('lk', pts, rads, 6))
    return out

def hairs(girl):
    out = {}
    cz = HC.z
    # 0 — короткая стрижка
    if girl:
        a = hair_cap('h0', True, .045, -.02, -.07, .010, 0., .003, 1.)
        e = [sc(ellipsoid_mesh('f', (-.022, -.075, cz + .052), (.04, .02, .016), Euler((R(20), 0, R(-18))), 16, 8))]
    else:
        a = hair_cap('h0', False, .06, -.03, -.085, .009, 0., .003, 1.)
        e = [sc(ellipsoid_mesh('f', (.01, -.078, cz + .068), (.038, .016, .012), Euler((R(20), 0, R(8))), 16, 8))]
    hl0 = (.045, -.02, -.07) if girl else (.06, -.03, -.085)
    out[0] = merge_meshes('Hair_0', [a] + e + hair_locks(70, *hl0, seed=11, ph_max=.9))
    # 1 — косы (девочка) / причёска с пробором (мальчик)
    if girl:
        a = hair_cap('h1', True, .04, -.035, -.09, .012, .0, .003, 0.)
        tubes = []
        for sgn in (-1, 1):
            pts = [(sgn * .066, .018, cz - .035), (sgn * .082, .02, cz - .09), (sgn * .092, .008, cz - .15), (sgn * .092, -.012, cz - .21), (sgn * .088, -.03, cz - .265), (sgn * .084, -.04, cz - .30)]
            tubes.append(sc(tube('braid', pts, [.0155, .0195, .0185, .016, .012, .0075], 12)))
            tie = sc(ellipsoid_mesh('tie', (sgn * .084, -.038, cz - .295), (.014, .014, .008), None, 10, 6))
            tubes.append(tie)
        out[1] = merge_meshes('Hair_1', [a] + tubes + hair_locks(60, .04, -.035, -.09, seed=12, ph_max=.8))
    else:
        a = hair_cap('h1', False, .07, -.03, -.09, .014, 0., .004, -1.)
        e = sc(ellipsoid_mesh('q', (.03, -.03, cz + .082), (.062, .066, .03), Euler((0, R(-16), R(10))), 20, 10))
        out[1] = merge_meshes('Hair_1', [a, e] + hair_locks(60, .07, -.03, -.09, seed=13, ph_max=.8, part=-1.))
    # 2 — кудри
    a = hair_cap('h2', girl, .05, -.04 if girl else -.02, -.095 if girl else -.08, .01, 0., .003, 0.)
    cl = []
    rnd = np.random.RandomState(7)
    for i in range(80 if girl else 62):
        th = rnd.uniform(0, 2 * math.pi); ph = rnd.uniform(.05, 1.3 if girl else 1.15)
        rr = 1.07 if i % 3 else 1.14
        px = HR[0] * rr * math.sin(ph) * math.sin(th); py = HR[1] * rr * math.sin(ph) * math.cos(th) + .004; pz = cz + HR[2] * rr * math.cos(ph)
        if girl and ph > 1.0: pz -= .02 * (ph - 1.0) * 6 * HS
        if py < -.03 * HS and pz < cz + .06 * HS: continue
        cl.append(ellipsoid_mesh('c', (px, py, pz), (.026 * HS,) * 3, None, 12, 8))
    out[2] = merge_meshes('Hair_2', [a] + cl)
    # 3 — два пучка (девочка) / вихры (мальчик)
    if girl:
        a = hair_cap('h3', True, .045, -.03, -.08, .011, 0., .003, 0.)
        b = [sc(ellipsoid_mesh('bn', (sg * .056, .012, cz + .098), (.034, .034, .032), None, 20, 12)) for sg in (-1, 1)]
        ties = [sc(ellipsoid_mesh('t', (sg * .054, .008, cz + .078), (.024, .024, .008), None, 14, 6)) for sg in (-1, 1)]
        out[3] = merge_meshes('Hair_3', [a] + b + ties + hair_locks(50, .045, -.03, -.08, seed=14, ph_max=.9))
    else:
        a = hair_cap('h3', False, .055, -.03, -.085, .012, 0., .004, 0.)
        sp = []
        rnd = np.random.RandomState(3)
        for i in range(9):
            th = rnd.uniform(0, 2 * math.pi); ph = rnd.uniform(.05, .8)
            px = HR[0] * math.sin(ph) * math.sin(th); py = HR[1] * math.sin(ph) * math.cos(th); pz = cz + HR[2] * math.cos(ph)
            tip = Vector((px * 1.5, py * 1.5, pz + (.036 + rnd.uniform(0, .02)) * HS))
            base = Vector((px, py + .004, pz))
            sp.append(tube('sp', [base, (base + tip) / 2, tip], [.016 * HS, .011 * HS, .002], 8))
        out[3] = merge_meshes('Hair_3', [a] + sp + hair_locks(50, .055, -.03, -.085, seed=15, ph_max=.9))
    # 4 — каре / чёлка
    if girl:
        a = hair_cap('h4', True, .048, -.075, -.10, .013, .35, .003, 0.)
    else:
        a = hair_cap('h4', False, .035, -.06, -.1, .014, .22, .004, 0.)
    hl4 = (.048, -.075, -.10, .35) if girl else (.035, -.06, -.1, .22)
    out[4] = merge_meshes('Hair_4', [a] + hair_locks(90, hl4[0], hl4[1], hl4[2], flare=hl4[3], seed=16, ph_max=.9, grow=.013 if girl else .014))
    return out

def hats(girl):
    out = {}
    cz = HC.z + .0
    out[0] = None
    # берет (над линией волос, чуть набок)
    b = ellipsoid_mesh('b', (.008, -.002, cz + .082), (.128, .13, .036), Euler((R(7), R(-10), 0)), 28, 14)
    knob = ellipsoid_mesh('k', (.003, -.0, cz + .119), (.006, .006, .008), None, 8, 6)
    out[1] = merge_meshes('Hat_1', [sc(b), sc(knob)])
    # кепка
    dome = ellipsoid_mesh('d', (0, .004, cz + .02), (HR[0] * 1.17, HR[1] * 1.17, HR[2] * 1.14), None, 36, 22)
    dome = cut_faces(dome, lambda p: p.z < cz + .052, .004)
    bm = bmesh.new()
    verts = []
    zb = cz + .05
    for i in range(13):
        a_ = math.pi * (i / 12) - math.pi / 2
        verts.append((bm.verts.new((math.sin(a_) * .090 * HS, -.088 * HS * math.cos(a_) * .1 - .084 * HS, zb)), bm.verts.new((math.sin(a_) * .094 * HS, (-.084 - .062 * math.cos(a_) ** .6) * HS, zb - .014))))
    for i in range(12):
        bm.faces.new((verts[i][0], verts[i + 1][0], verts[i + 1][1], verts[i][1]))
    bmesh.ops.solidify(bm, geom=list(bm.faces), thickness=.004)
    bme = bpy.data.meshes.new('brim'); bm.to_mesh(bme); bm.free()
    out[2] = merge_meshes('Hat_2', [dome, bme])
    # пыж — бумажный кораблик (малярная шапка из газеты)
    band_ = lathe('bd', [(cz + .092, HR[0] * 1.13, HR[1] * 1.13), (cz + .030, HR[0] * 1.17, HR[1] * 1.17)], 44, center=(0, .004))
    band_ = cut_faces(band_, lambda p: False, .004)
    bm = bmesh.new()
    top = [(-.170, cz + .190), (-.085, cz + .160), (0, cz + .145), (.085, cz + .160), (.170, cz + .190)]
    for ys in (-1, 1):
        bot = [(-.128, ys * .092 * HS / 1.2, cz + .066), (.128, ys * .092 * HS / 1.2, cz + .066)]
        vs = [bm.verts.new((bot[0][0], bot[0][1], bot[0][2])), bm.verts.new((bot[1][0], bot[1][1], bot[1][2]))]
        vs += [bm.verts.new((x, .004, z)) for x, z in reversed(top)]
        bm.faces.new(vs)
    bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
    bmesh.ops.solidify(bm, geom=list(bm.faces), thickness=.005)
    sail = bpy.data.meshes.new('sail'); bm.to_mesh(sail); bm.free()
    for p in sail.polygons: p.use_smooth = False
    out[3] = merge_meshes('Hat_3', [band_, sail])
    return out

# ---------------------------------------------------------------- одежда
def wrinkle(me, zones, seed=1):
    """складки ткани: смещение вдоль нормали; zones=[(z0, разброс, амплитуда, частота, наклон, |x|мин, |x|макс)]"""
    import random
    bm = bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table()
    bm.normal_update()
    rnd = random.Random(seed)
    for v in bm.verts:
        d = 0.
        ang = math.atan2(v.co.y, v.co.x - (.14 if v.co.x > .115 else -.14 if v.co.x < -.115 else (.07 if v.co.x > .0 else -.07) if v.co.z < .75 else 0))
        for (z0, sp, amp, fr, tilt, x0, x1) in zones:
            ax = abs(v.co.x)
            if ax < x0 or ax > x1: continue
            g = math.exp(-((v.co.z - z0) / sp) ** 2)
            d += amp * g * math.sin(fr * ang + tilt * v.co.z * 60 + (1.3 if v.co.x < 0 else 0))
        v.co += v.normal * d
    bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    return me

def embroid(name, z, rx, ry, n=30, s=.0105, dots=True):
    """вышивка ромбами и точками по кольцу (орнамент как в журнале)"""
    out = []
    for i in range(n):
        a = 2 * math.pi * i / n
        px, py = math.sin(a) * rx * 1.01, math.cos(a) * ry * 1.01
        rot = Euler((0, 0, -a))
        out.append(ellipsoid_mesh(name, (px, py, z), (s * .8, .0035, s * 1.25), rot, 4, 2))
        if dots:
            b = a + math.pi / n
            out.append(ellipsoid_mesh(name, (math.sin(b) * rx * 1.01, math.cos(b) * ry * 1.01, z), (.0032, .0032, .0032), Euler((0, 0, -b)), 8, 5))
    return merge_meshes(name, out)

def sleeve_embroid(name, z, r, n=12):
    out = []
    for sx in (-1, 1):
        t = (.85 - z) / (.85 - .66); cx = .14 + (.15 - .14) * t
        for i in range(n):
            a = 2 * math.pi * i / n
            out.append(ellipsoid_mesh(name, (sx * cx + math.sin(a) * r * 1.02, math.cos(a) * r * 1.02, z), (.0075, .003, .0095), Euler((0, 0, -a)), 4, 2))
    return merge_meshes(name, out)

def shirt(name, long_sleeve=True, sleeve_end=.70, hem=.745, bulk=.011, neck=1.125):
    V = []; E = []
    def add(x, y, z, rx, ry, p=None):
        V.append((x, y, z, rx, ry)); i = len(V) - 1
        if p is not None: E.append((p, i))
        return i
    b = bulk
    h = add(0, 0, hem + .02, .116 + b, .090 + b)
    w = add(0, 0, .86, .098 + b, .076 + b, h)
    c = add(0, 0, .99, .120 + b, .086 + b, w)
    nb = add(0, 0, 1.095, .090 + b, .068 + b, c)
    n = add(0, .003, neck, .053 + b * .3, .052 + b * .3, nb)
    for s, x in (('L', 1), ('R', -1)):
        sh = add(x * .118, 0, 1.075, .049 + b, .051 + b, nb)
        el = add(x * .14, .004, .85, .036 + b, .037 + b, sh)
        zend = sleeve_end
        t = (.85 - zend) / (.85 - .66)
        ex = .14 + (.15 - .14) * t
        add(x * ex, -.002 * t, zend, (.031 if t > .4 else .036) + b * .7, (.031 if t > .4 else .036) + b * .7, el)
    me = skin_mesh(name, V, E, 2)
    me = cut_faces(me, lambda p: (p.z < hem and abs(p.x) < .13 and p.z < hem + .005 and abs(p.x) < .125 and p.z < hem + .035 and False) or (abs(p.x) > .115 and p.z < sleeve_end + .005 and p.z < .90 and False), 0)
    return me, sleeve_end, hem

def open_ends(me, hem, sleeve_end, bottom_plane=True):
    me = cut_faces(me, lambda p: (abs(p.x) < .125 and p.z < hem - .0) or (abs(p.x) >= .125 and p.z < sleeve_end - .0) or (p.z > 1.155 and abs(p.x) < .075), .004)
    return me

def trousers(name, short=False, bulk=.012, waist=.905):
    V = []; E = []
    def add(x, y, z, rx, ry, p=None):
        V.append((x, y, z, rx, ry)); i = len(V) - 1
        if p is not None: E.append((p, i))
        return i
    b = bulk
    wa = add(0, 0, waist, .097 + b, .076 + b)
    pe = add(0, 0, .76, .114 + b, .090 + b, wa)
    for s, x in (('L', 1), ('R', -1)):
        hp = add(x * .07, 0, .72, .078 + b, .08 + b, pe)
        kn = add(x * .075, -.004, .385, .057 + b, .057 + b, hp)
        if short: break
        cf = add(x * .073, .006, .24, .053 + b, .055 + b, kn)
        an = add(x * .071, 0, .13, .04 + b * .6, .04 + b * .6, cf)
    me = skin_mesh(name, V, E, 2)
    zc = .30 if short else .095
    me = cut_faces(me, lambda p: p.z < zc or p.z > waist + .03, .004)
    me = wrinkle(me, [(.385, .06, .0045, 8, .6, .0, .2), (.72, .07, .0035, 6, .4, .0, .2), (.15, .05, .0022, 10, .0, .0, .2), (.30, .05, .003, 7, .8, .0, .2)], 5)
    return me

def sarafan(name):
    prof = [(1.075, .136, .108), (1.04, .146, .108), (.98, .142, .106), (.93, .128, .098), (.88, .124, .094), (.78, .165, .128), (.55, .21, .175), (.30, .255, .215), (.16, .275, .232)]
    me = lathe(name, prof, 56, fold=.035, folds=11)
    # плечевые лямки
    return me

def skirt(name, length=.40):
    zh = max(.25, .86 - length)
    prof = [(.90, .105, .084), (.86, .11, .088), (.80, .145, .114), (.60, .195, .16), (zh, .24 + (.86 - zh) * .06, .195 + (.86 - zh) * .05)]
    return lathe(name, prof, 56, fold=.03, folds=10)

def cape(name):
    prof = [(1.11, .135, .105), (1.06, .17, .125), (.9, .205, .145), (.62, .275, .195), (.42, .335, .225)]
    return lathe(name, prof, 40, a0=-math.pi * .80, a1=math.pi * .80, fold=.03, folds=7)

def vest(name):
    V = []; E = []
    def add(x, y, z, rx, ry, p=None):
        V.append((x, y, z, rx, ry)); i = len(V) - 1
        if p is not None: E.append((p, i))
        return i
    h = add(0, 0, .80, .138, .108); w = add(0, 0, .86, .118, .094, h); c = add(0, 0, .99, .142, .104, w)
    nb = add(0, 0, 1.095, .108, .08, c); n = add(0, 0, 1.12, .054, .054, nb)
    add(.105, 0, 1.075, .064, .066, nb); add(-.105, 0, 1.075, .064, .066, nb)
    me = skin_mesh(name, V, E, 2)
    return cut_faces(me, lambda p: p.z < .80 or p.z > 1.15, .004)

def collar(name, width=.07, z=1.135, ry=.062):
    me = lathe(name, [(z + .012, width, ry), (z - .018, width * 1.12, ry * 1.12)], 36)
    return cut_faces(me, lambda p: False, .006)

def band(name, z, rx, ry, h=.018):
    me = lathe(name, [(z + h, rx, ry), (z - h, rx * 1.004, ry * 1.004)], 44)
    return cut_faces(me, lambda p: False, .003)

def sleeve_band(name, z, x, r, h=.014):
    out = []
    for s in (-1, 1):
        t = (.85 - z) / (.85 - .66)
        cx = .14 + (.15 - .14) * t
        m = lathe(name, [(z + h, r, r), (z - h, r * 1.01, r * 1.01)], 20, center=(s * cx, 0))
        out.append(cut_faces(m, lambda p: False, .003))
    return merge_meshes(name, out)

def shoes():
    out = []
    for s_, x in (('L', 1), ('R', -1)):
        V = []; E = []
        def add(x_, y, z, rx, ry, p=None):
            V.append((x_, y, z, rx, ry)); i = len(V) - 1
            if p is not None: E.append((p, i))
            return i
        an = add(x * .071, 0, .125, .043, .043)
        hl = add(x * .071, .02, .055, .042, .044, an)
        bl = add(x * .071, -.06, .05, .048, .037, hl)
        ts = add(x * .071, -.118, .042, .042, .029, bl)
        me = skin_mesh('Shoe_' + s_, V, E, 2)
        out.append(cut_faces(me, lambda p: p.z > .15, .004))
    return merge_meshes('Shoes', out)

# ---------------------------------------------------------------- лыжи и палки
def skis():
    out = []
    for s, x in (('L', 1), ('R', -1)):
        bm = bmesh.new(); L = 1.0; n = 24
        rows = []
        for i in range(n + 1):
            u = i / n; y = .34 - u * L
            z = .012 + (max(0., (u - .86)) / .14) ** 2 * .09 + (max(0., (.06 - u)) / .06) ** 2 * .02
            w = .036 * (1 - .15 * abs(u - .3))
            rows.append([bm.verts.new((x * .074 - w, y, z)), bm.verts.new((x * .074 + w, y, z)), bm.verts.new((x * .074 + w, y, z - .014)), bm.verts.new((x * .074 - w, y, z - .014))])
        for i in range(n):
            for k in range(4):
                bm.faces.new((rows[i][k], rows[i][(k + 1) % 4], rows[i + 1][(k + 1) % 4], rows[i + 1][k]))
        bmesh.ops.contextual_create(bm, geom=rows[0]); bmesh.ops.contextual_create(bm, geom=rows[-1])
        bmesh.ops.recalc_face_normals(bm, faces=list(bm.faces))
        me = bpy.data.meshes.new('ski'); bm.to_mesh(me); bm.free()
        b = ellipsoid_mesh('bind', (x * .071, -.02, .05), (.04, .06, .014), None, 14, 8)
        out.append((s, merge_meshes('Ski_' + s, [me, b])))
    return out

def poles():
    out = []
    for s, x in (('L', 1), ('R', -1)):
        top = Vector((x * .156, -.022, .64)); tip = Vector((x * .20, .30, -.01))
        mid = (top + tip) / 2
        shaft = tube('pole', [top, mid, tip], [.0065, .0058, .004], 8)
        grip = tube('grip', [top + Vector((0, .0, .06)), top - Vector((0, 0, .0)), top - Vector((0, -.005, .07))], [.0105, .0115, .0105], 10)
        bas = ellipsoid_mesh('bas', tip + Vector((0, -.008, .06)) + Vector((0, 0, 0)), (.045, .045, .008), None, 14, 6)
        out.append((s, merge_meshes('Pole_' + s, [shaft, grip, bas])))
    return out

# ---------------------------------------------------------------- сборка персонажа
def outfit_parts(girl, o):
    """возвращает список (имя части, mesh, материал, skirt)"""
    P = []
    def shirt_part(sleeve_end, hem, mt='under', bulk=.011, neck_collar=None):
        m, se, hm = shirt('t', True, sleeve_end, hem, bulk)
        m = open_ends(m, hem, sleeve_end)
        m = wrinkle(m, [(.85, .05, .0042, 7, .0, .12, .2), (.92, .06, .003, 6, .3, .0, .11), (.80, .05, .0032, 9, .5, .0, .12), (.72, .05, .002, 8, .0, .12, .2)], 3)
        P.append(('top', m, mt, None))
    if o == 0:     # куртка
        shirt_part(.665, .765, 'cloth', .019)
        P.append(('top2', collar('c'), 'trim', None))
        P.append(('bot', trousers('b', False, .012), 'denim', None))
    elif o == 1:   # нарядная кофта (вышивка по вороту, манжетам и подолу)
        shirt_part(.665, .80, 'cloth', .012)
        P.append(('top2', merge_meshes('trimz', [band('hem', .81, .122, .098, .012), sleeve_band('cuf', .672, 0, .033, .012), collar('co', .056, 1.133, .062), embroid('e1', .81, .122, .098), embroid('e2', 1.14, .058, .062, 14, .006, False), sleeve_embroid('e3', .672, .033)]), 'trim', None))
        if girl: P.append(('bot', skirt('sk', .40), 'denim', (.86, .46)))
        else: P.append(('bot', trousers('b', False, .012), 'denim', None))
    elif o == 2:   # сарафан / косоворотка
        if girl:
            shirt_part(.665, .80, 'under', .010)
            P.append(('top2', sarafan('sar'), 'cloth', (.88, .16)))
            P.append(('top3', merge_meshes('hmz', [band('hm', .20, .279, .237, .012), embroid('e4', .245, .268, .227, 36, .013), embroid('e5', .155, .283, .24, 36, .008, False)]), 'trim', (.88, .16)))
        else:
            shirt_part(.665, .70, 'cloth', .013)
            P.append(('top2', merge_meshes('tr', [band('belt', .865, .108, .086, .014), collar('co', .056, 1.133, .062), sleeve_band('cuf', .672, 0, .033, .012), embroid('e6', 1.10, .098, .074, 26, .0095), embroid('e7', .865, .108, .086, 30, .007, False), sleeve_embroid('e8', .672, .033)]), 'trim', None))
            P.append(('bot', trousers('b', False, .012), 'denim', None))
    elif o == 3:   # Кизилиё плащ
        shirt_part(.665, .80, 'under', .010)
        P.append(('top2', cape('cp'), 'cloth', None))
        P.append(('top3', collar('c', .088, 1.125, .076), 'trim', None))
        P.append(('bot', trousers('b', False, .012), 'denim', None))
    elif o == 4:   # жилет
        shirt_part(.665, .80, 'under', .010)
        P.append(('top2', vest('v'), 'cloth', None))
        P.append(('top3', collar('c', .062, 1.133, .062), 'under', None))
        P.append(('bot', trousers('b', False, .012), 'denim', None))
    else:          # Кизилиё кофта
        shirt_part(.665, .79, 'cloth', .016)
        P.append(('top2', merge_meshes('tz', [band('b1', .985, .140, .106, .03), band('b2', .87, .118, .094, .012), sleeve_band('s1', .80, 0, .036, .02), embroid('e9', .985, .142, .106, 34, .011), embroid('e10', .87, .119, .095, 30, .006, False)]), 'trim', None))
        P.append(('bot', trousers('b', False, .012), 'denim', None) if not girl else ('bot', skirt('sk', .46), 'denim', (.86, .40)))
    return P

def build(kind):
    girl = kind == 'girl'
    for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
    for d in (bpy.data.meshes, bpy.data.armatures, bpy.data.actions, bpy.data.materials):
        for b in list(d): d.remove(b)
    parts.clear()
    arm = make_armature()
    bm = body_mesh(girl)
    skin = hexc(MATS['skin']); cols = [skin] * len(bm.vertices)
    register(bm, 'Body', 'skin', colors=cols)
    hm, hcols = head_mesh()
    FACE_TAG[0] = kind
    hob = register(hm, 'Head', None, rigid='head')
    hob.data.materials.append(make_face_material(hm))
    add_expression(hob)
    eyes_parts(); ears_nose_parts()
    for ob in parts:
        if ob.name.startswith('Brow_'): add_brow_keys(ob)
    register(shoes(), 'Shoes', 'shoe')
    for i, m in hairs(girl).items(): register(m, 'Hair_%d' % i, 'hair')
    for i, m in hats(girl).items():
        if m: register(m, 'Hat_%d' % i, 'trim', rigid='head')
    for o in range(6):
        for (pn, m, mt, sk) in outfit_parts(girl, o):
            register(m, 'Out%d_%s' % (o, pn), mt, skirt=sk)
    for s, m in skis(): register(m, 'Ski_' + s, 'ski', rigid='foot.' + s)
    for s, m in poles(): register(m, 'Pole_' + s, 'pole', rigid='hand.' + s)
    # привязка к скелету
    for ob in parts:
        ob.parent = arm
        md = ob.modifiers.new('Armature', 'ARMATURE'); md.object = arm
    return arm

# ---------------------------------------------------------------- анимации
def key(arm, bn, f, x=0., y=0., z=0.):
    pb = arm.pose.bones[bn]; pb.rotation_mode = 'XYZ'
    pb.rotation_euler = (x, y, z); pb.keyframe_insert('rotation_euler', frame=f)
def keyloc(arm, bn, f, v):
    pb = arm.pose.bones[bn]; pb.location = v; pb.keyframe_insert('location', frame=f)
def reset(arm):
    for pb in arm.pose.bones:
        pb.rotation_mode = 'XYZ'; pb.rotation_euler = (0, 0, 0); pb.location = (0, 0, 0)
def new_action(arm, name):
    reset(arm)
    a = bpy.data.actions.new(name); a.use_fake_user = True
    if not arm.animation_data: arm.animation_data_create()
    arm.animation_data.action = a
    return a
FWD = -1   # + вращение вокруг X кости = назад; вперёд = минус

def cycle(arm, name, period, thigh, knee, arm_sw, elbow, lean, bob, step=2, tuck=0.):
    new_action(arm, name)
    for f in range(0, period + 1, step):
        ph = 2 * math.pi * f / period; s = math.sin(ph)
        for side, sg in (('L', 1), ('R', -1)):
            p = ph + (0 if sg > 0 else math.pi); sw = math.sin(p)
            key(arm, 'thigh.' + side, f, FWD * thigh * sw)
            bend = max(0., math.sin(p + R(75))) * knee + R(5)
            key(arm, 'shin.' + side, f, bend)
            key(arm, 'foot.' + side, f, -FWD * thigh * .35 * sw - bend * .35)
            # руки: плечо качается, локоть сгибается только вперёд (анатомично)
            sw_a = -sw
            key(arm, 'upper_arm.' + side, f, FWD * arm_sw * sw_a * -1 * -1 if False else -FWD * arm_sw * sw, 0, sg * R(4))
            fl = elbow + tuck * (.5 + .5 * math.sin(p + R(90)))
            key(arm, 'forearm.' + side, f, FWD * fl)
            key(arm, 'hand.' + side, f, FWD * R(8))
        key(arm, 'spine', f, FWD * lean, 0, R(4) * s * (thigh / R(30)))
        key(arm, 'chest', f, 0, 0, R(5) * s * (thigh / R(30)) * -1)
        key(arm, 'head', f, -FWD * lean * .5, 0, -R(3) * s)
        keyloc(arm, 'hips', f, (0, bob * abs(math.cos(ph)) - bob * .5, 0))
        key(arm, 'hips', f, 0, R(2) * s, -R(3) * s * (thigh / R(30)))

def idle(arm):
    new_action(arm, 'idle'); P = 96
    for f in range(0, P + 1, 8):
        s = math.sin(2 * math.pi * f / P)
        key(arm, 'spine', f, R(.8) * s); key(arm, 'chest', f, R(1.0) * s); key(arm, 'head', f, R(-.8) * s, 0, R(2) * math.sin(4 * math.pi * f / P))
        for side, sg in (('L', 1), ('R', -1)):
            key(arm, 'upper_arm.' + side, f, R(1.5) * s, 0, sg * R(3.5 + 1.0 * s))
            key(arm, 'forearm.' + side, f, FWD * R(8 + 2 * s))
        keyloc(arm, 'hips', f, (0, .002 * s, 0))

def ride(arm):
    new_action(arm, 'ride')
    for f in (0, 24):
        for side, sg in (('L', 1), ('R', -1)):
            key(arm, 'thigh.' + side, f, FWD * R(70)); key(arm, 'shin.' + side, f, R(85))
            key(arm, 'upper_arm.' + side, f, FWD * R(55), 0, sg * R(8)); key(arm, 'forearm.' + side, f, FWD * R(22))
        key(arm, 'spine', f, FWD * R(10)); key(arm, 'chest', f, FWD * R(6)); key(arm, 'head', f, -FWD * R(14))

def ski(arm, period=40):
    new_action(arm, 'ski')
    for f in range(0, period + 1, 4):
        ph = 2 * math.pi * f / period; s = math.sin(ph)
        for side, sg in (('L', 1), ('R', -1)):
            p = ph + (0 if sg > 0 else math.pi); sw = math.sin(p)
            key(arm, 'thigh.' + side, f, FWD * (R(22) + R(14) * sw))
            key(arm, 'shin.' + side, f, R(34) + R(8) * -sw)
            key(arm, 'foot.' + side, f, -R(14) + R(6) * sw)
            key(arm, 'upper_arm.' + side, f, -FWD * R(32) * sw + FWD * R(8), 0, sg * R(10))
            key(arm, 'forearm.' + side, f, FWD * (R(40) + R(18) * max(0., sw)))
        key(arm, 'spine', f, FWD * R(14)); key(arm, 'chest', f, FWD * R(6), 0, R(5) * s); key(arm, 'head', f, -FWD * R(14))
        keyloc(arm, 'hips', f, (0, -.012, 0))

def animate(arm):
    cycle(arm, 'walk', 24, R(27), R(46), R(24), R(13), R(2.5), .016, 2, R(6))
    cycle(arm, 'run', 16, R(40), R(95), R(40), R(80), R(9), .03, 2, R(14))
    idle(arm); ride(arm); ski(arm)
    arm.animation_data.action = None; reset(arm)

# ---------------------------------------------------------------- предпросмотр и экспорт
def show(only):
    for ob in parts:
        n = ob.name
        vis = True
        if n.startswith('Hair_') or n.startswith('Hat_') or n.startswith('Out') or n.startswith('Ski_') or n.startswith('Pole_'):
            vis = n in only or any(n.startswith(o + '_') for o in only)
        ob.hide_render = not vis; ob.hide_viewport = not vis

def preview(arm, kind, tag, only, action=None, frame=0, views=('front', 'side', 'three')):
    sc = bpy.context.scene
    show(only)
    if action: arm.animation_data.action = bpy.data.actions[action]; sc.frame_set(frame)
    else: arm.animation_data.action = None; reset(arm); sc.frame_set(0)
    sc.render.engine = 'BLENDER_WORKBENCH'; sc.view_settings.view_transform = 'Standard'
    sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'MATERIAL'
    sc.render.resolution_x = 520; sc.render.resolution_y = 780
    if not sc.world: sc.world = bpy.data.worlds.new('W')
    sc.world.color = (.93, .90, .82)
    cam = bpy.data.objects.get('Cam')
    if not cam:
        cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam')); bpy.context.collection.objects.link(cam)
    cam.data.type = 'ORTHO'
    sc.camera = cam
    for v in views:
        sc.display.shading.color_type = 'TEXTURE' if v == 'facev' else 'MATERIAL'
        if v in ('face', 'facev'):
            cam.data.ortho_scale = .42; tgt = Vector((0, 0, 1.31)); loc = Vector((0, -3, 1.31))
        elif v == 'front': cam.data.ortho_scale = 1.6; tgt = Vector((0, 0, .72)); loc = Vector((0, -3, .72))
        elif v == 'back': cam.data.ortho_scale = 1.6; tgt = Vector((0, 0, .72)); loc = Vector((0, 3, .72))
        elif v == 'side': cam.data.ortho_scale = 1.6; tgt = Vector((0, 0, .72)); loc = Vector((3, 0, .72))
        else: cam.data.ortho_scale = 1.6; tgt = Vector((0, 0, .72)); loc = Vector((1.7, -2.5, 1.0))
        cam.location = loc
        cam.rotation_euler = (tgt - loc).to_track_quat('-Z', 'Y').to_euler()
        sc.render.filepath = '%s/%s_%s_%s.png' % (PREV, kind, tag, v)
        bpy.ops.render.render(write_still=True)

def export(arm, kind):
    for o in bpy.data.objects: o.select_set(False)
    show([])
    for ob in parts: ob.hide_render = False; ob.hide_viewport = False
    arm.select_set(True)
    for ob in parts: ob.select_set(True)
    bpy.context.view_layer.objects.active = arm
    fp = '%s/hero_%s.glb' % (OUT, kind)
    kw = dict(filepath=fp, export_format='GLB', use_selection=True, export_animations=True, export_skins=True, export_apply=False)
    for extra in (dict(export_animation_mode='ACTIONS', export_vertex_color='ACTIVE'), dict(export_animation_mode='ACTIONS'), {}):
        try:
            bpy.ops.export_scene.gltf(**kw, **extra); break
        except TypeError as e:
            print('retry export', e)
    print('EXPORTED', fp)

def run():
    for kind in ('girl', 'boy'):
        arm = build(kind); animate(arm)
        first = 'Out2' if kind == 'girl' else 'Out4'
        preview(arm, kind, 'rest', ['Hair_1' if kind == 'girl' else 'Hair_1', first], None, 0, ('front', 'side', 'three', 'face'))
        preview(arm, kind, 'bare', [], None, 0, ('facev',))
        preview(arm, kind, 'run', ['Hair_0', 'Out0'], 'run', 4, ('side',))
        preview(arm, kind, 'hair', ['Hair_2', 'Hat_3', 'Out5'], None, 0, ('three',))
        for hh, ht, oo in ((0, 1, 3), (1, 2, 4), (3, 3, 3), (4, 1, 2)): preview(arm, kind, 'c%d' % hh, ['Hair_%d' % hh, 'Hat_%d' % ht, 'Out%d' % oo], None, 0, ('back', 'three'))
        for hh in (0, 1, 3, 4): preview(arm, kind, 'h%d' % hh, ['Hair_%d' % hh], None, 0, ('face',))
        arm.animation_data.action = None; reset(arm)
        export(arm, kind)

try:
    run()
    print('DONE')
except Exception:
    msg = traceback.format_exc()
    open(REPO + '/tools/blender/last_error.txt', 'w').write(msg)
    print(msg)
