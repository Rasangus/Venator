extends "res://scripts/variation_model.gd"
## PROVISÓRIO: o besteiro com uma besta em cada mão, até chegar o modelo definitivo.
## A luta usa muzzle, set_loaded e set_burning.

@onready var _left: Node3D = $SwordL


func _read_cycle() -> Dictionary:
	var cycle := super()
	cycle["sword_l"] = Vector3(-180, 0, 0)
	return cycle


func _place_props() -> void:
	super()
	var hand := hand_transform("l")
	_left.transform = Transform3D(hand.basis * _basis("sword_l"), hand.origin)


## Ponta da besta, no mundo. `side` é "r" ou "l".
func muzzle(side: String) -> Vector3:
	return (sword if side == "r" else _left).global_transform * Vector3(0, 0.6, 0)


func set_loaded(_side: String, _on: bool) -> void:
	pass


func set_burning(_on: bool) -> void:
	pass
