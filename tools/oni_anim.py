"""Key the standing oni's takes in Blender (oni_v6_stand.blend).

Paste into Blender (it uses bpy and mathutils
only). Each take is a list of key poses; frames between them are smoothstep
blends, and every frame is keyed so the action plays back exactly as computed.

A pose gives, per bone, a rotation in degrees about the world X, Y, Z axes
(applied in that order), on top of the parent's. The root bone also takes a
location offset in metres (world axes). The oni faces -Y (towards the camera):
+X tilts a bone's top towards the camera and swings a hanging limb backwards;
+Y tilts a top towards +X (the oni's left).
"""
import math

import bpy
from mathutils import Euler, Vector

RIG = bpy.data.objects['OniRig']


def basis(bone, rot):
    """Local quaternion that turns `bone` by `rot` (world-axis degrees)."""
    rest = bone.bone.matrix_local.to_3x3()
    world = Euler([math.radians(a) for a in rot], 'XYZ').to_matrix()
    return (rest.inverted() @ world @ rest).to_quaternion()


def apply(pose):
    for pb in RIG.pose.bones:
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = basis(pb, pose.get(pb.name, (0, 0, 0)))
        pb.location = (0, 0, 0)
    root = RIG.pose.bones['root']
    loc = Vector(pose.get('loc', (0, 0, 0)))
    root.location = root.bone.matrix_local.to_3x3().inverted() @ loc


def blend(a, b, t):
    t = t * t * (3 - 2 * t)
    out = {}
    for k in set(a) | set(b):
        va, vb = a.get(k, (0, 0, 0)), b.get(k, (0, 0, 0))
        out[k] = tuple(x + (y - x) * t for x, y in zip(va, vb))
    return out


def flat_feet(p):
    """Keep each foot level: undo its thigh and shin pitch."""
    for s in 'LR':
        th, sh = p.get('thigh.' + s, (0, 0, 0)), p.get('shin.' + s, (0, 0, 0))
        f = p.get('foot.' + s, (0, 0, 0))
        p['foot.' + s] = (f[0] - th[0] - sh[0], f[1], f[2])
    return p


def lift(x):
    return max(0.0, x) ** 1.5


def walk(f, n=16):
    """Heavy in-place stride, left leg first. Feet stay level and the hips
    drop at each footfall so the planted foot stays on the ground."""
    p = 2 * math.pi * (f - 1) / n
    s, c = math.sin(p), math.cos(p)
    return flat_feet({
        'loc': (0, 0, -0.0155 * (1 - math.cos(2 * p))),
        'thigh.L': (-24 * s - 30 * lift(c), 0, 0),
        'shin.L': (65 * lift(c), 0, 0),
        'thigh.R': (24 * s - 30 * lift(-c), 0, 0),
        'shin.R': (65 * lift(-c), 0, 0),
        'body': (4, -9 * c, 7 * s),
        'head': (0, 7 * c, -6 * s),
        'upperarm.L': (22 * s, 0, 0),
        'forearm.L': (-10 * lift(-s), 0, 0),
        'upperarm.R': (-6 * s, 0, 0),
    })


def keyed(keys, n):
    """Frames 1..n from (frame, pose) key poses, smoothstep between them."""
    out = []
    for f in range(1, n + 1):
        for (fa, a), (fb, b) in zip(keys, keys[1:]):
            if fa <= f <= fb:
                out.append(flat_feet(blend(a, b, (f - fa) / (fb - fa) if fb > fa else 0)))
                break
    return out


def bake(name, poses):
    old = bpy.data.actions.get(name)
    if old:
        bpy.data.actions.remove(old)
    act = bpy.data.actions.new(name)
    act.use_fake_user = True
    RIG.animation_data_create()
    RIG.animation_data.action = act
    for f, pose in enumerate(poses, 1):
        apply(pose)
        for pb in RIG.pose.bones:
            pb.keyframe_insert('rotation_quaternion', frame=f)
            pb.keyframe_insert('location', frame=f)
    return act


HIT = [
    (1, {}),
    (3, {'loc': (0, 0.10, -0.02), 'body': (-20, 0, 8), 'head': (-18, 0, -10),
         'upperarm.L': (0, -40, 0), 'forearm.L': (0, -20, 0), 'upperarm.R': (0, 25, 0),
         'thigh.L': (10, 0, 0), 'thigh.R': (18, 0, 0), 'shin.R': (20, 0, 0)}),
    (6, {'loc': (0, 0.12, -0.04), 'body': (-8, 0, 4), 'head': (10, 0, 6),
         'upperarm.L': (0, -20, 0), 'thigh.R': (12, 0, 0), 'shin.R': (10, 0, 0)}),
    (9, {'loc': (0, 0.06, -0.01), 'body': (6, 0, 0), 'head': (4, 0, 0)}),
    (12, {}),
]

CROUCH = {'thigh.L': (-18, 0, 0), 'shin.L': (32, 0, 0), 'thigh.R': (-18, 0, 0), 'shin.R': (32, 0, 0)}
# Club held high and tipped back, still above the head from the front.
WIND = dict(CROUCH, loc=(0, 0.04, -0.04), body=(-12, 0, -8), head=(-8, 0, 5),
            **{'upperarm.R': (0, 50, 0), 'forearm.R': (0, -35, 0), 'hand.R': (0, -20, 0),
               'upperarm.L': (0, -30, 0)})
SMASH = {'loc': (0, -0.10, -0.08), 'body': (28, 0, 14), 'head': (12, 0, -5),
         'upperarm.R': (100, 30, 0), 'forearm.R': (20, 0, 0), 'upperarm.L': (-10, -25, 0),
         'thigh.L': (-45, 0, 0), 'shin.L': (45, 0, 0), 'thigh.R': (12, 0, 0), 'shin.R': (30, 0, 0)}
CHARGE = [
    (1, {}),
    (4, {'loc': (0, 0.02, 0), 'body': (-6, 0, -4), 'head': (-4, 0, 3),
         'upperarm.R': (0, 30, 0), 'forearm.R': (0, -20, 0), 'upperarm.L': (0, -20, 0)}),
    (6, WIND),
    (14, WIND),
    (16, SMASH),
    (19, SMASH),
    (24, {}),
]


def charge():
    """CHARGE key poses, shaking with effort while the club is held up."""
    out = keyed(CHARGE, 24)
    for f in range(7, 15):
        p = out[f - 1]
        k = 1 if f % 2 else -1
        b = p['body']
        p['body'] = (b[0], b[1] + 2.5 * k, b[2])
        x, y, z = p['loc']
        p['loc'] = (x + 0.012 * k, y, z)
    return out


TAKES = {
    'ONI-WALK': [walk(f) for f in range(1, 17)],
    'ONI-HIT': keyed(HIT, 12),
    'ONI-CHARGE': charge(),
}


def bake_all():
    for name, poses in TAKES.items():
        bake(name, poses)
