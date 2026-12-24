extends Control

const Ui = preload("res://ui/theme.gd")
const Map = preload("res://ui/travel_map.gd")
const Cursor = preload("res://ui/map_cursor.gd")
const Pages = preload("res://ui/visit_panel.gd")
const Setup = preload("res://ui/setup.gd")
const Trip = preload("res://world/company_trip.gd")
const Rules = preload("res://world/travel_rules.gd")
const Art = preload("res://view/map_art.gd")
const Save = preload("res://world/campaign_save.gd")
const Store = preload("res://world/save_store.gd")
const SaveMenu = preload("res://ui/save_menu.gd")
const SPEEDS := [1, 2, 4]

@export_group("Calendar")
## These lengths apply to new worlds. Saved worlds retain their calendar.
@export_range(1, 31) var days_per_week := 7
@export_range(1, 12) var weeks_per_month := 2
@export_range(1, 24) var months_per_year := 12
@export_group("Camera")
@export_range(1.0, 4.0, 0.05) var starting_zoom := 1.30
@export_range(45, 70, 1) var starting_tilt := 52
## Limit pixels in the 3D viewport independently of the interface.
@export_range(0.5, 8.5, 0.1) var terrain_megapixels := 3.7
@export_group("Landscape")
@export_range(1, 2) var terrain_detail := 2
@export var map_art: Art = Art.new()
@export_group("Travel")
@export_range(1.0, 30.0, 0.5) var minutes_per_tile := 6.0
## Lower values give more real time to inspect the route at 1×.
@export_range(3.0, 120.0, 1.0) var minutes_per_second := 16.0
@export var terrain_costs: Rules = Rules.new()

var store := Store.new()
var saves := SaveMenu.new()
var slot := 0
var save_button: Button
var save_error := ""
var setup := Setup.new()
var chart := Map.new()
var cursor := Cursor.new()
var panel := Pages.new()
var campaign: VBoxContainer
var trip: Trip
var clock: Label
var status: Label
var title: Label
var detail: Label
var tilt_slider: HSlider
var character: Button
var army: Button
var inventory: Button
var town: Button
var local: Button
var pause: Button
var speed: Button
var cancel: Button
var speed_id := 0
var warning := 0.0
var aiming := false

func _bind_controller() -> void:
	# Some Godot builds ship keyboard-only defaults for menu navigation.
	var buttons := {"ui_accept": JOY_BUTTON_A, "ui_cancel": JOY_BUTTON_B,
		"ui_left": JOY_BUTTON_DPAD_LEFT, "ui_right": JOY_BUTTON_DPAD_RIGHT,
		"ui_up": JOY_BUTTON_DPAD_UP, "ui_down": JOY_BUTTON_DPAD_DOWN}
	for action in buttons:
		var event := InputEventJoypadButton.new()
		event.device = -1
		event.button_index = buttons[action]
		if not InputMap.action_has_event(action, event):
			InputMap.action_add_event(action, event)

func _ready() -> void:
	_bind_controller()
	theme = Ui.skin()
	# Contrast on the gold primary button and a distinct keyboard focus ring.
	var ring := Ui.box(Color.TRANSPARENT, Color("fff9de"))
	ring.set_border_width_all(3)
	theme.set_stylebox("focus", "Button", ring)
	campaign = Ui.column(self, 0)
	campaign.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_header()
	var area := Ui.row(campaign)
	area.size_flags_vertical = SIZE_EXPAND_FILL
	area.add_theme_constant_override("separation", 0)
	# Explicit map focus keeps the map from trapping D-pad navigation
	# between the two rows of controls.
	chart.focus_mode = FOCUS_CLICK
	chart.terrain_pixel_budget = terrain_megapixels * 1000000
	Ui.grow(chart)
	area.add_child(chart)
	chart.add_child(cursor)
	chart.picked.connect(_ground)
	chart.town_chosen.connect(_town)
	chart.selected.connect(_show.bind(Pages.CHARACTER))
	chart.tilt(starting_tilt)
	area.add_child(panel)
	panel.closed.connect(_back)
	panel.local_info.connect(_show.bind(Pages.LOCAL))
	_footer()
	campaign.hide()
	setup.art = map_art if map_art else Art.new()
	setup.detail = terrain_detail
	setup.affinities = Trip.PROFILES
	add_child(setup)
	setup.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	setup.started.connect(_begin)
	setup.canceled.connect(_return)
	setup.load_requested.connect(_open_saves)
	add_child(saves)
	saves.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	saves.closed.connect(_close_saves)
	saves.save_requested.connect(_save)
	saves.load_requested.connect(_load_game)
	setup.start.grab_focus()

