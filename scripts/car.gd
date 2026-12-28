extends RigidBody3D

@export var engine_force := 1850.0
@export var brake_force := 1850.0
@export var max_speed_kmh := 260.0
@export var steering_angle := 0.48
@export var suspension_rest := 0.48
@export var suspension_travel := 0.28
@export var spring_strength := 34000.0
@export var damper_strength := 4200.0
@export var lateral_grip := 8.5

var wheels: Array[RayCast3D] = []
var wheel_visuals: Array[MeshInstance3D] = []
var front_visuals: Array[Node3D] = []
var camera_pivot: Node3D
var chase_camera: Camera3D
var cockpit_camera: Camera3D
var steer_value := 0.0
var current_speed := 0.0
var gear_state := "D"
var engine_audio: AudioStreamPlayer3D
var engine_phase := 0.0
var skid_particles: Array[GPUParticles3D] = []
var mobile_controls: Dictionary = {"accelerate": false, "brake": false, "steer_left": false, "steer_right": false, "handbrake": false, "reverse": false}
var handbrake_active := false
var camera_mode := 0
var body_paint: StandardMaterial3D
var paint_index := 0
var paint_colors := [Color(0.72, 0.035, 0.025), Color(0.04, 0.22, 0.72), Color(0.82, 0.78, 0.66), Color(0.06, 0.07, 0.08), Color(0.08, 0.48, 0.29)]

func _ready() -> void:
	mass = 1320.0
	gravity_scale = 1.0
	linear_damp = 0.08
	angular_damp = 1.8
	continuous_cd = true
	can_sleep = false
	_build_collision()
	var has_imported_car := _build_imported_car()
	if not has_imported_car:
		_build_body()
	# Always create wheel geometry: imported GLBs can omit wheel meshes or use unusual pivots.
	_build_wheels()
	if not has_imported_car:
		push_warning("Player car GLB unavailable or invalid; using visible procedural sports car.")
	_build_cameras()
	_build_audio()
	_build_vfx()

func _physics_process(delta: float) -> void:
	# Deterministic arcade drivetrain: touch input directly changes chassis velocity.
	var throttle := maxf(Input.get_action_strength("accelerate"), 1.0 if mobile_controls["accelerate"] else 0.0)
	var brake_input := maxf(Input.get_action_strength("brake"), 1.0 if mobile_controls["brake"] else 0.0)
	var reverse_input := Input.get_action_strength("reverse") > 0.1 or mobile_controls["reverse"]
	handbrake_active = Input.get_action_strength("handbrake") > 0.1 or mobile_controls["handbrake"]
	var steer_input := maxf(Input.get_action_strength("steer_right"), 1.0 if mobile_controls["steer_right"] else 0.0) - maxf(Input.get_action_strength("steer_left"), 1.0 if mobile_controls["steer_left"] else 0.0)
	steer_value = move_toward(steer_value, steer_input, delta * 4.0)
	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var forward_speed := linear_velocity.dot(forward)
	var max_speed := max_speed_kmh / 3.6

	if reverse_input:
		gear_state = "R"
		if forward_speed > 0.5:
			forward_speed = move_toward(forward_speed, 0.0, 30.0 * delta)
		else:
			forward_speed = maxf(forward_speed - 11.0 * delta, -12.5)
	elif brake_input > 0.0:
		gear_state = "D" if forward_speed >= -0.1 else "R"
		forward_speed = move_toward(forward_speed, 0.0, 28.0 * brake_input * delta)
	elif throttle > 0.0:
		gear_state = "D"
		if forward_speed < -0.5:
			forward_speed = move_toward(forward_speed, 0.0, 28.0 * delta)
		else:
			forward_speed = minf(forward_speed + 22.0 * throttle * delta, max_speed)
	elif handbrake_active:
		gear_state = "D" if forward_speed >= 0.0 else "R"
		forward_speed = move_toward(forward_speed, 0.0, 18.0 * delta)
	else:
		gear_state = "R" if forward_speed < -0.1 else "D"
		forward_speed = move_toward(forward_speed, 0.0, 0.45 * delta)

	var side_speed := linear_velocity.dot(right)
	var grip := 9.5 if not handbrake_active else 2.0
	var vertical_speed := linear_velocity.y
	var horizontal_velocity := forward * forward_speed
	horizontal_velocity -= right * side_speed * minf(grip * delta, 1.0)
	linear_velocity = Vector3(horizontal_velocity.x, vertical_speed, horizontal_velocity.z)

	var speed_ratio := clampf(absf(forward_speed) / max_speed, 0.0, 1.0)
	var steer_strength := lerpf(0.35, 1.15, speed_ratio)
	if absf(forward_speed) > 0.15:
		angular_velocity.y = -steer_value * steer_strength * signf(forward_speed)
	else:
		angular_velocity.y = move_toward(angular_velocity.y, 0.0, delta * 2.0)
	current_speed = absf(forward_speed) * 3.6
	for particles in skid_particles:
		particles.emitting = (handbrake_active and current_speed > 12.0) or absf(side_speed) > 5.0

	# Animate wheel visuals and steering.
	for i in range(wheel_visuals.size()):
		var wheel := wheel_visuals[i]
		if i < 2:
			wheel.rotation.y = -steer_value * steering_angle
		wheel.rotate_object_local(Vector3.RIGHT, absf(forward_speed) * delta * 2.2)

