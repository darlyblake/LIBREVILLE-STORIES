"""Baie des Rois — landmark office building generators.

Creates two independent, editable GLB assets:
- FGIS: curved R+5/R+6 office block, glazed bands, vertical Padouk brise-soleil,
  planted terraces and a recessed commercial ground floor.
- COMILOG: raised glazed office volume, curved timber lattice double-skin,
  deep undulating canopy and a shaded public forecourt.

Run from repository root with Blender 5.x:
  blender --background --python tools/blender/create_baie_des_rois_landmarks.py

These are reference-based reconstructions, not survey-grade replicas. The
assets are exported at local origin and MUST be fitted to verified building
footprints before being attached to the world. No GPS position is guessed.
"""

import bpy
import math
import os
from mathutils import Vector

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "assets", "models", "baie_des_rois")
os.makedirs(OUT, exist_ok=True)


def reset():
    bpy.ops.object.select_all(action="SELECT")
    bpy.ops.object.delete(use_global=False)


def material(name, color, roughness=0.7, metallic=0.0):
    m = bpy.data.materials.new(name)
    m.diffuse_color = (*color, 1.0)
    m.use_nodes = True
    bsdf = next(n for n in m.node_tree.nodes if n.type == "BSDF_PRINCIPLED")
    bsdf.inputs["Base Color"].default_value = (*color, 1.0)
    bsdf.inputs["Roughness"].default_value = roughness
    bsdf.inputs["Metallic"].default_value = metallic
    return m


def mesh_obj(name, verts, faces, mat, collection=None):
    mesh = bpy.data.meshes.new(name + "_Mesh")
    mesh.from_pydata(verts, [], faces)
    mesh.materials.append(mat)
    mesh.update()
    obj = bpy.data.objects.new(name, mesh)
    (collection or bpy.context.collection).objects.link(obj)
    return obj


def cube(name, loc, dims, mat, bevel=0.0):
    bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
    obj = bpy.context.object
    obj.name = name
    obj.dimensions = dims
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    obj.data.materials.append(mat)
    if bevel:
        mod = obj.modifiers.new("Micro_bevel", "BEVEL")
        mod.width = bevel
        mod.segments = 2
        obj.modifiers.new("Weighted_normals", "WEIGHTED_NORMAL")
    return obj


# Static beams are accumulated by material and emitted as a few meshes.
# This avoids creating ~1,400 Blender objects for the COMILOG concept lattice.
_BEAM_BATCHES = {}


def beam(name, a, b, width, depth, mat, vertices=6):
    a, b = Vector(a), Vector(b)
    axis = (b - a).normalized()
    reference = Vector((0.0, 1.0, 0.0))
    if abs(axis.dot(reference)) > 0.92:
        reference = Vector((1.0, 0.0, 0.0))
    side = axis.cross(reference).normalized() * (width * 0.5)
    normal = axis.cross(side.normalized()).normalized() * (depth * 0.5)
    corners = [
        a - side - normal, a + side - normal,
        a + side + normal, a - side + normal,
        b - side - normal, b + side - normal,
        b + side + normal, b - side + normal,
    ]
    batch = _BEAM_BATCHES.setdefault(mat.name, {"material": mat, "verts": [], "faces": []})
    offset = len(batch["verts"])
    batch["verts"].extend(tuple(v) for v in corners)
    batch["faces"].extend(tuple(offset + i for i in face) for face in (
        (0, 1, 2, 3), (4, 7, 6, 5), (0, 4, 5, 1),
        (1, 5, 6, 2), (2, 6, 7, 3), (3, 7, 4, 0),
    ))


def flush_beams():
    for key, batch in list(_BEAM_BATCHES.items()):
        mesh_obj("Treillis_regroupe_" + key, batch["verts"], batch["faces"], batch["material"])
    _BEAM_BATCHES.clear()


