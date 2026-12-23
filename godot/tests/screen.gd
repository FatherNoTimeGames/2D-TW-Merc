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
	for res in sizes:
		root.size = res
		await process_frame
		await process_frame
		check(page.campaign.size == Vector2(res) and chart.size.y > 500, "Travel layout")
		check(page.campaign.get_global_rect().encloses(page.travel.get_global_rect()), "Travel visible")
		for town in trip.region.towns:
			check(chart.get_rect().has_point(chart.position + chart.screen(town.pos)), "Town visible")
	var start: Vector2 = chart.global_position + chart.screen(trip.position())
	var target: Vector2 = chart.global_position + chart.screen(trip.region.towns[4].pos)
	click(start)
	check(not chart.active, "Deselect with mouse")
	touch(start, true)
	touch(start, false)
	check(chart.active, "Select with touch")
	touch(target, true)
	touch(target, false)
	check(roundi(trip.remaining) == 340 and "13:40" in page.detail.text, "Plan trip")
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
