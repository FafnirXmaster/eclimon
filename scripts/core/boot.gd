extends Node

func _ready() -> void:
	if GameState.party.is_empty():
		GameState.reset_runtime_state()
		var starter := DataDB.create_creature_instance("eclimon_001_spriglow", 5)
		if not starter.is_empty():
			GameState.add_creature_instance(starter)
	SceneRouter.goto_map(GameState.current_map_id, GameState.current_spawn_id)
