class_name Player
extends Fighter
## Matteo: movimento relativo à câmera e combate com arma branca e de fogo, mirado pelo cursor do mouse.

signal died
## Um ghoul finalizado rendeu amostras.
signal samples_gained

## Níveis de armadura: nome e parte do dano que passa.
const ARMORS: Array[Dictionary] = [
	{"name": "Sem sobretudo", "damage": 1.0},
	{"name": "Sobretudo", "damage": 0.75},
	{"name": "Traje de caçador", "damage": 0.6},
]

## Amostras que custam os primeiros pontos de uma habilidade. A cada `COST_EVERY` pontos nela, o preço sobe `COST_STEP`.
const SKILL_COST := 5
const COST_STEP := 5
const COST_EVERY := 10
## Habilidades melhoradas na fogueira. Cada efeito é [nome, quanto soma por ponto sobre o valor de base].
const SKILLS := {
	"vida": {"name": "Vida", "effects": [["Vida máxima", 0.05]]},
	"vigor": {"name": "Vigor", "effects": [["Fôlego máximo", 0.05]]},
	"forca": {"name": "Força", "effects": [["Dano corpo a corpo", 0.05], ["Stun corpo a corpo", 0.05]]},
	"agilidade": {"name": "Agilidade", "effects": [["Dano à distância", 0.05], ["Velocidade de ataque", 0.05]]},
	"mente": {"name": "Mente", "effects": [["Cura", 0.05], ["Stun de tiro", 0.10]]},
}

enum State { MOVE, ATTACK, DODGE, PARRY, HEAL, HURT, STAKE, DEAD, SHOOT, RELOAD, WAKE, THROW, CROSS }

@export var camera_rig: CameraRig

@export_group("Movimento")
@export var run_speed := 4.2
@export var sprint_speed := 6.8
@export var acceleration := 28.0
@export var turn_speed := 11.0

@export_group("Mira")
## Graus em torno do cursor em que o golpe se ajusta ao inimigo.
@export var aim_assist := 35.0

@export_group("Armas")
## Armas que Matteo já achou, na ordem em que são trocadas.
@export var melee_found: Array[String] = ["sabre", "machado", "claymore"]
@export var guns_found: Array[String] = ["flintlock", "bacamarte", "revolver", "mosquete", "besta"]
@export var reload_speed := 1.5
## Itens especiais já achados: "fogo_grego", "agua_benta" e "cruz" (ver Relics).
@export var relics_found: Array[String] = []
@export var max_fires := 0
@export var max_waters := 0
## Graus para cada lado da mira em que o tiro se ajusta ao inimigo mais próximo.
@export var gun_assist := 5.0
## Nós das mãos que seguram a arma branca e a de fogo.
@export var melee_hand := ^"Model/Sword"
@export var gun_hand := ^"Model/Gun"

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
@export var parry_window := Vector2(0.0, 0.34)
## Depois de um aparar que não pegou nada, tempo até poder tentar outro. Acertar libera na hora.
@export var parry_rest := 1.05
## Apertar antes da hora empurra a próxima tentativa para pelo menos isto adiante.
@export var parry_spam_rest := 0.4

@export_group("Cura")
@export var max_heals := FIRST_HEALS
@export var heal_amount := 45.0

## Curas com que Matteo começa o jogo.
const FIRST_HEALS := 3
const DODGE_TIME := 0.44
## Altura do cano e meia largura do corpo de um inimigo, para a ajuda de mira.
const GUN_HEIGHT := 1.1
const BODY_WIDTH := 0.35
const PARRY_TIME := 0.46
const HEAL_TIME := 1.1
## Joelhos no chão: a arma cai da mão.
const DROP_TIME := 0.95
## Fim da queda; só então o texto cobre o corpo.
const DEATH_TIME := 2.0
const WAKE_TIME := 1.75
const HEAL_MOMENT := 0.7
## Duração dos gestos de recarga, que recomeçam nos estágios mais longos.
const RELOAD_LOOP := 1.55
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
var weapon := {}
var gun: Gun
## Tempo restante do aviso de arma vazia ou aberta.
var gun_denied := 0.0
## Fogos gregos que restam. Descansar repõe.
var fires := 0
## O mesmo, para a água benta.
var waters := 0
## Segundos até a cruz poder ser usada de novo.
var cross_wait := 0.0
## Item especial que se tentou usar sem poder, e por quanto tempo avisar.
var relic_denied := ""
var relic_denied_time := 0.0
## Índice em ARMORS. Não se perde ao morrer.
var armor := 0:
	set(level):
		armor = clampi(level, 0, ARMORS.size() - 1)
		if is_node_ready():
			_show_armor()
