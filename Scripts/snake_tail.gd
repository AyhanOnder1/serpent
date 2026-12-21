extends Area2D

@onready var panel = $Panel

func _ready():
	panel.custom_minimum_size = Vector2(30, 30)
	z_index = 100
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("snake_head"):
		Events.snake_hit_tail.emit()
		Events.lose_life()
