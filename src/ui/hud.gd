extends CanvasLayer
class_name HUD

# ---------------------------------------------------------------------------
# Minimalist HUD: health bar, enemy counter, TRAINING COMPLETE overlay.
# ---------------------------------------------------------------------------

@export var health_bar: ProgressBar = null
@export var enemy_counter: Label = null
@export var complete_overlay: Control = null
@export var complete_label: Label = null
@export var restart_hint: Label = null

var encounter_manager: EncounterManager = null
var player: Player = null

func _ready() -> void:
	encounter_manager = get_node_or_null("/root/EncounterManager")
	if not encounter_manager:
		var mgr = EncounterManager.new()
		get_tree().get_root().add_child(mgr)
		encounter_manager = mgr
	player = get_tree().get_first_node_in_group("player")
	if player:
		player.health_changed.connect(_on_player_health_changed)
	if encounter_manager:
		encounter_manager.encounter_complete.connect(_on_encounter_complete)
		_update_enemy_counter(encounter_manager.get_remaining())
	if complete_overlay:
		complete_overlay.hide()
	if restart_hint:
		restart_hint.hide()

func _process(delta: float) -> void:
	if restart_hint and complete_overlay and complete_overlay.visible:
		if Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()

func _on_player_health_changed(current: float, maximum: float) -> void:
	if health_bar:
		health_bar.max_value = maximum
		health_bar.value = current

func _update_enemy_counter(remaining: int) -> void:
	if enemy_counter:
		enemy_counter.text = "REMAINING: " + str(remaining)

func _on_encounter_complete() -> void:
	if complete_overlay:
		complete_overlay.show()
	if complete_label:
		complete_label.text = "TRAINING COMPLETE"
	if restart_hint:
		restart_hint.show()