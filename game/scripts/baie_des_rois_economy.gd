extends Node
## Économie locale persistante pour les commerces de la Baie des Rois.
## Un portefeuille commun et les stocks des établissements sont sauvegardés
## dans user:// afin de survivre au redémarrage du jeu.

const SAVE_PATH := "user://baie_des_rois_economy.json"
const STARTING_CASH := 50000

@export var save_path := SAVE_PATH

var _cash := STARTING_CASH
var _venues: Dictionary = {}


func _ready() -> void:
	_load_state()


func get_balance() -> int:
	return _cash


func register_venue(venue_id: String, initial_inventory: Array[Dictionary]) -> void:
	if venue_id.is_empty():
		return
	if not _venues.has(venue_id):
		_venues[venue_id] = initial_inventory.duplicate(true)
		_save_state()
		return
	var saved: Array = _venues[venue_id]
	# Ajoute uniquement les nouveaux produits, sans réinitialiser les stocks
	# déjà sauvegardés pour les produits existants.
	for product in initial_inventory:
		var exists := false
		for saved_product in saved:
			if str(saved_product.get("name", "")) == str(product.get("name", "")):
				exists = true
				break
		if not exists:
			saved.append(product.duplicate(true))
	_venues[venue_id] = saved
	_save_state()


func get_venue_inventory(venue_id: String) -> Array[Dictionary]:
	var value: Variant = _venues.get(venue_id, [])
	var result: Array[Dictionary] = []
	if value is Array:
		for product in value:
			if product is Dictionary:
				result.append(product.duplicate(true))
	return result


func purchase(venue_id: String, product_index: int) -> Dictionary:
	if not _venues.has(venue_id):
		return {"ok": false, "error": "Cet établissement n'est pas enregistré."}
	var inventory: Array = _venues[venue_id]
	if product_index < 0 or product_index >= inventory.size():
		return {"ok": false, "error": "Produit introuvable."}
	var product: Dictionary = inventory[product_index]
	var stock := int(product.get("stock", 0))
	var price := int(product.get("price", 0))
	if stock <= 0:
		return {"ok": false, "error": "Rupture de stock."}
	if _cash < price:
		return {"ok": false, "error": "Solde insuffisant : %d FCFA disponibles." % _cash}
	_cash -= price
	product["stock"] = stock - 1
	inventory[product_index] = product
	_venues[venue_id] = inventory
	_save_state()
	return {
		"ok": true,
		"product": str(product.get("name", "Produit")),
		"price": price,
		"balance": _cash,
		"stock": stock - 1,
	}


func _load_state() -> void:
	if not FileAccess.file_exists(save_path):
		_save_state()
		return
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null:
		push_warning("Économie Baie des Rois : sauvegarde illisible, portefeuille initial utilisé.")
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	file.close()
	if not parsed is Dictionary:
		push_warning("Économie Baie des Rois : format de sauvegarde invalide.")
		return
	_cash = maxi(0, int(parsed.get("cash", STARTING_CASH)))
	var venues_value: Variant = parsed.get("venues", {})
	if venues_value is Dictionary:
		_venues = venues_value


func _save_state() -> void:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_warning("Économie Baie des Rois : impossible d'écrire la sauvegarde.")
		return
	file.store_string(JSON.stringify({
		"version": 1,
		"cash": _cash,
		"venues": _venues,
	}, "\t"))
	file.close()
