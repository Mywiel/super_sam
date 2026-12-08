extends CharacterBody2D
class_name Player

@export var gravity = 400		# "export", damit man es auch im Inspector ändern kann/ jede Figur einen eigenen Wert haben kann
@export var speed = 120			# ohne "export" existiert der wert nur im Script, nicht im Inspector
@export var jump_force = 200
@export var jump_buffer_time: float = 0.12
@export var jump_sound_enabled: bool = true
@export var slippery_level: bool = false

@onready var animated_sprite = $AnimatedSprite2D

var active = true
var slippery_zone = false
const SLOPE_SLIDE_SPEED := 500.0
const SLOPE_SLIDE_ACCELERATION := 300.0

var slope_slide_speed: float = SLOPE_SLIDE_SPEED
var slope_slide_acceleration: float = SLOPE_SLIDE_ACCELERATION
var slippery_areas: Dictionary = {}
var allow_uphill_movement: bool = false
var uphill_speed_factor: float = 0.5
var is_sliding: bool = false

# mobile Steuerung:
var movement_touch_index = -1
var movement_touch_start_position = Vector2.ZERO
var jump_touch_index = -1
var mobile_direction = 0.0
var jump_buffer: float = 0.0

#Wechsel zu DevRoom:
var dev_jump_count := 0
var dev_jump_start_x := 0.0

const DEV_JUMPS := 10
const DEV_JUMP_RANGE := 30.0

@export var touch_deadzone = 3.5


func _physics_process(delta):
	if jump_buffer > 0:
		jump_buffer -= delta

	if is_on_floor() == false:
		velocity.y += gravity * delta
		if velocity.y > 500:
			velocity.y = 500

	var direction = 0

	if active == true:
		if Input.is_action_just_pressed("jump"):
			jump_buffer = jump_buffer_time

		if jump_buffer > 0 && is_on_floor():
			jump(jump_force)
			jump_buffer = 0

			# Geheimer Dev-Room-Code
			if dev_jump_count == 0:
				dev_jump_start_x = global_position.x
				dev_jump_count = 1

			elif abs(global_position.x - dev_jump_start_x) <= DEV_JUMP_RANGE:
				dev_jump_count += 1

			else:
				dev_jump_start_x = global_position.x
				dev_jump_count = 1

			if dev_jump_count >= DEV_JUMPS:
				dev_jump_count = 0
				get_tree().change_scene_to_file("res://scenes/dev_room.tscn")
				return

		direction = Input.get_axis("move_left", "move_right")

		if direction == 0:
			direction = mobile_direction

	else:
		mobile_direction = 0.0
		movement_touch_index = -1
		jump_touch_index = -1

	if direction != 0:
		animated_sprite.flip_h = direction < 0

	is_sliding = false

	# Winterlevel – bestehende Eis-Logik bleibt separat
	if slippery_level:
		if direction != 0:
			velocity.x = move_toward(
				velocity.x,
				direction * speed,
				250.0 * delta
			)
		else:
			velocity.x = move_toward(
				velocity.x,
				0,
				60.0 * delta
			)

	# Xmas-Level – nur die spezielle Rutschzone
	elif slippery_zone:
		if is_on_floor():
			var slope_direction := get_floor_normal().x

			if abs(slope_direction) > 0.05:
				if allow_uphill_movement and direction * slope_direction < 0.0:
					velocity.x = direction * speed * uphill_speed_factor
				else:
					is_sliding = true
					velocity.x = move_toward(
						velocity.x,
						slope_direction * slope_slide_speed,
						slope_slide_acceleration * delta
					)
			else:
				velocity.x = direction * speed
		else:
			velocity.x = direction * speed

	# Normale Level
	else:
		velocity.x = direction * speed

	move_and_slide()
	update_animations(direction)
	
func enter_slippery_area(area: Area2D, slide_speed: float, slide_acceleration: float, allow_uphill: bool = false, uphill_factor: float = 0.5):
	slippery_areas[area] = {
		"slide_speed": slide_speed,
		"slide_acceleration": slide_acceleration,
		"allow_uphill": allow_uphill,
		"uphill_factor": uphill_factor
	}
	_update_slippery_zone()


func exit_slippery_area(area: Area2D):
	slippery_areas.erase(area)
	_update_slippery_zone()


func _update_slippery_zone():
	slippery_zone = not slippery_areas.is_empty()

	if slippery_zone:
		# Bei überlappenden Zonen gilt die zuletzt betretene Zone.
		var settings: Dictionary = slippery_areas.values().back()
		slope_slide_speed = settings["slide_speed"]
		slope_slide_acceleration = settings["slide_acceleration"]
		allow_uphill_movement = settings["allow_uphill"]
		uphill_speed_factor = settings["uphill_factor"]
	else:
		slope_slide_speed = SLOPE_SLIDE_SPEED
		slope_slide_acceleration = SLOPE_SLIDE_ACCELERATION
		allow_uphill_movement = false
		uphill_speed_factor = 0.5


func jump(force):
	if jump_sound_enabled:
		AudioPlayerWorld.play_sfx("jump")
	velocity.y = -force
	
	
func update_animations(direction):
	if is_on_floor():
		if is_sliding and slippery_zone \
		and abs(get_floor_normal().x) > 0.05 \
		and animated_sprite.sprite_frames.has_animation("slide"):
			var slide_direction := get_real_velocity().x

			if abs(slide_direction) > 1.0:
				animated_sprite.flip_h = slide_direction < 0

			animated_sprite.play("slide")

		elif direction == 0:
			animated_sprite.play("idle")

		else:
			animated_sprite.play("run")

	else:
		if velocity.y < 0:
			animated_sprite.play("jump")
		else:
			animated_sprite.play("fall")


func _input(event):
	if active == false:
		return

	var half_screen = get_viewport_rect().size.x / 2

	# Finger wird aufgesetzt oder losgelassen
	if event is InputEventScreenTouch:
		if event.pressed:
			
			# Linke Hälfte = Bewegung
			if event.position.x < half_screen and movement_touch_index == -1:
				movement_touch_index = event.index
				movement_touch_start_position = event.position
			
			# Rechte Hälfte = Sprung
			elif event.position.x >= half_screen and jump_touch_index == -1:
				jump_touch_index = event.index
				jump_buffer = jump_buffer_time

		else:
			# Bewegungsfinger losgelassen
			if event.index == movement_touch_index:
				movement_touch_index = -1
				mobile_direction = 0.0

			# Sprungfinger losgelassen
			if event.index == jump_touch_index:
				jump_touch_index = -1

	# Bewegungsfinger wird nach links/rechts gezogen
	elif event is InputEventScreenDrag:
		if event.index == movement_touch_index:
			var distance = event.position.x - movement_touch_start_position.x

			if abs(distance) < touch_deadzone:
				mobile_direction = 0.0
			else:
				mobile_direction = sign(distance)
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
	
