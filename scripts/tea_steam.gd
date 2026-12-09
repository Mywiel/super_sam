extends Node2D

@export var steam_height: float = 65.0
@export var steam_width: float = 8.0
@export var steam_speed: float = 0.4
@export var opacity: float = 0.3

var elapsed: float = 0.0

func _process(delta):
	elapsed += delta
	queue_redraw()

func _draw():
	for i in range(2):
		var phase = fposmod(elapsed * steam_speed + i * 0.5, 1.0)
		var alpha = sin(phase * PI) * opacity
		var points = PackedVector2Array()

		for j in range(20):
			var progress = float(j) / 19.0
			var height = maxf(0.0, phase - progress * 0.4)
			var x = sin(height * 8.0 + elapsed + i) * steam_width
			var y = -height * steam_height

			points.append(Vector2(x, y))

		draw_polyline(points, Color(1, 1, 1, alpha * 0.25), 6.0, true)
		draw_polyline(points, Color(1, 1, 1, alpha * 0.5), 3.0, true)
