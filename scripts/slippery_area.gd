extends Area2D

@export var slide_speed: float = 500.0
@export var slide_acceleration: float = 300.0
@export var allow_uphill_movement: bool = false
@export_range(0.1, 1.0, 0.05) var uphill_speed_factor: float = 0.5


func _on_body_entered(body):
	print("SLIPPERY ENTER: ", body.name)

	if body is Player:
		body.enter_slippery_area(
			self,
			slide_speed,
			slide_acceleration,
			allow_uphill_movement,
			uphill_speed_factor
		)
		print("slippery_zone = TRUE")


func _on_body_exited(body):
	print("SLIPPERY EXIT: ", body.name)

	if body is Player:
		body.exit_slippery_area(self)
