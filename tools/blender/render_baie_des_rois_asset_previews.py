#!/usr/bin/env python3
"""Render-only visual review of existing Baie des Rois assets. Never saves the source GLB."""
import argparse
import sys
from pathlib import Path

import bpy
from mathutils import Vector

# Exact object names verified in the GLB import log (including Blender's .001 suffix).
TARGETS = [
    "NW_Bras_Ouest_Kiosque_1_Mesh.001",
    "NW_Bras_Ouest_Kiosque_2_Mesh.001",
    "NW_Bras_Ouest_Kiosque_3_Mesh.001",
    "NW_Bras_Ouest_Kiosque_4_Mesh.001",
    "NW_Kiosque_Courbe_Ouest_Mesh.001",
    "NW_Resto_La_Braise_Mesh.001",
    "NW_Resto_Le_Waze_du_BAGE_Mesh.001",
    "NW_Resto_Morelli_Paille_Mesh.001",
    "NW_Resto_Pavillon_Est_Mesh.001",
    "NW_Resto_Pergola_Blanc_Mesh.001",
    "NW_Aire_de_Jeux_Nord_Mesh.001",
    "NW_Aire_de_Jeux_Sud_Mesh.001",
    "NW_Bancs_Beton_Blancs_Mesh.001",
    "NW_Lampadaires_Promenade_Mesh.001",
]

def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True)
    parser.add_argument("--output", required=True)
    return parser.parse_args(argv)

def aim(obj, target):
    obj.rotation_euler = (target - obj.location).to_track_quat("-Z", "Y").to_euler()

def main():
    args = parse_args()
    source, output = Path(args.input), Path(args.output)
    output.mkdir(parents=True, exist_ok=True)
    if not source.is_file():
        raise SystemExit(f"Source GLB introuvable: {source}")

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(source))
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE_NEXT" if bpy.app.version >= (4, 2, 0) else "BLENDER_EEVEE"
    scene.render.resolution_x = 960
    scene.render.resolution_y = 540
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.render.film_transparent = False
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "Medium High Contrast"

    world = bpy.data.worlds.new("BDR_PreviewWorld")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.10, 0.13, 0.16, 1)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.7
    scene.world = world

    camera_data = bpy.data.cameras.new("BDR_ReviewCamera")
    camera = bpy.data.objects.new("BDR_ReviewCamera", camera_data)
    scene.collection.objects.link(camera)
    scene.camera = camera
    camera.data.type = "ORTHO"

    light_data = bpy.data.lights.new("BDR_ReviewArea", "AREA")
    light = bpy.data.objects.new("BDR_ReviewArea", light_data)
    scene.collection.objects.link(light)
    light.data.shape = "DISK"
    light.data.size = 12

    sun_data = bpy.data.lights.new("BDR_ReviewSun", "SUN")
    sun = bpy.data.objects.new("BDR_ReviewSun", sun_data)
    scene.collection.objects.link(sun)
    sun.data.energy = 1.4
    sun.rotation_euler = (0.35, -0.45, -0.35)

    object_index = {obj.name: obj for obj in scene.objects}
    rendered, missing = [], []
    meshes = [obj for obj in scene.objects if obj.type == "MESH"]

    for name in TARGETS:
        obj = object_index.get(name)
        if obj is None or obj.type != "MESH":
            missing.append(name)
            print("MISSING", name)
            continue

        for mesh in meshes:
            mesh.hide_render = mesh != obj
        bpy.context.view_layer.update()

        world_corners = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
        mins = Vector(tuple(min(v[i] for v in world_corners) for i in range(3)))
        maxs = Vector(tuple(max(v[i] for v in world_corners) for i in range(3)))
        center = (mins + maxs) * 0.5
        extent = maxs - mins
        max_dim = max(extent.x, extent.y, extent.z, 1.0)

        camera.location = center + Vector((1.35, -1.8, 1.25)).normalized() * (max_dim * 2.7 + 4.0)
        aim(camera, center)
        camera.data.ortho_scale = max(extent.x, extent.y, extent.z * 1.15, 2.0) * 1.45
        light.location = center + Vector((max_dim, -max_dim, max_dim * 2.0))
        aim(light, center)
        light.data.energy = max(1800, max_dim * max_dim * 180)

        scene.render.filepath = str(output / (name.replace("/", "_") + ".png"))
        bpy.ops.render.render(write_still=True)
        rendered.append(name)
        print("RENDERED", name)

    manifest = (
        f"Source: {source}\nRendered ({len(rendered)}): " + ", ".join(rendered) +
        f"\nMissing ({len(missing)}): " + ", ".join(missing) + "\n"
    )
    (output / "preview_manifest.txt").write_text(manifest, encoding="utf-8")
    print(f"PREVIEW_COMPLETE rendered={len(rendered)} missing={len(missing)}")
    if not rendered:
        raise SystemExit("Aucun objet cible rendu; vérifier les noms GLB.")

if __name__ == "__main__":
    main()
