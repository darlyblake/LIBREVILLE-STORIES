extends RefCounted
class_name BaieDesRoisResidentPool
## Sélectionne des identités persistantes sans dupliquer un résident déjà visible
## dans une autre activité de la Baie des Rois.

static func select_residents(
	context: Node,
	min_age: int,
	max_age: int,
	job_hints: Array[String],
	limit: int
) -> Array[Dictionary]:
	var selected: Array[Dictionary] = []
	var population := context.get_node_or_null("/root/PopulationManager")
	if population == null:
		return selected
	var residents_value: Variant = population.get("residents")
	if not residents_value is Dictionary:
		return selected
	var residents: Dictionary = residents_value
	var used_ids: Dictionary = {}
	for actor in context.get_tree().get_nodes_in_group("baie_des_rois_activity_resident"):
		var actor_id := str(actor.get("resident_id"))
		if not actor_id.is_empty():
			used_ids[actor_id] = true

	var preferred: Array[Dictionary] = []
	var fallback: Array[Dictionary] = []
	for resident_id in residents:
		var resident_value: Variant = residents[resident_id]
		if not resident_value is Dictionary:
			continue
		var resident: Dictionary = resident_value
		var id := str(resident.get("id", resident_id))
		if used_ids.has(id) or not bool(resident.get("alive", false)):
			continue
		var age := int(resident.get("age_years", resident.get("age", 28)))
		if age < min_age or age > max_age:
			continue
		fallback.append(resident)
		var job := str(resident.get("job", "")).to_lower()
		for hint in job_hints:
			if not hint.is_empty() and job.contains(hint.to_lower()):
				preferred.append(resident)
				break

	preferred.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("id", "")) < str(b.get("id", ""))
	)
	fallback.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return str(a.get("id", "")) < str(b.get("id", ""))
	)
	var source: Array[Dictionary] = preferred.duplicate()
	for resident in fallback:
		var id := str(resident.get("id", ""))
		var already_added := false
		for existing in source:
			if str(existing.get("id", "")) == id:
				already_added = true
				break
		if not already_added:
			source.append(resident)
	for resident in source:
		selected.append(resident.duplicate(true))
		if selected.size() >= limit:
			break
	return selected


static func mark_actor(actor: Node) -> void:
	if actor != null:
		actor.add_to_group("baie_des_rois_activity_resident")
