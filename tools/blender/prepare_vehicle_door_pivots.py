"""Blender UI helper: create hinge pivots for already separated door meshes.

Workflow:
1. Import a vehicle GLB.
2. Separate the actual door panels from the body mesh and rename them Door_FL,
   Door_FR, Door_RL, Door_RR (or Door_Hatch).
3. Select one or more of those door mesh objects.
4. Run this file in Blender's Text Editor, then press F3 and run
   "Prepare Vehicle Door Pivots".

Vehicle axis convention in this project: front = +Z, left = +X, up = +Y.
The helper does NOT cut geometry or guess which polygons are a door.
"""
import bpy
import re
from mathutils import Vector, Matrix

DOOR_RE = re.compile(r"^Door_(FL|FR|RL|RR|Hatch)$", re.IGNORECASE)

def hinge_position(obj, suffix):
    world_corners = [obj.matrix_world @ Vector(corner) for corner in obj.bound_box]
    min_x = min(v.x for v in world_corners)
    max_x = max(v.x for v in world_corners)
    min_y = min(v.y for v in world_corners)
    max_y = max(v.y for v in world_corners)
    max_z = max(v.z for v in world_corners)

    if suffix.upper() in ("FL", "RL"):
        hinge_x = max_x
    elif suffix.upper() in ("FR", "RR"):
        hinge_x = min_x
    else:
        # Hatch/tailgate is not a side door. Its hinge axis is horizontal;
        # leave it for a dedicated tailgate rig rather than applying a door pivot.
        raise ValueError("Door_Hatch needs a dedicated hatch rig, not a side-door pivot.")
    return Vector((hinge_x, (min_y + max_y) * 0.5, max_z))

class OBJECT_OT_prepare_vehicle_door_pivots(bpy.types.Operator):
    bl_idname = "object.prepare_vehicle_door_pivots"
    bl_label = "Prepare Vehicle Door Pivots"
    bl_options = {"REGISTER", "UNDO"}

    def execute(self, context):
        selected = [obj for obj in context.selected_objects if obj.type == "MESH"]
        prepared = 0
        skipped = []
        for obj in selected:
            match = DOOR_RE.match(obj.name)
            if not match:
                skipped.append(obj.name)
                continue
            suffix = match.group(1)
            if suffix.lower() == "hatch":
                skipped.append(obj.name + " (requires hatch-specific rig)")
                continue

            pivot_name = "Pivot_" + suffix.upper()
            existing = bpy.data.objects.get(pivot_name)
            if existing:
                skipped.append(obj.name + " (pivot already exists: " + pivot_name + ")")
                continue

            hinge = hinge_position(obj, suffix)
            pivot = bpy.data.objects.new(pivot_name, None)
            pivot.empty_display_type = "PLAIN_AXES"
            pivot.empty_display_size = 0.18
            context.collection.objects.link(pivot)
            pivot.matrix_world = Matrix.Translation(hinge)

            # Move the mesh origin to the hinge without moving the visible geometry.
            context.scene.cursor.location = hinge
            bpy.ops.object.select_all(action="DESELECT")
            obj.select_set(True)
            context.view_layer.objects.active = obj
            bpy.ops.object.origin_set(type="ORIGIN_CURSOR")
            # Keep the post-origin transform: the mesh origin is now exactly
            # at the hinge while the visible vertices remain in their old place.
            hinge_origin_world = obj.matrix_world.copy()
            obj.parent = pivot
            obj.matrix_world = hinge_origin_world
            prepared += 1

        self.report({"INFO"}, "%d pivot(s) created. Skipped: %s" % (prepared, ", ".join(skipped) if skipped else "none"))
        return {"FINISHED"}

def register():
    try:
        bpy.utils.unregister_class(OBJECT_OT_prepare_vehicle_door_pivots)
    except Exception:
        pass
    bpy.utils.register_class(OBJECT_OT_prepare_vehicle_door_pivots)

register()
