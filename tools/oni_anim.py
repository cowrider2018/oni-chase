"""Key the standing oni's takes in Blender (oni_v7_head.blend).

Paste into Blender (it uses bpy and mathutils
only). Each take is a list of key poses; frames between them are smoothstep
blends, and every frame is keyed so the action plays back exactly as computed.

A pose gives, per bone, a rotation in degrees about the world X, Y, Z axes
(applied in that order), or a world-space Quaternion, on top of the
parent's. Feet are always levelled, whatever the legs do. The head is the
body, so the head bone (which carries the horns) is never turned on its own.
The root bone also takes a location offset in metres (world axes). The oni faces -Y (towards the camera):
+X tilts a bone's top towards the camera and swings a hanging limb backwards;
+Y tilts a top towards +X (the oni's left).
"""
import math

import bpy
from mathutils import Euler, Quaternion, Vector

RIG = bpy.data.objects['OniRig']
LEG = 0.355               # hip joint to ankle, metres


def world(rot):
    """World rotation matrix of a pose entry: XYZ degrees, or a Quaternion."""
    if isinstance(rot, Quaternion):
        return rot.to_matrix()
    return Euler([math.radians(a) for a in rot], 'XYZ').to_matrix()


def apply(pose):
    """Pose the rig. Each foot is levelled against its thigh and shin, so it
    stays flat (and facing forward) whatever the leg does."""
    rots = {pb.name: world(pose.get(pb.name, (0, 0, 0))) for pb in RIG.pose.bones}
    for s in 'LR':
        leg = rots['thigh.' + s] @ rots['shin.' + s]
        rots['foot.' + s] = leg.inverted() @ rots['foot.' + s]
    for pb in RIG.pose.bones:
        rest = pb.bone.matrix_local.to_3x3()
        pb.rotation_mode = 'QUATERNION'
        pb.rotation_quaternion = (rest.inverted() @ rots[pb.name] @ rest).to_quaternion()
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


def crouch(a, up=0.0, y=0.0, **pose):
    """Both knees bent `a` degrees with the feet on the ground, lifted `up`
    metres off it (a jump) and moved `y` metres forward/back. Other bones
    come in `pose`."""
    drop = LEG * (1 - math.cos(math.radians(a)))
    out = {'loc': (0, y, up - drop)}
    for s in 'LR':
        out['thigh.' + s] = (-a, 0, 0)
        out['shin.' + s] = (2 * a, 0, 0)
    out.update(pose)
    return out


THIGH, SHIN = 0.196, 0.155   # hip to knee, knee to ankle, metres
SPLAY = 30                  # each leg swings this far outwards of straight ahead
STRIDE = 35                 # thigh swing either side of vertical, degrees
KNEE = 80                   # knee bend at the middle of the swing, degrees


def walk(f, n=16):
    """Heavy in-place walk, left leg first. Each thigh swings forward and back
    in a plane turned SPLAY degrees outwards; the knee bends while the thigh
    comes forward and is straight while it pushes back on the ground. The hips
    sit so the deeper leg's foot is on the ground; the feet stay level."""
    p = 2 * math.pi * (f - 1) / n
    out, depth = {}, []
    sp = math.radians(SPLAY)
    for s, sx, q in (('L', 1, p), ('R', -1, p + math.pi)):
        th = STRIDE * math.cos(q)                    # forward +, falls while planted
        k = KNEE * max(0.0, -math.sin(q))            # bent only while swinging forward
        axis = Vector((-math.cos(sp), -math.sin(sp) * sx, 0))
        out['thigh.' + s] = Quaternion(axis, math.radians(th))
        out['shin.' + s] = Quaternion(axis, math.radians(-k))
        depth.append(THIGH * math.cos(math.radians(th)) + SHIN * math.cos(math.radians(th - k)))
    s, c = math.sin(p), math.cos(p)
    plant = 1 if s > 0 else -1                       # +1 while the left foot is down
    out.update({
        'loc': (0, 0, max(depth) - LEG),
        'body': (6, 8 * plant * abs(s), 5 * c),
        'upperarm.L': (25 * c, 0, 0),         # against the left leg
        'forearm.L': (-15 * max(0.0, -c), 0, 0),
        'upperarm.R': (-6 * c, 0, 0),
    })
    return out


