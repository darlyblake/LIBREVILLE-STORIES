extends Node3D
## Personnage civil modulaire léger. L'apparence vient de la fiche persistante du résident.
## Les meshes sont générés à la demande et restent déterministes pour une même identité.

var resident_id: String = ""
var appearance: Dictionary = {}
var _last_global_position := Vector3.ZERO
var _gait_phase := 0.0
var _gait_strength := 0.0
var _left_leg: Node3D
var _right_leg: Node3D
var _left_arm: Node3D
var _right_arm: Node3D
var _torso: Node3D
var _head: Node3D
var _torso_rest_position := Vector3.ZERO
var _torso_rest_rotation := Vector3.ZERO
var _left_leg_rest_position := Vector3.ZERO
var _right_leg_rest_position := Vector3.ZERO
var _head_rest_rotation := Vector3.ZERO
var _motion_profile: Dictionary = {}
const MOTION_PROFILE = preload("res://game/scripts/humanoid_motion_profile.gd")

const SKIN := {
	"ebene": Color("#38221c"), "brun_fonce": Color("#573328"),
	"brun": Color("#704632"), "brun_moyen": Color("#895b42"),
	"caramel": Color("#a87350"), "cuivre": Color("#b98260"), "clair": Color("#c99776")
}
const HAIR := {
	"noir": Color("#171311"), "brun_fonce": Color("#2b1b16"),
	"brun": Color("#493026"), "chatain": Color("#67402c"),
	"gris": Color("#77736e"), "blanc": Color("#c8c5bd"), "teinte_bordeaux": Color("#48202b")
}
const OUTFITS: Array[Color] = [
	Color("#263d59"), Color("#9b3f32"), Color("#d2b66f"), Color("#426b55"),
	Color("#6a426e"), Color("#e0e0d8"), Color("#30343b"), Color("#b76a35"),
	Color("#397b83"), Color("#8b8c91"), Color("#6d4935"), Color("#bd9b83")
]

func _ready() -> void:
	_last_global_position = global_position
	_left_leg = get_node_or_null("Jambes") as Node3D
	_right_leg = get_node_or_null("Jambes2") as Node3D
	_left_arm = get_node_or_null("BrasG") as Node3D
	_right_arm = get_node_or_null("BrasD") as Node3D
	_torso = get_node_or_null("Torse") as Node3D
	_head = get_node_or_null("Visage") as Node3D
	if is_instance_valid(_torso):
		_torso_rest_position = _torso.position
		_torso_rest_rotation = _torso.rotation
	if is_instance_valid(_left_leg):
		_left_leg_rest_position = _left_leg.position
	if is_instance_valid(_right_leg):
		_right_leg_rest_position = _right_leg.position
	if is_instance_valid(_head):
		_head_rest_rotation = _head.rotation
	if _motion_profile.is_empty():
		_motion_profile = MOTION_PROFILE.build("homme", 28, resident_id.hash())


