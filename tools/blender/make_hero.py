# Kizili-gurt: журнальные герои для Blender 5.x.
# Запуск в консоли Blender:
#   exec(open('/Users/dariashiliaeva/Documents/Kizili-gurt/tools/blender/make_hero.py').read())
import bpy, bmesh, math, os
from mathutils import Vector, Matrix, Euler

REPO = '/Users/dariashiliaeva/Documents/Kizili-gurt'
OUT = REPO + '/project/assets/heroes'
PREV = REPO + '/tools/blender/preview'
os.makedirs(OUT, exist_ok=True); os.makedirs(PREV, exist_ok=True)

def lin(c):
    f = lambda v: v / 12.92 if v <= .04045 else ((v + .055) / 1.055) ** 2.4
    return (f(c[0]), f(c[1]), f(c[2]), 1)
def hexc(h):
    h = h.lstrip('#'); return tuple(int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))

PAL = dict(skin='eebd98', blush='f08a82', hair_g='5a3320', hair_b='7a4a24', blue='3b6fb8', white='f6f1e4',
           red='c8282c', green='5fa43f', check='a7d38f', trousers='4b8f35', boot='1f2a44', belt='e0b34a',
           eye='2a1a14', lip='b8453f', brow='4a2a1a', bow='d3323a', gold='e6b84a')

def mat(name):
    m = bpy.data.materials.get(name)
    if m: return m
    m = bpy.data.materials.new(name); m.use_nodes = True
    nt = m.node_tree
    n = next((x for x in nt.nodes if x.type == 'BSDF_PRINCIPLED'), None) or nt.nodes.new('ShaderNodeBsdfPrincipled')
    out = next((x for x in nt.nodes if x.type == 'OUTPUT_MATERIAL'), None) or nt.nodes.new('ShaderNodeOutputMaterial')
    if not out.inputs['Surface'].links: nt.links.new(n.outputs['BSDF'], out.inputs['Surface'])
    c = hexc(PAL[name]); n.inputs['Base Color'].default_value = lin(c)
    n.inputs['Roughness'].default_value = 1.0
    m.diffuse_color = (c[0], c[1], c[2], 1)
    return m

def clean():
    try:
        if bpy.context.object and bpy.context.object.mode != 'OBJECT': bpy.ops.object.mode_set(mode='OBJECT')
    except Exception as e: print(e)
    for o in list(bpy.data.objects): bpy.data.objects.remove(o, do_unlink=True)
    for d in (bpy.data.meshes, bpy.data.armatures, bpy.data.actions, bpy.data.materials):
        for b in list(d): d.remove(b)

parts = []
def _add(bm, name, bone, mt):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = True
    ob = bpy.data.objects.new(name, me); bpy.context.collection.objects.link(ob)
    ob.data.materials.append(mat(mt))
    vg = ob.vertex_groups.new(name=bone); vg.add(list(range(len(me.vertices))), 1.0, 'REPLACE')
    parts.append(ob); return ob

HC = Vector((0, 0, 1.30))
HS = 1.3
def ell(name, bone, mt, c, s, rot=None, seg=24, rings=14):
    if bone == 'head':
        c = tuple(HC + (Vector(c) - HC) * HS + Vector((0, 0, .02))); s = tuple(v * HS for v in s)
    bm = bmesh.new(); bmesh.ops.create_uvsphere(bm, u_segments=seg, v_segments=rings, radius=1.0)
    R = rot.to_matrix().to_4x4() if rot else Matrix.Identity(4)
    M = Matrix.Translation(Vector(c)) @ R @ Matrix.Diagonal((s[0], s[1], s[2], 1))
    bmesh.ops.transform(bm, matrix=M, verts=bm.verts)
    return _add(bm, name, bone, mt)

def limb(name, bone, mt, p0, p1, r, k=1.3):
    p0, p1 = Vector(p0), Vector(p1); d = p1 - p0
    return ell(name, bone, mt, (p0 + p1) / 2, (r, r, d.length / 2 * k), d.to_track_quat('Z', 'Y'))

def cone(name, bone, mt, c, r1, r2, h, sy=.8, seg=40):
    bm = bmesh.new()
    bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=seg, radius1=r1, radius2=r2, depth=h)
    M = Matrix.Translation(Vector(c)) @ Matrix.Diagonal((1, sy, 1, 1))
    bmesh.ops.transform(bm, matrix=M, verts=bm.verts)
    return _add(bm, name, bone, mt)

