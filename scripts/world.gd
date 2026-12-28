extends Node3D

const CarScript = preload("res://scripts/car.gd")
const HUDScript = preload("res://scripts/mobile_hud.gd")
const CityDetailPack = preload("res://scripts/city_detail_pack.gd")

var traffic: Array[Node3D] = []
var traffic_routes: Array[PackedVector3Array] = []
var race_started := false
var race_checkpoint_index := 0
var race_elapsed := 0.0
var race_points: Array[Vector3] = [Vector3(0, 1, -165), Vector3(0, 1, -65), Vector3(0, 1, 75), Vector3(0, 1, 165)]
var hud_ref: CanvasLayer

func _ready() -> void:
	_setup_input()
	_build_environment()
	_build_fallback_camera()
	_build_world()
	_spawn_player()
	_spawn_traffic()
	hud_ref = HUDScript.new()
	add_child(hud_ref)

func _setup_input() -> void:
	for action in ["accelerate", "brake", "steer_left", "steer_right", "handbrake", "reverse"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action, 0.2)

func _process(delta: float) -> void:
	if race_started:
		race_elapsed += delta
		var player := get_node_or_null("PlayerCar")
		if player and player.global_position.distance_to(race_points[race_checkpoint_index]) < 11.0:
			race_checkpoint_index += 1
			if race_checkpoint_index >= race_points.size():
				race_started = false
				if is_instance_valid(hud_ref): hud_ref.set_race_status("FINISH  %.2f s" % race_elapsed)
			else:
				if is_instance_valid(hud_ref): hud_ref.set_race_status("CHECKPOINT %d/%d  %.1f s" % [race_checkpoint_index, race_points.size(), race_elapsed])
	for i in range(traffic.size()):
		var car := traffic[i]
		var route := traffic_routes[i]
		if route.size() < 2:
			continue
		var target := route[1]
		var direction := target - car.global_position
		if direction.length() < 2.5:
			var first := route[0]
			route.remove_at(0)
			route.append(first)
			traffic_routes[i] = route
			target = route[1]
			direction = target - car.global_position
		car.global_position += direction.normalized() * delta * (7.0 + float(i % 4) * 1.5)
		if direction.length() > 0.1:
			car.look_at(car.global_position + direction, Vector3.UP)

func start_race() -> void:
	race_started = true
	race_checkpoint_index = 0
	race_elapsed = 0.0
	if is_instance_valid(hud_ref): hud_ref.set_race_status("CHECKPOINT 1/%d" % race_points.size())

func _spawn_player() -> void:
	var car := RigidBody3D.new()
	car.name = "PlayerCar"
	car.set_script(CarScript)
	car.position = Vector3(0, 0.15, 12)
	add_child(car)

func _build_environment() -> void:
	var world_env := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.08, 0.22, 0.42)
	sky_mat.sky_horizon_color = Color(0.72, 0.82, 0.92)
	sky_mat.ground_bottom_color = Color(0.08, 0.1, 0.12)
	sky_mat.ground_horizon_color = Color(0.42, 0.48, 0.52)
	env.sky.sky_material = sky_mat
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.65, 0.73, 0.86)
	env.ambient_light_energy = 0.8
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 1.1
	env.glow_enabled = true
	world_env.environment = env
	add_child(world_env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)


func _build_fallback_camera() -> void:
	# Keep a valid active camera available even if the vehicle camera fails to initialize.
	var fallback_camera := Camera3D.new()
	fallback_camera.name = "WorldFallbackCamera"
	fallback_camera.position = Vector3(0, 11, 24)
	fallback_camera.fov = 72.0
	add_child(fallback_camera)
	fallback_camera.look_at(Vector3(0, 1, -18), Vector3.UP)
	fallback_camera.current = false

