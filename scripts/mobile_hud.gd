extends Control

var speed_label: Label
var player: Node3D

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	player = get_parent().get_node_or_null("PlayerCar")
	_add_button("LEFT", Vector2(0.035, 1.0), Vector2(0.13, 1.0), "steer_left")
	_add_button("RIGHT", Vector2(0.145, 1.0), Vector2(0.24, 1.0), "steer_right")
	_add_button("BRAKE", Vector2(0.72, 1.0), Vector2(0.83, 1.0), "brake")
	_add_button("GO", Vector2(0.85, 1.0), Vector2(0.97, 1.0), "accelerate")
	_build_speed_display()

func _process(_delta: float) -> void:
	if is_instance_valid(player) and speed_label and player.has_method("get_speed_kmh"):
		speed_label.text = "%03d KM/H" % player.get_speed_kmh()

func _add_button(label: String, anchor_start: Vector2, anchor_end: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = label
	button.anchor_left = anchor_start.x
	button.anchor_right = anchor_end.x
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	button.offset_left = 0.0
	button.offset_right = 0.0
	button.offset_top = -104.0
	button.offset_bottom = -20.0
	button.add_theme_font_size_override("font_size", 16)
	button.add_theme_color_override("font_color", Color.WHITE)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.025,0.045,0.075,0.82)
	style.border_color = Color(0.25,0.72,1.0,0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(20)
	button.add_theme_stylebox_override("normal", style)
	button.add_theme_stylebox_override("pressed", style)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	add_child(button)

func _build_speed_display() -> void:
	speed_label = Label.new()
	speed_label.anchor_left = 1.0
	speed_label.anchor_right = 1.0
	speed_label.offset_left = -190.0
	speed_label.offset_right = -22.0
	speed_label.offset_top = 22.0
	speed_label.offset_bottom = 62.0
	speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	speed_label.add_theme_font_size_override("font_size", 25)
	speed_label.add_theme_color_override("font_color", Color(0.85,0.95,1.0))
	add_child(speed_label)
