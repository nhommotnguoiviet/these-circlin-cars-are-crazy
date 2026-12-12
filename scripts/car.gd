extends PathFollow2D

const PLAYER_CAR = preload("uid://di6bi6wrtja6f")
var cars := [
	preload("res://assets/sprites/car-1.png"),
	preload("res://assets/sprites/car-2.png"),
	preload("res://assets/sprites/car-3.png"),
	preload("res://assets/sprites/car-4.png"),
	preload("res://assets/sprites/car-5.png"),
]

@export_enum("Player", "Normal") var CarType: int

signal collided(car_a: Node, car_b: Node)
signal end_of_road()

@onready var area: Area2D = $Area
@onready var sprite: Sprite2D = $Sprite

var active := true

func _physics_process(_delta: float) -> void:
	for hit in area.get_overlapping_areas():
		var hit_parent = hit.get_parent()
		if scene_file_path != hit_parent.scene_file_path:
			return
		if not (hit_parent.progress < (progress + 128) and hit_parent.progress > (progress - 128)):
			return
		var main := get_tree().current_scene
		if not main or main.crashed:
			return
		if get_instance_id() < hit_parent.get_instance_id() and get_parent().name.begins_with("LoopPath") and hit_parent.get_parent().name.begins_with("LoopPath"):
			collided.emit(self, hit_parent)

func _process(delta: float) -> void:
	if not active: return
	
	var main := get_tree().current_scene
	
	if main.scene_file_path == "res://scenes/game/main.tscn" and main.current_stage >= main.stages.size():
		return
	
	if main.scene_file_path == "res://scenes/game/main.tscn":
		if main.crashed: return
		var parent_name = get_parent().name
		if parent_name.begins_with("LeftPath"): return
		
		var loop_path = main.stages[main.current_stage].get_node("LoopPath")
		var increment_amount: float = loop_path.move_speed * loop_path.pixels_per_speed * delta
		var max_progress = get_parent().curve.get_baked_length()
		if parent_name.begins_with("RightPath"):
			if increment_amount + progress > max_progress:
				progress = max_progress
			else:
				progress += increment_amount
			if progress == max_progress and active:
				end_of_road.emit()
		else:
			progress += increment_amount
	else:
		var loop_path = $"../../LoopPath"
		var increment_amount: float = loop_path.move_speed * loop_path.pixels_per_speed * delta
		var max_progress = get_parent().curve.get_baked_length()
		if not $"..".name.begins_with("LoopPath"):
			if increment_amount + progress > max_progress:
				progress = max_progress
			else:
				progress += increment_amount
			if progress == max_progress and active:
				end_of_road.emit()
		else:
			progress += increment_amount

func set_car_type(data: Array) -> void:
	CarType = data[0]
	if data[0] == 0:
		sprite.texture = PLAYER_CAR
	else:
		sprite.texture = cars.pick_random()
	if data.size() > 1:
		progress_ratio = data[1]
