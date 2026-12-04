"""Create localized, non-destructive dent variants for the separated pilot doors.

Run with Blender 4.3.2 background mode. The source GLB and door-split blend stay unchanged.
Each exported GLB contains one replacement mesh named DamageVariant with source materials
and UVs, suitable for assigning to the matching imported MeshInstance3D.mesh in Godot.
"""
from __future__ import annotations

import json
import math
from pathlib import Path

import bpy
from mathutils import Vector

ROOT = Path(__file__).resolve().parents[1]
MODEL_DIR = ROOT / "assets/models/vehicles/realistic/boxy-off-roader"
SOURCE = MODEL_DIR / "boxy-off-roader-doors.glb"
OUTPUT_DIR = MODEL_DIR / "damage_variants"
MANIFEST = ROOT / "evidence/boxy-off-roader-damage-variants.json"

DOORS = {
    "FL": {"side": 1.0, "center": (0.84, -0.38, 1.02)},
    "FR": {"side": -1.0, "center": (-0.84, -0.38, 1.02)},
    "RL": {"side": 1.0, "center": (0.84, 0.56, 1.02)},
    "RR": {"side": -1.0, "center": (-0.84, 0.56, 1.02)},
}
RADII = Vector((0.22, 0.27, 0.20))
DENT_DEPTH = 0.085


def clear_scene() -> None:
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)


def create_variant(code: str, profile: dict) -> dict:
    clear_scene()
    bpy.ops.import_scene.gltf(filepath=str(SOURCE))
    source = bpy.data.objects.get(f"Door_{code}")
    if source is None or source.type != "MESH":
        raise RuntimeError(f"Missing separated Door_{code} mesh in pilot GLB")

    original_world = source.matrix_world.copy()
    source_mesh = source.data
    mesh = source_mesh.copy()
    mesh.name = f"Door_{code}_Dented_Mesh"
    variant = bpy.data.objects.new("DamageVariant", mesh)
    bpy.context.scene.collection.objects.link(variant)
    variant.matrix_world = original_world

    paint_slots = {
        index for index, material in enumerate(mesh.materials)
        if material is not None and material.name.startswith("Paint_")
    }
    painted_vertices = set()
    for polygon in mesh.polygons:
        if polygon.material_index in paint_slots:
            painted_vertices.update(polygon.vertices)
    if len(painted_vertices) < 100:
        raise RuntimeError(f"Door_{code}: too few painted vertices to deform safely")

    center = Vector(profile["center"])
    inverse = original_world.inverted()
    moved = 0
    maximum_offset = 0.0
    for vertex_index in painted_vertices:
        vertex = mesh.vertices[vertex_index]
        world_position = original_world @ vertex.co
        delta = world_position - center
        normalized = math.sqrt(sum((delta[axis] / RADII[axis]) ** 2 for axis in range(3)))
        if normalized >= 1.0:
            continue
        weight = (1.0 - normalized * normalized) ** 2
        inward_world = Vector((-profile["side"] * DENT_DEPTH * weight, 0.0, 0.0))
        vertex.co += inverse.to_3x3() @ inward_world
        moved += 1
        maximum_offset = max(maximum_offset, DENT_DEPTH * weight)

    if moved < 12:
        raise RuntimeError(f"Door_{code}: dent touched only {moved} vertices; refusing export")

    mesh.update()
    bpy.context.view_layer.update()
    output = OUTPUT_DIR / f"door-{code.lower()}-dented.glb"
    bpy.ops.object.select_all(action="DESELECT")
    variant.select_set(True)
    bpy.context.view_layer.objects.active = variant
    bpy.ops.export_scene.gltf(
        filepath=str(output),
        export_format="GLB",
        use_selection=True,
        export_animations=False,
        export_apply=False,
        export_image_format="AUTO",
    )
    print("DAMAGE_VARIANT_EXPORTED", code, "vertices", moved, "depth_m", round(maximum_offset, 4), "path", output)
    return {
        "component_id": f"door_{code.lower()}",
        "source_node": f"Door_{code}",
        "variant_node": "DamageVariant",
        "variant_file": str(output.relative_to(ROOT)),
        "deformed_painted_vertices": moved,
        "maximum_inward_displacement_m": round(maximum_offset, 4),
        "radius_m": [round(value, 3) for value in RADII],
        "material_slots": [material.name if material else None for material in mesh.materials],
        "uv_layers": [layer.name for layer in mesh.uv_layers],
    }


def main() -> None:
    if not SOURCE.is_file():
        raise FileNotFoundError(f"Door source GLB not found: {SOURCE}")
    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    results = [create_variant(code, profile) for code, profile in DOORS.items()]
    MANIFEST.write_text(json.dumps({"source": str(SOURCE), "blender": bpy.app.version_string, "variants": results}, indent=2), encoding="utf-8")
    print("DAMAGE_VARIANT_MANIFEST", MANIFEST)


if __name__ == "__main__":
    main()
