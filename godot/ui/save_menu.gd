extends CenterContainer

signal closed
signal save_requested(copy: bool)
signal load_requested(slot: int, auto: bool)
const Ui = preload("res://ui/theme.gd")
const Store = preload("res://world/save_store.gd")

var back: Button
var save: Button
var copy: Button
var heading: Label
var note: Label
var rows: VBoxContainer
var scroll: ScrollContainer

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Ui.SLATE)

func _ready() -> void:
	var frame := Ui.panel(self, Ui.NIGHT, 24)
	frame.custom_minimum_size = Vector2(920, 606)
	var body := Ui.column(frame, 16)
	var top := Ui.row(body)
	var title := Ui.column(top, 3)
	Ui.grow(title)
	Ui.label(title, "BRASS STANDARD    /    CAMPAIGN", 15, Ui.GOLD)
	heading = Ui.label(title, "Load game", 28)
	back = Ui.button(top, "Back", func(): closed.emit())
	var actions := Ui.row(body)
	save = Ui.button(actions, "Save", func(): save_requested.emit(false), true)
	copy = Ui.button(actions, "Save As", func(): save_requested.emit(true))
	note = Ui.label(actions, "", 17, Ui.MUTED)
	Ui.grow(note)
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	Ui.label(body, "LOAD A CHECKPOINT", 16, Ui.GOLD)
	scroll = ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.follow_focus = true
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body.add_child(scroll)
	rows = Ui.column(scroll, 8)
	Ui.grow(rows)
	hide()

func open(store: Store, slot: int, message := "") -> void:
	heading.text = "Campaign %d" % slot if slot else "Load game"
	save.visible = slot > 0
	copy.visible = slot > 0
	note.text = "Loading always pauses the clock."
	if slot:
		note.text = "Save updates this campaign. Save As starts an independent copy."
	if message:
		note.text = message
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	for entry in store.entries():
		var caption := "Campaign %d   /   %s     ·     %s" % [
			entry.slot, "Auto" if entry.auto else "Manual", entry.summary]
		var button := Ui.button(rows, caption, load_requested.emit.bind(entry.slot, entry.auto))
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", 17)
	if rows.get_child_count() == 0:
		Ui.label(rows, "No checkpoints yet.", 19, Ui.MUTED)
	show()
	scroll.scroll_vertical = 0
	if slot:
		save.grab_focus()
	elif rows.get_child(0) is Button:
		rows.get_child(0).grab_focus()
	else:
		back.grab_focus()
