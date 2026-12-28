extends CanvasLayer

var player: Node3D
var speed_label: Label
var gear_label: Label
var minimap: Control

func _ready() -> void:
	player = get_parent().get_node_or_null("PlayerCar")
	_build_hud()

func _process(_delta: float) -> void:
	if is_instance_valid(player) and player.has_method("get_speed_kmh"):
		speed_label.text = "%03d" % player.get_speed_kmh()
		gear_label.text = "R" if player.get_speed_kmh() < 1 and Input.is_action_pressed("brake") else "D"

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)
	speed_label = Label.new()
	speed_label.text = "000"
	speed_label.position = Vector2(0, 24)
	speed_label.size = Vector2(150, 52)
	speed_label.anchor_left = 1.0
	speed_label.anchor_right = 1.0
	speed_label.offset_left = -178
	speed_label.offset_right = -24
	speed_label.add_theme_font_size_override("font_size", 38)
	speed_label.add_theme_color_override("font_color", Color(0.88, 0.96, 1.0))
	speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	root.add_child(speed_label)
	gear_label = Label.new()
	gear_label.text = "D"
	gear_label.position = Vector2(0, 68)
	gear_label.size = Vector2(130, 28)
	gear_label.anchor_left = 1.0
	gear_label.anchor_right = 1.0
	gear_label.offset_left = -154
	gear_label.offset_right = -24
	gear_label.add_theme_font_size_override("font_size", 16)
	gear_label.add_theme_color_override("font_color", Color(0.36, 0.83, 1.0))
	gear_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	root.add_child(gear_label)
	_add_hold_button(root, "◀", Vector2(0.035, 0.79), Vector2(0.15, 0.96), "steer_left", Color(0.08, 0.22, 0.32, 0.88))
	_add_hold_button(root, "▶", Vector2(0.16, 0.79), Vector2(0.275, 0.96), "steer_right", Color(0.08, 0.22, 0.32, 0.88))
	_add_hold_button(root, "BRAKE", Vector2(0.69, 0.82), Vector2(0.82, 0.96), "brake", Color(0.42, 0.12, 0.1, 0.9))
	_add_hold_button(root, "GO", Vector2(0.835, 0.77), Vector2(0.97, 0.96), "accelerate", Color(0.08, 0.38, 0.24, 0.92))
	_add_hold_button(root, "HANDBRAKE", Vector2(0.52, 0.86), Vector2(0.675, 0.96), "handbrake", Color(0.26, 0.2, 0.08, 0.9))
	_add_action_button(root, "CAM", Vector2(0.83, 0.08), Vector2(0.97, 0.17), _switch_camera)
	_add_action_button(root, "RESET", Vector2(0.035, 0.08), Vector2(0.15, 0.17), _reset_car)

func _add_hold_button(parent: Control, title: String, a: Vector2, b: Vector2, action: String, tint: Color) -> void:
	var button := Button.new()
	button.text = title
	button.anchor_left = a.x
	button.anchor_top = a.y
	button.anchor_right = b.x
	button.anchor_bottom = b.y
	button.offset_left = 2
	button.offset_top = 2
	button.offset_right = -2
	button.offset_bottom = -2
	button.add_theme_font_size_override("font_size", 17 if title.length() < 5 else 12)
	button.add_theme_color_override("font_color", Color.WHITE)
	var style := StyleBoxFlat.new()
	style.bg_color = tint
	style.border_color = Color(0.32, 0.76, 1.0, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(18)
	button.add_theme_stylebox_override("normal", style)
	var pressed := style.duplicate()
	pressed.bg_color = tint.lightened(0.22)
	button.add_theme_stylebox_override("pressed", pressed)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	parent.add_child(button)

func _switch_camera() -> void:
	if is_instance_valid(player):
		player.toggle_camera()

func _reset_car() -> void:
	if is_instance_valid(player):
		player.global_position = Vector3(0, 0.8, 12)
		player.linear_velocity = Vector3.ZERO
		player.angular_velocity = Vector3.ZERO

func _add_action_button(parent: Control, title: String, a: Vector2, b: Vector2, callback: Callable) -> void:
	var button := Button.new()
	button.text = title
	button.anchor_left = a.x
	button.anchor_top = a.y
	button.anchor_right = b.x
	button.anchor_bottom = b.y
	button.offset_left = 2
	button.offset_top = 2
	button.offset_right = -2
	button.offset_bottom = -2
	button.add_theme_font_size_override("font_size", 13)
	button.pressed.connect(callback)
	parent.add_child(button)
