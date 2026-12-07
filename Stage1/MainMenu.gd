extends Control

@onready var options: VBoxContainer = $Center/Panel/Options
@onready var settings: VBoxContainer = $Center/Panel/SettingsOptions
@onready var music_slider: HSlider = $Center/Panel/SettingsOptions/MusicSlider
@onready var sfx_slider: HSlider = $Center/Panel/SettingsOptions/SFXSlider

func _ready() -> void:
	Audio.play_menu()
	music_slider.set_value_no_signal(Audio.music_volume)
	sfx_slider.set_value_no_signal(Audio.sfx_volume)
	_update_labels()
	options.get_node("PlayPvP").grab_focus()

func _play(vs_cpu: bool) -> void:
	MatchManager.vs_cpu = vs_cpu
	get_tree().change_scene_to_file("res://Stage1/CharacterSelect.tscn")

func _quit() -> void:
	get_tree().quit()

func _open_settings() -> void:
	options.hide()
	settings.show()
	music_slider.grab_focus()

func _close_settings() -> void:
	settings.hide()
	options.show()
	options.get_node("Settings").grab_focus()

func _music_changed(value: float) -> void:
	Audio.set_music_volume(value)
	_update_labels()

func _sfx_changed(value: float) -> void:
	Audio.set_sfx_volume(value)
	_update_labels()

func _update_labels() -> void:
	$Center/Panel/SettingsOptions/MusicLabel.text = "MUSIC VOLUME: %d%%" % int(music_slider.value)
	$Center/Panel/SettingsOptions/SFXLabel.text = "SOUND EFFECTS: %d%%" % int(sfx_slider.value)

func _reset_audio() -> void:
	music_slider.value = Audio.DEFAULT_MUSIC_VOLUME
	sfx_slider.value = Audio.DEFAULT_SFX_VOLUME
