extends Node
class_name EncounterManager

# ---------------------------------------------------------------------------
# Encounter manager — spawns and tracks N training enemies, waves, and
# "TRAINING COMPLETE" condition when all enemies are dead.
# ---------------------------------------------------------------------------

@export var enemy_count: int = 5
@export var enemy_scene: PackedScene = null
@export var spawn_positions: Array = []

var active_enemies: Array = []
var wave_complete: bool = false

signal enemy_spawned(enemy: TrainingEnemy)
signal encounter_complete()

func _ready() -> void:
	if enemy_scene == null:
		enemy_scene = load("res://src/characters/enemies/training_enemy.tscn")
	_spawn_enemies()

func _spawn_enemies() -> void:
	var player: Player = get_tree().get_first_node_in_group("player")
	if not player:
		push_error("EncounterManager: no Player node in group 'player'")
		return

	if spawn_positions.is_empty():
		# Default circle spawn around origin
		for i in enemy_count:
			var angle: float = float(i) / float(enemy_count) * TAU
			var radius: float = 6.0
			var pos: Vector3 = Vector3(sin(angle) * radius, 0.0, cos(angle) * radius)
			spawn_positions.append(pos)

	for i in enemy_count:
		var enemy: TrainingEnemy = enemy_scene.instantiate() as TrainingEnemy
		var spawn_pos: Vector3 = spawn_positions[i] if i < spawn_positions.size() else Vector3(0, 0, 0)
		enemy.global_position = spawn_pos
		enemy.set_target(player)
		add_child(enemy)
		active_enemies.append(enemy)
		enemy.health_changed.connect(_on_enemy_health_changed)
		enemy.enemy_died.connect(_on_enemy_died)
		enemy_spawned.emit(enemy)

func _on_enemy_health_changed(current: float, maximum: float) -> void:
	# Optional: update HUD via signal
	pass

func _on_enemy_died(enemy: TrainingEnemy) -> void:
	active_enemies.erase(enemy)
	if active_enemies.is_empty() and not wave_complete:
		wave_complete = true
		encounter_complete.emit()

func get_remaining() -> int:
	return active_enemies.size()

func is_complete() -> bool:
	return wave_complete