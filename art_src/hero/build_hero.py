"""Run in Blender 4.5 with --background --python build_hero.py."""
from pathlib import Path
from math import sin, cos, tau
import bpy
import bmesh
from mathutils import Euler

here = Path(__file__).resolve().parent
bpy.ops.wm.open_mainfile(filepath=str(here / "chibi_base.blend"))
scene = bpy.context.scene
scene.render.fps = 30
body = bpy.data.objects["ChibiBaseMesh"]
eyes = bpy.data.objects["ChibiEyes"]
# Add a knee ring to the tapered legs without changing the rest silhouette.
bm = bmesh.new()
bm.from_mesh(body.data)
edges = [e for e in bm.edges if min(v.co.z for v in e.verts) < .01]
bmesh.ops.subdivide_edges(bm, edges=edges, cuts=1)
bm.to_mesh(body.data)
bm.free()
bpy.ops.object.select_all(action='DESELECT')
rig = bpy.data.objects.new('HeroRig', bpy.data.armatures.new('Hero'))
scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig
rig.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
bones = rig.data.edit_bones


def bone(name, head, tail, parent=None):
    b = bones.new(name)
    b.head, b.tail = head, tail
    if parent:
        b.parent = bones[parent]


bone('hips', (0, 0, .27), (0, 0, .46))
bone('spine', (0, 0, .46), (0, 0, .76), 'hips')
bone('head', (0, 0, .76), (0, 0, 1.34), 'spine')
for s, side in [(1, 'r'), (-1, 'l')]:
    wrist = (.388*s, .004, .513)
    elbow = (.27*s, 0, .59)
    knee = (.15*s, .012, .14)
    bone('upper_'+side, (.14*s, 0, .68), elbow, 'spine')
    bone('forearm_'+side, elbow, wrist, 'upper_'+side)
    bone('hand_'+side, wrist, (.42*s, 0, .49), 'forearm_'+side)
    bone('thigh_'+side, (.14*s, 0, .28), knee, 'hips')
    bone('shin_'+side, knee, (.15*s, 0, 0), 'thigh_'+side)
bpy.ops.object.mode_set(mode='OBJECT')
for obj in [body, eyes]:
    obj.parent = rig
    obj.modifiers.new('Skin', 'ARMATURE').object = rig
    groups = {b.name: obj.vertex_groups.new(name=b.name) for b in rig.data.bones}
    for v in obj.data.vertices:
        x, y, z = v.co
        side = 'r' if x > 0 else 'l'
        x = abs(x)
        if obj == eyes or z > .77:
            weights = {'head': 1}
        elif x > .24:
            weights = {'hand_'+side: 1} if x > .35 else {'upper_'+side: .48, 'forearm_'+side: .52}
        elif z > .55 and x > .125:
            weights = {'upper_'+side: .55, 'spine': .45}
        elif z > .4:
            weights = {'spine': 1}
        elif z < .05:
            weights = {'shin_'+side: 1}
        elif z < .17:
            weights = {'shin_'+side: .5, 'thigh_'+side: .5}
        elif x > .025:
            weights = {'thigh_'+side: .65, 'hips': .35}
        else:
            weights = {'hips': 1}
        for name, w in weights.items():
            groups[name].add([v.index], w, 'REPLACE')

rig.animation_data_create()
for clip, duration in [('idle', 60), ('run', 18), ('staff_hit', 12)]:
    action = bpy.data.actions.new(clip)
    action.use_fake_user = True
    rig.animation_data.action = action
    for f in range(duration+1):
        t = tau*f/duration
        rotations = {'spine': (.035*sin(t), 0, 0), 'head': (-.022*sin(t), 0, 0)}
        lift = 0
        if clip == 'run':
            lift = .035*sin(t)**2
            for side, s in [('r', 1), ('l', -1)]:
                rotations['thigh_'+side] = (.65*s*sin(t), 0, 0)
                rotations['shin_'+side] = (-.78*max(0, s*cos(t)), 0, 0)
                rotations['upper_'+side] = (-.48*s*sin(t), 0, 0)
                rotations['forearm_'+side] = (.33, 0, 0)
        if clip == 'staff_hit':
            # Frame 3 at 30 fps is AttackRunner's 100 ms contact.
            power = [0, -.38, .28, 1, 1.04, 1, .86, .67, .47, .26, .12, .04, 0][f]
            rotations = {'spine': (-.13*power, 0, .32*power),
                         'upper_r': (.68*power, 0, .48*power),
                         'forearm_r': (.46*power, 0, .32*power),
                         'hand_r': (-2.7*power, 0, 0)}
        for p in rig.pose.bones:
            q = p.bone.matrix_local.to_quaternion()
            p.rotation_quaternion = q.inverted() @ Euler(rotations.get(p.name, (0, 0, 0))).to_quaternion() @ q
            p.keyframe_insert('rotation_quaternion', frame=f)
        root = rig.pose.bones['hips']
        root.location.y = lift
        root.keyframe_insert('location', frame=f)
    rig.animation_data.action = None
scene.frame_start, scene.frame_end = 0, 60
scene.frame_set(0)
rig.animation_data.action = bpy.data.actions['idle']
bpy.ops.wm.save_as_mainfile(filepath=str(here / "hero.blend"))
bpy.ops.export_scene.gltf(filepath=str(here.parents[1] / 'game/art/hero/hero.glb'),
                          export_format='GLB', export_animation_mode='ACTIONS',
                          export_frame_range=False, export_force_sampling=True)
