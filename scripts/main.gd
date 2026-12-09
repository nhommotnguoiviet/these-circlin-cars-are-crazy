extends Node2D

const CAR = preload("uid://nb05l280wwia")
const TILT_SMOOTHING := 5.0

@export var duration: float = 71.0

@onready var knob: Sprite2D
@onready var ingame_hud: CanvasLayer = $IngameHUD
@onready var timer_label: Label = $IngameHUD/Timer
@onready var bg_parallax: Parallax2D = $BGParallax
@onready var loop_path: Path2D = $LoopPath
@onready var left_path: Path2D = $LeftPath
@onready var right_path: Path2D = $RightPath

@onready var music: AudioStreamPlayer = $Music
@onready var alarm_sfx: AudioStreamPlayer = $AlarmSFX
@onready var crash_sfx: AudioStreamPlayer = $CrashSFX

var finished = false

var car_debounce := false
var crashed := false
var timer: float = duration

func _ready() -> void:
	timer = duration
	knob = $Knob
	ingame_hud.visible = true
	bg_parallax.visible = true
	for data in Stages.stage_1.queued_cars:
		var car_clone := CAR.instantiate()
		left_path.add_child(car_clone)
		car_clone.collided.connect(_on_car_collide)
		if car_clone.has_method("set_car_type"):
			car_clone.set_car_type(data)
	_reposition_queued_cars()
	for data in Stages.stage_1.starting_cars:
		var car_clone := CAR.instantiate()
		loop_path.add_child(car_clone)
		car_clone.collided.connect(_on_car_collide)
		if car_clone.has_method("set_car_type"):
			car_clone.set_car_type(data)
	music.play()
	music.finished.connect(_finish_game)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("press"):
		if not car_debounce:
			car_debounce = true
			
			var closest_car: PathFollow2D = null
			for car in left_path.get_children():
				if car.scene_file_path != "res://scenes/game/car.tscn": continue
				if not closest_car:
					closest_car = car
				elif closest_car and car.progress_ratio > closest_car.progress_ratio:
					closest_car = car
			if closest_car:
				closest_car.reparent(loop_path)
				closest_car.progress_ratio = 0.0
				loop_path.move_speed += 1
				if loop_path.move_speed > 11:
					loop_path.move_speed = 11
			
			_reposition_queued_cars()
			
			car_debounce = false
			
	if event.is_action_pressed("escape"):
		"open pause screen"

func _process(delta: float) -> void:
	_update_knob(delta)
	_update_time(delta)
	_check_finished_stage()

func _update_knob(delta: float) -> void:
	var speed: int = get_node("LoopPath").move_speed
	var target_tilt := deg_to_rad(-30.0 + 30.0 * (speed - 1.0))
	knob.rotation = lerp(knob.rotation, target_tilt, 1.0 - exp(-TILT_SMOOTHING * delta))
	
func _update_time(delta: float) -> void:
	timer -= delta
	if timer < 0.0:
		timer = 0.0
		_finish_game()
	timer_label.text = format_time(timer)

func _check_finished_stage() -> void:
	for car in loop_path.get_children():
		if car.scene_file_path != "res://scenes/game/car.tscn": continue
		if not car.car_type == 0: continue
		if car.progress_ratio >= 0.5 and not crashed:
			_next_stage()

func _reposition_queued_cars() -> void:
	var index := 0
	for child in left_path.get_children():
		if child is PathFollow2D:
			child.progress = maxf(0.0, 300.0 - 72.0 * index)
			index += 1

func _on_car_collide(car_a, car_b) -> void:
	if crashed: return
	crashed = true
	crash_sfx.play()

func _next_stage() -> void:
	for car in loop_path.get_children():
		if car.scene_file_path != "res://scenes/game/car.tscn": continue
		if not car.car_type == 0: continue
		car.reparent(right_path)
		car.progress_ratio = 0.0

func _finish_game() -> void:
	if not finished:
		finished = true
		music.stop()
		alarm_sfx.play()
	
	await  alarm_sfx.finished

func format_time(time_in_seconds: float) -> String:
	var minutes: int = int(time_in_seconds / 60.0)
	var seconds: int = int(fmod(time_in_seconds, 60.0))
	return "%02d:%02d" % [minutes, seconds]
