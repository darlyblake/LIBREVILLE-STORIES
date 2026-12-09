class_name VehicleFactory
extends RefCounted
## Fabrique commune : véhicules conduisibles détaillés et visuels légers de trafic.

const CATALOG_PATH := "res://data/vehicles/vehicle_catalog.json"
const VEHICLE_SCENE_PATH := "res://game/scenes/vehicle.tscn"

static func get_catalog_entry(vehicle_id: String) -> Dictionary:
	if not FileAccess.file_exists(CATALOG_PATH):
		push_error("Catalogue véhicules introuvable : %s" % CATALOG_PATH)
		return {}
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		push_error("Impossible de lire le catalogue véhicules.")
		return {}
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		push_error("Catalogue véhicules JSON invalide.")
		return {}
	var vehicles: Dictionary = parsed.get("vehicles", {})
	return vehicles.get(vehicle_id, {})

static func create_drivable_vehicle(vehicle_id: String) -> Node3D:
	var entry := get_catalog_entry(vehicle_id)
	if entry.is_empty():
		push_error("Véhicule inconnu : %s" % vehicle_id)
		return null
	var model_path := str(entry.get("player_model_path", ""))
	if model_path.is_empty():
		push_warning("%s ne possède pas encore de modèle détaillé conduisible." % vehicle_id)
		return null
	var packed := load(VEHICLE_SCENE_PATH) as PackedScene
	if packed == null:
		push_error("Scène véhicule générique introuvable : %s" % VEHICLE_SCENE_PATH)
		return null
	var vehicle: Node3D = packed.instantiate() as Node3D
	if vehicle == null:
		push_error("La scène véhicule générique doit avoir une racine Node3D.")
		return null
	var profile_id := str(entry.get("profile_id", ""))
	if not profile_id.is_empty():
		vehicle.set("vehicle_profile_id", profile_id)
	var model_loader := vehicle.get_node_or_null("VehicleModel")
	if model_loader == null:
		vehicle.queue_free()
		push_error("La scène véhicule ne contient pas VehicleModel.")
		return null
	model_loader.set("vehicle_id", vehicle_id)
	vehicle.set_meta("vehicle_id", vehicle_id)
	return vehicle

static func create_motorcycle(vehicle_id: String) -> Node3D:
	var entry := TransportAssetCatalog.new().get_asset(vehicle_id)
	if entry.is_empty() or str(entry.get("category", "")) != "motorcycles":
		push_warning("Moto inconnue : %s" % vehicle_id)
		return null
	var scene := load("res://game/scenes/motorcycle.tscn") as PackedScene
	if scene == null:
		push_error("Scène moto introuvable.")
		return null
	var vehicle := scene.instantiate() as Node3D
	vehicle.get_node("VehicleModel").set("vehicle_id", vehicle_id)
	vehicle.set_meta("vehicle_id", vehicle_id)
	return vehicle

static func create_traffic_visual(vehicle_id: String) -> Node3D:
	var entry := get_catalog_entry(vehicle_id)
	if entry.is_empty():
		push_error("Véhicule de trafic inconnu : %s" % vehicle_id)
		return null
	var model_path := str(entry.get("traffic_model_path", ""))
	if model_path.is_empty():
		push_warning("%s ne possède pas de modèle léger de trafic." % vehicle_id)
		return null
	var packed := load(model_path) as PackedScene
	if packed == null:
		push_error("Modèle de trafic impossible à charger : %s" % model_path)
		return null
	var visual := packed.instantiate() as Node3D
	if visual == null:
		push_error("Le modèle de trafic doit avoir une racine Node3D : %s" % model_path)
		return null
	visual.name = vehicle_id
	visual.rotation.y = float(entry.get("model_yaw_offset_rad", PI))
	visual.set_meta("vehicle_id", vehicle_id)
	visual.set_meta("traffic_livery", str(entry.get("traffic_livery", "civilian")))
	return visual