func _header() -> void:
	var bar := Ui.row(Ui.panel(campaign, Ui.NIGHT, 9))
	var date := Ui.column(bar, 2)
	date.custom_minimum_size.x = 259
	status = Ui.label(date, "", 15, Ui.GOLD)
	clock = Ui.label(date, "", 16)
	var route := Ui.column(bar, 2)
	Ui.grow(route)
	title = Ui.label(route, "", 20)
	detail = Ui.label(route, "", 16, Ui.MUTED)
	for line in [title, detail]:
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var tools := Ui.row(bar)
	tools.add_theme_constant_override("separation", 5)
	Ui.button(tools, "−", _zoom.bind(0.8))
	Ui.button(tools, "+", _zoom.bind(1.25))
	Ui.button(tools, "Fit", chart.fit)
	Ui.button(tools, "Find", _find)
	Ui.button(bar, "Controls", _show.bind(Pages.CONTROLS))
	Ui.button(bar, "World", _setup)
	Ui.label(bar, "Tilt", 16, Ui.MUTED)
	tilt_slider = HSlider.new()
	tilt_slider.custom_minimum_size = Vector2(115, 50)
	tilt_slider.min_value = Map.Pitch.MIN_ANGLE
	tilt_slider.max_value = Map.Pitch.MAX_ANGLE
	tilt_slider.value = starting_tilt
	tilt_slider.value_changed.connect(func(value): chart.tilt(roundi(value)))
	bar.add_child(tilt_slider)

func _footer() -> void:
	var bar := Ui.row(Ui.panel(campaign, Ui.NIGHT, 11))
	character = Ui.button(bar, "Character", _show.bind(Pages.CHARACTER))
	army = Ui.button(bar, "Army", _show.bind(Pages.ARMY))
	inventory = Ui.button(bar, "Inventory", _show.bind(Pages.INVENTORY))
	town = Ui.button(bar, "Town", _show.bind(Pages.TOWN), true)
	local = Ui.button(bar, "Local info", _show.bind(Pages.LOCAL))
	var space := Control.new()
	Ui.grow(space)
	bar.add_child(space)
	save_button = Ui.button(bar, "Saves", _open_saves)
	pause = Ui.button(bar, "Pause", _pause)
	pause.custom_minimum_size.x = 108
	speed = Ui.button(bar, "1×", _speed)
	speed.custom_minimum_size.x = 65
	cancel = Ui.button(bar, "Cancel", _cancel)

func _begin(world: Map.Region, landscape: Map.Landscape) -> void:
	trip = Trip.new(world, minutes_per_tile, terrain_costs, setup.commander.selected)
	trip.clock.days_per_week = days_per_week
	trip.clock.weeks_per_month = weeks_per_month
	trip.clock.months_per_year = months_per_year
	slot = store.next_slot()
	speed_id = 0
	_enter_world(landscape)

func _enter_world(landscape: Map.Landscape) -> void:
	save_error = ""
	saves.hide()
	chart.begin(landscape, trip)
	chart.zoom = starting_zoom
	chart.locate()
	cursor.town = maxi(0, trip.inside)
	warning = 0.0
	_return()

func _open_saves() -> void:
	if trip:
		trip.halt()
		chart.pointers.clear()
		_refresh()
	campaign.hide()
	setup.hide()
	saves.open(store, slot, save_error)

func _close_saves() -> void:
	saves.hide()
	if trip:
		_return()
	else:
		setup.show()
		setup.load_game.grab_focus()

