extends SceneTree

const Main = preload("res://trip.tscn")
const PanelPage = preload("res://ui/visit_panel.gd")
const Map = preload("res://ui/travel_map.gd")
const SIZES := [Vector2i(1280, 800), Vector2i(1920, 1080), Vector2i(2560, 1080),
	Vector2i(1600, 1200), Vector2i(3840, 2160)]
var failures := 0
var test_folder := "user://trip-test-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()]
var page: Control
var chart: Map

func _initialize() -> void:
	run.call_deferred()

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func frames() -> void:
	await process_frame
	await process_frame
	await process_frame

func key(code: Key) -> void:
	for down in [true, false]:
		var e := InputEventKey.new()
		e.keycode = code
		e.pressed = down
		root.push_input(e, true)

func pad(button: JoyButton) -> void:
	for down in [true, false]:
		var e := InputEventJoypadButton.new()
		e.button_index = button
		e.pressed = down
		root.push_input(e, true)

func click(pos: Vector2, device := 0) -> void:
	for down in [true, false]:
		var e := InputEventMouseButton.new()
		e.button_index = MOUSE_BUTTON_LEFT
		e.position = pos
		e.device = device
		e.pressed = down
		root.push_input(e, true)

func press(button: Button) -> void:
	click(button.get_global_rect().get_center())

func touch(at: Vector2, down: bool, finger := 0) -> void:
	var e := InputEventScreenTouch.new()
	e.position = at
	e.pressed = down
	e.index = finger
	root.push_input(e, true)

func drag(at: Vector2, finger := 0) -> void:
	var e := InputEventScreenDrag.new()
	e.position = at
	e.index = finger
	root.push_input(e, true)

func tap(at: Vector2) -> void:
	touch(at, true)
	touch(at, false)

