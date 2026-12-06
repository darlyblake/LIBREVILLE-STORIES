extends RefCounted
class_name TransportAssetCatalog
## Charge les modèles de mobilité non automobiles audités (motos, vélos, cargos et bateaux).
## Ces modèles ne sont PAS des voitures : ils ne doivent pas être envoyés à VehicleController.

const CATALOG_PATH := "res://data/vehicles/transport_asset_catalog.json"

var _catalog: Dictionary = {}

func _init() -> void:
	_load_catalog()

func get_asset(asset_id: String) -> Dictionary:
	var assets: Array = _catalog.get("assets", [])
	for item in assets:
		if item is Dictionary and str(item.get("id", "")) == asset_id:
			return item.duplicate(true)
	return {}

func get_assets_by_category(category: String) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item in _catalog.get("assets", []):
		if item is Dictionary and str(item.get("category", "")) == category:
			result.append(item.duplicate(true))
	return result

func create_visual(asset_id: String) -> Node3D:
	var entry := get_asset(asset_id)
	if entry.is_empty():
		push_error("TransportAssetCatalog : identifiant inconnu : %s" % asset_id)
		return null

	var model_path := str(entry.get("path", ""))
	if model_path.is_empty() or not ResourceLoader.exists(model_path):
		push_error("TransportAssetCatalog : GLB introuvable pour %s : %s" % [asset_id, model_path])
		return null

	var packed := load(model_path) as PackedScene
	if packed == null:
		push_error("TransportAssetCatalog : impossible d'importer le GLB : %s" % model_path)
		return null

	var visual := packed.instantiate() as Node3D
	if visual == null:
		push_error("TransportAssetCatalog : la racine du modèle doit être Node3D : %s" % model_path)
		return null

	visual.name = str(asset_id)
	visual.set_meta("transport_asset_id", asset_id)
	visual.set_meta("transport_category", str(entry.get("category", "")))
	visual.set_meta("transport_control_ready", bool(entry.get("control_ready", false)))
	return visual

func find_component_nodes(root: Node, component_tokens: Array[String]) -> Array[Node3D]:
	var found: Array[Node3D] = []
	if root == null:
		return found
	var candidates: Array[Node] = [root]
	candidates.append_array(root.find_children("*", "Node3D", true, false))
	for candidate in candidates:
		var node := candidate as Node3D
		if node == null:
			continue
		var node_name := str(node.name).to_lower()
		for token in component_tokens:
			if not token.is_empty() and node_name.contains(token.to_lower()):
				found.append(node)
				break
	return found

func _load_catalog() -> void:
	_catalog.clear()
	if not FileAccess.file_exists(CATALOG_PATH):
		push_error("TransportAssetCatalog : catalogue absent : %s" % CATALOG_PATH)
		return
	var file := FileAccess.open(CATALOG_PATH, FileAccess.READ)
	if file == null:
		push_error("TransportAssetCatalog : lecture impossible.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		_catalog = parsed
	else:
		push_error("TransportAssetCatalog : JSON invalide.")
