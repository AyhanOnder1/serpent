extends Node

var can_pause = true
var scores: int = 0
var lives = 3
var current_level = 1
var move_speed = 0.15
var mobile_mode = false

signal damage_taken

func add_score(points: int):
	scores += points
	score_updated.emit(scores)

func reset_game() -> void:
	scores = 0
	score_updated.emit(scores)
	lives = 3
	lives_updated.emit(lives)
	if LifeLost.playing:
		LifeLost.stop()
	

func lose_life():
	if lives > 0:
		lives -= 1
		lives_updated.emit(lives)
		
		if lives <= 0:
			game_over.emit("No lives left")
	if lives > -1:
		lives_updated.emit(lives)
		damage_taken.emit()

signal snake_moved(position)
signal snake_hit_tail
signal snake_hit_wall
signal snake_ate_fruit
signal snake_got_key
signal game_started
signal game_over(reason)
signal score_updated(new_score)
signal lives_updated(new_lives)
signal timer_updated(time_left)
