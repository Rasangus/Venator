class_name DomesticGhoul
extends Ghoul
## Ghoul doméstico, criado do vampiro: mais lento e resistente que o comum, com golpes longos de castiçal.
## De perto varre ou esmaga; a um passo de distância, empurra as velas acesas, o que não se apara.


func _attacks() -> Dictionary:
	return DomesticoMoves.ATTACKS


func _clips() -> Dictionary:
	return DomesticoMoves.CLIPS


func _choose(distance: float, delta: float) -> String:
	if distance < 2.0:
		# Quem dá a volta nele leva o golpe largo.
		var aside := rad_to_deg(facing().angle_to(flat_to(target.global_position))) > 35.0
		return "sweep" if aside or randf() < 0.45 else "bash"
	if distance < 3.0 and randf() < 4.0 * delta:
		return "burn"
	return ""
