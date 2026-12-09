extends Node2D

@export var flicker_speed: float = 6.0
@export_range(0.0, 3.0, 0.05) var flicker_strength: float = 0.35

@onready var outer: Polygon2D = $FireGlowOuter
@onready var inner: Polygon2D = $FireGlowInner

var elapsed: float = 0.0
var outer_scale: Vector2
var inner_scale: Vector2

func _ready():
	outer_scale = outer.scale
	inner_scale = inner.scale

func _process(delta):
	elapsed += delta * flicker_speed

	var wave = sin(elapsed) * 0.6 + sin(elapsed * 2.3) * 0.4

	outer.self_modulate.a = 0.8 + wave * flicker_strength
	inner.self_modulate.a = 0.8 - wave * flicker_strength

	outer.scale = outer_scale * (1.0 + wave * 0.04)
	inner.scale = inner_scale * (1.0 - wave * 0.06)
