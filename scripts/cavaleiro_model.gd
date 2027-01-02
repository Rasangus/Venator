extends "res://scripts/ghoul_model.gd"
## Ghoul doméstico de armadura: o do ghoul comum, com a espada.


func play(clip: Array, hold := false) -> void:
	super(clip, hold)
	if clip in CavaleiroMoves.OWN_CLIPS.values():
		relax = 1.5
