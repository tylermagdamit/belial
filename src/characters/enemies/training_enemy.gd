extends CharacterBody3D
class_name TrainingEnemy

# ---------------------------------------------------------------------------
# VR Training Enemy — combat dummy with staggered states, hit flash, health
# bar, knockback, and death particles. Driven by AnimationPlayer hooks.
# ---------------------------------------------------------------------------

@export var move_speed: float = 3.5
@export var gravity: float = -38.0
@export var detection_range: float = 12.0
@export var attack_range: float = 2.0
@export var attack_cooldown: float = 1.8
@export var stagger_threshold: float = 3.0
@export var health_max: float = 40.0

@export var animation_player: AnimationPlayer = null
@export var hitbox: Area3D = null
@export var hurtbox: Area3D = null
@export var health_bar: ProgressBar = null
@export var flash_shader: ShaderMaterial = null

var health: float = 40.0
var velocity: Vector3 = Vector3.ZERO
var is_on_floor: bool = false
var is_staggered: bool = false
var is_dead: bool = false
var attack_timer: float = 0.0
var stagger_timer: float = 0.0
var hit_flash_timer: float = 0.0
var target: Node3D = null

var hitstop_timer: float = 0.0

signal health_changed(current: float, maximum: float)
signal enemy_died(enemy: TrainingEnemy)

func _ready() -> void:
	health = health_max
	if health_bar:
		health_bar.max_value = health_max
		health_bar.value = health_max
	if animation_player:
		animation_player.play("Idle")
	if hurtbox and hurtbox.has_method("connect"):
		# hurtbox signals handled externally by Hitbox/Hurtbox system
		pass

func _physics_process(delta: float) -> void:
	if hitstop_timer > 0:
		hitstop_timer -= delta
		return
	if is_dead:
		velocity = Vector3.ZERO
		move_and_slide()
		return

	is_on_floor = is_on_floor()

	_attack_tick(delta)
	_stagger_tick(delta)
	_flash_tick(delta)

	if is_staggered:
		velocity = velocity.move_toward(Vector3.ZERO, 20.0 * delta)
		move_and_slide()
		return

	if target:
		var to_target: Vector3 = (target.global_position - global_position).normalized()
		var dist: float = global_position.distance_to(target.global_position)
		if dist > attack_range:
			var move_dir: Vector3 = to_target
			move_dir.y = 0
			move_dir = move_dir.normalized()
			velocity = move_dir * move_speed
			if animation_player:
				animation_player.play("Chase")
		else:
			velocity = Vector3.ZERO
			if animation_player:
				animation_player.play("Idle")
			if attack_timer <= 0:
				_attack()
	else:
		velocity = velocity.move_toward(Vector3.ZERO, 10.0 * delta)
		if animation_player:
			animation_player.play("Idle")

	if not is_on_floor:
		velocity.y += gravity * delta
	move_and_slide()

func _attack_tick(delta: float) -> void:
	if attack_timer > 0:
		attack_timer -= delta

func _stagger_tick(delta: float) -> void:
	if stagger_timer > 0:
		stagger_timer -= delta
		if stagger_timer <= 0:
			is_staggered = false
			if animation_player:
				animation_player.play("Idle")

func _flash_tick(delta: float) -> void:
	if hit_flash_timer > 0:
		hit_flash_timer -= delta
		if flash_shader:
			flash_shader.set_shader_parameter("flash_intensity", clamp(hit_flash_timer, 0.0, 1.0))

func _attack() -> void:
	attack_timer = attack_cooldown
	if animation_player:
		animation_player.play("Attack")
	if hitbox:
		hitbox.monitoring = true
		await get_tree().create_timer(0.25).timeout
		hitbox.monitoring = false

func apply_hit(data: HitData, knockback_dir: Vector3) -> void:
	if is_dead:
		return
	health -= data.damage
	health_changed.emit(health, health_max)
	if health_bar:
		health_bar.value = health
	hit_flash_timer = 0.25
	if flash_shader:
		flash_shader.set_shader_parameter("flash_intensity", 1.0)
	hitstop_timer = data.hitstop_duration
	var stagger_accum: float = data.stagger_value
	if stagger_accum >= stagger_threshold or health <= 0:
		_stagger(stagger_accum)
	if health <= 0:
		die()
	else:
		velocity = knockback_dir * data.knockback * 0.0015

func _stagger(value: float) -> void:
	is_staggered = true
	stagger_timer = 0.6 + value * 0.2
	if animation_player:
		animation_player.play("Hitstun")

func die() -> void:
	is_dead = true
	if animation_player:
		animation_player.play("Death")
	enemy_died.emit(self)
	# Disable collision after death anim
	set_deferred("collision/layer", 0)
	set_deferred("collision/mask", 0)

func set_target(new_target: Node3D) -> void:
	target = new_target

func is_alive() -> bool:
	return not is_dead