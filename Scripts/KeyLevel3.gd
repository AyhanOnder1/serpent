extends Area2D

@onready var animated_sprite = $AnimatedSprite2D

var teleport_timer = 0.1
var purple_tint = Color(0.8, 0.4, 1.0)

func _ready():
	collision_layer = 1
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	animated_sprite.modulate = purple_tint
	animated_sprite.rotation_degrees = 0
	play_spawn_animation()

func play_spawn_animation():
	animated_sprite.scale = Vector2(0.3, 0.3)
	animated_sprite.rotation_degrees = 0
	var tween_spawn = create_tween()
	tween_spawn.tween_property(animated_sprite, "scale", Vector2(1.0, 1.0), 0.3).set_trans(Tween.TRANS_BOUNCE)

func _process(delta):
	teleport_timer -= delta
	if teleport_timer <= 0:
		teleport_randomly()
		teleport_timer = randf_range(2.0, 4.0)

func teleport_randomly():
	$KeyTp.play()
	var level = get_parent()
	if level and level.has_method("get_random_safe_position"):
		var tween = create_tween()
		tween.tween_property(animated_sprite, "scale", Vector2(0.3, 0.3), 0.15)
		tween.parallel().tween_property(animated_sprite, "modulate:a", 0.3, 0.15)
		tween.parallel().tween_property(animated_sprite, "rotation_degrees", animated_sprite.rotation_degrees + 360, 0.3)
		tween.tween_callback(func():
			position = level.get_random_safe_position()
		)
		tween.tween_property(animated_sprite, "scale", Vector2(1.0, 1.0), 0.3).set_trans(Tween.TRANS_BOUNCE)
		tween.parallel().tween_property(animated_sprite, "modulate:a", 1.0, 0.2)
		tween.tween_callback(func():
			animated_sprite.rotation_degrees = fmod(animated_sprite.rotation_degrees, 360.0)
		)

func _on_body_entered(body):
	if body.is_in_group("snake_head"):
		set_process(false)
		var tween = create_tween()
		tween.tween_property(animated_sprite, "scale", Vector2(1.8, 1.8), 0.2)
		tween.parallel().tween_property(animated_sprite, "rotation_degrees", animated_sprite.rotation_degrees + 540, 0.3)
		tween.tween_property(animated_sprite, "scale", Vector2(0, 0), 0.2)
		tween.parallel().tween_property(animated_sprite, "modulate:a", 0, 0.2)
		await tween.finished
		Events.snake_got_key.emit()
		queue_free()