## Amostras ainda não gastas. Ao morrer, ficam no chão (ver Stage).
var samples := 0
## Pontos em cada habilidade de SKILLS. Não se perdem ao morrer.
var skills := {"vida": 0, "vigor": 0, "forca": 0, "agilidade": 0, "mente": 0}
## Último lugar em que Matteo pisou.
var ground_point := Vector3.ZERO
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
var _parry_wait := 0.0
## Frasco na mão durante o arremesso, e o círculo que mostra onde ele vai cair.
var _throwing := "fogo_grego"
var _marker: Node3D
var _beam: CrossBeam
var _dropped_weapon: Node3D
var _guns := {}
var _gun_model: Node3D
var _reload_loop := 0.0

@onready var trail: SwordTrail = $Trail
@onready var _melee_mount: Node3D = get_node(melee_hand)
@onready var _gun_mount: Node3D = get_node(gun_hand)
@onready var spawn_point := global_position
@onready var _base_health := max_health
@onready var _base_stamina := max_stamina


func _ready() -> void:
	super()
	trail.blade = model.sword
	model.stepped.connect(_on_stepped)
	ground_point = global_position
	stamina = max_stamina
	heals = max_heals
	fires = max_fires
	waters = max_waters
	for id in guns_found:
		_guns[id] = Gun.new(id)
	equip_melee(melee_found[0])
	if not guns_found.is_empty():
		equip_gun(guns_found[0])
	_update_hands()
	_show_armor()


func _physics_process(delta: float) -> void:
	if read_mouse:
		cursor = camera_rig.mouse_ground_point(global_position.y)
	_read_commands(delta)
	stamina_denied = maxf(0.0, stamina_denied - delta)
	gun_denied = maxf(0.0, gun_denied - delta)
	relic_denied_time = maxf(0.0, relic_denied_time - delta)
	_recharge_cross(delta)
	# O aparar não espera nem a pausa de impacto de um golpe de Matteo.
	if _buffer == "parry" and stamina > 0.0 and (_can_act() or _can_parry_out()):
		_freeze = 0.0
	if _update_freeze(delta):
		return
	if is_on_floor() and state != State.DEAD:
		ground_point = global_position
	state_time += delta * model.pace
	_invulnerable = maxf(0.0, _invulnerable - delta)
	_parry_wait = maxf(0.0, _parry_wait - delta)
	_update_stamina(delta)
	_update_lock()
	if _can_act() or (_buffer == "dodge" and _can_dodge_out()) or (_buffer == "parry" and _can_parry_out()):
		_run_buffer()

	match state:
		State.MOVE: _process_move(delta)
		State.ATTACK: _process_attack(delta)
		State.DODGE: _process_dodge(delta)
		State.PARRY: _process_still(PARRY_TIME, delta)
		State.HEAL: _process_heal(delta)
		State.HURT: _process_still(HURT_TIME, delta)
		State.STAKE: _process_stake(delta)
		State.DEAD: _process_dead(delta)
		State.SHOOT: _process_shoot(delta)
		State.RELOAD: _process_reload(delta)
		State.WAKE: _process_still(WAKE_TIME, delta)
		State.THROW: _process_throw(delta)
		State.CROSS: _process_cross(delta)

	_animate(delta)
	trail.sample()
	if global_position.y < -20.0 and state != State.DEAD:
		respawn()


## Volta ao ponto de descanso. Com `animated`, começa ajoelhado e se levanta.
func respawn(animated := true) -> void:
	global_position = spawn_point
	velocity = Vector3.ZERO
	_knockback = Vector3.ZERO
	health = max_health
	stamina = max_stamina
	heals = max_heals
	fires = max_fires
	waters = max_waters
	cross_wait = 0.0
	_buffer = ""
	for owned: Gun in _guns.values():
		owned.refill()
	_parry_wait = 0.0
	model.show()
	_set_lock(null)
	if is_instance_valid(_dropped_weapon):
		_dropped_weapon.queue_free()
	model.rotation.y = 0.0
	if animated:
		_enter(State.WAKE, "wake")
		Fx.burst(get_parent(), global_position + Vector3.UP * 0.2, Fx.SPARK, 18, 1.6, Vector3.UP, 0.06, 1.6)
	else:
		_enter(State.MOVE)
	reset_physics_interpolation()
	camera_rig.hold = false
	camera_rig.snap_to_target()


# --- Melhorias ---

func gain_samples(amount: int) -> void:
	if amount <= 0:
		return
	samples += amount
	Sfx.play(self, "amostra")
	samples_gained.emit()


