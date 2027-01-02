class_name CookGhoul
extends GhoulVariation
## Cozinheiro: três cuteladas, a última atrasada para pegar quem apara no ritmo das outras,
## e um giro que avança. Depois do giro fica tonto: é a hora de bater.

func _attacks() -> Dictionary:
	return CozinheiroMoves.ATTACKS


func _clips() -> Dictionary:
	return CozinheiroMoves.CLIPS


func _choose(distance: float, delta: float) -> String:
	if distance < 2.3:
		return "combo" if randf() < 0.65 else "spin"
	if distance > 2.8 and distance < 4.5 and randf() < 1.2 * delta:
		return "spin"
	return ""


func _on_swing(index: int) -> void:
	Sfx.play(self, "corte_pesado" if attack_name == "spin" or index == 2 else "corte_leve", -2.0)
