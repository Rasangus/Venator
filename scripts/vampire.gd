class_name Vampire
extends Boss
## Vampiro, o chefe final. Primeiro luta de sabre, com estocadas e a capa. Com metade da vida, larga
## o sabre, abre a capa e passa às garras, ao mergulho e a leques maiores de sangue.
## Ao começar a segunda fase, chama dois cavaleiros. Se ninguém o fere por alguns segundos, se cura devagar.
## Nas duas fases se desfaz em névoa para mudar de lugar; enquanto é névoa, nada o acerta.

## Ao despertar, encara Matteo por este tempo antes do primeiro golpe.
@export var greeting := 1.3
@export var bolt_speed := 9.0

@export_group("Regeneração")
## Vida por segundo. Na segunda fase, não passa da vida com que ela começou.
@export var regen := 12.0
## Tempo sem perder vida até começar.
@export var regen_delay := 4.0

@export_group("Invocação")
@export var guard: PackedScene = preload("res://scenes/ghoul_cavaleiro.tscn")
@export var guards := 2

## Gesto da invocação e momento em que eles surgem.
const SUMMON_TIME := 1.7
const SUMMON_BURST := 0.85
## Distância dele em que surgem, um de cada lado.
const SUMMON_ASIDE := 3.2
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
var _summoned := false
var _summoning := false
var _regen_wait := 0.0
var _last_health := 0.0
var _mote := 0.0


func _attacks() -> Dictionary:
	return VampiroMoves.ATTACKS


func _clips() -> Dictionary:
	return VampiroMoves.CLIPS


func wake() -> void:
	super()
	_wait = greeting


func _physics_process(delta: float) -> void:
	super(delta)
	_regenerate(delta)


## Qualquer perda de vida recomeça a espera: golpe, tiro, fogo ou estaca.
func _regenerate(delta: float) -> void:
	_regen_wait -= delta
	if health < _last_health:
		_regen_wait = regen_delay
	_last_health = health
	var most := max_health * (rage_at if enraged else 1.0)
	if _regen_wait > 0.0 or health >= most or not ai_enabled or _rage_due \
			or state in [State.BROKEN, State.ROAR] or not is_active() or target.state == Player.State.DEAD:
		return
	health = minf(most, health + regen * delta)
	_last_health = health
	_mote -= delta
	if _mote <= 0.0 and model.visible:
		_mote = 0.25
		Fx.burst(get_parent(), global_position + Vector3.UP * 0.8, Fx.BLOOD, 6, 1.6, Vector3.UP, 0.08, 0.8, 50.0)


func _enter(next: State, clip := "") -> void:
	_summoning = false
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
	if _summoning:
		_process_summon()
		return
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


func _process_chase(delta: float) -> void:
	if enraged and not _summoned and _wait <= 0.0 and ai_enabled and target.state != Player.State.DEAD:
		_enter(State.ROAR, "summon")
		_summoning = true
		Sfx.play(self, "vampiro_sopro")
		return
	super(delta)


func _process_summon() -> void:
	if state_time >= SUMMON_BURST and not _summoned:
		_summoned = true
		_call_guards()
	if state_time >= SUMMON_TIME:
		_wait = 0.4
		_enter(State.CHASE)


func _call_guards() -> void:
	target.camera_rig.shake(0.6)
	Sfx.play(self, wake_sound)
	var side := flat_to(target.global_position).normalized().cross(Vector3.UP)
	var encounter: Encounter = get_parent()
	for i in guards:
		var at := global_position + side * SUMMON_ASIDE * (1.0 if i % 2 == 0 else -1.0)
		var knight := encounter.summon(guard, at)
		# Ele passa por entre os criados: os golpes longos e a névoa não podem parar neles.
		add_collision_exception_with(knight)
		knight.add_collision_exception_with(self)
		if knight is KnightGhoul:
			knight.rise_up()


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