## Quanto a habilidade multiplica o valor de base. `effect` é a posição em SKILLS[id].effects.
func bonus(id: String, effect := 0) -> float:
	return 1.0 + SKILLS[id].effects[effect][1] * skills[id]


## Soma dos pontos gastos. Os chefes crescem com ele (ver Boss.match_level).
func level() -> int:
	return skills.values().reduce(func(sum: int, points: int) -> int: return sum + points, 0)


## Quantas amostras custa o próximo ponto da habilidade.
func skill_cost(id: String) -> int:
	@warning_ignore("integer_division")
	return SKILL_COST + COST_STEP * (skills[id] / COST_EVERY)


## Gasta amostras em um ponto. Devolve false se não houver o bastante.
func raise_skill(id: String) -> bool:
	var cost := skill_cost(id)
	if samples < cost:
		return false
	samples -= cost
	skills[id] += 1
	apply_skills()
	return true


## Recalcula vida e fôlego máximos; o que cresceu já vem cheio.
func apply_skills() -> void:
	var health_before := max_health
	var stamina_before := max_stamina
	max_health = _base_health * bonus("vida")
	max_stamina = _base_stamina * bonus("vigor")
	health = minf(max_health, health + maxf(0.0, max_health - health_before))
	stamina = minf(max_stamina, stamina + maxf(0.0, max_stamina - stamina_before))


func _empowered(attack: Dictionary, damage_bonus: float, stun_bonus: float) -> Dictionary:
	var hit := attack.duplicate()
	hit.damage *= damage_bonus
	hit.posture *= stun_bonus
	return hit


## O golpe da arma branca com os pontos de Força.
func _strengthened(attack: Dictionary) -> Dictionary:
	return _empowered(attack, bonus("forca", 0), bonus("forca", 1))


## O tiro com os pontos de Agilidade (dano) e de Mente (stun).
func _sharpened(shot: Dictionary) -> Dictionary:
	return _empowered(shot, bonus("agilidade", 0), bonus("mente", 1))


## Quantas vezes mais rápido Matteo golpeia e atira.
func attack_pace() -> float:
	return bonus("agilidade", 1)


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
	for command: String in ["dodge", "heal", "stake", "shoot", "reload", "next_melee", "previous_melee", "next_gun", "greek_fire", "holy_water", "cross"]:
		if Input.is_action_just_pressed(command):
			_remember(command)
	# Por último: apertado junto com outro comando, o aparar vence.
	if Input.is_action_just_pressed("parry"):
		if _parry_wait > 0.0:
			_parry_wait = maxf(_parry_wait, parry_spam_rest)
			Sfx.play(self, "sem_folego", -10.0)
		else:
			_remember("parry")
	if Input.is_action_just_pressed("lock_on"):
		_toggle_lock()


func _remember(command: String) -> void:
	_buffer = command
	_buffer_time = BUFFER_TIME


func _can_act() -> bool:
	match state:
		State.MOVE, State.RELOAD: return true
		State.SHOOT: return state_time >= gun.data.chain
		State.ATTACK: return state_time >= _attack.chain
		State.DODGE: return state_time >= 0.34
		State.PARRY: return state_time >= 0.34 or _done
		State.HURT: return state_time >= 0.3
		State.WAKE: return state_time >= 1.35
		State.THROW: return state_time >= ThrownFlask.KINDS[_throwing].hit.chain
		State.CROSS: return state_time >= Relics.CROSS.moment + Relics.CROSS.time
	return false


## A esquiva interrompe golpe, tiro, aparar, cura, fogo grego e cruz a qualquer momento; a recarga, qualquer comando interrompe.
func _can_dodge_out() -> bool:
	return state in [State.ATTACK, State.SHOOT, State.PARRY, State.HEAL, State.THROW, State.CROSS]


