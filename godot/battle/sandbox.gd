extends Control

const Ui = preload("res://ui/theme.gd")
const Drill = preload("res://battle/drill.gd")
const Field = preload("res://battle/field.gd")
const Rules = Drill.Rules
const Formation = Drill.Formation
const SPEEDS := ["¼×", "1×", "2×"]
const DRAG := 10
@export var rules := Rules.new()
@export_group("Miniatures")
@export var infantry: Texture2D
@export var cavalry: Texture2D

var drill: Drill
var field := Field.new()
var play: Button
var reset: Button
var halt: Button
var phase: Label
var last: Label
var hint: Label
var detail: Label
var cards: Array[Button]
var speeds: Array[Button]
var notice := ""
var expires := 0.0
var held := ""
var anchor := Vector2.ZERO
var stick := Vector2.ZERO
var arrows := {}
var gamepad := false
var shown_rate := -1
var shown_unit := -1
var normal_style := Ui.box(Ui.SLATE, Ui.EDGE)
var active_style := Ui.box(Color("274856"), Ui.GOLD)

func _ready() -> void:
	theme = Ui.skin()
	drill = Drill.new(rules)
	field.configure(drill, infantry, cavalry)
	var stack := Ui.column(self, 0)
	stack.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var top := Ui.row(Ui.panel(stack, Ui.NIGHT, 9))
	var title := Ui.column(top, 0)
	Ui.grow(title)
	phase = Ui.label(title, "", 21, Ui.GOLD)
	last = Ui.label(title, "", 16, Ui.MUTED)
	for i in SPEEDS.size():
		speeds.append(_button(top, SPEEDS[i], _rate.bind(i), 68))
	play = _button(top, "Start battle", _play, 152, true)
	reset = _button(top, "Reset", _reset, 100)
	stack.add_child(field)
	field.gui_input.connect(_pointer)
	var bottom := Ui.row(Ui.panel(stack, Ui.NIGHT, 9))
	for i in 2:
		var card := _button(bottom, "", _select.bind(i), 196)
		card.custom_minimum_size.y = 64
		card.add_theme_font_size_override("font_size", 16)
		card.add_theme_color_override("font_color", Field.TEAMS[i])
		cards.append(card)
	halt = _button(bottom, "Halt", _halt, 82)
	var tips := Ui.column(bottom, 2)
	Ui.grow(tips)
	tips.size_flags_vertical = SIZE_SHRINK_CENTER
	hint = Ui.label(tips, "", 17)
	detail = Ui.label(tips, "", 16, Ui.MUTED)
	for line in [hint, detail, last]:
		line.clip_text = true
	_select(1)
	_refresh()

func _button(parent: Node, caption: String, action: Callable, width: float, primary := false) -> Button:
	var b := Ui.button(parent, caption, action, primary)
	b.custom_minimum_size.x = width
	# All actions have dedicated shortcuts, including on a controller.
	b.focus_mode = FOCUS_NONE
	return b

func _process(dt: float) -> void:
	_move_cursor(dt)
	if not drill.paused:
		drill.advance(minf(dt, 0.20))
		field.markers.queue_redraw()
	expires -= dt
	_refresh()

func _refresh() -> void:
	var state := "Deployment" if drill.deploying else ("Paused" if drill.paused else "Battle")
	var t := floori(drill.ticks * Drill.STEP)
	phase.text = "Drill Ground    /    %s    %02d:%02d" % [state, floori(t / 60.0), t % 60]
	last.text = drill.impact if drill.hits else "Brass Standard    ·    Formation practice"
	play.text = "Start battle" if drill.deploying else ("Resume" if drill.paused else "Pause")
	halt.disabled = drill.deploying
	if shown_rate != drill.rate:
		shown_rate = drill.rate
		for i in 3:
			speeds[i].add_theme_stylebox_override("normal", active_style if i == drill.rate else normal_style)
	if shown_unit != field.selected:
		shown_unit = field.selected
		for i in 2:
			cards[i].add_theme_stylebox_override("normal", active_style if i == shown_unit else normal_style)
	for i in 2:
		var reg := drill.units[i]
		var name_text := "Infantry" if i == 0 else "Cavalry"
		var mode := reg.state()
		if drill.deploying:
			mode = "Deployed"
		elif drill.pending.has(i):
			mode = "Attack" if drill.pending[i][1] else "Ordered"
		cards[i].text = "%s  ·  %d\n%d × %d   %s" % [name_text, reg.shape.count, reg.shape.files, reg.shape.ranks(), mode]
	var unit := "Cavalry" if field.selected else "Infantry"
	if expires > 0:
		hint.text = notice
	elif field.preview:
		hint.text = "Release to set the line. The triangle points forward."
	elif drill.deploying:
		hint.text = "%s selected. Tap ground to place. Drag to form a line." % unit
	elif drill.units[field.selected].blocked and not drill.units[field.selected].driving:
		hint.text = "%s engaged. Order a move away to disengage." % unit
	else:
		hint.text = "%s selected. Target the enemy or ground beyond it." % unit
	if gamepad:
		detail.text = "LB/RB unit   A order / drag   X play   Y speed   B halt   Start reset"
	elif field.cursor:
		detail.text = "Q/E unit   Enter order / drag   Space play   1–3 speed   H halt   R reset"
	elif drill.deploying:
		detail.text = "Choose a regiment below. Drag down to face right, up to face left."
	else:
		detail.text = "Switch with the unit cards. Drag to change frontage and facing."

func _notify(msg: String) -> void:
	notice = msg
	expires = 2.0

func _play() -> void:
	_cancel()
	drill.toggle()

