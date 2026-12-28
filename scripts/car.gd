extends CharacterBody3D

@export var acceleration := 20.0
@export var max_speed := 32.0
@export var reverse_speed := 9.0
@export var braking := 34.0
@export var coast_drag := 8.0
@export var steering_rate := 1.65
@export var lateral_grip := 7.5

var speed := 0.0
var visual: Node3D
var camera_pivot: Node3D
var wheels: Array[MeshInstance3D] = []

func _ready() -> void:
	_build_collision()
	_build_car()
	_build_camera()

func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake_input := Input.get_action_strength("brake")
	if throttle > 0.0:
		speed = move_toward(speed, max_speed, acceleration * throttle * delta)
	elif brake_input > 0.0:
		if speed > 1.0:
			speed = move_toward(speed, 0.0, braking * brake_input * delta)
		else:
			speed = move_toward(speed, -reverse_speed, acceleration * brake_input * delta)
	else:
		speed = move_toward(speed, 0.0, coast_drag * delta)

	var steer := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	var speed_factor: float = clampf(abs(speed) / 5.0, 0.0, 1.0)
	if abs(speed) > 0.35:
		rotate_y(-steer * steering_rate * speed_factor * delta * sign(speed))

	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var lateral_speed := velocity.dot(right)
	var vertical_speed := velocity.y
	velocity = forward * speed
	velocity += right * move_toward(lateral_speed, 0.0, lateral_grip * delta)
	velocity.y = vertical_speed - 22.0 * delta
	move_and_slide()

	if is_on_floor() and velocity.y < 0.0:
		velocity.y = -0.5
	if visual:
		visual.rotation.z = lerp(visual.rotation.z, -steer * 0.025 * speed_factor, delta * 5.0)
	for wheel in wheels:
		wheel.rotate_x(speed * delta / 0.38)

func get_speed_kmh() -> int:
	return int(round(abs(speed) * 3.6))

func _build_collision() -> void:
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.9, 1.15, 4.0)
	shape.shape = box
	shape.position.y = 0.62
	add_child(shape)
	floor_snap_length = 0.35
	floor_max_angle = deg_to_rad(50.0)

func _build_car() -> void:
	visual = Node3D.new()
	add_child(visual)
	_part(Vector3(0,0.65,0), Vector3(2.0,0.65,4.1), Color(0.78,0.08,0.055))
	_part(Vector3(0,1.13,-0.25), Vector3(1.55,0.58,1.9), Color(0.12,0.20,0.26))
	for x in [-1.0, 1.0]:
		for z in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.38
			mesh.bottom_radius = 0.38
			mesh.height = 0.24
			wheel.mesh = mesh
			wheel.position = Vector3(x,0.38,z)
			wheel.rotation.z = PI / 2.0
			var material := StandardMaterial3D.new()
			material.albedo_color = Color(0.025,0.028,0.035)
			material.roughness = 0.88
			wheel.material_override = material
			visual.add_child(wheel)
			wheels.append(wheel)
	_part(Vector3(0,0.72,-2.08), Vector3(1.45,0.18,0.08), Color(1.0,0.72,0.28), 0.3)
	_part(Vector3(0,0.72,2.08), Vector3(1.45,0.18,0.08), Color(0.9,0.025,0.02), 0.3)

func _part(pos: Vector3, size: Vector3, color: Color, emission := 0.0) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = pos
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.48
	material.roughness = 0.3
	if emission > 0.0:
		material.emission_enabled = true
		material.emission = color
		material.emission_energy_multiplier = emission
	mesh.material_override = material
	visual.add_child(mesh)

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 3.0, 7.8)
	add_child(camera_pivot)
	var camera := Camera3D.new()
	camera.current = true
	camera.fov = 76.0
	camera.position = Vector3(0, 0.9, 0)
	camera_pivot.add_child(camera)
	camera.look_at(global_position + Vector3(0, 1.0, 0), Vector3.UP)