func _build_world() -> void:
	_box("Terrain", Vector3(0, -0.45, 0), Vector3(440, 0.7, 440), Color(0.16, 0.27, 0.19), true)
	_box("Main boulevard", Vector3(0, 0, 0), Vector3(18, 0.14, 420), Color(0.045, 0.052, 0.062), true)
	_box("North avenue", Vector3(0, 0.02, -65), Vector3(420, 0.15, 16), Color(0.045, 0.052, 0.062), true)
	_box("South avenue", Vector3(0, 0.02, 75), Vector3(420, 0.15, 16), Color(0.045, 0.052, 0.062), true)
	for z in range(-200, 201, 12):
		_box("Lane dash", Vector3(0, 0.09, z), Vector3(0.2, 0.025, 5), Color(0.95, 0.88, 0.62), false)
	for x in range(-190, 191, 12):
		_box("Cross lane dash", Vector3(x, 0.1, -65), Vector3(5, 0.025, 0.18), Color(0.95, 0.88, 0.62), false)
		_box("Cross lane dash", Vector3(x, 0.1, 75), Vector3(5, 0.025, 0.18), Color(0.95, 0.88, 0.62), false)
	_build_asset_roads()
	_build_districts()
	_build_landmarks()
	var city_details := CityDetailPack.new()
	city_details.name = "CityDetailPack"
	add_child(city_details)

func _build_districts() -> void:
	var palette := [Color(0.29, 0.36, 0.43), Color(0.48, 0.42, 0.34), Color(0.24, 0.34, 0.39), Color(0.38, 0.39, 0.42)]
	var building_ids := ["a", "b", "c", "d", "e", "f", "g", "h", "i", "j", "k", "l", "m", "n", "o", "p", "q", "r", "s", "t", "u"]
	for side in [-1, 1]:
		for i in range(15):
			var z := -190.0 + float(i) * 26.0
			var x := float(side) * (24.0 + float(i % 3) * 8.0)
			var h := 10.0 + float((i * 13 + side * 7) % 8) * 3.8
			var w := 10.0 + float(i % 3) * 3.5
			var color: Color = palette[i % palette.size()]
			var model_id: String = building_ids[(i + (0 if side < 0 else 6)) % building_ids.size()]
			var building := _instantiate_asset("res://assets/city/building-type-" + model_id + ".glb")
			if building:
				building.position = Vector3(x, 0.0, z)
				var building_scale := 1.35 + float(i % 3) * 0.12
				building.scale = Vector3.ONE * building_scale
				building.rotation.y = PI if side > 0 else 0.0
				add_child(building)
			else:
				_box("Building fallback", Vector3(x, h * 0.5, z), Vector3(w, h, 13), color, true)
				_box("Building roof trim", Vector3(x, h + 0.18, z), Vector3(w + 0.5, 0.36, 13.5), color.lightened(0.16), false)
			_box("Sidewalk", Vector3(x, 0.12, z + 10.5), Vector3(w + 5, 0.22, 3), Color(0.39, 0.41, 0.39), true)

func _build_asset_roads() -> void:
	var straight_path := "res://assets/roads/road-straight.glb"
	if ResourceLoader.exists(straight_path):
		for z in range(-198, 199, 18):
			var segment := _instantiate_asset(straight_path)
			if segment:
				segment.position = Vector3(0, 0.09, float(z))
				segment.scale = Vector3(1.8, 1.0, 1.8)
				add_child(segment)
	var crossing_path := "res://assets/roads/road-crossroad.glb"
	if ResourceLoader.exists(crossing_path):
		for z in [-65.0, 75.0]:
			var crossing := _instantiate_asset(crossing_path)
			if crossing:
				crossing.position = Vector3(0, 0.10, z)
				crossing.scale = Vector3(1.8, 1.0, 1.8)
				add_child(crossing)
	var lamp_path := "res://assets/roads/light-curved.glb"
	if ResourceLoader.exists(lamp_path):
		for z in range(-180, 181, 60):
			for side in [-1.0, 1.0]:
				var lamp := _instantiate_asset(lamp_path)
				if lamp:
					lamp.position = Vector3(side * 11.0, 0.0, float(z))
					lamp.rotation.y = PI if side > 0.0 else 0.0
					lamp.scale = Vector3.ONE * 1.5
					add_child(lamp)

func _instantiate_asset(path: String) -> Node3D:
	if not ResourceLoader.exists(path):
		return null
	var packed := load(path) as PackedScene
	if packed == null:
		return null
	return packed.instantiate() as Node3D

