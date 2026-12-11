extends Path2D

const ALTERNATED_BG = preload("uid://dubuw7vfsghxi")
const PARALLAX_BG = preload("uid://bay75awu0l3hs")

@export_enum("Circle", "Figure8", "AlternatingC") var loop_type: int

@export var pixels_per_speed: float = 75.0

@onready var _base_speed: float = abs(pixels_per_speed)

var bg_parallax: Parallax2D

var move_speed: float = 1.0
var initial_cars: int = 0
var current_cars: int = 0

func _ready() -> void:
	if loop_type == 2:
		bg_parallax = $"../../BGParallax"
	for car in get_children():
		if car.scene_file_path != "res://scenes/game/car.tscn": continue
		initial_cars += 1

func _process(_delta: float) -> void:
	if loop_type == 2:
		if int(move_speed) % 2 == 0:
			pixels_per_speed = -_base_speed
			for car in get_children():
				if car is PathFollow2D:
					car.get_node("Sprite").rotation = deg_to_rad(180)
			bg_parallax.get_node("Sprite").texture = ALTERNATED_BG
			bg_parallax.autoscroll = Vector2(-40.0, -40.0)
		else:
			pixels_per_speed = _base_speed
			for car in get_children():
				if car is PathFollow2D:
					car.get_node("Sprite").rotation = deg_to_rad(0)
			bg_parallax.get_node("Sprite").texture = PARALLAX_BG
			bg_parallax.autoscroll = Vector2(40.0, 40.0)
	var cars_counted := 0
	for car in get_children():
		if car.scene_file_path != "res://scenes/game/car.tscn": continue
		cars_counted += 1
		if loop_type == 1:
			if car.progress < 461 and car.progress_ratio > 0:
				car.z_index = 2
			else:
				car.z_index = 0
	current_cars = cars_counted

func get_added_cars() -> int:
	return current_cars - initial_cars
