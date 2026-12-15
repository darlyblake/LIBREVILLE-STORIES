extends Node3D
## Génère les huit kiosques commerciaux sur les axes GPS déjà documentés.
## Les positions proviennent exclusivement de BaieDesRoisSurvey ; aucune route
## ni empreinte de bâtiment n'est créée ou déplacée par ce système.

const SURVEY = preload("res://game/scripts/baie_des_rois_survey.gd")
const KIOSK_SCRIPT = preload("res://game/scripts/baie_des_rois_kiosk.gd")
const PROGRESS_VALUES: Array[float] = [0.08, 0.36, 0.64, 0.92]
const PROPRIETORS: Array[String] = [
	"Mireille", "Odette", "Carine", "Sandrine",
	"Patrick", "Armand", "Grâce", "Nadine"
]
const ROW_A_YAW := 0.0850
const ROW_B_YAW := -3.0567


func _ready() -> void:
	name = "BaieDesRoisCommerce"
	var map_ready: bool = await _wait_for_map()
	if not is_inside_tree() or not map_ready:
		return
	_build_kiosks()


func _wait_for_map() -> bool:
	var world_map := get_parent().get_node_or_null("WorldMap")
	if world_map == null:
		push_warning("Commerce Baie des Rois : WorldMap introuvable, kiosques non générés.")
		return false
	if not world_map.has_method("is_terrain_ready"):
		push_warning("Commerce Baie des Rois : WorldMap ne fournit pas is_terrain_ready().")
		return false
	for frame_index in range(1800):
		if bool(world_map.call("is_terrain_ready")):
			return true
		await get_tree().process_frame
	if not bool(world_map.call("is_terrain_ready")):
		push_warning("Commerce Baie des Rois : terrain non prêt après 1800 images.")
		return false
	return true


func _build_kiosks() -> void:
	var world_map := get_parent().get_node_or_null("WorldMap")
	var created := 0
	for row_index in range(2):
		for i in range(PROGRESS_VALUES.size()):
			var progress: float = PROGRESS_VALUES[i]
			var kiosk := Node3D.new()
			kiosk.set_script(KIOSK_SCRIPT)
			var kiosk_index := row_index * PROGRESS_VALUES.size() + i
			kiosk.call("configure", kiosk_index, PROPRIETORS[kiosk_index])
			kiosk.name = "Kiosque_Commerce_%02d" % (kiosk_index + 1)
			var position: Vector3
			if row_index == 0:
				position = SURVEY.row_a_position(progress)
				kiosk.rotation.y = ROW_A_YAW
			else:
				position = SURVEY.row_b_position(progress)
				kiosk.rotation.y = ROW_B_YAW
			if world_map != null and world_map.has_method("terrain_height_at_world"):
				position.y = float(world_map.call("terrain_height_at_world", position.x, position.z))
			kiosk.position = position
			add_child(kiosk)
			created += 1
	print("LIBREVILLE STORIES | commerces Baie des Rois : %d kiosques interactifs prêts." % created)
