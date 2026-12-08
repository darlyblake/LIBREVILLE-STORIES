"""Baie des Rois — audit visuel non destructif du GLB.
Blender 4.3+ / 5.x. Exécuter via Scripting après avoir renseigné INPUT_GLB et OUTPUT_DIR.
Le fichier GLB source n'est jamais écrasé.
"""
import bpy
import os
import csv
import json
import re
from mathutils import Vector, Quaternion

INPUT_GLB = r"/CHEMIN/ABSOLU/Baie_des_Rois_reproduction_photos_corrigee.glb"
OUTPUT_DIR = r"/CHEMIN/ABSOLU/baie_rois_audit"
RESOLUTION = 900
KNOWN_GROUPS = [
    "Complexe_Baie_des_Rois_Nord",
    "NW_Complexe_King_Bay_Center",
    "NW_Immeuble_Courbe_Rives",
    "NW_Siege_COMILOG_Chantier",
    "Immeuble_Est_1",
    "Immeuble_Est_2",
    "CLAUD",
    "Tour_1",
    "Tour_2",
    "Batiment_FGIS_OSM_1126664274",
]
VIEWS = {
    "3q": Vector((1.7, -2.2, 1.5)),
    "face": Vector((0.0, -3.0, 0.35)),
    "arriere": Vector((0.0, 3.0, 0.35)),
    "dessus": Vector((0.0, -0.001, 4.0)),
}

if not os.path.isfile(INPUT_GLB):
    raise FileNotFoundError("GLB introuvable : " + INPUT_GLB)
os.makedirs(OUTPUT_DIR, exist_ok=True)

# Nettoyage de la scène Blender uniquement (aucune écriture dans le GLB source).
bpy.ops.object.select_all(action="SELECT")
bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=INPUT_GLB)

meshes = [o for o in bpy.context.scene.objects if o.type == "MESH"]
if not meshes:
    raise RuntimeError("Aucun objet Mesh trouvé dans le GLB.")

def infer_group(obj):
    # Priorité aux noms de groupes connus, du plus long au plus court.
    name = obj.name
    for candidate in sorted(KNOWN_GROUPS, key=len, reverse=True):
        if name == candidate or name.startswith(candidate + "_") or name.startswith(candidate + "."):
            return candidate
    # Sinon, remonter la hiérarchie des parents jusqu'à la racine.
    parent = obj
    while parent.parent is not None:
        parent = parent.parent
    if parent != obj:
        return "HIERARCHIE_" + parent.name
    # Dernier recours : garder un groupe par objet, sans fusion hasardeuse.
    return "A_VERIFIER_" + name

groups = {}
csv_rows = []
for obj in meshes:
    group = infer_group(obj)
    groups.setdefault(group, []).append(obj)
    dims = [round(float(v), 3) for v in obj.dimensions]
    world_corners = [obj.matrix_world @ Vector(c) for c in obj.bound_box]
    mats = sorted({m.name for m in obj.data.materials if m})
    csv_rows.append({
        "groupe": group,
        "objet": obj.name,
        "dimensions_locales_m": dims,
        "sommets": len(obj.data.vertices),
        "faces": len(obj.data.polygons),
        "materiaux": mats,
        "position_monde": [round(float(v), 3) for v in obj.matrix_world.translation],
        "bornes_monde_min": [round(min(p[i] for p in world_corners), 3) for i in range(3)],
        "bornes_monde_max": [round(max(p[i] for p in world_corners), 3) for i in range(3)],
    })

csv_path = os.path.join(OUTPUT_DIR, "baie_rois_objets.csv")
with open(csv_path, "w", newline="", encoding="utf-8-sig") as f:
    writer = csv.DictWriter(f, fieldnames=list(csv_rows[0].keys()))
    writer.writeheader()
    for row in csv_rows:
        writer.writerow({**row,
            "dimensions_locales_m": json.dumps(row["dimensions_locales_m"], ensure_ascii=False),
            "materiaux": " | ".join(row["materiaux"]),
            "position_monde": json.dumps(row["position_monde"]),
            "bornes_monde_min": json.dumps(row["bornes_monde_min"]),
            "bornes_monde_max": json.dumps(row["bornes_monde_max"]),
        })

