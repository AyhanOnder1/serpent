extends Area2D

@export var score_value = 10
@onready var animated_sprite = $AnimatedSprite2D
@onready var score_label_template = $ScoreLabel
@onready var Crunch = $Crunch

func _ready():
	collision_layer = 1
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	
	animated_sprite.scale = Vector2(0.3, 0.3)
	var tween_spawn = create_tween()
	tween_spawn.tween_property(animated_sprite, "scale", Vector2(0.826, 0.816), 0.3).set_trans(Tween.TRANS_BOUNCE)

func _on_body_entered(body):
	if body.is_in_group("snake_head"):
		set_collision_layer(0)
		set_collision_mask(0)
		Crunch.play()
		Events.add_score(score_value)
		Events.snake_ate_fruit.emit()
		
		var level1 = get_parent()
		if level1 and level1.has_method("spawn_single_fruit"):
			level1.spawn_single_fruit()
		
		create_score_popup()
		await play_collection_animation()
		queue_free()

func play_collection_animation():
	var tween = create_tween()
	tween.tween_property(animated_sprite, "scale", Vector2(1.5, 1.5), 0.15).set_trans(Tween.TRANS_BACK)
	tween.parallel().tween_property(animated_sprite, "rotation_degrees", animated_sprite.rotation_degrees + 360, 0.25)
	tween.tween_property(animated_sprite, "scale", Vector2(0, 0), 0.2)
	tween.parallel().tween_property(animated_sprite, "modulate", Color(1, 1, 1, 0), 0.2)
	await tween.finished

func create_score_popup():
	var parent = get_parent()
	if not parent:
		return
	
	var score_label = score_label_template
	score_label.text = "+" + str(score_value)
	score_label.add_theme_font_size_override("font_size", 24)
	score_label.add_theme_color_override("font_color", Color.YELLOW)
	
	parent.add_child(score_label)
	score_label.global_position = global_position - Vector2(0, 20)
	score_label.z_index = 101
	
	var popup_tween = create_tween()
	popup_tween.tween_property(score_label, "position:y", score_label.position.y - 40, 0.6)
	popup_tween.parallel().tween_property(score_label, "modulate:a", 0, 0.6)
	
	popup_tween.finished.connect(
		func():
			if is_instance_valid(score_label):
				score_label.hide()
				score_label.queue_free()
	)
