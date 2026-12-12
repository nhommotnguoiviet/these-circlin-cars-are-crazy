extends CanvasLayer

@onready var timer: Timer = $Timer

func _ready() -> void:
	$BGParallax.visible = true
	var tw := create_tween()
	tw.tween_property($Congratulations, "modulate:a", 1, 1)
	await tw.finished
	timer.start()
	await timer.timeout
	tw = create_tween()
	tw.tween_property($"You'reHired", "modulate:a", 1, 1)
	await tw.finished
	timer.start()
	await timer.timeout
	tw = create_tween()
	tw.tween_property($JobApplication, "modulate:a", 1, 1)
	await tw.finished
	timer.start()
	await timer.timeout
	$Button.disabled = false
	tw = create_tween()
	tw.tween_property($Button, "modulate:a", 1, 1)

func _on_button_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
