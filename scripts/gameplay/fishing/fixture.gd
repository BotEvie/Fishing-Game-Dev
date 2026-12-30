class_name FishingFixture
extends Resource

@export var species: Dictionary
@export var waters: Dictionary
@export var equipment: Dictionary
@export_enum("deploy", "bite") var charge_at: String = "deploy"
@export var cast_seconds := 0.6
@export var bite_seconds := 1.55
@export var wait_min := 2.4
@export var wait_max := 3.6
@export var tracking_start := 0.15
@export var tracking_width := 0.29
@export var tracking_speed := 1.8
@export var tracking_gain := 0.22
@export var tracking_loss := 0.105
@export var tracking_timeout := 20.0
@export var lap_seconds := 1.65
@export var arc_width := 0.23
@export var hit_gain := 0.25
@export var lap_limit := 6
@export var relaxed_total_seconds := 15.0
@export var fly_hook_seconds := 1.65
@export var fly_drift := 0.38
@export var fly_reel_drift := 0.85
@export var fly_penalty := 0.24
@export var fly_gain_factor := 1.2
@export var net_duration := 8.0
@export var net_deploy := 1.5
@export var net_retrieve := 1.35
@export var spear_window := 5.0

func eligible(method: String, water: String, tool: String, bait: String) -> bool:
	if not equipment.has(method) or not waters.has(water):
		return false
	var kit: Dictionary = equipment[method]
	if not method in waters[water].methods or kit.tool != tool or kit.bait != bait:
		return false
	var table: Dictionary = waters[water].weights
	if table.is_empty():
		return false
	for fish in table:
		if not species.has(fish) or table[fish] <= 0:
			return false
	return true

func select(water: String, rng: RandomNumberGenerator, available := {}) -> String:
	var table: Dictionary = waters[water].weights
	var total := 0.0
	for fish in table:
		if available.get(fish,1)>0:
			total += table[fish]
	if total<=0:
		return ""
	var roll := rng.randf() * total
	for fish in table:
		if available.get(fish,1)<=0:
			continue
		roll -= table[fish]
		if roll <= 0.0:
			return fish
	return ""