## O aparar interrompe o mesmo que a esquiva, e a própria esquiva. Só não sai com Matteo
## ferido, cravando a estaca ou se levantando.
func _can_parry_out() -> bool:
	return state != State.PARRY and (state == State.DODGE or _can_dodge_out())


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
				_parry_wait = parry_rest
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
		"shoot":
			_start_shoot()
		"reload":
			_press_reload()
		"next_melee", "previous_melee":
			if melee_found.size() > 1:
				var step := 1 if command == "next_melee" else -1
				var index := melee_found.find(weapon.id) + step
				equip_melee(melee_found[wrapi(index, 0, melee_found.size())])
				_enter(State.MOVE)
				Sfx.play(self, "troca_arma")
		"next_gun":
			if guns_found.size() > 1:
				equip_gun(guns_found[(guns_found.find(gun.id) + 1) % guns_found.size()])
				_enter(State.MOVE)
				Sfx.play(self, "troca_arma")
		"greek_fire":
			if _may_use("fogo_grego", fires > 0):
				_start_throw("fogo_grego")
		"holy_water":
			if _may_use("agua_benta", waters > 0):
				_start_throw("agua_benta")
		"cross":
			if _may_use("cruz", cross_wait <= 0.0):
				_enter(State.CROSS, "cross")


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
	# Golpe e tiro correm inteiros neste ritmo: gesto, janela de acerto e recuperação.
	model.pace = attack_pace() if next in [State.ATTACK, State.SHOOT] else 1.0
	_end_beam()
	if _marker:
		_marker.queue_free()
		_marker = null
	model.stake.visible = false
	if gun and next != State.RELOAD:
		gun.abort()
	_update_hands()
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
		turn_to(flat_to(lock_target.touch_point(global_position)), 16.0, delta)
	elif moving:
		turn_to(wish, turn_speed, delta)
	_move_body(wish * (sprint_speed if sprinting else run_speed), acceleration, delta)


func _on_stepped() -> void:
	if is_on_floor():
		Sfx.play(self, "passo", 0.0, 0.15)


func _start_attack(attack_name: String) -> void:
	var attack: Dictionary = weapon.attacks[attack_name]
	if not _spend(attack.stamina):
		return
	_attack_name = attack_name
	_attack = attack
	_already_hit.clear()
	_enter(State.ATTACK, attack_name)


## Golpe pesado dado pela fase, como ao quebrar tábuas: sai mesmo sem fôlego.
func strike(direction: Vector3) -> void:
	stamina = maxf(stamina, 1.0)
	face(direction)
	cursor = global_position + direction
	_start_attack(weapon.heavy)


func _process_attack(delta: float) -> void:
	# Até o corte sair, o golpe ainda acompanha o alvo.
	if state_time < _attack.hit[0]:
		turn_to(_aim(), 18.0 * model.pace, delta)
	var speed := 0.0
	if state_time >= _attack.lunge[0] and state_time < _attack.lunge[1]:
		# Mais depressa por menos tempo: o avanço cobre a mesma distância.
		speed = _attack.lunge[2] * model.pace
		var target := _nearest_enemy(3.0, 60.0)
		if target and flat_to(target.touch_point(global_position)).length() - target.girth < 1.15:
			speed = 0.0
	var drift := Vector3.ZERO if speed > 0.0 else _wish() * ATTACK_DRIFT
	_move_body(facing() * speed + drift, 90.0, delta)

	trail.active = state_time >= _attack.hit[0] - 0.06 and state_time < _attack.hit[1] + 0.03
	if state_time >= _attack.hit[0] and not _done:
		_done = true
		Sfx.play(self, _attack.sound)
	# Por mais rápido que seja o golpe, a janela vale por pelo menos um quadro.
	var opened: bool = state_time - delta * model.pace < _attack.hit[0]
	if state_time >= _attack.hit[0] and (state_time < _attack.hit[1] or opened):
		for ghoul: Ghoul in _enemies():
			if ghoul not in _already_hit and reaches(ghoul, _attack.reach, _attack.arc):
				_already_hit.append(ghoul)
				if ghoul.take_hit(self, _strengthened(_attack)) == HitResult.HIT:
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
		turn_to(flat_to(lock_target.touch_point(global_position)), 10.0, delta)
	if state_time >= HEAL_MOMENT and not _done:
		_done = true
		heals -= 1
		health = minf(max_health, health + heal_amount * bonus("mente"))
		Sfx.play(self, "cura_efeito")
		Fx.burst(get_parent(), global_position + Vector3.UP, Fx.CURE, 22, 2.5, Vector3.UP, 0.1, 0.8)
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
			# Fica cravada no corpo.
			model.stake.visible = false
		freeze(0.16)
		camera_rig.shake(0.7)
	if state_time >= STAKE_TIME:
		_enter(State.MOVE)


# --- Armas ---

func equip_melee(id: String) -> void:
	weapon = PlayerMoves.WEAPONS[id]
	for old: Node3D in _melee_mount.get_children():
		old.hide()
		if old.has_meta("weapon"):
			old.queue_free()
	var held: Node3D = weapon.scene.instantiate()
	held.set_meta("weapon", id)
	_melee_mount.add_child(held)
	trail.base_point = weapon.trail[0]
	trail.tip_point = weapon.trail[1]
	model.carry = weapon.carry


