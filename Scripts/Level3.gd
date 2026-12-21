extends Node2D

@onready var snake_head = $SnakeHead
@onready var score_label = $UICanvas/UIContainer/MainUI/ScoreBox/ScoreLabel
@onready var fruit_scene = preload("res://Scenes/Fruit.tscn")
@onready var key_scene = preload("res://Scenes/KeyLevel3.tscn")
@onready var poison_apple_scene = preload("res://Scenes/PoisonApple.tscn")

@export var fruit_count = 1

var fruits = []
var poison_apples = []
var key_instance = null
var time_left = 20
var game_timer
var game_active = true
var game_paused = false
var PLAY_AREA_WIDTH = 640
var PLAY_AREA_HEIGHT = 480
var PLAY_AREA_LEFT = -320
var PLAY_AREA_TOP = -240
var GRID_SIZE = 40

var max_poison_apples = 3
var respawning_from_poison = false

func _ready():
	$SpaceGuide.z_index = 103
	$PauseButton.z_index = 103
	$CanvasGroup.z_index = 103
	$CanvasLayer/PauseMenu/Label.z_index = 103
	if Events.mobile_mode == true:
		$CanvasGroup.show()
		$SpaceGuide.hide()
		Events.move_speed = 0.15
	else:
		Events.move_speed = 0.095
	MenuMusic.stop()
	$TextureRect.z_index = -1
	$TileMap.z_index = 102
	$CanvasLayer/PauseMenu.z_index = 103
	$CanvasLayer/PauseMenu/LineEdit.z_index = 106
	$"Key Behaviour".z_index = 102.4
	$"Key Behaviour/KeyLabel".z_index = 102.4
	$"Key Behaviour/KeyLabel2".z_index = 102.4
	$CanvasGroup.z_index = 102.45
	spawn_key()
	
	Events.snake_hit_tail.connect(_on_snake_hit_tail)
	Events.snake_hit_wall.connect(_on_snake_hit_wall)
	Events.lives_updated.connect(_on_lives_updated)
	Events.score_updated.connect(_on_score_updated)
	Events.snake_got_key.connect(_on_snake_got_key)
	Events.damage_taken.connect(_on_damage_taken)
	update_score_display()
	
	$UICanvas/UIContainer/MainUI/TimerBox/TimerLabel.text = str(time_left) + " s"
	game_timer = Timer.new()
	game_timer.wait_time = 1.0
	game_timer.timeout.connect(_on_timer_tick)
	add_child(game_timer)
	game_timer.start()
	
	await get_tree().create_timer(0.5).timeout
	force_add_initial_tails()
	snake_head.start_moving()
	await get_tree().create_timer(0.5).timeout
	spawn_poison_apples()
	spawn_fruits()

func _on_damage_taken():
	if not respawning_from_poison:
		respawning_from_poison = true
		show_damage_popup()
		LifeLost.play()
		await get_tree().create_timer(0.01).timeout
		respawn_snake()
		respawning_from_poison = false

func show_damage_popup():
	var damage_label = Label.new()
	damage_label.text = "-1 HP"
	damage_label.add_theme_font_size_override("font_size", 36)
	damage_label.add_theme_color_override("font_color", Color.RED)
	add_child(damage_label)
	damage_label.global_position = snake_head.position - Vector2(0, 50)
	damage_label.z_index = 105
	
	var tween = create_tween()
	tween.tween_property(damage_label, "position:y", damage_label.position.y - 60, 0.8)
	tween.parallel().tween_property(damage_label, "modulate:a", 0, 0.8)
	tween.finished.connect(func():
		if is_instance_valid(damage_label):
			damage_label.queue_free()
	)

func force_add_initial_tails():
	for tail in snake_head.tail_segments:
		if tail and is_instance_valid(tail):
			tail.queue_free()
	snake_head.tail_segments.clear()
	
	var tail1 = snake_head.grow()
	var tail2 = snake_head.grow()
	var start_position = Vector2(0, 0)
	if tail1:
		tail1.position = start_position - Vector2.RIGHT * 40
	if tail2:
		tail2.position = start_position - Vector2.RIGHT * 80

func _on_snake_hit_tail():
	if game_paused:
		return
	respawn_snake()

func _on_snake_hit_wall():
	if game_paused:
		return
	respawn_snake()

func _on_lives_updated(new_lives):
	if new_lives <= 0:
		game_over("No lives left")

func _on_score_updated(new_score):
	update_score_display()