def build(kind):
    clean(); parts.clear()
    girl = kind == 'girl'
    # ---------- скелет ----------
    arm_d = bpy.data.armatures.new('Armature'); arm = bpy.data.objects.new('Armature', arm_d)
    bpy.context.collection.objects.link(arm)
    bpy.context.view_layer.objects.active = arm; arm.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    E = arm_d.edit_bones
    def bone(n, h, t, par=None):
        b = E.new(n); b.head = h; b.tail = t
        if par: b.parent = E[par]
        return b
    bone('root', (0, 0, 0), (0, 0, .1))
    bone('hips', (0, 0, .80), (0, 0, .90), 'root')
    bone('spine', (0, 0, .90), (0, 0, 1.14), 'hips')
    bone('neck', (0, 0, 1.14), (0, 0, 1.25), 'spine')
    bone('head', (0, 0, 1.25), (0, 0, 1.55), 'neck')
    for s, x in (('L', 1), ('R', -1)):
        bone('upper_arm.' + s, (x * .17, 0, 1.15), (x * .20, 0, .93), 'spine')
        bone('forearm.' + s, (x * .20, 0, .93), (x * .205, 0, .73), 'upper_arm.' + s)
        bone('hand.' + s, (x * .205, 0, .73), (x * .205, 0, .62), 'forearm.' + s)
        bone('thigh.' + s, (x * .075, 0, .80), (x * .075, 0, .43), 'hips')
        bone('shin.' + s, (x * .075, 0, .43), (x * .075, 0, .09), 'thigh.' + s)
        bone('foot.' + s, (x * .075, 0, .09), (x * .075, -.13, .04), 'shin.' + s)
    bpy.ops.object.mode_set(mode='OBJECT')

    # ---------- тело ----------
    skin = 'skin'
    top = 'white' if girl else 'check'
    for s, x in (('L', 1), ('R', -1)):
        # ноги и обувь
        limb('leg' + s, 'thigh.' + s, 'trousers' if not girl else 'skin', (x * .075, 0, .80), (x * .075, 0, .43), .058)
        limb('shin' + s, 'shin.' + s, 'trousers' if not girl else 'skin', (x * .075, 0, .45), (x * .075, 0, .17), .052)
        ell('boot' + s, 'foot.' + s, 'boot', (x * .075, -.045, .075), (.058, .125, .075))
        ell('bootT' + s, 'shin.' + s, 'boot', (x * .075, -.005, .17), (.062, .068, .12))
        # руки: рукав, кисть
        limb('sleeveU' + s, 'upper_arm.' + s, top, (x * .17, 0, 1.15), (x * .20, 0, .94), .052, 1.3)
        limb('sleeveF' + s, 'forearm.' + s, top, (x * .20, 0, .95), (x * .205, 0, .76), .05 if girl else .048, 1.3)
        ell('cuff' + s, 'forearm.' + s, 'blue' if girl else 'check', (x * .205, 0, .745), (.052, .052, .03))
        ell('hand' + s, 'hand.' + s, skin, (x * .205, -.006, .665), (.054, .036, .08))
        ell('thumb' + s, 'hand.' + s, skin, (x * (.205 - .036), -.026, .67), (.014, .014, .034), Euler((0, math.radians(-12) * x, 0)))
        ell('shoulder' + s, 'upper_arm.' + s, top, (x * .165, 0, 1.15), (.062, .06, .062))
    # таз, туловище, шея
    ell('hipsM', 'hips', 'blue' if girl else 'trousers', (0, 0, .84), (.16, .105, .12))
    ell('torso', 'spine', top, (0, 0, 1.01), (.165, .108, .215))
    limb('neckM', 'neck', skin, (0, 0, 1.13), (0, 0, 1.27), .05, 1.2)
    # ---------- одежда ----------
    if girl:
        cone('sarafan', 'hips', 'blue', (0, 0, .62), .30, .15, .86, .78)
        ell('sarTop', 'spine', 'blue', (0, -.008, 1.005), (.17, .112, .19))
        for s, x in (('L', 1), ('R', -1)):
            ell('strap' + s, 'spine', 'blue', (x * .085, -.03, 1.20), (.034, .09, .085))
        ell('belt', 'spine', 'belt', (0, -.005, .93), (.158, .106, .028))
        for i in range(11):
            a = math.radians(-70 - i * 22)
            ell('bead%d' % i, 'spine', 'red', (math.cos(a) * .072, math.sin(a) * .06 - .01 + .0, 1.205 - .012 * abs(math.sin(a * 1.0))), (.017, .017, .017), seg=10, rings=6)
        ell('bow', 'spine', 'bow', (0, -.098, 1.19), (.05, .018, .028))
        ell('bowL', 'spine', 'bow', (.05, -.098, 1.19), (.03, .015, .022), Euler((0, math.radians(20), 0)))
        ell('bowR', 'spine', 'bow', (-.05, -.098, 1.19), (.03, .015, .022), Euler((0, math.radians(-20), 0)))
    else:
        ell('belt', 'spine', 'belt', (0, -.005, .92), (.152, .102, .022))
        ell('collar', 'neck', 'check', (0, -.01, 1.16), (.07, .06, .04))
        cone('shirtHem', 'hips', 'check', (0, 0, .82), .17, .155, .17, .72)
    # ---------- голова ----------
    ell('head', 'head', skin, (0, 0, 1.385), (.118, .108, .132))
    ell('ear.L', 'head', skin, (.115, .005, 1.375), (.02, .03, .036))
    ell('ear.R', 'head', skin, (-.115, .005, 1.375), (.02, .03, .036))
    ell('nose', 'head', skin, (0, -.108, 1.36), (.016, .02, .018))
    for s, x in (('L', 1), ('R', -1)):
        ell('eyeW' + s, 'head', 'white', (x * .042, -.098, 1.395), (.022, .012, .027), seg=16, rings=10)
        ell('eye' + s, 'head', 'eye', (x * .042, -.108, 1.395), (.0145, .01, .02), seg=16, rings=10)
        ell('eyeH' + s, 'head', 'white', (x * .047, -.116, 1.402), (.0045, .004, .006), seg=8, rings=6)
        ell('brow' + s, 'head', 'brow', (x * .042, -.1, 1.432), (.028, .01, .006), Euler((0, math.radians(8) * x, math.radians(-6) * x)), seg=12, rings=6)
        ell('cheek' + s, 'head', 'blush', (x * .075, -.088, 1.345), (.026, .012, .02), seg=14, rings=8)
    ell('mouth', 'head', 'lip', (0, -.1, 1.322), (.03, .01, .008), seg=14, rings=8)
    # ---------- волосы ----------
    if girl:
        ell('hair', 'head', 'hair_g', (0, .02, 1.425), (.128, .122, .125))
        ell('hairBack', 'head', 'hair_g', (0, .06, 1.35), (.12, .1, .13))
        ell('fringe', 'head', 'hair_g', (0, -.055, 1.47), (.115, .06, .06), Euler((math.radians(-20), 0, 0)))
        ell('plait0', 'spine', 'hair_g', (0, .085, 1.18), (.05, .045, .075))
        ell('plait1', 'spine', 'hair_g', (0, .095, 1.07), (.046, .042, .07))
        ell('plait2', 'spine', 'hair_g', (0, .098, .96), (.042, .04, .068))
        ell('plait3', 'spine', 'hair_g', (0, .098, .86), (.036, .036, .06))
        ell('plaitBow', 'spine', 'bow', (0, .1, .79), (.05, .03, .03))
    else:
        ell('hair', 'head', 'hair_b', (0, .02, 1.43), (.128, .122, .125))
        ell('fringe', 'head', 'hair_b', (-.015, -.06, 1.475), (.12, .06, .055), Euler((math.radians(-25), 0, math.radians(-8))))
        ell('tuft', 'head', 'hair_b', (.06, -.04, 1.505), (.05, .05, .035), Euler((0, math.radians(20), 0)))

    # ---------- склейка и привязка ----------
    bpy.ops.object.select_all(action='DESELECT')
    for p in parts: p.select_set(True)
    bpy.context.view_layer.objects.active = parts[0]
    bpy.ops.object.join()
    body = bpy.context.view_layer.objects.active; body.name = 'Body_' + kind
    body.parent = arm
    md = body.modifiers.new('Armature', 'ARMATURE'); md.object = arm
    return arm, body

