extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if MenuMusic.playing:
		MenuMusic.play()
	else:
		MenuMusic.play()
			
	
	
