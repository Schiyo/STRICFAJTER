extends Node
class_name CPUController

enum State { WAIT, APPROACH, ATTACK, RETREAT }

@export var difficulties: Array[CPUProfile] = []
@export_range(0.0, 20.0, 1.0) var reach_margin: float = 4.0
@export_range(0.0, 60.0, 1.0) var retreat_distance: float = 18.0

var fighter: FighterCore
var opponent: FighterCore
var difficulty_id: int = 1
var state: State = State.WAIT
var profile: CPUProfile
var decision_due: bool = false

@onready var decision_timer: Timer = $DecisionTimer

func _ready() -> void:
	profile = CPUProfile.new()
	if not difficulties.is_empty():
		var selected: CPUProfile = difficulties[clampi(difficulty_id, 0, difficulties.size() - 1)]
		if selected != null:
			profile = selected
	_wait()

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(fighter) or not is_instance_valid(opponent):
		return
	fighter.cpu_direction = 0.0
	if MatchManager.round_over or MatchManager.match_over:
		decision_timer.stop()
		return
	if fighter.is_hurt:
		if state != State.WAIT or decision_due:
			_wait()
		return
	if state == State.ATTACK:
		if not fighter.is_attacking:
			_wait()
		return
	if decision_due:
		decision_due = false
		_decide()
	if state == State.APPROACH:
		_approach()
	elif state == State.RETREAT:
		if absf(_horizontal_gap()) < _reach_limits().y + retreat_distance:
			fighter.cpu_direction = -_direction_to_opponent()

func _decide() -> void:
	var distance: float = absf(_horizontal_gap())
	var reach: Vector2 = _reach_limits()
	var in_range: bool = fighter.hitbox.overlaps_area(opponent.get_node("Hurtbox") as Area2D)
	if in_range and randf() < profile.aggression:
		state = State.ATTACK
		fighter.cpu_attack_requested = "Punch" if randf() < 0.5 else "Kick"
		return
	if distance < reach.x:
		state = State.RETREAT
	elif distance > reach.y or not in_range:
		state = State.APPROACH
		if fighter.is_on_floor() and not opponent.is_on_floor() and distance < reach.y + 35.0:
			if randf() < profile.jump_chance:
				fighter.cpu_jump_requested = true
	elif randf() < profile.retreat_chance:
		state = State.RETREAT
	else:
		state = State.WAIT
	decision_timer.start(profile.reaction_time)

func _approach() -> void:
	var reach: Vector2 = _reach_limits()
	var distance: float = absf(_horizontal_gap())
	if distance > reach.y:
		fighter.cpu_direction = _direction_to_opponent()
	elif distance < reach.x:
		fighter.cpu_direction = -_direction_to_opponent()

func _horizontal_gap() -> float:
	var own_shape: CollisionShape2D = fighter.get_node("Hurtbox/HurtShape")
	var rival_shape: CollisionShape2D = opponent.get_node("Hurtbox/HurtShape")
	return rival_shape.global_position.x - own_shape.global_position.x

func _direction_to_opponent() -> float:
	return 1.0 if _horizontal_gap() >= 0.0 else -1.0

func _reach_limits() -> Vector2:
	var strike: CollisionShape2D = fighter.get_node("Hitbox/StrikeShape")
	var hurt: CollisionShape2D = opponent.get_node("Hurtbox/HurtShape")
	var half_width: float = (strike.shape.get_rect().size.x + hurt.shape.get_rect().size.x) * 0.5
	var near: float = maxf(0.0, fighter.hitbox_distance - half_width + reach_margin)
	var far: float = maxf(near + 1.0, fighter.hitbox_distance + half_width - reach_margin)
	return Vector2(near, far)

func _wait() -> void:
	state = State.WAIT
	decision_due = false
	decision_timer.start(profile.reaction_time)

func _on_decision_timer_timeout() -> void:
	decision_due = true
