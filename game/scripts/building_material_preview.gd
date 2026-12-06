extends Node3D
## Scène de contrôle visuel des matériaux architecturaux.
## À ouvrir directement dans Godot ; ne fait pas partie du monde jouable.

const SAMPLE_SPACING := 3.2

func _ready() -> void:
	_build_lighting()
	_build_camera()
	_build_floor()
	_add_sample("Enduit clair", BuildingMaterialLibrary.make_plaster(), 0)
	_add_sample("Béton", BuildingMaterialLibrary.make_concrete(), 1)
	_add_sample("Béton vieilli", BuildingMaterialLibrary.make_weathered_concrete(), 2)
	_add_sample("Métal", BuildingMaterialLibrary.make_metal(), 3)
	_add_sample("Verre", BuildingMaterialLibrary.make_glass(), 4)
	_add_facade_samples()
	print("Aperçu architecture : matériaux PBR et 8 composants de façade chargés.")


func _add_sample(label_text: String, material: Material, index: int) -> void:
	var x := (float(index) - 2.0) * SAMPLE_SPACING
	var sample := MeshInstance3D.new()
	sample.name = "Sample_%02d_%s" % [index, label_text.replace(" ", "_")]
	var box := BoxMesh.new()
	box.size = Vector3(1.75, 2.35, 0.55)
	sample.mesh = box
	sample.material_override = material
	sample.position = Vector3(x, 1.175, 0.0)
	add_child(sample)

	var label := Label3D.new()
	label.text = label_text
	label.font_size = 30
	label.pixel_size = 0.004
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(x, 2.75, 0.0)
	add_child(label)


func _add_facade_samples() -> void:
	var examples: Array[Dictionary] = [
		{"name": "Fenêtre", "node": BuildingFacadeKit.make_window(1.35, 1.45, 0.065, null, null, 2)},
		{"name": "Porte", "node": BuildingFacadeKit.make_door(1.05, 2.15)},
		{"name": "Balcon", "node": BuildingFacadeKit.make_balcony(2.25, 0.78, 0.92)},
		{"name": "Climatiseur", "node": BuildingFacadeKit.make_ac_unit()},
		{"name": "Garde-corps", "node": BuildingFacadeKit.make_railing(1.65, 0.95)},
		{"name": "Grille", "node": BuildingFacadeKit.make_security_grille(1.25, 1.35)},
		{"name": "Volet persienné", "node": BuildingFacadeKit.make_louver_shutter(0.72, 1.35, 9)},
		{"name": "Enseigne", "node": BuildingFacadeKit.make_shop_sign(1.8, 0.48, "LIBREVILLE")}
	]
	var spacing := 2.15
	for i in range(examples.size()):
		var item: Dictionary = examples[i]
		var component := item["node"] as Node3D
		component.name = "FacadeSample_%02d" % i
		component.position = Vector3((float(i) - 3.5) * spacing, 4.05, -1.25)
		add_child(component)
		var label := Label3D.new()
		label.text = str(item["name"])
		label.font_size = 24
		label.pixel_size = 0.004
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.position = component.position + Vector3(0, 1.55, 0)
		add_child(label)


func _build_floor() -> void:
	var floor := MeshInstance3D.new()
	floor.name = "PreviewFloor"
	var plane := PlaneMesh.new()
	plane.size = Vector2(22.0, 12.0)
	floor.mesh = plane
	floor.position = Vector3(0.0, -0.03, 0.0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.18, 0.19, 0.20)
	material.roughness = 0.95
	floor.material_override = material
	add_child(floor)


func _build_lighting() -> void:
	var key := DirectionalLight3D.new()
	key.name = "PreviewSun"
	key.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
	key.light_energy = 1.25
	key.shadow_enabled = true
	add_child(key)

	var fill := OmniLight3D.new()
	fill.name = "PreviewFill"
	fill.position = Vector3(0.0, 3.5, 4.0)
	fill.light_energy = 0.65
	fill.omni_range = 16.0
	add_child(fill)


func _build_camera() -> void:
	var camera := Camera3D.new()
	camera.name = "PreviewCamera"
	camera.position = Vector3(0.0, 5.6, 21.0)
	camera.current = true
	camera.fov = 52.0
	add_child(camera)
	camera.look_at(Vector3(0.0, 2.2, -0.35), Vector3.UP)