func _rate(i: int) -> void:
	drill.rate = i

func _reset() -> void:
	_cancel()
	drill.reset()
	_select(1)
	_notify("Deployment restored. Adjust either formation or start again.")

func _halt() -> void:
	_cancel()
	if not drill.deploying:
		drill.halt(field.selected)
		field.markers.queue_redraw()

func _cancel() -> void:
	held = ""
	field.preview = null
	expires = 0.0
	field.markers.queue_redraw()

func _select(id: int) -> void:
	_cancel()
	field.selected = id
	field.aim = drill.units[id].shape.center
	field.markers.queue_redraw()

func _begin(source: String, p: Vector2) -> void:
	if held != "" or not Rect2(Vector2.ZERO, Formation.FIELD).has_point(p):
		return
	held = source
	anchor = p
	expires = 0

func _drag(p: Vector2) -> void:
	if anchor.distance_to(p) >= DRAG:
		field.preview = drill.line(field.selected, anchor, p)
	else:
		field.preview = null
	field.markers.queue_redraw()

func _end(source: String, p: Vector2) -> void:
	if source != held:
		return
	held = ""
	var id := field.selected
	var target := field.pick(p)
	var drag := p.distance_to(anchor) >= DRAG
	field.preview = null
	field.markers.queue_redraw()
	if not Rect2(Vector2.ZERO, Formation.FIELD).grow(2).has_point(p):
		return
	if not drag and target >= 0 and (drill.deploying or target == id):
		_select(target)
		return
	var attack := not drag and target == 1 - id
	var goal := drill.line(id, anchor, p) if drag else drill.destination(id, p)
	if not drill.place(id, goal, attack):
		_notify("Leave room between lines and keep the formation on the field.")

func _pointer(event: InputEvent) -> void:
	if event.device == InputEvent.DEVICE_ID_EMULATION:
		return
	var source := "mouse"
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		source = "finger%d" % event.index
	elif event is InputEventMouseButton:
		if event.button_index != MOUSE_BUTTON_LEFT and event.button_index != MOUSE_BUTTON_RIGHT:
			return
	elif not event is InputEventMouseMotion or held != source:
		return
	var p := field.green.ground(event.position)
	if event is InputEventScreenDrag or event is InputEventMouseMotion:
		if held == source:
			_drag(p)
	elif event.is_pressed():
		gamepad = false
		field.cursor = false
		field.markers.queue_redraw()
		_begin(source, p)
	elif event is InputEventScreenTouch and event.canceled:
		if held == source:
			_cancel()
	else:
		_end(source, p)
	field.accept_event()

func _move_cursor(dt: float) -> void:
	var v := stick if stick.length() > 0.23 else Vector2.ZERO
	for direction: Vector2 in arrows.values():
		v += direction
	if v.length_squared() < 0.01:
		return
	field.cursor = true
	field.aim = (field.aim + v.limit_length() * 425 * dt / Field.Green.PITCH).clamp(
		Vector2.ONE, Formation.FIELD - Vector2.ONE)
	if held == "aim":
		_drag(field.aim)
	field.markers.queue_redraw()

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadMotion:
		if event.axis == JOY_AXIS_LEFT_X:
			stick.x = event.axis_value
		elif event.axis == JOY_AXIS_LEFT_Y:
			stick.y = event.axis_value
		if stick.length() > 0.23:
			gamepad = true
		return
	if not (event is InputEventKey or event is InputEventJoypadButton) or event.is_echo():
		return
	gamepad = event is InputEventJoypadButton
	var key: int = KEY_NONE if gamepad else event.keycode
	var pad: int = event.button_index if gamepad else JOY_BUTTON_INVALID
	var down := event.is_pressed()
	var move := Vector2.ZERO
	if key == KEY_LEFT or pad == JOY_BUTTON_DPAD_LEFT:
		move = Vector2.LEFT
	elif key == KEY_RIGHT or pad == JOY_BUTTON_DPAD_RIGHT:
		move = Vector2.RIGHT
	elif key == KEY_UP or pad == JOY_BUTTON_DPAD_UP:
		move = Vector2.UP
	elif key == KEY_DOWN or pad == JOY_BUTTON_DPAD_DOWN:
		move = Vector2.DOWN
	if move != Vector2.ZERO:
		if down:
			arrows[move] = move
			_move_cursor(0.014)
		else:
			arrows.erase(move)
	elif key in [KEY_ENTER, KEY_KP_ENTER] or pad == JOY_BUTTON_A:
		field.cursor = true
		if down:
			_begin("aim", field.aim)
		else:
			_end("aim", field.aim)
	elif not down:
		return
	elif key == KEY_Q or pad == JOY_BUTTON_LEFT_SHOULDER:
		field.cursor = true
		_select(0)
	elif key == KEY_E or pad == JOY_BUTTON_RIGHT_SHOULDER:
		field.cursor = true
		_select(1)
	elif key == KEY_SPACE or pad == JOY_BUTTON_X:
		_play()
	elif key == KEY_R or pad == JOY_BUTTON_START:
		_reset()
	elif pad == JOY_BUTTON_Y:
		_rate((drill.rate + 1) % 3)
	elif key >= KEY_1 and key <= KEY_3:
		_rate(key - KEY_1)
	elif key in [KEY_ESCAPE, KEY_H] or pad == JOY_BUTTON_B:
		if held != "" or key == KEY_ESCAPE:
			_cancel()
		else:
			_halt()
	else:
		return
	get_viewport().set_input_as_handled()
	field.markers.queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and drill:
		arrows.clear()
		stick = Vector2.ZERO
		_cancel()
		drill.paused = true
