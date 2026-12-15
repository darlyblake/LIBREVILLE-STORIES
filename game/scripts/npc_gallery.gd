extends Node3D
## Galerie technique : affiche un échantillon stable de résidents.
## Un GLB n'est utilisé que s'il possède un squelette et une animation idle.

const FALLBACK_SCENE := preload("res://game/scenes/npc_character.tscn")
const SAMPLE_SIZE := 100
const COLUMNS := 10
const SPACING := 2.8
var glb_count: int = 0
var fallback_count: int = 0
var rejected_glb_count: int = 0

func _ready() -> void:
	if not is_instance_valid(PopulationManager):
		push_error("NPC GALLERY | PopulationManager indisponible.")
		return

	var ids: Array = PopulationManager.residents.keys()
	ids.sort()
	var senior_ids: Array = []
	for resident_id in ids:
		var candidate: Dictionary = PopulationManager.residents[resident_id]
		if bool(candidate.get("alive", false)) and str(candidate.get("gender", candidate.get("sex", ""))).to_lower() in ["homme", "male", "man"] and int(candidate.get("age_years", candidate.get("age", 0))) >= 65:
			senior_ids.append(resident_id)
	senior_ids.sort_custom(func(a, b):
		return int(PopulationManager.residents[a].get("age_years", 0)) > int(PopulationManager.residents[b].get("age_years", 0))
	)
	var sample_ids: Array = []
	if not senior_ids.is_empty():
		sample_ids.append(senior_ids[0])
	for resident_id in ids:
		if sample_ids.size() >= SAMPLE_SIZE:
			break
		if not sample_ids.has(resident_id) and bool(PopulationManager.residents[resident_id].get("alive", false)):
			sample_ids.append(resident_id)
	var count := sample_ids.size()

	for index in range(count):
		var resident: Dictionary = PopulationManager.residents[sample_ids[index]]
		var character := _create_character(resident)
		if character == null:
			continue
		character.name = str(resident.get("id", "Resident"))
		character.position = Vector3(
			float(index % COLUMNS) * SPACING,
			0.0,
			float(index / COLUMNS) * SPACING
		)
		add_child(character)

	print(
		"NPC GALLERY | %d / %d affichés | senior masculin prioritaire : %s | GLB valides : %d | prototype : %d | GLB rejetés : %d"
		% [count, SAMPLE_SIZE, "oui" if not senior_ids.is_empty() else "aucun résident senior", glb_count, fallback_count, rejected_glb_count]
	)

func _create_character(resident: Dictionary) -> Node3D:
	var character := NPCModelLibrary.instantiate_for_resident(resident)
	if character != null:
		glb_count += 1
		return character

	fallback_count += 1
	var fallback := FALLBACK_SCENE.instantiate() as Node3D
	if fallback != null:
		fallback.call("configure", resident)
	return fallback

