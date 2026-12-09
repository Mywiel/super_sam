extends Node2D

@export var sparkle_count: int = 8
@export var sparkle_height: float = 100.0
@export var sparkle_width: float = 35.0
@export var sparkle_size: float = 7.0
@export var sparkle_speed: float = 0.6

var elapsed: float = 0.0

func _process(delta):
	if not is_visible_in_tree():
		return

	elapsed += delta
	queue_redraw()

func _draw():
	for i in range(sparkle_count):
		var phase = fposmod(
			elapsed * sparkle_speed + float(i) / sparkle_count,
			1.0
		)

		var x = sin(i * 2.4 + phase * 2.0) * sparkle_width
		var y = -phase * sparkle_height
		var center = Vector2(x, y)

		var brightness = sin(phase * PI)
		var size = sparkle_size * brightness
		var points = PackedVector2Array()

		for j in range(8):
			var angle = j * TAU / 8.0
			var radius = size if j % 2 == 0 else size * 0.25
			points.append(center + Vector2.from_angle(angle) * radius)

		draw_colored_polygon(
			points,
			Color(1.0, 0.85, 0.4, brightness)
		)
