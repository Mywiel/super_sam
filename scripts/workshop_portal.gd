extends Node2D

@onready var level = get_parent()

var workshop: Node2D
var santa: Player
var original_scale: Vector2
var original_sprite_position: Vector2
var main_camera: Camera2D


func enter_workshop(player: Player, sprite_position: Vector2):
	santa = player
	original_scale = santa.scale
	original_sprite_position = sprite_position
	main_camera = santa.get_node("Camera2D")

	workshop = load("res://scenes/santa_workshop.tscn").instantiate()

	var test_player = workshop.get_node("player_santa")
	var spawn_position: Vector2 = test_player.position
	var workshop_scale: Vector2 = test_player.scale

	workshop.remove_child(test_player)
	test_player.free()

	level.workshop_active = true
	level.timer_node.paused = true
	level.music.stream_paused = true
	level.ui_layer.hide()

	workshop.position = Vector2(0, -10000)
	level.add_child(workshop)

	main_camera.enabled = false
	workshop.get_node("Camera2D").make_current()

	santa.scale = workshop_scale
	santa.global_position = workshop.to_global(spawn_position)

	update_workshop_label()

	workshop.get_node("FireplaceExit").connect(
		"return_requested", return_to_roof
	)

	workshop.get_node("RoomArt/present/GiftArea").connect(
		"collected", add_bonus_stars
	)

	activate_santa()


func add_bonus_stars(amount: int):
	level._on_treasure_chest_coins_found(amount)
	update_workshop_label()


func update_workshop_label():
	workshop.get_node("WorkshopHUD/HUD/Coin_Label").text = \
		"STARS: " + str(level.coin_count)


func return_to_roof():
	santa.scale = original_scale
	santa.global_position = $ReturnSpawn.global_position

	workshop.get_node("Camera2D").enabled = false
	main_camera.enabled = true
	main_camera.make_current()
	main_camera.reset_smoothing()

	workshop.queue_free()

	level.ui_layer.show()
	level.music.stream_paused = false
	level.timer_node.paused = false
	level.workshop_active = false

	activate_santa()
	$ChimneyEntrance/WarpSound.play()


func activate_santa():
	santa.animated_sprite.position = original_sprite_position
	santa.animated_sprite.self_modulate.a = 1.0
	santa.velocity = Vector2.ZERO
	santa.mobile_direction = 0.0
	santa.movement_touch_index = -1
	santa.jump_touch_index = -1
	santa.jump_buffer = 0.0
	santa.active = true
	santa.set_physics_process(true)
