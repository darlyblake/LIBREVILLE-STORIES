class_name BuildingFacadeKit
extends RefCounted
## Kit de détails architecturaux modulaires.
## Les pièces sont orientées façade : X = largeur, Y = hauteur, Z = profondeur.
## Chaque fonction retourne un Node3D indépendant à positionner sur un bâtiment existant.

const FRAME_COLOR := Color(0.22, 0.24, 0.25)
const METAL_COLOR := Color(0.34, 0.37, 0.39)
const DOOR_COLOR := Color(0.34, 0.23, 0.15)


static func make_window(
	width: float = 1.2,
	height: float = 1.35,
	frame_depth: float = 0.07,
	frame_material: Material = null,
	glass_material: Material = null,
	mullions: int = 1
) -> Node3D:
	var root := Node3D.new()
	root.name = "FacadeWindow"
	var frame := frame_material if frame_material != null else _solid(FRAME_COLOR, 0.62, 0.35)
	var glass := glass_material if glass_material != null else BuildingMaterialLibrary.make_glass()
	var bar := maxf(frame_depth, 0.035)
	_box(root, "GlassPane", Vector3(width - bar * 1.5, height - bar * 1.5, 0.025), Vector3(0, 0, -bar * 0.25), glass)
	_box(root, "FrameLeft", Vector3(bar, height, frame_depth), Vector3(-width * 0.5 + bar * 0.5, 0, 0), frame)
	_box(root, "FrameRight", Vector3(bar, height, frame_depth), Vector3(width * 0.5 - bar * 0.5, 0, 0), frame)
	_box(root, "FrameTop", Vector3(width, bar, frame_depth), Vector3(0, height * 0.5 - bar * 0.5, 0), frame)
	_box(root, "FrameBottom", Vector3(width, bar, frame_depth), Vector3(0, -height * 0.5 + bar * 0.5, 0), frame)
	var count := clampi(mullions, 0, 4)
	for i in range(count):
		var x := -width * 0.5 + width * float(i + 1) / float(count + 1)
		_box(root, "VerticalMullion_%02d" % i, Vector3(bar * 0.55, height - bar * 2.0, frame_depth * 0.8), Vector3(x, 0, 0.015), frame)
	_box(root, "WindowSill", Vector3(width + 0.12, bar * 0.7, frame_depth * 1.8), Vector3(0, -height * 0.5 - bar * 0.25, frame_depth * 0.25), frame)
	return root


static func make_door(
	width: float = 1.0,
	height: float = 2.15,
	frame_depth: float = 0.09,
	frame_material: Material = null,
	door_material: Material = null
) -> Node3D:
	var root := Node3D.new()
	root.name = "FacadeDoor"
	var frame := frame_material if frame_material != null else _solid(FRAME_COLOR, 0.7, 0.3)
	var panel := door_material if door_material != null else _solid(DOOR_COLOR, 0.82, 0.0)
	var bar := maxf(frame_depth, 0.04)
	_box(root, "DoorPanel", Vector3(width - bar * 2.0, height - bar, 0.07), Vector3(0, -bar * 0.5, -0.025), panel)
	_box(root, "FrameLeft", Vector3(bar, height, frame_depth), Vector3(-width * 0.5 + bar * 0.5, 0, 0), frame)
	_box(root, "FrameRight", Vector3(bar, height, frame_depth), Vector3(width * 0.5 - bar * 0.5, 0, 0), frame)
	_box(root, "FrameTop", Vector3(width, bar, frame_depth), Vector3(0, height * 0.5 - bar * 0.5, 0), frame)
	_box(root, "Handle", Vector3(0.035, 0.13, 0.045), Vector3(width * 0.31, -0.02, 0.055), _solid(Color(0.72, 0.68, 0.55), 0.25, 0.85))
	return root


