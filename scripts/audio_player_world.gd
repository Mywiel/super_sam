extends Node

var hurt = preload("res://assets/audio/hurt.wav")
var jump = preload("res://assets/audio/jump.wav")
var collected = preload("res://assets/audio/coin_sam.wav")
var wilhelm = preload("res://assets/audio/wilhelm_scream.wav")
var warp = preload("res://assets/audio/warp.mp3")
var hohoho = preload("res://assets/audio/santa_hohoho.wav")


func play_sfx(sfx_name: String):

	var stream = null

	if sfx_name == "hurt":
		stream = hurt
	elif sfx_name == "jump":
		stream = jump
	elif sfx_name == "collected":
		stream = collected
	elif sfx_name == "wilhelm":
		stream = wilhelm
	elif sfx_name == "warp":
		stream = warp
	elif sfx_name == "hohoho":
		stream = hohoho
	else:
		print("Invalid sfx name")
		return

	var asp = AudioStreamPlayer.new()
	asp.playback_type = AudioServer.PLAYBACK_TYPE_STREAM

	asp.stream = stream
	asp.name = "SFX"

	add_child(asp)

	asp.play()
