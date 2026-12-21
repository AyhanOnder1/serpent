extends Area2D

@onready var animated_sprite = $AnimatedSprite2D

var move_timer = 0.0
var move_interval = 0.5
var current_direction = Vector2.RIGHT
var grid_size = 40
var is_moving = true
var direction_change_timer = 3.0
var direction_change_interval = 3.0
var should_change_randomly = false

func _ready():
	collision_layer = 1
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	if animated_sprite:
		animated_sprite.rotation_degrees = 0
	pick_random_direction()

func _process(delta):
	if not is_moving:
		return
	move_timer -= delta
	if move_timer <= 0:
		try_move()
		move_timer = move_interval
	direction_change_timer -= delta
	if direction_change_timer <= 0:
		should_change_randomly = true
		direction_change_timer = direction_change_interval

func pick_random_direction():
	var directions = [Vector2.RIGHT, Vector2.LEFT, Vector2.DOWN, Vector2.UP]
	current_direction = directions[randi() % directions.size()]

func try_move():
	if should_change_randomly:
		pick_random_direction()
		should_change_randomly = false
	
	var next_position = position + (current_direction * grid_size)
	var level = get_parent()
	if not level:
		return
	var has_wall = false
	var has_obstacle = false
	
	if level.has_node("SnakeHead"):
		var snake_head = level.get_node("SnakeHead")
		if snake_head.has_method("is_position_blocked"):
			has_wall = snake_head.is_position_blocked(next_position)
	
	if level.has_method("has_apple_or_snake_at_position"):
		has_obstacle = level.has_apple_or_snake_at_position(next_position)
	
	if has_wall:
		bounce_from_wall()
	elif has_obstacle:
		teleport_to_safe_position()
	else:
		position = next_position

func bounce_from_wall():
	current_direction = -current_direction
	move_timer = 0

func teleport_to_safe_position():
	var level = get_parent()
	if level and level.has_method("get_random_safe_position"):
		var new_pos = level.get_random_safe_position()
		var tween = create_tween()
		tween.tween_property(animated_sprite, "modulate", Color(1, 1, 1, 0.3), 0.1)
		tween.tween_callback(func(): 
			position = new_pos
		)
		tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.1)

func _on_body_entered(body):
	if body.is_in_group("snake_head"):
		is_moving = false
		var tween = create_tween()
		tween.tween_property(animated_sprite, "scale", Vector2(1.5, 1.5), 0.2)
		tween.tween_property(animated_sprite, "scale", Vector2(0, 0), 0.2)
		tween.parallel().tween_property(animated_sprite, "modulate", Color(1, 1, 1, 0), 0.2)
		
		await tween.finished
		Events.snake_got_key.emit()
		queue_free()
