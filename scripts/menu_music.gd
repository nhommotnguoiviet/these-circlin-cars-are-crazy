extends AudioStreamPlayer

var stop_playing := [
	"res://scenes/game/main.tscn",
	"res://scenes/ui/splash_screen.tscn",
]

func _process(_delta: float) -> void:
	for s: String in stop_playing:
		if get_tree().current_scene and get_tree().current_scene.scene_file_path == s and playing:
			stop()
			return
	if not playing:
		play()
