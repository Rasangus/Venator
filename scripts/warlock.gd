class_name Warlock
extends Boss
## Jonathan, o traidor da ordem. No chão mantém distância: feitiços, raízes sob os pés de Matteo e, de perto, talhos.
## Com metade da vida levanta voo e arranca o cenário para arremessar. No ar a arma branca não o alcança; ele desce
## num mergulho a cada poucos arremessos e fica ofegante no chão. Tiros também o derrubam, e aparar um
## objeto o devolve. O voo é só do modelo: o corpo segue pelo chão.

@export_group("Voo")
@export var height := 1.5
## Acima disto a arma branca passa por baixo.
@export var out_of_reach := 0.8
## Arremessos entre dois mergulhos.
@export var casts_per_slam := Vector2i(2, 3)
## Tempo no chão depois do mergulho e depois de derrubado.
@export var tired_time := 2.6
@export var knocked_time := 3.2
## Postura que os tiros somam até derrubá-lo do ar.
@export var air_limit := 60.0

const ATTACKS := {
	"slash": {
		"hits": [[0.5, 0.6], [0.95, 1.06]], "track": [[0.0, 0.42], [0.6, 0.86]], "moves": [[0.4, 0.55, 7.0], [0.84, 1.0, 8.0]], "total": 1.7,
		"damage": 18.0, "reach": 2.3, "arc": 130.0, "push": 4.0, "parryable": true, "sound": "corte_leve",
	},
	# Abre os braços e empurra tudo em volta.
	"burst": {
		"hits": [[0.9, 1.05]], "track": [[0.0, 0.7]], "moves": [], "total": 1.8,
		"damage": 26.0, "reach": 3.3, "arc": 360.0, "push": 12.0, "parryable": false, "sound": "feitico",
	},
	# Só o gesto: o que fere sai em _on_swing.
	"bolt": {
		"hits": [[0.6, 0.65], [0.95, 1.0], [1.3, 1.35]], "track": [[0.0, 1.3]], "moves": [], "total": 1.9,
		"damage": 0.0, "reach": -1.0, "arc": 0.0, "push": 0.0, "parryable": false, "sound": "feitico",
	},
	"roots": {
		"hits": [[0.8, 0.85], [1.1, 1.15], [1.4, 1.45]], "track": [[0.0, 0.7]], "moves": [], "total": 1.8,
		"damage": 0.0, "reach": -1.0, "arc": 0.0, "push": 0.0, "parryable": false, "sound": "feitico",
	},
	# No ar.
	"throw": {
		"hits": [[1.2, 1.25]], "track": [[0.0, 1.2]], "moves": [], "total": 1.9,
		"damage": 0.0, "reach": -1.0, "arc": 0.0, "push": 0.0, "parryable": true, "sound": "feitico",
	},
	"volley": {
		"hits": [[1.2, 1.25], [1.55, 1.6], [1.9, 1.95], [2.25, 2.3]], "track": [[0.0, 2.25]], "moves": [], "total": 2.9,
		"damage": 0.0, "reach": -1.0, "arc": 0.0, "push": 0.0, "parryable": true, "sound": "feitico",
	},
	"slam": {
		"hits": [[1.0, 1.15]], "track": [[0.0, 0.7]], "moves": [], "total": 1.6, "through": true,
		"damage": 34.0, "reach": 2.8, "arc": 360.0, "push": 12.0, "parryable": false, "sound": "vampiro_sopro",
	},
}
const LEAVES := Color("50653c")
const CLOSE := 2.7
const RISE_TIME_AT := 1.4
const TRANSFORM_TIME := 2.6
## Do mergulho, quando ele deixa de subir e cai sobre o ponto marcado.
const SLAM_DROP := Vector2(0.7, 1.0)
## Tempo do clipe "knocked" até ele ficar de joelhos.
const KNOCKED := 0.8
## Os clipes que se repetem.
const TIRED_LOOP := 2.0
## Onde os objetos pairam: direita, altura e para trás.
const ONE_SLOT := Vector3(0.9, 2.5, 0.0)
const SLOTS: Array[Vector3] = [Vector3(1.2, 1.9, 0.2), Vector3(-1.2, 1.9, 0.2), Vector3(0.6, 2.9, 0.3), Vector3(-0.6, 2.9, 0.3)]
## Até onde ele puxa objetos do cenário.
const PULL := 11.0

var lift := 0.0
## A clareira: ele não sai deste círculo. Quem cria a luta preenche.
var arena_center := Vector3.ZERO
var arena_radius := 0.0

var _held_things: Array[Hurled] = []
var _casts := 0
var _casts_left := 2
var _air_posture := 0.0
var _burst_done := false
var _on_knees := false
## Clareia o chão em volta, por trás para não pintar o rosto: de preto, à noite, ele sumiria contra a mata.
var _aura := OmniLight3D.new()