func equip_gun(id: String) -> void:
	if gun:
		gun.abort()
	if not _guns.has(id):
		_guns[id] = Gun.new(id)
	gun = _guns[id]
	if _gun_model:
		_gun_model.queue_free()
	_gun_model = gun.data.scene.instantiate()
	_gun_mount.add_child(_gun_model)
	_update_hands()


## A arma de fogo só sai do coldre para atirar e recarregar; recarregar e as armas longas ocupam as duas mãos.
func _update_hands() -> void:
	_gun_mount.visible = state in [State.SHOOT, State.RELOAD]
	_melee_mount.visible = state != State.RELOAD and not (state == State.SHOOT and gun.data.has("long"))
	if _gun_model is Crossbow:
		_gun_model.show_state(gun.ammo > 0 or gun.stage > 0, gun.ammo > 0)


func _start_shoot() -> void:
	if gun == null:
		return
	if not gun.can_fire():
		gun_denied = 0.35
		Sfx.play(self, "clique_vazio")
		return
	_enter(State.SHOOT, "shoot_long" if gun.data.has("long") else "shoot")


func _process_shoot(delta: float) -> void:
	if not _done:
		turn_to(_gun_aim(), 30.0, delta)
	_move_body(_wish() * reload_speed, acceleration, delta)
	if state_time >= gun.data.fire and not _done:
		_done = true
		_fire()
	if state_time >= gun.data.total:
		_enter(State.MOVE)


func _fire() -> void:
	var bolt: bool = gun.data.has("bolt")
	gun.ammo -= 1
	_update_hands()
	model.play(PlayerMoves.CLIPS["recoil_long" if gun.data.has("long") else "recoil"])
	face(_gun_aim())
	var direction := facing()
	var muzzle := global_position + Vector3.UP * 1.25 + direction * 0.95
	Sfx.play(self, gun.data.sound, 2.0, 0.04)
	if not bolt:
		Fx.burst(get_parent(), muzzle, Fx.SPARK, 14, 7.0, direction, 0.08, 0.14)
		Fx.burst(get_parent(), muzzle, Fx.ASH, 16, 2.2, direction + Vector3.UP * 0.5, 0.12, 0.8)
	camera_rig.shake(gun.data.shake)
	push(-direction * gun.data.recoil)

	if gun.data.spread > 0.0:
		for i in 7:
			var angle: float = deg_to_rad(lerpf(-gun.data.spread, gun.data.spread, i / 6.0))
			var ray := direction.rotated(Vector3.UP, angle)
			Fx.tracer(get_parent(), muzzle, muzzle + ray * _clear_distance(ray, gun.data.range * 0.75))
		for ghoul: Ghoul in _enemies():
			if ghoul.is_active() and reaches(ghoul, gun.data.range, gun.data.spread * 2.0):
				ghoul.take_hit(self, _sharpened(gun.hit_at(flat_to(ghoul.touch_point(global_position)).length() - ghoul.girth)))
		return

	var target := _in_line(direction, gun.data.range)
	var distance: float = flat_to(target.touch_point(global_position)).length() - target.girth if target else _clear_distance(direction, gun.data.range)
	var end := global_position + Vector3.UP * 1.1 + direction * maxf(distance, 1.2)
	if bolt:
		Fx.bolt(get_parent(), muzzle, end)
	else:
		Fx.tracer(get_parent(), muzzle, end)
	if target:
		target.take_hit(self, _sharpened(gun.hit_at(distance)))
	elif distance < gun.data.range:
		Fx.burst(get_parent(), global_position + Vector3.UP * 1.1 + direction * distance, Fx.DUST, 8, 2.5, -direction)


## O primeiro inimigo em pé que uma bala nesta direção encontra.
func _in_line(direction: Vector3, reach: float) -> Ghoul:
	var best: Ghoul = null
	for ghoul: Ghoul in _enemies():
		var offset := flat_to(ghoul.touch_point(global_position))
		var along := offset.dot(direction)
		if ghoul.is_active() and along > 0.0 and along < reach + ghoul.girth and (offset - direction * along).length() < 0.5 + ghoul.girth \
				and not wall_between(ghoul.touch_point(global_position)):
			best = ghoul
			reach = along - ghoul.girth
	return best


func _clear_distance(direction: Vector3, reach: float) -> float:
	var from := global_position + Vector3.UP
	var query := PhysicsRayQueryParameters3D.create(from, from + direction * reach, WALLS)
	var found := get_world_3d().direct_space_state.intersect_ray(query)
	return from.distance_to(found.position) if found else reach


