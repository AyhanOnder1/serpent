extends CharacterBody2D

class_name SnakeHead

const GRID_SIZE = 40
var direction = Vector2.RIGHT
var next_direction = Vector2.RIGHT
var is_moving = false
var move_timer = 0.0

var tail_segments = []
@export var start_length = 0
@onready var tail_scene = preload("res://Scenes/SnakeTail.tscn")

@onready var tilemap = get_parent().get_node("TileMap")

func _ready():
	collision_layer = 2
	add_to_group("snake_head")
	init_tail()
	Events.snake_ate_fruit.connect(_on_snake_ate_fruit)

func _process(delta):
	if not is_moving:
		return
	handle_input()
	move_timer -= delta
	if move_timer <= 0:
		move_snake()
		move_timer = Events.move_speed


func handle_input():
	if Input.is_action_just_pressed("ui_right") and direction != Vector2.LEFT:
		next_direction = Vector2.RIGHT
	elif Input.is_action_just_pressed("ui_left") and direction != Vector2.RIGHT:
		next_direction = Vector2.LEFT
	elif Input.is_action_just_pressed("ui_down") and direction != Vector2.UP:
		next_direction = Vector2.DOWN
	elif Input.is_action_just_pressed("ui_up") and direction != Vector2.DOWN:
		next_direction = Vector2.UP

func move_snake():
	direction = next_direction
	var next_position = position + direction * GRID_SIZE
	if is_position_blocked(next_position):
		Events.snake_hit_wall.emit()
		Events.lose_life()
		return
	if is_tail_at_position(next_position):
		Events.snake_hit_tail.emit()
		Events.lose_life()
		return
	var previous_position = position
	position = next_position
	update_head_sprite()
	if tail_segments.size() > 0:
		for i in range(tail_segments.size() - 1, 0, -1):
			tail_segments[i].position = tail_segments[i - 1].position
		tail_segments[0].position = previous_position
	Events.snake_moved.emit(position)

func is_position_blocked(check_position: Vector2) -> bool:
	if not tilemap:
		return false
	var tile_pos = tilemap.local_to_map(check_position)
	return tilemap.get_cell_source_id(0, tile_pos) != -1

func is_tail_at_position(check_position: Vector2) -> bool:
	for tail in tail_segments:
		if tail and tail.position == check_position:
			return true
	return false

func update_head_sprite():
	var sprite = $Sprite2D
	match direction:
		Vector2.RIGHT:
			sprite.frame = 0
		Vector2.DOWN:
			sprite.frame = 1
		Vector2.LEFT:
			sprite.frame = 3
		Vector2.UP:
			sprite.frame = 2

func init_tail():
	for i in range(start_length - 1):
		add_tail_segment()
	for i in range(tail_segments.size()):
		tail_segments[i].position = position - direction * GRID_SIZE * (i + 1)

func add_tail_segment():
	var new_tail = tail_scene.instantiate()
	new_tail.position = Vector2(-100, -100)
	var parent = get_parent()
	if parent:
		parent.add_child(new_tail)
		tail_segments.append(new_tail)
		new_tail.name = "TailSegment_" + str(tail_segments.size())
	else:
		return null
	return new_tail

func start_moving():
	is_moving = true
	move_timer = Events.move_speed
	Events.game_started.emit()

func stop_moving():
	is_moving = false

func grow():
	var new_tail = add_tail_segment()
	if new_tail and tail_segments.size() > 1:
		new_tail.position = tail_segments[-2].position

func _on_snake_ate_fruit():
	grow()
	