func _ready() -> void:
	super()
	_aura.light_color = HexBolt.GLOW
	_aura.omni_range = 6.0
	add_child(_aura)


func _attacks() -> Dictionary:
	return ATTACKS


func _clips() -> Dictionary:
	return JonathanMoves.CLIPS


func wake() -> void:
	super()
	_wait = 1.0


func is_airborne() -> bool:
	return lift > out_of_reach


func _physics_process(delta: float) -> void:
	if _freeze <= 0.0:
		lift = move_toward(lift, _wanted_lift(), delta * (7.5 if state != State.CHASE else 3.0))
	model.lift = lift
	_aura.position = Vector3(0, lift + 1.0, 0) - facing() * 0.7
	_aura.light_energy = move_toward(_aura.light_energy, 0.0 if is_gone() or state == State.DYING else 3.6 if enraged else 2.4, 3.0 * delta)
	super(delta)
	var from_center := flat_to(arena_center)
	if arena_radius > 0.0 and from_center.length() > arena_radius:
		global_position += from_center * (1.0 - arena_radius / from_center.length())


func _wanted_lift() -> float:
	if not enraged:
		return 0.0
	match state:
		State.CHASE: return height
		State.ROAR: return height if state_time >= RISE_TIME_AT else 0.0
		State.ATTACK: return 0.0 if attack_name == "slam" and state_time >= SLAM_DROP.x else height
	return 0.0


## Do alto, ele enxerga por cima do que está na clareira.
func wall_between(point: Vector3) -> bool:
	return not is_airborne() and super(point)


# --- Segunda fase ---

func _start_rage() -> void:
	super()
	_burst_done = false
	_casts_left = randi_range(casts_per_slam.x, casts_per_slam.y)
	_enter(State.ROAR, "transform")
	Sfx.play(self, "feitico", 2.0)
	raging.emit()


func _process_roar(delta: float) -> void:
	_move_body(Vector3.ZERO, 30.0, delta)
	turn_to(flat_to(target.global_position), 4.0, delta)
	if state_time >= RISE_TIME_AT and not _burst_done:
		_burst_done = true
		target.camera_rig.shake(0.9)
		rise_burst(get_parent())
		if flat_to(target.global_position).length() < 3.2 and target.state == Player.State.MOVE:
			target.push(flat_to(target.global_position).normalized() * 9.0)
	if state_time >= TRANSFORM_TIME:
		_wait = 0.2
		_enter(State.CHASE)


## Folhas e terra sobem com ele. A cena da história usa o mesmo.
func rise_burst(parent: Node3D) -> void:
	Sfx.play(self, "raizes", 2.0)
	Fx.burst(parent, global_position + Vector3.UP * 0.2, LEAVES, 50, 8.0, Vector3.UP, 0.13, 1.1, 75.0)
	Fx.burst(parent, global_position + Vector3.UP * 0.2, DUST, 30, 6.0, Vector3.UP, 0.1, 0.9, 85.0)


# --- Escolha dos golpes ---

func _choose(distance: float, delta: float) -> String:
	if enraged:
		return _choose_airborne(distance, delta)
	if _leap_next:
		_leap_next = false
		return _pick({"bolt": 2.0, "roots": 2.0})
	if distance < CLOSE:
		return _pick({"slash": 4.0, "burst": 7.0 if _target_behind() else 2.0})
	if distance < 5.0:
		return _pick({"bolt": 1.0, "roots": 2.0}) if randf() < 1.6 * delta else ""
	return _pick({"bolt": 3.0, "roots": 2.0}) if randf() < 4.0 * delta else ""


func _choose_airborne(distance: float, delta: float) -> String:
	if lift < height * 0.9 or distance > 16.0:
		return ""
	if _casts >= _casts_left:
		return "slam" if distance < 9.0 else ""
	return _pick({"throw": 3.0, "volley": 2.0 if _casts > 0 else 0.6, "bolt": 1.2}) if randf() < 6.0 * delta else ""


func start_attack(new_attack: String) -> void:
	_burst_done = false
	super(new_attack)
	match new_attack:
		"throw": _lift_things(1)
		"volley": _lift_things(SLOTS.size())
		"slam": _pass_through(true)
	if enraged:
		_casts = 0 if new_attack == "slam" else _casts + 1
		if new_attack == "slam":
			_casts_left = randi_range(casts_per_slam.x, casts_per_slam.y)


func _process_attack(delta: float) -> void:
	if attack_name == "slam":
		_steer_slam()
	super(delta)


## Marca o ponto da queda quando para de seguir Matteo e chega lá no instante do impacto.
func _steer_slam() -> void:
	if state_time < SLAM_DROP.x or _burst_done:
		return
	_burst_done = true
	var distance := minf(flat_to(target.global_position).length(), 8.0)
	face(flat_to(target.global_position))
	_attack = _attack.duplicate()
	_attack.moves = [[SLAM_DROP.x, SLAM_DROP.y, distance / (SLAM_DROP.y - SLAM_DROP.x)]]
	Fx.sector(get_parent(), global_position + facing() * distance, Vector3.FORWARD, _attack.reach, 360.0, Color(Fx.BLOOD, 0.7), 0.6)


