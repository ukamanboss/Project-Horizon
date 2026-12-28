extends CanvasLayer

var player: Node3D
var speed_label: Label
var gear_label: Label
var race_label: Label
var minimap: MiniMap
var touch_actions: Dictionary = {}

class MiniMap extends Control:
	var player_ref: Node3D
	func _draw() -> void:
		var center := size * 0.5
		draw_circle(center, minf(size.x, size.y) * 0.48, Color(0.015, 0.035, 0.055, 0.82))
		draw_line(center + Vector2(-size.x * 0.42, 0), center + Vector2(size.x * 0.42, 0), Color(0.48, 0.56, 0.62), 5.0)
		draw_line(center + Vector2(0, -size.y * 0.42), center + Vector2(0, size.y * 0.42), Color(0.48, 0.56, 0.62), 5.0)
		draw_line(center + Vector2(-size.x * 0.42, -size.y * 0.30), center + Vector2(size.x * 0.42, -size.y * 0.30), Color(0.3, 0.38, 0.42), 2.0)
		draw_line(center + Vector2(-size.x * 0.42, size.y * 0.30), center + Vector2(size.x * 0.42, size.y * 0.30), Color(0.3, 0.38, 0.42), 2.0)
		if is_instance_valid(player_ref):
			var p := Vector2(player_ref.global_position.x / 420.0, player_ref.global_position.z / 420.0)
			draw_circle(center + Vector2(p.x * size.x, p.y * size.y), 5.5, Color(0.2, 0.9, 1.0))
		draw_arc(center, minf(size.x, size.y) * 0.48, 0, TAU, 48, Color(0.35, 0.72, 0.92, 0.9), 2.0)

func _ready() -> void:
	player = get_parent().get_node_or_null("PlayerCar")
	_build_hud()

func _process(_delta: float) -> void:
	if is_instance_valid(minimap):
		minimap.queue_redraw()
	if is_instance_valid(player) and player.has_method("get_speed_kmh"):
		speed_label.text = "%03d" % player.get_speed_kmh()
		gear_label.text = player.get_gear_display() if player.has_method("get_gear_display") else "D"

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			touch_actions[event.index] = _touch_action_at(event.position)
		else:
			touch_actions.erase(event.index)
		_apply_touch_actions()
	elif event is InputEventScreenDrag and touch_actions.has(event.index):
		touch_actions[event.index] = _touch_action_at(event.position)
		_apply_touch_actions()

func _touch_action_at(position: Vector2) -> String:
	var viewport_size := get_viewport().get_visible_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return ""
	var p := position / viewport_size
	if p.y >= 0.79 and p.x >= 0.035 and p.x <= 0.15: return "steer_left"
	if p.y >= 0.79 and p.x >= 0.16 and p.x <= 0.275: return "steer_right"
	if p.y >= 0.82 and p.x >= 0.69 and p.x <= 0.82: return "brake"
	if p.y >= 0.77 and p.x >= 0.835 and p.x <= 0.97: return "accelerate"
	if p.y >= 0.86 and p.x >= 0.52 and p.x <= 0.675: return "handbrake"
	if p.y >= 0.63 and p.y <= 0.77 and p.x >= 0.69 and p.x <= 0.82: return "reverse"
	return ""

