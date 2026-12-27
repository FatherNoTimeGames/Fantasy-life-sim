extends Resource
## Provisional settings for O2b.1.2. Prices and wages are whole coins.
@export_group("Local production")
@export_range(2,5) var grain_price := 3
@export_range(3,10) var loaf_price := 6
@export_range(4,14) var base_wage := 9
@export_range(1,4) var solo_batch := 2
@export_range(0,4) var shift_bonus := 2
@export_range(4,16) var grain_bin := 10
@export_group("Route")
@export_range(2,10) var interval := 3
@export_range(1,40) var capacity := 14
@export_range(0,300) var purse := 100
@export_range(0,15) var grain_demand := 5
@export_range(0,15) var bread_demand := 7
@export_range(0,100) var import_chance := 25
@export_group("Judgment")
@export_range(0.0,1.0,0.05) var intention_weight := 0.5
@export_range(0.0,4.0,0.25) var local_preference := 2.0
