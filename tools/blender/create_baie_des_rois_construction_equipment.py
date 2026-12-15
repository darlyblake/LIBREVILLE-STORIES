"""Generate compact, low-poly but realistic construction equipment for the Baie des Rois.

Run as part of build_baie_des_rois_assets.py with Blender 5.3.
"""
import bpy
import math
from pathlib import Path
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "assets" / "models" / "baie_des_rois"
OUT_FILE = OUT_DIR / "equipements_chantier_baie_des_rois.glb"


def clear_scene():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)


def material(name, color, roughness=0.78, metallic=0.0):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = (*color, 1.0)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    return mat


def finish(obj, name, mat, bevel=0.02):
    obj.name = name
    obj.data.materials.append(mat)
    if bevel > 0:
        mod = obj.modifiers.new("Bevel_edges", "BEVEL")
        mod.width = bevel
        mod.segments = 2
        obj.modifiers.new("Weighted_normals", "WEIGHTED_NORMAL")
    return obj


def cube(name, loc, scale, mat, bevel=0.02):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    obj = bpy.context.object
    obj.dimensions = scale
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    return finish(obj, name, mat, bevel)


def cylinder(name, loc, radius, depth, mat, rotation=(0, 0, 0), vertices=16):
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius, depth=depth,
                                        location=loc, rotation=rotation)
    return finish(bpy.context.object, name, mat, 0.01)


def beam(name, start, end, radius, mat, vertices=10):
    a, b = Vector(start), Vector(end)
    delta = b - a
    bpy.ops.mesh.primitive_cylinder_add(vertices=vertices, radius=radius,
                                        depth=delta.length, location=(a + b) * 0.5)
    obj = bpy.context.object
    obj.rotation_mode = "QUATERNION"
    obj.rotation_quaternion = delta.to_track_quat("Z", "Y")
    return finish(obj, name, mat, 0.006)


def torus(name, loc, major, minor, mat, rotation=(0, 0, 0)):
    bpy.ops.mesh.primitive_torus_add(major_radius=major, minor_radius=minor,
                                     major_segments=24, minor_segments=8,
                                     location=loc, rotation=rotation)
    return finish(bpy.context.object, name, mat, 0)


def make_cone(name, loc, radius, depth, mat):
    bpy.ops.mesh.primitive_cone_add(vertices=12, radius1=radius, radius2=0.025,
                                    depth=depth, location=loc)
    return finish(bpy.context.object, name, mat, 0.012)



def make_empty(name, loc, parent=None):
    bpy.ops.object.empty_add(type="PLAIN_AXES", location=loc)
    obj = bpy.context.object
    obj.name = name
    if parent is not None:
        obj.parent = parent
        obj.matrix_parent_inverse = parent.matrix_world.inverted()
    return obj


def parent_keep_world(obj, parent):
    obj.parent = parent
    obj.matrix_parent_inverse = parent.matrix_world.inverted()
    return obj