func _apply_touch_actions() -> void:
	for action in ["steer_left", "steer_right", "brake", "accelerate", "handbrake", "reverse"]:
		var active := false
		for finger_action in touch_actions.values():
			if finger_action == action:
				active = true
				break
		_set_mobile_control(action, active)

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
	speed_label.add_theme_font_size_override("font_size", 46)
	speed_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	speed_label.add_theme_constant_override("shadow_offset_x", 2)
	speed_label.add_theme_constant_override("shadow_offset_y", 2)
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
	_add_hold_button(root, "REVERSE", Vector2(0.69, 0.63), Vector2(0.82, 0.77), "reverse", Color(0.32, 0.18, 0.08, 0.92))
	_add_hold_button(root, "GO", Vector2(0.835, 0.77), Vector2(0.97, 0.96), "accelerate", Color(0.08, 0.38, 0.24, 0.92))
	_add_hold_button(root, "HANDBRAKE", Vector2(0.52, 0.86), Vector2(0.675, 0.96), "handbrake", Color(0.26, 0.2, 0.08, 0.9))
	minimap = MiniMap.new()
	minimap.anchor_left = 1.0
	minimap.anchor_right = 1.0
	minimap.anchor_top = 0.20
	minimap.anchor_bottom = 0.20
	minimap.offset_left = -126
	minimap.offset_right = -18
	minimap.offset_top = 0
	minimap.offset_bottom = 108
	minimap.player_ref = player
	root.add_child(minimap)
	race_label = Label.new()
	race_label.text = "HORIZON  /  FREE DRIVE"
	race_label.anchor_left = 0.5
	race_label.anchor_right = 0.5
	race_label.offset_left = -90
	race_label.offset_right = 90
	race_label.offset_top = 20
	race_label.offset_bottom = 48
	race_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	race_label.add_theme_font_size_override("font_size", 16)
	race_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
	race_label.add_theme_constant_override("shadow_offset_x", 1)
	race_label.add_theme_constant_override("shadow_offset_y", 2)
	race_label.add_theme_color_override("font_color", Color(0.8, 0.94, 1.0))
	root.add_child(race_label)
	_add_action_button(root, "RACE", Vector2(0.36, 0.88), Vector2(0.49, 0.97), _start_race)
	_add_action_button(root, "GARAGE", Vector2(0.36, 0.08), Vector2(0.49, 0.17), _cycle_paint)
	_add_action_button(root, "CAM", Vector2(0.83, 0.08), Vector2(0.97, 0.17), _switch_camera)
	_add_action_button(root, "RESET", Vector2(0.035, 0.08), Vector2(0.15, 0.17), _reset_car)

func _add_hold_button(parent: Control, title: String, a: Vector2, b: Vector2, action: String, tint: Color) -> void:
	var button := Button.new()
	button.text = title
	button.focus_mode = Control.FOCUS_NONE
	button.mouse_filter = Control.MOUSE_FILTER_STOP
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
	style.border_color = Color(0.42, 0.82, 1.0, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(22)
	style.shadow_color = Color(0, 0, 0, 0.35)
	style.shadow_size = 7
	button.add_theme_stylebox_override("normal", style)
	var pressed := style.duplicate()
	pressed.bg_color = tint.lightened(0.22)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_stylebox_override("hover", pressed)
	parent.add_child(button)

func _set_mobile_control(action: String, pressed: bool) -> void:
	if is_instance_valid(player) and player.has_method("set_mobile_control"):
		player.set_mobile_control(action, pressed)

func _start_race() -> void:
	var world := get_parent()
	if world.has_method("start_race"):
		world.start_race()

func _cycle_paint() -> void:
	if is_instance_valid(player) and player.has_method("cycle_paint"):
		player.cycle_paint()

func set_race_status(value: String) -> void:
	if is_instance_valid(race_label):
		race_label.text = value
	if is_instance_valid(minimap):
		minimap.queue_redraw()

func _switch_camera() -> void:
	if is_instance_valid(player):
		player.toggle_camera()

func _reset_car() -> void:
	if is_instance_valid(player):
		player.global_position = Vector3(0, 0.15, 12)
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
	button.focus_mode = Control.FOCUS_NONE
	var action_style := StyleBoxFlat.new()
	action_style.bg_color = Color(0.025, 0.075, 0.11, 0.82)
	action_style.border_color = Color(0.25, 0.72, 0.9, 0.9)
	action_style.set_border_width_all(1)
	action_style.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", action_style)
	button.add_theme_stylebox_override("hover", action_style)
	button.add_theme_stylebox_override("pressed", action_style)
	button.add_theme_color_override("font_color", Color(0.9, 0.97, 1.0))
	button.pressed.connect(callback)
	parent.add_child(button)
