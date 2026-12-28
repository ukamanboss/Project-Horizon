extends Node3D

const CarScript = preload("res://scripts/car.gd")
const HUDScript = preload("res://scripts/mobile_hud.gd")

func _ready() -> void:
	_build_environment()
	_build_world()
	var car = CharacterBody3D.new()
	car.name = "PlayerCar"
	car.set_script(CarScript)
	add_child(car)
	car.position = Vector3(0, 0.8, 8)
	var hud = Control.new()
	hud.set_script(HUDScript)
	add_child(hud)

func _build_environment() -> void:
	var env = WorldEnvironment.new()
	var e = Environment.new()
	e.background_mode = Environment.BG_SKY
	e.sky = Sky.new()
	e.sky.sky_material = ProceduralSkyMaterial.new()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.68, 0.74, 0.86)
	e.ambient_light_energy = 0.65
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	e.tonemap_exposure = 1.05
	env.environment = e
	add_child(env)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

func _build_world() -> void:
	_box("Ground", Vector3(0, -0.35, 0), Vector3(180, 0.5, 180), Color(0.20, 0.34, 0.22))
	_box("Main road", Vector3(0, 0, 0), Vector3(15, 0.12, 180), Color(0.075, 0.085, 0.10))
	_box("Cross road", Vector3(0, 0.01, -32), Vector3(180, 0.13, 12), Color(0.075, 0.085, 0.10))
	for z in range(-80, 81, 12):
		_box("Lane marking", Vector3(0, 0.08, z), Vector3(0.18, 0.025, 5), Color(0.95, 0.91, 0.72))
	for side in [-1, 1]:
		for i in range(7):
			var z = -66 + i * 21
			var h = 8.0 + float((i * 7 + int(side * 3)) % 5) * 3.2
			var w = 7.0 + float(i % 3) * 2.0
			var x = side * (18.0 + float(i % 2) * 8.0)
			var color = [Color(0.48,0.54,0.60), Color(0.62,0.57,0.48), Color(0.38,0.49,0.55)][i % 3]
			_box("City block", Vector3(x, h * 0.5, z), Vector3(w, h, 10), color)
			for floor_i in range(int(h / 3.0)):
				for win in range(2):
					_box("Window", Vector3(x - w * 0.22 + win * w * 0.44, 1.8 + floor_i * 3.0, z + 5.06), Vector3(1.1, 1.0, 0.06), Color(0.35,0.65,0.78))
	_box("Horizon ridge", Vector3(0, 5, -105), Vector3(220, 10, 20), Color(0.24,0.34,0.31))

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> void:
	var body = StaticBody3D.new()
	body.name = label
	body.position = pos
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.82
	mesh.material_override = mat
	body.add_child(mesh)
	var shape = CollisionShape3D.new()
	var collision = BoxShape3D.new()
	collision.size = size
	shape.shape = collision
	body.add_child(shape)
	add_child(body)
