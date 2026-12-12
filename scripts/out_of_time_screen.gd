extends CanvasLayer

@onready var timer: Timer = $Timer

func _ready() -> void:
	$Button.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/ui/main_menu.tscn")
	)
	$Button2.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/game/main.tscn")
	)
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
	$Button.disabled = false
	$Button2.disabled = false
	tw = create_tween()
	tw.tween_property($Button, "modulate:a", 1, 1)
	tw = create_tween()
	tw.tween_property($Button2, "modulate:a", 1, 1)
