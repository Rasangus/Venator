class_name KnightGhoul
extends GhoulVariation
## Cavaleiro: ghoul doméstico de armadura e espada, que Dietrich invoca na segunda fase. Lento e difícil de
## desequilibrar. De perto, corta de cima ou em arco; a média distância, avança com uma estocada que não se apara.
## Só ataca quando mais ninguém está atacando, para a luta continuar legível.

const ENTRANCE := 1.6


func _attacks() -> Dictionary:
	return CavaleiroMoves.ATTACKS


func _clips() -> Dictionary:
	return CavaleiroMoves.CLIPS


## Ergue-se do chão, apoiado na espada.
func rise_up() -> void:
	_enter(State.ROAR, "summoned")
	Sfx.play(self, "vampiro_sangue")
	Fx.burst(get_parent(), global_position + Vector3.UP * 0.2, Fx.BLOOD, 34, 5.0, Vector3.UP, 0.1, 0.8, 70.0)


func _process_roar(delta: float) -> void:
	_move_body(Vector3.ZERO, 30.0, delta)
	turn_to(flat_to(target.global_position), 3.0, delta)
	if state_time >= ENTRANCE:
		_wait = randf_range(0.6, 1.4)
		_enter(State.CHASE)


func _choose(distance: float, delta: float) -> String:
	if distance < 2.3:
		var aside := rad_to_deg(facing().angle_to(flat_to(target.global_position))) > 35.0
		return "sweep" if aside or randf() < 0.45 else "cleave"
	if distance > 2.8 and distance < 4.8 and randf() < 1.2 * delta:
		return "thrust"
	return ""


func _on_swing(_index: int) -> void:
	Sfx.play(self, "corte_pesado", -3.0)
