extends HBoxContainer

signal started(world, landscape)
signal canceled
signal load_requested
const Ui = preload("res://ui/theme.gd")
const Settings = preload("res://world/settings.gd")
const Generator = preload("res://world/generator.gd")
const Landscape = preload("res://view/landscape.gd")
const Chart = preload("res://ui/chart.gd")

var art: Landscape.Art
var detail := 2
var seed_input: LineEdit
var peoples: Array[CheckBox] = []
var sizes: OptionButton
var realms: HSlider
var mountains: HSlider
var forest: HSlider
var wetlands: HSlider
var drylands: HSlider
var message: Label
var preview: Chart
var start: Button
var back: Button
var load_game: Button
var debounce: Timer
var affinities: Array = []
var commander: OptionButton

func _ready() -> void:
	add_theme_constant_override("separation", 0)
	var panel := Ui.panel(self, Ui.NIGHT, 16)
	panel.custom_minimum_size.x = 436
	var form := Ui.column(panel, 6)
	Ui.label(form, "BRASS STANDARD    /    P2.4" if affinities.is_empty() else "BRASS STANDARD", 15, Ui.GOLD)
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
	var region_row := Ui.row(form)
	Ui.grow(Ui.label(region_row, "Region size", 18, Ui.MUTED))
	sizes = OptionButton.new()
	sizes.custom_minimum_size = Vector2(226, 50)
	region_row.add_child(sizes)
	for i in Settings.SIZES.size():
		var dims: Vector2i = Settings.SIZES[i]
		sizes.add_item("%s    %d × %d" % [["Small", "Medium", "Large"][i], dims.x, dims.y])
	sizes.select(1)
	sizes.item_selected.connect(func(_index): refresh())
	realms = _slider(form, "Starting realms", 2, Settings.MAX_REALMS, 3)
	mountains = _slider(form, "Mountains", 1, 9, 5)
	forest = _slider(form, "Forest cover", 1, 9, 5)
	wetlands = _slider(form, "Wetlands", 0, 8, 4)
	drylands = _slider(form, "Drylands", 0, 8, 4)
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
	if affinities.is_empty():
		Ui.label(head, "Flags mark starting realms", 16, Ui.MUTED)
	else:
		Ui.label(head, "Commander affinity", 17, Ui.MUTED)
		commander = OptionButton.new()
		commander.custom_minimum_size = Vector2(170, 50)
		for title in affinities:
			commander.add_item(title)
		head.add_child(commander)
		start.text = "Begin journey"
		load_game = Ui.button(actions, "Load", func(): load_requested.emit())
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

func _slider(parent: Node, title: String, low: int, high: int, initial: int) -> HSlider:
	var line := Ui.row(parent)
	Ui.grow(Ui.label(line, title, 18, Ui.MUTED))
	var slider := HSlider.new()
	slider.min_value = low
	slider.max_value = high
	slider.step = 1
	slider.value = initial
	slider.tick_count = high - low + 1
	slider.custom_minimum_size = Vector2(176, 50)
	line.add_child(slider)
	var value := Ui.label(line, str(initial), 18, Ui.GOLD)
	value.custom_minimum_size.x = 40
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	slider.value_changed.connect(func(number):
		value.text = "Off" if number == 0 else str(int(number))
		refresh()
	)
	return slider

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
	options.size_id = sizes.selected
	options.realms = int(realms.value)
	options.mountains = (mountains.value - 1) / 4.0
	options.forest = (forest.value - 1) / 4.0
	options.wetlands = wetlands.value / 4.0
	options.drylands = drylands.value / 4.0
	options.eligible.clear()
	for check in peoples:
		if check.button_pressed:
			options.eligible.append(check.text)
	var problem := options.problem()
	if problem.is_empty():
		var world := Generator.new().generate(options)
		if world != null:
			preview.display(world, Landscape.new(world, art, detail))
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
		started.emit(preview.region, preview.landscape)
