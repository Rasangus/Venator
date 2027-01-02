class_name Matriarch
extends Boss
## Matriarca, Flagelo da Praga: a chefe da ponte. Gigante, sai do rio e se apoia no parapeito com as mãos de baixo;
## ataca com as de cima, morde e cospe praga. Não sai do lugar. O que as armas alcançam são as mãos apoiadas,
## a mão que acabou de bater e a cabeça quando desce. Com metade da vida, grita e chama dois mega ghouls, que
## pulam a mureta do outro lado. Morta ela, eles caem junto.
## A origem fica no parapeito, na altura do piso, com a frente para a ponte.

## Raio de cada parte do corpo para os golpes de Matteo.
@export var limb_radius := 0.9
## Vida dos mega ghouls que ela chama, em vezes a deles: Matteo ainda só tem o sabre.
@export var brood_health := 0.6
## Com mega ghouls de pé, ela ataca com pausas tantas vezes maiores.
@export var brood_patience := 2.0
## Onde eles pousam, a partir dela.
@export var brood_landings: Array[Vector3] = [Vector3(8.3, 0, 3.7), Vector3(8.3, 0, -3.7)]
## Com que rapidez o alvo do golpe segue Matteo, em m/s.
@export var aim_speed := 9.0

const MEGA := preload("res://scenes/ghoul_mega.tscn")
const RISE_LENGTH := 2.6
const RISE_CRY := 1.9
const SCREAM_LENGTH := 3.0
const SCREAM_PEAK := Vector2(1.0, 2.4)
const SCREAM_RING := 0.35
## Quanto os mega ghouls levam para subir do rio e pular a mureta.
const CLIMB_TIME := 1.15
## Partes do corpo, por nome de matriarca_model.gd. As que estiverem abaixo de REACHABLE podem ser feridas.
const LIMBS := ["plant_l", "plant_r", "l", "r", "head"]
const REACHABLE := 2.2
## Até onde os golpes chegam: largura da ponte a partir do parapeito e comprimento para cada lado.
const DECK := Vector2(1.6, 9.0)
const ALONG := 8.0
## Quanto do antebraço, para cada lado da mão, acerta na varrida.
const SWEEP_WIDTH := 1.1
const SINK_SPLASH := 1.9

var brood: Array[Ghoul] = []

var _screaming := false
var _cried := false
var _ring := 0.0
var _placed := false
## Onde o golpe vai cair, no piso.
var _mark := Vector3.ZERO
var _shadow: MeshInstance3D
var _sunk := false


func _ready() -> void:
	super()
	girth = limb_radius


func _attacks() -> Dictionary:
	return MatriarcaMoves.ATTACKS


func _clips() -> Dictionary:
	return MatriarcaMoves.CLIPS


## Não sai do lugar, nem empurrada.
func _move_body(_wanted: Vector3, _acceleration: float, _delta: float) -> void:
	velocity = Vector3.ZERO
	_knockback = Vector3.ZERO


## Sempre de frente para a ponte: quem se vira são o tronco e a cabeça, para `model.target`.
func turn_to(_direction: Vector3, _speed: float, _delta: float) -> void:
	pass


func face(direction: Vector3) -> void:
	if not _placed:
		_placed = true
		model.rotation.y = atan2(-direction.x, -direction.z)


func limb(part: String) -> Vector3:
	return model.hand_transform(part).origin


## A parte ao alcance mais perto, dando preferência à que está na frente de Matteo.
func touch_point(from: Vector3) -> Vector3:
	var best := limb("plant_l")
	var least := INF
	var ahead := target.facing() if is_instance_valid(target) else Vector3.ZERO
	for part: String in LIMBS:
		var at := limb(part)
		if at.y > global_position.y + REACHABLE or at.y < global_position.y - 1.0:
			continue
		at.y = global_position.y
		var offset := at - from
		var away := Vector2(offset.x, offset.z).length() * (1.0 + ahead.angle_to(offset) * 0.6)
		if away < least:
			least = away
			best = at
	best.y = global_position.y
	return best


## A cabeça, que cai na ponte quando a postura quebra.
func stake_point() -> Vector3:
	var head := limb("head")
	return Vector3(head.x, global_position.y, head.z) if state == State.BROKEN else touch_point(target.global_position)


# --- Despertar e grito ---

## Escondida no rio, debaixo da ponte: o primeiro quadro de "rise".
func feed() -> void:
	var first: Array = _clips()["rise"][0]
	model.play([[0.01, "lin", first[2]]], true)
	_set_solid(false)
	_aim(global_position + facing() * 5.0, INF)


func wake() -> void:
	super()
	_set_solid(true)
	_screaming = false
	_cried = false
	_enter(State.ROAR, "rise")


## Dormindo, nada a fere: a luta só começa com Matteo dentro da névoa.
func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	return super(attacker, attack) if ai_enabled else HitResult.EVADED


func _can_burn() -> bool:
	return super() and ai_enabled