def build():
    clear_scene()
    concrete = material("Beton_poussiere_chantier", (0.42, 0.39, 0.32))
    steel = material("Acier_anthracite", (0.075, 0.085, 0.082), 0.42, 0.72)
    yellow = material("Jaune_securite", (0.92, 0.54, 0.045), 0.58)
    orange = material("Orange_signalisation", (0.95, 0.22, 0.035), 0.62)
    wood = material("Bois_palette", (0.38, 0.22, 0.11), 0.88)
    sack = material("Sacs_ciment", (0.72, 0.68, 0.56), 0.96)
    rubber = material("Caoutchouc", (0.025, 0.028, 0.03), 0.92)
    red = material("Cuve_malaxeur_rouge", (0.58, 0.12, 0.065), 0.58, 0.18)

    # Portable concrete mixer with rotating drum, frame and wheels.
    cube("Malaxeur_chassis", (-2.6, 0.0, 0.48), (1.35, 0.68, 0.16), steel)
    beam("Malaxeur_pied_A", (-3.1, 0.0, 0.42), (-3.35, 0.0, 0.08), 0.055, steel)
    beam("Malaxeur_pied_B", (-2.1, 0.0, 0.42), (-1.85, 0.0, 0.08), 0.055, steel)
    cylinder("Malaxeur_roue", (-3.3, 0.0, 0.18), 0.22, 0.12, rubber, (math.pi/2, 0, 0), 20)
    beam("Malaxeur_axe", (-3.3, -0.18, 0.18), (-3.3, 0.18, 0.18), 0.045, steel)
    bpy.ops.mesh.primitive_cone_add(vertices=24, radius1=0.52, radius2=0.32,
                                    depth=0.92, location=(-2.6, 0.0, 1.05),
                                    rotation=(0, math.radians(-18), 0))
    finish(bpy.context.object, "Malaxeur_cuve", red, 0.025)
    cylinder("Malaxeur_axe_cuve", (-2.6, 0.0, 0.98), 0.075, 1.05, steel,
             (0, math.pi/2, 0))
    cube("Malaxeur_moteur", (-2.0, 0.0, 0.48), (0.48, 0.42, 0.36), yellow)
    beam("Malaxeur_poignee", (-2.2, -0.48, 0.35), (-1.75, -0.48, 0.35), 0.035, steel)

    # Wheelbarrow.
    beam("Brouette_chassis_G", (-0.9, -0.3, 0.12), (-0.1, -0.3, 0.50), 0.045, steel)
    beam("Brouette_chassis_D", (-0.9, 0.3, 0.12), (-0.1, 0.3, 0.50), 0.045, steel)
    cube("Brouette_bac", (-0.45, 0.0, 0.63), (0.82, 0.68, 0.25), yellow, 0.08)
    beam("Brouette_poignee_G", (-0.1, -0.3, 0.50), (0.62, -0.3, 0.5), 0.035, wood)
    beam("Brouette_poignee_D", (-0.1, 0.3, 0.50), (0.62, 0.3, 0.5), 0.035, wood)
    torus("Brouette_roue", (-0.96, 0.0, 0.24), 0.22, 0.065, rubber, (math.pi/2, 0, 0))
    cylinder("Brouette_axe", (-0.96, 0.0, 0.24), 0.055, 0.54, steel, (math.pi/2, 0, 0))

    # Cement bags stacked on a wooden pallet.
    for z in (0.12, 0.25):
        for x in (1.1, 1.52, 1.94):
            cube("Palette_latte", (1.55, 0.0, z), (1.45, 0.88, 0.08), wood, 0.018)
    for row in range(2):
        for col in range(3):
            cube("Sac_ciment_%d_%d" % (row, col),
                 (1.12 + col * 0.42, -0.02 + row * 0.04, 0.46 + row * 0.30),
                 (0.39, 0.68, 0.25), sack, 0.055)

    # Rebar bundle and timber planks.
    for index in range(6):
        cylinder("Fer_a_beton_%02d" % index, (3.15, -0.30 + index * 0.12, 0.42),
                 0.025, 1.55, steel, (0, math.pi/2, 0), 10)
    for index in range(3):
        cube("Planche_bois_%02d" % index, (3.15, 0.45, 0.18 + index * 0.12),
             (1.65, 0.18, 0.08), wood, 0.012)

    # Safety cones and compact scaffold frame.
    for index, x in enumerate((-3.25, -2.25, -1.25, 0.0, 3.7)):
        make_cone("Cone_securite_%02d" % index, (x, 1.45, 0.42), 0.18, 0.78, orange)
        cylinder("Base_cone_%02d" % index, (x, 1.45, 0.045), 0.23, 0.09, rubber, vertices=12)
    for x in (4.25, 5.05):
        for y in (0.85, 1.55):
            beam("Echafaudage_montant", (x, y, 0.08), (x, y, 2.55), 0.035, steel)
    for z in (0.85, 1.7, 2.5):
        beam("Echafaudage_traverse", (4.25, 0.85, z), (5.05, 0.85, z), 0.03, steel)
        beam("Echafaudage_traverse", (4.25, 1.55, z), (5.05, 1.55, z), 0.03, steel)
    cube("Echafaudage_plateforme", (4.65, 1.2, 1.78), (1.0, 0.9, 0.08), wood, 0.018)

    # Shovel, pickaxe and tool rack.
    cube("Porte_outils", (6.1, 0.0, 1.05), (0.10, 0.95, 2.0), wood)
    beam("Manche_pelle", (6.1, -0.24, 0.30), (6.1, -0.24, 1.62), 0.035, wood)
    cube("Pelle_lame", (6.1, -0.24, 0.22), (0.12, 0.38, 0.22), steel, 0.025)
    beam("Manche_pioche", (6.1, 0.18, 0.28), (6.1, 0.18, 1.72), 0.035, wood)
    beam("Pioche_tete", (5.9, 0.18, 1.65), (6.3, 0.18, 1.65), 0.055, steel)

    # Compact tracked excavator with a moving boom hierarchy and visible cabin.
    excavator_root = make_empty("Excavatrice_Compacte", (8.7, 0.0, 0.0))
    cabin = make_empty("Cabine_Pelle", (8.28, 0.0, 0.72), excavator_root)
    boom = make_empty("Bras_Pelle", (8.15, 0.0, 1.82), excavator_root)
    stick = make_empty("Balancier_Pelle", (7.38, 0.0, 2.55), boom)

    for side in (-1, 1):
        track = cube("Chenille_Pelle", (8.72, side * 0.43, 0.34), (1.72, 0.30, 0.48), rubber, 0.10)
        parent_keep_world(track, excavator_root)
        for wheel_x in (8.05, 9.38):
            wheel = cylinder("Galet_Chenille", (wheel_x, side * 0.44, 0.34), 0.20, 0.34, steel, (math.pi/2, 0, 0), 16)
            parent_keep_world(wheel, excavator_root)
    undercarriage = cube("Chassis_Pelle", (8.72, 0.0, 0.67), (1.30, 0.78, 0.26), steel, 0.06)
    parent_keep_world(undercarriage, excavator_root)
    upper_body = cube("Capot_Pelle", (8.82, 0.0, 1.02), (1.22, 0.82, 0.48), yellow, 0.09)
    parent_keep_world(upper_body, excavator_root)
    counterweight = cube("Contrepoids_Pelle", (9.34, 0.0, 1.22), (0.42, 0.86, 0.62), yellow, 0.08)
    parent_keep_world(counterweight, excavator_root)

    cabin_shell = cube("Cabine_Capot", (8.20, 0.0, 1.55), (0.86, 0.78, 1.18), yellow, 0.055)
    parent_keep_world(cabin_shell, cabin)
    cabin_glass = material("Vitrage_Cabine_Pelle", (0.055, 0.16, 0.20), 0.22, 0.18)
    front_window = cube("Cabine_Vitre_Avant", (7.78, 0.0, 1.68), (0.045, 0.58, 0.70), cabin_glass, 0.008)
    parent_keep_world(front_window, cabin)
    side_window_l = cube("Cabine_Vitre_Gauche", (8.18, -0.405, 1.68), (0.58, 0.035, 0.70), cabin_glass, 0.008)
    parent_keep_world(side_window_l, cabin)
    side_window_r = cube("Cabine_Vitre_Droite", (8.18, 0.405, 1.68), (0.58, 0.035, 0.70), cabin_glass, 0.008)
    parent_keep_world(side_window_r, cabin)
    cabin_roof = cube("Cabine_Toit", (8.20, 0.0, 2.18), (0.98, 0.88, 0.14), steel, 0.035)
    parent_keep_world(cabin_roof, cabin)
    seat = cube("Siege_Conducteur", (8.48, 0.0, 1.12), (0.36, 0.42, 0.14), rubber, 0.035)
    parent_keep_world(seat, cabin)
    seat_back = cube("Dossier_Conducteur", (8.62, 0.0, 1.38), (0.13, 0.42, 0.42), rubber, 0.035)
    parent_keep_world(seat_back, cabin)
    control_lever_l = beam("Commande_Hydraulique_G", (8.10, -0.18, 1.08), (8.10, -0.18, 1.42), 0.025, steel)
    parent_keep_world(control_lever_l, cabin)
    control_lever_r = beam("Commande_Hydraulique_D", (8.10, 0.18, 1.08), (8.10, 0.18, 1.42), 0.025, steel)
    parent_keep_world(control_lever_r, cabin)

    boom_mesh = beam("Bras_Pelle_Metal", (8.15, 0.0, 1.82), (7.38, 0.0, 2.55), 0.13, yellow, 12)
    parent_keep_world(boom_mesh, boom)
    boom_hydraulic = beam("Verin_Bras_Pelle", (8.30, -0.17, 1.55), (7.72, -0.17, 2.34), 0.045, steel, 12)
    parent_keep_world(boom_hydraulic, boom)
    stick_mesh = beam("Balancier_Pelle_Metal", (7.38, 0.0, 2.55), (6.98, 0.0, 1.88), 0.09, yellow, 12)
    parent_keep_world(stick_mesh, stick)
    stick_hydraulic = beam("Verin_Balancier_Pelle", (7.48, -0.14, 2.36), (7.10, -0.14, 2.02), 0.035, steel, 10)
    parent_keep_world(stick_hydraulic, stick)
    bucket = cube("Godet_Pelle", (6.88, 0.0, 1.76), (0.44, 0.56, 0.28), steel, 0.08)
    parent_keep_world(bucket, stick)
    bucket_lip = beam("Tranchant_Godet", (6.65, -0.25, 1.64), (6.65, 0.25, 1.64), 0.035, steel, 10)
    parent_keep_world(bucket_lip, stick)

    # Safety board at the worksite entrance.
    beam("Panneau_securite_poteau", (7.1, 1.7, 0.08), (7.1, 1.7, 2.15), 0.045, steel)
    cube("Panneau_securite_fond", (7.1, 1.66, 1.95), (0.95, 0.10, 0.62), yellow, 0.025)
    bpy.ops.object.text_add(location=(6.78, 1.595, 1.91), rotation=(math.pi/2, 0, 0))
    safety_text = bpy.context.object
    safety_text.data.body = "EPI"
    safety_text.data.size = 0.34
    safety_text.data.extrude = 0.003
    safety_text.data.align_x = "CENTER"
    safety_text.data.align_y = "CENTER"
    bpy.ops.object.convert(target="MESH")
    finish(bpy.context.object, "Panneau_securite_EPI", steel, 0)

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    bpy.ops.object.select_all(action="SELECT")
    bpy.context.view_layer.objects.active = bpy.context.selected_objects[0]
    bpy.ops.export_scene.gltf(
        filepath=str(OUT_FILE),
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_materials="EXPORT",
        export_image_format="AUTO",
    )
    print("BAIE DES ROIS | equipements chantier exportés :", OUT_FILE)


if __name__ == "__main__":
    build()