func _save(copy: bool) -> void:
	var target := maxi(slot + 1, store.next_slot()) if copy else slot
	var err := store.write(target, false, Save.capture(trip, speed_id))
	if err != OK:
		saves.note.text = "Save failed. %s" % error_string(err)
		return
	slot = target
	save_error = ""
	saves.open(store, slot, "Saved a new independent copy." if copy else "Campaign saved.")

func _autosave() -> void:
	var err := store.write(slot, true, Save.capture(trip, speed_id))
	save_error = "" if err == OK else "Autosave failed. %s" % error_string(err)

func _load_game(target: int, auto: bool) -> void:
	var data := store.read(target, auto)
	var restored := Save.restore(data)
	if not restored or data.speed < 0 or data.speed >= SPEEDS.size():
		saves.note.text = "Cannot open this checkpoint. Try another save."
		return
	trip = restored
	slot = target
	speed_id = data.speed
	_enter_world(Map.Landscape.new(trip.region, setup.art, terrain_detail))

func _setup() -> void:
	trip.halt()
	chart.pointers.clear()
	campaign.hide()
	setup.back.show()
	setup.start.text = "Start over"
	setup.show()
	setup.back.grab_focus()

func _return() -> void:
	setup.hide()
	campaign.show()
	_close_panel()
	if aiming:
		cursor.find_company.call_deferred()

func _focus_map() -> void:
	chart.grab_focus()
	if aiming:
		cursor.point_to(cursor.aim)

func _zoom(factor: float) -> void:
	chart.magnify(factor, chart.size / 2)

func _find() -> void:
	chart.locate()
	_focus_map()
	if aiming:
		cursor.find_company()

func _ground(point: Vector2) -> void:
	if trip.order_ground(point):
		_ordered()
	else:
		_warn()

func _town(id: int) -> void:
	if not trip.order_town(id):
		_warn()
	elif trip.inside == id:
		_show(Pages.TOWN)
	else:
		_ordered()

func _warn() -> void:
	warning = 2.5
	_refresh()

func _ordered() -> void:
	chart.sync_visit()
	chart.follow = chart.zoom > 1.01
	warning = 0.0
	_close_panel()

func _show(page: int) -> void:
	trip.halt()
	warning = 0.0
	panel.open(page, trip, chart.landscape.icons)
	_refresh()
	if aiming:
		panel.back.grab_focus()

func _close_panel() -> void:
	panel.close()
	_focus_map()
	_refresh()

func _back() -> void:
	if trip.waiting:
		_pause()
	elif panel.page == Pages.LOCAL:
		_show(Pages.TOWN)
	elif panel.visible:
		_close_panel()
	elif not chart.has_focus():
		_focus_map()
	elif not trip.steps.is_empty():
		_cancel()

func _pause() -> void:
	if trip.waiting:
		trip.halt()
	elif trip.steps.is_empty():
		trip.start_wait()
	else:
		trip.moving = not trip.moving
	warning = 0.0
	_close_panel()

func _cancel() -> void:
	trip.cancel_order()
	chart.follow = false
	chart.queue_redraw()
	warning = 0.0
	_close_panel()

