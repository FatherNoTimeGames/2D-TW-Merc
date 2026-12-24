extends PanelContainer

# This panel only reads the trip. The sample roster never enters the simulation.
signal closed
signal local_info
const Ui = preload("res://ui/theme.gd")
const Trip = preload("res://world/company_trip.gd")
const Region = preload("res://world/region.gd")
enum { NONE, TOWN, LOCAL, CHARACTER, ARMY, INVENTORY, CONTROLS }

var page := NONE
var back: Button
var info: Button
var body: VBoxContainer
var kicker: Label

func _ready() -> void:
	custom_minimum_size.x = 444
	var frame := Ui.box(Ui.NIGHT, Ui.EDGE, 0)
	frame.set_content_margin_all(16)
	add_theme_stylebox_override("panel", frame)
	var layout := Ui.column(self, 16)
	var header := Ui.row(layout)
	kicker = Ui.label(header, "", 16, Ui.GOLD)
	Ui.grow(kicker)
	back = Ui.button(header, "Back", func(): closed.emit())
	body = Ui.column(layout, 12)
	body.size_flags_vertical = SIZE_EXPAND_FILL
	info = Ui.button(layout, "Local information", func(): local_info.emit())
	hide()

func close() -> void:
	page = NONE
	hide()

func open(next: int, trip: Trip, icons: Dictionary) -> void:
	page = next
	for child in body.get_children():
		body.remove_child(child)
		child.queue_free()
	info.visible = page == TOWN
	kicker.text = "COMPANY    /    SAMPLE"
	match page:
		TOWN, LOCAL:
			_settlement(trip, icons)
		CHARACTER:
			var affinity: String = Trip.PROFILES[trip.profile]
			_portrait(icons.traveler, "Company captain", "Commander")
			_line("Terrain affinity", affinity)
			_line("Road speed", "Full")
			var surfaces := PackedStringArray()
			for terrain in Trip.EXPERTISE[trip.profile]:
				surfaces.append(Region.TERRAIN[terrain].to_lower())
			_note("Faster across %s and the trails there. Your route accounts for this affinity." % ", ".join(surfaces))
			_note("Choose a different affinity in world setup for the next trip.")
		ARMY:
			Ui.label(body, "Regiments", 29)
			var cards := Ui.row(body)
			cards.add_theme_constant_override("separation", 6)
			_card(cards, "Pikes", 38, 40, "Veteran", "Pike", 24, Color("ce904c"))
			_card(cards, "Bows", 24, 30, "Trained", "Longbow", 16, Color("74b39b"))
			_card(cards, "Riders", 12, 12, "Regular", "Lance", 28, Color("91a9d4"))
			_line("74 troops", "68 gold / day")
			_note("Sample upkeep only. No wages are deducted.")
		INVENTORY:
			Ui.label(body, "Inventory", 29)
			_line("Equipment", "Mail shirt   × 1")
			_line("Provisions", "Grain   × 12")
			_line("Provisions", "Smoked fish   × 6")
			_line("Trade cargo", "Wool   × 4")
			_note("Sample load. Goods stay unchanged during the trip.")
		CONTROLS:
			kicker.text = "FIELD GUIDE"
			Ui.label(body, "Map controls", 29)
			_note("Click or tap a town or the ground to travel. Drag to pan. Pinch or scroll to zoom.")
			_line("Map / buttons", "Tab   /   Y")
			_line("Aim", "Arrows   /   Left stick")
			_line("Pan", "WASD   /   Right stick")
			_line("Town", "Q · E   /   LB · RB")
			_line("Zoom", "− · +   /   LT · RT")
			_line("Select", "Enter   /   A")
			_line("Wait / pause / resume", "Space   /   X")
			_line("Back or cancel", "Esc   /   B")
	show()

