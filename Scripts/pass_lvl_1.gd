extends Control

@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

func _ready() -> void:
	MenuMusic.stop()
	audio_stream_player.play()
	await audio_stream_player.finished
	get_tree().change_scene_to_file("res://Scenes/Level1.tscn")
