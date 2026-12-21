extends Area2D

@onready var animated_sprite = $AnimatedSprite2D

var move_speed = 270
var current_direction = Vector2.RIGHT
var direction_timer = 0.0
var direction_interval = 2
var rotation_speed = 180
var screen_left = -360
var screen_right = 360
var screen_top = -280
var screen_bottom = 280
var margin = 20

var blue_tint = Color(0.4, 0.8, 1.0)

func _ready():
	collision_layer = 1
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	current_direction = get_random_direction()
	direction_timer = direction_interval
	animated_sprite.modulate = blue_tint

func _process(delta):
	direction_timer -= delta
	if direction_timer <= 0:
		current_direction = get_random_direction()
		direction_timer = randf_range(0.8, 1.5)
	
	var move_distance = move_speed * delta
	
	if check_collision_along_path(move_distance):
		current_direction = get_random_direction()
		position += current_direction * move_distance
	else:
		position += current_direction * move_distance
	
	animated_sprite.rotation_degrees += rotation_speed * delta
	check_obstacle_collision()
	check_and_bounce_edges()

func check_collision_along_path(move_distance: float) -> bool:
	var level = get_parent()
	if not level or not level.has_node("TileMap"):
		return false
	
	var tilemap = level.get_node("TileMap")
	var steps = 5
	var step_size = move_distance / steps
	
	for i in range(1, steps + 1):
		var check_point = position + (current_direction * step_size * i)
		var tile_pos = tilemap.local_to_map(check_point)
		if tilemap.get_cell_source_id(0, tile_pos) != -1:
			return true
	
	return false

func check_obstacle_collision():
	var level = get_parent()
	if not level:
		return
	
	if level.has_method("has_apple_or_snake_at_position"):
		var steps = 3
		var step_size = 20
		
		for i in range(1, steps + 1):
			var check_point = position + (current_direction * step_size * i)
			if level.has_apple_or_snake_at_position(check_point):
				teleport_to_safe_position()
				return

func teleport_to_safe_position():
	var level = get_parent()
	if level and level.has_method("get_random_safe_position"):
		var new_pos = level.get_random_safe_position()
		var tween = create_tween()
		tween.tween_property(animated_sprite, "modulate:a", 0.3, 0.1)
		tween.tween_callback(func(): 
			position = new_pos
		)
		tween.tween_property(animated_sprite, "modulate:a", 1.0, 0.1)
		current_direction = get_random_direction()

func check_and_bounce_edges():
	if position.x < screen_left + margin:
		current_direction.x *= -1
		current_direction = current_direction.normalized()
		position.x = screen_left + margin + 5
	elif position.x > screen_right - margin:
		current_direction.x *= -1
		current_direction = current_direction.normalized()
		position.x = screen_right - margin - 5
	
	if position.y < screen_top + margin:
		current_direction.y *= -1
		current_direction = current_direction.normalized()
		position.y = screen_top + margin + 5
	elif position.y > screen_bottom - margin:
		current_direction.y *= -1
		current_direction = current_direction.normalized()
		position.y = screen_bottom - margin - 5

func get_random_direction() -> Vector2:
	var angle = randf_range(0, 2 * PI)
	return Vector2(cos(angle), sin(angle)).normalized()

func _on_body_entered(body):
	if body.is_in_group("snake_head"):
		set_process(false)
		var tween = create_tween()
		tween.tween_property(animated_sprite, "scale", Vector2(1.8, 1.8), 0.25)
		tween.parallel().tween_property(animated_sprite, "rotation_degrees", animated_sprite.rotation_degrees + 360, 0.25)
		tween.tween_property(animated_sprite, "scale", Vector2(0, 0), 0.25)
		tween.parallel().tween_property(animated_sprite, "modulate:a", 0, 0.25)
		await tween.finished
		Events.snake_got_key.emit()
		queue_free()