# ---------- анимации ----------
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
R = math.radians
FWD = -1  # положительный X кости = назад (герой смотрит в -Y Blender)

def cycle(arm, name, period, thigh, knee, arm_sw, elbow, lean, bob, step=2):
    new_action(arm, name)
    for f in range(0, period + 1, step):
        t = f / period; ph = 2 * math.pi * t
        s = math.sin(ph)
        for side, sg in (('L', 1), ('R', -1)):
            p = ph + (0 if sg > 0 else math.pi)
            sw = math.sin(p)
            key(arm, 'thigh.' + side, f, FWD * thigh * sw)
            key(arm, 'shin.' + side, f, max(0., math.sin(p + R(70))) * knee + R(4))
            key(arm, 'foot.' + side, f, -FWD * thigh * .35 * sw - max(0., math.sin(p + R(70))) * knee * .3)
            key(arm, 'upper_arm.' + side, f, -FWD * arm_sw * sw, 0, sg * R(3))
            key(arm, 'forearm.' + side, f, FWD * (elbow + elbow * .5 * max(0., -sw)))
        key(arm, 'spine', f, FWD * lean, 0, R(5) * s * (thigh / R(30)))
        key(arm, 'head', f, -FWD * lean * .6, 0, -R(4) * s)
        keyloc(arm, 'hips', f, (0, bob * abs(math.cos(ph)) - bob * .5, 0))
        key(arm, 'hips', f, 0, R(2) * s, -R(3) * s * (thigh / R(30)))