func _settlement(trip: Trip, icons: Dictionary) -> void:
	var town: Dictionary = trip.region.towns[trip.inside]
	var seat: Dictionary = trip.region.towns[town.realm]
	var flag: String = Region.FLAGS[town.realm]
	kicker.text = "SETTLEMENT" if page == TOWN else "LOCAL INFORMATION"
	_portrait(icons[flag], town.title, "Realm seat" if town.capital else "Town")
	_line("Owner", seat.title)
	_line("People", town.people)
	if page == TOWN:
		_note("Your company is inside. Choose a destination on the map to leave.")
	else:
		_line("Ground", trip.region.describe(town.pos))
		_note("The flag shows the current owner. Borders and services are still to come.")

func _portrait(texture: Texture2D, title: String, caption: String) -> void:
	var row := Ui.row(Ui.panel(body, Ui.SLATE, 12))
	var image := TextureRect.new()
	image.texture = texture
	image.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	image.custom_minimum_size = Vector2(95, 95)
	row.add_child(image)
	var text := Ui.column(row, 4)
	Ui.grow(text)
	text.alignment = BoxContainer.ALIGNMENT_CENTER
	Ui.label(text, title, 26)
	Ui.label(text, caption, 18, Ui.MUTED)

func _note(copy: String) -> void:
	var label := Ui.label(body, copy, 18, Ui.MUTED)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

func _line(left: String, right: String) -> void:
	var row := Ui.row(body)
	Ui.grow(Ui.label(row, left, 18, Ui.MUTED))
	Ui.label(row, right, 18)

func _card(parent: Control, title: String, count: int, total: int, rank: String, weapon: String, wage: int, color: Color) -> void:
	var box := Ui.panel(parent, Ui.SLATE, 6)
	Ui.grow(box)
	var card := Ui.column(box, 8)
	var badge := Control.new()
	badge.custom_minimum_size.y = 74
	badge.mouse_filter = MOUSE_FILTER_IGNORE
	badge.draw.connect(_badge.bind(badge, weapon, color))
	card.add_child(badge)
	Ui.label(card, title, 22)
	Ui.label(card, "%d / %d" % [count, total], 18)
	var strength := ProgressBar.new()
	strength.show_percentage = false
	strength.ratio = float(count) / total
	strength.custom_minimum_size.y = 8
	strength.add_theme_stylebox_override("background", Ui.box(Ui.NIGHT))
	strength.add_theme_stylebox_override("fill", Ui.box(color))
	card.add_child(strength)
	Ui.label(card, rank, 16, Ui.MUTED)
	Ui.label(card, weapon, 16)
	Ui.label(card, "%d g / day" % wage, 16, Ui.GOLD)

# These are UI symbols for sample cards. No regiment art or unit data is required.
func _badge(canvas: Control, weapon: String, color: Color) -> void:
	canvas.draw_set_transform(Vector2(floorf(canvas.size.x / 2), 0))
	canvas.draw_colored_polygon(PackedVector2Array([
		Vector2(-30, 0), Vector2(30, 0), Vector2(30, 57), Vector2(0, 73), Vector2(-30, 57)
	]), color.darkened(0.56))
	canvas.draw_rect(Rect2(-30, 0, 60, 5), color)
	if weapon == "Longbow":
		canvas.draw_arc(Vector2(-16, 35), 22, -PI / 2, PI / 2, 12, Ui.CREAM, 3)
		canvas.draw_line(Vector2(-16, 13), Vector2(-16, 57), color, 2)
		canvas.draw_line(Vector2(-21, 35), Vector2(18, 35), Ui.CREAM, 3)
		canvas.draw_colored_polygon(PackedVector2Array([Vector2(22, 35), Vector2(12, 29), Vector2(12, 41)]), Ui.CREAM)
	else:
		for x in ([-12, 0, 12] if weapon == "Pike" else [-9]):
			canvas.draw_line(Vector2(x, 21), Vector2(x, 56), Ui.CREAM, 3)
			canvas.draw_colored_polygon(PackedVector2Array([
				Vector2(x, 10), Vector2(x + 5, 23), Vector2(x - 5, 23)
			]), Ui.CREAM)
		if weapon == "Lance":
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(-7, 22), Vector2(24, 29), Vector2(-7, 40)]), color)