## Parado, começa o próximo estágio; durante um estágio, tenta acertar a faixa.
func _press_reload() -> void:
	if gun == null:
		return
	if state == State.RELOAD:
		match gun.press():
			Gun.Result.HIT:
				_finish_stage("recarga_acerto")
				Fx.burst(get_parent(), global_position + Vector3.UP * 1.3 + facing() * 0.4, Fx.SPARK, 6, 2.5)
			Gun.Result.MISS:
				model.play(PlayerMoves.CLIPS["jam"])
				_reload_loop = state_time + gun.data.jam
				Sfx.play(self, "recarga_erro")
	elif gun.can_reload():
		gun.begin_stage()
		_enter(State.RELOAD, _reload_clip())
		_reload_loop = RELOAD_LOOP
		Sfx.play(self, "recarga_inicio")


func _process_reload(delta: float) -> void:
	var wish := _wish()
	if lock_target:
		turn_to(flat_to(lock_target.touch_point(global_position)), 10.0, delta)
	elif wish.length_squared() > 0.01:
		turn_to(wish, turn_speed, delta)
	_move_body(wish * reload_speed, acceleration, delta)
	# Nos estágios longos, o gesto se repete.
	if state_time >= _reload_loop:
		_reload_loop = state_time + RELOAD_LOOP
		model.play(PlayerMoves.CLIPS[_reload_clip()])
	if gun.advance(delta) == Gun.Result.DONE:
		_finish_stage("recarga_fim")


## Armar a corda da besta usa o gesto da vareta; pôr o virote, o da bala.
func _reload_clip() -> String:
	return "reload_%d" % ([2, 1][gun.stage] if gun.data.has("bolt") else gun.stage)


func _finish_stage(sound: String) -> void:
	Sfx.play(self, sound if gun.stage > 0 else "recarga_pronta")
	_enter(State.MOVE)


# --- Fogo grego, água benta e cruz ---

## Guarda um item especial. Outro igual aumenta em um quantos Matteo leva.
func gain_relic(id: String) -> void:
	if id == "fogo_grego":
		max_fires += 1 if id in relics_found else Relics.FIRST_FIRES
		fires = max_fires
	elif id == "agua_benta":
		max_waters += 1 if id in relics_found else Relics.FIRST_WATERS
		waters = max_waters
	if id not in relics_found:
		relics_found.append(id)


func _may_use(id: String, ready: bool) -> bool:
	if id not in relics_found:
		return false
	if not ready:
		relic_denied = id
		relic_denied_time = 0.35
		Sfx.play(self, "clique_vazio")
	return ready


func _recharge_cross(delta: float) -> void:
	if cross_wait <= 0.0 or state == State.CROSS:
		return
	cross_wait = maxf(0.0, cross_wait - delta)
	if cross_wait == 0.0 and state != State.DEAD:
		Sfx.play(self, "cruz_pronta")


## Para onde o frasco vai: o inimigo travado ou o cursor, até o alcance.
func _throw_target() -> Vector3:
	var offset := flat_to(lock_target.touch_point(global_position) if is_instance_valid(lock_target) else cursor)
	return global_position + offset.limit_length(ThrownFlask.KINDS[_throwing].hit.range)


func _start_throw(id: String) -> void:
	_throwing = id
	_enter(State.THROW, "throw")
	model.show_flask(id)
	# Mostra a área desde o preparo: dentro da do fogo grego, Matteo também se fere.
	var kind: Dictionary = ThrownFlask.KINDS[id]
	_marker = Fx.ring(kind.hit.radius, 0.14, kind.color)
	get_parent().add_child(_marker)
	_marker.global_position = _throw_target() + Vector3.UP * 0.07


func _process_throw(delta: float) -> void:
	var flask: Dictionary = ThrownFlask.KINDS[_throwing].hit
	if not _done:
		turn_to(flat_to(_throw_target()), 24.0, delta)
		_marker.global_position = _throw_target() + Vector3.UP * 0.07
	_move_body(_wish() * reload_speed, acceleration, delta)
	if state_time >= flask.moment and not _done:
		_done = true
		if _throwing == "fogo_grego":
			fires -= 1
		else:
			waters -= 1
		model.show_flask("")
		var thrown := ThrownFlask.new()
		thrown.id = _throwing
		thrown.marker = _marker
		_marker = null
		thrown.thrower = self
		thrown.target = _throw_target()
		# Sai de dentro do corpo, para não atravessar uma parede encostada.
		thrown.position = get_parent().to_local(global_position + Vector3.UP * 1.6)
		get_parent().add_child(thrown)
		Sfx.play(self, "arremesso")
	if state_time >= flask.total:
		_enter(State.MOVE)