# Exercise Godot's touch-to-mouse translation for native buttons as well
# as the map's raw touch path. parse_input_event takes physical pixels.
func finger(pos: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventScreenTouch.new()
		event.position = root.get_stretch_transform() * pos
		event.pressed = down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		await process_frame
	await frames()

func _touch_trip() -> void:
	pad(JOY_BUTTON_START)
	await frames()
	await finger(page.setup.start.get_global_rect().get_center())
	check(page.campaign.visible, "Start with touch")
	await finger(chart.global_position + chart.labels[3].get_center())
	check(page.trip.moving and page.trip.bound_for == 3, "Touch town order")
	await finger(page.pause.get_global_rect().get_center())
	check(not page.trip.moving, "Touch pause")
	await finger(page.pause.get_global_rect().get_center())
	page._process(60)
	await frames()
	check(page.trip.inside == 3 and page.panel.page == PanelPage.TOWN, "Touch arrival")
	await finger(page.inventory.get_global_rect().get_center())
	check(page.panel.page == PanelPage.INVENTORY and page.trip.inside == 3, "Touch inspect")
	await finger(page.town.get_global_rect().get_center())
	check(page.panel.page == PanelPage.TOWN, "Touch restore town menu")
	var outside := _open_point()
	await finger(chart.global_position + chart.screen(outside))
	check(page.trip.inside == -1 and page.trip.moving, "Touch departure")
	check(page.trip.destination().distance_to(outside) < 0.001, "Touch exact destination")

func run() -> void:
	root.size = SIZES[0]
	page = Main.instantiate()
	page.store.folder = test_folder
	root.add_child(page)
	page.set_process(false) # Advance deterministic minutes below.
	chart = page.chart
	for res in SIZES:
		root.size = res
		await frames()
		check(page.setup.size == page.size, "Setup fits %s" % res)
		check(page.get_global_rect().encloses(page.setup.start.get_global_rect()), "Setup start button")
	root.size = SIZES[0]
	await frames()
	check(page.setup.start.has_focus(), "Initial controller focus")
	pad(JOY_BUTTON_A)
	await frames()
	check(page.campaign.visible and chart.has_focus(), "Begin journey with controller")
	if not page.campaign.visible:
		quit(1)
		return
	await _checkpoint_trip()
	await _pointer_trip()
	await _devices()
	await _focus_trip()
	await _touch_trip()
	await _art_swap()
	for file in DirAccess.get_files_at(test_folder):
		DirAccess.remove_absolute(test_folder.path_join(file))
	DirAccess.remove_absolute(test_folder)
	print("Trip controls, visits and five viewport sizes • %d failures" % failures)
	quit(int(failures > 0))

func _art_swap() -> void:
	# Replace the two interactive silhouettes in memory. The source files are untouched.
	page._setup()
	await frames()
	for kind in ["keep", "traveler"]:
		var image := page.setup.art.pixels(kind) as Image
		image.resize(image.get_width() * 5, image.get_height() * 4, Image.INTERPOLATE_NEAREST)
		page.setup.art.set(kind, ImageTexture.create_from_image(image))
	page.setup.commander.select(1)
	page.setup.regenerate()
	page.setup.start.pressed.emit()
	await frames()
	check(page.trip.profile == 1 and "Woodland" in page.title.text, "Affinity selected in setup")
	for zoom in [1.0, 3.0, 8.0]:
		chart.zoom = zoom
		chart.locate()
		await frames()
		var hero := chart.hero_box()
		check(hero.size.x > hero.size.y and chart.target_at(hero.get_center()) == Map.HERO, "Replacement hero")
		check(chart.target_at(hero.position + Vector2.ONE) != Map.HERO, "Transparent hero corner")
		chart.follow = false
		chart.center = chart.pitch.project(chart.landscape, chart.region.towns[3].pos)
		chart.queue_redraw()
		await frames()
		var keep := chart.keep_box(3)
		check(keep.size.x > keep.size.y and chart.target_at(keep.get_center()) == 3, "Replacement keep")
	check(chart.hero_box().size.y > 100, "Close zoom for higher detail")

func _pointer_trip() -> void:
	var trip = page.trip
	check(chart.labels.has(0) and chart.labels.has(3), "Bellford and Hawkford at launch")
	var hero := chart.hero_box().get_center()
	click(chart.global_position + hero)
	await frames()
	check(page.panel.page == PanelPage.CHARACTER and not trip.moving, "Visible hero opens Character")
	press(page.panel.back)
	await frames()
	check(not page.panel.visible and chart.has_focus(), "Back to the map")
	var name_box: Rect2 = chart.labels[3]
	click(chart.global_position + name_box.get_center())
	check(trip.moving and trip.bound_for == 3 and "Hawkford" in page.title.text, "Click town name once")
	check("13:07" in page.detail.text, "Seed 53 estimate")
	page._process(0.5)
	press(page.pause)
	var point: Vector2 = trip.point
	page._process(1.0)
	check(trip.point == point and not trip.moving and trip.elapsed == 8, "Pause")
	press(page.speed)
	press(page.pause)
	page._process(0.5)
	check(trip.moving and trip.elapsed == 24, "Resume at twice speed")
	var center := chart.get_global_rect().get_center()
	touch(center, true)
	touch(center + Vector2(50, 0), true, 1)
	drag(center + Vector2(120, 0), 1)
	touch(center, false)
	touch(center + Vector2(120, 0), false, 1)
	check(chart.zoom > 2.0 and trip.bound_for == 3, "Pinch without redirecting")
	var old := chart.center
	touch(center, true)
	drag(center + Vector2(110, 30))
	touch(center + Vector2(110, 30), false)
	check(old != chart.center and trip.bound_for == 3, "Pan without redirecting")
	chart.fit()
	await frames()
	click(chart.global_position + chart.screen(Vector2.ZERO))
	check(trip.bound_for == 3 and trip.moving, "Sea preserves active order")
	var off_road := _open_point()
	point = trip.point
	tap(chart.global_position + chart.screen(off_road))
	check(trip.point == point and trip.destination().distance_to(off_road) < 0.001, "Exact off-road redirection")
	check(trip.bound_for == -1 and trip.moving, "Old town action cleared")
	press(page.cancel)
	page._process(500.0)
	check(trip.point == point and trip.steps.is_empty() and not page.panel.visible, "Cancel from footer")
	tap(chart.global_position + chart.keep_box(3).get_center())
	check(trip.moving and trip.bound_for == 3, "Touch the main building")
	click(chart.global_position + chart.screen(off_road), InputEvent.DEVICE_ID_EMULATION)
	check(trip.bound_for == 3, "Emulated mouse cannot repeat touch")
	var estimate: float = trip.remaining + trip.elapsed
	page._process(500.0)
	await frames()
	check(is_equal_approx(estimate, trip.elapsed) and not trip.moving, "Arrival estimate")
	check(trip.inside == 3 and page.panel.page == PanelPage.TOWN, "Hawkford menu")
	check(not chart.scene.traveler.visible and page.town.visible and page.local.visible, "Hide hero and expose local actions")
	var time: float = trip.elapsed
	press(page.panel.back)
	await frames()
	page._process(100.0)
	check(not page.panel.visible and trip.inside == 3, "Closing does not leave or auto-reopen")
	click(chart.global_position + chart.screen(trip.point))
	await frames()
	check(page.panel.page == PanelPage.TOWN and not chart.scene.traveler.visible, "Town wins at hidden hero")
	press(page.local)
	check(page.panel.page == PanelPage.LOCAL, "Local controls")
	for entry in [[page.character, PanelPage.CHARACTER], [page.army, PanelPage.ARMY], [page.inventory, PanelPage.INVENTORY], [page.town, PanelPage.TOWN]]:
		press(entry[0])
		await frames()
		check(page.panel.page == entry[1], "Switch panel %s" % entry[1])
		check(trip.elapsed == time and trip.inside == 3, "Browsing stays paused")
	chart.fit()
	await frames()
	tap(chart.global_position + chart.screen(Vector2.ZERO))
	check(trip.inside == 3 and page.panel.visible, "Sea preserves visit")
	off_road = _open_point()
	tap(chart.global_position + chart.screen(off_road))
	await frames()
	check(trip.moving and trip.inside == -1 and not page.panel.visible, "One tap departs through open menu")
	check(chart.scene.traveler.visible and not page.town.visible and page.inventory.visible, "Restore company controls")
	check(trip.destination().distance_to(off_road) < 0.001, "Keep departure destination")
	page._process(200.0)
	check(trip.inside == -1 and not page.panel.visible, "Ground arrival has no town action")

func _open_point() -> Vector2:
	var w := chart.region
	for y in range(18, 50):
		for x in range(30, 80):
			var cell := Vector2i(x, y)
			var point := Vector2(cell) + Vector2(0.23, -0.18)
			if w.ground(cell) and not w.roads.has(cell) and not w.trails.has(cell) and chart.target_at(chart.screen(point)) == Map.GROUND:
				return point
	return Vector2.ZERO

func _devices() -> void:
	chart.fit()
	for res in SIZES:
		root.size = res
		await frames()
		var expected := minf(float(res.x) / page.size.x, sqrt(chart.terrain_pixel_budget / chart.size.x / chart.size.y))
		check(absf(chart.scene.size.x - chart.size.x * expected) < 2, "Render scale %s" % res)
		check(chart.size.y > 500 and page.size == page.campaign.size, "Map area %s" % res)
		for angle in [45, 52, 70]:
			page.tilt_slider.value = angle
			await frames()
			check(chart.target_at(chart.keep_box(3).get_center()) == 3, "Keep at tilt %d" % angle)
			for id in chart.labels:
				check(chart.target_at(chart.labels[id].get_center()) == id, "Only visible labels are targets")
		for id in [PanelPage.CHARACTER, PanelPage.ARMY, PanelPage.INVENTORY, PanelPage.CONTROLS]:
			page._show(id)
			await frames()
			check(page.get_global_rect().encloses(page.panel.get_global_rect()), "Panel fits %s" % res)
			check(page.panel.get_combined_minimum_size().y <= chart.size.y, "Panel content fits %s" % res)
			check(page.get_global_rect().encloses(page.cancel.get_global_rect()), "Cancel fits")
			check(not page.panel.get_global_rect().intersects(chart.get_global_rect()), "Map separate from panel")
		page._back()
		await frames()
		print(res, " logical ", page.size, " 3D ", chart.scene.size)
	page.tilt_slider.value = 52

func _focus_trip() -> void:
	root.size = SIZES[0]
	page._setup()
	await frames()
	check(page.setup.back.has_focus(), "World setup has focus")
	key(KEY_ESCAPE)
	await frames()
	check(chart.has_focus(), "Return from setup")
	key(KEY_F)
	key(KEY_ENTER)
	await frames()
	check(page.panel.page == PanelPage.CHARACTER, "Find and inspect company with keyboard")
	key(KEY_ESCAPE)
	key(KEY_HOME)
	await frames()
	for i in 3:
		key(KEY_E)
	key(KEY_ENTER)
	check(page.trip.bound_for == 3 and page.trip.moving, "Keyboard selects Hawkford")
	key(KEY_SPACE)
	check(not page.trip.moving, "Keyboard pause")
	pad(JOY_BUTTON_X)
	check(page.trip.moving, "Controller resume")
	page._process(300.0)
	await frames()
	check(page.panel.page == PanelPage.TOWN and page.panel.back.has_focus(), "Town focus on arrival")
	pad(JOY_BUTTON_B)
	await frames()
	check(chart.has_focus() and page.trip.inside == 3, "Controller back stays in town")
	pad(JOY_BUTTON_Y)
	pad(JOY_BUTTON_DPAD_RIGHT)
	pad(JOY_BUTTON_A)
	await frames()
	check(page.panel.page == PanelPage.ARMY, "Controller opens Army")
	pad(JOY_BUTTON_B)
	await frames()
	pad(JOY_BUTTON_RIGHT_SHOULDER)
	pad(JOY_BUTTON_A)
	check(page.trip.bound_for == 4 and page.trip.moving and page.trip.inside < 0, "Controller town-to-town departure")
	pad(JOY_BUTTON_B)
	check(page.trip.steps.is_empty() and page.trip.bound_for < 0, "Controller cancel")
	pad(JOY_BUTTON_LEFT_STICK)
	var first: Vector2 = page.cursor.aim
	for i in 7:
		pad(JOY_BUTTON_DPAD_DOWN)
	check(page.cursor.aim != first and not page.trip.moving, "Aim without issuing orders")
	pad(JOY_BUTTON_A)
	check(page.trip.moving and page.trip.bound_for < 0, "Controller selects open terrain")
	pad(JOY_BUTTON_B)
	pad(JOY_BUTTON_Y)
	pad(JOY_BUTTON_DPAD_UP)
	var control := root.gui_get_focus_owner()
	check(control is Button and control.text == "−", "Reach header controls")
	var zoom := chart.zoom
	pad(JOY_BUTTON_DPAD_RIGHT)
	pad(JOY_BUTTON_A)
	check(chart.zoom > zoom, "Controller zoom button")
	for i in 5:
		pad(JOY_BUTTON_DPAD_RIGHT)
	check(page.tilt_slider.has_focus(), "Reach tilt from zoom")
	var angle := chart.pitch.degrees
	pad(JOY_BUTTON_DPAD_RIGHT)
	check(angle != chart.pitch.degrees, "Tilt by controller")
	pad(JOY_BUTTON_B)
	check(chart.has_focus(), "Return from toolbar")
	pad(JOY_BUTTON_START)
	await frames()
	key(KEY_RIGHT)
	key(KEY_ENTER)
	await frames()
	check(page.campaign.visible, "Restart by keyboard")
	key(KEY_F)
	key(KEY_ENTER)
	await frames()
	check(page.panel.page == PanelPage.CHARACTER, "Keyboard character")
	key(KEY_ESCAPE)
	await frames()
	for i in 3:
		key(KEY_E)
	key(KEY_ENTER)
	page._process(60)
	await frames()
	key(KEY_ESCAPE)
	key(KEY_TAB)
	key(KEY_RIGHT)
	key(KEY_RIGHT)
	key(KEY_ENTER)
	await frames()
	check(page.panel.page == PanelPage.INVENTORY and page.trip.inside == 3, "Keyboard inventory")
	key(KEY_ESCAPE)
	await frames()
	key(KEY_E)
	key(KEY_ENTER)
	check(page.trip.moving and page.trip.bound_for == 4, "Keyboard automatic departure")

func _checkpoint_trip() -> void:
	# Leave the first trip paused mid-route, then branch from a later date.
	key(KEY_E)
	key(KEY_E)
	key(KEY_E)
	key(KEY_ENTER)
	page._process(0.75)
	var at: Vector2 = page.trip.point
	key(KEY_F2)
	await frames()
	check(page.saves.visible and page.saves.save.has_focus(), "Save menu keyboard focus")
	pad(JOY_BUTTON_A)
	await frames()
	check(page.store.entries().size() == 1, "Manual save via controller")
	pad(JOY_BUTTON_B)
	pad(JOY_BUTTON_X)
	page._process(100.0)
	await frames()
	check(page.trip.inside == 3 and page.store.entries().size() == 2, "Arrival autosave")
	await finger(page.pause.get_global_rect().get_center())
	check(page.trip.waiting and not page.panel.visible and page.trip.inside == 3, "Wait in town by touch")
	page._process(60.0)
	check("Day 2" in page.clock.text and "WAITING" in page.status.text, "Midnight during wait")
	var later: float = page.trip.elapsed
	press(page.save_button)
	await frames()
	page._process(1.0)
	check(page.trip.elapsed == later and not page.trip.waiting, "Saves halt waiting")
	await finger(page.saves.copy.get_global_rect().get_center())
	check(page.slot == 2 and page.store.entries().size() == 3, "Save As via touch")
	for res in SIZES:
		root.size = res
		await frames()
		check(page.size == page.saves.size, "Save menu fits %s" % res)
		for button in page.saves.rows.get_children():
			check(page.saves.scroll.get_global_rect().encloses(button.get_global_rect()), "Save row fits %s" % res)
	root.size = SIZES[0]
	await frames()
	press(page.saves.back)
	await frames()
	pad(JOY_BUTTON_X)
	page._process(90.0)
	pad(JOY_BUTTON_B)
	check(not page.trip.waiting and page.trip.inside == 3, "B stops wait in place")
	check(page.store.read(1, true).elapsed == later and page.store.read(2, true).elapsed > later, "Auto isolation")
	key(KEY_F2)
	await frames()
	for button in page.saves.rows.get_children():
		if "Campaign 1   /   Manual" in button.text:
			press(button)
			break
	await frames()
	check(page.campaign.visible and page.trip.point == at and page.trip.bound_for == 3, "Load exact journey")
	check(not page.trip.moving and page.pause.text == "Resume" and "13:07" in page.detail.text, "Paused ETA after load")
	key(KEY_SPACE)
	page._process(50.0)
	check(page.trip.inside == 3, "Loaded route still enters Hawkford")
	# Discard the scene and use only the files left on disk.
	page.queue_free()
	await frames()
	page = Main.instantiate()
	page.store.folder = test_folder
	root.add_child(page)
	page.set_process(false)
	chart = page.chart
	await frames()
	pad(JOY_BUTTON_DPAD_RIGHT)
	check(page.setup.load_game.has_focus(), "Reach Load from launch")
	pad(JOY_BUTTON_A)
	await frames()
	check(page.saves.visible and page.saves.rows.get_child(0).has_focus(), "Load list focuses first checkpoint")
	for button in page.saves.rows.get_children():
		if "Campaign 2   /   Manual" in button.text:
			button.grab_focus()
			pad(JOY_BUTTON_A)
			break
	await frames()
	check(page.trip != null and page.slot == 2 and page.trip.elapsed == later, "Independent save after launch")
	if page.trip == null:
		quit(1)
		return
	check(page.town.visible and not chart.scene.traveler.visible and not page.trip.waiting, "Load inside town")
	key(KEY_SPACE)
	page._process(1.0)
	key(KEY_SPACE)
	check(page.trip.elapsed == later + 16 and not page.trip.waiting, "Space toggles waiting")
	key(KEY_SPACE)
	key(KEY_E)
	key(KEY_ENTER)
	check(page.trip.moving and not page.trip.waiting and page.trip.inside == -1, "One order breaks wait")
	page._setup()
	page.setup.start.pressed.emit()
	await frames()
