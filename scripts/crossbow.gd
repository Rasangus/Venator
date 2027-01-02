class_name Crossbow
extends Node3D
## Modelo da besta: a corda armada ou solta, e o virote no trilho.


func show_state(drawn: bool, loaded: bool) -> void:
	$CordaArmada.visible = drawn
	$CordaSolta.visible = not drawn
	$Virote.visible = loaded