static func make_balcony(
	width: float = 2.4,
	depth: float = 0.9,
	rail_height: float = 1.0,
	rail_material: Material = null,
	slab_material: Material = null,
	baluster_count: int = 7
) -> Node3D:
	var root := Node3D.new()
	root.name = "FacadeBalcony"
	var rail := rail_material if rail_material != null else _solid(METAL_COLOR, 0.5, 0.72)
	var slab := slab_material if slab_material != null else BuildingMaterialLibrary.make_concrete()
	_box(root, "BalconySlab", Vector3(width, 0.14, depth), Vector3(0, -0.07, depth * 0.5), slab)
	_box(root, "FrontTopRail", Vector3(width, 0.055, 0.055), Vector3(0, rail_height, depth), rail)
	_box(root, "FrontBottomRail", Vector3(width, 0.045, 0.045), Vector3(0, 0.12, depth), rail)
	var count := clampi(baluster_count, 2, 20)
	for i in range(count + 1):
		var x := -width * 0.5 + width * float(i) / float(count)
		_box(root, "FrontBaluster_%02d" % i, Vector3(0.035, rail_height - 0.12, 0.035), Vector3(x, rail_height * 0.5 + 0.06, depth), rail)
	for side in [-1.0, 1.0]:
		_box(root, "SideTopRail_%s" % str(side), Vector3(0.055, 0.055, depth), Vector3(side * width * 0.5, rail_height, depth * 0.5), rail)
	return root


static func make_ac_unit(
	width: float = 0.82,
	height: float = 0.55,
	depth: float = 0.32,
	casing_material: Material = null
) -> Node3D:
	var root := Node3D.new()
	root.name = "ExteriorACUnit"
	var casing := casing_material if casing_material != null else _solid(Color(0.78, 0.79, 0.76), 0.72, 0.08)
	var dark := _solid(Color(0.12, 0.14, 0.15), 0.88, 0.0)
	_box(root, "AC_Casing", Vector3(width, height, depth), Vector3(0, 0, 0), casing)
	_box(root, "AC_FrontGrille", Vector3(width * 0.68, height * 0.62, 0.025), Vector3(0, 0, depth * 0.5 + 0.012), dark)
	for i in range(5):
		var y := -height * 0.24 + height * 0.12 * float(i)
		_box(root, "AC_GrilleSlat_%02d" % i, Vector3(width * 0.62, 0.018, 0.018), Vector3(0, y, depth * 0.5 + 0.03), casing)
	_box(root, "AC_Mount", Vector3(width * 0.78, 0.06, depth * 0.72), Vector3(0, -height * 0.5 - 0.05, -0.02), _solid(METAL_COLOR, 0.58, 0.7))
	return root


static func make_railing(
	width: float = 2.0,
	height: float = 1.0,
	material: Material = null,
	baluster_count: int = 8
) -> Node3D:
	var root := Node3D.new()
	root.name = "FacadeRailing"
	var metal := material if material != null else _solid(METAL_COLOR, 0.48, 0.78)
	_box(root, "TopRail", Vector3(width, 0.06, 0.06), Vector3(0, height, 0), metal)
	_box(root, "BottomRail", Vector3(width, 0.045, 0.045), Vector3(0, 0.08, 0), metal)
	var count := clampi(baluster_count, 2, 24)
	for i in range(count + 1):
		var x := -width * 0.5 + width * float(i) / float(count)
		_box(root, "Baluster_%02d" % i, Vector3(0.035, height - 0.08, 0.035), Vector3(x, height * 0.5 + 0.04, 0), metal)
	return root


