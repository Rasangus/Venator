class_name ShadowGhoul
extends GhoulVariation
## Ghoul sombrio, sem olhos. Longe de Matteo fica invisível, e só a poeira dos passos o entrega.
## Teleporta-se para perto, aparece por um instante antes de atacar e depois some para longe.

@export_group("Sombra")
## Some acima da primeira distância e reaparece abaixo da segunda.
@export var veil_distance := Vector2(6.0, 5.0)
## Pausa entre dois teleportes.
@export var blink_rest := 2.2
## Tempo parado, já visível, antes do golpe.
@export var emerge_time := 0.5

const NEAR := Vector2(1.9, 2.8)
const FAR := Vector2(6.5, 8.5)

var veiled := false
var _blink_wait := 1.5
var _step := 0.0


func _attacks() -> Dictionary:
	return SombrioMoves.ATTACKS


func _clips() -> Dictionary:
	return SombrioMoves.CLIPS


func is_seen() -> bool:
	return not veiled


func _physics_process(delta: float) -> void:
	_blink_wait -= delta
	super(delta)
	_update_veil(delta)


func _update_veil(delta: float) -> void:
	var distance := flat_to(target.global_position).length() if is_instance_valid(target) else 0.0
	var wanted := state == State.CHASE and distance > (veil_distance.y if veiled else veil_distance.x)
	if wanted != veiled:
		veiled = wanted
		small_bars = not veiled
		model.visible = not veiled
		_smoke(global_position, 16)
	if not veiled:
		return
	_step -= delta
	if _step <= 0.0 and get_real_velocity().length() > 0.5:
		_step = 0.32
		Fx.burst(get_parent(), global_position + Vector3.UP * 0.08, Fx.DUST, 3, 1.0, Vector3.UP, 0.08, 0.5, 40.0)


func _process_chase(delta: float) -> void:
	if ai_enabled and is_instance_valid(target) and target.state not in [Player.State.DEAD, Player.State.STAKE] \
			and _wait <= 0.0 and _blink_wait <= 0.0 and _attackers() < max_attackers \
			and flat_to(target.global_position).length() > 3.5 and _blink(NEAR):
		_enter(State.ROAR, "emerge")
		Sfx.play(self, "vampiro_sopro")
		return
	super(delta)


## Aparece num lugar livre a essa distância de Matteo. Sem lugar, fica onde está e segue a pé.
func _blink(distances: Vector2) -> bool:
	for i in 12:
		var away := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(distances.x, distances.y)
		var spot := target.global_position + away
		if not is_free_spot(spot):
			continue
		_blink_wait = blink_rest
		_smoke(global_position, 22)
		global_position = floor_at(spot) + Vector3.UP * 0.02
		velocity = Vector3.ZERO
		_knockback = Vector3.ZERO
		_path.clear()
		_path_age = INF
		face(flat_to(target.global_position))
		reset_physics_interpolation()
		_smoke(global_position, 22)
		return true
	return false


func _process_roar(delta: float) -> void:
	_move_body(Vector3.ZERO, 30.0, delta)
	turn_to(flat_to(target.global_position), 10.0, delta)
	if state_time >= emerge_time:
		start_attack("rend" if randf() < 0.65 else "engulf")


func _choose(distance: float, delta: float) -> String:
	if distance < 2.1:
		return "rend"
	if distance > 2.8 and distance < 4.5 and randf() < 1.5 * delta:
		return "engulf"
	return ""


## Terminado o golpe, some para longe se já puder.
func _rest() -> void:
	var struck := state == State.ATTACK
	super()
	if struck and _blink_wait <= 0.0 and _blink(FAR):
		_wait = randf_range(1.0, 2.0)


func _smoke(at: Vector3, amount: int) -> void:
	Fx.burst(get_parent(), at + Vector3.UP * 0.9, Color("2e2338"), amount, 2.6, Vector3.UP, 0.2, 0.6, 180.0)
	Fx.burst(get_parent(), at + Vector3.UP * 0.9, Fx.DUST, amount / 3, 2.0, Vector3.UP, 0.1, 0.7, 180.0)
