extends AudioStreamPlayer

func _process(_delta: float) -> void:
	if get_tree().current_scene and get_tree().current_scene.scene_file_path == "res://scenes/game/main.tscn" and playing:
		stop()
	elif not playing:
		play()