func _speed() -> void:
	speed_id = (speed_id + 1) % SPEEDS.size()
	_refresh()

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventMouseMotion:
		if event.device != InputEvent.DEVICE_ID_EMULATION:
			aiming = false
			cursor.hide()
		return
	var key: int = event.keycode if event is InputEventKey else KEY_NONE
	var button: int = event.button_index if event is InputEventJoypadButton else JOY_BUTTON_INVALID
	var pressed := event.is_pressed() and not event.is_echo()
	var go_back := key == KEY_ESCAPE or button == JOY_BUTTON_B
	if saves.visible:
		if pressed and go_back:
			_close_saves()
			get_viewport().set_input_as_handled()
		return
	if pressed and key == KEY_F2 and not setup.visible:
		_open_saves()
		get_viewport().set_input_as_handled()
		return
	if pressed and button in [JOY_BUTTON_DPAD_LEFT, JOY_BUTTON_DPAD_RIGHT]:
		var slider := get_viewport().gui_get_focus_owner() as HSlider
		if slider:
			slider.value += slider.step * (1 if button == JOY_BUTTON_DPAD_RIGHT else -1)
			get_viewport().set_input_as_handled()
			return
	if setup.visible:
		if pressed and (event is InputEventKey or event is InputEventJoypadButton):
			aiming = true
			if go_back and setup.back.visible and not setup.sizes.get_popup().visible and not setup.commander.get_popup().visible:
				_return()
				get_viewport().set_input_as_handled()
		return
	if pressed and (event is InputEventKey or event is InputEventJoypadButton):
		aiming = true
	if pressed and (key == KEY_TAB or button == JOY_BUTTON_Y):
		if chart.has_focus():
			character.grab_focus()
		else:
			_focus_map()
	elif pressed and button == JOY_BUTTON_START:
		_setup()
	elif pressed and (button == JOY_BUTTON_BACK or key == KEY_F1):
		_show(Pages.CONTROLS)
	elif pressed and go_back:
		_back()
	elif pressed and (button == JOY_BUTTON_X or (chart.has_focus() and key == KEY_SPACE)):
		_pause()
	elif not chart.has_focus() or not cursor.command(event):
		return
	get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	if trip == null or not campaign.visible:
		return
	if warning > 0:
		warning = maxf(0, warning - delta)
		if warning == 0:
			_refresh()
	if not trip.moving and not trip.waiting:
		return
	var minute := roundi(trip.elapsed)
	var day := trip.clock.day(trip.elapsed)
	trip.advance(delta * minutes_per_second * SPEEDS[speed_id])
	var entered := not trip.waiting and not trip.moving and trip.inside >= 0
	if entered or day != trip.clock.day(trip.elapsed):
		_autosave()
	if trip.waiting:
		if minute != roundi(trip.elapsed):
			_refresh()
		return
	if chart.follow:
		chart.locate()
	else:
		chart.queue_redraw()
	if not trip.moving:
		chart.sync_visit()
		if entered:
			_show(Pages.TOWN)
			return
	if not trip.moving or minute != roundi(trip.elapsed):
		_refresh()

func _refresh() -> void:
	var visiting := trip.inside >= 0
	var underway := not trip.steps.is_empty()
	town.visible = visiting
	local.visible = visiting
	speed.text = "%d×" % SPEEDS[speed_id]
	pause.text = "Pause" if trip.moving or trip.waiting else ("Resume" if underway else "Wait")
	cancel.disabled = not underway
	clock.text = trip.clock.date(trip.elapsed)
	var state := "TRAVELING" if trip.moving else ("WAITING" if trip.waiting else "PAUSED")
	status.text = "%s     %s" % [trip.clock.time(trip.elapsed), state]
	if visiting:
		town.text = trip.region.towns[trip.inside].title
		title.text = "Inside " + town.text
		detail.text = "Pick a destination to leave."
	elif underway:
		var target := trip.region.describe(Trip.Path.cell_at(trip.destination()))
		if trip.bound_for >= 0:
			target = trip.region.towns[trip.bound_for].title
		var left := roundi(trip.elapsed + trip.remaining) - roundi(trip.elapsed)
		title.text = "To %s    ·    %dh %02dm" % [target, left / 60, left % 60]
		var here: Vector2i = trip.steps.front().cell
		detail.text = "ETA %s · %s · %d%%" % [
			trip.clock.arrival(trip.elapsed + trip.remaining), trip.region.describe(here), roundi(100.0 / trip.factor(here))]
	else:
		title.text = "%s  ·  %s affinity" % [trip.region.describe(trip.cell), Trip.PROFILES[trip.profile]]
		detail.text = "Pick a destination.   Tab / Y for UI."
	if trip.waiting:
		detail.text = "Waiting here. Pause to stop."
	if warning > 0 or save_error:
		detail.text = save_error if save_error else "Choose a reachable point on land."
		detail.add_theme_color_override("font_color", Ui.GOLD)
	else:
		detail.add_theme_color_override("font_color", Ui.MUTED)
