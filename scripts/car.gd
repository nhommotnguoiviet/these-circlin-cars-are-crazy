extends PathFollow2D

enum CarType { PLAYER, NORMAL }

signal collided(car_a: Node, car_b: Node)
signal end_of_road()

@export var car_type: CarType

@onready var area: Area2D = $Area
@onready var sprite: Sprite2D = $Sprite

var active := true

func _process(delta: float) -> void:
	if not active: return
	
	var main := get_tree().current_scene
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

func _on_area_entered(hit: Area2D) -> void:
	var hit_parent = hit.get_parent()
	if scene_file_path != hit_parent.scene_file_path:
		return
	if not (hit_parent.progress < (progress + 64) and hit_parent.progress > (progress - 64)):
		return
	if get_instance_id() < hit_parent.get_instance_id() and get_parent().name.begins_with("LoopPath") and hit_parent.get_parent().name.begins_with("LoopPath"):
		collided.emit(self, hit_parent)

func set_car_type(data: Array) -> void:
	car_type = data[0]
	sprite.texture = load(data[1])
	if data.size() > 2:
		progress_ratio = data[2]
