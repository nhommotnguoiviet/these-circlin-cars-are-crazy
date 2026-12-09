extends PathFollow2D

enum CarType { PLAYER, NORMAL, POLICE }

signal collided(car_a: Node, car_b: Node)
signal end_of_road(road: Node)

@export var car_type: CarType

@onready var area: Area2D = $Area
@onready var sprite: Sprite2D = $Sprite

func _process(delta: float) -> void:
	
	var main := get_parent().get_parent()
	if main.crashed: return
	var parent_name = get_parent().name
	if parent_name.begins_with("LeftPath"): return
	
	var increment_amount: float = main.loop_path.move_speed * main.loop_path.pixels_per_speed * delta
	var max_progress = get_parent().curve.get_baked_length()
	if parent_name.begins_with("RightPath"):
		if increment_amount + progress > max_progress:
			progress = max_progress
		else:
			progress += increment_amount
		if progress == max_progress:
			end_of_road.emit(get_parent())
			print("yay")
	else:
		progress += increment_amount

func _on_area_entered(hit: Area2D) -> void:
	if scene_file_path != hit.get_parent().scene_file_path:
		return
	if get_instance_id() < hit.get_parent().get_instance_id() and get_parent().name.begins_with("LoopPath") and hit.get_parent().get_parent().name.begins_with("LoopPath"):
		collided.emit(self, hit.get_parent())

func set_car_type(data: Array) -> void:
	car_type = data[0]
	sprite.texture = load(data[1])
	if data.size() > 2:
		progress_ratio = data[2]
