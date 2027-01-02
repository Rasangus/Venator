class_name Linden
extends Boss
## Van Der Linden, Caçador de Caçadores: o chefe da cidade. Guarda distância com uma besta em cada mão, salta de lado
## quando Matteo arma um golpe e espalha armadilhas. Depois de alguns ataques à distância precisa armar as bestas de
## novo, de joelhos: é a hora de chegar nele. Os virotes em sequência podem ser aparados e voltam.
## Na segunda fase os virotes pegam fogo e ele também atira para o alto.

@export_group("Bestas")
## Ataques à distância entre duas recargas, na primeira e na segunda fase.
@export var loads := Vector2i(3, 4)
@export var reload_time := 2.4
## Pausa entre dois saltos de esquiva, na primeira e na segunda fase.
@export var dodge_rest := Vector2(3.2, 2.2)
## Armadilhas abertas ao mesmo tempo.
@export var max_traps := 6

const CLOSE := 2.8
const SPEED := 17.0
const PIERCE_SPEED := 30.0
const PIERCE_REACH := 16.0
## Instante da mira longa em que a direção fica marcada.
const PIERCE_LOCK := 1.0
const TWIN := {"damage": 15.0, "push": 3.0, "parryable": true}
const FAN := {"damage": 17.0, "push": 5.0, "parryable": false}
const PIERCE := {"damage": 30.0, "push": 9.0, "parryable": false}
const FAN_ARC := 76.0
const SIDE_SPEED := 10.0
const SIDE_TIME := 0.45
const ENRAGE_TIME := 2.2
const ENRAGE_FLAME := 1.2
const RANGED := ["twin", "fan", "pierce", "rain"]

var _left := 3
var _reloading := false
var _asleep := true
var _dodge_wait := 0.0
var _side := Vector3.ZERO
var _seen := false
var _lit := false
var _aimed := false


func _ready() -> void:
	super()
	_left = loads.x
	_rest_pose()


func _attacks() -> Dictionary:
	return LindenMoves.ATTACKS


func _clips() -> Dictionary:
	return LindenMoves.CLIPS


func wake() -> void:
	super()
	_asleep = false
	_wait = 0.8


func _physics_process(delta: float) -> void:
	super(delta)
	if _asleep and model._time >= 3.0:
		_rest_pose()


func _rest_pose() -> void:
	model.play(_clips()["stand"])


# --- Segunda fase ---

func _start_rage() -> void:
	super()
	_lit = false
	_left = loads.y
	_enter(State.ROAR, "enrage")
	Sfx.play(self, wake_sound, 2.0)
	raging.emit()


func _process_roar(delta: float) -> void:
	_move_body(Vector3.ZERO, 30.0, delta)
	turn_to(flat_to(target.global_position), 4.0, delta)
	if state_time >= ENRAGE_FLAME and not _lit:
		_lit = true
		model.set_burning(true)
		_load_both()
		target.camera_rig.shake(0.6)
		Sfx.play(self, "fogueira_acende", 3.0)
		for side: String in ["r", "l"]:
			Fx.burst(get_parent(), model.muzzle(side), Fx.FLAME, 24, 4.0, Vector3.UP, 0.12, 0.7, 90.0)
			Fx.light(get_parent(), model.muzzle(side), Fx.FLAME, 5.0, 5.0, 0.8)
	if state_time >= ENRAGE_TIME:
		_wait = 0.2
		_enter(State.CHASE)


# --- Escolha dos golpes ---

func _process_chase(delta: float) -> void:
	_dodge_wait -= delta
	var swinging := target.state == Player.State.ATTACK
	var fresh := swinging and not _seen
	_seen = swinging
	if ai_enabled and not _rage_due and target.state != Player.State.DEAD:
		if fresh and _dodge_wait <= 0.0 and _in_danger():
			_dodge()
			return
		if _left <= 0:
			if flat_to(target.global_position).length() < 4.0 and _last_attack != "":
				# Primeiro abre distância; o nome vazio evita recuar duas vezes.
				_last_attack = ""
				_enter(State.HOP, "hop")
				Sfx.play(self, "esquiva")
			else:
				_reload()
			return
	super(delta)


