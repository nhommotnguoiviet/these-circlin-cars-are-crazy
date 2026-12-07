extends Node2D

const TILT_SMOOTHING := 5.0

@onready var knob: Sprite2D

func _ready() -> void:
	knob = $Knob

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("press"):
		"Send car in if not crashed, if crashed, reset loop"
	if event.is_action_pressed("escape"):
		"open pause screen"

func _process(delta: float) -> void:
	_update_knob(delta)

func _update_knob(delta: float) -> void:
	var speed: int = get_node("LoopPath").move_speed
	var target_tilt := deg_to_rad(-30.0 + 30.0 * (speed - 1.0))
	knob.rotation = lerp(knob.rotation, target_tilt, 1.0 - exp(-TILT_SMOOTHING * delta))
	
