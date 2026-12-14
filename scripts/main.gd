extends Node2D

const LOOP_PATH = preload("uid://drsux7k0sa4gc")
const STRAIGHT_PATH = preload("uid://dq620fk21idvb")
const CAR = preload("uid://nb05l280wwia")
const TILT_SMOOTHING := 5.0

const FINISH_SCREEN = preload("uid://pyrfej13ws8k")
const CRASHED_SCREEN = preload("uid://4jf3gcfqw3xr")
const OUT_OF_TIME_SCREEN = preload("uid://nriubhgy6k17")

const EXPLOSION_ANIMATION = preload("uid://bpcm8qysr6kv6")

@export var duration: float = 71.0

@onready var camera: Camera2D = $Camera
@onready var ingame_hud: CanvasLayer = $IngameHUD
@onready var timer_label: Label = $IngameHUD/Timer
@onready var stage_label: Label = $IngameHUD/Stage
@onready var bg_parallax: Parallax2D = $BGParallax
@onready var music: AudioStreamPlayer = $Music
@onready var alarm_sfx: AudioStreamPlayer = $AlarmSFX
@onready var crash_sfx: AudioStreamPlayer = $CrashSFX
@onready var countdown_sfx: AudioStreamPlayer = $CountdownSFX
@onready var wait_timer: Timer = $WaitTimer
@onready var countdown_text: CanvasLayer = $CountdownText
@onready var dialogue: Control = $DialogueLayer/Dialogue

@onready var stages := [$Stage1, $Stage2, $Stage3, $Stage4]
@onready var stage_data := [Stages.stage_1, Stages.stage_2, Stages.stage_3, Stages.stage_4]

var started = false
var finished = false

var car_debounce := false
var crashed := false
var timer: float = duration

var current_stage = 0

func _ready() -> void:
	if not Data.seen_dialogue:
		Data.seen_dialogue = true
		dialogue.visible = true
		await dialogue.finished
		Transition.transition_with_lambda(func():
			dialogue.get_parent().queue_free()
			ingame_hud.visible = true
			bg_parallax.visible = true
			_load_stage()
		, 1)
	else:
		dialogue.get_parent().queue_free()
		ingame_hud.visible = true
		bg_parallax.visible = true
		_load_stage()
	
	wait_timer.start()
	await wait_timer.timeout
	wait_timer.start()
	await wait_timer.timeout
	
	countdown_sfx.play()
	
	countdown_text.get_node("Ready?").visible = true
	var tw := create_tween()
	tw.tween_property(countdown_text.get_node("Ready?"), "modulate:a", 0, 0.5)
	
	wait_timer.start()
	await wait_timer.timeout
	
	countdown_text.get_node("Ready?").visible = false
	countdown_text.get_node("Set!?").visible = true
	tw = create_tween()
	tw.tween_property(countdown_text.get_node("Set!?"), "modulate:a", 0, 0.5)
	
	wait_timer.start()
	await wait_timer.timeout
	
	countdown_text.get_node("Set!?").visible = false
	countdown_text.get_node("Go!").visible = true
	tw = create_tween()
	tw.tween_property(countdown_text.get_node("Go!"), "modulate:a", 0, 0.5)
	
	started = true
	music.play()
	
	wait_timer.start()
	await wait_timer.timeout
	
	countdown_text.get_node("Go!").visible = false

func _unhandled_input(event: InputEvent) -> void:
	if not started:
		return
	if event.is_action_pressed("press"):
		if current_stage >= stages.size():
			return
		if not car_debounce and not crashed:
			car_debounce = true
			
			var closest_car: PathFollow2D = null
			var loop_path = stages[current_stage].get_node("LoopPath")
			
			for car in stages[current_stage].get_node("LeftPath").get_children():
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

func _process(delta: float) -> void:
	if not started:
		return
	_update_knob(delta)
	_update_ui(delta)
	_check_finished_stage()