func _choose(distance: float, delta: float) -> String:
	if _leap_next:
		_leap_next = false
		return _pick(_ranged(maxf(distance, 4.6)))
	if distance < CLOSE:
		return _pick({"slash": 4.0, "kick": 6.0 if _target_behind() else 2.0})
	if distance > 15.0 or randf() > 3.5 * delta:
		return ""
	return _pick(_ranged(distance))


func _ranged(distance: float) -> Dictionary:
	var weights := {"twin": 3.0}
	if distance < 7.5:
		weights["fan"] = 2.0
	if distance > 4.5:
		weights["pierce"] = 2.0
	if get_tree().get_nodes_in_group(HunterTrap.GROUP).size() <= max_traps - HunterTrap.THROWN:
		weights["traps"] = 1.6
	if enraged:
		weights["rain"] = 2.4
	return weights


func start_attack(new_attack: String) -> void:
	_aimed = false
	super(new_attack)
	if new_attack in RANGED:
		_left -= 1


func _process_attack(delta: float) -> void:
	if attack_name == "pierce" and not _aimed and state_time >= PIERCE_LOCK:
		_aimed = true
		Fx.sector(get_parent(), global_position, facing(), PIERCE_REACH, 4.0, Color(Fx.BLOOD, 0.8), 0.45)
		Sfx.play(self, "clique_vazio", 2.0)
	super(delta)


func _on_swing(index: int) -> void:
	match attack_name:
		"twin":
			var side := "r" if index % 2 == 0 else "l"
			_shoot(side, _aim_from(side), SPEED, TWIN)
		"fan":
			var count := 9 if enraged else 7
			for i in count:
				var along := float(i) / (count - 1) - 0.5
				_shoot("l" if along < 0.0 else "r", facing().rotated(Vector3.UP, -deg_to_rad(FAN_ARC) * along), SPEED, FAN, i % 3 == 0)
		"pierce":
			_shoot("r", facing(), PIERCE_SPEED, PIERCE)
			target.camera_rig.shake(0.3)
		"traps": _throw_traps()
		"rain": _shoot_up(index)
		_: super(index)


func _rest() -> void:
	var done := attack_name
	super()
	if done == "kick" or (done == "slash" and randf() < retreat_chance):
		_leap_next = _left > 0
		_enter(State.HOP, "hop")
		Sfx.play(self, "esquiva")
	elif enraged and randf() < rage_chain:
		_wait = 0.0


# --- Tiros ---

## Do centro do corpo à frente, na altura do peito: a ponta da besta pode estar do outro lado de uma parede ou de Matteo.
func _shoot(side: String, direction: Vector3, speed: float, hit: Dictionary, loud := true) -> void:
	model.set_loaded(side, false)
	var bolt := HunterBolt.new()
	bolt.caster = self
	bolt.target = target
	bolt.hit = hit
	bolt.burning = enraged
	bolt.velocity = direction * speed
	bolt.position = get_parent().to_local(_muzzle(side))
	get_parent().add_child(bolt)
	if loud:
		Sfx.play(self, "tiro_besta", -2.0)


func _muzzle(side: String) -> Vector3:
	var across := facing().cross(Vector3.UP) * (0.3 if side == "r" else -0.3)
	return global_position + Vector3.UP * 1.3 + facing() * 0.55 + across


func _aim_from(side: String) -> Vector3:
	var at := target.global_position
	# Na segunda fase, atira adiante de quem corre em linha reta.
	if enraged:
		at += Vector3(target.velocity.x, 0, target.velocity.z) * flat_to(at).length() / SPEED * 0.7
	var aim := (at - _muzzle(side)) * Vector3(1, 0, 1)
	# Colado nele, a mira não pode virar para trás.
	return aim.normalized() if aim.length() > 0.3 and aim.dot(facing()) > 0.0 else facing()


