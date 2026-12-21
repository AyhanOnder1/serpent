extends HBoxContainer

@onready var heart1 = $Heart1
@onready var heart2 = $Heart2
@onready var heart3 = $Heart3

func _ready():
	Events.lives_updated.connect(_on_lives_updated)
	update_hearts(Events.lives)

func _on_lives_updated(new_lives: int):
	update_hearts(new_lives)

func update_hearts(lives_count: int):
	heart1.visible = (lives_count >= 1)
	heart2.visible = (lives_count >= 2)
	heart3.visible = (lives_count >= 3)
