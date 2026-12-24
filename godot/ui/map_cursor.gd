extends Control

# Keyboard and gamepad aim at the same projected map as a pointer.
# Moving the cursor or cycling towns is free. Only activation issues an order.
const Map = preload("res://ui/travel_map.gd")
var chart: Map
var aim := Vector2.ZERO
var town := 0
var device := 0
var using_pad := false

func _ready() -> void:
	chart = get_parent()
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	hide()
	chart.focus_exited.connect(hide)
	chart.resized.connect(func():
		if visible:
			point_to(aim)
	)

func point_to(at: Vector2) -> void:
	aim = at.clamp(Vector2.ONE * 3, (chart.size - Vector2.ONE * 3).max(Vector2.ONE * 3))
	chart.highlight(chart.target_at(aim))
	show()
	queue_redraw()

func find_company() -> void:
	chart.locate()
	point_to(chart.screen(chart.trip.position()))

func cycle(direction: int) -> void:
	town = posmod(town + direction, chart.region.towns.size())
	var site: Vector2 = chart.region.towns[town].pos
	chart.follow = false
	if not Rect2(Vector2.ZERO, chart.size).grow(-40).has_point(chart.screen(site)):
		chart.center = chart.pitch.project(chart.landscape, site)
		chart._clamp_camera()
	point_to(chart.screen(site))

func command(event: InputEvent) -> bool:
	if event is InputEventJoypadMotion:
		device = event.device
		using_pad = true
		return true
	if not event is InputEventKey and not event is InputEventJoypadButton:
		return false
	using_pad = event is InputEventJoypadButton
	if using_pad:
		device = event.device
	if not event.is_pressed() or event.is_echo():
		return true
	if not visible:
		point_to(chart.size / 2)
	var key: int = event.keycode if event is InputEventKey else KEY_NONE
	var button: int = event.button_index if using_pad else JOY_BUTTON_INVALID
	if key in [KEY_ENTER, KEY_KP_ENTER] or button == JOY_BUTTON_A:
		chart._tap(aim)
	elif key == KEY_Q or button == JOY_BUTTON_LEFT_SHOULDER:
		cycle(-1)
	elif key == KEY_E or button == JOY_BUTTON_RIGHT_SHOULDER:
		cycle(1)
	elif key in [KEY_EQUAL, KEY_PLUS, KEY_KP_ADD, KEY_MINUS, KEY_KP_SUBTRACT]:
		chart.magnify(0.8 if key in [KEY_MINUS, KEY_KP_SUBTRACT] else 1.25, aim)
		point_to(aim)
	elif key == KEY_HOME:
		chart.fit()
		point_to(chart.size / 2)
	elif key == KEY_F or button == JOY_BUTTON_LEFT_STICK:
		find_company()
	else:
		for pair in [[KEY_LEFT, JOY_BUTTON_DPAD_LEFT, Vector2.LEFT], [KEY_RIGHT, JOY_BUTTON_DPAD_RIGHT, Vector2.RIGHT],
				[KEY_UP, JOY_BUTTON_DPAD_UP, Vector2.UP], [KEY_DOWN, JOY_BUTTON_DPAD_DOWN, Vector2.DOWN]]:
			if key == pair[0] or button == pair[1]:
				_move(pair[2] * 6.0)
				break
	return true

func _move(delta: Vector2) -> void:
	var destination := aim + delta
	point_to(destination)
	if aim != destination:
		_pan(destination - aim)

func _pan(delta: Vector2) -> void:
	chart.follow = false
	chart.center += delta / chart.scale_per_tile()
	chart._clamp_camera()
	point_to(aim)

func _stick(x: JoyAxis, y: JoyAxis) -> Vector2:
	var v := Vector2(Input.get_joy_axis(device, x), Input.get_joy_axis(device, y))
	return v.limit_length() if v.length() > 0.22 else Vector2.ZERO

func _process(delta: float) -> void:
	if not chart.trip or not chart.has_focus() or not chart.is_visible_in_tree():
		return
	var motion := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down", 0.22)
	var pan := Vector2(int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W)))
	var zoom := 0.0
	if using_pad:
		if motion == Vector2.ZERO:
			motion = _stick(JOY_AXIS_LEFT_X, JOY_AXIS_LEFT_Y)
		pan += _stick(JOY_AXIS_RIGHT_X, JOY_AXIS_RIGHT_Y)
		zoom = Input.get_joy_axis(device, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(device, JOY_AXIS_TRIGGER_LEFT)
	if motion == Vector2.ZERO and pan == Vector2.ZERO and absf(zoom) < 0.1:
		return
	if not visible:
		point_to(chart.size / 2)
	if motion != Vector2.ZERO:
		_move(motion * delta * 410.0)
	if pan != Vector2.ZERO:
		_pan(pan.limit_length() * delta * 550.0)
	if absf(zoom) >= 0.1:
		chart.magnify(exp(zoom * delta * 1.6), aim)
		point_to(aim)

func _draw() -> void:
	if not chart.trip:
		return
	for i in 4:
		var ray := Vector2.RIGHT.rotated(i * PI / 2.0)
		draw_line(aim + ray * 6, aim + ray * 17, Map.DARK, 6)
		draw_line(aim + ray * 6, aim + ray * 17, Map.GOLD, 3)
	draw_circle(aim, 2, Map.CREAM)
