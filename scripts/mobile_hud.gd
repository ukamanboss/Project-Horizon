extends Control

var buttons := {}

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_add_button("LEFT", Vector2(28,-112), Vector2(76,76), "steer_left")
	_add_button("RIGHT", Vector2(116,-112), Vector2(76,76), "steer_right")
	_add_button("BRAKE", Vector2(-196,-112), Vector2(78,76), "brake")
	_add_button("GO", Vector2(-104,-112), Vector2(88,88), "accelerate")

func _add_button(label: String, offset: Vector2, size: Vector2, action: String) -> void:
	var b = Button.new()
	b.text = label
	b.size = size
	b.position = Vector2(0, get_viewport_rect().size.y) + offset
	b.add_theme_font_size_override("font_size", 17)
	b.add_theme_color_override("font_color", Color.WHITE)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.035,0.055,0.085,0.78)
	style.border_color = Color(0.35,0.78,1.0,0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(22)
	b.add_theme_stylebox_override("normal", style)
	b.add_theme_stylebox_override("pressed", style)
	b.button_down.connect(func(): Input.action_press(action))
	b.button_up.connect(func(): Input.action_release(action))
	add_child(b)