func _process(delta: float) -> void:
	if delta <= 0.0:
		return
	var measured_speed := global_position.distance_to(_last_global_position) / delta
	_last_global_position = global_position
	var stride_scale := float(_motion_profile.get("stride_length", 1.0))
	var cadence := float(_motion_profile.get("cadence", 1.0))
	var arm_scale := float(_motion_profile.get("arm_swing", 1.0))
	var torso_lean := float(_motion_profile.get("torso_lean", 0.0))
	var step_lift := float(_motion_profile.get("step_lift", 1.0))
	var balance := float(_motion_profile.get("balance", 1.0))
	var target_strength := clampf(measured_speed / maxf(0.55, 1.35 * float(_motion_profile.get("walk_speed", 1.0))), 0.0, 1.0)
	_gait_strength = move_toward(_gait_strength, target_strength, delta * 5.5)
	_gait_phase += delta * (5.0 + measured_speed * 2.2) * cadence
	var swing := sin(_gait_phase) * 0.46 * stride_scale * _gait_strength
	var hip_sway := sin(_gait_phase * 0.5) * float(_motion_profile.get("hip_sway", 0.03)) * _gait_strength
	if is_instance_valid(_left_leg):
		_left_leg.rotation.x = swing
		_left_leg.rotation.z = hip_sway
		_left_leg.position = _left_leg_rest_position + Vector3.UP * maxf(0.0, sin(_gait_phase)) * 0.045 * step_lift * _gait_strength
	if is_instance_valid(_right_leg):
		_right_leg.rotation.x = -swing
		_right_leg.rotation.z = -hip_sway
		_right_leg.position = _right_leg_rest_position + Vector3.UP * maxf(0.0, -sin(_gait_phase)) * 0.045 * step_lift * _gait_strength
	if is_instance_valid(_left_arm):
		_left_arm.rotation.x = -swing * 0.68 * arm_scale
	if is_instance_valid(_right_arm):
		_right_arm.rotation.x = swing * 0.68 * arm_scale
	if is_instance_valid(_torso):
		_torso.rotation = _torso_rest_rotation
		_torso.rotation.z -= sin(_gait_phase) * torso_lean * _gait_strength
		_torso.rotation.y += sin(_gait_phase * 0.5) * 0.018 * balance * _gait_strength
		_torso.rotation.x += cos(_gait_phase * 2.0) * 0.012 * _gait_strength
		_torso.position = _torso_rest_position + Vector3.UP * (absf(sin(_gait_phase * 2.0)) * 0.018 * _gait_strength)
	if is_instance_valid(_head):
		_head.rotation = _head_rest_rotation
		_head.rotation.z -= _torso.rotation.z * 0.35 if is_instance_valid(_torso) else 0.0
		_head.rotation.y -= sin(_gait_phase * 0.5) * 0.012 * _gait_strength


func configure(resident: Dictionary) -> void:
	resident_id = str(resident.get("id", "resident_unknown"))
	appearance = resident.get("appearance", {}) as Dictionary
	_motion_profile = MOTION_PROFILE.build(str(resident.get("gender", resident.get("sex", appearance.get("gender_presentation", "homme")))), int(resident.get("age_years", resident.get("age", 28))), resident_id.hash())
	if appearance.is_empty():
		appearance = _fallback_appearance(resident)
	_build_body()

func _fallback_appearance(resident: Dictionary) -> Dictionary:
	var seed_value: int = int(abs(resident_id.hash()))
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return {
		"seed": seed_value, "skin_tone": "brun_fonce",
		"hair_color": "noir", "hair_style": "coupe_courte",
		"face_shape": "ovale", "body_type": "moyen",
		"height_cm": 170, "outfit_palette": rng.randi_range(0, OUTFITS.size() - 1),
		"facial_hair": "aucune", "gender_presentation": str(resident.get("gender", "homme"))
	}

