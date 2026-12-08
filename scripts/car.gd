extends PathFollow2D

enum CarType { PLAYER, NORMAL, POLICE }

signal collided

@export var car_type: CarType

@onready var area: Area2D = $Area
@onready var sprite: Sprite2D = $Sprite

func _on_area_entered(hit: Area2D) -> void:
	if scene_file_path != hit.get_parent().scene_file_path:
		return
	
	if area.get_instance_id() < hit.get_instance_id():
		collided.emit()

func set_car_type(type: CarType, texture_path: String) -> void:
	sprite.texture = load(texture_path)
	car_type = type
