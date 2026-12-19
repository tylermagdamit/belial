extends Area3D
class_name Hitbox

signal hit_confirmed(target: Hurtbox, data: HitData)

@export var damage_multiplier: float = 1.0

var active_data: HitData = null

func _on_body_entered(body: Node) -> void:
	if not body.has_method("receive_hit"):
		return
	var hurtbox: Hurtbox = null
	if body.is_class("Hurtbox"):
		hurtbox = body as Hurtbox
	elif body.get_node_or_null("Hurtbox"):
		hurtbox = body.get_node("Hurtbox") as Hurtbox
	if hurtbox and active_data:
		hit_confirmed.emit(hurtbox, active_data)

func set_data(data: HitData) -> void:
	active_data = data

func clear_data() -> void:
	active_data = null