extends Control

@onready var battle_log: RichTextLabel = $MarginContainer/VBoxContainer/BattleLog
@onready var action_fight: Button = $MarginContainer/VBoxContainer/Buttons/FightButton
@onready var action_capture: Button = $MarginContainer/VBoxContainer/Buttons/CaptureButton
@onready var action_heal: Button = $MarginContainer/VBoxContainer/Buttons/HealButton
@onready var action_run: Button = $MarginContainer/VBoxContainer/Buttons/RunButton

var player_creature: Dictionary
var enemy_creature: Dictionary

func _ready() -> void:
	player_creature = GameState.party[0]
	enemy_creature = GameState.world_flags.get("pending_enemy", {})
	if enemy_creature.is_empty():
		enemy_creature = DataDB.create_creature_instance("eclimon_010_buzzlet", 3)
	action_fight.pressed.connect(_on_fight_pressed)
	action_capture.pressed.connect(_on_capture_pressed)
	action_heal.pressed.connect(_on_heal_pressed)
	action_run.pressed.connect(_on_run_pressed)
	_log("Um %s selvagem apareceu!" % enemy_creature.get("eclimon_id", "desconhecido"))

func _on_fight_pressed() -> void:
	var move_slot := player_creature.get("moves", [])[0]
	var move_data := DataDB.get_move(move_slot.get("move_id", ""))
	var damage := _calculate_damage(player_creature, enemy_creature, move_data)
	enemy_creature["current_hp"] = max(0, int(enemy_creature.get("current_hp", 1)) - damage)
	_log("Você usou %s e causou %d de dano." % [move_data.get("move_id", "ataque"), damage])
	if int(enemy_creature.get("current_hp", 0)) <= 0:
		_log("Inimigo derrotado!")
		_finish_battle(true)
		return
	_enemy_turn()

func _on_capture_pressed() -> void:
	if int(GameState.inventory.get("item_basic_capsule", 0)) <= 0:
		_log("Sem cápsulas!")
		return
	GameState.inventory["item_basic_capsule"] = int(GameState.inventory.get("item_basic_capsule", 0)) - 1
	var success := _capture_check(enemy_creature, 1.0)
	if success:
		_log("Captura bem-sucedida!")
		GameState.eclipedia_captured[enemy_creature.get("eclimon_id", "")] = true
		GameState.add_creature_instance(enemy_creature)
		_finish_battle(true)
		return
	_log("A criatura escapou!")
	_enemy_turn()

func _on_heal_pressed() -> void:
	if int(GameState.inventory.get("item_small_potion", 0)) <= 0:
		_log("Sem poções!")
		return
	GameState.inventory["item_small_potion"] = int(GameState.inventory.get("item_small_potion", 0)) - 1
	player_creature["current_hp"] = min(player_creature.get("max_hp", 20), int(player_creature.get("current_hp", 1)) + 20)
	_log("Você curou seu Eclimon.")
	_enemy_turn()

func _on_run_pressed() -> void:
	_log("Você fugiu.")
	_finish_battle(false)

func _enemy_turn() -> void:
	if int(enemy_creature.get("current_hp", 0)) <= 0:
		return
	var move_slot := enemy_creature.get("moves", [])[0]
	var move_data := DataDB.get_move(move_slot.get("move_id", ""))
	var damage := _calculate_damage(enemy_creature, player_creature, move_data)
	player_creature["current_hp"] = max(0, int(player_creature.get("current_hp", 1)) - damage)
	_log("Inimigo usou %s e causou %d de dano." % [move_data.get("move_id", "ataque"), damage])
	if int(player_creature.get("current_hp", 0)) <= 0:
		_log("Seu Eclimon foi derrotado!")
		_finish_battle(false)

func _calculate_damage(attacker: Dictionary, defender: Dictionary, move_data: Dictionary) -> int:
	var level := int(attacker.get("level", 1))
	var power := int(move_data.get("power", 35))
	var attack_stat := 10 + level * 2
	var defense_stat := 10 + int(defender.get("level", 1)) * 2
	var base := (((2.0 * level / 5.0 + 2.0) * power * attack_stat / max(1, defense_stat)) / 50.0) + 2.0
	var random_mod := lerp(0.85, 1.0, RngService.randf())
	return max(1, int(base * random_mod))

func _capture_check(target: Dictionary, ball_bonus: float) -> bool:
	var species := DataDB.get_eclimon(target.get("eclimon_id", ""))
	var catch_rate := float(species.get("catch_rate", 45))
	var max_hp := max(1.0, float(target.get("max_hp", 1)))
	var current_hp := max(1.0, float(target.get("current_hp", 1)))
	var a := ((3.0 * max_hp - 2.0 * current_hp) / (3.0 * max_hp)) * catch_rate * ball_bonus
	var chance := clamp(a / 255.0, 0.02, 0.95)
	return RngService.randf() <= chance

func _finish_battle(_won: bool) -> void:
	GameState.world_flags.erase("pending_enemy")
	SceneRouter.goto_map(GameState.current_map_id, GameState.current_spawn_id)

func _log(message: String) -> void:
	battle_log.append_text("%s\n" % message)
