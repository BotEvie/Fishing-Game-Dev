class_name Shapes
extends RefCounted

static var materials := {}
static var meshes := {}

static func part(parent: Node3D, mesh: Mesh, pos: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	var piece := MeshInstance3D.new()
	if not materials.has(color):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(color)
		m.roughness = 0.9
		materials[color] = m
	piece.mesh = mesh
	piece.material_override = materials[color]
	piece.position = pos
	piece.scale = size
	parent.add_child(piece)
	return piece

static func box(parent: Node3D, pos: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	if not meshes.has("box"):
		meshes.box = BoxMesh.new()
	return part(parent, meshes.box, pos, size, color)

static func ball(parent: Node3D, pos: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	if not meshes.has("ball"):
		var sphere := SphereMesh.new()
		sphere.radial_segments = 12
		sphere.rings = 7
		meshes.ball = sphere
	return part(parent, meshes.ball, pos, size, color)

static func tube(parent: Node3D, pos: Vector3, size: Vector3, color: String, taper := 1.0, sides := 10) -> MeshInstance3D:
	var key := str(taper, "/", sides)
	if not meshes.has(key):
		var cylinder := CylinderMesh.new()
		cylinder.radial_segments = sides
		cylinder.top_radius = taper * 0.5
		cylinder.bottom_radius = 0.5
		cylinder.height = 1
		meshes[key] = cylinder
	return part(parent, meshes[key], pos, size, color)

static func solid(parent: Node3D, pos: Vector3, size: Vector3, layer := 1) -> void:
	var b := StaticBody3D.new()
	b.collision_layer = layer
	b.position = pos
	var hit := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	hit.shape = shape
	b.add_child(hit)
	parent.add_child(b)
