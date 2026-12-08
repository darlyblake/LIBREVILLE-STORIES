# Baie des Rois — extraction de planches de contrôle des bâtiments

Ce script sert à identifier visuellement les bâtiments du GLB avant toute retouche. Il ne modifie pas le modèle source.

## Utilisation
Dans Blender 5.x : ouvrir l'espace Scripting, charger ce fichier puis adapter `INPUT_GLB` et `OUTPUT_DIR` avant Run Script. Le script importe le GLB, regroupe les meshes par collection racine (ou par préfixe de nom si aucune collection racine n'existe), puis produit :
- un inventaire CSV des objets (nom, type, dimensions, nombre de sommets/faces, matériaux) ;
- une planche PNG de vignettes orthographiques par groupe, avec les noms des objets ;
- un fichier JSON de correspondance des groupes.

## Important
- Le GLB d'origine n'est jamais écrasé.
- Les noms d'objets sont des identifiants techniques, pas des preuves de l'identité réelle du bâtiment.
- Les bâtiments provisoires, tours projetées ou volumes non construits doivent rester signalés comme tels.
- Les textures de référence doivent être créées à partir de matériaux originaux, pas copiées depuis des photos protégées.

```python
import bpy, os, csv, json, math
from mathutils import Vector

INPUT_GLB = r"/CHEMIN/VERS/Baie_des_Rois_reproduction_photos_corrigee.glb"
OUTPUT_DIR = r"/CHEMIN/VERS/baie_rois_audit"
THUMB_SIZE = 512
COLS = 4

os.makedirs(OUTPUT_DIR, exist_ok=True)

# Import into an empty scene while preserving the original file on disk.
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.delete(use_global=False)
bpy.ops.import_scene.gltf(filepath=INPUT_GLB)

def root_group(obj):
    # Prefer top-level collection membership; fallback to first name token.
    cols = sorted([c.name for c in obj.users_collection])
    if cols:
        return cols[0]
    return obj.name.split('.')[0].split('_')[0]

groups = {}
rows = []
for obj in bpy.context.scene.objects:
    if obj.type != 'MESH':
        continue
    group = root_group(obj)
    groups.setdefault(group, []).append(obj)
    dims = [round(float(v), 3) for v in obj.dimensions]
    mats = sorted({m.name for m in obj.data.materials if m})
    rows.append({
        "group": group, "object": obj.name,
        "dimensions_m": dims,
        "vertices": len(obj.data.vertices),
        "polygons": len(obj.data.polygons),
        "materials": mats
    })

with open(os.path.join(OUTPUT_DIR, "baie_rois_objets.csv"), "w", newline="", encoding="utf-8-sig") as f:
    w = csv.DictWriter(f, fieldnames=["group","object","dimensions_m","vertices","polygons","materials"])
    w.writeheader()
    for r in rows:
        w.writerow({**r, "dimensions_m": json.dumps(r["dimensions_m"]), "materials": " | ".join(r["materials"])})

# JSON group summary for a clean matching workflow.
summary = {}
for name, objs in sorted(groups.items()):
    summary[name] = {
        "mesh_count": len(objs),
        "objects": [o.name for o in sorted(objs, key=lambda x:x.name)],
        "world_bounds": None
    }
    points = []
    for o in objs:
        for corner in o.bound_box:
            points.append(o.matrix_world @ Vector(corner))
    if points:
        summary[name]["world_bounds"] = {
            "min": [round(min(p[i] for p in points), 3) for i in range(3)],
            "max": [round(max(p[i] for p in points), 3) for i in range(3)]
        }
with open(os.path.join(OUTPUT_DIR, "baie_rois_groupes.json"), "w", encoding="utf-8") as f:
    json.dump(summary, f, ensure_ascii=False, indent=2)

# Make isolated orthographic thumbnails. Temporary camera/light are removed after each render.
scene = bpy.context.scene
scene.render.engine = 'BLENDER_EEVEE_NEXT'
scene.render.resolution_x = THUMB_SIZE
scene.render.resolution_y = THUMB_SIZE
scene.render.resolution_percentage = 100
scene.render.image_settings.file_format = 'PNG'
scene.render.film_transparent = False
scene.world.color = (0.08, 0.08, 0.08)

def render_group(name, objs):
    # Hide every mesh except this group.
    for o in bpy.data.objects:
        if o.type == 'MESH':
            o.hide_render = (o not in objs)
    pts = [o.matrix_world @ Vector(c) for o in objs for c in o.bound_box]
    if not pts:
        return None
    mn = Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts)))
    mx = Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))
    center = (mn + mx) * 0.5
    span = max(mx.x-mn.x, mx.y-mn.y, mx.z-mn.z, 1.0)
    cam_data = bpy.data.cameras.new("AUDIT_CAM")
    cam = bpy.data.objects.new("AUDIT_CAM", cam_data)
    scene.collection.objects.link(cam)
    cam.location = center + Vector((span*1.8, -span*2.4, span*1.5))
    direction = center - cam.location
    cam.rotation_euler = direction.to_track_quat('-Z', 'Y').to_euler()
    cam.data.type = 'ORTHO'
    cam.data.ortho_scale = span * 2.4
    scene.camera = cam
    light_data = bpy.data.lights.new("AUDIT_LIGHT", type='AREA')
    light = bpy.data.objects.new("AUDIT_LIGHT", light_data)
    scene.collection.objects.link(light)
    light.location = center + Vector((span, -span, span*2))
    light.data.energy = 1800
    light.data.shape = 'DISK'
    light.data.size = span
    scene.render.filepath = os.path.join(OUTPUT_DIR, name.replace('/', '_') + ".png")
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam, do_unlink=True)
    bpy.data.objects.remove(light, do_unlink=True)
    for o in bpy.data.objects:
        if o.type == 'MESH':
            o.hide_render = False
    return scene.render.filepath

for name, objs in sorted(groups.items()):
    render_group(name, objs)

print("AUDIT TERMINE :", len(groups), "groupes,", len(rows), "meshes")
print("Sorties :", OUTPUT_DIR)
```
