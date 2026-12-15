extends SceneTree
## Test léger du tapis d'herbe : vérifie la génération de touffes sur une surface
## horizontale et la création effective d'un MultiMesh sans charger la carte complète.

func _initialize() -> void:
	var generator_script: Script = load("res://game/scripts/grass_generator.gd")
	if generator_script == null:
		push_error("Grass test: impossible de charger GrassGenerator.")
		quit(1)
		return

	var generator := generator_script.new() as Node3D
	root.add_child(generator)

	var mesh := ArrayMesh.new()
	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3(-2.0, 0.0, -2.0),
		Vector3(2.0, 0.0, -2.0),
		Vector3(2.0, 0.0, 2.0),
		Vector3(-2.0, 0.0, 2.0)
	])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)

	var ground := MeshInstance3D.new()
	ground.name = "Grass_Test_Ground"
	ground.mesh = mesh
	root.add_child(ground)

	generator.call("add_mesh_surface", ground, 0)
	generator.call("build")

	var multimesh_instances := 0
	var generated_blades := 0
	for child in generator.get_children():
		if child is MultiMeshInstance3D and child.multimesh != null:
			multimesh_instances += 1
			generated_blades += child.multimesh.instance_count

	if multimesh_instances == 0 or generated_blades < 100:
		push_error("Grass test: tapis insuffisant. MultiMeshes=%d, touffes=%d" % [multimesh_instances, generated_blades])
		quit(1)
		return

	print("Grass test OK: %d secteur(s), %d touffes générées." % [multimesh_instances, generated_blades])
	quit(0)
