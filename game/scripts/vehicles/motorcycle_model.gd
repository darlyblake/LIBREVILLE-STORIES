extends Node3D

@export var vehicle_id := "street-motorcycle"

func _ready() -> void:
	var catalog := TransportAssetCatalog.new()
	var entry := catalog.get_asset(vehicle_id)
	if entry.is_empty() or str(entry.get("category", "")) != "motorcycles":
		push_error("Moto inconnue : %s" % vehicle_id)
		return
	var visual := catalog.create_visual(vehicle_id)
	if visual == null:
		return
	visual.name = "ModelSource"
	visual.rotation.y = PI
	visual.position.y = -0.45
	add_child(visual)
