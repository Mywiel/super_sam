extends Node2D

@export var sway_angle: float = 1.5
@export var bob_height: float = 3.0
@export var cycle_duration: float = 4.0

@export var first_peek_delay: float = 2.0
@export var min_peek_pause: float = 3.0
@export var max_peek_pause: float = 5.0

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

var start_position: Vector2
var start_rotation: float
var elapsed: float = 0.0
var is_peeking: bool = false

func _ready():
	start_position = sprite.position
	start_rotation = sprite.rotation_degrees

	start_idle()
	sprite.frame_changed.connect(_on_peek_frame_changed)
	peek_loop()

func _process(delta):
	if is_peeking:
		return

	elapsed += delta

	var wave = sin(elapsed * TAU / cycle_duration)

	sprite.rotation_degrees = start_rotation + wave * sway_angle
	sprite.position.y = start_position.y + wave * bob_height

func start_idle():
	sprite.stop()
	sprite.animation = "idle"
	sprite.frame = 0
	elapsed = 0.0
	is_peeking = false

func peek_loop():
	await get_tree().create_timer(first_peek_delay).timeout

	while true:
		is_peeking = true

		sprite.position = start_position
		sprite.rotation_degrees = start_rotation

		sprite.stop()
		sprite.play("peek")

		await sprite.animation_finished

		start_idle()

		await get_tree().create_timer(
			randf_range(min_peek_pause, max_peek_pause)
		).timeout
		
func _on_peek_frame_changed():
	if sprite.animation == "peek" and sprite.frame == 3:
		$JingleSound.play()
