extends SceneTree

const Main = preload("res://main.tscn")
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func _initialize() -> void:
	run.call_deferred()

func touch(point: Vector2, down: bool, index := 0) -> void:
	var event := InputEventScreenTouch.new()
	event.position = point
	event.index = index
	event.pressed = down
	root.push_input(event, true)

func drag(point: Vector2, index := 0) -> void:
	var event := InputEventScreenDrag.new()
	event.position = point
	event.index = index
	root.push_input(event, true)

func click(point: Vector2) -> void:
	for down in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = point
		event.pressed = down
		root.push_input(event, true)

func run() -> void:
	var page := Main.instantiate()
	root.add_child(page)
	var form = page.setup
	var sizes := [Vector2i(1152, 720), Vector2i(1152, 864), Vector2i(1520, 720)]
	for res in sizes:
		root.size = res
		await process_frame
		await process_frame
		check(form.size == Vector2(res) and form.preview.size.x > 500, "Setup layout")
		check(form.get_global_rect().encloses(form.start.get_global_rect()), "Start visible")
	check(form.sizes.item_count == 3, "Size dropdown")
	form.sizes.select(2)
	form.sizes.item_selected.emit(2)
	for slider in [form.realms, form.mountains, form.forest]:
		var rect: Rect2 = slider.get_global_rect()
		click(rect.end - Vector2(9, rect.size.y / 2))
		check(slider.value == slider.max_value, "Slider pointer and readout")
	check(form.start.disabled, "No stale preview launch")
	form.debounce.stop()
	form.regenerate()
	var settings = form.preview.region.settings
	check(settings.size_id == 2 and settings.forest == 2 and settings.mountains == 2 and settings.realms == 6, "Preview settings")
	form.sizes.select(1)
	form.realms.value = 3
	form.mountains.value = 5
	form.forest.value = 5
	for box in form.peoples:
		box.button_pressed = false
	form.regenerate()
	check(form.start.disabled and not form.preview.visible, "Ban all")
	form.peoples[0].button_pressed = true
	form.seed_input.text = ""
	form.regenerate()
	check(form.start.disabled, "Empty seed")
	for box in form.peoples:
		box.button_pressed = true
	form.seed_input.text = "53"
	form.debounce.stop()
	form.regenerate()
	await process_frame
	await process_frame
	click(form.start.get_global_rect().get_center())
	check(page.campaign.visible, "Explore")
	if not page.campaign.visible:
		quit(1)
		return
	var chart = page.chart
	var trip = page.trip
	check(chart.zoom == page.starting_zoom, "Traveler view")
	chart.fit()
	for res in sizes:
		root.size = res
		await process_frame
		await process_frame
		check(page.campaign.size == Vector2(res) and chart.size.y > 500, "Travel layout")
		check(page.campaign.get_global_rect().encloses(page.travel.get_global_rect()), "Travel visible")
		for town in trip.region.towns:
			check(chart.get_rect().has_point(chart.position + chart.screen(town.pos)), "Town visible")
	check(chart.scene.camera.current and chart.scene.traveler.billboard != 0, "Camera and billboard")
	var peak := Vector2(46.14, 16.27)
	for y in chart.landscape.dims.y:
		for x in chart.landscape.dims.x:
			var candidate := Vector2(x + 0.22, y + 0.32)
			if chart.landscape.elevation(candidate) > chart.landscape.elevation(peak):
				peak = candidate
	for point in [peak, Vector2(45.2, 41.65), Vector2(31.2, 61.8)]:
		var at: Vector2 = chart.scene.camera.unproject_position(chart.landscape.surface(point))
		check(chart.screen(point).distance_to(at) < 0.01, "3D camera and HUD agree")
		var tap: Vector2 = chart.global_position + at
		touch(tap, true)
		touch(tap, false)
		check(trip.destination().distance_to(point) < 0.001, "Pick actual terrain near and away from towns")
	var start: Vector2 = chart.global_position + chart.screen(trip.position())
	var target: Vector2 = chart.global_position + chart.screen(trip.region.towns[4].pos)
	click(start)
	check(not chart.active, "Deselect with mouse")
	touch(start, true)
	touch(start, false)
	check(chart.active, "Select with touch")
	touch(target, true)
	touch(target, false)
	check(roundi(trip.remaining) == 339 and "13:39" in page.detail.text, "Plan trip")
	click(page.routing.get_global_rect().get_center())
	check(trip.straight and roundi(trip.remaining) == 372, "Straight crossing")
	click(page.routing.get_global_rect().get_center())
	check(not trip.straight and roundi(trip.remaining) == 339, "Restore Auto")
	click(page.profile.get_global_rect().get_center())
	check(roundi(trip.remaining) == 284 and "12:44" in page.detail.text, "Change expertise")
	var center: Vector2 = chart.get_global_rect().get_center()
	touch(center, true)
	touch(center + Vector2(50, 0), true, 1)
	drag(center + Vector2(115, 0), 1)
	touch(center, false)
	touch(center + Vector2(115, 0), false, 1)
	check(chart.zoom > 2 and roundi(trip.remaining) == 284, "Pinch without ordering")
	var old_center: Vector2 = chart.center
	touch(center, true)
	drag(center + Vector2(100, 50))
	touch(center + Vector2(100, 50), false)
	check(chart.center != old_center and roundi(trip.remaining) == 284, "Pan without ordering")
	chart.fit()
	click(page.travel.get_global_rect().get_center())
	page._process(1.0)
	check(trip.moving and trip.elapsed == 24, "Playback")
	page._open_setup()
	page._process(1.0)
	check(not trip.moving and trip.elapsed == 24, "Setup pauses")
	form.canceled.emit()
	click(page.speed.get_global_rect().get_center())
	click(page.travel.get_global_rect().get_center())
	page._process(1.0)
	check(trip.elapsed == 72, "Resume 2x")
	page._process(20)
	check(page.clock.text == "Day 1   12:44" and page.travel.disabled and "Stonewatch" in page.title.text, "Arrive on time")
	print("Screen, mouse, touch and clock checks • %d failures" % failures)
	quit(int(failures > 0))
