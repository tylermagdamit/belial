extends Node
class_name MainMenu

# ---------------------------------------------------------------------------
# Death Stranding-inspired main menu — surreal, minimalist, cinematic.
# Handles transitioning from menu to vr_training_ground.
# ---------------------------------------------------------------------------

@onready var start_button: Button = $CanvasLayer/MenuContainer/ButtonContainer/StartButton
@onready var quit_button: Button = $CanvasLayer/MenuContainer/ButtonContainer/QuitButton

func _ready() -> void:
	start_button.pressed.connect(_on_start_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)

func _on_start_pressed() -> void:
	# Fade out then load training ground
	var tween: Tween = create_tween()
	tween.tween_property($CanvasLayer/MenuContainer/Background, "modulate:a", 0.0, 0.8)
	tween.tween_callback(callable.bind(_load_training_ground))
	tween.play()

func _load_training_ground() -> void:
	get_tree().change_scene_to_file("res://world/vr_training_ground/vr_training_ground.tscn")

func _on_quit_pressed() -> void:
	get_tree().quit()