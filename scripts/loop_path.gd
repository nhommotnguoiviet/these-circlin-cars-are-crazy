extends Path2D

@export var move_speed: float = 1

var initial_cars: int = 0
var current_cars: int = 0

func _ready() -> void:
	for car in get_children():
		if not car is PathFollow2D: continue
		initial_cars += 1

func _process(delta: float) -> void:
	var cars_counted := 0
	for car in get_children():
		if not car is PathFollow2D: continue
		car.progress_ratio += move_speed / 10 * delta
		cars_counted += 1
	current_cars = cars_counted

func get_added_cars() -> int:
	return initial_cars - current_cars
