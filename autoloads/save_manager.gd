extends Node

const SAVE_PATH := "user://save_slot_01.json"

func save_game() -> bool:
	var payload := GameState.to_save_payload()
	var json_text := JSON.stringify(payload)
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_error("Cannot open save file for writing.")
		return false
	file.store_string(json_text)
	return true

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parser := JSON.new()
	if parser.parse(file.get_as_text()) != OK:
		push_error("Save parse error")
		return false
	var payload: Dictionary = parser.data
	GameState.load_from_payload(_migrate_if_needed(payload))
	return true

func _migrate_if_needed(payload: Dictionary) -> Dictionary:
	var version := int(payload.get("save_version", 0))
	if version <= 0:
		payload["save_version"] = GameState.SAVE_VERSION
	return payload
