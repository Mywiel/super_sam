extends Control


func _on_start_pressed():
	# Neue Spielrunde: Gesamtzeit zurücksetzen
	get_tree().set_meta("completed_time_ms", 0)

	# Münzergebnisse vorheriger Durchläufe entfernen
	for key in get_tree().get_meta_list():
		var meta_name = str(key)

		if meta_name.begins_with("level_") and meta_name.ends_with("_coins"):
			get_tree().remove_meta(key)
				
		get_tree().change_scene_to_file("res://scenes/level.tscn")


func _on_quit_pressed():
	get_tree().quit()


func _on_credits_pressed():
	get_tree().change_scene_to_file("res://scenes/credits.tscn")


func _on_leaderboard_pressed():
	OS.shell_open(get_website_url() + "/games/super-sam/leaderboard/")
	
func get_website_url() -> String:
	if OS.has_feature("web"):
		var origin = JavaScriptBridge.eval("window.location.origin")
		if origin is String and not origin.is_empty():
			return origin

	return "https://www.mywiel.de"