def keyed(keys, n):
    """Frames 1..n from (frame, pose) key poses, smoothstep between them."""
    out = []
    for f in range(1, n + 1):
        for (fa, a), (fb, b) in zip(keys, keys[1:]):
            if fa <= f <= fb:
                out.append(blend(a, b, (f - fa) / (fb - fa) if fb > fa else 0))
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
    (3, {'loc': (0, 0.10, -0.02), 'body': (-20, 0, 8),
         'upperarm.L': (0, -40, 0), 'forearm.L': (0, -20, 0), 'upperarm.R': (0, 25, 0),
         'thigh.L': (10, 0, 0), 'thigh.R': (18, 0, 0), 'shin.R': (20, 0, 0)}),
    (6, {'loc': (0, 0.12, -0.04), 'body': (-8, 0, 4),
         'upperarm.L': (0, -20, 0), 'thigh.R': (12, 0, 0), 'shin.R': (10, 0, 0)}),
    (9, {'loc': (0, 0.06, -0.01), 'body': (6, 0, 0)}),
    (12, {}),
]


def arm(base, **bones):
    """`base` with some bones replaced (names with dots go in `bones` as
    upperarm_R etc.)."""
    out = dict(base)
    for k, v in bones.items():
        out[k.replace('_', '.')] = v
    return out


# The jumping chop, timed on the hero's CHARGE-V: frames 1-9 sink into a
# crouch while the club rises and winds round behind the head, 10-14 leap
# and arch back, 15-17 fold into the chop on the way down, 18 lands hard
# with the club on the ground, 19-24 stand back up.
# COIL holds the club over the head, tipped up towards the oni's left at
# about 45 degrees (the hero's CHARGE-V blade, mirrored for the front view).
COIL = {'upperarm.R': (15, 100, 0), 'forearm.R': (0, -90, 0),
        'upperarm.L': (0, -30, 0), 'forearm.L': (0, -20, 0)}
DEEP = arm(COIL, forearm_R=(-15, -95, 0))
CHOP = {'upperarm.R': (115, 25, 0), 'forearm.R': (25, 0, 0), 'hand.R': (10, 0, 0),
        'upperarm.L': (-20, -20, 0)}
CHARGE = [
    (1, {}),
    (4, crouch(25, body=(8, 0, -4),
               **arm({}, upperarm_R=(8, 55, 0), forearm_R=(0, -45, 0)))),
    (7, crouch(48, body=(16, 0, -12), **COIL)),
    (9, crouch(55, body=(18, 0, -16), **DEEP)),
    (10, crouch(45, 0.02, body=(12, 0, -14), **DEEP)),
    # The forearm tips forward as the body arches, so the club stays up over
    # the big head instead of disappearing behind it.
    (12, crouch(30, 0.30, body=(-8, 0, -10),
                **arm(DEEP, upperarm_R=(0, 105, 0), forearm_R=(15, -95, 0),
                      upperarm_L=(0, -45, 0)))),
    (14, crouch(35, 0.38, body=(-14, 0, -6),
                **arm(DEEP, upperarm_R=(0, 105, 0), forearm_R=(30, -95, 0),
                      upperarm_L=(0, -50, 0)))),
    (15, crouch(30, 0.32, body=(6, 0, 6),
                **arm({}, upperarm_R=(60, 80, 0), forearm_R=(0, -50, 0),
                      upperarm_L=(-10, -35, 0)))),
    (16, crouch(20, 0.20, -0.04, body=(26, 0, 12), **CHOP)),
    (17, crouch(25, 0.07, -0.08, body=(32, 0, 14), **CHOP)),
    (18, crouch(62, 0.0, -0.10, body=(38, 0, 14), **CHOP)),
    (20, crouch(55, 0.0, -0.10, body=(34, 0, 12), **CHOP)),
    (24, {}),
]

TAKES = {
    'ONI-WALK': [walk(f) for f in range(1, 17)],
    'ONI-HIT': keyed(HIT, 12),
    'ONI-CHARGE': keyed(CHARGE, 24),
}


def bake_all():
    for name, poses in TAKES.items():
        bake(name, poses)
