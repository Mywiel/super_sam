extends Area2D

@onready var sprite: AnimatedSprite2D = get_parent()
signal collected(value:int)
var opened: bool = false

func _input_event(_viewport, event, _shape_idx):
	if opened:
		return

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			open_gift()

	elif event is InputEventScreenTouch:
		if event.pressed:
			open_gift()

func open_gift():
	opened = true
	sprite.play("open")

	await get_tree().create_timer(0.30).timeout
	$"../GiftSound".play()

	await sprite.animation_finished

	$"../BonusStars".show()
	collected.emit(3)

	for i in 3:
		$"../BonusSound".play()
		await get_tree().create_timer(0.20).timeout

	await get_tree().create_timer(1.5).timeout
	$"../BonusStars".hide()
