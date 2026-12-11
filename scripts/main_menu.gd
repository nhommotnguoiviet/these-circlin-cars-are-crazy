extends Control

@onready var loop_path: Path2D = $LoopPath
@onready var left_path: Path2D = $LeftPath
@onready var right_path: Path2D = $RightPath
@onready var bg_parallax: Parallax2D = $BGParallax
@onready var car: PathFollow2D = $LoopPath/Car
@onready var settings: Control = $Settings

var select_next_exit := false

func _ready() -> void:
	loop_path.move_speed = 4.0
	bg_parallax.visible = true
	car.end_of_road.connect(func():
		if car.get_parent() == right_path:
			get_tree().change_scene_to_file("res://scenes/game/main.tscn")
		elif car.get_parent() == left_path:
			settings.visible = true
			car.reparent(loop_path)
			car.progress = 0.0
	)

func _process(_delta: float) -> void:
	if select_next_exit and car.get_parent() == loop_path:
		if car.progress_ratio > 0.99 or car.progress_ratio < 0.01:
			car.reparent(left_path)
			car.progress = 0.0
			select_next_exit = false
		elif car.progress_ratio > 0.49 and car.progress_ratio < 0.51:
			car.reparent(right_path)
			car.progress = 0.0
			select_next_exit = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("press") and not settings.visible:
		select_next_exit = true
