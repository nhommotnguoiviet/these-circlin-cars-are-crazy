extends Control

signal finished

@onready var body_label: Label = $Body
@onready var text_finished_delay: Timer = $TextFinishedDelay
@onready var image: Sprite2D = $PortraitFrame/Image
@onready var name_label: Label = $Name
@onready var blip: AudioStreamPlayer = $Blip
@onready var portrait_frame: Sprite2D = $PortraitFrame
@onready var dialogue_background: Sprite2D = $DialogueBackground

const COMMA_MULTIPLIER: float = 3.0
const END_MULTIPLIER: float = 9.0

var typing_speed: float = 25

func _ready() -> void:
	text_finished_delay.start()
	await text_finished_delay.timeout
	await start_dialogue("res://assets/sprites/lil-guy.png", "Lil' Guy", "I heard that there was a spot for the best cab driver in town...")
	await start_dialogue("res://assets/sprites/lil-guy.png", "Lil' Guy", "Maybe, maybe I can compete?")
	await start_dialogue("res://assets/sprites/lil-guy.png", "Lil' Guy", "Let's have a go, and get that fking job!")
	finished.emit()

func start_dialogue(image_path: String, name_text: String, body_text: String):
	portrait_frame.visible = true
	name_label.visible = true
	body_label.visible = true
	dialogue_background.visible = true
	image.texture = load(image_path)
	name_label.text = name_text
	await _display_text(body_text, body_label)
	portrait_frame.visible = false
	name_label.visible = false
	body_label.visible = false
	dialogue_background.visible = false

func _display_text(text: String, label: Label) -> void:
	label.text = text
	label.visible_characters = 0
	var base_delay: float = 1.0 / typing_speed
	var total: int = label.get_total_character_count()

	for i in total:
		label.visible_characters = i + 1
		blip.play()

		var delay: float = base_delay
		match text[i]:
			",":
				delay *= COMMA_MULTIPLIER
			".", "?", "!":
				delay *= END_MULTIPLIER

		await get_tree().create_timer(delay).timeout

	text_finished_delay.start()
	await text_finished_delay.timeout