func _fit_traffic_model(model: Node3D) -> bool:
	# Mint models arrive in metres, but their origins and scales differ.
	# Fit the complete visible mesh into a consistent 4.15 m traffic-car envelope.
	var mesh_nodes: Array[MeshInstance3D] = []
	_collect_mesh_instances(model, mesh_nodes)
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
		return false
	var target_size := Vector3(1.95, 1.38, 4.15)
	var fit_scale := minf(target_size.x / bounds.size.x, minf(target_size.y / bounds.size.y, target_size.z / bounds.size.z))
	model.scale = Vector3.ONE * fit_scale
	model.position = Vector3(0.0, 0.69, 0.0) - bounds.get_center() * fit_scale
	return true

func _collect_mesh_instances(node: Node, output: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D:
		output.append(node as MeshInstance3D)
	for child in node.get_children():
		_collect_mesh_instances(child, output)

func _build_landmarks() -> void:
	_box("Horizon tower", Vector3(-62, 34, -105), Vector3(18, 68, 18), Color(0.12, 0.2, 0.27), true)
	_box("Tower crown", Vector3(-62, 69, -105), Vector3(22, 2, 22), Color(0.35, 0.68, 0.82), true)
	_box("Park lawn", Vector3(88, 0.02, 0), Vector3(68, 0.12, 120), Color(0.12, 0.34, 0.17), true)
	for i in range(18):
		var x := 62.0 + float(i % 6) * 10.0
		var z := -50.0 + float(i / 6) * 42.0
		_tree(Vector3(x, 0, z))

func _tree(pos: Vector3) -> void:
	var tree := _instantiate_asset("res://assets/city/tree-large.glb")
	if tree:
		tree.position = pos
		tree.scale = Vector3.ONE * 1.5
		add_child(tree)
		return
	_box("Tree trunk", pos + Vector3(0, 1.5, 0), Vector3(0.7, 3, 0.7), Color(0.24, 0.13, 0.07), true)
	var crown := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 2.0
	sphere.height = 4.0
	crown.mesh = sphere
	crown.position = pos + Vector3(0, 4.0, 0)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.08, 0.28, 0.12)
	mat.roughness = 0.95
	crown.material_override = mat
	add_child(crown)

func _spawn_traffic() -> void:
	var traffic_models := ["mint-red-sports-car", "broadside", "longnote", "quickstep", "skipjack", "windshift"]
	for i in range(8):
		var traffic_car := Node3D.new()
		traffic_car.name = "TrafficCar_%02d" % i
		var model_id: String = traffic_models[i % traffic_models.size()]
		var model := _instantiate_asset("res://assets/cars/" + model_id + ".glb")
		if model:
			model.rotation.y = PI
			traffic_car.add_child(model)
			if not _fit_traffic_model(model):
				model.queue_free()
				model = null
		if model == null:
			var body := MeshInstance3D.new()
			var mesh := BoxMesh.new()
			mesh.size = Vector3(1.8, 0.85, 3.6)
			body.mesh = mesh
			body.position.y = 0.69
			var mat := StandardMaterial3D.new()
			mat.albedo_color = [Color(0.08, 0.28, 0.62), Color(0.72, 0.72, 0.68), Color(0.72, 0.12, 0.04), Color(0.08, 0.08, 0.09)][i % 4]
			mat.metallic = 0.55
			mat.roughness = 0.28
			body.material_override = mat
			traffic_car.add_child(body)
		add_child(traffic_car)
		traffic_car.position = Vector3(-5 if i % 2 == 0 else 5, 0.0, -175 + i * 42)
		traffic.append(traffic_car)
		traffic_routes.append(PackedVector3Array([Vector3(traffic_car.position.x, 0.0, -205), Vector3(traffic_car.position.x, 0.0, 205)]))

func _box(label: String, pos: Vector3, size: Vector3, color: Color, solid: bool) -> void:
	var parent: Node3D
	if solid:
		var body := StaticBody3D.new()
		body.name = label
		parent = body
	else:
		parent = Node3D.new()
	parent.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.78
	mesh.material_override = mat
	parent.add_child(mesh)
	if solid:
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		parent.add_child(collision)
	add_child(parent)
