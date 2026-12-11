extends Control

@onready var bg_parallax: Parallax2D = $BGParallax
@onready var back_button: Button = $BackButton
@onready var master_volume: HSlider = $MasterVolume
@onready var sfx_volume: HSlider = $SFXVolume
@onready var music_volume: HSlider = $MusicVolume

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("escape") and visible:
		_back_to_menu()

func _ready() -> void:
	bg_parallax.visible = true
	_setup_slider(master_volume, "Master")
	_setup_slider(sfx_volume, "SFX")
	_setup_slider(music_volume, "Music")

func _on_back_button_pressed() -> void:
	_back_to_menu()

func _back_to_menu() -> void:
	Transition.transition_with_lambda(func():
		visible = false
	, 1)

func _setup_slider(slider: HSlider, bus_name: String) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus == -1:
		push_warning("Audio bus '%s' not found" % bus_name)
		return
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.01
	slider.value = db_to_linear(AudioServer.get_bus_volume_db(bus))
	slider.value_changed.connect(func(v: float) -> void:
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(v, 0.0001)))
		AudioServer.set_bus_mute(bus, v <= 0.001))
