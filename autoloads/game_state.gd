extends Node

const SAVE_VERSION := 1
const PARTY_LIMIT := 6

var current_map_id: String = "map_town01"
var current_spawn_id: String = "start"
var player_position: Vector2 = Vector2.ZERO
var world_flags: Dictionary = {}
var inventory: Dictionary = {}
var party: Array[Dictionary] = []
var storage: Array[Dictionary] = []
var eclipedia_seen: Dictionary = {}
var eclipedia_captured: Dictionary = {}

func reset_runtime_state() -> void:
	current_map_id = "map_town01"
	current_spawn_id = "start"
	player_position = Vector2.ZERO
	world_flags.clear()
	inventory = {
		"item_basic_capsule": 5,
		"item_small_potion": 3
	}
	party.clear()
	storage.clear()
	eclipedia_seen.clear()
	eclipedia_captured.clear()

func to_save_payload() -> Dictionary:
	return {
		"save_version": SAVE_VERSION,
		"current_map_id": current_map_id,
		"current_spawn_id": current_spawn_id,
		"player_position": {"x": player_position.x, "y": player_position.y},
		"world_flags": world_flags.duplicate(true),
		"inventory": inventory.duplicate(true),
		"party": party.duplicate(true),
		"storage": storage.duplicate(true),
		"eclipedia_seen": eclipedia_seen.duplicate(true),
		"eclipedia_captured": eclipedia_captured.duplicate(true)
	}

func load_from_payload(payload: Dictionary) -> void:
	current_map_id = payload.get("current_map_id", "map_town01")
	current_spawn_id = payload.get("current_spawn_id", "start")
	var pos := payload.get("player_position", {"x": 0, "y": 0})
	player_position = Vector2(float(pos.get("x", 0)), float(pos.get("y", 0)))
	world_flags = payload.get("world_flags", {}).duplicate(true)
	inventory = payload.get("inventory", {}).duplicate(true)
	party = payload.get("party", []).duplicate(true)
	storage = payload.get("storage", []).duplicate(true)
	eclipedia_seen = payload.get("eclipedia_seen", {}).duplicate(true)
	eclipedia_captured = payload.get("eclipedia_captured", {}).duplicate(true)

func add_creature_instance(instance_data: Dictionary) -> void:
	if party.size() < PARTY_LIMIT:
		party.append(instance_data)
		return
	storage.append(instance_data)
