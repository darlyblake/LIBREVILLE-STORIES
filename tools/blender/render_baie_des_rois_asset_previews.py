#!/usr/bin/env python3
"""Render-only visual review of existing Baie des Rois assets. Never saves the source GLB."""
import argparse
import sys
from pathlib import Path

import bpy
from mathutils import Vector

# Exact object names verified in the GLB import log (including Blender's .001 suffix).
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
    "CLAUD_vitrines_rez_de_chaussee",
    "NW_Aire_de_Jeux_Nord",
    "NW_Aire_de_Jeux_Sud",
    "BDR_skate_modules_beton",
    "BDR_skate_rails_metal",
    "BDR_basket_paniers_verre",
    "BDR_amphi_gradins_bleus",
    "BDR_amphi_toit_acier_sombre",
    "BDR_gradins_mer_marches",
    "NW_Bancs_Beton_Blancs",
    "NW_Lampadaires_Promenade",
    "NW_Chenal_Lampadaires",
    "Pont_BDR_Haubans_et_Lisses",
    "Pont_BDR_Chaussee_Asphalte",
    "Garde_corps_placement_approximatif",
    "Barriere_cote_route_approx",
    "NW_Garde_Fous_Mer",
    "Pont_Arche_Jaune",
    "NW_Promenade_et_Amenagements",
    "NW_Promenade_Chenal",
    "NW_Restaurants_et_Jeux",
    "Skatepark",
    "Basket",
    "Amphi",
    "03_Batiment_CLAUD",
    "01_Terrain_et_Voirie",
    "NW_Routes_et_Allee_Eden",
    "Enrochement_et_Eclairage",
    "NW_Cote_Quai_et_Enrochement",
    "02_Promenade_Nord_Ouest",
    "02_Parc_Baie_des_Rois",
    "05_Tours_et_Ponts",
    "08_Parking_Nord_Baie_des_Rois",
    "09_Route_Est_et_Immeubles_Tours",
    "Gradins_Mer",
    "Evenement_Foire",
    "Pumptrack",
    "NW_Quai_Beton_Mur",
    "NW_Enrochement_Cote",
    "Sol_OSM",
    "NW_Routes_et_Trottoirs_Eden",
    "NW_Chenal_Promenade_Dalle",
    "NW_Bandes_Paves_Sombres",
    "Pont_BDR_Chaussee_Asphalte",
    "BDR_skate_dalle",
    "BDR_basket_sol_bleu",
    "BDR_lampadaire_metal",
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
    clay = bpy.data.materials.new("Preview_Clay_Rail_Light")
    clay.diffuse_color = (0.82, 0.86, 0.90, 1.0)
    clay.use_nodes = True
    principled = clay.node_tree.nodes.get("Principled BSDF")
    if principled:
        principled.inputs["Base Color"].default_value = (0.82, 0.86, 0.90, 1.0)
        principled.inputs["Roughness"].default_value = 0.78
    meshes = [obj for obj in scene.objects if obj.type == "MESH"]

    for name in TARGETS:
        obj = object_index.get(name)
        if obj is None:
            missing.append(name)
            print("MISSING", name)
            continue

        included_meshes = []
        if obj.type == "MESH":
            included_meshes = [obj]
        else:
            pending = list(obj.children)
            while pending:
                child = pending.pop()
                pending.extend(list(child.children))
                if child.type == "MESH":
                    included_meshes.append(child)
        if not included_meshes:
            missing.append(name)
            print("MISSING_NO_MESH_DESCENDANTS", name)
            continue

        included_ids = {mesh.name for mesh in included_meshes}
        group_overview = obj.type != "MESH" and name in {
            "01_Terrain_et_Voirie", "02_Promenade_Nord_Ouest", "02_Parc_Baie_des_Rois",
            "05_Tours_et_Ponts", "08_Parking_Nord_Baie_des_Rois", "09_Route_Est_et_Immeubles_Tours",
            "NW_Cote_Quai_et_Enrochement", "NW_Promenade_et_Amenagements", "NW_Promenade_Chenal",
            "NW_Restaurants_et_Jeux", "NW_Routes_et_Allee_Eden", "Enrochement_et_Eclairage",
            "Gradins_Mer", "Evenement_Foire", "Pumptrack"
        }
        if group_overview or any(token in mesh.name.lower() for mesh in included_meshes for token in ("lampadaire", "garde", "barriere", "barrière", "potelet", "haubans", "lisses", "quai", "enrochement", "sol_osm")):
            for included in included_meshes:
                included.data.materials.clear()
                included.data.materials.append(clay)
        for mesh in meshes:
            mesh.hide_render = mesh.name not in included_ids
        bpy.context.view_layer.update()

        world_corners = []
        for included in included_meshes:
            world_corners.extend(included.matrix_world @ Vector(corner) for corner in included.bound_box)
        mins = Vector(tuple(min(v[i] for v in world_corners) for i in range(3)))
        maxs = Vector(tuple(max(v[i] for v in world_corners) for i in range(3)))
        center = (mins + maxs) * 0.5
        extent = maxs - mins
        max_dim = max(extent.x, extent.y, extent.z, 1.0)

        if group_overview:
            camera.location = center + Vector((0.0, 0.0, max_dim * 2.4 + 4.0))
            aim(camera, center)
            camera.data.ortho_scale = max(extent.x, extent.y, 2.0) * 1.08
        else:
            camera.location = center + Vector((1.35, -1.8, 1.25)).normalized() * (max_dim * 2.7 + 4.0)
            aim(camera, center)
            camera.data.ortho_scale = max(extent.x, extent.y, extent.z * 1.15, 2.0) * 1.45
        light.location = center + Vector((max_dim, -max_dim, max_dim * 2.0))
        aim(light, center)
        light.data.energy = max(1800, max_dim * max_dim * 180)

        scene.render.filepath = str(output / (name.replace("/", "_") + ".png"))
        bpy.ops.render.render(write_still=True)
        rendered.append(name)
        print("RENDERED", name, "meshes=", len(included_meshes))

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
