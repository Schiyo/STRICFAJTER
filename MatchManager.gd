extends Node

signal score_changed

const ARENA_SCENE: String = "res://Stage1/arena_stage1.tscn"
const MENU_SCENE: String = "res://Stage1/MainMenu.tscn"

@export var wins_needed: int = 3

var vs_cpu: bool = false
var cpu_difficulty: int = 1
var selected_map: int = 0
var p1_character: int = 0
var p2_character: int = 1
var player1_score: int = 0
var player2_score: int = 0
var round_over: bool = false
var match_over: bool = false
var winner: int = 0
var round_number: int:
	get:
		return player1_score + player2_score + 1
var time_left: float:
	get:
		return round_clock.time_left

@onready var round_clock: Timer = $RoundClock
@onready var round_break: Timer = $RoundBreak

func start_match(first_character: int, second_character: int, map_choice: int = 0) -> void:
	selected_map = map_choice
	p1_character = first_character
	p2_character = second_character
	rematch()

func rematch() -> void:
	round_clock.stop()
	round_clock.paused = false
	round_break.stop()
	player1_score = 0
	player2_score = 0
	winner = 0
	round_over = false
	match_over = false
	get_tree().change_scene_to_file(ARENA_SCENE)

func enter_arena() -> void:
	round_clock.paused = false
	round_clock.start()
	Audio.play_fight()

func leave_match() -> void:
	get_tree().paused = false
	round_clock.stop()
	round_clock.paused = false
	round_break.stop()
	round_over = true
	match_over = true
	get_tree().change_scene_to_file(MENU_SCENE)

func player_won(player_number: int) -> void:
	if round_over or match_over or (player_number != 1 and player_number != 2):
		return
	round_over = true
	round_clock.paused = true
	if player_number == 1:
		player1_score += 1
	else:
		player2_score += 1
	if player1_score >= wins_needed or player2_score >= wins_needed:
		winner = player_number
		match_over = true
	else:
		round_break.start()
	score_changed.emit()

func _on_round_break_timeout() -> void:
	if match_over:
		return
	round_over = false
	get_tree().reload_current_scene()

func _on_round_clock_timeout() -> void:
	if round_over or match_over:
		return
	var first_health: int = 0
	var second_health: int = 0
	for node in get_tree().get_nodes_in_group("Fighters"):
		var fighter: FighterCore = node as FighterCore
		if fighter == null:
			continue
		if fighter.player_number == 1:
			first_health = fighter.health
		else:
			second_health = fighter.health
	if first_health == second_health:
		round_over = true
		round_break.start()
		score_changed.emit()
	else:
		player_won(1 if first_health > second_health else 2)