func _throw_traps() -> void:
	var toward := flat_to(target.global_position)
	var reach := clampf(toward.length() * 0.6, 2.0, 6.0)
	for i in HunterTrap.THROWN:
		var spot := global_position + toward.normalized().rotated(Vector3.UP, deg_to_rad((i - 1) * 42.0)) * (reach + (0.0 if i == 1 else 0.8))
		var wall := PhysicsRayQueryParameters3D.create(global_position + Vector3.UP, spot + Vector3.UP, WALLS)
		var found := get_world_3d().direct_space_state.intersect_ray(wall)
		if found:
			spot = found.position - (spot - global_position).normalized() * 0.7
		var trap := HunterTrap.new()
		trap.caster = self
		trap.target = target
		trap.from = model.muzzle("l")
		trap.position = get_parent().to_local(Vector3(spot.x, global_position.y, spot.z))
		get_parent().add_child(trap)
	Sfx.play(self, "arremesso")


## Dois virotes por tiro: um em Matteo, adiante se ele corre, e outro em volta.
func _shoot_up(index: int) -> void:
	model.set_loaded("r" if index % 2 == 0 else "l", false)
	Sfx.play(self, "tiro_besta", -2.0)
	var ahead := Vector3(target.velocity.x, 0, target.velocity.z) * 0.55
	for spot: Vector3 in [ahead, Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * randf_range(2.4, 4.0)]:
		var falling := BoltRain.new()
		falling.caster = self
		falling.target = target
		falling.position = get_parent().to_local(target.ground_point + spot)
		get_parent().add_child(falling)


func _reload() -> void:
	_reloading = true
	_daze_time = reload_time
	_enter(State.DAZED, "reload")
	Sfx.play(self, "recarga_inicio", 2.0)


func _load_both() -> void:
	for side: String in ["r", "l"]:
		model.set_loaded(side, true)


# --- Esquiva ---

func _in_danger() -> bool:
	var toward := flat_to(target.global_position)
	return toward.length() < 3.6 and rad_to_deg(target.facing().angle_to(-toward)) < 70.0


func _dodge() -> void:
	_dodge_wait = dodge_rest.y if enraged else dodge_rest.x
	var toward := flat_to(target.global_position).normalized()
	var right := facing().cross(Vector3.UP)
	# Para o lado livre.
	var way := 1.0 if randf() < 0.5 else -1.0
	if wall_between(global_position + right * way * 3.5):
		way = -way
	_enter(State.HOP)
	_side = (right * way - toward * 0.6).normalized()
	model.play(_clips()["side"] if way > 0.0 else PoseAnimator.mirrored(_clips()["side"]))
	Sfx.play(self, "esquiva")


func _process_hop(delta: float) -> void:
	if _side == Vector3.ZERO:
		super(delta)
		return
	_move_body(_side * (SIDE_SPEED if state_time < 0.3 else 0.0), 110.0, delta)
	turn_to(flat_to(target.global_position), 14.0, delta)
	if state_time >= SIDE_TIME:
		_wait = 0.1
		_leap_next = _left > 0
		_enter(State.CHASE)


func _enter(next: State, clip := "") -> void:
	if next != State.HOP:
		_side = Vector3.ZERO
	# Atordoado no meio da recarga, termina de armar antes de voltar à luta.
	if _reloading and next not in [State.DAZED, State.DYING]:
		_reloading = false
		_left = loads.y if enraged else loads.x
		_load_both()
		Sfx.play(self, "recarga_fim", 2.0)
	super(next, clip)


# --- Golpes recebidos ---

## Antes da luta nada o alcança: a névoa se fecharia com Matteo do lado de fora.
func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	if _asleep:
		return HitResult.EVADED
	# No começo do salto a lâmina passa no vazio; a bala, não.
	if _side != Vector3.ZERO and state_time < 0.25 and not attack.get("shot", false):
		return HitResult.EVADED
	return super(attacker, attack)


func _can_burn() -> bool:
	return not _asleep and super()


func ignite(damage_per_second: float, time: float) -> void:
	if not _asleep:
		super(damage_per_second, time)


func _fall() -> void:
	clear_field(get_tree())
	super()


## Tira do chão e do ar o que é dele.
static func clear_field(tree: SceneTree) -> void:
	for group: StringName in [HunterTrap.GROUP, BoltRain.GROUP, HunterBolt.GROUP]:
		for thing: Node in tree.get_nodes_in_group(group):
			thing.queue_free()
