extends HBoxContainer

signal started(world, texture)
signal canceled
const Ui = preload("res://ui/theme.gd")
const Settings = preload("res://world/settings.gd")
const Generator = preload("res://world/generator.gd")
const Atlas = preload("res://ui/atlas.gd")
const Chart = preload("res://ui/chart.gd")

var seed_input: LineEdit
var peoples: Array[CheckBox] = []
var controls := {}
var message: Label
var preview: Chart
var start: Button
var back: Button
var debounce: Timer

func _ready() -> void:
	add_theme_constant_override("separation", 0)
	var panel := Ui.panel(self, Ui.NIGHT, 24)
	panel.custom_minimum_size.x = 436
	var form := Ui.column(panel, 12)
	Ui.label(form, "BRASS STANDARD    /    P2.0", 15, Ui.GOLD)
	Ui.label(form, "Create a world", 34)
	var seed_row := Ui.row(form)
	Ui.label(seed_row, "Seed", 18, Ui.MUTED)
	seed_input = LineEdit.new()
	seed_input.text = "53"
	seed_input.max_length = 9
	seed_input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	seed_input.text_changed.connect(func(_value): refresh())
	seed_input.text_submitted.connect(func(_value): seed_input.release_focus())
	Ui.grow(seed_input)
	seed_row.add_child(seed_input)
	Ui.button(seed_row, "Shuffle", shuffle)
	_option(form, "Region", "size_id", ["Small", "Medium", "Large"], 1)
	_option(form, "Starting realms", "realms", ["2", "3", "4", "5", "6"], 1)
	_option(form, "Mountains", "mountains", ["Low", "Medium", "High"], 1)
	_option(form, "Forest", "forest", ["Low", "Medium", "High"], 1)
	Ui.label(form, "Eligible races", 18, Ui.MUTED)
	var grid := GridContainer.new()
	grid.columns = 3
	form.add_child(grid)
	for people in Settings.PEOPLES:
		var check := CheckBox.new()
		check.text = people
		check.custom_minimum_size.y = 48
		check.button_pressed = true
		check.toggled.connect(func(_on): refresh())
		check.add_theme_font_size_override("font_size", 16)
		Ui.grow(check)
		grid.add_child(check)
		peoples.append(check)
	var spacer := Control.new()
	spacer.size_flags_vertical = SIZE_EXPAND_FILL
	form.add_child(spacer)
	var actions := Ui.row(form)
	back = Ui.button(actions, "Back", func(): canceled.emit())
	back.hide()
	start = Ui.button(actions, "Explore world", _start, true)
	Ui.grow(start)
	var side := Ui.column(self, 0)
	Ui.grow(side)
	var head := Ui.row(Ui.panel(side, Ui.SLATE))
	Ui.grow(Ui.label(head, "WORLD PREVIEW", 16, Ui.GOLD))
	Ui.label(head, "Flags mark starting realms", 16, Ui.MUTED)
	preview = Chart.new()
	preview.size_flags_vertical = SIZE_EXPAND_FILL
	side.add_child(preview)
	message = Ui.label(Ui.panel(side, Ui.SLATE), "", 18)
	message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	debounce = Timer.new()
	debounce.one_shot = true
	debounce.timeout.connect(regenerate)
	add_child(debounce)
	regenerate()

func _option(parent: Node, title: String, key: String, labels: Array, initial: int) -> void:
	var line := Ui.row(parent)
	Ui.grow(Ui.label(line, title, 18, Ui.MUTED))
	var value := Ui.button(line, "", _cycle.bind(key))
	value.custom_minimum_size.x = 183
	controls[key] = {"button": value, "labels": labels, "index": initial}
	_caption(controls[key])

func _caption(item: Dictionary) -> void:
	item.button.text = item.labels[item.index] + "   ›"

func _cycle(key: String) -> void:
	var item: Dictionary = controls[key]
	item.index = (item.index + 1) % item.labels.size()
	_caption(item)
	refresh()

func shuffle() -> void:
	seed_input.text = str(randi_range(1, 999999999))
	refresh()

func refresh() -> void:
	start.disabled = true
	message.text = "Redrawing the region…"
	debounce.start(0.18)

func regenerate() -> void:
	var options := Settings.new()
	var raw := seed_input.text
	options.world_seed = raw.to_int() if raw.is_valid_int() and raw.left(1).is_valid_int() else -1
	for key in controls:
		options.set(key, controls[key].index + (2 if key == "realms" else 0))
	options.eligible.clear()
	for check in peoples:
		if check.button_pressed:
			options.eligible.append(check.text)
	var problem := options.problem()
	if problem.is_empty():
		var world := Generator.new().generate(options)
		if world != null:
			preview.display(world, ImageTexture.create_from_image(Atlas.new().paint(world)))
			preview.show()
			start.disabled = false
			message.text = "%d towns     •     %d realms     •     %d rivers" % [world.towns.size(), options.realms, world.rivers.size()]
			return
		problem = "Too little open ground. Reduce terrain or change the seed."
	start.disabled = true
	message.text = problem
	preview.hide()

func _start() -> void:
	if not start.disabled:
		seed_input.release_focus()
		started.emit(preview.region, preview.paper)
