"""Prepare the active Blender character for modular clothing and facial rig checks.

Run in Blender 5.3 with the character selected/active:
  blender --python tools/blender/prepare_npc_modular.py
Or open the character, select its mesh/armature objects, then run this script.

Safe by default: does not modify geometry, weights, materials, or shape keys.
Set SPLIT_MESHES_BY_MATERIAL = True only on a saved copy when garments are
already assigned distinct materials. That optional operation separates mesh
faces by material; it cannot identify garments fused into a shared material.
"""
import bpy
import re
from pathlib import Path

SPLIT_MESHES_BY_MATERIAL = False
REPORT_PATH = bpy.path.abspath("//npc_modular_audit.txt")

CATEGORIES = {
    "BODY": ("body", "skin", "face", "head", "arm", "leg", "hand", "foot", "corps", "peau", "visage", "tete"),
    "TOP": ("shirt", "tshirt", "t-shirt", "top", "blouse", "dress", "robe", "chemise", "polo", "sweater"),
    "BOTTOM": ("pants", "trouser", "jeans", "short", "skirt", "jupe", "pantalon"),
    "OUTERWEAR": ("jacket", "coat", "vest", "hoodie", "cardigan", "veste", "manteau", "gilet"),
    "ACCESSORIES": ("shoe", "boot", "hat", "cap", "glasses", "bag", "belt", "watch", "chapeau", "lunette", "chaussure"),
    "HAIR": ("hair", "beard", "eyebrow", "cheveu", "barbe", "sourcil"),
}
FACE_KEYS = {
    "NEUTRAL": ("neutral",),
    "SMILE": ("smile", "happy", "mouthsmile"),
    "SAD": ("sad", "frown", "mouthfrown"),
    "ANGRY": ("angry", "browdown"),
    "SURPRISED": ("surprise", "jawopen", "mouthopen"),
    "BLINK": ("blink", "eyelidclose", "closeeyes"),
}

def norm(value):
    return re.sub(r"[^a-z0-9]", "", value.lower())

def classify(names):
    text = norm(" ".join(names))
    for category, words in CATEGORIES.items():
        if any(norm(word) in text for word in words):
            return category
    return "UNSORTED"

def selected_character_objects():
    selected = list(bpy.context.selected_objects)
    if not selected and bpy.context.active_object:
        selected = [bpy.context.active_object]
    return selected

def ensure_collection(name):
    collection = bpy.data.collections.get(name)
    if collection is None:
        collection = bpy.data.collections.new(name)
        bpy.context.scene.collection.children.link(collection)
    return collection

def move_to_category(obj, category):
    collection = ensure_collection("NPC_PREP_" + category)
    if collection not in obj.users_collection:
        for old in list(obj.users_collection):
            old.objects.unlink(obj)
        collection.objects.link(obj)

def material_names(obj):
    return [slot.material.name for slot in obj.material_slots if slot.material]

def shape_key_names(obj):
    if obj.type != "MESH" or obj.data.shape_keys is None:
        return []
    return [key.name for key in obj.data.shape_keys.key_blocks if key.name != "Basis"]

def facial_support(all_keys):
    normalized = [(name, norm(name)) for name in all_keys]
    result = {}
    for expression, aliases in FACE_KEYS.items():
        matches = [original for original, clean in normalized
                   if any(norm(alias) in clean for alias in aliases)]
        result[expression] = matches
    return result

def split_by_material(obj):
    if obj.type != "MESH" or len(obj.material_slots) < 2:
        return []
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj
    before = set(bpy.data.objects)
    try:
        bpy.ops.object.mode_set(mode="EDIT")
        bpy.ops.mesh.select_all(action="SELECT")
        bpy.ops.mesh.separate(type="MATERIAL")
        bpy.ops.object.mode_set(mode="OBJECT")
    except Exception as exc:
        try:
            bpy.ops.object.mode_set(mode="OBJECT")
        except Exception:
            pass
        print("Material separation skipped for", obj.name, ":", exc)
        return []
    return [item for item in bpy.data.objects if item not in before]

def main():
    objects = selected_character_objects()
    if not objects:
        raise RuntimeError("Select the imported character mesh(es) and armature first.")

    mesh_objects = [obj for obj in objects if obj.type == "MESH"]
    armatures = [obj for obj in objects if obj.type == "ARMATURE"]
    if not mesh_objects:
        raise RuntimeError("No selected mesh found. Select the character mesh and armature.")

    lines = [
        "LIBREVILLE STORIES — NPC MODULAR PREPARATION",
        "Scene: " + bpy.context.scene.name,
        "Selected objects: " + str(len(objects)),
        "Armatures: " + (", ".join(obj.name for obj in armatures) or "NONE"),
        "",
        "OBJECT AUDIT",
    ]
    all_shape_keys = []
    for obj in mesh_objects:
        materials = material_names(obj)
        category = classify([obj.name, obj.data.name] + materials)
        keys = shape_key_names(obj)
        all_shape_keys.extend(keys)
        move_to_category(obj, category)
        lines.append(
            f"{obj.name} | category={category} | vertices={len(obj.data.vertices)} "
            f"| materials={materials} | shape_keys={keys}"
        )
        if SPLIT_MESHES_BY_MATERIAL and len(materials) > 1:
            new_parts = split_by_material(obj)
            for part in new_parts:
                part_category = classify([part.name, part.data.name] + material_names(part))
                move_to_category(part, part_category)
                lines.append(f"  separated: {part.name} -> {part_category}")

    for obj in armatures:
        move_to_category(obj, "RIG")

    expressions = facial_support(all_shape_keys)
    lines += ["", "FACIAL MORPH TARGET AUDIT"]
    for expression, matches in expressions.items():
        lines.append(f"{expression}: {matches if matches else 'NOT FOUND'}")

    lines += [
        "",
        "IMPORTANT",
        "- Collections are organizational only; no garment was fabricated.",
        "- If clothing shares one mesh AND one material with the body, manually separate it in Edit Mode.",
        "- Facial expressions require existing shape keys or a face rig; this script does not invent them.",
        "- Check armature modifiers, vertex groups, weights, and deformation after any separation.",
        "- Save a .blend copy before enabling SPLIT_MESHES_BY_MATERIAL.",
        "- Export GLB only after visual checks; preserve the original source file.",
    ]
    report = "\\n".join(lines) + "\\n"
    Path(REPORT_PATH).write_text(report, encoding="utf-8")
    print(report)
    print("Audit report written to:", REPORT_PATH)

if __name__ == "__main__":
    main()
