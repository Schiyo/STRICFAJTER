extends Node2D

@export var roster: FighterRoster
@export var alternate_maps: Array[PackedScene] = []
@export var cpu_controller_scene: PackedScene
var first: FighterCore
var second: FighterCore

func _ready() -> void:
	_setup_map()
	first = _spawn_fighter(1, MatchManager.p1_character, $SpawnP1.position)
	second = _spawn_fighter(2, MatchManager.p2_character, $SpawnP2.position)
	if MatchManager.vs_cpu:
		var controller: CPUController = cpu_controller_scene.instantiate() as CPUController
		controller.fighter = second
		controller.opponent = first
		controller.difficulty_id = MatchManager.cpu_difficulty
		add_child(controller)
	MatchManager.enter_arena()

func _spawn_fighter(player_number: int, character: int, spawn_position: Vector2) -> FighterCore:
	var choice: FighterChoice = roster.fighters[character]
	var fighter: FighterCore = choice.fighter_scene.instantiate() as FighterCore
	fighter.player_number = player_number
	fighter.cpu_controlled = player_number == 2 and MatchManager.vs_cpu
	fighter.fighter_name = choice.display_name
	fighter.position = spawn_position + Vector2(0.0, choice.spawn_y_offset)
	add_child(fighter)
	return fighter

func _physics_process(_delta: float) -> void:
	if MatchManager.round_over or MatchManager.match_over:
		return
	_resolve_pushboxes()

func _resolve_pushboxes() -> void:
	var a: Rect2 = _pushbox(first)
	var b: Rect2 = _pushbox(second)
	if not a.intersects(b):
		return
	var left: FighterCore = first if a.get_center().x <= b.get_center().x else second
	var right: FighterCore = second if left == first else first
	var overlap: float = _pushbox(left).end.x - _pushbox(right).position.x
	if overlap <= 0.0:
		return
	left.move_and_collide(Vector2(-overlap * 0.5, 0.0))
	right.move_and_collide(Vector2(overlap * 0.5, 0.0))
	overlap = _pushbox(left).end.x - _pushbox(right).position.x
	if overlap > 0.0:
		right.move_and_collide(Vector2(overlap, 0.0))
	overlap = _pushbox(left).end.x - _pushbox(right).position.x
	if overlap > 0.0:
		left.move_and_collide(Vector2(-overlap, 0.0))

func _pushbox(fighter: FighterCore) -> Rect2:
	var rect: Rect2 = fighter.body_shape.shape.get_rect()
	rect.position += fighter.body_shape.global_position
	return rect

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("rematch") and MatchManager.match_over:
		MatchManager.rematch()
		get_viewport().set_input_as_handled()

func _setup_map() -> void:
	var index: int = MatchManager.selected_map - 1
	if index < 0 or index >= alternate_maps.size():
		return
	var map_scene: PackedScene = alternate_maps[index]
	if map_scene == null:
		return
	var old_map: Node2D = $Map
	var new_map: Node2D = map_scene.instantiate() as Node2D
	new_map.transform = old_map.transform
	remove_child(old_map)
	old_map.queue_free()
	new_map.name = "Map"
	add_child(new_map)
