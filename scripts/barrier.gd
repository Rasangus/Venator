class_name Barrier
extends Interactable
## Passagem fechada: portão com tranca, portão que só abre de um lado ou tábuas.
## A fase decide o que o uso faz. O lado de abrir é o +Z deste nó.

@export var one_way := false
@export var blocker: Node3D


func on_opening_side(point: Vector3) -> bool:
	return not one_way or to_local(point).z > 0.0


func clear() -> void:
	enabled = false
	blocker.open()
