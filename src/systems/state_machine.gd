extends Node
class_name StateMachine

# ---------------------------------------------------------------------------
# Reusable, shallow state machine. States are child nodes that expose
# enter_state(), exit_state(), and physics_process(delta) / process(delta).
# ---------------------------------------------------------------------------

var current_state: Node = null setget _set_current_state

func _set_current_state(value: Node) -> void:
	current_state = value

signal state_changed(previous: Node, current: Node)

func _ready() -> void:
	if current_state and current_state.has_method("enter_state"):
		current_state.call("enter_state")

func _process(delta: float) -> void:
	if current_state and current_state.has_method("process"):
		current_state.call("process", delta)

func _physics_process(delta: float) -> void:
	if current_state and current_state.has_method("physics_process"):
		current_state.call("physics_process", delta)

func change_state(new_state: Node) -> void:
	if current_state == new_state:
		return
	var previous: Node = current_state
	if current_state and current_state.has_method("exit_state"):
		current_state.call("exit_state")
	current_state = new_state
	if current_state and current_state.has_method("enter_state"):
		current_state.call("enter_state")
	state_changed.emit(previous, current_state)