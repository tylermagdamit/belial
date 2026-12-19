extends Area3D
class_name Hurtbox

signal hit_received(source: Hitbox, data: HitData, normal: Vector3)

var health: float = 100.0
var invulnerable: bool = false

func _on_body_entered(body: Node) -> void:
	if invulnerable:
		return
	if not body.is_class("Hitbox"):
		return
	var hitbox: Hitbox = body as Hitbox
	if hitbox.active_data:
		var hit_normal: Vector3 = (global_position - hitbox.global_position).normalized()
		hit_received.emit(hitbox, hitbox.active_data, hit_normal)

func receive_hit(data: HitData, normal: Vector3) -> void:
	if invulnerable:
		return
	health -= data.damage
	hit_received.emit(null as Hitbox, data, normal)

func set_invulnerable(enabled: bool, duration: float = 0.0) -> void:
	invulnerable = enabled
	if duration > 0:
		await get_tree().create_timer(duration).timeout
	invulnerable = false