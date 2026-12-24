extends SceneTree

const Drill = preload("res://battle/drill.gd")
const Formation = Drill.Formation
const HOME := Vector2(295, 400)
const BEYOND := Vector2(92, 400)
var failures := 0

func check(ok: bool, what: String) -> void:
	if not ok:
		push_error(what)
		failures += 1

func _initialize() -> void:
	layout()
	orders()
	impact()
	timing()
	if failures == 0:
		print("P4A formation, charge, withdrawal, recovery and time checks passed.")
	quit(int(failures > 0))

func layout() -> void:
	var d := Drill.new()
	var f := d.line(0, Vector2(290, 240), Vector2(290, 576))
	check(f.facing == Vector2.RIGHT and f.files == 24 and f.ranks() == 2, "Frontage and facing")
	check(f.spread == 1 and f.slots.size() == 48, "Close ranks first")
	check(d.line(1, Vector2(790, 500), Vector2(790, 362)).facing == Vector2.LEFT, "Reverse drag")
	var wide := d.line(0, Vector2(20, 100), Vector2(1060, 100))
	check(wide.files == 48 and wide.spread == Formation.MAX_SPREAD, "Spacing cap")
	check(d.place(0, f), "Valid deployment")
	check(not d.place(1, d.destination(1, f.center)), "Reject overlap")
	d.toggle()
	d.place(0, d.destination(0, Vector2(500, 400)))
	d.advance(1.5)
	check(d.units[0].shape.center.x > 320, "Infantry march")
	d.reset()
	check(d.deploying and d.paused and d.ticks == 0, "Reset time and mode")
	check(d.units[0].shape.center == f.center and d.units[0].shape.files == 24, "Restore last deployment")
	check(d.units[1].bodies.size() == 12, "Cavalry count")

func charge(files: int, attack := false) -> Drill:
	var d := Drill.new()
	d.place(0, Formation.new(false, HOME, Vector2.RIGHT, files))
	d.toggle()
	d.place(1, d.destination(1, HOME if attack else BEYOND), attack)
	return d

func orders() -> void:
	var ride := charge(24)
	var attack := charge(24, true)
	for d in [ride, attack]:
		d.advance(3.35)
		check(d.units[1].driving and d.units[0].engaged, "Both orders can break through")
		check(d.units[0].error > 5 and d.units[0].shape.center.x < HOME.x, "Local and collective impact")
	check(ride.units[1].bodies == attack.units[1].bodies, "First pass uses identical physics")
	ride.advance(6)
	check(ride.units[1].shape.center.is_equal_approx(BEYOND) and ride.hits == 1, "Ground destination")
	check(ride.units[0].braced() and ride.units[0].shape.center == HOME, "Foot recovers after passage")
	attack.advance(1.1)
	check(attack.units[1].shape.center.x < HOME.x and not attack.units[1].engaged, "Clear target")
	check(absf(attack.units[1].shape.facing.y) > 0.4, "Attack wheels back")
	attack.advance(2)
	check(attack.hits >= 2, "Automatic return to contact")

func impact() -> void:
	var d := charge(12, true)
	d.advance(4)
	var foot := d.units[0]
	var horse := d.units[1]
	check(foot.engaged and horse.blocked and not horse.driving, "Four braced ranks hold")
	check(foot.shape.center.x < HOME.x and foot.goal.center == HOME, "Displacement preserves order")
	check(foot.error > 1, "Local disruption")
	d.place(1, d.destination(1, Vector2(815, 400)))
	d.advance(7)
	check(foot.braced() and foot.shape.center == HOME and horse.state() == "Ready", "Withdraw and reform")
	horse.bodies[0] = foot.bodies[0]
	d.advance(Drill.STEP)
	check(not foot.engaged and not horse.engaged, "One rider cannot pin the line")
	d.advance(4)
	check(horse.error < 1, "Straggler rejoins")
	var late := charge(12)
	late.advance(2.6)
	late.place(0, late.destination(0, HOME + Vector2(6, 0)))
	late.advance(0.65)
	check(late.units[1].driving, "Same ranks hit before bracing")
	var light := charge(24)
	light.rules.cavalry_mass = 1.5
	light.advance(3.35)
	check(light.units[1].blocked and not light.units[1].driving, "Less mass can stop the charge")
	var slow := charge(24)
	slow.rules.gallop_speed = 115
	slow.advance(5)
	check(slow.units[1].blocked and not slow.units[1].driving, "Speed affects penetration")
	var flank := Drill.new()
	flank.place(1, Formation.new(true, Vector2(350, 120), Vector2.DOWN, 6))
	flank.toggle()
	flank.place(1, flank.destination(1, Vector2(350, 730)))
	flank.advance(3)
	check(flank.units[0].engaged and flank.impact.contains("open"), "Flank engages whole unit without frontal brace")

func timing() -> void:
	var reference := charge(24)
	reference.advance(3.3)
	for rate in 3:
		var d := charge(24)
		d.advance(2.8)
		d.rate = rate
		d.advance(0.5 / Drill.RATES[rate])
		check(d.ticks == reference.ticks and d.impact == reference.impact, "Contact timing")
		for i in 2:
			check(d.units[i].bodies == reference.units[i].bodies, "Same tick positions at rate %d" % rate)
	var d := Drill.new()
	d.toggle()
	d.advance(1)
	d.toggle()
	d.place(0, d.destination(0, Vector2(315, 400)))
	d.place(1, d.destination(1, HOME), true)
	d.place(1, d.destination(1, BEYOND))
	d.advance(15)
	check(d.units[0].braced() and d.ticks == 60 and not d.units[1].attack, "Paused orders have no physical effect")
	d.toggle()
	d.advance(Drill.STEP)
	check(not d.units[0].braced() and d.units[1].goal.center == BEYOND, "Latest orders on resume")
