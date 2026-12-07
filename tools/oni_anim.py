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


RUN_STRIDE = 50            # running: thighs swing further
RUN_KNEE = 110             # and knees fold higher
RUN_BOUNCE = 0.06          # hips rise this far (metres) between foot strikes
RUN_LEAN = 18              # the whole body tips forward, degrees


def run(f, n=12):
    """Fleeing run in place, for the side view of the 2D chase: the walk's
    leg cycle with a longer stride, higher knees and half the frames, the body
    tipped forward and bouncing up between foot strikes; the arms pump, the
    club hand swinging in step."""
    p = 2 * math.pi * (f - 1) / n
    out, depth = {}, []
    sp = math.radians(SPLAY)
    for s, sx, q in (('L', 1, p), ('R', -1, p + math.pi)):
        th = RUN_STRIDE * math.cos(q)
        k = RUN_KNEE * max(0.0, -math.sin(q))
        axis = Vector((-math.cos(sp), -math.sin(sp) * sx, 0))
        out['thigh.' + s] = Quaternion(axis, math.radians(th))
        out['shin.' + s] = Quaternion(axis, math.radians(-k))
        depth.append(THIGH * math.cos(math.radians(th)) + SHIN * math.cos(math.radians(th - k)))
    s, c = math.sin(p), math.cos(p)
    out.update({
        'loc': (0, 0, max(depth) - LEG + RUN_BOUNCE * abs(math.sin(2 * p))),
        'body': (RUN_LEAN, 0, 6 * c),
        'upperarm.L': (45 * c, 0, 0),
        'forearm.L': (-40, 0, 0),
        'upperarm.R': (-35 * c, 0, 0),
        'forearm.R': (-30, 0, 0),
    })
    return out


# Knocking a log back while running: the legs keep the run cycle; the club
# arm (the right, the side the 2D camera sees) winds forward and up (1-4),
# sweeps down and back past the hip (5-7, the log flies off at 7) and comes
# back to the run swing (8-12). The log itself is drawn by the game.
# Per key: frame, upper arm, forearm.
THROW_ARM = [
    (1, (-35, 0, 0), (-30, 0, 0)),
    (4, (100, 0, 0), (-40, 0, 0)),
    (7, (-80, 0, 0), (-10, 0, 0)),
    (9, (-60, 0, 0), (-30, 0, 0)),
    (12, (-35, 0, 0), (-30, 0, 0)),
]


def throw(f, n=12):
    out = run(f, n)
    for (a, ua, wa), (b, ub, wb) in zip(THROW_ARM, THROW_ARM[1:]):
        if a <= f <= b:
            t = (f - a) / (b - a)
            t = t * t * (3 - 2 * t)
            out['upperarm.R'] = tuple(x + (y - x) * t for x, y in zip(ua, ub))
            out['forearm.R'] = tuple(x + (y - x) * t for x, y in zip(wa, wb))
            break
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


# The jumping diagonal chop, timed on the hero's CHARGE-V: frames 1-9 sink
# into a crouch while the club rises over the right shoulder, tipped up and
# out to the oni's right; 10-14 leap and arch back; 15-17 chop diagonally on
# the way down, the club passing in front of the face (pointing at the camera
# at 16) to end low at the oni's left front; 18 lands hard; 19-24 stand up.
# Arm angles were solved by forward kinematics for each key's body pose, so
# the club points where the slash needs it and the fist stays off the face.
LEFT = {'upperarm.L': (0, -30, 0), 'forearm.L': (0, -20, 0)}
COIL = arm(LEFT, upperarm_R=(105, 15, -20), forearm_R=(-120, 100, 0))
DEEP = arm(LEFT, upperarm_R=(115, 20, -20), forearm_R=(-120, 100, 0))
AIR = arm(LEFT, upperarm_R=(140, 20, 0), forearm_R=(-120, 90, 0))
MID = {'upperarm.R': (150, 20, 60), 'forearm.R': (-110, 110, 0), 'upperarm.L': (-10, -35, 0)}
DOWN = {'upperarm.R': (135, -20, 90), 'forearm.R': (-125, 130, 0), 'upperarm.L': (-20, -20, 0)}
LAND = {'upperarm.R': (140, -20, 90), 'forearm.R': (-120, 120, 0), 'upperarm.L': (-20, -20, 0)}
CHARGE = [
    (1, {}),
    (4, crouch(25, body=(8, 0, -8),
               **arm({}, upperarm_R=(95, -15, 0), forearm_R=(-75, 60, 0)))),
    (7, crouch(48, body=(14, 0, -20), **COIL)),
    (9, crouch(55, body=(16, 0, -24), **DEEP)),
    (10, crouch(45, 0.02, body=(12, 0, -22), **DEEP)),
    (12, crouch(30, 0.30, body=(-8, 0, -18), **arm(AIR, upperarm_L=(0, -45, 0)))),
    (14, crouch(35, 0.38, body=(-12, 0, -14), **arm(AIR, upperarm_L=(0, -50, 0)))),
    (16, crouch(20, 0.20, -0.04, body=(20, 0, 5), **MID)),
    (17, crouch(25, 0.07, -0.08, body=(30, 0, 20), **DOWN)),
    (18, crouch(62, 0.0, -0.10, body=(38, 0, 25), **LAND)),
    (20, crouch(55, 0.0, -0.10, body=(34, 0, 22), **LAND)),
    (24, {}),
]

TAKES = {
    'ONI-WALK': [walk(f) for f in range(1, 17)],
    'ONI-HIT': keyed(HIT, 12),
    'ONI-CHARGE': keyed(CHARGE, 24),
    'ONI-RUN': [run(f) for f in range(1, 13)],
    'ONI-THROW': [throw(f) for f in range(1, 13)],
}


def bake_all():
    for name, poses in TAKES.items():
        bake(name, poses)
