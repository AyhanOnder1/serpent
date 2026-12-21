extends TextureButton

@onready var audio_stream_player: AudioStreamPlayer = $"../AudioStreamPlayer"
func _on_pressed() -> void:
	audio_stream_player.play()
	await audio_stream_player.finished
	get_tree().change_scene_to_file("res://Scenes/how_to_play.tscn")
	Events.reset_game()
