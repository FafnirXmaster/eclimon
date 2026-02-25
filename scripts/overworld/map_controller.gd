extends Node2D

@onready var player: CharacterBody2D = $Player

func _ready() -> void:
	if GameState.player_position != Vector2.ZERO:
		player.global_position = GameState.player_position
