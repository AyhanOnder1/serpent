extends TextureButton

@onready var audio_stream_player: AudioStreamPlayer = $"../AudioStreamPlayer"
func _on_pressed() -> void:
	audio_stream_player.play()
	await audio_stream_player.finished
	var sw_result: Dictionary = await SilentWolf.Scores.get_scores().sw_get_scores_complete
	get_tree().change_scene_to_file("res://addons/silent_wolf/Scores/Leaderboard.tscn")
	Events.reset_game()
