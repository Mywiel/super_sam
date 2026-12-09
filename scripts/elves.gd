extends Node2D

@export_range(0.0, 30.0, 0.1) var min_pause: float = 0.5
@export_range(0.0, 30.0, 0.1) var max_pause: float = 1.0

@onready var sprites: Array[AnimatedSprite2D] = [$Elf01, $Elf02, $Elf03, $Elf04]
@onready var players: Array[AnimationPlayer] = [
	$AnimationPlayer01, $AnimationPlayer02,
	$AnimationPlayer03, $AnimationPlayer04
]

const SPRITE_ANIMATIONS = [&"run", &"falling", &"default", &"default"]
const MOVEMENT_ANIMATIONS = [&"elf01_run", &"falling", &"balancing", &"carry"]

func _ready() -> void:
	for sprite in sprites:
		sprite.hide()
		sprite.stop()

	var last_elf: int = -1
	var order: Array[int] = [0, 1, 2, 3]

	while true:
		order.shuffle()
		if order[0] == last_elf:
			order[0] = order[1]
			order[1] = last_elf

		for elf_index in order:
			var pause_time: float = randf_range(
				minf(min_pause, max_pause), maxf(min_pause, max_pause)
			)
			await get_tree().create_timer(pause_time, false).timeout
			await _play_elf(elf_index)
			last_elf = elf_index


func _play_elf(elf_index: int) -> void:
	var sprite: AnimatedSprite2D = sprites[elf_index]
	var player: AnimationPlayer = players[elf_index]

	sprite.stop()
	player.stop()
	player.play(MOVEMENT_ANIMATIONS[elf_index])
	player.seek(0.0, true)
	sprite.play(SPRITE_ANIMATIONS[elf_index])
	sprite.show()

	await player.animation_finished

	sprite.hide()
	sprite.stop()
