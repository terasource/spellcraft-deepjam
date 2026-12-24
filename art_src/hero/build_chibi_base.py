"""Low-poly chibi base mesh generator for SpellCraft.

Conventions (see art_src/README.md & docs/contracts.md):
- Scale: 1 unit = 1 meter (default height = 1.40 m matching Player CapsuleShape3D; pass --height 1.0 for unit scale).
- Orientation: Faces +Y in Blender so standard glTF 2.0 (+Y Up) export lands facing -Z (Vector3.FORWARD) in Godot 4,
  with character's right arm at +X and left arm at -X, and root pivot (0, 0, 0) centered between the feet on Z=0.
- Structure:
  - ChibiBaseMesh: watertight low-poly body including chibi nose/muzzle side profile & single-point tapered legs.
  - ChibiEyes: separate slightly-detached 3D relief eye prisms (easy to move, scale/blink, or tweak independently).

Usage:
    blender -b --factory-startup --disable-autoexec --python-exit-code 1 -P build_chibi_base.py -- chibi_base.blend [--height 1.40]
"""
import argparse
import sys
from pathlib import Path
import bpy
import bmesh
from mathutils import Vector
from mathutils.bvhtree import BVHTree


def srgb_to_linear(c: float) -> float:
    return c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4


def srgb_tuple(r: int, g: int, b: int):
    return (srgb_to_linear(r / 255.0), srgb_to_linear(g / 255.0), srgb_to_linear(b / 255.0))


def make_material(name: str, rgb255: tuple[int, int, int], rough: float = 0.82, spec: float = 0.10):
    lin = srgb_tuple(*rgb255)
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*lin, 1.0)
    mat.metallic = 0.0
    mat.roughness = rough
    bsdf = mat.node_tree.nodes.get("Principled BSDF") if mat.node_tree else None
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (*lin, 1.0)
        bsdf.inputs["Metallic"].default_value = 0.0
        bsdf.inputs["Roughness"].default_value = rough
        if "Specular IOR Level" in bsdf.inputs:
            bsdf.inputs["Specular IOR Level"].default_value = spec
    return mat


