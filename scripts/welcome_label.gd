extends Label

@export var display_duration: float = 3.0
@export var fade_duration: float = 1.0

func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	show_welcome()

func show_welcome():
	show()
	modulate.a = 1.0

	var tween = create_tween()
	tween.tween_interval(display_duration)
	tween.tween_property(self, "modulate:a", 0.0, fade_duration)

	await tween.finished
	hide()
