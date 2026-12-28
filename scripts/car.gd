extends CharacterBody3D

@export var acceleration := 24.0
@export var max_speed := 34.0
@export var braking := 38.0
@export var steering_rate := 1.75
var speed := 0.0
var visual: Node3D

func _ready() -> void:
	_build_car()
	_build_camera()

func _physics_process(delta: float) -> void:
	var throttle = Input.get_action_strength("accelerate") - Input.get_action_strength("brake")
	if throttle > 0.0:
		speed = move_toward(speed, max_speed, acceleration * delta)
	elif throttle < 0.0:
		speed = move_toward(speed, -max_speed * 0.28, braking * delta)
	else:
		speed = move_toward(speed, 0.0, 7.0 * delta)
	var steer = Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	var grip = clamp(abs(speed) / 8.0, 0.18, 1.0)
	rotate_y(-steer * steering_rate * grip * delta * sign(speed if abs(speed) > 0.1 else 1.0))
	velocity = -global_transform.basis.z * speed
	velocity.y -= 22.0 * delta
	move_and_slide()
	if visual:
		visual.rotation.z = lerp(visual.rotation.z, -steer * 0.035, delta * 5.0)

func _build_car() -> void:
	visual = Node3D.new()
	add_child(visual)
	_part(Vector3(0,0.65,0), Vector3(2.0,0.65,4.1), Color(0.78,0.08,0.055))
	_part(Vector3(0,1.13,-0.25), Vector3(1.55,0.58,1.9), Color(0.12,0.20,0.26))
	for x in [-1.0, 1.0]:
		for z in [-1.35, 1.35]:
			var wheel = MeshInstance3D.new()
			var m = CylinderMesh.new()
			m.top_radius = 0.38
			m.bottom_radius = 0.38
			m.height = 0.24
			wheel.mesh = m
			wheel.position = Vector3(x,0.38,z)
			wheel.rotation.z = PI / 2
			var wm = StandardMaterial3D.new()
			wm.albedo_color = Color(0.025,0.028,0.035)
			wheel.material_override = wm
			visual.add_child(wheel)
	_part(Vector3(0,0.72,-2.08), Vector3(1.45,0.18,0.08), Color(1.0,0.72,0.28))
	_part(Vector3(0,0.72,2.08), Vector3(1.45,0.18,0.08), Color(0.9,0.025,0.02))

func _part(pos: Vector3, size: Vector3, color: Color) -> void:
	var mesh = MeshInstance3D.new()
	var box = BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = pos
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = 0.55
	mat.roughness = 0.28
	mesh.material_override = mat
	visual.add_child(mesh)

func _build_camera() -> void:
	var pivot = Node3D.new()
	pivot.position = Vector3(0, 3.2, 7.5)
	add_child(pivot)
	var camera = Camera3D.new()
	camera.current = true
	camera.fov = 72
	camera.position = Vector3(0, 1.0, 3.5)
	pivot.add_child(camera)
