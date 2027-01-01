class_name Werewolf
extends Ghoul
## Lobisomem, o primeiro chefe. Uiva ao despertar, alterna garras de perto com saltos e investidas
## de longe e, com metade da vida, uiva de novo e passa a emendar golpes.
## Postura quebrada abre espaço para a estaca, que aqui fere muito, mas não mata sozinha.

## Abaixo desta parte da vida, começa a segunda fase.
@export var rage_at := 0.5
@export var rage_speed := 7.4
@export var rage_pause := Vector2(0.15, 0.55)
## Chance de emendar outro golpe na segunda fase.
@export var rage_chain := 0.4
## Chance de, depois de um golpe de perto, saltar para trás e voltar com um golpe longo.
@export var retreat_chance := 0.35
@export var stake_damage := 130.0
## Postura que ele perde ao bater numa parede durante a investida.
@export var crash_posture := 70.0

const ROAR_TIME := 2.4
## Momento do uivo em que a cabeça já está erguida.
const ROAR_SHAKE := 0.85
const DEATH_TIME := 2.0
const CLOSE := 3.1
const DUST := Color("52627a")

var enraged := false

var _rage_due := false
var _roared := false
var _slammed := false
var _last_attack := ""
## Acabou de se afastar: o próximo golpe é longo.
var _leap_next := false


func _attacks() -> Dictionary:
	return LobisomemMoves.ATTACKS


func _clips() -> Dictionary:
	return LobisomemMoves.CLIPS


func wake() -> void:
	super()
	_roar()


func can_be_staked() -> bool:
	return not _held and state == State.BROKEN


func _enter(next: State, clip := "") -> void:
	if state == State.ATTACK:
		_pass_through(false)
	super(next, clip)


# --- Uivo ---

func _roar() -> void:
	_roared = false
	_enter(State.ROAR, "howl")


func _process_roar(delta: float) -> void:
	_move_body(Vector3.ZERO, 30.0, delta)
	turn_to(flat_to(target.global_position), 4.0, delta)
	if state_time >= ROAR_SHAKE and not _roared:
		_roared = true
		target.camera_rig.shake(0.7)
		Fx.burst(get_parent(), global_position + Vector3.UP * 0.2, DUST, 30, 7.0, Vector3.UP, 0.1, 0.8, 90.0)
	if state_time >= ROAR_TIME:
		_wait = 0.0
		_enter(State.CHASE)


func _start_rage() -> void:
	_rage_due = false
	enraged = true
	run_speed = rage_speed
	attack_pause = rage_pause
	Sfx.play(self, wake_sound)
	_roar()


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


## Vazio = continuar se aproximando.
func _choose(distance: float, delta: float) -> String:
	if _leap_next:
		_leap_next = false
		if distance > 2.2:
			return _pick({"pounce": 1.0, "charge": 1.0})
	if distance < CLOSE:
		# Quem fica colado nas costas dele leva o impacto em volta.
		var behind := rad_to_deg(facing().angle_to(flat_to(target.global_position))) > 90.0
		return _pick({"claws": 4.0, "swipe": 3.0, "slam": 6.0 if behind else (2.5 if enraged else 1.2)})
	if distance > 4.5 and distance < 12.0 and randf() < (3.0 if enraged else 1.8) * delta:
		return _pick({"pounce": 3.0 if distance < 9.0 else 0.5, "charge": 2.0 if distance > 6.0 else 0.0})
	return ""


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
	_slammed = false
	super(new_attack)
	_pass_through(new_attack in ["pounce", "charge"])


## Pula mais longe quando vai voltar com um golpe longo.
func _process_hop(delta: float) -> void:
	_move_body(-facing() * (12.0 if state_time < 0.3 else 0.0), 110.0, delta)
	if state_time >= HOP_TIME:
		_wait = 0.0
		_enter(State.CHASE)


## No salto e na investida, o corpo dele não para no de Matteo.
func _pass_through(on: bool) -> void:
	for pair: Array in [[self, target], [target, self]]:
		if on:
			pair[0].add_collision_exception_with(pair[1])
		else:
			pair[0].remove_collision_exception_with(pair[1])


func _process_attack(delta: float) -> void:
	super(delta)
	if state != State.ATTACK:
		return
	if attack_name == "slam" and not _slammed and state_time >= _attack.hits[0][0]:
		_slammed = true
		_land(0.8)
	elif attack_name == "pounce" and not _slammed and state_time >= 1.28:
		_slammed = true
		_land(0.5)
	elif attack_name == "charge" and state_time > 0.75 and state_time < 1.5 and _hit_wall():
		_crash()


func _land(force: float) -> void:
	target.camera_rig.shake(force)
	Sfx.play(self, "acerto_pesado", 2.0)
	Fx.burst(get_parent(), global_position + facing() * 0.8 + Vector3.UP * 0.1, DUST, 36, 8.0, Vector3.UP, 0.12, 0.7, 85.0)


func _hit_wall() -> bool:
	for i in get_slide_collision_count():
		var touch := get_slide_collision(i)
		if touch.get_collider() is not Fighter and touch.get_normal().dot(facing()) < -0.6:
			return true
	return false


## Atraiu a investida para uma parede: ele fica tonto.
func _crash() -> void:
	_land(0.9)
	push(-facing() * 4.0)
	posture += crash_posture
	_posture_wait = 3.0
	if posture >= max_posture:
		_break()
	else:
		_enter(State.PARRIED, "parried")


func _rest() -> void:
	super()
	if attack_name in ["claws", "swipe", "slam"] and randf() < retreat_chance:
		_leap_next = true
		_enter(State.HOP, "hop")
	elif enraged and randf() < rage_chain:
		_wait = 0.0


# --- Golpes recebidos ---

func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	# Uivando, ele não cambaleia.
	if state == State.ROAR:
		_stun = -INF
	var result := super(attacker, attack)
	_stun = maxf(_stun, 0.0)
	_check_rage()
	return result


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
	Sfx.play(self, "lobisomem_ferido")


## Chefe não se levanta: cai de vez.
func _fall() -> void:
	_pass_through(false)
	_set_solid(false)
	model.play(_clips()["death"])
	Sfx.play(self, "lobisomem_ferido", 3.0)
	_die()


func _process_dying(delta: float) -> void:
	_move_body(Vector3.ZERO, 30.0, delta)
	model.body.flash(0.4 * smoothstep(1.4, 2.4, state_time), CORPSE_TINT)
	if state_time >= DEATH_TIME and not _gone:
		_gone = true
		Sfx.play(self, "queda")
		destroyed.emit()
	if state_time >= DEATH_TIME + 0.5:
		model.rest_for_good()
		set_physics_process(false)
