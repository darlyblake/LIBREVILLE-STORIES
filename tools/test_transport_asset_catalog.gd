extends SceneTree
## Vérifie que les 43 GLB de transport sont importés et instanciables dans Godot 4.3.

const Catalog = preload("res://game/scripts/transport_asset_catalog.gd")
const EXPECTED_COUNTS := {
	"motorcycles": 12,
	"bicycles": 12,
	"cargo_bikes": 10,
	"boats": 9
}

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var catalog = Catalog.new()
	var root := Node3D.new()
	root.name = "TransportAssetCatalogTest"
	get_root().add_child(root)

	var failures: Array[String] = []
	var tested := 0
	for category in EXPECTED_COUNTS:
		var assets: Array[Dictionary] = catalog.get_assets_by_category(category)
		if assets.size() != int(EXPECTED_COUNTS[category]):
			failures.append("%s : %d modèle(s), %d attendu(s)" % [category, assets.size(), EXPECTED_COUNTS[category]])
		for entry in assets:
			var asset_id := str(entry.get("id", ""))
			var visual := catalog.create_visual(asset_id)
			if visual == null:
				failures.append("%s : impossible d'instancier le GLB" % asset_id)
				continue
			root.add_child(visual)
			await process_frame
			if str(visual.get_meta("transport_asset_id", "")) != asset_id:
				failures.append("%s : métadonnée asset_id incorrecte" % asset_id)
			if str(visual.get_meta("transport_category", "")) != category:
				failures.append("%s : métadonnée catégorie incorrecte" % asset_id)
			var meshes := visual.find_children("*", "MeshInstance3D", true, false)
			if meshes.is_empty():
				failures.append("%s : aucun MeshInstance3D importé" % asset_id)
			visual.queue_free()
			await process_frame
			tested += 1

	root.queue_free()
	if not failures.is_empty():
		for failure in failures:
			push_error(failure)
		quit(1)
		return

	print("TransportAssetCatalog OK : %d/%d GLB importés et instanciés." % [tested, 43])
	quit(0)
