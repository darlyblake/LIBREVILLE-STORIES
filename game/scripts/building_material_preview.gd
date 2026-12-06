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
	_add_baie_architecture_samples()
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


## Baie des Rois — prototypes architecturaux inspirés des références photographiques.
## Ces prototypes sont des échantillons de façade, pas des remplacements du GLB de la carte.
func _add_baie_architecture_samples() -> void:
	_add_fgis_facade_sample()
	_add_comilog_facade_sample()


func _add_fgis_facade_sample() -> void:
	var root := Node3D.new()
	root.name = "Baie_FGIS_Curved_Padouk_Screen"
	root.position = Vector3(-5.0, 0.0, -3.9)
	add_child(root)
	var glass := _preview_material(Color(0.13, 0.22, 0.26), 0.22, 0.18)
	var concrete := _preview_material(Color(0.72, 0.70, 0.64), 0.78, 0.0)
	var padouk := _preview_material(Color(0.43, 0.19, 0.085), 0.58, 0.0)
	# Corps vitré courbe simulé par des panneaux segmentés.
	var radius := 1.75
	var segments := 18
	for i in range(segments):
		var angle := deg_to_rad(-72.0 + 144.0 * float(i) / float(segments - 1))
		var panel := MeshInstance3D.new()
		var panel_mesh := BoxMesh.new()
		panel_mesh.size = Vector3(0.34, 3.15, 0.10)
		panel.mesh = panel_mesh
		panel.material_override = glass
		panel.position = Vector3(sin(angle) * radius, 1.75, -cos(angle) * radius)
		panel.rotation.y = angle
		root.add_child(panel)
	# Lames verticales Padouk : écran extérieur indépendant, espacé et renouvelable.
	for i in range(31):
		var angle := deg_to_rad(-78.0 + 156.0 * float(i) / 30.0)
		var fin := MeshInstance3D.new()
		var fin_mesh := BoxMesh.new()
		fin_mesh.size = Vector3(0.075, 3.75, 0.12)
		fin.mesh = fin_mesh
		fin.material_override = padouk
		fin.position = Vector3(sin(angle) * (radius + 0.20), 1.95, -cos(angle) * (radius + 0.20))
		fin.rotation.y = angle
		root.add_child(fin)
	# Dalles de niveaux et jardinières simplifiées.
	for level in range(1, 4):
		var slab := MeshInstance3D.new()
		var slab_mesh := BoxMesh.new()
		slab_mesh.size = Vector3(3.65, 0.12, 1.15)
		slab.mesh = slab_mesh
		slab.material_override = concrete
		slab.position = Vector3(0, 0.72 + float(level) * 0.92, -0.02)
		root.add_child(slab)
	var label := Label3D.new()
	label.text = "FGIS — écran courbe Padouk"
	label.font_size = 22
	label.pixel_size = 0.004
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0, 4.15, 0)
	root.add_child(label)


func _add_comilog_facade_sample() -> void:
	var root := Node3D.new()
	root.name = "Baie_COMILOG_Triangular_Padouk_Exoskeleton"
	root.position = Vector3(5.0, 0.0, -3.9)
	add_child(root)
	var glass := _preview_material(Color(0.12, 0.20, 0.24), 0.2, 0.16)
	var padouk := _preview_material(Color(0.48, 0.25, 0.13), 0.62, 0.0)
	var concrete := _preview_material(Color(0.68, 0.67, 0.62), 0.82, 0.0)
	var facade := MeshInstance3D.new()
	var facade_mesh := BoxMesh.new()
	facade_mesh.size = Vector3(3.55, 3.5, 0.16)
	facade.mesh = facade_mesh
	facade.material_override = glass
	facade.position = Vector3(0, 1.8, -0.08)
	root.add_child(facade)
	# Trame triangulaire extérieure inspirée de l'enveloppe documentée :
	# barres distinctes, lisibles et remplaçables, sans texture photo intégrée.
	var columns := 5
	var rows := 4
	var width := 3.6
	var height := 3.65
	for row in range(rows):
		for col in range(columns):
			var x0 := -width * 0.5 + width * float(col) / float(columns)
			var x1 := -width * 0.5 + width * float(col + 1) / float(columns)
			var y0 := 0.05 + height * float(row) / float(rows)
			var y1 := 0.05 + height * float(row + 1) / float(rows)
			_add_facade_beam(root, Vector2(x0, y0), Vector2(x1, y1), padouk, "TriDiagA_%d_%d" % [row, col])
			_add_facade_beam(root, Vector2(x1, y0), Vector2(x0, y1), padouk, "TriDiagB_%d_%d" % [row, col])
		_add_facade_beam(root, Vector2(-width * 0.5, y0), Vector2(width * 0.5, y0), padouk, "TriHorizontal_%d" % row)
	_add_facade_beam(root, Vector2(-width * 0.5, 0.05), Vector2(-width * 0.5, height + 0.05), padouk, "TriLeftEdge")
	_add_facade_beam(root, Vector2(width * 0.5, 0.05), Vector2(width * 0.5, height + 0.05), padouk, "TriRightEdge")
	var base := MeshInstance3D.new()
	var base_mesh := BoxMesh.new()
	base_mesh.size = Vector3(4.0, 0.16, 1.0)
	base.mesh = base_mesh
	base.material_override = concrete
	base.position = Vector3(0, -0.08, 0.0)
	root.add_child(base)
	var label := Label3D.new()
	label.text = "COMILOG — trame triangulaire Padouk"
	label.font_size = 22
	label.pixel_size = 0.004
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.position = Vector3(0, 4.15, 0.2)
	root.add_child(label)


func _add_facade_beam(parent: Node3D, a: Vector2, b: Vector2, material: Material, node_name: String) -> void:
	var delta := b - a
	var beam := MeshInstance3D.new()
	beam.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = Vector3(delta.length(), 0.065, 0.075)
	beam.mesh = mesh
	beam.material_override = material
	beam.position = Vector3((a.x + b.x) * 0.5, (a.y + b.y) * 0.5, 0.12)
	beam.rotation.z = atan2(delta.y, delta.x)
	parent.add_child(beam)


func _preview_material(color: Color, roughness: float, metallic: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material
