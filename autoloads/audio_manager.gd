extends Node

var current_bgm: AudioStreamPlayer

func _ready() -> void:
	current_bgm = AudioStreamPlayer.new()
	current_bgm.bus = "BGM"
	add_child(current_bgm)

func play_bgm(stream: AudioStream) -> void:
	if stream == null:
		return
	current_bgm.stream = stream
	current_bgm.play()

func stop_bgm() -> void:
	current_bgm.stop()
