extends CharacterBody2D

@export var move_speed: float = 70.0

func _physics_process(_delta: float) -> void:
	var direction := Vector2(
		Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left"),
		Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
	).normalized()
	velocity = direction * move_speed
	move_and_slide()
	GameState.player_position = global_position
