extends "res://scripts/ghoul_model.gd"
## Ghoul doméstico de armadura: o do ghoul comum, com a espada.


func play(clip: Array, hold := false) -> void:
	super(clip, hold)
	if CavaleiroMoves.ATTACKS.keys().any(func(attack: String) -> bool: return clip == CavaleiroMoves.CLIPS[attack]):
		relax = 1.5
