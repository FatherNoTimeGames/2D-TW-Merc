extends Control

const Ui = preload("res://ui/theme.gd")
const Chart = preload("res://ui/chart.gd")
const Setup = preload("res://ui/setup.gd")
const Journey = preload("res://world/journey.gd")
const Region = preload("res://world/region.gd")
const Rules = preload("res://world/travel_rules.gd")
const Art = preload("res://view/map_art.gd")
const SPEEDS := [1, 2, 4]

@export_group("Camera")
## Start near the traveler. Fit still reveals the whole region.
@export_range(1.0, 4.0, 0.1) var starting_zoom := 2.2

@export_range(45, 70, 1) var starting_tilt := 52

@export_group("Landscape")
## Two adds smaller ridges. Use one on slower devices.
@export_range(1, 2) var terrain_detail := 2
## Blank slots use the matching file under res://art/.
@export var map_art: Art = Art.new()

@export_group("Travel")
## Campaign minutes for one straight tile of road.
@export_range(1.0, 30.0, 0.5) var minutes_per_tile := 6.0
## Time compression at 1×. Higher values animate a trip more quickly.
@export_range(3.0, 120.0, 1.0) var minutes_per_second := 24.0

@export var terrain_costs: Rules = Rules.new()

var setup: Setup
var campaign: VBoxContainer
var chart: Chart
var trip: Journey
var seed_label: Label
var clock: Label
var title: Label
var detail: Label
var routing: Button
var tilt_slider: HSlider
var tilt_value: Label
var profile: Button
var speed: Button
var travel: Button
var speed_id := 0
var warning := ""
var arrived := false

func _ready() -> void:
	theme = Ui.skin()
	campaign = Ui.column(self, 0)
	campaign.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_build_hud()
	campaign.hide()
	setup = Setup.new()
	setup.art = map_art if map_art else Art.new()
	setup.detail = terrain_detail
	add_child(setup)
	setup.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	setup.started.connect(_begin)
	setup.canceled.connect(_return)

func _build_hud() -> void:
	var bar := Ui.row(Ui.panel(campaign, Ui.NIGHT, 10))
	Ui.label(bar, "BRASS STANDARD", 21, Ui.GOLD)
	seed_label = Ui.label(bar, "", 16, Ui.MUTED)
	Ui.grow(seed_label)
	chart = Chart.new()
	var tools := Ui.row(bar)
	tools.add_theme_constant_override("separation", 5)
	Ui.button(tools, "+", func(): chart.magnify(1.35, chart.size / 2))
	Ui.button(tools, "−", func(): chart.magnify(1.0 / 1.35, chart.size / 2))
	Ui.button(tools, "Fit", chart.fit)
	Ui.button(tools, "Find", chart.locate)
	tilt_value = Ui.label(bar, "", 16, Ui.MUTED)
	tilt_value.custom_minimum_size.x = 67
	tilt_slider = HSlider.new()
	tilt_slider.min_value = Chart.Pitch.MIN_ANGLE
	tilt_slider.max_value = Chart.Pitch.MAX_ANGLE
	tilt_slider.step = 1
	tilt_slider.custom_minimum_size = Vector2(124, 50)
	tilt_slider.value = starting_tilt
	tilt_slider.value_changed.connect(_tilt)
	bar.add_child(tilt_slider)
	_tilt(tilt_slider.value)
	clock = Ui.label(bar, "")
	clock.custom_minimum_size.x = 145
	Ui.button(bar, "New world", _open_setup)
	chart.size_flags_vertical = SIZE_EXPAND_FILL
	campaign.add_child(chart)
	chart.picked.connect(_pick)
	chart.selected.connect(_select)
	var footer := Ui.row(Ui.panel(campaign, Ui.NIGHT, 14))
	var info := Ui.column(footer, 3)
	Ui.grow(info)
	title = Ui.label(info, "", 22)
	detail = Ui.label(info, "", 16, Ui.MUTED)
	for line in [title, detail]:
		line.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var routes := Ui.column(footer, 3)
	Ui.label(routes, "ROUTE", 13, Ui.GOLD)
	routing = Ui.button(routes, "", _switch_route)
	routing.custom_minimum_size.x = 129
	var expertise := Ui.column(footer, 3)
	Ui.label(expertise, "TERRAIN EXPERTISE", 13, Ui.GOLD)
	profile = Ui.button(expertise, "", _cycle_profile)
	profile.custom_minimum_size.x = 165
	speed = Ui.button(footer, "1×", _cycle_speed)
	speed.custom_minimum_size.x = 74
	speed.size_flags_vertical = SIZE_SHRINK_END
	travel = Ui.button(footer, "Travel", _toggle, true)
	travel.custom_minimum_size.x = 137
	travel.size_flags_vertical = SIZE_SHRINK_END