def build_body_bmesh(height: float = 1.40, godot_neg_z_forward: bool = True) -> bmesh.types.BMesh:
    bm = bmesh.new()
    verts: dict[str, bmesh.types.BMVert] = {}

    rot = -1.0 if godot_neg_z_forward else 1.0

    def to_co(x: float, y: float, z: float) -> tuple[float, float, float]:
        return (rot * x * height, rot * y * height, z * height)

    def add_c(key: str, y: float, z: float):
        verts[key] = bm.verts.new(to_co(0.0, y, z))

    def add_pair(key: str, x: float, y: float, z: float):
        verts[f"{key}_R"] = bm.verts.new(to_co(+x, y, z))
        verts[f"{key}_L"] = bm.verts.new(to_co(-x, y, z))

    # --- 1. HEAD VERTICES (with chibi concave eye-bridge & lower nose/muzzle apex) ---
    add_c("H_apex", +0.018, 1.000)

    add_c("R1_F0", -0.116, 0.964)
    add_pair("R1_S1", 0.133, -0.032, 0.964)
    add_pair("R1_S2", 0.133, +0.068, 0.964)
    add_c("R1_B0", +0.144, 0.962)

    add_c("R2_F0", -0.182, 0.872)
    add_pair("R2_F1", 0.118, -0.142, 0.868)
    add_pair("R2_S1", 0.184, -0.048, 0.856)
    add_pair("R2_S2", 0.204, +0.056, 0.855)
    add_pair("R2_B1", 0.154, +0.177, 0.860)
    add_c("R2_B0", +0.218, 0.862)

    add_c("R3_F0", -0.188, 0.774)
    add_pair("R3_F1", 0.132, -0.134, 0.768)
    add_pair("R3_S1", 0.185, -0.046, 0.730)
    add_pair("E_TF", 0.196, +0.002, 0.728)
    add_pair("R3_S2", 0.204, +0.054, 0.728)
    add_pair("R3_B1", 0.154, +0.185, 0.728)
    add_c("R3_B0", +0.226, 0.728)

    # Concave eye-bridge dip & cute lower-face chibi nose/muzzle apex
    add_c("F_bridge", -0.173, 0.659)
    add_c("R4_F0", -0.189, 0.613)
    add_pair("R4_F1", 0.150, -0.116, 0.602)
    add_pair("R4_S1", 0.174, -0.042, 0.620)
    add_pair("E_BF", 0.177, +0.002, 0.623)
    add_pair("R4_S2", 0.180, +0.050, 0.624)
    add_pair("R4_B1", 0.142, +0.138, 0.616)
    add_c("R4_B0", +0.174, 0.612)

    add_c("R5_F0", -0.158, 0.571)
    add_pair("R5_F1", 0.136, -0.096, 0.589)

    # --- 2. EARS ---
    add_pair("E_UF", 0.221, +0.030, 0.715)
    add_pair("E_UB", 0.219, +0.060, 0.713)
    add_pair("E_MF", 0.230, +0.042, 0.682)
    add_pair("E_MB", 0.228, +0.073, 0.680)
    add_pair("E_LF", 0.214, +0.026, 0.636)
    add_pair("E_LB", 0.212, +0.056, 0.636)

    # --- 3. NECK ---
    add_c("N1_F", -0.039, 0.560)
    add_pair("N1_S", 0.038, +0.002, 0.561)
    add_c("N1_B", +0.034, 0.560)

    add_c("N2_F", -0.045, 0.540)
    add_pair("N2_S", 0.046, +0.003, 0.541)
    add_c("N2_B", +0.040, 0.540)

    # --- 4. TORSO & ARMS ---
    add_c("T1_F0", -0.072, 0.500)
    add_pair("S_top", 0.104, 0.000, 0.517)
    add_pair("S_uf", 0.103, -0.035, 0.502)
    add_pair("S_ub", 0.103, +0.035, 0.502)
    add_c("T1_B0", +0.052, 0.502)

    add_c("T2_F0", -0.098, 0.452)
    add_pair("S_front", 0.099, -0.055, 0.453)
    add_pair("S_bot", 0.106, +0.001, 0.422)
    add_pair("S_back", 0.099, +0.042, 0.453)
    add_c("T2_B0", +0.066, 0.450)

    add_pair("A1_top", 0.196, -0.002, 0.447)
    add_pair("A1_uf", 0.195, -0.034, 0.436)
    add_pair("A1_front", 0.194, -0.038, 0.405)
    add_pair("A1_bot", 0.188, -0.001, 0.388)
    add_pair("A1_back", 0.194, +0.034, 0.405)
    add_pair("A1_ub", 0.195, +0.032, 0.436)

    add_pair("A2_top", 0.286, -0.003, 0.375)
    add_pair("A2_uf", 0.283, -0.016, 0.371)
    add_pair("A2_front", 0.279, -0.018, 0.363)
    add_pair("A2_bot", 0.274, -0.003, 0.358)
    add_pair("A2_back", 0.279, +0.012, 0.363)
    add_pair("A2_ub", 0.283, +0.010, 0.371)

    add_c("T3_F0", -0.120, 0.346)
    add_pair("T3_F1", 0.106, -0.074, 0.352)
    add_pair("T3_S", 0.121, 0.000, 0.355)
    add_pair("T3_B1", 0.106, +0.037, 0.352)
    add_c("T3_B0", +0.063, 0.354)

    # --- 5. PELVIS, CROTCH & SINGLE-POINT LEGS (matching Timuçin's leg topology) ---
    add_c("P_F0", -0.129, 0.190)
    add_pair("P_F1", 0.146, -0.066, 0.210)
    add_pair("P_S", 0.165, -0.004, 0.217)
    add_pair("P_B1", 0.146, +0.058, 0.213)
    add_c("P_B0", +0.094, 0.210)

    add_pair("L_FI", 0.052, -0.082, 0.160)
    add_pair("L_I", 0.031, -0.004, 0.155)
    add_pair("L_BI", 0.052, +0.058, 0.162)
    add_pair("F_tip", 0.107, 0.000, 0.000)

    def side_name(base: str, s: str) -> str:
        return f"{base}_{s}" if f"{base}_{s}" in verts else base

    def f(*names: str):
        bm.faces.new([verts[n] for n in names])

    def f_sym(*names: str):
        r_names = [side_name(n, "R") for n in names]
        l_names = [side_name(n, "L") for n in reversed(names)]
        bm.faces.new([verts[n] for n in r_names])
        bm.faces.new([verts[n] for n in l_names])

    f_sym("H_apex", "R1_F0", "R1_S1")
    f_sym("H_apex", "R1_S1", "R1_S2")
    f_sym("H_apex", "R1_S2", "R1_B0")

    f_sym("R1_F0", "R2_F0", "R2_F1")
    f_sym("R1_F0", "R2_F1", "R1_S1")
    f_sym("R1_S1", "R2_F1", "R2_S1")
    f_sym("R1_S1", "R2_S1", "R2_S2", "R1_S2")
    f_sym("R1_S2", "R2_S2", "R2_B1")
    f_sym("R1_B0", "R1_S2", "R2_B1", "R2_B0")

    f_sym("R2_F0", "R3_F0", "R3_F1", "R2_F1")
    f_sym("R2_F1", "R3_F1", "R3_S1", "R2_S1")
    f_sym("R2_S1", "R3_S1", "E_TF")
    f_sym("R2_S1", "E_TF", "R3_S2", "R2_S2")
    f_sym("R2_S2", "R3_S2", "R3_B1", "R2_B1")
    f_sym("R2_B1", "R3_B1", "R3_B0", "R2_B0")

    # Main face with chibi bridge dip & nose/muzzle apex
    f_sym("R3_F0", "F_bridge", "R3_F1")
    f_sym("R3_F1", "F_bridge", "R4_F1")
    f_sym("F_bridge", "R4_F0", "R4_F1")
    f_sym("R3_F1", "R4_F1", "R4_S1", "R3_S1")
    f_sym("R3_S1", "R4_S1", "E_BF", "E_TF")
    f_sym("R3_S2", "R4_S2", "R4_B1", "R3_B1")
    f_sym("R3_B1", "R4_B1", "R4_B0", "R3_B0")

    f_sym("E_TF", "E_BF", "E_LF", "E_MF")
    f_sym("E_TF", "E_MF", "E_UF")
    f_sym("E_TF", "E_UF", "E_UB", "R3_S2")
    f_sym("E_UF", "E_MF", "E_MB", "E_UB")
    f_sym("E_MF", "E_LF", "E_LB", "E_MB")
    f_sym("E_BF", "R4_S2", "E_LB", "E_LF")
    f_sym("R3_S2", "E_UB", "E_MB", "R4_S2")
    f_sym("R4_S2", "E_MB", "E_LB")

    f_sym("R4_F0", "R5_F0", "R5_F1", "R4_F1")
    f_sym("R4_F1", "R5_F1", "R4_S1")
    f_sym("R5_F0", "N1_F", "N1_S", "R5_F1")
    f_sym("R5_F1", "N1_S", "R4_S1")
    f_sym("R4_S1", "N1_S", "E_BF")
    f_sym("E_BF", "N1_S", "R4_S2")
    f_sym("R4_S2", "N1_S", "R4_B1")
    f_sym("R4_B1", "N1_S", "N1_B", "R4_B0")

    f_sym("N1_F", "N2_F", "N2_S", "N1_S")
    f_sym("N1_S", "N2_S", "N2_B", "N1_B")

    f_sym("N2_F", "T1_F0", "S_uf", "N2_S")
    f_sym("N2_S", "S_uf", "S_top")
    f_sym("N2_S", "S_top", "S_ub")
    f_sym("N2_B", "N2_S", "S_ub", "T1_B0")
    f_sym("T1_F0", "T2_F0", "S_front", "S_uf")
    f_sym("T1_B0", "S_ub", "S_back", "T2_B0")

    f_sym("S_top", "S_uf", "A1_uf", "A1_top")
    f_sym("S_uf", "S_front", "A1_front", "A1_uf")
    f_sym("S_front", "S_bot", "A1_bot", "A1_front")
    f_sym("S_bot", "S_back", "A1_back", "A1_bot")
    f_sym("S_back", "S_ub", "A1_ub", "A1_back")
    f_sym("S_ub", "S_top", "A1_top", "A1_ub")

    f_sym("A1_top", "A1_uf", "A2_uf", "A2_top")
    f_sym("A1_uf", "A1_front", "A2_front", "A2_uf")
    f_sym("A1_front", "A1_bot", "A2_bot", "A2_front")
    f_sym("A1_bot", "A1_back", "A2_back", "A1_bot")
    f_sym("A1_back", "A1_ub", "A2_ub", "A2_back")
    f_sym("A1_ub", "A1_top", "A2_top", "A2_ub")

    f_sym("A2_top", "A2_uf", "A2_front", "A2_bot")
    f_sym("A2_top", "A2_bot", "A2_back", "A2_ub")

    f_sym("T2_F0", "T3_F0", "T3_F1", "S_front")
    f_sym("S_front", "T3_F1", "T3_S", "S_bot")
    f_sym("S_bot", "T3_S", "T3_B1", "S_back")
    f_sym("S_back", "T3_B1", "T3_B0", "T2_B0")

    f_sym("T3_F0", "P_F0", "P_F1", "T3_F1")
    f_sym("T3_F1", "P_F1", "P_S", "T3_S")
    f_sym("T3_S", "P_S", "P_B1", "T3_B1")
    f_sym("T3_B1", "P_B1", "P_B0", "T3_B0")

    # Crotch gusset & 6-triangle single-point legs
    f_sym("P_F0", "L_FI", "P_F1")
    f("P_F0", "L_FI_L", "L_FI_R")
    f("L_I_L", "L_I_R", "L_FI_R", "L_FI_L")
    f_sym("P_B0", "P_B1", "L_BI")
    f("L_BI_L", "P_B0", "L_BI_R")
    f("L_I_L", "L_BI_L", "L_BI_R", "L_I_R")

    f_sym("P_S", "P_F1", "F_tip")
    f_sym("P_F1", "L_FI", "F_tip")
    f_sym("L_FI", "L_I", "F_tip")
    f_sym("L_I", "L_BI", "F_tip")
    f_sym("L_BI", "P_B1", "F_tip")
    f_sym("P_B1", "P_S", "F_tip")

    bm.verts.ensure_lookup_table()
    bm.faces.ensure_lookup_table()
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def build_eyes_object(
    body_bm: bmesh.types.BMesh,
    dark_mat: bpy.types.Material,
    mint_mat: bpy.types.Material,
    height: float = 1.40,
    godot_neg_z_forward: bool = True,
) -> bpy.types.Object:
    """Create separate ChibiEyes object with subtle 3D prism relief and slight hover gap."""
    bvh = BVHTree.FromBMesh(body_bm)

    x_in, x_out = 0.0820 * height, 0.1075 * height
    z_top, z_mid, z_bot = 0.7040 * height, 0.6340 * height, 0.6064 * height
    gap = (0.0022 / 1.40) * height
    thickness = (0.0032 / 1.40) * height
    fwd_sign = 1.0 if godot_neg_z_forward else -1.0

    def bound_skin_y(x: float) -> float:
        ys = []
        for z in (z_top, 0.5 * (z_top + z_mid), z_mid, 0.5 * (z_mid + z_bot), z_bot):
            loc, *_ = bvh.ray_cast(Vector((x, fwd_sign * 2.5 * height, z)), Vector((0.0, -fwd_sign, 0.0)))
            if loc is None:
                raise RuntimeError(f"Eye raycast missed face at x={x}, z={z}")
            ys.append(loc.y)
        return max(ys) if fwd_sign > 0 else min(ys)

    y_back_in = bound_skin_y(x_in) + fwd_sign * gap
    y_back_out = bound_skin_y(x_out) + fwd_sign * gap
    eye_pivot = Vector((0.0, 0.5 * (y_back_in + y_back_out) + 0.5 * fwd_sign * thickness, 0.5 * (z_top + z_bot)))

    ebm = bmesh.new()
    for sign in (+1.0, -1.0):
        if sign > 0:
            xa, xb = x_in, x_out
            yba, ybb = y_back_in, y_back_out
        else:
            xa, xb = -x_out, -x_in
            yba, ybb = y_back_out, y_back_in
        yfa, yfb = yba + fwd_sign * thickness, ybb + fwd_sign * thickness

        def ev(x: float, y: float, z: float):
            return ebm.verts.new(Vector((x, y, z)) - eye_pivot)

        ftl, ftr = ev(xa, yfa, z_top), ev(xb, yfb, z_top)
        fml, fmr = ev(xa, yfa, z_mid), ev(xb, yfb, z_mid)
        fbl, fbr = ev(xa, yfa, z_bot), ev(xb, yfb, z_bot)

        btl, btr = ev(xa, yba, z_top), ev(xb, ybb, z_top)
        bml, bmr = ev(xa, yba, z_mid), ev(xb, ybb, z_mid)
        bbl, bbr = ev(xa, yba, z_bot), ev(xb, ybb, z_bot)

        dark_faces = [
            ebm.faces.new([ftl, ftr, fmr, fml]),
            ebm.faces.new([btr, btl, bml, bmr]),
            ebm.faces.new([btl, btr, ftr, ftl]),
            ebm.faces.new([btl, ftl, fml, bml]),
            ebm.faces.new([ftr, btr, bmr, fmr]),
        ]
        for df in dark_faces:
            df.material_index = 0
            df.smooth = False

        mint_faces = [
            ebm.faces.new([fml, fmr, fbr, fbl]),
            ebm.faces.new([bmr, bml, bbl, bbr]),
            ebm.faces.new([fbl, fbr, bbr, bbl]),
            ebm.faces.new([bml, fml, fbl, bbl]),
            ebm.faces.new([fmr, bmr, bbr, fbr]),
        ]
        for mf in mint_faces:
            mf.material_index = 1
            mf.smooth = False

    bmesh.ops.recalc_face_normals(ebm, faces=ebm.faces)
    if any(not e.is_manifold for e in ebm.edges):
        raise RuntimeError("Eye mesh has non-manifold edges!")

    eye_me = bpy.data.meshes.new("ChibiEyes")
    ebm.to_mesh(eye_me)
    ebm.free()
    eye_me.materials.append(dark_mat)
    eye_me.materials.append(mint_mat)
    eye_me.calc_loop_triangles()

    eye_obj = bpy.data.objects.new("ChibiEyes", eye_me)
    eye_obj.location = eye_pivot
    return eye_obj


