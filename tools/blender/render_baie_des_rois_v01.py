"""Render review views of Baie des Rois V01 without modifying the source GLB.

Run:
  blender --background --python tools/blender/render_baie_des_rois_v01.py -- \
    --input "baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb" \
    --output "reports/baie_des_rois_v01/renders"

The script imports the GLB into a temporary scene, hides non-target objects only for
rendering, and writes PNG review views. It never saves or exports over the source.
"""
import argparse
import os
import sys

import bpy
from mathutils import Vector


def parse_args():
    argv = sys.argv
    argv = argv[argv.index("--") + 1:] if "--" in argv else []
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", required=True)
    parser.add_argument("--output", required=True)
    return parser.parse_args(argv)


def ancestor_names(obj):
    names = set()
    current = obj
    while current:
        names.add(current.name)
        current = current.parent
    return names


def mesh_bounds(objects):
    points = []
    for obj in objects:
        if obj.type != "MESH":
            continue
        points.extend(obj.matrix_world @ Vector(corner) for corner in obj.bound_box)
    if not points:
        return None
    minimum = Vector((min(p.x for p in points), min(p.y for p in points), min(p.z for p in points)))
    maximum = Vector((max(p.x for p in points), max(p.y for p in points), max(p.z for p in points)))
    return minimum, maximum


def aim_camera(camera, target):
    direction = target - camera.location
    camera.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()


def render_view(scene, all_objects, target_name, filename, output_dir):
    if target_name == "ALL":
        selected = [obj for obj in all_objects if obj.type == "MESH"]
    elif target_name == "ROADS_BDR":
        road_tokens = ("voie_osm", "promenade_osm", "parking_nord", "route_est", "pont_bdr", "nw_routes_et_trottoirs_eden", "nw_chenal_promenade", "nw_bandes_paves")
        selected = []
        for obj in all_objects:
            if obj.type != "MESH" or not obj.name.lower().startswith(road_tokens):
                continue
            if any(token in obj.name.lower() for token in ("arbres", "lampadaires", "feuillage", "tronc", "guerite")):
                continue
            bounds = mesh_bounds([obj])
            if not bounds:
                continue
            center = (bounds[0] + bounds[1]) * 0.5
            if -180.0 <= center.x <= 140.0 and 30.0 <= center.y <= 310.0:
                selected.append(obj)
    elif target_name == "PARKING_TOP":
        parking_tokens = ("parking_nord_enrobe", "parking_nord_marquages_blancs", "parking_nord_bordures_beton", "parking_nord_ilots_herbe")
        selected = [obj for obj in all_objects if obj.type == "MESH" and obj.name.lower().startswith(parking_tokens)]
    else:
        selected = [
            obj for obj in all_objects
            if obj.type == "MESH" and target_name in ancestor_names(obj)
        ]
    bounds = mesh_bounds(selected)
    if not bounds:
        print("SKIP_NO_MESH:", target_name)
        return

    minimum, maximum = bounds
    center = (minimum + maximum) * 0.5
    size = maximum - minimum
    span = max(size.x, size.y, size.z, 1.0)

    for obj in all_objects:
        obj.hide_render = obj.type == "MESH" and obj not in selected

    camera_data = bpy.data.cameras.new("ReviewCamera_" + target_name)
    camera = bpy.data.objects.new("ReviewCamera_" + target_name, camera_data)
    scene.collection.objects.link(camera)
    camera_data.type = "ORTHO"
    camera_data.ortho_scale = max(size.x, size.y, size.z) * 1.55
    if target_name in ("ROADS_BDR", "PARKING_TOP"):
        camera.location = center + Vector((0.0, 0.0, span * 1.8))
        camera_data.ortho_scale = max(size.x, size.y, 1.0) * 1.15
    else:
        camera.location = center + Vector((span * 1.35, -span * 1.65, span * 1.15))
    aim_camera(camera, center)
    scene.camera = camera

    scene.render.resolution_x = 1100
    scene.render.resolution_y = 800
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.film_transparent = False
    scene.render.filepath = os.path.join(output_dir, filename)

    bpy.ops.render.render(write_still=True)
    print("RENDER_OK:", target_name, scene.render.filepath)

    bpy.data.objects.remove(camera, do_unlink=True)
    bpy.data.cameras.remove(camera_data)


def main():
    args = parse_args()
    source = os.path.abspath(args.input)
    output = os.path.abspath(args.output)
    if not os.path.isfile(source):
        raise FileNotFoundError("GLB source not found: " + source)
    os.makedirs(output, exist_ok=True)

    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)
    bpy.ops.import_scene.gltf(filepath=source)
    bpy.context.view_layer.update()

    scene = bpy.context.scene
    scene.render.engine = "BLENDER_WORKBENCH"
    scene.display.shading.light = "STUDIO"
    scene.display.shading.color_type = "MATERIAL"
    scene.display.shading.show_shadows = True
    scene.display.shading.show_cavity = True
    scene.display.shading.cavity_type = "BOTH"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "AgX"
    scene.world.color = (0.18, 0.18, 0.18)
    scene.render.resolution_percentage = 100

    # Broad neutral lighting for a readable material/shape review.
    for name, location, energy, size in [
        ("Key", (0, -450, 700), 18000, 420),
        ("Fill", (500, 350, 420), 11000, 350),
        ("Rim", (-500, 250, 500), 14000, 300),
    ]:
        light_data = bpy.data.lights.new(name, type="AREA")
        light_data.energy = energy
        light_data.shape = "DISK"
        light_data.size = size
        light_obj = bpy.data.objects.new(name, light_data)
        scene.collection.objects.link(light_obj)
        light_obj.location = location
        aim_camera(light_obj, Vector((0, 0, 0)))

    all_objects = list(scene.objects)
    views = [
        ("ALL", "00_vue_generale.png"),
        ("03_Batiment_CLAUD", "01_batiment_courbe_claud.png"),
        ("02_Promenade_Nord_Ouest", "02_batiments_nord_ouest.png"),
        ("Complexe_Baie_des_Rois_Nord", "03_complexe_nord_chantier.png"),
        ("09_Route_Est_et_Immeubles_Tours", "04_immeubles_est.png"),
        ("05_Tours_et_Ponts", "05_tours_et_ponts.png"),
        ("Pont_Arche_Jaune", "06_pont_suspendu_detail.png"),
        ("08_Parking_Nord_Baie_des_Rois", "07_parking_claud_detail.png"),
        ("01_Terrain_et_Voirie", "08_sol_et_traces_routieres.png"),
        ("NW_Routes_et_Allee_Eden", "09_routes_promenade_nord_ouest.png"),
        ("ROADS_BDR", "10_routes_parking_vue_dessus.png"),
        ("PARKING_TOP", "11_parking_vue_dessus.png"),
    ]
    for target, filename in views:
        render_view(scene, all_objects, target, filename, output)

    print("BAIE_V01_RENDERS_COMPLETE")


if __name__ == "__main__":
    main()
