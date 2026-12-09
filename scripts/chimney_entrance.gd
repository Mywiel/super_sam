extends Area2D

var triggered := false

func _physics_process(_delta):
	if triggered:
		return

	for body in get_overlapping_bodies():
		if body is Player:
			if body.is_on_floor():
				if abs(body.global_position.x - $CollisionShape2D.global_position.x) < 10.0:
					triggered = true
					print("WARP TRIGGERED!")
					start_warp(body)


func start_warp(player: Player):
	player.active = false
	player.velocity = Vector2.ZERO
	player.set_physics_process(false)
	var sprite = player.animated_sprite
	var original_sprite_position = sprite.position
	
	sprite.play("idle")
	$WarpSound.play()

	var tween = create_tween()
	tween.set_parallel(true)

	tween.tween_property(
		sprite,
		"global_position:y",
		sprite.global_position.y + 30.0,
		0.6
	)

	tween.tween_property(
		sprite,
		"self_modulate:a",
		0.0,
		0.6
	)

	await tween.finished
	$HoHoHoSound.play()
	get_parent().enter_workshop(player, original_sprite_position)
	print("WARP ANIMATION FINISHED!")
	
