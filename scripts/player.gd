class_name Player
extends Fighter
## Matteo: movimento relativo à câmera e combate com o sabre, mirado pelo cursor do mouse.

signal died

## Níveis de armadura: nome e parte do dano que passa.
const ARMORS: Array[Dictionary] = [
	{"name": "Sem sobretudo", "damage": 1.0},
	{"name": "Sobretudo", "damage": 0.75},
	{"name": "Sobretudo reforçado", "damage": 0.6},
]

enum State { MOVE, ATTACK, DODGE, PARRY, HEAL, HURT, STAKE, DEAD }

@export var camera_rig: CameraRig

@export_group("Movimento")
@export var run_speed := 4.2
@export var sprint_speed := 6.8
@export var acceleration := 28.0
@export var turn_speed := 11.0

@export_group("Mira")
## Graus em torno do cursor em que o golpe se ajusta ao inimigo.
@export var aim_assist := 35.0

@export_group("Fôlego")
@export var max_stamina := 100.0
@export var stamina_regen := 48.0
@export var stamina_delay := 0.45
@export var sprint_cost := 12.0
@export var dodge_cost := 20.0
@export var parry_cost := 10.0

@export_group("Defesa")
## Intervalo da esquiva em que nenhum golpe acerta.
@export var dodge_invulnerable := Vector2(0.03, 0.3)
@export var dodge_speed := 9.5
## Intervalo em que o aparar funciona.
@export var parry_window := Vector2(0.0, 0.2)

@export_group("Cura")
@export var max_heals := 3
@export var heal_amount := 45.0

const DODGE_TIME := 0.44
const PARRY_TIME := 0.46
const HEAL_TIME := 1.1
const HEAL_MOMENT := 0.7
const HURT_TIME := 0.42
const STAKE_TIME := 1.0
const STAKE_MOMENT := 0.42
const STAKE_RANGE := 2.4
const LOCK_RANGE := 16.0
## Velocidade para ajustar a posição no meio de um golpe.
const ATTACK_DRIFT := 1.4
## Um comando dado no meio de uma ação espera ela liberar; depois disso, vale por este tempo.
const BUFFER_TIME := 0.28

var state := State.MOVE
var stamina := 0.0
var heals := 0
var lock_target: Ghoul
var stamina_denied := 0.0
## Índice em ARMORS. Não se perde ao morrer.
var armor := 0:
	set(level):
		armor = clampi(level, 0, ARMORS.size() - 1)
		if is_node_ready():
			_show_armor()
var weapon: Dictionary = PlayerMoves.WEAPONS["sabre"]
var controls_enabled := true
## Ponto do chão sob o cursor.
var cursor := Vector3.ZERO
## Nos testes, o cursor é posto à mão.
var read_mouse := true

var _attack_name := ""
var _attack := {}
var _already_hit: Array[Fighter] = []
var _dodge_direction := Vector3.ZERO
var _regen_wait := 0.0
var _winded := false
var _invulnerable := 0.0
var _buffer := ""
var _buffer_time := 0.0
var _stake_target: Ghoul
var _done := false
var _step_phase := 0.0

@onready var trail: SwordTrail = $Trail
@onready var spawn_point := global_position


func _ready() -> void:
	super()
	trail.blade = model.sabre
	stamina = max_stamina
	heals = max_heals
	_show_armor()


func _physics_process(delta: float) -> void:
	if read_mouse:
		cursor = camera_rig.mouse_ground_point(global_position.y)
	_read_commands(delta)
	stamina_denied = maxf(0.0, stamina_denied - delta)
	if _update_freeze(delta):
		return
	state_time += delta
	_invulnerable = maxf(0.0, _invulnerable - delta)
	_update_stamina(delta)
	_update_lock()
	if _can_act() or (_buffer == "dodge" and _can_dodge_out()):
		_run_buffer()

	match state:
		State.MOVE: _process_move(delta)
		State.ATTACK: _process_attack(delta)
		State.DODGE: _process_dodge(delta)
		State.PARRY: _process_still(PARRY_TIME, delta)
		State.HEAL: _process_heal(delta)
		State.HURT: _process_still(HURT_TIME, delta)
		State.STAKE: _process_stake(delta)
		State.DEAD: _move_body(Vector3.ZERO, acceleration, delta)

	_animate(delta)
	trail.sample()
	if global_position.y < -20.0:
		respawn()