def export_glb(filename):
    # Apply per-object modifiers BEFORE joining: Blender's Join keeps the
    # active object's modifier stack and would otherwise drop bevel/solidify
    # details from the other selected objects.
    for obj in list(bpy.context.scene.objects):
        if obj.type == "MESH" and len(obj.modifiers) > 0:
            bpy.ops.object.select_all(action="DESELECT")
            obj.select_set(True)
            bpy.context.view_layer.objects.active = obj
            bpy.ops.object.convert(target="MESH")

    # Merge repeated static pieces by material to keep draw calls low on GT 730.
    buckets = {}
    for obj in list(bpy.context.scene.objects):
        if obj.type != "MESH":
            continue
        mat = obj.data.materials[0] if len(obj.data.materials) else None
        key = mat.name if mat else "__no_material__"
        buckets.setdefault(key, []).append(obj)
    for key, objects in buckets.items():
        if len(objects) < 2:
            continue
        bpy.ops.object.select_all(action="DESELECT")
        for obj in objects:
            obj.select_set(True)
        bpy.context.view_layer.objects.active = objects[0]
        bpy.ops.object.join()
        bpy.context.object.name = "Merged_" + key.replace(" ", "_")
    bpy.ops.object.select_all(action="DESELECT")
    meshes = [obj for obj in bpy.context.scene.objects if obj.type == "MESH"]
    for obj in meshes:
        obj.select_set(True)
    if not meshes:
        raise RuntimeError("No mesh geometry generated for " + filename)
    bpy.context.view_layer.objects.active = meshes[0]
    path = os.path.join(OUT, filename)
    bpy.ops.export_scene.gltf(
        filepath=path,
        export_format="GLB",
        use_selection=True,
        export_apply=True,
        export_yup=True,
        export_texcoords=True,
        export_normals=True,
        export_materials="EXPORT",
    )
    print("BAIE_LANDMARK_EXPORTED", path, "objects", len(bpy.context.selected_objects))


def curved_band(name, radius_x, radius_y, z0, z1, start_deg, end_deg, segments, mat, thickness=0.12):
    verts, faces = [], []
    for i in range(segments + 1):
        a = math.radians(start_deg + (end_deg - start_deg) * i / segments)
        x, y = radius_x * math.cos(a), radius_y * math.sin(a)
        for z in (z0, z1):
            verts.append((x, y, z))
    for i in range(segments):
        k = i * 2
        faces.append((k, k + 2, k + 3, k + 1))
    obj = mesh_obj(name, verts, faces, mat)
    solid = obj.modifiers.new("Faible_epaisseur", "SOLIDIFY")
    solid.thickness = thickness
    bevel = obj.modifiers.new("Bords_doux", "BEVEL")
    bevel.width = 0.025
    bevel.segments = 2
    return obj


