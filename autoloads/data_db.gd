extends Node

const DATA_FILES := {
	"type_chart": "res://data/type_chart.json",
	"moves": "res://data/moves.json",
	"eclimons": "res://data/eclimons.json",
	"items": "res://data/items.json",
	"trainers": "res://data/trainers.json",
	"encounter_tables": "res://data/encounter_tables.json",
	"maps_index": "res://data/maps_index.json"
}

var raw_data: Dictionary = {}
var move_by_id: Dictionary = {}
var eclimon_by_id: Dictionary = {}
var item_by_id: Dictionary = {}
var trainer_by_id: Dictionary = {}
var encounter_table_by_id: Dictionary = {}
var map_by_id: Dictionary = {}

func _ready() -> void:
	var load_result := load_all()
	if not load_result:
		push_error("DataDB failed to load JSON data.")

func load_all() -> bool:
	raw_data.clear()
	for key in DATA_FILES.keys():
		var parsed := _read_json(DATA_FILES[key])
		if parsed == null:
			return false
		raw_data[key] = parsed
	var valid := _validate_core()
	if not valid:
		return false
	_build_indexes()
	return true

func _read_json(path: String):
	if not FileAccess.file_exists(path):
		push_error("Missing data file: %s" % path)
		return null
	var file := FileAccess.open(path, FileAccess.READ)
	var text := file.get_as_text()
	var parser := JSON.new()
	var error := parser.parse(text)
	if error != OK:
		push_error("JSON parse error in %s at line %d: %s" % [path, parser.get_error_line(), parser.get_error_message()])
		return null
	return parser.data

func _validate_core() -> bool:
	return _validate_unique_ids(raw_data.get("moves", []), "move_id") \
		and _validate_unique_ids(raw_data.get("eclimons", []), "eclimon_id") \
		and _validate_unique_ids(raw_data.get("items", []), "item_id") \
		and _validate_unique_ids(raw_data.get("trainers", []), "trainer_id") \
		and _validate_unique_ids(raw_data.get("encounter_tables", []), "encounter_table_id") \
		and _validate_unique_ids(raw_data.get("maps_index", []), "map_id")

func _validate_unique_ids(collection: Array, field_name: String) -> bool:
	var seen := {}
	for entry in collection:
		var id_value := str(entry.get(field_name, ""))
		if id_value.is_empty():
			push_error("Missing %s in collection." % field_name)
			return false
		if seen.has(id_value):
			push_error("Duplicate %s: %s" % [field_name, id_value])
			return false
		seen[id_value] = true
	return true

func _build_indexes() -> void:
	move_by_id = _to_index(raw_data.get("moves", []), "move_id")
	eclimon_by_id = _to_index(raw_data.get("eclimons", []), "eclimon_id")
	item_by_id = _to_index(raw_data.get("items", []), "item_id")
	trainer_by_id = _to_index(raw_data.get("trainers", []), "trainer_id")
	encounter_table_by_id = _to_index(raw_data.get("encounter_tables", []), "encounter_table_id")
	map_by_id = _to_index(raw_data.get("maps_index", []), "map_id")

func _to_index(collection: Array, id_field: String) -> Dictionary:
	var output := {}
	for entry in collection:
		output[entry[id_field]] = entry
	return output

func get_move(move_id: String) -> Dictionary:
	return move_by_id.get(move_id, {})

func get_eclimon(eclimon_id: String) -> Dictionary:
	return eclimon_by_id.get(eclimon_id, {})

func get_item(item_id: String) -> Dictionary:
	return item_by_id.get(item_id, {})

func get_encounter_table(encounter_table_id: String) -> Dictionary:
	return encounter_table_by_id.get(encounter_table_id, {})

func get_map(map_id: String) -> Dictionary:
	return map_by_id.get(map_id, {})

func create_creature_instance(eclimon_id: String, level: int) -> Dictionary:
	var species := get_eclimon(eclimon_id)
	if species.is_empty():
		return {}
	var base_stats := species.get("base_stats", {})
	var max_hp := int(base_stats.get("hp", 10)) + level * 2
	var moves := _get_moves_for_level(species, level)
	return {
		"instance_id": "%s_%d" % [eclimon_id, Time.get_unix_time_from_system()],
		"eclimon_id": eclimon_id,
		"level": level,
		"exp": 0,
		"status": "none",
		"max_hp": max_hp,
		"current_hp": max_hp,
		"moves": moves
	}

func _get_moves_for_level(species: Dictionary, level: int) -> Array:
	var learned_moves: Array = []
	for entry in species.get("learnset_level", []):
		if int(entry.get("level", 999)) <= level:
			learned_moves.append({
				"move_id": entry.get("move_id"),
				"current_pp": int(get_move(entry.get("move_id", "")).get("pp", 10))
			})
	if learned_moves.size() > 4:
		learned_moves = learned_moves.slice(learned_moves.size() - 4, learned_moves.size())
	return learned_moves