func respawn() -> void:
	global_position = spawn_point
	velocity = Vector3.ZERO
	_knockback = Vector3.ZERO
	health = max_health
	stamina = max_stamina
	heals = max_heals
	_buffer = ""
	_set_lock(null)
	_enter(State.MOVE)
	model.rotation.y = 0.0
	reset_physics_interpolation()
	camera_rig.snap_to_target()


# --- Comandos ---

func _read_commands(delta: float) -> void:
	if _can_act():
		_buffer_time -= delta
	if _buffer_time <= 0.0:
		_buffer = ""
	if not controls_enabled or state == State.DEAD:
		return
	if Input.is_action_just_pressed("attack"):
		_remember("heavy" if Input.is_action_pressed("sprint") else "light")
	if Input.is_action_just_pressed("parry"):
		_remember("parry")
	for command: String in ["dodge", "heal", "stake"]:
		if Input.is_action_just_pressed(command):
			_remember(command)
	if Input.is_action_just_pressed("lock_on"):
		_toggle_lock()


func _remember(command: String) -> void:
	_buffer = command
	_buffer_time = BUFFER_TIME


func _can_act() -> bool:
	match state:
		State.MOVE: return true
		State.ATTACK: return state_time >= _attack.chain
		State.DODGE: return state_time >= 0.34
		State.PARRY: return state_time >= 0.34 or _done
		State.HURT: return state_time >= 0.3
	return false


## A esquiva interrompe golpe, aparar e cura a qualquer momento.
func _can_dodge_out() -> bool:
	return state in [State.ATTACK, State.PARRY, State.HEAL]


func _run_buffer() -> void:
	var command := _buffer
	_buffer = ""
	match command:
		"light":
			var combo: String = _attack.next if state == State.ATTACK else weapon.light
			_start_attack(combo)
		"heavy":
			_start_attack(weapon.heavy)
		"dodge":
			_start_dodge()
		"parry":
			if _spend(parry_cost):
				_enter(State.PARRY, "parry")
				face(_aim())
				Sfx.play(self, "aparar_gesto")
		"heal":
			if heals > 0 and health < max_health:
				_enter(State.HEAL, "heal")
				Sfx.play(self, "cura")
		"stake":
			var target := stake_candidate()
			if target:
				_start_stake(target)


func _wish() -> Vector3:
	if not controls_enabled:
		return Vector3.ZERO
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	return Vector3(input.x, 0, input.y).rotated(Vector3.UP, camera_rig.rotation.y)


# --- Estados ---

func _enter(next: State, clip := "") -> void:
	state = next
	state_time = 0.0
	_done = false
	trail.active = false
	model.stake.visible = false
	if clip:
		model.play(PlayerMoves.CLIPS[clip])
	else:
		model.stop()


func _process_move(delta: float) -> void:
	var wish := _wish()
	var moving := wish.length_squared() > 0.01
	var sprinting := moving and Input.is_action_pressed("sprint") and not _winded
	if sprinting:
		stamina = maxf(0.0, stamina - sprint_cost * delta)
		_regen_wait = maxf(_regen_wait, 0.15)
		_winded = stamina <= 0.0
	if lock_target and not sprinting:
		turn_to(flat_to(lock_target.global_position), 16.0, delta)
	elif moving:
		turn_to(wish, turn_speed, delta)
	_move_body(wish * (sprint_speed if sprinting else run_speed), acceleration, delta)
	_step_sounds(delta)


func _step_sounds(delta: float) -> void:
	_step_phase += Vector2(velocity.x, velocity.z).length() * delta
	if _step_phase > 1.3 and is_on_floor():
		_step_phase = 0.0
		Sfx.play(self, "passo", -6.0, 0.15)


func _start_attack(attack_name: String) -> void:
	var attack: Dictionary = weapon.attacks[attack_name]
	if not _spend(attack.stamina):
		return
	_attack_name = attack_name
	_attack = attack
	_already_hit.clear()
	_enter(State.ATTACK, attack_name)


