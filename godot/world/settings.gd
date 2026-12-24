extends RefCounted

const VERSION := 2
const SIZES := [Vector2i(92, 56), Vector2i(112, 68), Vector2i(136, 82)]
const PEOPLES := ["Human", "Dwarf", "Elf", "Orc", "Goblin", "Ratfolk"]
const MAX_REALMS := 6

var generator_version := VERSION
var world_seed := 53
var size_id := 1
var realms := 3
var mountains := 1.0
var forest := 1.0
var wetlands := 1.0
var drylands := 1.0
var eligible := PEOPLES.duplicate()

func problem() -> String:
	if world_seed < 0 or world_seed > 999999999:
		return "Enter a seed from 0 to 999999999."
	if size_id < 0 or size_id >= SIZES.size() or realms < 2 or realms > MAX_REALMS:
		return "Choose a map size and 2–6 starting realms."
	if eligible.is_empty():
		return "Allow at least one people for the starting realms."
	for level in [mountains, forest, wetlands, drylands]:
		if level < 0 or level > 2:
			return "Choose terrain coverage."
	return ""
