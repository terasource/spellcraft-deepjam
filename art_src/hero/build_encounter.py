"""Blender 4.5, run after build_hero.py. Add weapon clips, enemy and staff heads."""
from pathlib import Path
import bpy
from math import pi, sin, tau
from mathutils import Euler

here = Path(__file__).resolve().parent
art = here.parents[1] / 'game/art'


def export(path):
    bpy.ops.export_scene.gltf(filepath=str(art / path), export_format='GLB',
                              export_animation_mode='ACTIONS', export_frame_range=False,
                              export_force_sampling=True)


def animate(name, n, pose):
    old = bpy.data.actions.get(name)
    if old:
        bpy.data.actions.remove(old)
    action = bpy.data.actions.new(name)
    rig.animation_data.action = action
    action.use_fake_user = True
    for frame in range(n+1):
        angles, height = pose(frame)
        for p in rig.pose.bones:
            q = p.bone.matrix_local.to_quaternion()
            p.rotation_quaternion = q.inverted() @ Euler(angles.get(p.name, (0, 0, 0))).to_quaternion() @ q
            p.keyframe_insert('rotation_quaternion', frame=frame)
        hips = rig.pose.bones['hips']
        hips.location.y = height
        hips.keyframe_insert('location', frame=frame)
    rig.animation_data.action = None


def strike(frame):
    t = [0, -.24, .35, 1, 1.06, .97, .78, .58, .38, .21, .12, .05, 0][frame]
    twist = [.5, -.65, .06, .17][index]
    kick = [0, 0, 0, 0, .21, .23, .12, .06, 0, 0, 0, 0, 0][frame] if index == 3 else 0
    return {'spine': (-.12*t+kick, 0, twist*t),
            'upper_r': (.8*t, .14*t, .48*t),
            'forearm_r': (.42*t, 0, .38*t),
            'hand_r': ((-2.35 if index != 3 else -1.95)*t, 0, .1*t)}, .055*t if index == 2 else 0


bpy.ops.wm.open_mainfile(filepath=str(here / 'hero.blend'))
rig = bpy.data.objects['HeroRig']
for index, name in enumerate(['slash_1', 'slash_2', 'slash_3', 'cast']):
    animate(name, 12, strike)
rig.animation_data.action = bpy.data.actions['idle']
bpy.context.scene.frame_set(0)
bpy.ops.wm.save_as_mainfile(filepath=str(here / 'hero.blend'))
export('hero/hero.glb')


def material(name, color, metallic=0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1)
    mat.metallic = metallic
    mat.roughness = .38
    return mat


def finish(name, mat, bone=None):
    obj = bpy.context.object
    obj.name = name
    obj.data.materials.append(mat)
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    if bone:
        obj.parent = rig
        obj.modifiers.new('Skin', 'ARMATURE').object = rig
        obj.vertex_groups.new(name=bone).add(list(range(len(obj.data.vertices))), 1, 'REPLACE')


def taper(name, location, bottom, top, height, mat, bone=None, sides=8):
    bpy.ops.mesh.primitive_cone_add(vertices=sides, radius1=bottom, radius2=top,
                                    depth=height, location=location)
    finish(name, mat, bone)


def gem(name, location, scale, mat, bone=None):
    bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, location=location)
    bpy.context.object.scale = scale
    finish(name, mat, bone)


red = material('Vermilion', (.56, .045, .018))
iron = material('Iron', (.035, .066, .12), .52)
gold = material('Brass', (.94, .43, .07), .35)
steel = material('Silver', (.64, .76, .88), .45)
for obj in list(bpy.context.scene.objects):
    if obj != rig:
        bpy.data.objects.remove(obj, do_unlink=True)
rig.animation_data.action = None
for action in list(bpy.data.actions):
    bpy.data.actions.remove(action)
taper('Cuirass', (0, 0, .515), .33, .245, .55, red, 'spine')
taper('Hem', (0, 0, .26), .346, .33, .07, gold, 'hips')
taper('Gorget', (0, 0, .79), .24, .32, .09, gold, 'spine')
taper('Helmet', (0, 0, 1.09), .4, .32, .52, iron, 'head', 10)
taper('Crown', (0, 0, 1.37), .34, .12, .14, steel, 'head', 10)
taper('Brow', (0, 0, 1.2), .405, .38, .07, gold, 'head', 10)
gem('Crest', (0, -.055, 1.49), (.115, .39, .24), red, 'head')
for side, x in [('r', 1), ('l', -1)]:
    gem('Eye', (.12*x, .357, 1.07), (.095, .043, .044), gold, 'head')
    gem('Pauldron', (.265*x, 0, .67), (.19, .22, .17), iron, 'upper_'+side)
    gem('Glove', (.37*x, 0, .52), (.127, .13, .13), red, 'forearm_'+side)
    taper('Boot', (.149*x, 0, .14), .119, .09, .27, iron, 'shin_'+side)
taper('Hilt', (.407, .04, .51), .045, .04, .38, gold, 'hand_r')
gem('Cleaver', (.42, .04, .91), (.152, .07, .41), steel, 'hand_r')
animate('walk', 24, lambda i: ({'thigh_r': (.6*sin(i*tau/24), 0, 0),
                               'thigh_l': (-.6*sin(i*tau/24), 0, 0),
                               'upper_l': (.4*sin(i*tau/24), 0, 0)}, .034*sin(i*tau/24)**2))
animate('prepare', 20, lambda i: ({'upper_r': (i*.06, 0, 0), 'spine': (i*.012, 0, -.02*i)}, 0))
animate('hit', 14, lambda i: ({'upper_r': (max(0,1.2-.4*i), 0, .22), 'hand_r': (-1.45*sin(i*pi/14), 0, 0),
                              'spine': (-.4*sin(i*pi/14), 0, 0)}, 0))
animate('fall', 15, lambda i: ({'hips': (1.57*(i/15)**2, 0, 0)}, -.07*i/15))
rig.animation_data.action = bpy.data.actions['walk']
bpy.context.scene.frame_set(0)
bpy.ops.wm.save_as_mainfile(filepath=str(here / 'infantry.blend'))
export('enemies/infantry.glb')

for name in ('sword', 'mage'):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    gold = material('Brass', (.95, .49, .12), .35)
    core = material('Element', (.18, .72, 1))
    taper('Socket', (0, 0, .014), .065, .083, .12, gold)
    if name == 'sword':
        gem('Guard', (0, 0, .09), (.36, .085, .086), gold)
        taper('Blade', (0, 0, .32), .225, .19, .45, core, sides=4)
        taper('Point', (0, 0, .66), .19, 0, .23, core, sides=4)
    else:
        bpy.ops.mesh.primitive_torus_add(major_radius=.255, minor_radius=.047, major_segments=16,
                                         minor_segments=6, location=(0, 0, .30), rotation=(pi/2, 0, 0))
        finish('Halo', gold)
        gem('Crystal', (0, 0, .30), (.145, .145, .205), core)
    export('weapons/'+name+'_head.glb')
