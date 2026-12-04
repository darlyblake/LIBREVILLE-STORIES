@tool
extends EditorScript
## Audit non destructif de la carte GLB V01.
## Ouvrir ce script dans Godot puis utiliser Fichier > Exécuter (Ctrl+Shift+X).
## Rapport : user://baie_v01_audit.txt

const MAP_PATH := "res://baie des rois/Baie_des_Rois_reproduction_photos_corrigee.glb"
const REPORT_PATH := "user://baie_v01_audit.txt"

var _lines: PackedStringArray = []
var _mesh_lines: PackedStringArray = []
var _mesh_count := 0
var _surface_count := 0
var _vertex_count := 0
var _triangle_count := 0
var _texture_count := 0
var _missing_texture_count := 0
var _bounds_min := Vector3(INF, INF, INF)
var _bounds_max := Vector3(-INF, -INF, -INF)
var _category_counts := {
	"road": 0, "street": 0, "sidewalk": 0, "trottoir": 0,
	"building": 0, "batiment": 0, "terrain": 0, "ground": 0,
	"water": 0, "eau": 0, "spawn": 0
}

func _run() -> void:
	_lines.clear()
	_mesh_lines.clear()
	_mesh_count = 0
	_surface_count = 0
	_vertex_count = 0
	_triangle_count = 0
	_texture_count = 0
	_missing_texture_count = 0
	_bounds_min = Vector3(INF, INF, INF)
	_bounds_max = Vector3(-INF, -INF, -INF)
	for key in _category_counts:
		_category_counts[key] = 0

	_lines.append("LIBREVILLE STORIES — AUDIT CARTE V01")
	_lines.append("Fichier : " + MAP_PATH)
	_lines.append("Godot : " + Engine.get_version_info().string)
	_lines.append("")

	if not ResourceLoader.exists(MAP_PATH):
		_lines.append("ERREUR : ressource GLB introuvable ou non importée.")
		_write_report()
		push_error("Audit V01 : GLB introuvable : " + MAP_PATH)
		return

	var packed := load(MAP_PATH) as PackedScene
	if packed == null:
		_lines.append("ERREUR : le GLB n'a pas pu être chargé comme PackedScene.")
		_write_report()
		push_error("Audit V01 : impossible de charger le GLB.")
		return

	var instance := packed.instantiate()
	if not (instance is Node3D):
		_lines.append("ERREUR : la racine GLB n'est pas un Node3D.")
		instance.free()
		_write_report()
		return

	_lines.append("RACINE : " + instance.name)
	_walk(instance, Transform3D.IDENTITY, instance.name)
	_lines.append("")
	_lines.append("SYNTHÈSE GÉOMÉTRIQUE")
	_lines.append("Maillages : %d" % _mesh_count)
	_lines.append("Surfaces : %d" % _surface_count)
	_lines.append("Sommets : %d" % _vertex_count)
	_lines.append("Triangles estimés : %d" % _triangle_count)
	if _mesh_count > 0:
		_lines.append("AABB globale (unités Godot, normalement mètres si le GLB est à l'échelle) :")
		_lines.append("  Min : " + str(_bounds_min))
		_lines.append("  Max : " + str(_bounds_max))
		_lines.append("  Dimensions : " + str(_bounds_max - _bounds_min))
		_lines.append("  Centre : " + str((_bounds_min + _bounds_max) * 0.5))

	_lines.append("")
	_lines.append("INDICES DE CLASSIFICATION PAR NOM (indicatifs uniquement)")
	for key in _category_counts:
		_lines.append("  %s : %d" % [key, _category_counts[key]])

	_lines.append("")
	_lines.append("INVENTAIRE DES MAILLAGES (chemin | position | rotation degrés | échelle | dimensions locales)")
	for mesh_line in _mesh_lines:
		_lines.append(mesh_line)

	_lines.append("")
	_lines.append("TEXTURES")
	_lines.append("Références Texture2D inspectées : %d" % _texture_count)
	_lines.append("Chemins de texture non résolus : %d" % _missing_texture_count)
	_lines.append("")
	_lines.append("LIMITES DE L'AUDIT")
	_lines.append("- Les dimensions sont calculées après les transformations des nœuds du GLB.")
	_lines.append("- L'unité source et le nord géographique doivent être confirmés avec un repère réel connu.")
	_lines.append("- Les noms ne prouvent pas qu'un objet est une route, un trottoir ou un bâtiment.")
	_lines.append("- Les collisions, le joueur et les véhicules ne sont pas modifiés.")
	_lines.append("- Aucune géométrie, texture ou transformation du GLB n'est modifiée.")

	instance.free()
	_write_report()
	print("Audit carte V01 terminé. Rapport : " + ProjectSettings.globalize_path(REPORT_PATH))

