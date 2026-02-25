extends Node

func goto_map(map_id: String, spawn_id: String = "start") -> void:
	var map_data := DataDB.get_map(map_id)
	if map_data.is_empty():
		push_error("Unknown map_id: %s" % map_id)
		return
	GameState.current_map_id = map_id
	GameState.current_spawn_id = spawn_id
	get_tree().change_scene_to_file(str(map_data.get("scene_path")))

func goto_battle(enemy_instance: Dictionary) -> void:
	GameState.world_flags["pending_enemy"] = enemy_instance
	get_tree().change_scene_to_file("res://scenes/battle/BattleScene.tscn")
