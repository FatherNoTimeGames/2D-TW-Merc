extends Resource

@export_group("Movement")
@export_range(35, 150, 5) var march_speed := 80.0
@export_range(100, 360, 5) var gallop_speed := 220.0
@export_range(40, 300, 5) var acceleration := 115.0
@export_range(40, 220, 5) var turn_degrees := 115.0
@export_group("Impact")
## Rider and horse together, relative to one infantry model.
@export_range(1, 8, 0.1) var cavalry_mass := 4.0
## Seconds holding a settled line before it resists a frontal charge.
@export_range(0.1, 3, 0.05) var brace_delay := 0.7
@export_range(1, 4, 0.1) var brace_strength := 1.9