func _on_swing(index: int) -> void:
	match attack_name:
		"bolt": _cast_bolt("r" if index % 2 == 0 else "l")
		"roots": _raise_roots()
		"throw", "volley":
			if not _held_things.is_empty():
				_held_things.pop_front().launch()
		"slam":
			_land(0.9)
		"burst":
			Sfx.play(self, "raizes")
			Fx.sector(get_parent(), global_position, Vector3.FORWARD, _attack.reach, 360.0, Color(HexBolt.GLOW, 0.8), 0.35)
			Fx.burst(get_parent(), global_position + Vector3.UP * 0.6, HexBolt.DEEP, 40, 9.0, Vector3.UP, 0.12, 0.5, 90.0)
		_: super(index)


func _cast_bolt(hand: String) -> void:
	var bolt := HexBolt.new()
	bolt.caster = self
	bolt.target = target
	var from := global_position + Vector3.UP * (1.25 + lift) + facing() * 0.6 + facing().cross(Vector3.UP) * (0.3 if hand == "r" else -0.3)
	# Abre um pouco para o lado da mão e fecha em Matteo no caminho.
	var aim := (target.global_position + Vector3.UP * 0.9 - from).normalized()
	bolt.velocity = aim.rotated(Vector3.UP, deg_to_rad(-16.0 if hand == "r" else 16.0)) * HexBolt.SPEED
	bolt.position = get_parent().to_local(from)
	get_parent().add_child(bolt)
	Sfx.play(self, "feitico", -5.0, 0.15)


func _raise_roots() -> void:
	var roots := RootStrike.new()
	roots.caster = self
	roots.target = target
	# Adiante de quem corre em linha reta.
	var at := target.ground_point + Vector3(target.velocity.x, 0, target.velocity.z) * 0.5
	roots.position = get_parent().to_local(at)
	get_parent().add_child(roots)


func _rest() -> void:
	var done := attack_name
	super()
	if done == "slam":
		_kneel(tired_time)
	elif done in ["slash", "burst"] and randf() < retreat_chance:
		_leap_next = true
		_enter(State.HOP, "hop")
	elif enraged and randf() < rage_chain:
		_wait = 0.0


# --- Objetos ---

func _lift_things(count: int) -> void:
	for i in count:
		var thing := Hurled.new()
		thing.caster = self
		thing.target = target
		thing.hit = Hurled.ONE if count == 1 else Hurled.MANY
		thing.slot = ONE_SLOT if count == 1 else SLOTS[i]
		thing.prop = Hurled.pick(get_tree(), global_position, PULL)
		get_parent().add_child(thing)
		_held_things.append(thing)
	Sfx.play(self, "raizes", -2.0)


func _drop_things() -> void:
	for thing in _held_things:
		if is_instance_valid(thing):
			thing.shatter()
	_held_things.clear()


## O objeto que ele jogou voltou.
func struck_back(by: Player, hit: Dictionary) -> void:
	if is_active() and take_hit(by, hit) == HitResult.HIT and state not in [State.DYING, State.BROKEN]:
		_knock_down()


# --- No chão, vulnerável ---

func _enter(next: State, clip := "") -> void:
	if next != State.ATTACK:
		_drop_things()
	super(next, clip)


func _kneel(time: float) -> void:
	_daze_time = time
	_on_knees = true
	_enter(State.DAZED, "tired")


func _knock_down() -> void:
	_air_posture = 0.0
	_stun = 0.0
	_daze_time = knocked_time
	_on_knees = false
	_enter(State.DAZED, "knocked")
	Sfx.play(self, hurt_sound, 2.0)


func _process_stunned(duration: float, delta: float) -> void:
	if state == State.DAZED and _daze_time > DAZE_LIMIT:
		if not _on_knees and state_time >= KNOCKED:
			_on_knees = true
			_land(0.5)
			model.play(_clips()["tired"])
		elif _on_knees and model._time >= TIRED_LOOP:
			model.play(_clips()["tired"])
	super(duration, delta)


# --- Golpes recebidos ---

func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	var flying := is_airborne()
	# Golpes de arma branca são os únicos com avanço ("lunge").
	if flying and attack.has("lunge"):
		return HitResult.EVADED
	var result := super(attacker, attack)
	if flying and result == HitResult.HIT and state not in [State.DYING, State.BROKEN, State.DAZED, State.ROAR]:
		_air_posture += attack.posture
		if _air_posture >= air_limit or state == State.FLINCH:
			_knock_down()
	return result


func _fall() -> void:
	_drop_things()
	super()
