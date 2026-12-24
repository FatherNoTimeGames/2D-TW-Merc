extends SceneTree

const Clock = preload("res://world/campaign_clock.gd")
const Save = preload("res://world/campaign_save.gd")
const Store = preload("res://world/save_store.gd")
const Trip = preload("res://world/company_trip.gd")
const Gen = preload("res://world/generator.gd")
const Settings = preload("res://world/settings.gd")
var failures := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		push_error(message)
		failures += 1

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var clock := Clock.new()
	check(clock.time(0) == "08:00", "Starting time")
	for pair in [[0, "1   Month 1   Week 1   Day 1"], [6, "1   Month 1   Week 1   Day 7"],
			[7, "1   Month 1   Week 2   Day 1"], [14, "1   Month 2   Week 1   Day 1"],
			[167, "1   Month 12   Week 2   Day 7"], [168, "2   Month 1   Week 1   Day 1"],
			[16800, "101   Month 1   Week 1   Day 1"]]:
		var at: int = pair[0] * Clock.DAY - Clock.START
		check(clock.date(at) == "Year " + pair[1] and clock.time(at) == "00:00", "Date at day %d" % pair[0])
	check(clock.arrival(970) == "00:10 (+1d)", "Midnight ETA")
	var settings := Settings.new()
	settings.world_seed = 199
	settings.mountains = 1.75
	settings.eligible = ["Dwarf", "Elf"]
	var world := Gen.new().generate(settings)
	var costs := Trip.Rules.new()
	costs.familiar = 1.4
	var trip := Trip.new(world, 7.5, costs, 2)
	trip.clock.weeks_per_month = 3
	var origin := trip.point
	trip.start_wait()
	trip.advance(17.75)
	check(trip.point == origin and trip.elapsed == 17.75, "Wait on open ground")
	check(trip.order_town(4) and not trip.waiting, "A valid order ends waiting")
	trip.advance(13.25)
	var owner: int = (world.towns[4].realm + 1) % settings.realms
	world.towns[4].realm = owner
	var store := Store.new("user://test-%d-%d" % [OS.get_process_id(), Time.get_ticks_usec()])
	var snapshot := Save.capture(trip, 2)
	check(store.write(1, false, snapshot) == OK, "Manual checkpoint")
	check(store.write(1, true, snapshot) == OK, "First auto")
	var clone := Save.restore(store.read(1, false))
	check(clone != null, "Load saved trip")
	if clone:
		check(not clone.moving and clone.bound_for == 4 and clone.point == trip.point, "Paused at exact point")
		check(clone.region.towns[4].realm == owner and clone.region.terrain == world.terrain, "Map and ownership")
		check(clone.region.settings.eligible == settings.eligible and clone.profile == 2, "Custom world")
		check(clone.clock.weeks_per_month == 3 and clone.rules.familiar == 1.4 and clone.path.pace == 7.5, "Saved tuning")
		check(clone.remaining == trip.remaining and clone.spent == trip.spent, "Partial leg preserved")
		clone.moving = true
		trip.advance(0.375)
		clone.advance(0.375)
		check(clone.point == trip.point and clone.remaining == trip.remaining, "Identical continuation")
		clone.advance(99999)
		check(clone.inside == 4 and is_equal_approx(clone.elapsed, trip.elapsed + trip.remaining), "No overshoot")
		clone.start_wait()
		clone.advance(Clock.DAY)
		check(clone.inside == 4 and not clone.moving and clone.waiting, "Wait in town")
		clone.region.towns[4].realm = (owner + 1) % settings.realms
		check(store.write(2, false, Save.capture(clone, 1)) == OK, "Copy")
		check(store.write(1, true, Save.capture(clone, 2)) == OK, "Replace auto")
		var original := Save.restore(store.read(1, false))
		check(original.region.towns[4].realm == owner and original.bound_for == 4, "Original unaffected")
		var second := Save.restore(store.read(2, false))
		check(second.inside == 4 and second.elapsed == clone.elapsed and not second.waiting, "Copy reloads paused")
		check(store.entries().size() == 3 and store.next_slot() == 3, "List and new slot")
		snapshot.options.generator_version += 1
		check(Save.restore(snapshot) == null, "Reject incompatible generator")
	var broken := FileAccess.open(store.folder.path_join("2.auto"), FileAccess.WRITE)
	broken.store_string("damaged")
	broken.close()
	check(store.read(2, true).is_empty(), "Reject damaged checkpoint")
	for file in DirAccess.get_files_at(store.folder):
		DirAccess.remove_absolute(store.folder.path_join(file))
	DirAccess.remove_absolute(store.folder)
	print("Calendar, waiting and independent campaign checkpoints • %d failures" % failures)
	quit(int(failures > 0))
