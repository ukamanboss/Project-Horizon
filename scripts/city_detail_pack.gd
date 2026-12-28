extends Node3D
# Lightweight mobile-friendly city dressing for Project Horizon.
# Uses shared primitive meshes/materials to keep draw calls and import size modest.

var mats: Dictionary = {}

func _ready() -> void:
	_build_materials()
	_build_street_lights()
	_build_guardrails()
	_build_traffic_signals()
	_build_coastal_edge()
	_build_street_furniture()
	_build_palms()

func _build_materials() -> void:
	mats["metal"] = _mat(Color(0.075, 0.095, 0.12), 0.78, 0.32)
	mats["silver"] = _mat(Color(0.48, 0.56, 0.62), 0.86, 0.24)
	mats["glass"] = _mat(Color(0.08, 0.32, 0.42), 0.42, 0.18)
	mats["warm"] = _mat(Color(1.0, 0.72, 0.32), 0.18, 0.3, true)
	mats["red"] = _mat(Color(0.92, 0.035, 0.025), 0.12, 0.28, true)
	mats["green"] = _mat(Color(0.04, 0.78, 0.28), 0.12, 0.28, true)
	mats["concrete"] = _mat(Color(0.32, 0.36, 0.38), 0.05, 0.88)
	mats["wood"] = _mat(Color(0.32, 0.18, 0.09), 0.0, 0.9)
	mats["leaf"] = _mat(Color(0.055, 0.28, 0.13), 0.0, 0.95)
	mats["water"] = _mat(Color(0.025, 0.25, 0.34), 0.38, 0.2)

func _mat(color: Color, metallic: float, roughness: float, emission := false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.metallic = metallic
	m.roughness = roughness
	if emission:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 1.35
	return m

func _box(pos: Vector3, size: Vector3, material: Material, solid := false) -> void:
	var node: Node3D = StaticBody3D.new() if solid else Node3D.new()
	node.position = pos
	var mesh := MeshInstance3D.new()
	var shape_mesh := BoxMesh.new()
	shape_mesh.size = size
	mesh.mesh = shape_mesh
	mesh.material_override = material
	node.add_child(mesh)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		node.add_child(collision)
	add_child(node)

func _cylinder(pos: Vector3, radius: float, height: float, material: Material) -> void:
	var mesh := MeshInstance3D.new()
	var shape := CylinderMesh.new()
	shape.top_radius = radius
	shape.bottom_radius = radius
	shape.height = height
	mesh.mesh = shape
	mesh.position = pos
	mesh.material_override = material
	add_child(mesh)

func _build_street_lights() -> void:
	for side in [-1, 1]:
		for z in range(-185, 186, 46):
			var x := float(side) * 12.2
			_cylinder(Vector3(x, 3.2, z), 0.12, 6.4, mats["metal"])
			_box(Vector3(x - side * 0.62, 6.25, z), Vector3(1.35, 0.12, 0.18), mats["silver"])
			_box(Vector3(x - side * 1.12, 6.13, z), Vector3(0.42, 0.10, 0.32), mats["warm"])

func _build_guardrails() -> void:
	for side in [-1, 1]:
		for z in range(-190, 191, 24):
			_box(Vector3(float(side) * 10.4, 0.52, z), Vector3(0.12, 0.9, 22.0), mats["silver"])
			for dz in [-9, 0, 9]:
				_box(Vector3(float(side) * 10.4, 0.12, z + dz), Vector3(0.22, 0.24, 0.22), mats["metal"])

func _build_traffic_signals() -> void:
	for p in [Vector3(-10.8, 0, -65), Vector3(10.8, 0, -65), Vector3(-10.8, 0, 75), Vector3(10.8, 0, 75)]:
		_cylinder(p + Vector3(0, 2.0, 0), 0.09, 4.0, mats["metal"])
		_box(p + Vector3(0, 3.55, 0), Vector3(0.42, 1.05, 0.28), mats["metal"])
		_cylinder(p + Vector3(0, 3.84, -0.16), 0.105, 0.08, mats["red"])
		_cylinder(p + Vector3(0, 3.55, -0.16), 0.105, 0.08, mats["warm"])
		_cylinder(p + Vector3(0, 3.26, -0.16), 0.105, 0.08, mats["green"])

func _build_coastal_edge() -> void:
	# Waterfront is beyond the east-side park, with a low seawall and promenade.
	_box(Vector3(175, -0.18, 0), Vector3(92, 0.22, 430), mats["water"])
	_box(Vector3(128, 0.16, 0), Vector3(2.0, 0.8, 430), mats["concrete"], true)
	_box(Vector3(139, 0.04, 0), Vector3(18, 0.16, 420), mats["concrete"])
	for z in range(-190, 191, 20):
		_cylinder(Vector3(145, 0.72, z), 0.08, 1.35, mats["silver"])

func _build_street_furniture() -> void:
	for side in [-1, 1]:
		for z in range(-170, 171, 52):
			var x := float(side) * 16.2
			_box(Vector3(x, 0.62, z), Vector3(2.1, 0.16, 0.62), mats["wood"])
			_box(Vector3(x, 0.92, z + 0.23), Vector3(2.1, 0.55, 0.12), mats["wood"])
			for dx in [-0.82, 0.82]:
				_box(Vector3(x + dx, 0.28, z), Vector3(0.12, 0.55, 0.12), mats["metal"])

func _build_palms() -> void:
	for z in range(-180, 181, 36):
		var x := 116.0
		_cylinder(Vector3(x, 2.2, z), 0.22, 4.4, mats["wood"])
		for i in range(6):
			var angle := TAU * float(i) / 6.0
			var leaf := MeshInstance3D.new()
			var blade := BoxMesh.new()
			blade.size = Vector3(0.28, 0.08, 2.7)
			leaf.mesh = blade
			leaf.position = Vector3(x + cos(angle) * 0.8, 4.45, z + sin(angle) * 0.8)
			leaf.rotation.y = -angle
			leaf.rotation.x = -0.18
			leaf.material_override = mats["leaf"]
			add_child(leaf)