func _process(delta: float) -> void:
	_update_engine_audio()
	if camera_pivot:
		var target := global_position + Vector3(0, 2.1, 0)
		camera_pivot.global_position = camera_pivot.global_position.lerp(target, 1.0 - exp(-5.5 * delta))
		camera_pivot.global_rotation.y = lerp_angle(camera_pivot.global_rotation.y, global_rotation.y, 1.0 - exp(-4.0 * delta))

func set_mobile_control(action: String, pressed: bool) -> void:
	if mobile_controls.has(action):
		mobile_controls[action] = pressed

func get_speed_kmh() -> int:
	return int(round(current_speed))

func get_gear_display() -> String:
	return gear_state

func cycle_paint() -> void:
	paint_index = (paint_index + 1) % paint_colors.size()
	if body_paint:
		body_paint.albedo_color = paint_colors[paint_index]

func toggle_camera() -> void:
	camera_mode = (camera_mode + 1) % 2
	chase_camera.current = camera_mode == 0
	cockpit_camera.current = camera_mode == 1

func _build_collision() -> void:
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.92, 0.62, 4.25)
	collision.shape = shape
	collision.position.y = 0.40
	add_child(collision)

func _build_imported_car() -> bool:
	var model_path := "res://assets/cars/bluehour.glb"
	if not ResourceLoader.exists(model_path):
		return false
	var packed := load(model_path) as PackedScene
	if packed == null:
		push_warning("Player car GLB could not be loaded.")
		return false
	var model := packed.instantiate() as Node3D
	if model == null:
		return false
	model.name = "BlueHourImported3D"
	model.rotation.y = PI
	add_child(model)

	# Normalize arbitrary public GLB origins/scales to the game's chassis dimensions.
	var mesh_nodes: Array[MeshInstance3D] = []
	_collect_car_meshes(model, mesh_nodes)
	var have_bounds := false
	var bounds := AABB()
	for mesh_node in mesh_nodes:
		if mesh_node.mesh == null or not mesh_node.visible:
			continue
		var relative_transform: Transform3D = model.global_transform.affine_inverse() * mesh_node.global_transform
		var mesh_bounds: AABB = mesh_node.get_aabb() * relative_transform
		if not have_bounds:
			bounds = mesh_bounds
			have_bounds = true
		else:
			bounds = bounds.merge(mesh_bounds)
	if not have_bounds or bounds.size.x < 0.05 or bounds.size.y < 0.05 or bounds.size.z < 0.05:
		model.queue_free()
		push_warning("Player car GLB contains no usable visible mesh; using fallback car.")
		return false

	var target_size := Vector3(1.95, 1.42, 4.15)
	var uniform_scale := minf(target_size.x / bounds.size.x, minf(target_size.y / bounds.size.y, target_size.z / bounds.size.z))
	model.scale = Vector3.ONE * uniform_scale
	model.position = Vector3(0.0, 0.68, 0.0) - bounds.get_center() * uniform_scale
	return true

