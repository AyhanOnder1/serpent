extends Control

@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

var player_name
var score = Events.scores


func _on_submit_pressed() -> void:
	audio_stream_player.play()
	await audio_stream_player.finished
	if $LineEdit.text != "":
		player_name = $LineEdit.text
		score = Events.scores
		SilentWolf.Scores.save_score(player_name, score)
		$Skip.hide()
		$Submit.hide()
		$LineEdit.hide()
		$Panel.hide()
		$Label.show()
		await get_tree().create_timer(3.0).timeout
		$Label.hide()

func _on_skip_pressed() -> void:
	audio_stream_player.play()
	await audio_stream_player.finished
	$Skip.hide()
	$Submit.hide()
	$LineEdit.hide()
	$Panel.hide()
	
func resume():
	get_tree().paused = false
	hide()  

func pause():
	get_tree().paused = true
	show()  

func _process(delta):
	if Input.is_action_just_pressed("Space") and Events.can_pause:
		if get_tree().paused:
			resume()
		else:
			pause()
	if Input.is_action_just_pressed("Enter"):
		_on_submit_pressed()

func _on_resume_pressed() -> void:
	if LifeLost.playing:
		LifeLost.stop()
	audio_stream_player.play()
	await audio_stream_player.finished
	resume()

func _on_restart_pressed() -> void:
	audio_stream_player.play()
	await audio_stream_player.finished
	Events.can_pause = true
	get_tree().paused = false 
	Events.reset_game()
	get_tree().change_scene_to_file("res://Scenes/pass_lvl_1.tscn")

func _on_menu_pressed() -> void:
	audio_stream_player.play()
	await audio_stream_player.finished
	Events.can_pause = true
	get_tree().paused = false
	Events.reset_game()
	MenuMusic.play()
	get_tree().change_scene_to_file("res://Scenes/MainMenu.tscn")



func _on_pause_button_pressed() -> void:
	pause()