def create_fgis():
    reset()
    concrete = material("FGIS_Beton_sable_clair", (0.68, 0.65, 0.57), 0.86)
    glass = material("FGIS_Vitrage_bleu_fume", (0.075, 0.15, 0.18), 0.19, 0.18)
    padouk = material("FGIS_Padouk_huile", (0.36, 0.145, 0.055), 0.58)
    dark = material("FGIS_Menuiserie_anthracite", (0.075, 0.085, 0.082), 0.42, 0.55)
    planter = material("FGIS_Jardiniere_beton", (0.48, 0.47, 0.41), 0.9)
    foliage = material("FGIS_Vegetation", (0.12, 0.28, 0.10), 0.92)

    # Approximate massing only: 34 x 25 m, ground floor + six upper levels
    # (R+6 per the FMCT project sheet and 2024 ministry report; AGP reported R+5).
    # Reconcile against measured imagery
    # and the verified footprint before any in-world replacement.
    rx, ry = 17.0, 12.5
    start, end, seg = -22.0, 202.0, 64
    floor_h, floors = 3.35, 6
    base_z = 0.35

    # Ground plinth and commercial level.
    curved_band("FGIS_Socle_commercial", rx, ry, base_z, base_z + 3.2,
                start, end, seg, concrete, 0.35)
    curved_band("FGIS_Vitrine_RDC", rx - 0.32, ry - 0.32, base_z + 0.45,
                base_z + 2.95, start, end, seg, glass, 0.08)
    curved_band("FGIS_Bandeau_RDC", rx + 0.08, ry + 0.08, base_z + 3.0,
                base_z + 3.35, start, end, seg, dark, 0.12)

    # Upper office floors: continuous curved glazing with floor slabs.
    for level in range(1, floors + 1):
        z0 = base_z + 3.2 + (level - 1) * floor_h
        z1 = z0 + floor_h
        curved_band("FGIS_Vitrage_Niveau_%02d" % level, rx, ry, z0 + 0.22,
                    z1 - 0.22, start, end, seg, glass, 0.07)
        curved_band("FGIS_Dalle_Niveau_%02d" % level, rx + 0.28, ry + 0.28,
                    z0, z0 + 0.22, start, end, seg, concrete, 0.10)
        curved_band("FGIS_Bandeau_Niveau_%02d" % level, rx + 0.20, ry + 0.20,
                    z1 - 0.20, z1, start, end, seg, concrete, 0.08)

    # Tall vertical timber fins follow the curved perimeter.
    fin_count = 112
    for i in range(fin_count):
        a = math.radians(start + (end - start) * i / (fin_count - 1))
        x, y = (rx + 0.62) * math.cos(a), (ry + 0.62) * math.sin(a)
        fin = cube("FGIS_Lame_Padouk_%03d" % i, (x, y, base_z + 3.15 + floors * floor_h * 0.5),
                   (0.19, 0.19, floors * floor_h + 0.45), padouk, 0.025)
        fin.rotation_euler[2] = a + math.pi * 0.5

    # Vertical window mullions, kept lighter than the timber fins.
    for i in range(65):
        a = math.radians(start + (end - start) * i / 64)
        x, y = (rx + 0.05) * math.cos(a), (ry + 0.05) * math.sin(a)
        mullion = cube("FGIS_Montant_vitre_%02d" % i, (x, y, base_z + 3.2 + floors * floor_h * 0.5),
                       (0.045, 0.045, floors * floor_h - 0.35), dark, 0.0)
        mullion.rotation_euler[2] = a + math.pi * 0.5

    # Selected planted terraces, not a continuous green strip on every floor.
    for level in (2, 4, 6):
        z = base_z + 3.2 + level * floor_h - 0.12
        for j in range(15):
            a = math.radians(start + 15 + (end - start - 30) * j / 14)
            px, py = (rx + 0.92) * math.cos(a), (ry + 0.92) * math.sin(a)
            cube("FGIS_Jardiniere_%d_%02d" % (level, j), (px, py, z),
                 (1.05, 0.52, 0.38), planter, 0.07)
            # Low-poly foliage cluster.
            bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=1, radius=0.42,
                                                  location=(px, py, z + 0.38))
            leaf = bpy.context.object
            leaf.name = "FGIS_Plante_%d_%02d" % (level, j)
            leaf.scale = (1.0, 0.65, 0.48)
            leaf.data.materials.append(foliage)

    # Roof crown and compact rooftop plant enclosure.
    curved_band("FGIS_Acrotère_toiture", rx + 0.18, ry + 0.18,
                base_z + 3.2 + floors * floor_h,
                base_z + 3.2 + floors * floor_h + 0.38,
                start, end, seg, dark, 0.10)
    cube("FGIS_Local_technique_toiture", (0, 0, base_z + 3.2 + floors * floor_h + 0.75),
         (8.0, 5.0, 1.1), concrete, 0.12)

    # Ground-level recessed entrance and shaded public frontage.
    cube("FGIS_Marquise_entree", (0, -ry - 1.25, 3.15), (10.0, 2.5, 0.22), padouk, 0.08)
    for x in (-4.4, 4.4):
        cube("FGIS_Poteau_entree", (x, -ry - 1.15, 1.65), (0.18, 0.18, 3.0), dark, 0.025)

    export_glb("fgis_baie_des_rois.glb")


