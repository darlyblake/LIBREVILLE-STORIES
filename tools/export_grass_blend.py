import bpy
import json
import os
import sys
from mathutils import Vector

def arg_value(flag, default):
    args = sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else []
    return args[args.index(flag) + 1] if flag in args else default

output_dir = os.path.abspath(arg_value("--output-dir", "build/grass"))
os.makedirs(output_dir, exist_ok=True)
glb_path = os.path.join(output_dir, "grass_source.glb")
report_path = os.path.join(output_dir, "grass_inspection.json")

scene = bpy.context.scene
objects = list(scene.objects)
mesh_objects = [obj for obj in objects if obj.type == "MESH"]
materials = {}
for obj in mesh_objects:
    for slot in obj.material_slots:
        if slot.material:
            materials[slot.material.name] = {
                "name": slot.material.name,
                "nodes": bool(slot.material.use_nodes),
                "blend_method": getattr(slot.material, "blend_method", "OPAQUE"),
            }

actions = []
if bpy.data.actions:
    for action in bpy.data.actions:
        actions.append({
            "name": action.name,
            "frame_range": [float(action.frame_range[0]), float(action.frame_range[1])],
            "fcurves": len(action.fcurves),
        })

bounds_min = [float("inf")] * 3
bounds_max = [float("-inf")] * 3
for obj in mesh_objects:
    for corner in obj.bound_box:
        world = obj.matrix_world @ Vector(corner)
        for axis in range(3):
            bounds_min[axis] = min(bounds_min[axis], float(world[axis]))
            bounds_max[axis] = max(bounds_max[axis], float(world[axis]))

report = {
    "blender_version": bpy.app.version_string,
    "source": "grass.blend",
    "scene": scene.name,
    "objects_total": len(objects),
    "mesh_objects": len(mesh_objects),
    "vertices": sum(len(obj.data.vertices) for obj in mesh_objects),
    "polygons": sum(len(obj.data.polygons) for obj in mesh_objects),
    "materials": list(materials.values()),
    "actions": actions,
    "dimensions_world": [
        bounds_max[i] - bounds_min[i] if mesh_objects else 0.0 for i in range(3)
    ],
    "mesh_object_names": [obj.name for obj in mesh_objects],
}
with open(report_path, "w", encoding="utf-8") as stream:
    json.dump(report, stream, ensure_ascii=False, indent=2)

if not mesh_objects:
    raise RuntimeError("grass.blend ne contient aucun objet Mesh exportable.")

bpy.ops.object.select_all(action="DESELECT")
for obj in mesh_objects:
    obj.select_set(True)
bpy.context.view_layer.objects.active = mesh_objects[0]

result = bpy.ops.export_scene.gltf(
    filepath=glb_path,
    export_format="GLB",
    use_selection=True,
    export_apply=True,
    export_animations=True,
    export_skins=True,
    export_morph=True,
    export_materials="EXPORT",
    export_image_format="AUTO",
)
if "FINISHED" not in result or not os.path.isfile(glb_path):
    raise RuntimeError("Échec de l'export GLB de grass.blend.")

report["glb_bytes"] = os.path.getsize(glb_path)
with open(report_path, "w", encoding="utf-8") as stream:
    json.dump(report, stream, ensure_ascii=False, indent=2)

print("GRASS_BLEND_REPORT=" + json.dumps(report, ensure_ascii=False))
print("GLB_EXPORT=" + glb_path)
