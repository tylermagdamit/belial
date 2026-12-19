extends CharacterBody3D
class_name Player

# ---------------------------------------------------------------------------
# Heath — Player movement & combat controller.
# Camera-relative WASD, snappy acceleration/deceleration, coyote time,
# dash with i-frames + cancel, 0.15s input buffering for LMB/RMB/dash,
# state-machine driven combat (Idle, Run, Dash, AttackLight1-3, AttackHeavy,
# Hitstun), hitstop, camera shake, AnimationTree integration.
# ---------------------------------------------------------------------------

# Movement
@export var move_speed: float = 10.0
@export var accel: float = 22.0
@export var decel: float = 34.0
@export var air_accel: float = 16.0
@export var gravity: float = -38.0
@export var jump_velocity: float = 9.5

# Dodge / dash
@export var dash_speed: float = 26.0
@export var dash_duration: float = 0.24
@export var dash_cooldown: float = 0.48
@export var dash_iframe_duration: float = 0.18
@export var dash_cancel_window: float = 0.06

# Input buffering
@export var buffer_window: float = 0.15

# Coyote time
@export var coyote_time: float = 0.12

# Combat timing
@export var combo_reset_window: float = 0.55
@export var attack_cancel_window: float = 0.10

# Node refs (assigned in editor)
@export var camera_pivot: Node3D = null
@export var spring_arm: SpringArm3D = null
@export var animation_tree: AnimationTree = null
@export var state_machine: StateMachine = null
@export var right_hand_socket: BoneAttachment3D = null
@export var left_hand_socket: BoneAttachment3D = null
@export var hitbox_light: Area3D = null
@export var hurtbox: Area3D = null

# Internal state
var velocity: Vector3 = Vector3.ZERO
var is_on_floor: bool = false
var coyote_timer: float = 0.0

var dash_timer: float = 0.0
var dash_cooldown_timer: float = 0.0
var is_dashing: bool = false
var dash_direction: Vector3 = Vector3.ZERO
var iframe_timer: float = 0.0

var input_buffer_lmb: float = -1.0
var input_buffer_rmb: float = -1.0
var input_buffer_dash: float = -1.0

var combo_index: int = 0
var combo_timer: float = 0.0
var attack_lockout: float = 0.0

var hitstop_timer: float = 0.0
var hitstop_slowdown: float = 0.25

var invulnerable: bool = false
var health: float = 100.0

# AnimationTree parameters
const ANIM_TREE_IDLE: StringName = "parameters/Idle/blend_position"
const ANIM_TREE_RUN: StringName = "parameters/Run/blend_position"

signal health_changed(current: float, maximum: float)
signal hit_taken(damage: float, knockback: Vector3)
signal attack_started(attack_type: String)
signal dash_started(direction: Vector3)

func _ready() -> void:
	if not camera_pivot:
		camera_pivot = get_node_or_null("%CameraPivot")
	if not spring_arm:
		spring_arm = get_node_or_null("%SpringArm")
	if not animation_tree:
		animation_tree = get_node_or_null("Visuals/AnimationTree")
	if not state_machine:
		state_machine = get_node_or_null("StateMachine")
	if not right_hand_socket:
		right_hand_socket = get_node_or_null("Visuals/RightHandSocket")
	if not left_hand_socket:
		left_hand_socket = get_node_or_null("Visuals/LeftHandSocket")
	if not hitbox_light:
		hitbox_light = get_node_or_null("HitboxLight")
	if not hurtbox:
		hurtbox = get_node_or_null("Hurtbox")
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and spring_arm:
		spring_arm.rotation_degrees.x = clamp(
			spring_arm.rotation_degrees.x - event.relative.y * 0.1, -80, 80)
		camera_pivot.rotation_degrees.y += event.relative.x * 0.1

	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			input_buffer_lmb = buffer_window
		if event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			input_buffer_rmb = buffer_window

	if event is InputEventKey:
		if event.pressed and (event.keycode == KEY_SHIFT or event.keycode == KEY_SPACE):
			input_buffer_dash = buffer_window

func _physics_process(delta: float) -> void:
	if hitstop_timer > 0:
		hitstop_timer -= delta
		return

	var effective_delta: float = delta
	is_on_floor = is_on_floor()
	_input_buffer_tick(delta)
	_coyote_tick(delta)
	_dash_tick(delta)

	var target_velocity: Vector3 = velocity
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")

	if is_dashing:
		if input_dir.length() > 0.15 and dash_timer < dash_cancel_window:
			is_dashing = false
			dash_timer = 0.0
		else:
			target_velocity = dash_direction * dash_speed
			move_and_slide()
			_update_animation(delta)
			return

	if is_on_floor:
		var cam_forward: Vector3 = camera_pivot.global_transform.basis.z
		var cam_right: Vector3 = camera_pivot.global_transform.basis.x
		cam_forward.y = 0
		cam_right.y = 0
		cam_forward = cam_forward.normalized()
		cam_right = cam_right.normalized()

		var wish_dir: Vector3 = (cam_forward * -input_dir.y + cam_right * input_dir.x).normalized()

		if wish_dir.length() > 0.01:
			target_velocity = wish_dir * move_speed
			if attack_lockout > 0:
				target_velocity *= 0.35
		else:
			target_velocity = velocity.slide(Vector3.UP).length() > 0.01 and velocity.move_toward(Vector3.ZERO, decel * delta) or Vector3.ZERO
		velocity.y = 0
	else:
		if input_dir.length() > 0.01:
			var cam_forward: Vector3 = camera_pivot.global_transform.basis.z
			var cam_right: Vector3 = camera_pivot.global_transform.basis.x
			cam_forward.y = 0
			cam_right.y = 0
			cam_forward = cam_forward.normalized()
			cam_right = cam_right.normalized()
			var wish_dir: Vector3 = (cam_forward * -input_dir.y + cam_right * input_dir.x).normalized()
			var accel_vec: Vector3 = wish_dir * air_accel * delta
			target_velocity += accel_vec
			target_velocity = target_velocity.lerp(wish_dir * move_speed, 0.15)
		velocity.y += gravity * delta

	if is_on_floor and input_dir.length() > 0.01:
		target_velocity = velocity.lerp(target_velocity, 1.0 - pow(1.0 - accel * delta, 2))

	velocity = target_velocity
	move_and_slide()
	_update_animation(delta)

