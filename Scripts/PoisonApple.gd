extends Area2D

@onready var animated_sprite = $AnimatedSprite2D
@onready var Crunch = $Crunch

func _ready():
	collision_layer = 1
	collision_mask = 2
	body_entered.connect(_on_body_entered)
	animated_sprite.modulate = Color(0.6, 0.2, 0.8)
	create_poison_label()
	var base_scale = Vector2(0.7, 0.7)
	animated_sprite.scale = base_scale
	var pulse_tween = create_tween()
	pulse_tween.tween_property(animated_sprite, "scale", base_scale * 0.9, 0.4)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse_tween.tween_property(animated_sprite, "scale", base_scale * 1.1, 0.4)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	pulse_tween.set_loops()
	animated_sprite.scale = Vector2(0.3, 0.3)
	var tween_spawn = create_tween()
	tween_spawn.tween_property(animated_sprite, "scale", base_scale, 0.3)\
		.set_trans(Tween.TRANS_BOUNCE)

func create_poison_label():
	var poison_label = Label.new()
	poison_label.name = "PoisonLabel"
	poison_label.text = "POISONOUS"
	poison_label.add_theme_font_size_override("font_size", 12)
	poison_label.add_theme_color_override("font_color", Color(0.8, 0.3, 1.0))
	poison_label.add_theme_constant_override("outline_size", 1)
	poison_label.add_theme_color_override("font_outline_color", Color(0.1, 0, 0.2))
	poison_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	poison_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(poison_label)
	poison_label.position = Vector2(-35, -33)
	poison_label.z_index = 102.5
	poison_label.modulate.a = 0.9
	var float_tween = create_tween()
	float_tween.tween_property(poison_label, "position:y", poison_label.position.y - 5, 0.8)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	float_tween.tween_property(poison_label, "position:y", poison_label.position.y, 0.8)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	float_tween.set_loops()
	var fade_tween = create_tween()
	fade_tween.tween_property(poison_label, "modulate:a", 0.6, 1.0)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fade_tween.tween_property(poison_label, "modulate:a", 0.9, 1.0)\
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	fade_tween.set_loops()

func _on_body_entered(body):
	if body.is_in_group("snake_head"):
		set_collision_layer(0)
		set_collision_mask(0)
		var poison_label = get_node_or_null("PoisonLabel")
		if poison_label:
			poison_label.queue_free()
		Crunch.play()
		Events.lose_life()
		await play_poison_collection_animation()
		var level = get_parent()
		if level and level.has_method("spawn_single_poison_apple"):
			level.spawn_single_poison_apple()
		queue_free()

func play_poison_collection_animation():
	var tween = create_tween()
	tween.tween_property(animated_sprite, "scale", Vector2(1.3, 1.3), 0.15)\
		.set_trans(Tween.TRANS_BACK)
	tween.parallel().tween_property(animated_sprite, "rotation_degrees", 
		animated_sprite.rotation_degrees + 360, 0.25)
	tween.parallel().tween_property(animated_sprite, "modulate", 
		Color(1.0, 0.2, 0.8, 0.8), 0.1)
	tween.tween_property(animated_sprite, "scale", Vector2(0, 0), 0.2)
	tween.parallel().tween_property(animated_sprite, "modulate", 
		Color(1, 1, 1, 0), 0.2)
	await tween.finished
