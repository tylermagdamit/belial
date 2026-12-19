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
		current_state.enter_state.callable.bind().call()

func _process(delta: float) -> void:
	if current_state and current_state.has_method("process"):
		current_state.process.callable.bind(delta).call()

func _physics_process(delta: float) -> void:
	if current_state and current_state.has_method("physics_process"):
		current_state.physics_process.callable.bind(delta).call()

func change_state(new_state: Node) -> void:
	if current_state == new_state:
		return
	var previous: Node = current_state
	if current_state and current_state.has_method("exit_state"):
		current_state.exit_state.callable.bind().call()
	current_state = new_state
	if current_state and current_state.has_method("enter_state"):
		current_state.enter_state.callable.bind().call()
	state_changed.emit(previous, current_state)