func _tilt(angle: float) -> void:
	tilt_value.text = "Tilt %d°" % roundi(angle)
	chart.tilt(roundi(angle))

func _begin(world: Region, landscape: Chart.Landscape) -> void:
	trip = Journey.new(world, minutes_per_tile, terrain_costs)
	chart.display(world, landscape, trip)
	chart.zoom = starting_zoom
	chart.center = chart.pitch.project(landscape, trip.position())
	seed_label.text = "   /   Seed %d" % world.settings.world_seed
	speed_id = 0
	arrived = false
	warning = ""
	_return()

func _open_setup() -> void:
	trip.moving = false
	campaign.hide()
	setup.back.show()
	setup.start.text = "Start over"
	setup.show()

func _return() -> void:
	setup.hide()
	campaign.show()
	_update_hud()

func _pick(p: Vector2) -> void:
	if trip.plan(p):
		warning = ""
		arrived = false
		chart.follow = false
	else:
		warning = "Open sea. Choose a destination on land."
		trip.moving = false
	chart.queue_redraw()
	_update_hud()

func _select() -> void:
	trip.moving = false
	chart.active = not chart.active
	warning = ""
	_update_hud()

func _switch_route() -> void:
	if trip.steps.is_empty():
		return
	if trip.plan(trip.destination(), not trip.straight):
		warning = ""
	else:
		warning = "Sea blocks the straight crossing. Auto follows the coast."
	chart.queue_redraw()
	_update_hud()

func _cycle_profile() -> void:
	trip.set_profile((trip.profile + 1) % Journey.PROFILES.size())
	warning = ""
	chart.queue_redraw()
	_update_hud()

func _cycle_speed() -> void:
	speed_id = (speed_id + 1) % SPEEDS.size()
	_update_hud()

func _toggle() -> void:
	if trip.steps.is_empty() or not chart.active:
		return
	warning = ""
	trip.moving = not trip.moving
	if trip.moving and chart.zoom > 1.2:
		chart.locate()
	_update_hud()

func _process(delta: float) -> void:
	if not trip or not trip.moving:
		return
	trip.advance(delta * minutes_per_second * SPEEDS[speed_id])
	if chart.follow:
		chart.locate()
	else:
		chart.queue_redraw()
	arrived = trip.steps.is_empty()
	_update_hud()

func _clock(minutes: float) -> String:
	var m := 480 + roundi(minutes)
	return "Day %d   %02d:%02d" % [1 + m / 1440, (m / 60) % 24, m % 60]

func _place(p: Vector2i) -> String:
	for town in trip.region.towns:
		if town.pos == p:
			return "%s   •   %s %s" % [town.title, town.people, "seat" if town.capital else "town"]
	return trip.region.describe(p)

func _update_hud() -> void:
	clock.text = _clock(trip.elapsed)
	routing.disabled = trip.steps.is_empty() or not chart.active or trip.moving
	routing.text = "Straight  ›" if trip.straight and not trip.steps.is_empty() else "Auto  ›"
	profile.text = Journey.PROFILES[trip.profile] + "   ›"
	speed.text = "%d×" % SPEEDS[speed_id]
	travel.text = "Pause" if trip.moving else "Travel"
	travel.disabled = trip.steps.is_empty() or not chart.active
	if not chart.active:
		title.text = "Traveler deselected"
		detail.text = "Tap the ring at your feet to select. Find centers the map."
	elif trip.steps.is_empty():
		title.text = ("Arrived at " if arrived else "") + _place(trip.cell)
		detail.text = "Tap the ground to plan. Solid roads  /  dotted trails."
	else:
		var ground: String
		if trip.moving:
			var here: Vector2i = trip.steps.front().cell
			ground = "%s   •   %d%% speed" % [trip.region.describe(here), roundi(100.0 / trip.factor(here))]
		else:
			ground = trip.surfaces()
		title.text = ("Traveling to " if trip.moving else "Route to ") + _place(Journey.Path.cell_at(trip.destination()))
		var left := roundi(trip.elapsed + trip.remaining) - roundi(trip.elapsed)
		detail.text = "%dh %02dm   •   %s   •   %s" % [left / 60, left % 60, _clock(trip.elapsed + trip.remaining), ground]
	if warning:
		detail.text = warning
