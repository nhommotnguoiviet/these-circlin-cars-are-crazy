extends Control

@onready var loop_path: Path2D = $LoopPath
@onready var left_path: Path2D = $LeftPath
@onready var right_path: Path2D = $RightPath
@onready var bg_parallax: Parallax2D = $BGParallax
@onready var car: PathFollow2D = $LoopPath/Car
@onready var settings: Control = $Settings
@onready var settings_label: Label = $SettingsLabel
@onready var play_label: Label = $PlayLabel
@onready var title: Label = $Title

var select_next_exit := false

var selected_colour := "d3a068"
var unselected_colour := "f2f0e5"

func _ready() -> void:
	loop_path.move_speed = 4.0
	bg_parallax.visible = true
	car.end_of_road.connect(func():
		if car.get_parent() == right_path:
			Transition.transition_to_scene("res://scenes/game/main.tscn", 1)
		elif car.get_parent() == left_path:
			Transition.transition_with_lambda(func():
				settings.visible = true
				car.reparent(loop_path)
				car.progress = 0.0
			, 1)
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
	if select_next_exit and car.get_parent() == loop_path:
		if car.progress_ratio > 0.01 and car.progress_ratio < 0.49:
			play_label.add_theme_color_override("font_color", Color(selected_colour))
		elif car.progress_ratio > 0.51 and car.progress_ratio < 0.99:
			settings_label.add_theme_color_override("font_color", Color(selected_colour))
	else:
		play_label.add_theme_color_override("font_color", Color(unselected_colour))
		settings_label.add_theme_color_override("font_color", Color(unselected_colour))
	if car.get_parent() == left_path:
		settings_label.add_theme_color_override("font_color", Color(selected_colour))
	elif car.get_parent() == right_path:
		play_label.add_theme_color_override("font_color", Color(selected_colour))

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("press") and not settings.visible:
		select_next_exit = not select_next_exit
	if event.is_action_pressed("escape") and not settings.visible:
		Transition.transition_with_lambda(func():
			get_tree().quit()
		, 1)
