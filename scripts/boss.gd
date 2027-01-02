class_name Boss
extends Ghoul
## O que os chefes têm em comum: segunda fase, escolha de golpes por peso, estaca que fere sem matar
## e morte definitiva. Cada chefe diz seus golpes em _choose e a virada em _start_rage.

## Abaixo desta parte da vida, começa a segunda fase.
@export var rage_at := 0.5
@export var rage_speed := 7.4
@export var rage_pause := Vector2(0.15, 0.55)
## Chance de emendar outro golpe na segunda fase.
@export var rage_chain := 0.4
## Chance de, depois de um golpe de perto, recuar e voltar com um golpe longo.
@export var retreat_chance := 0.35
## A estaca, com a postura quebrada, tira isto de vida.
@export var stake_damage := 130.0
## Tempo da queda até a luta acabar.
@export var death_time := 2.0

## Explosões atordoam um chefe por no máximo isto, e só uma vez a cada `DAZE_REST` segundos.
const DAZE_LIMIT := 1.2
const DAZE_REST := 15.0

## Quanto o chefe cresce por ponto que Matteo gastou, sobre o valor de base. Fica abaixo do que
## um ponto rende a Matteo, para subir de nível continuar valendo a pena.
const HEALTH_PER_LEVEL := 0.015
const DAMAGE_PER_LEVEL := 0.0075
const POSTURE_PER_LEVEL := 0.01

## Começou a segunda fase.
signal raging

const DUST := Color("52627a")

var enraged := false

var _rage_due := false
var _last_attack := ""
## Acabou de se afastar: o próximo golpe é longo.
var _leap_next := false
## Valores de antes de crescer com o nível de Matteo.
var _base := {}


## Ajusta o chefe ao nível de Matteo. Pode ser chamado de novo; a parte da vida já perdida se mantém.
func match_level(level: int) -> void:
	if _base.is_empty():
		_base = {"max_health": max_health, "max_posture": max_posture, "stun_limit": stun_limit,
			"parry_posture": parry_posture, "stake_damage": stake_damage}
	var left := health / max_health
	max_health = _base.max_health * (1.0 + HEALTH_PER_LEVEL * level)
	health = max_health * left
	might = 1.0 + DAMAGE_PER_LEVEL * level
	# Aparar e a estaca acompanham: continuam pedindo o mesmo número de vezes.
	stake_damage = _base.stake_damage * (1.0 + HEALTH_PER_LEVEL * level)
	for what: String in ["max_posture", "stun_limit", "parry_posture"]:
		set(what, _base[what] * (1.0 + POSTURE_PER_LEVEL * level))


func can_be_staked() -> bool:
	return not _held and state == State.BROKEN


func _enter(next: State, clip := "") -> void:
	if state in [State.ATTACK, State.HOP]:
		_pass_through(false)
	super(next, clip)


func _start_rage() -> void:
	_rage_due = false
	enraged = true
	run_speed = rage_speed
	attack_pause = rage_pause


## Depois da cena de entrada ou da segunda fase: pronto para lutar, com um respiro para Matteo.
func start_fighting() -> void:
	_wait = 0.7
	_enter(State.CHASE)


# --- Escolha dos golpes ---

func _process_chase(delta: float) -> void:
	if _rage_due:
		_start_rage()
		return
	_wait -= delta
	if not ai_enabled or target.state == Player.State.DEAD:
		_move_body(Vector3.ZERO, 20.0, delta)
		return
	var offset := flat_to(target.global_position)
	var distance := offset.length()
	var toward := offset.normalized()
	turn_to(toward, 7.0, delta)

	if _wait <= 0.0 and not wall_between(target.global_position):
		var choice := _choose(distance, delta)
		if choice:
			start_attack(choice)
			return

	var wanted := Vector3.ZERO
	if _wait <= 0.0 or distance > circle_distance + 2.0:
		wanted = _around_walls(_way_to_target(toward, delta)) * run_speed
	else:
		if randf() < 0.5 * delta:
			_circle_side = -_circle_side
		var side := toward.cross(Vector3.UP) * _circle_side
		wanted = side * circle_speed + toward * clampf(distance - circle_distance, -1.0, 1.0) * circle_speed
	_move_body(wanted, 24.0, delta)


