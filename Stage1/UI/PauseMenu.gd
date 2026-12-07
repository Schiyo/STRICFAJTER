extends CanvasLayer

@onready var overlay: ColorRect = $Overlay
@onready var resume_button: Button = $Overlay/Center/Panel/Options/Resume

func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("pause_game"):
		return
	get_viewport().set_input_as_handled()
	if MatchManager.match_over:
		MatchManager.leave_match()
	elif get_tree().paused:
		_resume()
	else:
		_pause()

func _pause() -> void:
	get_tree().paused = true
	overlay.show()
	resume_button.grab_focus()

func _resume() -> void:
	overlay.hide()
	resume_button.release_focus()
	get_tree().paused = false

func _main_menu() -> void:
	_resume()
	MatchManager.leave_match()