func _collect_car_meshes(node: Node, output: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		output.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_car_meshes(child, output)

func _build_body() -> void:
	body_paint = StandardMaterial3D.new()
	body_paint.albedo_color = paint_colors[paint_index]
	body_paint.metallic = 0.72
	body_paint.roughness = 0.24
	_add_box(Vector3(0, 0.62, 0), Vector3(2.0, 0.58, 4.15), Color(0.72, 0.035, 0.025), 0.28, 0.32)
	_add_box(Vector3(0, 0.86, -1.36), Vector3(1.86, 0.28, 1.25), Color(0.68, 0.025, 0.018), 0.42, 0.24)
	_add_box(Vector3(0, 0.86, 1.34), Vector3(1.86, 0.28, 1.18), Color(0.68, 0.025, 0.018), 0.42, 0.24)
	_add_box(Vector3(0, 0.35, -2.16), Vector3(1.9, 0.12, 0.24), Color(0.025, 0.03, 0.04), 0.55, 0.22)
	_add_box(Vector3(0, 0.38, 2.12), Vector3(1.92, 0.12, 0.22), Color(0.025, 0.03, 0.04), 0.55, 0.22)
	_add_box(Vector3(0, 1.05, -0.92), Vector3(1.42, 0.06, 0.08), Color(0.12, 0.18, 0.22), 0.65, 0.18)
	_add_box(Vector3(0, 1.05, 0.62), Vector3(1.42, 0.06, 0.08), Color(0.12, 0.18, 0.22), 0.65, 0.18)
	for child in get_children():
		if child is MeshInstance3D and child.mesh is BoxMesh and child.position == Vector3(0, 0.62, 0):
			child.material_override = body_paint
	_add_box(Vector3(0, 1.12, -0.24), Vector3(1.52, 0.56, 1.92), Color(0.055, 0.12, 0.17), 0.18, 0.16)
	_add_box(Vector3(0, 0.42, -2.08), Vector3(1.55, 0.14, 0.12), Color(1.0, 0.82, 0.52), 0.1, 0.25)
	_add_box(Vector3(0, 0.42, 2.08), Vector3(1.55, 0.14, 0.12), Color(0.95, 0.015, 0.01), 0.1, 0.25)

	# Visible exterior details to make the player vehicle read as a 3D sports car.
	_add_box(Vector3(0, 1.38, 0.62), Vector3(1.25, 0.08, 0.82), Color(0.025, 0.045, 0.06), 0.12, 0.18)
	_add_box(Vector3(-1.08, 0.92, -0.82), Vector3(0.22, 0.12, 0.34), Color(0.08, 0.1, 0.12), 0.35, 0.22)
	_add_box(Vector3(1.08, 0.92, -0.82), Vector3(0.22, 0.12, 0.34), Color(0.08, 0.1, 0.12), 0.35, 0.22)
	_add_box(Vector3(-0.62, 0.66, -2.12), Vector3(0.42, 0.16, 0.08), Color(0.78, 0.92, 1.0), 0.15, 0.12)
	_add_box(Vector3(0.62, 0.66, -2.12), Vector3(0.42, 0.16, 0.08), Color(0.78, 0.92, 1.0), 0.15, 0.12)
	_add_box(Vector3(0, 0.82, 2.16), Vector3(1.82, 0.10, 0.12), Color(0.055, 0.06, 0.07), 0.45, 0.3)
	_add_box(Vector3(-0.72, 0.98, 2.05), Vector3(0.08, 0.38, 0.08), Color(0.06, 0.07, 0.08), 0.4, 0.28)
	_add_box(Vector3(0.72, 0.98, 2.05), Vector3(0.08, 0.38, 0.08), Color(0.06, 0.07, 0.08), 0.4, 0.28)
	# Sport-car silhouette details: sculpted side skirts, wheel arches, mirrors and aero.
	for side in [-1.0, 1.0]:
		_add_box(Vector3(side * 0.96, 0.43, 0.0), Vector3(0.12, 0.22, 2.75), Color(0.035, 0.045, 0.055), 0.48, 0.26)
		_add_box(Vector3(side * 0.98, 0.72, -1.36), Vector3(0.12, 0.34, 0.92), Color(0.62, 0.025, 0.02), 0.42, 0.25)
		_add_box(Vector3(side * 0.98, 0.72, 1.36), Vector3(0.12, 0.34, 0.92), Color(0.62, 0.025, 0.02), 0.42, 0.25)
		_add_box(Vector3(side * 1.12, 1.12, -0.72), Vector3(0.28, 0.10, 0.24), Color(0.045, 0.055, 0.065), 0.7, 0.2)
		_add_box(Vector3(side * 1.04, 0.58, -2.0), Vector3(0.12, 0.12, 0.32), Color(0.9, 0.82, 0.62), 0.15, 0.18)
		_add_box(Vector3(side * 1.04, 0.58, 2.0), Vector3(0.12, 0.12, 0.32), Color(0.85, 0.02, 0.015), 0.15, 0.18)
	_add_box(Vector3(0, 1.42, 1.72), Vector3(1.7, 0.10, 0.18), Color(0.025, 0.03, 0.04), 0.55, 0.22)
	_add_box(Vector3(-0.68, 1.28, 1.72), Vector3(0.08, 0.26, 0.10), Color(0.025, 0.03, 0.04), 0.55, 0.22)
	_add_box(Vector3(0.68, 1.28, 1.72), Vector3(0.08, 0.26, 0.10), Color(0.025, 0.03, 0.04), 0.55, 0.22)


func _build_wheels() -> void:
	for x in [-0.98, 0.98]:
		for z in [-1.38, 1.38]:
			var ray := RayCast3D.new()
			ray.position = Vector3(x, 0.1, z)
			ray.target_position = Vector3(0, -(suspension_rest + suspension_travel + 0.35), 0)
			ray.add_exception(self)
			ray.enabled = true
			add_child(ray)
			wheels.append(ray)
			var wheel := MeshInstance3D.new()
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.37
			mesh.bottom_radius = 0.37
			mesh.height = 0.25
			wheel.mesh = mesh
			wheel.rotation.z = PI * 0.5
			wheel.position = ray.position + Vector3(0, 0.34, 0)
			var mat := StandardMaterial3D.new()
			mat.albedo_color = Color(0.018, 0.02, 0.024)
			mat.roughness = 0.9
			wheel.material_override = mat
			add_child(wheel)
			var rim := MeshInstance3D.new()
			var rim_mesh := CylinderMesh.new()
			rim_mesh.top_radius = 0.19
			rim_mesh.bottom_radius = 0.19
			rim_mesh.height = 0.27
			rim.mesh = rim_mesh
			rim.rotation.z = PI * 0.5
			var rim_mat := StandardMaterial3D.new()
			rim_mat.albedo_color = Color(0.58, 0.64, 0.7)
			rim_mat.metallic = 0.88
			rim_mat.roughness = 0.2
			rim.material_override = rim_mat
			wheel.add_child(rim)
			wheel_visuals.append(wheel)

func _build_cameras() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.position = Vector3(0, 2.0, 0)
	add_child(camera_pivot)
	chase_camera = Camera3D.new()
	chase_camera.position = Vector3(0, 4.2, 10.8)
	chase_camera.fov = 68.0
	camera_pivot.add_child(chase_camera)
	chase_camera.look_at(global_position + Vector3(0, 0.75, -1.0), Vector3.UP)
	cockpit_camera = Camera3D.new()
	cockpit_camera.position = Vector3(0, 1.42, -0.38)
	cockpit_camera.rotation_degrees = Vector3(-4, 0, 0)
	cockpit_camera.fov = 82.0
	camera_pivot.add_child(cockpit_camera)
	chase_camera.current = true
	chase_camera.make_current()

func _add_box(pos: Vector3, size: Vector3, color: Color, metallic: float, roughness: float) -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	mesh.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.metallic = metallic
	mat.roughness = roughness
	mesh.material_override = mat
	add_child(mesh)

func _build_audio() -> void:
	var engine_audio_stream := AudioStreamGenerator.new()
	engine_audio_stream.mix_rate = 22050.0
	engine_audio_stream.buffer_length = 0.25
	engine_audio = AudioStreamPlayer3D.new()
	engine_audio.name = "ProceduralEngineAudio"
	engine_audio.stream = engine_audio_stream
	engine_audio.volume_db = -9.0
	engine_audio.unit_size = 18.0
	add_child(engine_audio)
	engine_audio.play()

func _update_engine_audio() -> void:
	if not is_instance_valid(engine_audio):
		return
	var playback := engine_audio.get_stream_playback() as AudioStreamGeneratorPlayback
	if playback == null:
		return
	var available := playback.get_frames_available()
	if available <= 0:
		return
	var mix_rate := 22050.0
	var frames := mini(available, 512)
	var buffer := PackedVector2Array()
	buffer.resize(frames)
	var speed_ratio := clampf(current_speed / max_speed_kmh, 0.0, 1.0)
	var throttle_on := mobile_controls["accelerate"] or Input.get_action_strength("accelerate") > 0.1
	var frequency := 48.0 + speed_ratio * 105.0 + (18.0 if throttle_on else 0.0)
	var volume := 0.045 + speed_ratio * 0.045
	for i in range(frames):
		engine_phase += TAU * frequency / mix_rate
		if engine_phase > TAU:
			engine_phase = fmod(engine_phase, TAU)
		var sample := (sin(engine_phase) + 0.28 * sin(engine_phase * 2.0) + 0.10 * sin(engine_phase * 3.0)) * volume
		buffer[i] = Vector2(sample, sample)
	playback.push_buffer(buffer)

func _build_vfx() -> void:
	for side in [-0.78, 0.78]:
		var particles := GPUParticles3D.new()
		particles.name = "RearTyreDustVFX"
		particles.position = Vector3(side, 0.24, 1.48)
		particles.amount = 28
		particles.lifetime = 0.65
		particles.emitting = false
		var process_material := ParticleProcessMaterial.new()
		process_material.direction = Vector3(0.0, 1.0, 0.0)
		process_material.spread = 32.0
		process_material.initial_velocity_min = 0.6
		process_material.initial_velocity_max = 2.4
		process_material.gravity = Vector3(0.0, 1.2, 0.0)
		process_material.scale_min = 0.08
		process_material.scale_max = 0.22
		process_material.color = Color(0.48, 0.5, 0.52, 0.62)
		particles.process_material = process_material
		var particle_mesh := SphereMesh.new()
		particle_mesh.radius = 0.12
		particle_mesh.height = 0.24
		particles.draw_pass_1 = particle_mesh
		add_child(particles)
		skid_particles.append(particles)
