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
if not mesh_objects:
    raise RuntimeError("grass.blend ne contient aucun objet Mesh exportable.")

# Keep armatures and empty parents so a rigged/animated grass asset is not flattened
# or exported without its skeleton. Cameras and lights are deliberately excluded.
export_objects = set(mesh_objects)
for mesh_obj in mesh_objects:
    parent = mesh_obj.parent
    while parent is not None:
        if parent.type in {"ARMATURE", "EMPTY"}:
            export_objects.add(parent)
        parent = parent.parent
for obj in objects:
    if obj.type == "ARMATURE" and any(mod.type == "ARMATURE" and mod.object == obj
                                     for mesh in mesh_objects for mod in mesh.modifiers):
        export_objects.add(obj)

materials = {}
for obj in mesh_objects:
    for slot in obj.material_slots:
        material = slot.material
        if not material:
            continue
        info = {
            "name": material.name,
            "nodes": bool(material.use_nodes),
            "blend_method": getattr(material, "surface_render_method",
                                    getattr(material, "blend_method", "OPAQUE")),
            "image_textures": [],
        }
        if material.use_nodes and material.node_tree:
            for node in material.node_tree.nodes:
                if node.type == "TEX_IMAGE" and node.image:
                    info["image_textures"].append({
                        "name": node.image.name,
                        "size": list(node.image.size),
                        "packed": bool(node.image.packed_file),
                        "filepath": node.image.filepath,
                    })
        materials[material.name] = info

actions = []
for action in bpy.data.actions:
    curves = getattr(action, "fcurves", [])
    actions.append({
        "name": action.name,
        "frame_range": [float(action.frame_range[0]), float(action.frame_range[1])],
        "fcurves": len(curves),
    })

depsgraph = bpy.context.evaluated_depsgraph_get()
bounds_min = [float("inf")] * 3
bounds_max = [float("-inf")] * 3
evaluated_vertices = 0
evaluated_polygons = 0
object_details = []
for obj in mesh_objects:
    evaluated = obj.evaluated_get(depsgraph)
    evaluated_mesh = evaluated.to_mesh()
    try:
        evaluated_vertices += len(evaluated_mesh.vertices)
        evaluated_polygons += len(evaluated_mesh.polygons)
        for corner in obj.bound_box:
            world = obj.matrix_world @ Vector(corner)
            for axis in range(3):
                bounds_min[axis] = min(bounds_min[axis], float(world[axis]))
                bounds_max[axis] = max(bounds_max[axis], float(world[axis]))
        object_details.append({
            "name": obj.name,
            "vertices": len(evaluated_mesh.vertices),
            "polygons": len(evaluated_mesh.polygons),
            "dimensions": [float(v) for v in obj.dimensions],
            "modifiers": [modifier.type for modifier in obj.modifiers],
            "parent": obj.parent.name if obj.parent else None,
        })
    finally:
        evaluated.to_mesh_clear()

report = {
    "blender_version": bpy.app.version_string,
    "source": "grass.blend",
    "scene": scene.name,
    "objects_total": len(objects),
    "mesh_objects": len(mesh_objects),
    "export_objects": len(export_objects),
    "vertices_evaluated": evaluated_vertices,
    "polygons_evaluated": evaluated_polygons,
    "materials": list(materials.values()),
    "actions": actions,
    "dimensions_world": [
        bounds_max[i] - bounds_min[i] for i in range(3)
    ],
    "mesh_objects_detail": object_details,
}

bpy.ops.object.select_all(action="DESELECT")
for obj in export_objects:
    obj.select_set(True)
bpy.context.view_layer.objects.active = mesh_objects[0]

# Detect exporter capabilities instead of relying on version-specific options.
operator_properties = bpy.ops.export_scene.gltf.get_rna_type().properties.keys()
export_options = {
    "filepath": glb_path,
    "export_format": "GLB",
    "use_selection": True,
    "export_apply": True,
    "export_animations": bool(actions),
    "export_materials": "EXPORT",
}
optional_options = {
    "export_skins": True,
    "export_morph": True,
    "export_image_format": "AUTO",
    "export_yup": True,
}
for key, value in optional_options.items():
    if key in operator_properties:
        export_options[key] = value

result = bpy.ops.export_scene.gltf(**export_options)
if "FINISHED" not in result or not os.path.isfile(glb_path):
    raise RuntimeError("Échec de l'export GLB de grass.blend.")

report["glb_bytes"] = os.path.getsize(glb_path)
report["exported_actions"] = bool(actions)
with open(report_path, "w", encoding="utf-8") as stream:
    json.dump(report, stream, ensure_ascii=False, indent=2)

print("GRASS_BLEND_REPORT=" + json.dumps(report, ensure_ascii=False))
print("GLB_EXPORT=" + glb_path)
