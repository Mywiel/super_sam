extends Area2D

signal return_requested

@export var preparation_time: float = 2.0

@onready var sparks: Node2D = $"../RoomArt/FireFX/MagicSparks"
@onready var return_button: Button = $"../WorkshopHUD/ReturnButton"

var santa_inside: bool = false
var exit_ready: bool = false
var preparation_id: int = 0

func _ready():
	sparks.hide()
	return_button.hide()

	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	return_button.pressed.connect(_on_return_pressed)

func _on_body_entered(body):
	if not body is Player:
		return

	santa_inside = true
	sparks.show()

	preparation_id += 1
	var current_id = preparation_id

	await get_tree().create_timer(preparation_time).timeout

	if santa_inside and current_id == preparation_id:
		exit_ready = true
		return_button.show()

func _on_body_exited(body):
	if not body is Player:
		return

	santa_inside = false
	exit_ready = false
	preparation_id += 1

	sparks.hide()
	return_button.hide()

func _on_return_pressed():
	if not exit_ready:
		return

	exit_ready = false
	return_button.hide()
	print("Returning to rooftop!")
	return_requested.emit()
