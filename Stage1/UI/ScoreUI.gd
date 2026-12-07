extends CanvasLayer

@onready var p1_health: ProgressBar = $HUD/P1Health
@onready var p2_health: ProgressBar = $HUD/P2Health
@onready var score_label: Label = $HUD/ScoreLabel
@onready var result_overlay: ColorRect = $HUD/ResultOverlay
@onready var winner_label: Label = $HUD/ResultOverlay/Winner
@onready var rematch_button: Button = $HUD/ResultOverlay/Rematch

func _ready() -> void:
	$HUD/RoundLabel.text = "ROUND %d" % MatchManager.round_number
	MatchManager.score_changed.connect(update_display)
	update_display()
	call_deferred("_bind_fighters")

func _bind_fighters() -> void:
	for node in get_tree().get_nodes_in_group("Fighters"):
		var fighter: FighterCore = node as FighterCore
		if fighter == null:
			continue
		if not fighter.health_changed.is_connected(_on_health_changed):
			fighter.health_changed.connect(_on_health_changed)
		var name_label: Label = $HUD/P1Name if fighter.player_number == 1 else $HUD/P2Name
		name_label.text = fighter.fighter_name
		if MatchManager.vs_cpu and fighter.player_number == 2:
			name_label.text += " [CPU]"
		_on_health_changed(fighter.player_number, fighter.health, fighter.max_health)

func _on_health_changed(player_number: int, current_health: int, maximum_health: int) -> void:
	var bar: ProgressBar = p1_health if player_number == 1 else p2_health
	bar.max_value = maximum_health
	bar.value = current_health

func update_display() -> void:
	score_label.text = "%d - %d" % [MatchManager.player1_score, MatchManager.player2_score]
	result_overlay.visible = MatchManager.match_over and MatchManager.winner != 0
	if MatchManager.round_over and MatchManager.time_left <= 0.0 and not MatchManager.match_over:
		$RoundLabelTimer.stop()
		$HUD/RoundLabel.text = "TIME UP"
		$HUD/RoundLabel.show()
	if MatchManager.match_over and MatchManager.winner != 0:
		if MatchManager.vs_cpu:
			winner_label.text = "YOU WIN!" if MatchManager.winner == 1 else "CPU WINS!"
		else:
			winner_label.text = "PLAYER %d WINS!" % MatchManager.winner
		rematch_button.grab_focus.call_deferred()

func _rematch() -> void:
	MatchManager.rematch()

func _main_menu() -> void:
	MatchManager.leave_match()


func _process(_delta: float) -> void:
	$HUD/TimerLabel.text = str(ceili(MatchManager.time_left))

func _on_round_label_timeout() -> void:
	$HUD/RoundLabel.hide()