func _process_attack(delta: float) -> void:
	# Até o corte sair, o golpe ainda acompanha o alvo.
	if state_time < _attack.hit[0]:
		turn_to(_aim(), 18.0, delta)
	var speed := 0.0
	if state_time >= _attack.lunge[0] and state_time < _attack.lunge[1]:
		speed = _attack.lunge[2]
		var target := _nearest_enemy(3.0, 60.0)
		if target and flat_to(target.global_position).length() < 1.15:
			speed = 0.0
	var drift := Vector3.ZERO if speed > 0.0 else _wish() * ATTACK_DRIFT
	_move_body(facing() * speed + drift, 90.0, delta)

	trail.active = state_time >= _attack.hit[0] - 0.06 and state_time < _attack.hit[1] + 0.03
	if state_time >= _attack.hit[0] and not _done:
		_done = true
		Sfx.play(self, _attack.sound)
	if state_time >= _attack.hit[0] and state_time < _attack.hit[1]:
		for ghoul: Ghoul in _enemies():
			if ghoul not in _already_hit and reaches(ghoul, _attack.reach, _attack.arc):
				_already_hit.append(ghoul)
				if ghoul.take_hit(self, _attack) == HitResult.HIT:
					freeze(_attack.stop)
					camera_rig.shake(_attack.shake)
	# Passado o golpe, andar já tira Matteo da recuperação.
	var walking_out: bool = state_time >= _attack.chain and _wish().length_squared() > 0.01
	if state_time >= _attack.total or walking_out:
		_enter(State.MOVE)


func _start_dodge() -> void:
	if not _spend(dodge_cost):
		return
	var wish := _wish()
	if wish.length_squared() > 0.01:
		_dodge_direction = wish.normalized()
		_enter(State.DODGE, "dodge")
		face(_dodge_direction)
	else:
		_dodge_direction = -facing()
		_enter(State.DODGE, "backstep")
	Sfx.play(self, "esquiva")
	Fx.burst(get_parent(), global_position + Vector3.UP * 0.1, Fx.DUST, 8, 2.0, -_dodge_direction + Vector3.UP)


func _process_dodge(delta: float) -> void:
	var fade := 1.0 - smoothstep(0.24, DODGE_TIME, state_time)
	_move_body(_dodge_direction * dodge_speed * fade, 120.0, delta)
	if state_time >= DODGE_TIME:
		_enter(State.MOVE)


func _process_still(duration: float, delta: float) -> void:
	_move_body(Vector3.ZERO, 40.0, delta)
	if state_time >= duration:
		_enter(State.MOVE)


func _process_heal(delta: float) -> void:
	_move_body(_wish() * 1.3, acceleration, delta)
	if lock_target:
		turn_to(flat_to(lock_target.global_position), 10.0, delta)
	if state_time >= HEAL_MOMENT and not _done:
		_done = true
		heals -= 1
		health = minf(max_health, health + heal_amount)
		Sfx.play(self, "cura_efeito")
		Fx.burst(get_parent(), global_position + Vector3.UP, Fx.HEAL, 14, 2.5)
	if state_time >= HEAL_TIME:
		_enter(State.MOVE)


func _start_stake(target: Ghoul) -> void:
	_stake_target = target
	target.hold_for_stake()
	_enter(State.STAKE, "stake")
	model.stake.visible = true


func _process_stake(delta: float) -> void:
	var offset := flat_to(_stake_target.stake_point()) if is_instance_valid(_stake_target) else Vector3.ZERO
	var slide := Vector3.ZERO
	if not _done and offset.length() > 0.1:
		turn_to(offset, 20.0, delta)
		slide = (offset - offset.normalized() * 0.95) / 0.12
	_move_body(slide.limit_length(9.0), 120.0, delta)
	if state_time >= STAKE_MOMENT and not _done:
		_done = true
		if is_instance_valid(_stake_target):
			_stake_target.stake()
		freeze(0.16)
		camera_rig.shake(0.7)
	if state_time >= STAKE_TIME:
		_enter(State.MOVE)


# --- Golpes recebidos ---

