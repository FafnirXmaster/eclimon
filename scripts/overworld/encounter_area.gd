extends Area2D

@export var step_probability := 0.12

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node) -> void:
	if body.name != "Player":
		return
	if RngService.randf() > step_probability:
		return
	var map_data := DataDB.get_map(GameState.current_map_id)
	var encounter_table_id := str(map_data.get("encounter_table_id", ""))
	var table := DataDB.get_encounter_table(encounter_table_id)
	if table.is_empty():
		return
	var slot := RngService.weighted_pick(table.get("slots", []))
	if slot.is_empty():
		return
	var level := RngService.randi_range_inclusive(int(slot.get("min_level", 1)), int(slot.get("max_level", 1)))
	var enemy := DataDB.create_creature_instance(slot.get("eclimon_id", ""), level)
	if enemy.is_empty():
		return
	GameState.eclipedia_seen[enemy.get("eclimon_id", "")] = true
	SceneRouter.goto_battle(enemy)
