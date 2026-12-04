extends Node3D
## Racine de compatibilité en attente des nouvelles zones géoréférencées.
## Aucune ancienne donnée OSM/DEM ou génération globale n'est chargée.
var _dem_loaded: bool = false
func _ready() -> void:
	print("LIBREVILLE STORIES | monde vierge prêt ; aucune carte géographique chargée.")
func is_terrain_ready() -> bool:
	return true
func terrain_height_at_world(_x: float, _z: float) -> float:
	return 0.0
func get_locality_destinations() -> Array[Dictionary]:
	return []
func has_geographic_data() -> bool:
	return false