func _start_rage() -> void:
	super()
	_screaming = true
	_cried = false
	_ring = 0.0
	_enter(State.ROAR, "scream")
	raging.emit()


func _process_roar(delta: float) -> void:
	_aim(target.global_position, aim_speed * delta)
	if state_time >= (SCREAM_PEAK.x if _screaming else RISE_CRY) and not _cried:
		_cried = true
		target.camera_rig.shake(1.0 if _screaming else 0.8)
		if _screaming:
			Sfx.play(self, wake_sound, 3.0)
			_call_brood()
			# Quem estiver colado é empurrado, sem dano.
			if flat_to(target.global_position).length() < 7.0 and target.state == Player.State.MOVE:
				target.push(flat_to(target.global_position).normalized() * 12.0)
	if _screaming and state_time > SCREAM_PEAK.x and state_time < SCREAM_PEAK.y:
		_ring -= delta
		if _ring <= 0.0:
			_ring = SCREAM_RING
			target.camera_rig.shake(0.5)
			Fx.pulse(get_parent(), global_position + facing() * 3.0, 1.0, 9.0, Color(Fx.BLOOD, 0.4), 0.7)
	if state_time >= (SCREAM_LENGTH if _screaming else RISE_LENGTH):
		_wait = 0.4
		_enter(State.CHASE)


# --- Mega ghouls ---

func _call_brood() -> void:
	var group: Encounter = get_parent()
	for spot in brood_landings:
		var ghoul := group.summon(MEGA, global_position + spot)
		ghoul.max_health *= brood_health
		ghoul.health = ghoul.max_health
		ghoul.rise_health *= brood_health
		brood.append(ghoul)
		_climb(ghoul, signf(spot.x))


## Sobe do rio, passa por cima da mureta e pousa na ponte.
func _climb(ghoul: Ghoul, side: float) -> void:
	var to := ghoul.global_position
	var from := to + Vector3(side * 4.2, -3.5, 0)
	var top := to + Vector3(side * 2.0, 2.2, 0)
	ghoul.set_physics_process(false)
	ghoul.remove_from_group("ghouls")
	ghoul.face(Vector3(-side, 0, 0))
	ghoul.global_position = from
	ghoul.reset_physics_interpolation()
	var climb := ghoul.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	climb.tween_method(func(x: float) -> void:
		ghoul.global_position = from.lerp(top, x).lerp(top.lerp(to, x), x), 0.0, 1.0, CLIMB_TIME).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	climb.tween_callback(_landed.bind(ghoul))


func _landed(ghoul: Ghoul) -> void:
	# Ela pode morrer com eles ainda no ar.
	if ghoul.is_gone():
		return
	ghoul.add_to_group("ghouls")
	ghoul.set_physics_process(true)
	ghoul._wait = 0.8
	Sfx.play(ghoul, "queda", 3.0)
	Sfx.play(ghoul, ghoul.wake_sound)
	target.camera_rig.shake(0.6)
	Fx.burst(ghoul.get_parent(), ghoul.global_position + Vector3.UP * 0.1, Fx.DUST, 30, 7.0, Vector3.UP, 0.13, 0.6, 85.0)


func _brood_standing() -> bool:
	return brood.any(func(ghoul: Ghoul) -> bool: return is_instance_valid(ghoul) and not ghoul.is_gone())


# --- Golpes ---

## Leva o alvo na direção de `to`, sem sair do piso que as mãos alcançam.
func _aim(to: Vector3, most: float) -> void:
	var ahead := facing()
	var along := ahead.cross(Vector3.UP)
	var offset := flat_to(to)
	var wanted := global_position + ahead * clampf(offset.dot(ahead), DECK.x, DECK.y) + along * clampf(offset.dot(along), -ALONG, ALONG)
	_mark = wanted if most == INF else _mark.move_toward(wanted, most)
	model.target = model.to_local(_mark)


func _process_chase(delta: float) -> void:
	if _rage_due:
		_start_rage()
		return
	_wait -= delta
	if not ai_enabled or target.state == Player.State.DEAD:
		return
	_aim(target.global_position, aim_speed * delta)
	if _wait <= 0.0:
		start_attack(_choose(0.0, delta))


func _choose(_distance: float, _delta: float) -> String:
	var calm := _brood_standing()
	var offset := flat_to(target.global_position)
	if absf(offset.dot(facing().cross(Vector3.UP))) > ALONG + 1.0:
		return "spit"
	# Com os mega ghouls de pé, menos golpes que tomam a ponte toda.
	return _pick({_arm(): 4.0, "sweep": 1.0 if calm else 2.0, "grab": 1.0 if calm else 2.0,
		"crush": 0.5 if calm else (2.0 if enraged else 1.2), "spit": 1.5})


## O braço do lado em que Matteo está.
func _arm() -> String:
	return "slam_r" if facing().cross(Vector3.UP).dot(flat_to(target.global_position)) > 0.0 else "slam_l"


