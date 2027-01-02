class_name CrossbowGhoul
extends GhoulVariation
## Besteiro: criado que guarda distância e atira virotes. Enquanto mira fica vermelho, e um tiro nessa hora
## o interrompe. Depois de atirar, arma a corda devagar: é quando se chega nele.

const SPEED := 19.0
const BOLT := {"damage": 20.0, "push": 5.0, "parryable": false}
const MUZZLE := Vector3(0.12, 1.45, -1.0)


func _attacks() -> Dictionary:
	return BesteiroMoves.ATTACKS


func _clips() -> Dictionary:
	return BesteiroMoves.CLIPS


func _choose(distance: float, delta: float) -> String:
	if distance < 2.0:
		return "butt"
	if distance > 2.8 and distance < 12.0 and randf() < 5.0 * delta:
		return "shoot"
	return ""


func _on_swing(index: int) -> void:
	if attack_name != "shoot":
		super(index)
		return
	Sfx.play(self, "clique_vazio", 2.0)
	Sfx.play(self, "corte_leve", 1.0)
	var bolt := CrossbowBolt.new()
	bolt.caster = self
	bolt.target = target
	bolt.hit = BOLT
	bolt.velocity = facing() * SPEED
	bolt.position = get_parent().global_transform.affine_inverse() * (global_position + MUZZLE.rotated(Vector3.UP, model.rotation.y))
	get_parent().add_child(bolt)


func _rest() -> void:
	if state == State.ATTACK and attack_name == "butt":
		_enter(State.HOP, "hop")
	else:
		super()


func _process_hop(delta: float) -> void:
	super(delta)
	if state == State.CHASE:
		_wait = randf_range(0.2, 0.6)
