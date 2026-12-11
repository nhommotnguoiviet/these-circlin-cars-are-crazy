extends CanvasLayer

@onready var rect: ColorRect = $Rect
@onready var material := rect.material as ShaderMaterial

var _busy := false

func _ready() -> void:
	rect.visible = false

func transition_to_scene(scene_path: String, duration := 0.6) -> void:
	
	if _busy:
		return
	_busy = true
	
	material.set_shader_parameter("progress", 0.0)
	rect.visible = true
	rect.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(material, "shader_parameter/progress", 1.0, duration)
	await tween.finished
	
	get_tree().change_scene_to_file(scene_path)
	
	await get_tree().process_frame
	
	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(material, "shader_parameter/progress", 0.0, duration)
	
	await tween.finished
	
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.visible = false
	
	_busy = false

func transition_with_lambda(lambda: Callable, duration := 0.6) -> void:
	
	if _busy:
		return
	_busy = true
	
	material.set_shader_parameter("progress", 0.0)
	rect.visible = true
	rect.mouse_filter = Control.MOUSE_FILTER_STOP
	
	var tween := create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(material, "shader_parameter/progress", 1.0, duration)
	await tween.finished
	
	await lambda.call()
	
	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(material, "shader_parameter/progress", 0.0, duration)
	
	await tween.finished
	
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.visible = false
	
	_busy = false