func _load_stage() -> void:
	if current_stage >= stage_data.size():
		return
	for data in stage_data[current_stage].queued_cars:
		var car_clone := CAR.instantiate()
		stages[current_stage].get_node("LeftPath").add_child(car_clone)
		car_clone.collided.connect(_on_car_collide)
		if car_clone.has_method("set_car_type"):
			car_clone.set_car_type(data)
	_reposition_queued_cars()
	for data in stage_data[current_stage].starting_cars:
		var car_clone := CAR.instantiate()
		stages[current_stage].get_node("LoopPath").add_child(car_clone)
		car_clone.collided.connect(_on_car_collide)
		if car_clone.has_method("set_car_type"):
			car_clone.set_car_type(data)
			stages[current_stage].get_node("LoopPath").initial_cars += 1
	camera.global_position = stages[current_stage].get_node("LoopPath").global_position

func _update_knob(delta: float) -> void:
	if current_stage >= stages.size():
		return
	var knob = stages[current_stage].get_node("Knob")
	var speed: int = knob.get_parent().get_node("LoopPath").get_added_cars() + 1
	if speed > 11:
		speed = 11
	var target_tilt := deg_to_rad(-30.0 + 30.0 * (speed - 1.0))
	knob.rotation = lerp(knob.rotation, target_tilt, 1.0 - exp(-TILT_SMOOTHING * delta))
	if knob.get_parent().has_node("Knob2"):
		knob.get_parent().get_node("Knob2").rotation = knob.rotation
	
func _update_ui(delta: float) -> void:
	if not crashed and not finished:
		timer -= delta
		if timer < 0.0:
			timer = 0.0
			_finish_game()
	timer_label.text = format_time(timer)
	stage_label.text = str(current_stage + 1) + "/4"

func _check_finished_stage() -> void:
	if current_stage >= stages.size():
		return
	for car in stages[current_stage].get_node("LoopPath").get_children():
		if car.scene_file_path != "res://scenes/game/car.tscn": continue
		if not car.CarType == 0: continue
		if car.progress_ratio >= 0.5 and not crashed:
			_next_stage()

func _reposition_queued_cars() -> void:
	if current_stage >= stages.size():
		return
	var index := 0
	for child in stages[current_stage].get_node("LeftPath").get_children():
		if child is PathFollow2D:
			if index > 4:
				child.visible = false
			else:
				child.visible = true
				child.progress = maxf(0.0, 300.0 - 72.0 * index)
				index += 1

func _on_car_collide(car_a, car_b) -> void:
	car_a.add_child(EXPLOSION_ANIMATION.instantiate())
	car_b.add_child(EXPLOSION_ANIMATION.instantiate())
	if crashed: return
	crashed = true
	music.stop()
	crash_sfx.play()
	await crash_sfx.finished
	Transition.transition_with_lambda(func():
		add_child(CRASHED_SCREEN.instantiate())
	, 1)

func _next_stage() -> void:
	if current_stage >= stages.size():
		_finish_game()
		return
	for car in stages[current_stage].get_node("LoopPath").get_children():
		if car.scene_file_path != "res://scenes/game/car.tscn": continue
		if not car.CarType == 0: continue
		car.reparent(stages[current_stage].get_node("RightPath"))
		car.progress_ratio = 0.0
		car.end_of_road.connect(func():
			current_stage += 1
			if current_stage >= stages.size():
				current_stage = stages.size() - 1
				_finish_game()
				return
			car.active = false
			_load_stage()
		)

func _finish_game() -> void:
	if finished:
		return
	
	finished = true
	music.stop()
	if timer <= 0:
		alarm_sfx.play()
		await  alarm_sfx.finished
		Transition.transition_with_lambda(func():
			add_child(OUT_OF_TIME_SCREEN.instantiate())
		, 1)
	else:
		Transition.transition_with_lambda(func():
			add_child(FINISH_SCREEN.instantiate())
		, 1)

func format_time(time_in_seconds: float) -> String:
	var minutes: int = int(time_in_seconds / 60.0)
	var seconds: int = int(fmod(time_in_seconds, 60.0))
	return "%02d:%02d" % [minutes, seconds]
