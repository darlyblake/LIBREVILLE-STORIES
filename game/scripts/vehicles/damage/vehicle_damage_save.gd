class_name VehicleDamageSave
extends Node

@export var damage_manager: VehicleDamageManager

func _ready() -> void:
	if damage_manager == null:
		damage_manager = get_parent() as VehicleDamageManager

func save_to_path(path: String) -> bool:
	if damage_manager == null or path.is_empty(): return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null: return false
	file.store_string(JSON.stringify(damage_manager.to_save_data(), "\t"))
	file.close()
	return true

func load_from_path(path: String) -> bool:
	if damage_manager == null or not FileAccess.file_exists(path): return false
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	return parsed is Dictionary and damage_manager.load_save_data(parsed)
