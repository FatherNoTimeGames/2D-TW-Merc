extends RefCounted

# One timeline in fractional campaign minutes. Round only for the HUD and ETA.
const DAY := 24 * 60
const START := 8 * 60
var elapsed := 0.0
var days_per_week := 7
var weeks_per_month := 2
var months_per_year := 12

func day(at: float) -> int:
	return (START + roundi(at)) / DAY

func date(at: float) -> String:
	var days := day(at)
	var weeks := days / days_per_week
	var months := weeks / weeks_per_month
	return "Year %d   Month %d   Week %d   Day %d" % [
		1 + months / months_per_year, 1 + months % months_per_year,
		1 + weeks % weeks_per_month, 1 + days % days_per_week]

func time(at: float) -> String:
	var m := START + roundi(at)
	return "%02d:%02d" % [m / 60 % 24, m % 60]

func arrival(at: float) -> String:
	var later := day(at) - day(elapsed)
	return time(at) if later == 0 else "%s (+%dd)" % [time(at), later]