func _walk(node: Node, parent_transform: Transform3D, node_path: String) -> void:
	var current_transform := parent_transform
	if node is Node3D:
		current_transform = parent_transform * (node as Node3D).transform

	var lower_name := node.name.to_lower()
	for category in _category_counts:
		if lower_name.contains(category):
			_category_counts[category] += 1

	if node is MeshInstance3D:
		var mesh_instance := node as MeshInstance3D
		var mesh := mesh_instance.mesh
		if mesh != null:
			_mesh_count += 1
			var mesh_bounds := mesh.get_aabb()
			var dimensions := mesh_bounds.size
			var rotation_degrees := current_transform.basis.get_euler() * (180.0 / PI)
			var scale_value := current_transform.basis.get_scale()
			_mesh_lines.append("%s | pos=%s | rot=%s | scale=%s | AABB=%s" % [
				node_path,
				str(current_transform.origin),
				str(rotation_degrees),
				str(scale_value),
				str(dimensions)
			])

			for corner_index in range(8):
				var corner := Vector3(
					mesh_bounds.position.x + (mesh_bounds.size.x if (corner_index & 1) != 0 else 0.0),
					mesh_bounds.position.y + (mesh_bounds.size.y if (corner_index & 2) != 0 else 0.0),
					mesh_bounds.position.z + (mesh_bounds.size.z if (corner_index & 4) != 0 else 0.0)
				)
				var world_corner := current_transform * corner
				_bounds_min.x = minf(_bounds_min.x, world_corner.x)
				_bounds_min.y = minf(_bounds_min.y, world_corner.y)
				_bounds_min.z = minf(_bounds_min.z, world_corner.z)
				_bounds_max.x = maxf(_bounds_max.x, world_corner.x)
				_bounds_max.y = maxf(_bounds_max.y, world_corner.y)
				_bounds_max.z = maxf(_bounds_max.z, world_corner.z)

			for surface_index in range(mesh.get_surface_count()):
				_surface_count += 1
				var arrays := mesh.surface_get_arrays(surface_index)
				if arrays.size() > Mesh.ARRAY_VERTEX and arrays[Mesh.ARRAY_VERTEX] is PackedVector3Array:
					var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
					_vertex_count += vertices.size()
					var index_array = arrays[Mesh.ARRAY_INDEX] if arrays.size() > Mesh.ARRAY_INDEX else null
					if index_array is PackedInt32Array:
						_triangle_count += int(index_array.size() / 3)
					else:
						_triangle_count += int(vertices.size() / 3)

				_inspect_material(mesh.surface_get_material(surface_index), node_path, "matériau")
				_inspect_material(mesh_instance.get_surface_override_material(surface_index), node_path, "override_surface_%d" % surface_index)

			_inspect_material(mesh_instance.material_override, node_path, "override_global")

	for child in node.get_children():
		_walk(child, current_transform, node_path + "/" + child.name)

func _inspect_material(material: Material, owner_path: String, slot_prefix: String) -> void:
	if material == null:
		return
	if material is BaseMaterial3D:
		var base := material as BaseMaterial3D
		_inspect_texture(base.albedo_texture, owner_path, slot_prefix + ":albedo")
		_inspect_texture(base.normal_texture, owner_path, slot_prefix + ":normal")
		_inspect_texture(base.ao_texture, owner_path, slot_prefix + ":ao")
		if base is StandardMaterial3D:
			var standard := base as StandardMaterial3D
			_inspect_texture(standard.roughness_texture, owner_path, slot_prefix + ":roughness")
			_inspect_texture(standard.metallic_texture, owner_path, slot_prefix + ":metallic")
			_inspect_texture(standard.emission_texture, owner_path, slot_prefix + ":emission")
	elif material is ShaderMaterial:
		var shader_material := material as ShaderMaterial
		if shader_material.shader == null:
			_lines.append("SHADER SANS RESSOURCE : " + owner_path)
			return
		for uniform_info in shader_material.shader.get_shader_uniform_list():
			var uniform_name := StringName(uniform_info.get("name", ""))
			var value = shader_material.get_shader_parameter(uniform_name)
			if value is Texture2D:
				_inspect_texture(value, owner_path, slot_prefix + ":" + String(uniform_name))

func _inspect_texture(texture: Texture2D, owner_path: String, slot: String) -> void:
	if texture == null:
		return
	_texture_count += 1
	var path := texture.resource_path
	var dimensions := texture.get_size()
	_lines.append("TEXTURE | %s | %s | %s | %s" % [
		owner_path, slot, str(dimensions),
		path if path != "" else "(texture embarquée / sans chemin)"
	])
	if path != "" and not ResourceLoader.exists(path):
		_missing_texture_count += 1
		_lines.append("ATTENTION texture introuvable : " + path)

func _write_report() -> void:
	var file := FileAccess.open(REPORT_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Impossible d'écrire le rapport d'audit : " + REPORT_PATH)
		return
	file.store_string("\n".join(_lines) + "\n")
	file.close()
