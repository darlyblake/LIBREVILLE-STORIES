extends Node3D
## Charge un modèle GLB depuis le catalogue central sans modifier le fichier source.

const CATALOG_PATH := "res://data/vehicles/vehicle_catalog.json"

@export var vehicle_id: String = "executive_sedan"
@export_file("*.glb") var source_model_path: String = ""
@export var model_yaw_offset: float = PI
@export var model_vertical_offset: float = -0.60
@export var model_scale: Vector3 = Vector3.ONE
@export var use_catalog_transform: bool = true

var model_instance: Node3D

func _ready() -> void:
	var catalog := _load_catalog()
	var vehicles: Dictionary = catalog.get("vehicles", {})
	var entry: Dictionary = vehicles.get(vehicle_id, {})
	if entry.is_empty():
		push_error("Identifiant véhicule absent du catalogue : %s" % vehicle_id)
		return

	var model_path := source_model_path
	if model_path.is_empty():
		model_path = str(entry.get("player_model_path", ""))
	if model_path.is_empty() or not ResourceLoader.exists(model_path):
		push_error("Modèle joueur introuvable pour %s : %s" % [vehicle_id, model_path])
		return

	if use_catalog_transform:
		model_yaw_offset = float(entry.get("model_yaw_offset_rad", model_yaw_offset))
		model_vertical_offset = float(entry.get("model_vertical_offset_m", model_vertical_offset))

	# Le profil physique correspondant est choisi avant le _ready du châssis parent.
	var parent := get_parent()
	if parent != null:
		var profile_id := str(entry.get("profile_id", ""))
		if not profile_id.is_empty():
			parent.set("vehicle_profile_id", profile_id)

	var packed := load(model_path) as PackedScene
	if packed == null:
		push_error("Le GLB véhicule n'a pas pu être importé comme scène : %s" % model_path)
		return
	model_instance = packed.instantiate() as Node3D
	if model_instance == null:
		push_error("La racine du GLB véhicule doit être Node3D : %s" % model_path)
		return
	model_instance.name = "ModelSource"
	# Godot interprète le suffixe « _Wheel » du volant comme une roue physique.
	# Le GLB est un visuel : le contrôleur crée séparément les vraies roues.
	for imported in model_instance.find_children("*", "VehicleWheel3D", true, false):
		var replacement := Node3D.new()
		replacement.name = "%s_Wheel" % imported.name
		replacement.transform = (imported as Node3D).transform
		imported.replace_by(replacement)
		imported.free()
	model_instance.rotation.y = model_yaw_offset
	model_instance.position.y = model_vertical_offset
	model_instance.scale = model_scale
	add_child(model_instance)
	print("LIBREVILLE STORIES | Véhicule chargé : %s (%s)" % [vehicle_id, model_path])

func _load_catalog() -> Dictionary:
	if not FileAccess.file_exists(CATALOG_PATH):
		push_error("Catalogue véhicule absent : %s" % CATALOG_PATH)
		return {}
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		push_error("Impossible de lire le catalogue véhicule.")
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("JSON du catalogue véhicule invalide.")
		return {}
	return parsed