func _input_buffer_tick(delta: float) -> void:
	if input_buffer_lmb >= 0:
		input_buffer_lmb -= delta
	if input_buffer_rmb >= 0:
		input_buffer_rmb -= delta
	if input_buffer_dash >= 0:
		input_buffer_dash -= delta
	if combo_timer > 0:
		combo_timer -= delta
	else:
		combo_index = 0
	if attack_lockout > 0:
		attack_lockout -= delta
	if iframe_timer > 0:
		iframe_timer -= delta

func _coyote_tick(delta: float) -> void:
	if is_on_floor:
		coyote_timer = coyote_time
	elif coyote_timer > 0:
		coyote_timer -= delta

func _dash_tick(delta: float) -> void:
	if dash_cooldown_timer > 0:
		dash_cooldown_timer -= delta
	if is_dashing:
		dash_timer += delta
		if dash_timer >= dash_duration:
			is_dashing = false
			dash_timer = 0.0

func _update_animation(delta: float) -> void:
	if not animation_tree:
		return
	var speed: float = velocity.length()
	animation_tree.set(ANIM_TREE_RUN, speed / move_speed)
	animation_tree.set(ANIM_TREE_IDLE, 1.0 - clamp(speed / move_speed, 0.0, 1.0))

func attempt_dash() -> bool:
	if dash_cooldown_timer > 0 or is_dashing or attack_lockout > 0:
		return false
	var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	if input_dir.length() < 0.15:
		dash_direction = -camera_pivot.global_transform.basis.z
		dash_direction.y = 0
		dash_direction = dash_direction.normalized()
	else:
		var cam_forward: Vector3 = camera_pivot.global_transform.basis.z
		var cam_right: Vector3 = camera_pivot.global_transform.basis.x
		cam_forward.y = 0
		cam_right.y = 0
		dash_direction = (cam_forward * -input_dir.y + cam_right * input_dir.x).normalized()
	is_dashing = true
	dash_timer = 0.0
	dash_cooldown_timer = dash_cooldown
	iframe_timer = dash_iframe_duration
	dash_started.emit(dash_direction)
	return true

func attempt_light_attack() -> bool:
	if attack_lockout > 0 or is_dashing:
		return false
	if combo_timer > 0 and combo_index > 0:
		combo_index = (combo_index % 3) + 1
	else:
		combo_index = 1
	combo_timer = combo_reset_window
	attack_lockout = 0.35
	attack_started.emit("light_" + str(combo_index))
	trigger_hitbox_light(0.18)
	return true

func attempt_heavy_attack() -> bool:
	if attack_lockout > 0 or is_dashing or combo_timer > 0:
		return false
	combo_index = 0
	combo_timer = 0.0
	attack_lockout = 0.75
	attack_started.emit("heavy")
	trigger_hitbox_light(0.28)
	return true

func trigger_hitbox_light(duration: float) -> void:
	if hitbox_light and hitbox_light.has_method("set_data"):
		hitbox_light.set_deferred("monitoring", true)
		await get_tree().create_timer(duration).timeout
		hitbox_light.set_deferred("monitoring", false)

func apply_hit(data: HitData, knockback_dir: Vector3) -> void:
	if invulnerable or iframe_timer > 0:
		return
	health -= data.damage
	health_changed.emit(health, 100.0)
	hit_taken.emit(data.damage, knockback_dir * data.knockback)
	hitstop_timer = data.hitstop_duration
	hitstop_slowdown = data.hitstop_slowdown
	if health <= 0:
		die()

func die() -> void:
	attack_lockout = 999.0
	velocity = Vector3.ZERO

func set_invulnerable(enabled: bool, duration: float = 0.0) -> void:
	invulnerable = enabled
	if duration > 0:
		await get_tree().create_timer(duration).timeout
	invulnerable = false

func is_input_buffered(action: String) -> bool:
	match action:
		"lmb": return input_buffer_lmb >= 0
		"rmb": return input_buffer_rmb >= 0
		"dash": return input_buffer_dash >= 0
		_: return false

func consume_buffer(action: String) -> void:
	match action:
		"lmb": input_buffer_lmb = -1.0
		"rmb": input_buffer_rmb = -1.0
		"dash": input_buffer_dash = -1.0

func is_grounded() -> bool:
	return is_on_floor or coyote_timer > 0

func has_iframes() -> bool:
	return iframe_timer > 0