extends Button

@onready var audio_stream_player: AudioStreamPlayer = $"../AudioStreamPlayer"

func _on_pressed() -> void:
	audio_stream_player.play()
	await audio_stream_player.finished
	Events.reset_game()
	Events.mobile_mode = false 
	get_tree().change_scene_to_file("res://Scenes/pass_lvl_1.tscn")
