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