func _build_body() -> void:
	for child in get_children():
		remove_child(child)
		child.free()
	var rng := RandomNumberGenerator.new()
	rng.seed = int(appearance.get("seed", resident_id.hash()))
	var skin: Color = SKIN.get(str(appearance.get("skin_tone", "brun_fonce")), SKIN["brun_fonce"])
	var hair: Color = HAIR.get(str(appearance.get("hair_color", "noir")), HAIR["noir"])
	var outfit_index := posmod(int(appearance.get("outfit_palette", 0)), OUTFITS.size())
	var outfit := OUTFITS[outfit_index]
	var height_scale := clampf(float(appearance.get("height_cm", 170)) / 170.0, 0.55, 1.16)
	var body_type := str(appearance.get("body_type", "moyen"))
	var width := 1.0
	if body_type == "mince":
		width = 0.82
	elif body_type == "athletique":
		width = 1.08
	elif body_type == "fort":
		width = 1.22
	elif body_type == "corpulence_moyenne":
		width = 1.12
	scale = Vector3(width, height_scale, 1.0)

	_add_capsule("Jambes", Vector3(-0.115, 0.43, 0), Vector3(0.09, 0.58, 0), outfit.darkened(0.22))
	_add_capsule("Jambes2", Vector3(0.115, 0.43, 0), Vector3(0.09, 0.58, 0), outfit.darkened(0.22))
	_add_sphere("ChaussureG", Vector3(-0.12, 0.09, -0.045), Vector3(0.12, 0.07, 0.20), Color("#282522"))
	_add_sphere("ChaussureD", Vector3(0.12, 0.09, -0.045), Vector3(0.12, 0.07, 0.20), Color("#282522"))
	_add_capsule("Torse", Vector3(0, 1.02, 0), Vector3(0.27, 0.39, 0.15), outfit)
	_add_capsule("BrasG", Vector3(-0.34, 0.99, 0), Vector3(0.075, 0.34, 0.075), outfit)
	_add_capsule("BrasD", Vector3(0.34, 0.99, 0), Vector3(0.075, 0.34, 0.075), outfit)
	_add_capsule("AvantBrasG", Vector3(-0.36, 0.62, -0.005), Vector3(0.06, 0.22, 0.06), skin)
	_add_capsule("AvantBrasD", Vector3(0.36, 0.62, -0.005), Vector3(0.06, 0.22, 0.06), skin)
	_add_capsule("Cou", Vector3(0, 1.43, 0), Vector3(0.075, 0.11, 0.075), skin)

	var face_shape := str(appearance.get("face_shape", "ovale"))
	var detail: Dictionary = appearance.get("face_detail", {}) as Dictionary
	var head_scale := Vector3(0.205 * float(detail.get("head_width", 1.0)), 0.245 * float(detail.get("head_height", 1.0)), 0.19 * float(detail.get("head_depth", 1.0)))
	if face_shape == "rond":
		head_scale.x *= 1.06
		head_scale.y *= 0.94
	elif face_shape == "allonge":
		head_scale.x *= 0.94
		head_scale.y *= 1.08
	elif face_shape == "carre":
		head_scale.x *= 1.07
	_add_sphere("Visage", Vector3(0, 1.69, 0), head_scale, skin)
	var ear_x := 0.205 * float(detail.get("ear_size", 1.0))
	_add_sphere("OreilleG", Vector3(-ear_x, 1.68, 0), Vector3(0.045, 0.075, 0.045) * float(detail.get("ear_size", 1.0)), skin)
	_add_sphere("OreilleD", Vector3(ear_x, 1.68, 0), Vector3(0.045, 0.075, 0.045) * float(detail.get("ear_size", 1.0)), skin)
	var eye_width := (0.035 if str(appearance.get("eye_shape", "amande")) == "fins" else 0.042) * float(detail.get("eye_width", 1.0))
	var eye_gap := 0.078 * float(detail.get("eye_spacing", 1.0))
	var eye_y := 1.72 + float(detail.get("eye_height", 0.0))
	var eye_depth := -0.174 - float(detail.get("eye_depth", 0.0))
	_add_sphere("OeilG", Vector3(-eye_gap, eye_y, eye_depth), Vector3(eye_width, 0.022, 0.014), Color("#f4eee4"))
	_add_sphere("OeilD", Vector3(eye_gap, eye_y, eye_depth), Vector3(eye_width, 0.022, 0.014), Color("#f4eee4"))
	_add_sphere("PupilleG", Vector3(-eye_gap, eye_y, eye_depth - 0.014), Vector3(0.014, 0.016, 0.009), Color("#211713"))
	_add_sphere("PupilleD", Vector3(eye_gap, eye_y, eye_depth - 0.014), Vector3(0.014, 0.016, 0.009), Color("#211713"))
	var nose_width := (0.052 if str(appearance.get("nose_shape", "arrondi")) == "large" else 0.034) * float(detail.get("nose_width", 1.0))
	var nose_length := float(detail.get("nose_length", 1.0))
	_add_sphere("Nez", Vector3(0, 1.665 + float(detail.get("nose_height", 0.0)), -0.19 - float(detail.get("nose_projection", 0.0))), Vector3(nose_width, 0.07 * nose_length, 0.045 * nose_length), skin.darkened(0.04))
	var mouth_width := 0.045 * float(detail.get("mouth_width", 1.0))
	_add_sphere("Bouche", Vector3(0, 1.59 + float(detail.get("mouth_height", 0.0)), -0.177), Vector3(mouth_width, 0.012, 0.012), Color("#542b2b"))
	_add_sphere("Menton", Vector3(0, 1.535, -0.105), Vector3(0.085 * float(detail.get("chin_width", 1.0)), 0.045 * float(detail.get("chin_height", 1.0)), 0.07), skin)
	_add_sphere("PommetteG", Vector3(-0.125, 1.635, -0.105), Vector3(0.065, 0.045, 0.055) * float(detail.get("cheek_volume", 1.0)), skin)
	_add_sphere("PommetteD", Vector3(0.125, 1.635, -0.105), Vector3(0.065, 0.045, 0.055) * float(detail.get("cheek_volume", 1.0)), skin)

	_build_hair(hair, rng)
	_build_facial_hair(hair)
	_build_accessory(skin)