def create_comilog():
    reset()
    glass = material("COMILOG_Vitrage_fume", (0.055, 0.13, 0.16), 0.18, 0.18)
    padouk = material("COMILOG_Padouk_lamelle", (0.43, 0.20, 0.085), 0.56)
    concrete = material("COMILOG_Beton_clair", (0.66, 0.64, 0.57), 0.88)
    dark = material("COMILOG_Acier_fonce", (0.055, 0.065, 0.065), 0.42, 0.62)
    green = material("COMILOG_Paysage", (0.13, 0.30, 0.12), 0.9)

    # Raised office bar with a broad public void below.
    length, depth, height = 48.0, 19.0, 16.0
    base_z = 6.2
    cube("COMILOG_Volume_vitre", (0, 0, base_z + height * 0.5),
         (length, depth, height), glass, 0.35)
    # Slab bands and fine glazing grid.
    for level in range(1, 5):
        z = base_z + level * (height / 5.0)
        cube("COMILOG_Dalle_laterale_%d" % level, (0, 0, z),
             (length + 0.45, depth + 0.3, 0.22), concrete, 0.05)
    for x in range(-23, 24, 2):
        cube("COMILOG_Montant_vitre_%d" % x, (float(x), -depth * 0.5 - 0.08, base_z + height * 0.5),
             (0.055, 0.07, height - 0.5), dark, 0.0)

    # Raised supports and open public ground floor.
    for x in (-20, -10, 0, 10, 20):
        for y in (-7.5, 7.5):
            cube("COMILOG_Pilotis_%d_%d" % (x, int(y)), (x, y, base_z * 0.5),
                 (0.55, 0.55, base_z), concrete, 0.06)
    cube("COMILOG_Plateforme_publique", (0, 0, 0.25),
         (length + 5.0, depth + 10.0, 0.5), concrete, 0.12)

    # A curved, deep canopy projects beyond the office bar. The lattice is
    # modeled as crossing timber diagonals in a parametric curved surface.
    canopy_len, canopy_depth = 56.0, 15.0
    nx, ny = 48, 14
    def canopy_point(u, v):
        x = (u - 0.5) * canopy_len
        y = -depth * 0.5 - 1.2 - v * canopy_depth
        z = 7.0 + 2.1 * math.sin(math.pi * u) + 0.45 * math.sin(math.pi * v)
        return Vector((x, y, z))

    # Diamond mesh: two diagonal families, repeated across the curved canopy.
    for row in range(ny):
        for col in range(nx):
            u0, u1 = col / nx, (col + 1) / nx
            v0, v1 = row / ny, (row + 1) / ny
            p00, p10 = canopy_point(u0, v0), canopy_point(u1, v0)
            p01, p11 = canopy_point(u0, v1), canopy_point(u1, v1)
            beam("COMILOG_Treillis_Diag_A_%02d_%02d" % (row, col), p00, p11,
                 0.085, 0.11, padouk)
            beam("COMILOG_Treillis_Diag_B_%02d_%02d" % (row, col), p10, p01,
                 0.085, 0.11, padouk)

    # Outer perimeter beams and edge supports.
    for col in range(nx):
        u0, u1 = col / nx, (col + 1) / nx
        beam("COMILOG_Rive_avant_%02d" % col, canopy_point(u0, 1.0),
             canopy_point(u1, 1.0), 0.16, 0.18, padouk)
    for x in (-24, 24):
        beam("COMILOG_Poteau_auvent_%d" % x, (x, -depth * 0.5 - canopy_depth, 0.4),
             (x, -depth * 0.5 - canopy_depth, 7.0), 0.35, 0.35, concrete)

    # Green forecourt islands and a few restrained low-poly trees.
    for x in (-18, -6, 8, 20):
        cube("COMILOG_Jardiniere_paysage_%d" % x, (x, -depth * 0.5 - 5.0, 0.48),
             (5.0, 2.8, 0.28), green, 0.14)

    # Emit the whole timber lattice as one mesh before the final material merge.
    flush_beams()

    # IMPORTANT: the published Maissa source describes this as a competition
    # entry/concept. Keep the asset clearly named as a concept; do not place it
    # in the live world as an existing constructed building without new proof.
    export_glb("comilog_concept_baie_des_rois.glb")


if __name__ == "__main__":
    create_fgis()
    create_comilog()
