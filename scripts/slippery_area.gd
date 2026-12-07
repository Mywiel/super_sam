extends Area2D

func _on_body_entered(body):
	print("SLIPPERY ENTER: ", body.name)

	if body is Player:
		body.slippery_zone = true
		print("slippery_zone = TRUE")


func _on_body_exited(body):
	print("SLIPPERY EXIT: ", body.name)

	if body is Player:
		body.slippery_zone = false
