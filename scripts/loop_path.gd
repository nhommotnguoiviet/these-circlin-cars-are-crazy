extends Path2D

@export var pixels_per_speed: float = 75.0
var move_speed: float = 1.0

var initial_cars: int = 0
var current_cars: int = 0

func _ready() -> void:
	for car in get_children():
		if car.scene_file_path != "res://scenes/game/car.tscn": continue
		initial_cars += 1

func _process(delta: float) -> void:
	var cars_counted := 0
	for car in get_children():
		if car.scene_file_path != "res://scenes/game/car.tscn": continue
		if not get_parent().crashed:
			car.progress += move_speed * delta * pixels_per_speed
		cars_counted += 1
	current_cars = cars_counted

func get_added_cars() -> int:
	return initial_cars - current_cars