func _process_cross(delta: float) -> void:
	var cross := Relics.CROSS
	var lit: float = state_time - cross.moment
	var aim := flat_to(lock_target.touch_point(global_position) if is_instance_valid(lock_target) else cursor)
	# A luz varre devagar: manter os ghouls dentro dela é a parte difícil.
	turn_to(aim, 24.0 if lit < 0.0 else cross.turn, delta)
	_move_body(_wish() * reload_speed, acceleration, delta)
	if lit >= 0.0 and lit < cross.time:
		_shine(delta)
	elif _beam:
		_end_beam()
	if lit >= cross.time + cross.rest:
		_enter(State.MOVE)


func _shine(delta: float) -> void:
	var cross := Relics.CROSS
	if _beam == null:
		_beam = CrossBeam.new()
		_beam.reach = cross.reach
		_beam.arc = cross.arc
		get_parent().add_child(_beam)
		camera_rig.shake(0.5)
	_beam.follow(global_position, model.rotation.y, delta)
	cross_wait = cross.recharge
	for ghoul: Ghoul in _enemies():
		if reaches(ghoul, cross.reach + (cross.grip if ghoul.state == Ghoul.State.COWER else 0.0), cross.arc):
			ghoul.bask(cross.damage if ghoul.turns_to_ash() else cross.boss_damage, delta)


func _end_beam() -> void:
	if _beam:
		_beam.end()
		_beam = null


# --- Golpes recebidos ---

func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	if state in [State.DEAD, State.STAKE, State.WAKE] or _invulnerable > 0.0:
		return HitResult.EVADED
	if state == State.DODGE and state_time >= dodge_invulnerable.x and state_time <= dodge_invulnerable.y:
		return HitResult.EVADED
	var toward := flat_to(attack.get("from", attacker.global_position))
	if state == State.PARRY and attack.parryable \
			and state_time >= parry_window.x and state_time <= parry_window.y \
			and rad_to_deg(facing().angle_to(toward)) < 90.0:
		_done = true
		_parry_wait = 0.0
		stamina = minf(max_stamina, stamina + 25.0)
		_invulnerable = 0.25
		freeze(0.12)
		camera_rig.shake(0.45)
		Sfx.play(self, "aparar")
		Fx.burst(get_parent(), global_position + Vector3.UP * 1.25 + facing() * 0.6, Fx.SPARK, 22, 6.0, facing() + Vector3.UP)
		return HitResult.PARRIED

	health = maxf(0.0, health - attack.damage * attacker.might * ARMORS[armor].damage)
	_invulnerable = 0.55
	_buffer = ""
	freeze(0.08)
	camera_rig.shake(0.55)
	push(-toward.normalized() * attack.push)
	model.flash(HIT_FLASH)
	Sfx.play(self, "matteo_ferido")
	Fx.burst(get_parent(), global_position + Vector3.UP * 1.1, Fx.BLOOD, 12, 3.5, -toward.normalized() + Vector3.UP)
	if health <= 0.0:
		die()
	else:
		_enter(State.HURT, "hurt")
	return HitResult.HIT


## Dano que corrói, como o da poça de praga: não interrompe nem empurra.
func sicken(damage: float) -> void:
	if state in [State.DEAD, State.STAKE, State.WAKE]:
		return
	health = maxf(0.0, health - damage * ARMORS[armor].damage)
	model.flash(Fx.HEAL, 0.1)
	if health <= 0.0:
		die()


## Mata Matteo na hora. `how` é o clipe: "death" cai de joelhos; "fall" se debate na queda,
## com a câmera parada na beira.
func die(how := "death") -> void:
	if state == State.DEAD:
		return
	health = 0.0
	_buffer = ""
	_set_lock(null)
	_enter(State.DEAD, how)
	if how == "fall":
		camera_rig.hold = true
		Sfx.play(self, "matteo_ferido")
	died.emit()


## Caindo em um buraco, e não abatido.
func is_falling_to_death() -> bool:
	return state == State.DEAD and camera_rig.hold


func _process_dead(delta: float) -> void:
	_move_body(Vector3.ZERO, acceleration, delta)
	if state_time >= DROP_TIME and not _done and not is_falling_to_death():
		_done = true
		_drop_weapon()
		Sfx.play(self, "queda", -4.0)


