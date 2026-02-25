extends Node

func give_item(item_id: String, amount: int = 1) -> void:
	GameState.inventory[item_id] = int(GameState.inventory.get(item_id, 0)) + amount

func heal_party() -> void:
	for creature in GameState.party:
		creature["current_hp"] = creature.get("max_hp", creature.get("current_hp", 1))
		for move_slot in creature.get("moves", []):
			var move_data := DataDB.get_move(move_slot.get("move_id", ""))
			move_slot["current_pp"] = int(move_data.get("pp", 10))

func force_encounter(eclimon_id: String, level: int) -> void:
	var enemy := DataDB.create_creature_instance(eclimon_id, level)
	if enemy.is_empty():
		return
	SceneRouter.goto_battle(enemy)
