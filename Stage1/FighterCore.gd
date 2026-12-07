class_name FighterCore
extends CharacterBody2D
signal health_changed(player_number: int, current_health: int, maximum_health: int)

@export var speed: float = 200.0
@export var jump_velocity: float = -350.0
@export var max_health: int = 100
@export var punch_damage: int = 10
@export var kick_damage: int = 12
@export var faces_right_unflipped: bool = true
@export var punch_active_frame: int = 1
@export var kick_active_frame: int = 3
@export var kick_last_active_frame: int = -1
@export var hitbox_distance: float = 24.0
@export var knockback_speed: float = 85.0
@export var hurt_duration: float = 0.35
var cpu_controlled: bool = false
var cpu_direction: float = 0.0
var cpu_jump_requested: bool = false
var cpu_attack_requested: String = ""
var player_number: int = 1
var fighter_name: String = ""
var health: int = 100
var is_attacking: bool = false
var is_hurt: bool = false
var facing_direction: int = 1
var attack_name: String = ""
var already_hit: bool = false
var hurt_time: float = 0.0
var knockback_velocity: float = 0.0
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var body_shape: CollisionShape2D = $Collision
@onready var hitbox: Area2D = $Hitbox
@onready var attack1_sound: AudioStreamPlayer = $Attack1Sound
@onready var attack2_sound: AudioStreamPlayer = $Attack2Sound

func _ready() -> void:
	health = max_health
	health_changed.emit(player_number, health, max_health)
	sprite.play("Idle")

func _physics_process(delta: float) -> void:
	var direction: float = cpu_direction if cpu_controlled else Input.get_axis(_action("left"), _action("right"))
	var wants_jump: bool = cpu_jump_requested if cpu_controlled else Input.is_action_just_pressed(_action("jump"))
	var requested_attack: String = cpu_attack_requested if cpu_controlled else _keyboard_attack()
	cpu_jump_requested = false
	cpu_attack_requested = ""
	if MatchManager.round_over or MatchManager.match_over:
		velocity = Vector2.ZERO
		return

	_face_opponent()
	if is_hurt:
		hurt_time -= delta
		if hurt_time <= 0.0:
			is_hurt = false

	if not is_on_floor():
		velocity += get_gravity() * delta

	if is_hurt:
		velocity.x = knockback_velocity
		knockback_velocity = move_toward(knockback_velocity, 0.0, knockback_speed * 4.0 * delta)
	elif is_attacking:
		if not is_on_floor():
			velocity.x = direction * speed
		else:
			velocity.x = 0.0
	else:
		velocity.x = direction * speed
		if wants_jump and is_on_floor():
			velocity.y = jump_velocity
		if not requested_attack.is_empty():
			_begin_attack(requested_attack)
	move_and_slide()

	if is_attacking:
		_check_hitbox()
	elif not is_hurt:
		_play_movement_animation()

func _keyboard_attack() -> String:
	if Input.is_action_just_pressed(_action("punch")):
		return "Punch"
	if Input.is_action_just_pressed(_action("kick")):
		return "Kick"
	return ""

func _action(action: String) -> String:
	if player_number == 1:
		match action:
			"left": return "move_left"
			"right": return "move_right"
			"jump": return "jump"
			"punch": return "punch"
			"kick": return "kick"
	return "p2_" + action

func _face_opponent() -> void:
	if not is_attacking and not is_hurt:
		for fighter in get_tree().get_nodes_in_group("Fighters"):
			if fighter != self and fighter.player_number != player_number:
				facing_direction = 1 if fighter.global_position.x >= global_position.x else -1
				break
	sprite.flip_h = (facing_direction == 1) != faces_right_unflipped
	hitbox.position.x = body_shape.position.x + facing_direction * hitbox_distance

func _begin_attack(name: String) -> void:
	if not sprite.sprite_frames.has_animation(name):
		return
	is_attacking = true
	attack_name = name
	already_hit = false
	if is_on_floor():
		velocity.x = 0.0
	sprite.stop()
	sprite.play(name)

func _check_hitbox() -> void:
	if already_hit:
		return
	var current_frame: int = sprite.frame
	var active: bool = false
	if attack_name == "Punch":
		active = current_frame >= punch_active_frame
	elif attack_name == "Kick":
		active = current_frame >= kick_active_frame and (kick_last_active_frame < 0 or current_frame <= kick_last_active_frame)
	if not active:
		return

	for area in hitbox.get_overlapping_areas():
		var rival: FighterCore = area.get_parent() as FighterCore
		if rival == null or rival == self or rival.player_number == player_number:
			continue
		if rival.health <= 0 or MatchManager.round_over or MatchManager.match_over:
			continue
		already_hit = true
		var sound: AudioStreamPlayer = attack2_sound if attack_name == "Kick" else attack1_sound
		if sound.stream != null:
			sound.play()
		rival.take_damage(kick_damage if attack_name == "Kick" else punch_damage, facing_direction)
		break

func _on_animation_finished() -> void:
	if is_attacking and sprite.animation == attack_name:
		is_attacking = false
		attack_name = ""


func _play_movement_animation() -> void:
	var name: String = "Idle"
	if not is_on_floor() and sprite.sprite_frames.has_animation("Jump"):
		name = "Fall" if velocity.y > 0.0 and sprite.sprite_frames.has_animation("Fall") else "Jump"
	elif absf(velocity.x) > 0.1:
		name = "Walk"
	if sprite.sprite_frames.has_animation(name):
		if sprite.animation != name or not sprite.is_playing():
			sprite.play(name)

func take_damage(damage: int, hit_direction: int = 0) -> void:
	if health <= 0 or MatchManager.round_over or MatchManager.match_over:
		return
	health = maxi(health - damage, 0)
	health_changed.emit(player_number, health, max_health)
	is_attacking = false
	attack_name = ""
	already_hit = true
	is_hurt = true
	hurt_time = hurt_duration
	knockback_velocity = float(hit_direction) * knockback_speed
	if sprite.sprite_frames.has_animation("Hurt"):
		sprite.play("Hurt")
	if health == 0:
		if sprite.sprite_frames.has_animation("Death"):
			sprite.play("Death")
		MatchManager.player_won(2 if player_number == 1 else 1)
