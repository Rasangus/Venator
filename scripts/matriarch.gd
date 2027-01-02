class_name Matriarch
extends Boss
## Matriarca, Flagelo da Praga: a chefe da ponte. Presa ao monte de corpos de onde brota, não anda; vira-se devagar,
## alcança longe com os quatro braços e cospe praga em quem se afasta. Com metade da vida, grita e chama
## dois mega ghouls, que pulam a mureta. Morta ela, eles caem junto.

## Raio do monte em que ela se apoia.
@export var body_radius := 1.9
## Vida dos mega ghouls que ela chama, em vezes a deles: Matteo ainda só tem o sabre.
@export var brood_health := 0.6
## Com mega ghouls de pé, ela ataca com pausas tantas vezes maiores.
@export var brood_patience := 2.0
## Onde eles pousam, a partir do lugar dela no grupo.
@export var brood_landings: Array[Vector3] = [Vector3(-3.3, 0, 7.5), Vector3(3.3, 0, 7.5)]

const MEGA := preload("res://scenes/ghoul_mega.tscn")
const RISE_LENGTH := 2.6
const RISE_CRY := 1.1
const SCREAM_LENGTH := 3.0
const SCREAM_PEAK := Vector2(1.0, 2.4)
const SCREAM_RING := 0.35
## Quanto os mega ghouls levam para subir do rio e pular a mureta.
const CLIMB_TIME := 1.15
const CLOSE := 4.3
const FAR := 6.0
## De que altura a praga sai da boca.
const MOUTH := 3.6

var brood: Array[Ghoul] = []

var _screaming := false
var _cried := false
var _ring := 0.0
var _struck := false


func _ready() -> void:
	super()
	girth = body_radius


func _attacks() -> Dictionary:
	return MatriarcaMoves.ATTACKS


func _clips() -> Dictionary:
	return MatriarcaMoves.CLIPS


## Não sai do lugar, nem empurrada.
func _move_body(_wanted: Vector3, _acceleration: float, _delta: float) -> void:
	velocity = Vector3.ZERO
	_knockback = Vector3.ZERO


## A cabeça, que cai à frente quando a postura quebra.
func stake_point() -> Vector3:
	return global_position + facing() * (body_radius + 0.5) if state == State.BROKEN else global_position


# --- Despertar e grito ---

## Encolhida sobre o monte: o primeiro quadro de "rise".
func feed() -> void:
	var first: Array = _clips()["rise"][0]
	model.play([[0.01, "lin", first[2]]], true)


func wake() -> void:
	super()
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
	turn_to(flat_to(target.global_position), 3.0, delta)
	if state_time >= (SCREAM_PEAK.x if _screaming else RISE_CRY) and not _cried:
		_cried = true
		target.camera_rig.shake(1.0 if _screaming else 0.6)
		if _screaming:
			Sfx.play(self, wake_sound, 3.0)
			_call_brood()
			# Quem estiver colado é empurrado, sem dano.
			if flat_to(target.global_position).length() < 5.0 and target.state == Player.State.MOVE:
				target.push(flat_to(target.global_position).normalized() * 12.0)
	if _screaming and state_time > SCREAM_PEAK.x and state_time < SCREAM_PEAK.y:
		_ring -= delta
		if _ring <= 0.0:
			_ring = SCREAM_RING
			target.camera_rig.shake(0.5)
			Fx.pulse(get_parent(), global_position, body_radius, 9.0, Color(Fx.BLOOD, 0.4), 0.7)
	if state_time >= (SCREAM_LENGTH if _screaming else RISE_LENGTH):
		_wait = 0.4
		_enter(State.CHASE)


# --- Mega ghouls ---

func _call_brood() -> void:
	var group: Encounter = get_parent()
	for spot in brood_landings:
		var ghoul := group.summon(MEGA, group.to_global(position + spot))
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

func _process_chase(delta: float) -> void:
	if _rage_due:
		_start_rage()
		return
	_wait -= delta
	if not ai_enabled or target.state == Player.State.DEAD:
		return
	turn_to(flat_to(target.global_position), turn_rate, delta)
	if _wait <= 0.0:
		start_attack(_choose(flat_to(target.global_position).length(), delta))


func _choose(distance: float, _delta: float) -> String:
	var aside := rad_to_deg(facing().angle_to(flat_to(target.global_position)))
	if aside > 100.0:
		return "crush"
	if distance < CLOSE:
		if aside > 40.0:
			return _pick({"sweep": 4.0, "crush": 1.0})
		return _pick({_arm(): 4.0, "sweep": 2.5, "crush": 1.8 if enraged else 1.0})
	# Com os mega ghouls de pé, nada de botes vindos de longe.
	var calm := _brood_standing()
	if distance < FAR:
		return _pick({"grab": 1.0 if calm else 3.0, "spit": 1.5, "crush": 1.0 if enraged else 0.0})
	return _pick({"spit": 3.0, "crush": 1.5 if enraged and not calm else 0.0})


## O braço do lado em que Matteo está.
func _arm() -> String:
	return "slam_r" if facing().cross(Vector3.UP).dot(flat_to(target.global_position)) > 0.0 else "slam_l"


func start_attack(new_attack: String) -> void:
	_struck = false
	super(new_attack)


func _on_swing(_index: int) -> void:
	var ahead := facing()
	match attack_name:
		"slam_r", "slam_l":
			_dust(global_position + ahead * 3.7, 0.5)
		"sweep":
			Sfx.play(self, "corte_pesado", 2.0)
		"grab":
			Sfx.play(self, "corte_pesado", 2.0)
			_dust(global_position + ahead * 5.0, 0.5)
		"crush":
			_dust(global_position + ahead * 2.6, 0.9)
			Fx.pulse(get_parent(), global_position, body_radius, _attack.reach, Color(Fx.SPARK, 0.5), 0.3)
			if enraged:
				var wave := GroundWave.new()
				wave.caster = self
				wave.target = target
				wave.radius = _attack.reach
				wave.position = get_parent().to_local(global_position)
				get_parent().add_child(wave)
		"spit":
			_spit()


func _dust(at: Vector3, force: float) -> void:
	target.camera_rig.shake(force)
	Sfx.play(self, "acerto_pesado", 2.0)
	Fx.burst(get_parent(), at + Vector3.UP * 0.1, DUST, 34, 7.0, Vector3.UP, 0.13, 0.6, 85.0)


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
		glob.position = get_parent().to_local(global_position + facing() * 1.2 + Vector3.UP * MOUTH)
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


## Depois da estaca: recua a cabeça, sem sair do lugar.
func _process_hop(_delta: float) -> void:
	if state_time >= 0.6:
		_wait = 0.2
		_enter(State.CHASE)