func _build_hair(color: Color, rng: RandomNumberGenerator) -> void:
	var style := str(appearance.get("hair_style", "coupe_courte"))
	var cap_scale := Vector3(0.21, 0.09, 0.19)
	var cap_y := 1.91
	if style == "afro":
		cap_scale = Vector3(0.255, 0.17, 0.235)
		cap_y = 1.94
	elif style == "locks":
		cap_scale = Vector3(0.22, 0.14, 0.20)
		cap_y = 1.94
	elif style == "tresses" or style == "nattes":
		cap_scale = Vector3(0.215, 0.11, 0.195)
		cap_y = 1.93
	elif style == "rasé" or style == "tres_court":
		cap_scale = Vector3(0.205, 0.045, 0.185)
		cap_y = 1.90
	_add_sphere("Chevelure", Vector3(0, cap_y, 0.005), cap_scale, color)
	if style == "tresses" or style == "nattes" or style == "locks":
		for index in range(5):
			var x := -0.16 + float(index) * 0.08
			_add_capsule("Mèche_%d" % index, Vector3(x, 1.80, 0.035), Vector3(0.018, 0.13, 0.018), color)
	elif style == "queue_cheval" or style == "chignon":
		_add_sphere("AttacheCheveux", Vector3(0, 1.84, 0.18), Vector3(0.09, 0.10, 0.10), color)

func _build_facial_hair(color: Color) -> void:
	var style := str(appearance.get("facial_hair", "aucune"))
	if style == "aucune":
		return
	if style == "barbe_complete":
		_add_sphere("Barbe", Vector3(0, 1.535, -0.105), Vector3(0.145, 0.09, 0.10), color)
	elif style == "moustache":
		_add_sphere("Moustache", Vector3(0, 1.615, -0.185), Vector3(0.075, 0.022, 0.018), color)
	else:
		_add_sphere("BarbeCourte", Vector3(0, 1.55, -0.16), Vector3(0.09, 0.045, 0.025), color)

func _build_accessory(skin: Color) -> void:
	var accessory := str(appearance.get("accessory", "aucun"))
	if accessory == "lunettes":
		var frame := Color("#24201d")
		_add_box("LunetteG", Vector3(-0.078, 1.73, -0.196), Vector3(0.085, 0.055, 0.018), frame)
		_add_box("LunetteD", Vector3(0.078, 1.73, -0.196), Vector3(0.085, 0.055, 0.018), frame)
	elif accessory == "collier":
		_add_torus("Collier", Vector3(0, 1.36, 0), 0.12, 0.009, Color("#c49b42"))

func _add_sphere(label: String, position: Vector3, dimensions: Vector3, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = position
	node.scale = dimensions
	node.material_override = _material(color)
	add_child(node)

func _add_capsule(label: String, position: Vector3, dimensions: Vector3, color: Color) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = position
	node.scale = dimensions
	node.material_override = _material(color)
	add_child(node)

func _add_box(label: String, position: Vector3, dimensions: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = position
	node.scale = dimensions
	node.material_override = _material(color)
	add_child(node)

func _add_torus(label: String, position: Vector3, radius: float, thickness: float, color: Color) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - thickness
	mesh.outer_radius = radius + thickness
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = position
	node.material_override = _material(color)
	add_child(node)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material
