extends Sprite2D

@onready var player = get_tree().current_scene.find_child("player_santa", true, false)

func _process(_delta):
	if player == null:
		return

	if player.global_position.x > global_position.x:
		flip_h = false
	else:
		flip_h = true
