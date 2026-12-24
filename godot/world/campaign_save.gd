extends RefCounted

# Only data crosses the save boundary. Rebuild the static map with its original
# generator and keep the exact ordered legs, including the partly traveled one.
const Trip = preload("res://world/company_trip.gd")
const Generator = preload("res://world/generator.gd")
const Settings = preload("res://world/settings.gd")
const FORMAT := 1
const OPTIONS := ["generator_version", "world_seed", "size_id", "realms",
	"mountains", "forest", "wetlands", "drylands", "eligible"]

static func capture(trip: Trip, speed: int) -> Dictionary:
	var options := {}
	for key in OPTIONS:
		options[key] = trip.region.settings.get(key)
	var owners := PackedInt32Array()
	for town in trip.region.towns:
		owners.append(town.realm)
	var costs := {}
	for prop in trip.rules.get_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and prop.type == TYPE_FLOAT:
			costs[prop.name] = trip.rules.get(prop.name)
	var route := []
	for leg in trip.steps:
		route.append([leg.end, leg.cell, leg.minutes])
	var clock := trip.clock
	var place := "Open ground"
	if trip.inside >= 0:
		place = trip.region.towns[trip.inside].title
	elif trip.bound_for >= 0:
		place = "To " + trip.region.towns[trip.bound_for].title
	elif not route.is_empty():
		place = "On the road"
	return {
		"format": FORMAT, "options": options, "owners": owners,
		"date": clock.date(trip.elapsed), "time": clock.time(trip.elapsed), "place": place,
		"calendar": Vector3i(clock.days_per_week, clock.weeks_per_month, clock.months_per_year),
		"elapsed": trip.elapsed, "speed": speed, "affinity": trip.profile,
		"costs": costs, "pace": trip.path.pace, "point": trip.point,
		"inside": trip.inside, "bound_for": trip.bound_for, "route": route,
		"leg_start": trip.leg_start, "spent": trip.spent, "remaining": trip.remaining
	}

static func restore(data: Dictionary) -> Trip:
	if data.get("format") != FORMAT or not data.has_all(["options", "owners", "calendar",
			"elapsed", "speed", "affinity", "costs", "pace", "point", "inside", "bound_for",
			"route", "leg_start", "spent", "remaining"]):
		return null
	if not data.options.has_all(OPTIONS) or data.options.generator_version != Settings.VERSION:
		return null
	var settings := Settings.new()
	for key in OPTIONS:
		settings.set(key, data.options[key])
	var region := Generator.new().generate(settings)
	if region == null or data.owners.size() != region.towns.size():
		return null
	for i in region.towns.size():
		var owner: int = data.owners[i]
		if owner < 0 or owner >= settings.realms:
			return null
		region.towns[i].realm = owner
	var costs := Trip.Rules.new()
	for prop in costs.get_property_list():
		if prop.usage & PROPERTY_USAGE_SCRIPT_VARIABLE and prop.type == TYPE_FLOAT:
			if data.costs.get(prop.name, 0) < 1.0:
				return null
			costs.set(prop.name, data.costs[prop.name])
	var cal: Vector3i = data.calendar
	if cal.x < 1 or cal.y < 1 or cal.z < 1 or data.pace <= 0 or data.elapsed < 0:
		return null
	if data.affinity < 0 or data.affinity >= Trip.PROFILES.size():
		return null
	var trip := Trip.new(region, data.pace, costs, data.affinity)
	trip.clock.days_per_week = cal.x
	trip.clock.weeks_per_month = cal.y
	trip.clock.months_per_year = cal.z
	trip.clock.elapsed = data.elapsed
	trip.point = data.point
	trip.inside = data.inside
	trip.bound_for = data.bound_for
	for id in [trip.inside, trip.bound_for]:
		if id < Trip.OUTSIDE or id >= region.towns.size():
			return null
	if trip.inside >= 0 and (not data.route.is_empty() or trip.point != Vector2(region.towns[trip.inside].pos)):
		return null
	trip.leg_start = data.leg_start
	trip.spent = data.spent
	trip.remaining = data.remaining
	for leg in data.route:
		if leg.size() != 3 or leg[2] <= 0 or not region.bounds.has_point(leg[1]):
			return null
		trip.steps.append(Trip.Path.Leg.new(leg[0], leg[1], leg[2]))
	if trip.bound_for >= 0 and (trip.steps.is_empty() or trip.destination() != Vector2(region.towns[trip.bound_for].pos)):
		return null
	return trip
