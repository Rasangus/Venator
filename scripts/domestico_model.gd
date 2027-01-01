extends "res://scripts/ghoul_model.gd"
## Ghoul doméstico: o do ghoul comum, com o castiçal e as abas da libré.


func _secondary(delta: float) -> void:
	super(delta)
	_swing_coat("Tail", delta)
