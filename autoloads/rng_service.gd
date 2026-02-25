extends Node

var _rng := RandomNumberGenerator.new()
var seed_value: int = 1337

func _ready() -> void:
	set_seed(seed_value)

func set_seed(value: int) -> void:
	seed_value = value
	_rng.seed = value

func randi_range_inclusive(min_value: int, max_value: int) -> int:
	return _rng.randi_range(min_value, max_value)

func randf() -> float:
	return _rng.randf()

func weighted_pick(slots: Array) -> Dictionary:
	var total_weight := 0
	for slot in slots:
		total_weight += int(slot.get("weight", 0))
	if total_weight <= 0:
		return {}
	var roll := _rng.randi_range(1, total_weight)
	var running := 0
	for slot in slots:
		running += int(slot.get("weight", 0))
		if roll <= running:
			return slot
	return slots[-1]