## A arma escapa da mão e fica deitada no chão até Matteo renascer.
func _drop_weapon() -> void:
	_dropped_weapon = weapon.scene.instantiate()
	get_parent().add_child(_dropped_weapon)
	var held: Node3D = _melee_mount.get_child(-1)
	_dropped_weapon.global_transform = held.global_transform
	_dropped_weapon.reset_physics_interpolation()
	_melee_mount.hide()
	var along := facing().rotated(Vector3.UP, deg_to_rad(-65.0))
	var size := held.global_basis.get_scale()
	var lying := Transform3D(Basis(Vector3.UP, along, Vector3.UP.cross(along)).scaled_local(size),
		global_position + facing() * 0.15 + along * 0.55 + Vector3.UP * 0.05)
	var tween := _dropped_weapon.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(_dropped_weapon, "global_transform", lying, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(Sfx.play.bind(_dropped_weapon, "aparar_gesto"))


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
		return flat_to(lock_target.touch_point(global_position))
	var direction := flat_to(cursor)
	var target := _nearest_enemy(4.0, aim_assist, direction)
	return flat_to(target.touch_point(global_position)) if target else direction


func _nearest_enemy(distance: float, half_arc: float, direction := Vector3.ZERO) -> Ghoul:
	if direction.length_squared() < 0.01:
		direction = facing()
	var best: Ghoul = null
	for ghoul: Ghoul in _enemies():
		var offset := flat_to(ghoul.touch_point(global_position))
		if ghoul.is_active() and ghoul.is_seen() and offset.length() - ghoul.girth < distance and rad_to_deg(direction.angle_to(offset)) < half_arc:
			best = ghoul
			distance = offset.length() - ghoul.girth
	return best


## Direção do tiro: alvo travado, ou o inimigo sob o cursor, ou o mais próximo a até `gun_assist` graus da mira.
func _gun_aim() -> Vector3:
	if is_instance_valid(lock_target):
		return flat_to(lock_target.touch_point(global_position))
	var best: Ghoul = null
	var pointed := false
	var nearest := INF
	for ghoul: Ghoul in _enemies():
		var offset := flat_to(ghoul.touch_point(global_position))
		var distance := offset.length() - ghoul.girth
		if not ghoul.is_active() or not ghoul.is_seen() or distance > gun.data.range:
			continue
		var under := _is_pointed(ghoul, offset)
		if (pointed and not under) or (under == pointed and distance >= nearest):
			continue
		if (under or _off_aim(ghoul, offset) <= gun_assist) and not wall_between(ghoul.touch_point(global_position)):
			best = ghoul
			pointed = under
			nearest = distance
	return flat_to(best.touch_point(global_position)) if best else flat_to(cursor)


## Para onde o cursor aponta, visto a esta altura do piso de Matteo. Na câmera inclinada, o cursor no
## peito de um inimigo cai no chão bem atrás dele.
func _cursor_at(height: float) -> Vector3:
	var ray := -camera_rig.camera.global_basis.z
	return flat_to(cursor + ray * (height / ray.y))


## O cursor está sobre o corpo do inimigo, na tela.
func _is_pointed(ghoul: Ghoul, offset: Vector3) -> bool:
	var base := ghoul.global_position.y - global_position.y + ghoul.raised()
	var feet := _cursor_at(base)
	var head := _cursor_at(base + ghoul.stature)
	var closest := Geometry3D.get_closest_point_to_segment(offset, feet, head)
	return closest.distance_to(offset) < BODY_WIDTH + ghoul.girth


## Graus entre a mira e a beira do corpo do inimigo, com o cursor no chão ou na altura da arma.
func _off_aim(ghoul: Ghoul, offset: Vector3) -> float:
	var off := INF
	for height: float in [0.0, GUN_HEIGHT]:
		var direction := _cursor_at(height)
		if direction.length_squared() > 0.01:
			off = minf(off, rad_to_deg(direction.angle_to(offset)))
	return off - rad_to_deg(atan2(BODY_WIDTH + ghoul.girth, offset.length()))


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
		if not ghoul.is_active() or not ghoul.is_seen() or flat_to(ghoul.touch_point(global_position)).length() > range_limit \
				or wall_between(ghoul.touch_point(global_position)):
			continue
		var distance := near.distance_to(ghoul.touch_point(near))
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
	if not is_instance_valid(lock_target) or lock_target.is_gone() or not lock_target.is_seen() \
			or flat_to(lock_target.touch_point(global_position)).length() > LOCK_RANGE * 1.25:
		_set_lock(_find_lock(global_position, 10.0))
	elif not lock_target.is_active():
		# Caído: passa para outro inimigo em pé, se houver.
		var other := _find_lock(global_position, 10.0)
		if other:
			_set_lock(other)
