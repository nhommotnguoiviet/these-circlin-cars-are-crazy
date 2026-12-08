extends Node2D

const TILT_SMOOTHING := 5.0

@onready var knob: Sprite2D
@onready var ingame_hud: CanvasLayer = $IngameHUD
@onready var bg_parallax: Parallax2D = $BGParallax
@onready var loop_path: Path2D = $LoopPath

var crashed: bool = false

func _ready() -> void:
	knob = $Knob
	ingame_hud.visible = true
	bg_parallax.visible = true

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("press"):
		loop_path.move_speed += 1
		if loop_path.move_speed > 11:
			loop_path.move_speed = 1
	if event.is_action_pressed("escape"):
		"open pause screen"

func _process(delta: float) -> void:
	_update_knob(delta)

func _update_knob(delta: float) -> void:
	var speed: int = get_node("LoopPath").move_speed
	var target_tilt := deg_to_rad(-30.0 + 30.0 * (speed - 1.0))
	knob.rotation = lerp(knob.rotation, target_tilt, 1.0 - exp(-TILT_SMOOTHING * delta))
	
