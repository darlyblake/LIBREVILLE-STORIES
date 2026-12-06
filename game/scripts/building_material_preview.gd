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
	print("Aperçu matériaux bâtiment : 5 échantillons chargés.")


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


func _build_floor() -> void:
	var floor := MeshInstance3D.new()
	floor.name = "PreviewFloor"
	var plane := PlaneMesh.new()
	plane.size = Vector2(19.0, 8.0)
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
	camera.position = Vector3(0.0, 3.8, 13.5)
	camera.current = true
	camera.fov = 42.0
	add_child(camera)
	camera.look_at(Vector3(0.0, 1.0, 0.0), Vector3.UP)