func _on_snake_got_key():
	if not game_active or game_paused:
		return
	get_tree().paused = true
	Events.can_pause = false
	game_active = false
	KeyPickUp.play()
	snake_head.stop_moving()
	game_timer.stop()
	$GameWin.play()
	if Events.mobile_mode == false:
		$CanvasLayer/PauseMenu/ScoreLabel1.text = str(Events.scores)
		$CanvasLayer/PauseMenu/HeartLabel.text = str(Events.lives) + "x"
		$CanvasLayer/PauseMenu.show()
		$CanvasLayer/PauseMenu/Panel.show()
		$CanvasLayer/PauseMenu/VictoryLabel.show()
		$CanvasLayer/PauseMenu/LineEdit.show()
		$CanvasLayer/PauseMenu/Skip.show()
		$CanvasLayer/PauseMenu/Submit.show()
		$CanvasLayer/PauseMenu/ScoreLabel1.show()
		$CanvasLayer/PauseMenu/HeartFinal.show()
		$CanvasLayer/PauseMenu/ScoreFinal.show()
		$CanvasLayer/PauseMenu/ScoreIcon.show()
		$CanvasLayer/PauseMenu/HeartIcon.show()
		$CanvasLayer/PauseMenu/HeartLabel.show()
	else:
		$CanvasLayer/PauseMenu/ScoreLabel1.text = str(Events.scores)
		$CanvasLayer/PauseMenu/HeartLabel.text = str(Events.lives) + "x"
		$CanvasLayer/PauseMenu.show()
		$CanvasLayer/PauseMenu/VictoryLabel.show()
		$CanvasLayer/PauseMenu/ScoreLabel1.show()
		$CanvasLayer/PauseMenu/HeartFinal.show()
		$CanvasLayer/PauseMenu/ScoreFinal.show()
		$CanvasLayer/PauseMenu/ScoreIcon.show()
		$CanvasLayer/PauseMenu/HeartIcon.show()
		$CanvasLayer/PauseMenu/HeartLabel.show()

func update_score_display():
	if score_label:
		score_label.text = str(Events.scores)

func respawn_snake():
	snake_head.stop_moving()
	await get_tree().create_timer(0.5).timeout
	var start_position = Vector2(-100,-20)
	snake_head.position = start_position
	snake_head.direction = Vector2.RIGHT
	snake_head.next_direction = Vector2.RIGHT
	for i in range(snake_head.tail_segments.size()):
		var tail = snake_head.tail_segments[i]
		if tail:
			tail.position = start_position - Vector2.RIGHT * 40 * (i + 1)
	await get_tree().create_timer(0.5).timeout
	snake_head.start_moving()

func game_over(reason: String):
	if not game_active:
		return
	game_active = false
	await get_tree().create_timer(0.4).timeout
	Events.can_pause = false
	get_tree().paused = true
	$CanvasLayer/PauseMenu.show()
	$CanvasLayer/PauseMenu/GameOverLabel.show()
	Gos.play()

func _on_timer_tick():
	if not game_active or game_paused:
		return
	time_left -= 1
	$UICanvas/UIContainer/MainUI/TimerBox/TimerLabel.text = str(time_left) + " s"
	if time_left == 15:
		$UICanvas/UIContainer/MainUI/TimerBox/TimerLabel.add_theme_color_override("font_color", Color.YELLOW)
	if time_left == 11:
		$"10Seconds".play()
	if time_left == 10:
		$UICanvas/UIContainer/MainUI/TimerBox/TimerLabel.add_theme_color_override("font_color", Color.ORANGE)
	if time_left <= 5:
		$UICanvas/UIContainer/MainUI/TimerBox/TimerLabel.add_theme_color_override("font_color", Color.RED)
	if time_left <= 0:
		$UICanvas/UIContainer/MainUI/TimerBox/TimerLabel.text = "0 s"
		game_over("Time's up!")

func spawn_fruits():
	for fruit in fruits:
		if is_instance_valid(fruit):
			fruit.queue_free()
	fruits.clear()
	spawn_single_fruit()

func spawn_single_fruit():
	var fruit = fruit_scene.instantiate()
	add_child(fruit)
	var max_attempts = 30
	var attempts = 0
	while attempts < max_attempts:
		var grid_x = randi_range(0, 15)
		var grid_y = randi_range(0, 11)
		var pixel_x = PLAY_AREA_LEFT + (grid_x * GRID_SIZE) + (GRID_SIZE / 2)
		var pixel_y = PLAY_AREA_TOP + (grid_y * GRID_SIZE) + (GRID_SIZE / 2)
		var candidate_position = Vector2(pixel_x, pixel_y)
		if not is_position_occupied(candidate_position):
			fruit.position = candidate_position
			fruits.append(fruit)
			return
		attempts += 1
	var fallback_positions = [Vector2(0,0), Vector2(-160,0), Vector2(160,0), Vector2(0,-120), Vector2(0,120)]
	for pos in fallback_positions:
		if not is_position_occupied(pos):
			fruit.position = pos
			fruits.append(fruit)
			return
	fruit.position = Vector2(0,0)
	fruits.append(fruit)

