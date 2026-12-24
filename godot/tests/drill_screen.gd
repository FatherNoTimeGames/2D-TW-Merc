extends SceneTree

const Scene = preload("res://battle.tscn")
const Sandbox = preload("res://battle/sandbox.gd")
const SIZES := [Vector2i(1280, 800), Vector2i(1920, 1080), Vector2i(2560, 1080),
	Vector2i(1600, 1200), Vector2i(3840, 2160), Vector2i(800, 1280)]
var page: Sandbox
var failures := 0

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, what: String) -> void:
	if not ok:
		push_error(what)
		failures += 1

func frames() -> void:
	for i in 4:
		await process_frame

func point(x: float, y: float) -> Vector2:
	return page.field.global_position + page.field.green.screen(Vector2(x, y))

func click(start: Vector2, end := Vector2.INF) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.position = start if down or end == Vector2.INF else end
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = down
		root.push_input(event, true)

func finger(start: Vector2, end := Vector2.INF) -> void:
	var screen := root.get_stretch_transform()
	for down in [true, false]:
		var e := InputEventScreenTouch.new()
		e.position = screen * (start if down or end == Vector2.INF else end)
		e.pressed = down
		Input.parse_input_event(e)
		Input.flush_buffered_events()
		await process_frame
		if down and end != Vector2.INF:
			var drag := InputEventScreenDrag.new()
			drag.position = screen * end
			Input.parse_input_event(drag)
			Input.flush_buffered_events()
			await process_frame
			check(page.field.preview != null, "Touch drag shows preview")
	await frames()

func pad(button: JoyButton, down: bool) -> void:
	var event := InputEventJoypadButton.new()
	event.button_index = button
	event.pressed = down
	root.push_input(event, true)

func key(code: Key) -> void:
	for down in [true, false]:
		var event := InputEventKey.new()
		event.keycode = code
		event.pressed = down
		root.push_input(event, true)

func run() -> void:
	page = Scene.instantiate()
	root.add_child(page)
	page.set_process(false)
	var d := page.drill
	var field := page.field
	for res in SIZES:
		root.size = res
		await frames()
		for c in [page.play, page.reset, page.halt, page.cards[0], page.cards[1], page.detail, field]:
			check(page.get_global_rect().encloses(c.get_global_rect()), "Control fits %s" % res)
		for corner in [point(0, 0), point(1080, 800)]:
			check(field.get_global_rect().has_point(corner), "Field fits %s" % res)
		click(page.cards[0].get_global_rect().get_center())
		click(point(295, 232), point(295, 568))
		check(d.units[0].shape.files == 24 and d.units[0].shape.facing.x > 0.99, "Mouse drag %s" % res)
		click(page.play.get_global_rect().get_center())
		click(page.cards[1].get_global_rect().get_center())
		click(point(295, 400))
		check(not d.paused and d.pending.has(1) and d.pending[1][1], "Attack click %s" % res)
		click(page.reset.get_global_rect().get_center())
		check(d.paused and d.deploying and d.pending.is_empty(), "Reset %s" % res)
	root.size = SIZES[0]
	await frames()
	await finger(page.cards[0].get_global_rect().get_center())
	await finger(point(300, 316), point(300, 484))
	check(d.units[0].shape.files == 12 and field.selected == 0, "Touch formation")
	await finger(page.play.get_global_rect().get_center())
	check(not d.deploying and not d.paused, "Touch start")
	await finger(page.cards[1].get_global_rect().get_center())
	await finger(point(300, 400))
	d.advance(page.Drill.STEP)
	check(d.units[1].attack, "Touch attack once")
	await finger(page.play.get_global_rect().get_center())
	await finger(page.speeds[2].get_global_rect().get_center())
	await finger(point(85, 400))
	check(d.paused and d.rate == 2 and d.pending.has(1) and not d.pending[1][1], "Paused touch redirect")
	key(KEY_R)
	key(KEY_Q)
	key(KEY_SPACE)
	key(KEY_1)
	key(KEY_RIGHT)
	key(KEY_ENTER)
	check(not d.paused and d.rate == 0 and field.selected == 0, "Keyboard")
	pad(JOY_BUTTON_START, true)
	pad(JOY_BUTTON_RIGHT_SHOULDER, true)
	pad(JOY_BUTTON_A, true)
	pad(JOY_BUTTON_DPAD_UP, true)
	page._process(0.2)
	pad(JOY_BUTTON_DPAD_UP, false)
	check(field.preview != null, "Controller preview")
	pad(JOY_BUTTON_A, false)
	check(d.units[1].shape.facing.x < -0.99 and d.units[1].shape.center.y < 380, "Controller drag")
	var start := field.aim
	var stick := InputEventJoypadMotion.new()
	stick.axis = JOY_AXIS_LEFT_X
	stick.axis_value = 0.65
	root.push_input(stick, true)
	page._process(0.1)
	stick.axis_value = 0
	root.push_input(stick, true)
	check(field.aim.x > start.x + 20, "Analog cursor")
	pad(JOY_BUTTON_X, true)
	pad(JOY_BUTTON_Y, true)
	pad(JOY_BUTTON_LEFT_SHOULDER, true)
	pad(JOY_BUTTON_DPAD_RIGHT, true)
	page._process(0.24)
	pad(JOY_BUTTON_DPAD_RIGHT, false)
	pad(JOY_BUTTON_A, true)
	pad(JOY_BUTTON_A, false)
	check(d.rate == 2 and not d.paused and d.pending.has(0), "Controller move")
	pad(JOY_BUTTON_B, true)
	d.advance(0.1)
	check(d.units[0].goal.center == d.setup[0].center, "Controller halt")
	if failures == 0:
		print("P4A screen passed across six layouts with simulated mouse, keyboard, touch and pad.")
	quit(int(failures > 0))
