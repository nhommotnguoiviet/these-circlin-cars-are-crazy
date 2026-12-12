extends AudioStreamPlayer

var stop_playing: Array[String] = [
	"res://scenes/game/main.tscn",
	"res://scenes/ui/splash_screen.tscn",
]

var fade_tween: Tween

func _process(_delta: float) -> void:
	var current_path := ""
	if get_tree().current_scene:
		current_path = get_tree().current_scene.scene_file_path
	
	if current_path in stop_playing:
		if playing:
			if fade_tween:
				fade_tween.kill()
			stop()
		return
	
	if not playing:
		volume_db = -40.0
		play()
		if fade_tween:
			fade_tween.kill()
		fade_tween = create_tween()
		fade_tween.tween_property(self, "volume_db", 0.0, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