static func make_security_grille(
	width: float = 1.2,
	height: float = 1.35,
	bar_spacing: float = 0.16,
	material: Material = null
) -> Node3D:
	## Grille de protection extérieure fréquente sur les ouvertures urbaines.
	var root := Node3D.new()
	root.name = "WindowSecurityGrille"
	var metal := material if material != null else _solid(Color(0.16, 0.18, 0.19), 0.48, 0.78)
	var bar := 0.025
	_box(root, "GrilleTop", Vector3(width, bar, bar), Vector3(0, height * 0.5, 0), metal)
	_box(root, "GrilleBottom", Vector3(width, bar, bar), Vector3(0, -height * 0.5, 0), metal)
	_box(root, "GrilleLeft", Vector3(bar, height, bar), Vector3(-width * 0.5, 0, 0), metal)
	_box(root, "GrilleRight", Vector3(bar, height, bar), Vector3(width * 0.5, 0, 0), metal)
	var spacing := maxf(bar_spacing, 0.08)
	var vertical_count := maxi(1, int(floor(width / spacing)))
	for i in range(1, vertical_count + 1):
		var x := -width * 0.5 + width * float(i) / float(vertical_count + 1)
		_box(root, "GrilleVertical_%02d" % i, Vector3(bar, height, bar), Vector3(x, 0, 0), metal)
	var horizontal_count := maxi(1, int(floor(height / 0.32)))
	for i in range(1, horizontal_count + 1):
		var y := -height * 0.5 + height * float(i) / float(horizontal_count + 1)
		_box(root, "GrilleHorizontal_%02d" % i, Vector3(width, bar, bar), Vector3(0, y, 0), metal)
	return root


static func make_louver_shutter(
	width: float = 0.62,
	height: float = 1.25,
	slat_count: int = 10,
	material: Material = null
) -> Node3D:
	## Volet persienné indépendant, adapté aux façades tropicales.
	var root := Node3D.new()
	root.name = "LouveredShutter"
	var frame := material if material != null else _solid(Color(0.30, 0.34, 0.35), 0.68, 0.42)
	var border := 0.045
	_box(root, "ShutterLeft", Vector3(border, height, 0.07), Vector3(-width * 0.5 + border * 0.5, 0, 0), frame)
	_box(root, "ShutterRight", Vector3(border, height, 0.07), Vector3(width * 0.5 - border * 0.5, 0, 0), frame)
	var count := clampi(slat_count, 3, 24)
	var clear_height := height - border * 2.0
	for i in range(count):
		var y := -height * 0.5 + border + clear_height * (float(i) + 0.5) / float(count)
		var slat := _box(root, "Louver_%02d" % i, Vector3(width - border * 2.0, clear_height / float(count) * 0.42, 0.09), Vector3(0, y, 0.015), frame)
		slat.rotation.x = deg_to_rad(-18.0)
	_box(root, "ShutterTop", Vector3(width, border, 0.07), Vector3(0, height * 0.5 - border * 0.5, 0), frame)
	_box(root, "ShutterBottom", Vector3(width, border, 0.07), Vector3(0, -height * 0.5 + border * 0.5, 0), frame)
	return root


static func make_shop_sign(
	width: float = 2.0,
	height: float = 0.48,
	text_value: String = "COMMERCE",
	background_material: Material = null,
	text_color: Color = Color(0.96, 0.94, 0.86)
) -> Node3D:
	## Enseigne simple à personnaliser pour les boutiques et ateliers.
	var root := Node3D.new()
	root.name = "ShopSign"
	var backing := background_material if background_material != null else _solid(Color(0.12, 0.20, 0.27), 0.72, 0.08)
	_box(root, "SignBacking", Vector3(width, height, 0.12), Vector3.ZERO, backing)
	var label := Label3D.new()
	label.name = "SignText"
	label.text = text_value
	label.font_size = 48
	label.pixel_size = minf(width / maxf(float(text_value.length()) * 0.62, 1.0), height * 0.72) / 48.0
	label.position = Vector3(0, 0, 0.071)
	label.modulate = text_color
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	root.add_child(label)
	return root


static func _box(parent: Node3D, node_name: String, dimensions: Vector3, local_position: Vector3, material: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	instance.mesh = mesh
	instance.position = local_position
	instance.material_override = material
	parent.add_child(instance)
	return instance


static func _solid(color: Color, roughness: float, metallic: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = clampf(roughness, 0.0, 1.0)
	material.metallic = clampf(metallic, 0.0, 1.0)
	return material