func spawn_poison_apples():
	for poison in poison_apples:
		if is_instance_valid(poison):
			poison.queue_free()
	poison_apples.clear()
	for i in range(max_poison_apples):
		spawn_single_poison_apple()

func spawn_single_poison_apple():
	var poison_apple = poison_apple_scene.instantiate()
	add_child(poison_apple)
	var max_attempts = 30
	var attempts = 0
	while attempts < max_attempts:
		var grid_x = randi_range(0, 15)
		var grid_y = randi_range(0, 11)
		var pixel_x = PLAY_AREA_LEFT + (grid_x * GRID_SIZE) + (GRID_SIZE / 2)
		var pixel_y = PLAY_AREA_TOP + (grid_y * GRID_SIZE) + (GRID_SIZE / 2)
		var candidate_position = Vector2(pixel_x, pixel_y)
		if not is_position_occupied(candidate_position):
			poison_apple.position = candidate_position
			poison_apples.append(poison_apple)
			return
		attempts += 1
	var fallback_positions = [Vector2(-240,-180), Vector2(240,180), Vector2(-240,180), Vector2(240,-180)]
	for pos in fallback_positions:
		if not is_position_occupied(pos):
			poison_apple.position = pos
			poison_apples.append(poison_apple)
			return
	poison_apple.position = Vector2(PLAY_AREA_LEFT + 80, PLAY_AREA_TOP + 80)
	poison_apples.append(poison_apple)

func is_position_occupied(check_position: Vector2) -> bool:
	var min_distance = 20
	if snake_head.is_position_blocked(check_position):
		return true
	if snake_head.position.distance_to(check_position) < min_distance:
		return true
	for tail in snake_head.tail_segments:
		if tail and is_instance_valid(tail):
			if tail.position.distance_to(check_position) < min_distance:
				return true
	if key_instance and is_instance_valid(key_instance):
		if key_instance.position.distance_to(check_position) < min_distance:
			return true
	for fruit in fruits:
		if is_instance_valid(fruit):
			if fruit.position.distance_to(check_position) < min_distance:
				return true
	for poison in poison_apples:
		if is_instance_valid(poison):
			if poison.position.distance_to(check_position) < min_distance:
				return true
	return false

func spawn_key():
	if key_instance and is_instance_valid(key_instance):
		key_instance.queue_free()
	var max_attempts = 20
	var attempts = 0
	while attempts < max_attempts:
		var grid_x = randi_range(0, 15)
		var grid_y = randi_range(0, 11)
		var pixel_x = PLAY_AREA_LEFT + (grid_x * GRID_SIZE) + (GRID_SIZE / 2)
		var pixel_y = PLAY_AREA_TOP + (grid_y * GRID_SIZE) + (GRID_SIZE / 2)
		var candidate_position = Vector2(pixel_x, pixel_y)
		if not is_position_occupied(candidate_position):
			key_instance = key_scene.instantiate()
			add_child(key_instance)
			key_instance.position = candidate_position
			return
		attempts += 1
	key_instance = key_scene.instantiate()
	add_child(key_instance)
	key_instance.position = Vector2(0,0)

func has_apple_or_snake_at_position(check_position: Vector2) -> bool:
	for fruit in fruits:
		if is_instance_valid(fruit) and fruit.position.distance_to(check_position) < 20:
			return true
	for poison in poison_apples:
		if is_instance_valid(poison) and poison.position.distance_to(check_position) < 20:
			return true
	if snake_head.position.distance_to(check_position) < 20:
		return true
	for tail in snake_head.tail_segments:
		if tail and is_instance_valid(tail) and tail.position.distance_to(check_position) < 20:
			return true
	return false

func get_random_safe_position() -> Vector2:
	var attempts = 0
	while attempts < 30:
		var grid_x = randi_range(0, 15)
		var grid_y = randi_range(0, 11)
		var pixel_x = PLAY_AREA_LEFT + (grid_x * GRID_SIZE) + (GRID_SIZE / 2)
		var pixel_y = PLAY_AREA_TOP + (grid_y * GRID_SIZE) + (GRID_SIZE / 2)
		var candidate = Vector2(pixel_x, pixel_y)
		if not snake_head.is_position_blocked(candidate) and not has_apple_or_snake_at_position(candidate):
			return candidate
		attempts += 1
	return Vector2(0,0)