func start_attack(new_attack: String) -> void:
	super(new_attack)
	if new_attack not in ["spit", "sweep"]:
		_shadow = Fx.disc(self, _attack.reach, Color(Fx.BLOOD, 0.5) if not _attack.parryable else Color(Fx.SPARK, 0.3))


func _enter(next: State, clip := "") -> void:
	_drop_shadow()
	super(next, clip)


func _drop_shadow() -> void:
	if is_instance_valid(_shadow):
		_shadow.queue_free()
	_shadow = null


func _process_attack(delta: float) -> void:
	for span: Array in _attack.track:
		if state_time >= span[0] and state_time < span[1]:
			_aim(target.global_position, aim_speed * delta)
	if is_instance_valid(_shadow):
		# A sombra da mão cresce até o golpe cair.
		_shadow.global_position = _mark + Vector3.UP * 0.08
		_shadow.scale = Vector3.ONE * clampf(state_time / _attack.hits[0][0], 0.05, 1.0)
	super(delta)


## Os golpes acertam onde caem, e não a partir dela. Na varrida, é o antebraço inteiro, do parapeito até a mão.
func reaches(other: Fighter, reach: float, _arc: float) -> bool:
	if reach <= 0.0 or absf(other.global_position.y - global_position.y) > 1.5:
		return false
	if attack_name != "sweep":
		var gap := other.global_position - _mark
		return Vector2(gap.x, gap.z).length() < reach
	var hand := flat_to(limb("r"))
	var offset := flat_to(other.global_position)
	var along := facing().cross(Vector3.UP)
	return absf(offset.dot(along) - hand.dot(along)) < SWEEP_WIDTH and offset.dot(facing()) < hand.dot(facing()) + reach


func _on_swing(_index: int) -> void:
	match attack_name:
		"slam_r", "slam_l":
			_dust(_mark, 0.6)
		"sweep":
			Sfx.play(self, "corte_pesado", 3.0)
			target.camera_rig.shake(0.4)
		"grab":
			_dust(_mark, 0.5)
		"crush":
			_dust(_mark, 1.0)
			Fx.pulse(get_parent(), _mark, 1.0, _attack.reach, Color(Fx.SPARK, 0.5), 0.3)
			if enraged:
				var wave := GroundWave.new()
				wave.caster = self
				wave.target = target
				wave.radius = _attack.reach
				wave.position = get_parent().to_local(_mark)
				get_parent().add_child(wave)
		"spit":
			_spit()
	_drop_shadow()


func _dust(at: Vector3, force: float) -> void:
	target.camera_rig.shake(force)
	Sfx.play(self, "acerto_pesado", 3.0)
	Fx.burst(get_parent(), at + Vector3.UP * 0.1, DUST, 40, 8.0, Vector3.UP, 0.15, 0.6, 85.0)


## Uma golfada onde Matteo está, as outras em volta dele.
func _spit() -> void:
	Sfx.play(self, "matriarca_praga", 2.0)
	var count := 3 if not enraged or _brood_standing() else 5
	var start := randf() * TAU
	for i in count:
		var spot := target.global_position
		if i > 0:
			spot += Vector3.FORWARD.rotated(Vector3.UP, start + TAU * i / (count - 1)) * randf_range(2.4, 3.6)
		var ground := _floor_at(spot)
		if ground == Vector3.INF:
			continue
		var glob := PlagueGlob.new()
		glob.caster = self
		glob.target = target
		glob.landing = ground
		glob.flight = 1.15 + 0.17 * i
		glob.position = get_parent().to_local(limb("mouth"))
		get_parent().add_child(glob)


func _floor_at(at: Vector3) -> Vector3:
	var from := Vector3(at.x, global_position.y + 1.0, at.z)
	var found := get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 2.0, WALLS))
	return found.position if found else Vector3.INF


func _rest() -> void:
	super()
	if _brood_standing():
		_wait *= brood_patience
	elif enraged and randf() < rage_chain:
		_wait = 0.0


## Desaba reto para a frente, no meio das mãos.
func _process_broken(delta: float) -> void:
	_aim(global_position + facing() * 4.0, aim_speed * delta)
	super(delta)


## Depois da estaca: recua a cabeça, sem sair do lugar.
func _process_hop(_delta: float) -> void:
	if state_time >= 0.6:
		_wait = 0.2
		_enter(State.CHASE)


# --- Morte ---

func _fall() -> void:
	_drop_shadow()
	super()


## Solta a ponte e afunda no rio.
func _process_dying(delta: float) -> void:
	super(delta)
	if state_time >= SINK_SPLASH and not _sunk:
		_sunk = true
		target.camera_rig.shake(0.9)
		Sfx.play(self, "queda_agua", 4.0)
		for spot: float in [-2.5, 0.0, 2.5]:
			var at := global_position - facing() * 2.5 + facing().cross(Vector3.UP) * spot
			Fx.burst(get_parent(), at, Color("a6b4bb"), 46, 11.0, Vector3.UP, 0.15, 1.5, 12.0)
