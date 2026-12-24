extends Resource

## Minutes relative to a road. Keep every cost at least 1 so the grid's
## shortest-distance estimate stays a lower bound on actual travel time.
@export_group("Cross-country")
@export_range(1.0, 8.0, 0.05) var plains := 1.6
@export_range(1.0, 8.0, 0.05) var forest := 2.8
@export_range(1.0, 8.0, 0.05) var mountain := 4.0
@export_range(1.0, 8.0, 0.05) var ford := 5.5
@export_range(1.0, 8.0, 0.05) var hills := 2.1
@export_range(1.0, 8.0, 0.05) var mountain_pass := 1.85
@export_range(1.0, 8.0, 0.05) var marsh := 3.6
@export_range(1.0, 8.0, 0.05) var swamp := 4.6
@export_range(1.0, 8.0, 0.05) var desert := 2.5
@export_range(1.0, 8.0, 0.05) var badlands := 3.25
@export_range(1.0, 8.0, 0.05) var familiar := 1.25

@export_group("Trails")
@export_range(1.0, 8.0, 0.05) var ordinary_trail := 1.75
@export_range(1.0, 8.0, 0.05) var familiar_trail := 1.05