func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	if state in [State.DEAD, State.STAKE] or _invulnerable > 0.0:
		return HitResult.EVADED
	if state == State.DODGE and state_time >= dodge_invulnerable.x and state_time <= dodge_invulnerable.y:
		return HitResult.EVADED
	var toward := flat_to(attacker.global_position)
	if state == State.PARRY and attack.parryable \
			and state_time >= parry_window.x and state_time <= parry_window.y \
			and rad_to_deg(facing().angle_to(toward)) < 90.0:
		_done = true
		stamina = minf(max_stamina, stamina + 25.0)
		_invulnerable = 0.25
		freeze(0.12)
		camera_rig.shake(0.45)
		Sfx.play(self, "aparar")
		Fx.burst(get_parent(), global_position + Vector3.UP * 1.25 + facing() * 0.6, Fx.SPARK, 22, 6.0, facing() + Vector3.UP)
		return HitResult.PARRIED

	health = maxf(0.0, health - attack.damage * ARMORS[armor].damage)
	_invulnerable = 0.55
	_buffer = ""
	freeze(0.08)
	camera_rig.shake(0.55)
	push(-toward.normalized() * attack.push)
	model.flash(HIT_FLASH)
	Sfx.play(self, "matteo_ferido")
	Fx.burst(get_parent(), global_position + Vector3.UP * 1.1, Fx.BLOOD, 12, 3.5, -toward.normalized() + Vector3.UP)
	if health <= 0.0:
		_enter(State.DEAD, "death")
		_set_lock(null)
		died.emit()
	else:
		_enter(State.HURT, "hurt")
	return HitResult.HIT


func _show_armor() -> void:
	if model.body.has_method("set_armor"):
		model.body.set_armor(armor)


# --- Fôlego ---

func _spend(amount: float) -> bool:
	# Como em outros soulslikes, basta ter algum fôlego para agir.
	if stamina <= 0.0:
		stamina_denied = 0.35
		Sfx.play(self, "sem_folego")
		return false
	stamina = maxf(0.0, stamina - amount)
	_regen_wait = stamina_delay
	return true


func _update_stamina(delta: float) -> void:
	_regen_wait -= delta
	if _regen_wait <= 0.0 and state != State.DEAD:
		stamina = minf(max_stamina, stamina + stamina_regen * delta)
	if stamina > max_stamina * 0.2:
		_winded = false


# --- Alvos ---

func _enemies() -> Array[Node]:
	return get_tree().get_nodes_in_group("ghouls")


## Direção do golpe: alvo travado, ou o inimigo perto da linha do cursor, ou o próprio cursor.
func _aim() -> Vector3:
	if is_instance_valid(lock_target):
		return flat_to(lock_target.global_position)
	var direction := flat_to(cursor)
	var target := _nearest_enemy(4.0, aim_assist, direction)
	return flat_to(target.global_position) if target else direction


func _nearest_enemy(distance: float, half_arc: float, direction := Vector3.ZERO) -> Ghoul:
	if direction.length_squared() < 0.01:
		direction = facing()
	var best: Ghoul = null
	for ghoul: Ghoul in _enemies():
		var offset := flat_to(ghoul.global_position)
		if ghoul.is_active() and offset.length() < distance and rad_to_deg(direction.angle_to(offset)) < half_arc:
			best = ghoul
			distance = offset.length()
	return best


## O inimigo caído ou ajoelhado que a estaca alcança agora.
func stake_candidate() -> Ghoul:
	var best: Ghoul = null
	var distance := STAKE_RANGE
	for ghoul: Ghoul in _enemies():
		var offset := flat_to(ghoul.stake_point()).length()
		if ghoul.can_be_staked() and offset < distance:
			best = ghoul
			distance = offset
	return best


## O inimigo em pé mais perto de um ponto.
func _find_lock(near: Vector3, range_limit := LOCK_RANGE) -> Ghoul:
	var best: Ghoul = null
	var best_distance := INF
	for ghoul: Ghoul in _enemies():
		if not ghoul.is_active() or flat_to(ghoul.global_position).length() > range_limit \
				or wall_between(ghoul.global_position):
			continue
		var distance := near.distance_to(ghoul.global_position)
		if distance < best_distance:
			best = ghoul
			best_distance = distance
	return best


## Trava no inimigo perto do cursor; no mesmo inimigo, solta.
func _toggle_lock() -> void:
	var target := _find_lock(cursor)
	_set_lock(null if target == lock_target else target)


func _set_lock(target: Ghoul) -> void:
	lock_target = target


func _update_lock() -> void:
	if lock_target == null:
		return
	if not is_instance_valid(lock_target) or lock_target.is_gone() \
			or flat_to(lock_target.global_position).length() > LOCK_RANGE * 1.25:
		_set_lock(_find_lock(global_position, 10.0))
	elif not lock_target.is_active():
		# Caído: passa para outro inimigo em pé, se houver.
		var other := _find_lock(global_position, 10.0)
		if other:
			_set_lock(other)
