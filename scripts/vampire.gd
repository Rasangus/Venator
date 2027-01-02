class_name Vampire
extends Boss
## Vampiro, o chefe final. Primeiro luta de sabre, com estocadas e a capa. Com metade da vida, larga
## o sabre, abre a capa e passa às garras, ao mergulho e a leques maiores de sangue.
## Nas duas fases se desfaz em névoa para mudar de lugar; enquanto é névoa, nada o acerta.

## Ao despertar, encara Matteo por este tempo antes do primeiro golpe.
@export var greeting := 1.3
@export var bolt_speed := 9.0

const TRANSFORM_TIME := 2.9
## Momento da transformação em que a capa se abre e o sabre some.
const TRANSFORM_BURST := 1.45
const MIST_TIME := 0.62
## Parte da névoa em que ele não tem corpo.
const MIST_GONE := Vector2(0.12, 0.5)
const MIST_SPEED := 26.0
## Distância de Matteo em que a névoa volta a ser vampiro.
const MIST_REACH := 2.6
## Leques de sangue: quantos projéteis e quantos graus entre eles, por fase.
const FANS := [[3, 20.0], [5, 17.0]]
const MIST := Color("4d3a55")

var _burst_done := false
var _in_mist := false
var _mist_to := Vector3.ZERO


func _attacks() -> Dictionary:
	return VampiroMoves.ATTACKS


func _clips() -> Dictionary:
	return VampiroMoves.CLIPS


func wake() -> void:
	super()
	_wait = greeting


func _enter(next: State, clip := "") -> void:
	if _in_mist:
		_in_mist = false
		model.show()
		_set_solid(true)
	super(next, clip)
	# Mesmo que a transformação seja interrompida, o sabre não volta.
	if enraged and next != State.ROAR:
		model.sword.hide()


# --- Segunda fase ---

func _start_rage() -> void:
	super()
	_burst_done = false
	_enter(State.ROAR, "transform")
	Sfx.play(self, "vampiro_sopro")
	raging.emit()


func _process_roar(delta: float) -> void:
	_move_body(Vector3.ZERO, 30.0, delta)
	turn_to(flat_to(target.global_position), 4.0, delta)
	if state_time >= TRANSFORM_BURST and not _burst_done:
		_burst_done = true
		model.sword.hide()
		target.camera_rig.shake(0.9)
		Sfx.play(self, wake_sound, 2.0)
		Fx.burst(get_parent(), global_position + Vector3.UP * 1.6, Fx.BLOOD, 46, 8.0, Vector3.UP, 0.1, 0.9, 90.0)
		# Quem estiver colado é empurrado, sem dano.
		if flat_to(target.global_position).length() < 3.2 and target.state == Player.State.MOVE:
			target.push(flat_to(target.global_position).normalized() * 9.0)
	if state_time >= TRANSFORM_TIME:
		_wait = 0.0
		_enter(State.CHASE)


# --- Escolha dos golpes ---

func _choose(distance: float, delta: float) -> String:
	if _leap_next:
		_leap_next = false
		if distance > 2.4:
			return _pick({"dive": 2.0, "claw_dash": 2.0, "cast": 1.0} if enraged else {"thrust": 2.0, "cast": 1.0})
	if enraged:
		return _choose_claws(distance, delta)
	if distance < 2.9:
		return _pick({"combo": 4.0, "cape_spin": 6.0 if _target_behind() else 1.3, "thrust": 1.0})
	if distance > 3.6 and distance < 6.5 and randf() < 2.0 * delta:
		return _pick({"thrust": 3.0, "cast": 1.2})
	if distance >= 6.5 and randf() < 1.5 * delta:
		return _pick({"cast": 2.0, "mist": 2.0})
	return ""


func _choose_claws(distance: float, delta: float) -> String:
	if distance < 2.6:
		return _pick({"claw_dash": 4.0, "cape_spin": 6.0 if _target_behind() else 2.0, "mist": 1.0})
	if distance < 6.5:
		return _pick({"claw_dash": 3.0, "dive": 3.0, "cast": 1.0, "mist": 1.0}) if randf() < 3.5 * delta else ""
	return _pick({"cast": 3.0, "mist": 2.5}) if randf() < 2.5 * delta else ""


func start_attack(new_attack: String) -> void:
	if new_attack == "mist":
		_last_attack = new_attack
		_start_mist()
		return
	_burst_done = false
	super(new_attack)
	_pass_through(new_attack in ["claw_dash", "dive"])


func _process_attack(delta: float) -> void:
	super(delta)
	if state != State.ATTACK or _burst_done:
		return
	if attack_name == "cast" and state_time >= _attack.hits[0][0]:
		_burst_done = true
		_throw_blood()
	elif attack_name == "dive" and state_time >= _attack.hits[0][0]:
		_burst_done = true
		_land(0.8)


func _throw_blood() -> void:
	var fan: Array = FANS[1 if enraged else 0]
	var aim := flat_to(target.global_position).normalized()
	Sfx.play(self, "vampiro_sangue")
	for i: int in fan[0]:
		var bolt := BloodBolt.new()
		bolt.caster = self
		bolt.target = target
		bolt.velocity = aim.rotated(Vector3.UP, deg_to_rad(fan[1] * (i - (fan[0] - 1) / 2.0))) * bolt_speed
		bolt.position = get_parent().to_local(global_position + Vector3.UP * 1.1 + aim * 0.7)
		get_parent().add_child(bolt)


func _rest() -> void:
	super()
	if attack_name in ["combo", "cape_spin", "claw_dash"] and randf() < retreat_chance:
		_leap_next = true
		_enter(State.HOP, "hop")
		Sfx.play(self, "vampiro_nevoa", -4.0)
	elif enraged and randf() < rage_chain:
		_wait = 0.0


# --- Névoa ---

## Atravessa Matteo e reaparece ao lado ou atrás dele, já perto do próximo golpe.
func _start_mist() -> void:
	var toward := flat_to(target.global_position).normalized()
	var side := deg_to_rad(randf_range(40.0, 110.0)) * (1.0 if randf() < 0.5 else -1.0)
	_enter(State.HOP, "step")
	_in_mist = true
	_mist_to = target.global_position + toward.rotated(Vector3.UP, side) * MIST_REACH
	_pass_through(true)
	Sfx.play(self, "vampiro_nevoa")
	_puff()


func _process_hop(delta: float) -> void:
	if not _in_mist:
		super(delta)
		return
	var gone := state_time >= MIST_GONE.x and state_time < MIST_GONE.y
	if gone == model.visible:
		model.visible = not gone
		_set_solid(not gone)
		_puff()
	var way := flat_to(_mist_to)
	var speed := minf(way.length() / maxf(MIST_GONE.y - state_time, delta), MIST_SPEED) if gone else 0.0
	_move_body(way.normalized() * speed, 400.0, delta)
	turn_to(flat_to(target.global_position), 20.0, delta)
	if state_time >= MIST_TIME:
		_wait = 0.15
		_enter(State.CHASE)


func _puff() -> void:
	Fx.burst(get_parent(), global_position + Vector3.UP * 0.9, MIST, 34, 3.2, Vector3.UP, 0.16, 0.7, 120.0)


func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	if _in_mist:
		return HitResult.EVADED
	return super(attacker, attack)


func _can_burn() -> bool:
	return super() and not _in_mist