## Matteo está nas costas dele.
func _target_behind() -> bool:
	return rad_to_deg(facing().angle_to(flat_to(target.global_position))) > 90.0


## Sorteia pelo peso; repetir o último golpe é menos provável.
func _pick(weights: Dictionary) -> String:
	if weights.has(_last_attack):
		weights[_last_attack] *= 0.35
	var total := 0.0
	for weight: float in weights.values():
		total += weight
	var drawn := randf() * total
	for attack: String in weights:
		drawn -= weights[attack]
		if drawn <= 0.0:
			return attack
	return weights.keys()[0]


func start_attack(new_attack: String) -> void:
	_last_attack = new_attack
	super(new_attack)


## Salta para trás, mais longe que o ghoul.
func _process_hop(delta: float) -> void:
	_move_body(-facing() * (12.0 if state_time < 0.3 else 0.0), 110.0, delta)
	if state_time >= HOP_TIME:
		_wait = 0.0
		_enter(State.CHASE)


## Enquanto ligado, o corpo dele não para no de Matteo.
func _pass_through(on: bool) -> void:
	for pair: Array in [[self, target], [target, self]]:
		if on:
			pair[0].add_collision_exception_with(pair[1])
		else:
			pair[0].remove_collision_exception_with(pair[1])


func _land(force: float) -> void:
	target.camera_rig.shake(force)
	Sfx.play(self, "acerto_pesado", 2.0)
	Fx.burst(get_parent(), global_position + facing() * 0.8 + Vector3.UP * 0.1, DUST, 36, 8.0, Vector3.UP, 0.12, 0.7, 85.0)


# --- Golpes recebidos ---

func dies_to_bolt() -> bool:
	return false


func turns_to_ash() -> bool:
	return false


func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	# Uivando ou mudando de fase, ele não cambaleia.
	if state == State.ROAR:
		_stun = -INF
	var result := super(attacker, attack)
	_stun = maxf(_stun, 0.0)
	_check_rage()
	return result


func _fill_share(attack: Dictionary) -> float:
	return attack.get("boss_fills", 0.0)


func _daze(time: float) -> bool:
	if state == State.ROAR or _daze_rest > 0.0:
		return false
	_daze_rest = DAZE_REST
	return super(minf(time, DAZE_LIMIT))


func _scorch(damage: float) -> void:
	super(damage)
	_check_rage()


func _process_cower(delta: float) -> void:
	if _rage_due:
		_start_rage()
		return
	super(delta)


func _check_rage() -> void:
	if not enraged and health > 0.0 and health <= max_health * rage_at:
		_rage_due = true


## Crítico com a postura quebrada.
func stake() -> void:
	_held = false
	health = maxf(0.0, health - stake_damage)
	posture = 0.0
	Sfx.play(self, "estaca")
	Fx.burst(get_parent(), global_position + Vector3.UP * 1.1, Fx.BLOOD, 40, 6.0)
	model.flash(PALE_FLASH)
	if health <= 0.0:
		_fall()
		return
	_check_rage()
	_flinches = 0
	_enter(State.HOP, "hop")
	Sfx.play(self, hurt_sound)


## Chefe não se levanta: cai de vez.
func _fall() -> void:
	_pass_through(false)
	_set_solid(false)
	model.play(_clips()["death"])
	Sfx.play(self, hurt_sound, 3.0)
	_die()


func _process_dying(delta: float) -> void:
	_move_body(Vector3.ZERO, 30.0, delta)
	model.body.flash(0.4 * smoothstep(death_time - 0.6, death_time + 0.4, state_time), CORPSE_TINT)
	if state_time >= death_time and not _gone:
		_gone = true
		Sfx.play(self, "queda")
		destroyed.emit()
	if state_time >= death_time + 0.5:
		model.rest_for_good()
		set_physics_process(false)
