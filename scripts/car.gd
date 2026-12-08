extends PathFollow2D

enum CarType { PLAYER, NORMAL, POLICE }

signal collided(car_a, car_b)

@export var car_type: CarType

@onready var area: Area2D = $Area
@onready var sprite: Sprite2D = $Sprite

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
