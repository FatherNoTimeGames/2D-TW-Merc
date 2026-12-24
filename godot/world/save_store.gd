extends RefCounted

# Each numbered timeline has a manual file and an independent rolling autosave.
const Save = preload("res://world/campaign_save.gd")
const FOLDER := "user://campaigns"
var folder: String

func _init(directory := FOLDER) -> void:
	folder = directory

func _path(slot: int, auto: bool) -> String:
	return folder.path_join("%d.%s" % [slot, "auto" if auto else "manual"])

func _files() -> PackedStringArray:
	if not DirAccess.dir_exists_absolute(folder):
		return []
	return DirAccess.get_files_at(folder)

func next_slot() -> int:
	var highest := 0
	for file in _files():
		highest = maxi(highest, file.get_basename().to_int())
	return highest + 1

func write(slot: int, auto: bool, data: Dictionary) -> Error:
	var err := DirAccess.make_dir_recursive_absolute(folder)
	if err != OK:
		return err
	var path := _path(slot, auto)
	var tmp := path + ".tmp"
	var file := FileAccess.open(tmp, FileAccess.WRITE)
	if not file:
		return FileAccess.get_open_error()
	var bytes := var_to_bytes(data)
	file.store_32(hash(bytes))
	var stored := file.store_buffer(bytes)
	file.flush()
	err = file.get_error()
	file.close()
	if not stored or err != OK:
		DirAccess.remove_absolute(tmp)
		return ERR_FILE_CANT_WRITE
	# Replace the previous checkpoint only after the complete write succeeds.
	return DirAccess.rename_absolute(tmp, path)

func read(slot: int, auto: bool) -> Dictionary:
	var file := FileAccess.open(_path(slot, auto), FileAccess.READ)
	if not file or file.get_length() <= 4:
		return {}
	var checksum := file.get_32()
	var bytes := file.get_buffer(file.get_length() - 4)
	if hash(bytes) != checksum:
		return {}
	var data = bytes_to_var(bytes)
	if not data is Dictionary or data.get("format") != Save.FORMAT:
		return {}
	return data

func entries() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for file in _files():
		if file.get_extension() not in ["auto", "manual"]:
			continue
		var slot := file.get_basename().to_int()
		var auto := file.get_extension() == "auto"
		if slot <= 0 or _path(slot, auto).get_file() != file:
			continue
		var data := read(slot, auto)
		var summary := "Damaged or incompatible save"
		if data.has_all(["date", "time", "place", "options"]):
			summary = "%s     ·     Seed %d\n%s     ·     %s" % [
				data.place, data.options.world_seed, data.date, data.time]
		rows.append({"slot": slot, "auto": auto, "summary": summary,
			"modified": FileAccess.get_modified_time(_path(slot, auto))})
	rows.sort_custom(func(a, b): return a.modified > b.modified)
	return rows