def main():
    cli = argparse.ArgumentParser()
    cli.add_argument("out", type=Path)
    cli.add_argument("--height", type=float, default=1.40)
    cli.add_argument("--blender-neg-y", action="store_true", help="Face -Y in Blender instead of +Y (Godot -Z)")
    args = cli.parse_args(sys.argv[sys.argv.index("--") + 1 :])

    out = args.out.resolve()
    out.parent.mkdir(parents=True, exist_ok=True)
    if out.exists():
        out.unlink()

    bpy.ops.wm.read_factory_settings(use_empty=True)

    skin_mat = make_material("Skin", (252, 220, 202), rough=0.82, spec=0.10)
    eye_dark_mat = make_material("EyeDark", (72, 52, 50), rough=0.88, spec=0.04)
    eye_mint_mat = make_material("EyeMint", (134, 184, 152), rough=0.76, spec=0.06)

    godot_fwd = not args.blender_neg_y
    bm = build_body_bmesh(height=args.height, godot_neg_z_forward=godot_fwd)
    if any(not e.is_manifold for e in bm.edges):
        raise RuntimeError("Body mesh has non-manifold edges!")

    for face in bm.faces:
        face.material_index = 0
        face.smooth = False

    eye_obj = build_eyes_object(bm, eye_dark_mat, eye_mint_mat, height=args.height, godot_neg_z_forward=godot_fwd)

    mesh_data = bpy.data.meshes.new("ChibiBaseMesh")
    bm.to_mesh(mesh_data)
    bm.free()
    mesh_data.materials.append(skin_mat)
    mesh_data.calc_loop_triangles()

    body_obj = bpy.data.objects.new("ChibiBaseMesh", mesh_data)
    bpy.context.collection.objects.link(body_obj)
    bpy.context.collection.objects.link(eye_obj)
    bpy.context.view_layer.objects.active = body_obj

    print(
        f"BUILT: body_tris={len(mesh_data.loop_triangles)}, eye_tris={len(eye_obj.data.loop_triangles)}, "
        f"total_tris={len(mesh_data.loop_triangles) + len(eye_obj.data.loop_triangles)}"
    )
    bpy.ops.wm.save_as_mainfile(filepath=str(out))
    print(f"SAVED: {out}")


if __name__ == "__main__":
    main()