def idle(arm):
    new_action(arm, 'idle'); P = 72
    for f in range(0, P + 1, 6):
        s = math.sin(2 * math.pi * f / P)
        key(arm, 'spine', f, R(1.2) * s); key(arm, 'head', f, R(-1) * s, 0, R(2) * math.sin(4 * math.pi * f / P))
        for side, sg in (('L', 1), ('R', -1)):
            key(arm, 'upper_arm.' + side, f, R(2) * s, 0, sg * R(2.5 + 1.5 * s))
            key(arm, 'forearm.' + side, f, FWD * R(6 + 2 * s))
        keyloc(arm, 'hips', f, (0, .004 * s, 0))

def ride(arm, period=24):
    new_action(arm, 'ride')
    for f in range(0, period + 1, 2):
        ph = 2 * math.pi * f / period
        for side, sg in (('L', 1), ('R', -1)):
            p = ph + (0 if sg > 0 else math.pi)
            key(arm, 'thigh.' + side, f, FWD * (R(64) + R(24) * math.sin(p)), 0, sg * R(-4))
            key(arm, 'shin.' + side, f, R(78) - R(30) * math.sin(p) + R(8))
            key(arm, 'foot.' + side, f, -R(8) + R(14) * math.sin(p))
            key(arm, 'upper_arm.' + side, f, FWD * R(48), 0, sg * R(6))
            key(arm, 'forearm.' + side, f, FWD * R(26))
        key(arm, 'spine', f, FWD * R(9), 0, R(1.5) * math.sin(ph))
        key(arm, 'head', f, -FWD * R(9))
        keyloc(arm, 'hips', f, (0, -.01, 0))

def make_all(kind):
    arm, body = build(kind)
    k = .5 if kind == 'girl' else 1.
    cycle(arm, 'walk', 24, R(30) * k if k < 1 else R(30), R(48) * k, R(26), R(14), R(3), .018)
    cycle(arm, 'run', 16, R(52) * k, R(88) * k, R(48), R(62), R(11), .04)
    idle(arm)
    ride(arm)
    arm.animation_data.action = None; reset(arm)
    return arm, body

def preview(arm, kind, action=None, frame=0, tag='rest'):
    sc = bpy.context.scene
    if action:
        arm.animation_data.action = bpy.data.actions[action]; sc.frame_set(frame)
    else:
        arm.animation_data.action = None; reset(arm); sc.frame_set(0)
    sc.render.engine = 'BLENDER_WORKBENCH'
    sc.view_settings.view_transform = 'Standard'
    sc.display.shading.light = 'STUDIO'; sc.display.shading.color_type = 'MATERIAL'
    sc.display.shading.show_cavity = False
    sc.render.resolution_x = 560; sc.render.resolution_y = 760
    if not sc.world: sc.world = bpy.data.worlds.new('W')
    sc.world.color = (.93, .88, .76)
    cam = bpy.data.objects.get('Cam')
    if not cam:
        cam = bpy.data.objects.new('Cam', bpy.data.cameras.new('Cam')); bpy.context.collection.objects.link(cam)
    cam.data.type = 'ORTHO'; cam.data.ortho_scale = 1.95
    cam.location = Vector((1.9, -3.0, 1.0))
    cam.rotation_euler = (Vector((0, 0, .78)) - cam.location).to_track_quat('-Z', 'Y').to_euler()
    sc.camera = cam
    sc.render.filepath = '%s/%s_%s.png' % (PREV, kind, tag)
    bpy.ops.render.render(write_still=True)

def export(arm, body, kind):
    for o in bpy.data.objects: o.select_set(False)
    arm.select_set(True); body.select_set(True); bpy.context.view_layer.objects.active = arm
    fp = '%s/hero_%s.glb' % (OUT, kind)
    kw = dict(filepath=fp, export_format='GLB', use_selection=True, export_animations=True,
              export_skins=True, export_apply=False)
    try:
        bpy.ops.export_scene.gltf(export_animation_mode='ACTIONS', **kw)
    except TypeError:
        bpy.ops.export_scene.gltf(**kw)
    print('EXPORTED', fp)

for kind in ('girl', 'boy'):
    arm, body = make_all(kind)
    preview(arm, kind, None, 0, 'rest')
    preview(arm, kind, 'walk', 6, 'walk')
    arm.animation_data.action = None; reset(arm)
    export(arm, body, kind)
print('DONE')
