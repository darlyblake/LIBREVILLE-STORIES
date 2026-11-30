extends Node3D
## Charge un modèle GLB depuis un profil de véhicule sans modifier le fichier source.

@export_file("*.glb") var source_model_path: String = "res://assets/models/vehicles/realistic/cars/executive-sedan.glb"
@export var model_yaw_offset: float = PI
@export var model_vertical_offset: float = -0.60
@export var model_scale: Vector3 = Vector3.ONE

var model_instance: Node3D

func _ready() -> void:
	if source_model_path.is_empty() or not ResourceLoader.exists(source_model_path):
		push_error("Modèle véhicule introuvable : %s" % source_model_path)
		return
	var packed := load(source_model_path) as PackedScene
	if packed == null:
		push_error("Le GLB véhicule n'a pas pu être importé comme scène : %s" % source_model_path)
		return
	model_instance = packed.instantiate() as Node3D
	if model_instance == null:
		push_error("La racine du GLB véhicule doit être Node3D : %s" % source_model_path)
		return
	model_instance.name = "ModelSource"
	model_instance.rotation.y = model_yaw_offset
	model_instance.position.y = model_vertical_offset
	model_instance.scale = model_scale
	add_child(model_instance)
	print("LIBREVILLE STORIES | Modèle véhicule chargé : %s" % source_model_path)
