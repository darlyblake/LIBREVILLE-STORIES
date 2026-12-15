#!/usr/bin/env python3
"""Render-only visual review of existing Baie des Rois assets. Never saves the source blend/GLB."""
import argparse
import os
import sys
from pathlib import Path

import bpy
from mathutils import Vector

TARGETS = [
    "NW_Bras_Ouest_Kiosque_1",
    "NW_Bras_Ouest_Kiosque_2",
    "NW_Bras_Ouest_Kiosque_3",
    "NW_Bras_Ouest_Kiosque_4",
    "NW_Kiosque_Courbe_Ouest",
    "NW_Resto_La_Braise",
    "NW_Resto_Le_Waze_du_BAGE",
    "NW_Resto_Morelli_Paille",
    "NW_Resto_Pavillon_Est",
    "NW_Resto_Pergola_Blanc",
    "NW_Aire_de_Jeux_Nord",
    "NW_Aire_de_Jeux_Sud",
    "NW_Bancs_Beton_Blancs",
    "NW_Lampadaires_Promenade",
]

def parse_args():
    argv = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    p = argparse.ArgumentParser()
    p.add_argument("--input", required=True)
    p.add_argument("--output", required=True)
    return p.parse_args(argv)

def aim(obj, target):
    direction = target - obj.location
    obj.rotation_euler = direction.to_track_quat("-Z", "Y").to_euler()

def main():
    args = parse_args()
    source = Path(args.input)
    out = Path(args.output)
    out.mkdir(parents=True, exist_ok=True)
    if not source.is_file():
        raise SystemExit(f"Source GLB introuvable: {source}")

    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(source))
    scene = bpy.context.scene
    scene.render.engine = "BLENDER_EEVEE_NEXT"
    scene.render.resolution_x = 960
    scene.render.resolution_y = 540
    scene.render.resolution_percentage = 100
    scene.render.image_settings.file_format = "PNG"
    scene.render.film_transparent = False
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "AgX - Medium High Contrast"

    world = bpy.data.worlds.new("PreviewWorld")
    world.use_nodes = True
    world.node_tree.nodes["Background"].inputs["Color"].default_value = (0.10, 0.13, 0.16, 1)
    world.node_tree.nodes["Background"].inputs["Strength"].default_value = 0.7
    scene.world = world

    cam_data = bpy.data.cameras.new("ReviewCamera")
    cam = bpy.data.objects.new("ReviewCamera", cam_data)
    scene.collection.objects.link(cam)
    scene.camera = cam
    cam.data.type = "ORTHO"

    light_data = bpy.data.lights.new("ReviewArea", "AREA")
    light = bpy.data.objects.new("ReviewArea", light_data)
    scene.collection.objects.link(light)
    light.data.energy = 4500
    light.data.shape = "DISK"
    light.data.size = 12

    sun_data = bpy.data.lights.new("ReviewSun", "SUN")
    sun = bpy.data.objects.new("ReviewSun", sun_data)
    scene.collection.objects.link(sun)
    sun.data.energy = 1.4
    sun.rotation_euler = (0.35, -0.45, -0.35)

    objects = {o.name: o for o in scene.objects}
    missing = []
    rendered = []
    for name in TARGETS:
        obj = objects.get(name)
        if obj is None or obj.type != "MESH":
            missing.append(name)
            continue
        for other in scene.objects:
            if other.type == "MESH":
                other.hide_render = True
        obj.hide_render = False
        bpy.context.view_layer.update()

        corners = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
        mins = Vector((min(v.x for v in corners), min(v.y for v in corners), min(v.z for v in corners)))
        maxs = Vector((max(v.x for v in corners), max(v.y for v in corners), max(v.z for v in corners)))
        center = (mins + maxs) * 0.5
        extent = maxs - mins
        max_dim = max(extent.x, extent.y, extent.z, 1.0)

        cam.location = center + Vector((1.35, -1.8, 1.25)).normalized() * (max_dim * 2.7 + 4.0)
        aim(cam, center)
        cam.data.ortho_scale = max(extent.x, extent.y, extent.z * 1.15, 2.0) * 1.45
        light.location = center + Vector((max_dim, -max_dim, max_dim * 2.0))
        aim(light, center)
        light.data.energy = max(1800, max_dim * max_dim * 180)
        scene.render.filepath = str(out / (name + ".png"))
        bpy.ops.render.render(write_still=True)
        rendered.append(name)
        print("RENDERED", name)

    (out / "preview_manifest.txt").write_text(
        "Source: " + str(source) + "\nRendered: " + ", ".join(rendered) +
        "\nMissing: " + ", ".join(missing) + "\n",
        encoding="utf-8"
    )
    print(f"PREVIEW_COMPLETE rendered={len(rendered)} missing={len(missing)}")
    if missing:
        print("MISSING_TARGETS", missing)

if __name__ == "__main__":
    main()