scene = bpy.context.scene
scene.render.engine = "BLENDER_EEVEE_NEXT"
scene.render.resolution_x = RESOLUTION
scene.render.resolution_y = RESOLUTION
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = "PNG"
scene.render.film_transparent = False
scene.render.image_settings.color_mode = "RGBA"
scene.render.filepath = os.path.join(OUTPUT_DIR, "audit.png")
scene.render.image_settings.compression = 25
scene.render.resolution_percentage = 100
scene.view_settings.view_transform = "AgX"

world = scene.world or bpy.data.worlds.new("AuditWorld")
scene.world = world
world.color = (0.12, 0.12, 0.12)

# Éclairage temporaire.
light_data = bpy.data.lights.new("AUDIT_AREA", type="AREA")
light = bpy.data.objects.new("AUDIT_AREA", light_data)
scene.collection.objects.link(light)
light.data.energy = 3500
light.data.shape = "DISK"
light.data.size = 20

cam_data = bpy.data.cameras.new("AUDIT_CAMERA")
camera = bpy.data.objects.new("AUDIT_CAMERA", cam_data)
scene.collection.objects.link(camera)
scene.camera = camera
camera.data.type = "ORTHO"

def bounds(objs):
    pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    return mn, mx

def render_group(group_name, objs):
    for o in meshes:
        o.hide_render = (o not in objs)
    mn, mx = bounds(objs)
    center = (mn + mx) * 0.5
    span = max(mx.x-mn.x, mx.y-mn.y, mx.z-mn.z, 2.0)
    camera.data.ortho_scale = span * 1.65
    light.location = center + Vector((span, -span, span * 2.0))
    light.data.size = span * 1.2
    safe = re.sub(r"[^A-Za-z0-9_-]+", "_", group_name)
    for view_name, direction in VIEWS.items():
        camera.location = center + direction.normalized() * span * 2.8
        camera.rotation_euler = (center - camera.location).to_track_quat("-Z", "Y").to_euler()
        scene.render.filepath = os.path.join(OUTPUT_DIR, safe + "__" + view_name + ".png")
        bpy.ops.render.render(write_still=True)
    for o in meshes:
        o.hide_render = False

summary = {}
for group_name, objs in sorted(groups.items()):
    mn, mx = bounds(objs)
    summary[group_name] = {
        "nombre_meshes": len(objs),
        "objets": sorted(o.name for o in objs),
        "dimensions_globales_m": [round(mx.x-mn.x, 3), round(mx.y-mn.y, 3), round(mx.z-mn.z, 3)],
        "centre_monde": [round(v, 3) for v in ((mn+mx)*0.5)],
        "vues": [group_name + "__" + v + ".png" for v in VIEWS],
        "identite_reelle": "NON CONFIRMEE — comparer aux photographies datées",
    }
    render_group(group_name, objs)

# Rétablir visibilité et retirer caméra/lumière temporaires.
for o in meshes:
    o.hide_render = False
bpy.data.objects.remove(camera, do_unlink=True)
bpy.data.objects.remove(light, do_unlink=True)

json_path = os.path.join(OUTPUT_DIR, "baie_rois_groupes.json")
with open(json_path, "w", encoding="utf-8") as f:
    json.dump(summary, f, ensure_ascii=False, indent=2)

print("AUDIT TERMINE")
print("Groupes :", len(groups), "| meshes :", len(meshes))
print("Inventaire :", csv_path)
print("Résumé :", json_path)
print("Images :", OUTPUT_DIR)
print("Aucune modification du GLB source.")
