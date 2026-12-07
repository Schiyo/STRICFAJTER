extends Control

@export var roster: FighterRoster

var p1_choice: int = 0
var p2_choice: int = 1

@onready var p1_preview: TextureRect = $P1Preview
@onready var p2_preview: TextureRect = $P2Preview
@onready var p1_character_name: Label = $P1CharacterName
@onready var p2_character_name: Label = $P2CharacterName

func _ready() -> void:
	Audio.play_menu()
	$MapSelect.select(MatchManager.selected_map)
	$DifficultySelect.select(MatchManager.cpu_difficulty)
	$DifficultySelect.visible = MatchManager.vs_cpu
	$DifficultyLabel.visible = MatchManager.vs_cpu
	if MatchManager.vs_cpu:
		$Choose.text = "SELECT FIGHTER - VS CPU"
		$P2Label.text = "CPU OPPONENT"
	_update_previews()
	$P1Fighter.grab_focus()

func _choose(player: int, character: int) -> void:
	if player == 1:
		p1_choice = character
	else:
		p2_choice = character
	_update_previews()

func _update_previews() -> void:
	var first: FighterChoice = roster.fighters[p1_choice]
	var second: FighterChoice = roster.fighters[p2_choice]
	p1_preview.texture = first.preview
	p2_preview.texture = second.preview
	p1_preview.flip_h = not first.faces_right
	p2_preview.flip_h = second.faces_right
	p1_character_name.text = first.display_name
	p2_character_name.text = second.display_name

func _start() -> void:
	if MatchManager.vs_cpu:
		MatchManager.cpu_difficulty = $DifficultySelect.get_selected_id()
	MatchManager.start_match(p1_choice, p2_choice, $MapSelect.get_selected_id())

func _back() -> void:
	get_tree().change_scene_to_file("res://Stage1/MainMenu.tscn")
