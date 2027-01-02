class_name Ghoul
extends Fighter
## Ghoul comum: cerca, avança e ataca em turnos com os outros. Cai com a vida zerada e volta
## a se levantar, a menos que receba a estaca.

## Morto de vez. O corpo fica no chão.
signal destroyed

enum State { CHASE, ATTACK, FLINCH, PARRIED, HOP, BROKEN, DOWN, RISE, DYING, ROAR, DAZED, COWER }

@export var target: Player
## Som ao despertar o grupo (ver Encounter.wake).
@export var wake_sound := "ghoul_grito"
@export var hurt_sound := "ghoul_ferido"
## Desenha as barras sob os pés. O chefe usa a barra grande.
@export var small_bars := true

## Amostras que rende a Matteo ao morrer de vez. Cair e se levantar não conta.
@export var samples := 1

@export_group("Comportamento")
@export var run_speed := 5.8
@export var circle_speed := 2.3
@export var circle_distance := 3.4
## Com que rapidez se vira para Matteo fora dos golpes.
@export var turn_rate := 9.0
## Pausa entre ataques, sorteada neste intervalo.
@export var attack_pause := Vector2(0.25, 0.8)
## Quantos podem atacar ao mesmo tempo.
@export var max_attackers := 2

@export_group("Resistência")
## Golpes somam a sua postura aqui; só ao chegar neste valor o ghoul leva stun. Zera depois.
@export var stun_limit := 60.0
@export var max_posture := 150.0
@export var posture_regen := 14.0
@export var broken_time := 3.2
@export var broken_damage := 1.5
@export var parry_posture := 90.0
@export var down_time := 5.0
@export var rise_health := 70.0
## Parte do dano das queimaduras que ele leva.
@export var burn_taken := 1.0

## O ghoul é pálido: o clarão branco comum mal apareceria nele.
const PALE_FLASH := Color("f6d08a")
const DANGER_FLASH := Color("963a30")
const FLINCH_TIME := 0.4
## Sem apanhar por este tempo, o acúmulo para o stun se perde.
const STUN_MEMORY := 3.0
## Quanto o stun de um tiro cresce se acertar durante o aviso vermelho.
const WARNING_STUN := 2.0
const PARRIED_TIME := 1.1
const HOP_TIME := 0.45
const RISE_TIME := 0.95
## Depois disto o corpo já assentou e para de ser processado.
const SETTLE_TIME := 1.5
const CORPSE_TINT := Color("15131c")
## Intervalo entre as queimaduras.
const BURN_TICK := 0.5
## Na luz da cruz: intervalo entre as queimaduras e com que velocidade recua dela.
const LIGHT_TICK := 0.25
const COWER_SPEED := 1.4
## Fora da luz por mais que isto, o tempo dentro dela volta a zero.
const LIGHT_MEMORY := 0.2

var state := State.CHASE
var posture := 0.0
var attack_name := ""
var ai_enabled := true

var _attack := {}
var _hit_index := -1
var _hit_done := false
var _wait := 1.0
var _circle_side := 1.0
var _stun := 0.0
var _stun_wait := 0.0
var _flinches := 0
var _flinch_memory := 0.0
var _posture_wait := 0.0
var _held := false
var _daze_time := 0.0
## Tempo até poder ser atordoado de novo por uma explosão.
var _daze_rest := 0.0
var _burn_left := 0.0
var _burn_damage := 0.0
var _burn_wait := 0.0
var _flames: Node3D
## Tempo seguido na luz da cruz, tempo desde que ela o tocou e espera até a próxima queimadura.
var _basked := 0.0
var _dark := INF
var _light_wait := 0.0
var _ashes := false
var _gone := false
## Caiu porque quem o invocou morreu: não conta como morto por Matteo.
var _orphaned := false
var _detour := 0.0
var _path := PackedVector3Array()
var _path_age := INF
## Altura do corpo, para a mira.
var stature := 1.7


func _ready() -> void:
	super()
	add_to_group("ghouls")
	for shape: CollisionShape3D in find_children("*", "CollisionShape3D", false):
		if shape.shape is CapsuleShape3D:
			stature = shape.shape.height
	_circle_side = 1.0 if randf() < 0.5 else -1.0
	_wait = randf_range(0.6, 1.4)


func _physics_process(delta: float) -> void:
	if _update_freeze(delta):
		return
	state_time += delta
	_flinch_memory -= delta
	if _flinch_memory <= 0.0:
		_flinches = 0
	_stun_wait -= delta
	if _stun_wait <= 0.0:
		_stun = 0.0
	_posture_wait -= delta
	if _posture_wait <= 0.0 and state != State.BROKEN:
		posture = maxf(0.0, posture - posture_regen * delta)
	_daze_rest = maxf(0.0, _daze_rest - delta)
	_update_burn(delta)
	_dark += delta
	if _dark > LIGHT_MEMORY:
		_basked = 0.0

	match state:
		State.CHASE: _process_chase(delta)
		State.ATTACK: _process_attack(delta)
		State.FLINCH: _process_stunned(FLINCH_TIME, delta)
		State.PARRIED: _process_stunned(PARRIED_TIME, delta)
		State.HOP: _process_hop(delta)
		State.BROKEN: _process_broken(delta)
		State.DOWN: _process_down(delta)
		State.RISE: _process_rise(delta)
		State.DYING: _process_dying(delta)
		State.ROAR: _process_roar(delta)
		State.DAZED: _process_stunned(_daze_time, delta)
		State.COWER: _process_cower(delta)
	_animate(delta)


# --- Consultas ---

## Golpes e clipes deste inimigo. Outras criaturas trocam pelos seus.
func _attacks() -> Dictionary:
	return GhoulMoves.ATTACKS


func _clips() -> Dictionary:
	return GhoulMoves.CLIPS


## Em pé e capaz de lutar.
func is_active() -> bool:
	return state not in [State.DOWN, State.DYING]


## Vermelho: armando um golpe que não pode ser aparado. Tiros dão stun em dobro neste momento.
func is_warning() -> bool:
	return state == State.ATTACK and not _attack.parryable and state_time < _attack.hits[0][0]


## Quanto está acima do piso, para quem voa.
func raised() -> float:
	return get("lift") if "lift" in self else 0.0


## Invisível não pode ser travado nem puxa a mira.
func is_seen() -> bool:
	return true


func is_gone() -> bool:
	return state == State.DYING


func can_be_staked() -> bool:
	return not _held and (state == State.BROKEN or (state == State.DOWN and state_time > 0.4))


## O peito, que fica fora do centro quando ele está caído.
func stake_point() -> Vector3:
	if state == State.DOWN:
		return global_position - facing() * 0.5
	return global_position


# --- Estados ---

## Ajoelhado sobre a presa, até despertar.
func feed() -> void:
	model.play(_clips()["broken"], true)


func wake() -> void:
	ai_enabled = true
	if state == State.CHASE:
		model.stop()


func _enter(next: State, clip := "") -> void:
	state = next
	state_time = 0.0
	if clip:
		model.play(_clips()[clip])
	else:
		model.stop()


func _process_chase(delta: float) -> void:
	_wait -= delta
	if not ai_enabled or not is_instance_valid(target) or target.state == Player.State.DEAD:
		_move_body(Vector3.ZERO, 20.0, delta)
		return
	var offset := flat_to(target.global_position)
	var distance := offset.length()
	var toward := offset.normalized()
	turn_to(toward, turn_rate, delta)

	var may_attack := _wait <= 0.0 and _attackers() < max_attackers and not target.state == Player.State.STAKE
	if may_attack and not wall_between(target.global_position):
		var choice := _choose(distance, delta)
		if choice:
			start_attack(choice)
			return

	var wanted := Vector3.ZERO
	if may_attack or distance > circle_distance + 1.5:
		wanted = _around_walls(_way_to_target(toward, delta)) * run_speed
	else:
		# Espera a vez rondando o alvo.
		if randf() < 0.4 * delta:
			_circle_side = -_circle_side
		var side := toward.cross(Vector3.UP) * _circle_side
		wanted = side * circle_speed + toward * clampf(distance - circle_distance, -1.0, 1.0) * circle_speed * 1.3
	_move_body(wanted + _separation(), 22.0, delta)


## O golpe para esta distância. Vazio = continuar se aproximando.
func _choose(distance: float, delta: float) -> String:
	if distance < 2.3:
		return "double" if randf() < 0.4 else "swipe"
	if distance > 4.0 and distance < 6.5 and randf() < 2.5 * delta:
		return "leap"
	return ""


func start_attack(new_attack: String) -> void:
	attack_name = new_attack
	_attack = _attacks()[new_attack]
	_hit_index = -1
	_hit_done = false
	_enter(State.ATTACK, new_attack)
	Sfx.play(self, _attack.sound)


func _process_attack(delta: float) -> void:
	var toward := flat_to(target.global_position)
	for span: Array in _attack.track:
		if state_time >= span[0] and state_time < span[1]:
			turn_to(toward, 9.0, delta)
	var speed := 0.0
	for span: Array in _attack.moves:
		if state_time >= span[0] and state_time < span[1]:
			speed = span[2]
	# Não empurra o alvo nem passa do ponto.
	if attack_name != "leap" and not _attack.get("through", false) and toward.length() < 1.1:
		speed = 0.0
	_move_body(facing() * speed, 120.0, delta)
	# Pisca em vermelho enquanto arma um golpe que não pode ser aparado.
	if is_warning() and fmod(state_time, 0.2) < delta:
		model.flash(DANGER_FLASH, 0.1)

	for i: int in _attack.hits.size():
		var span: Array = _attack.hits[i]
		if state_time < span[0] or state_time >= span[1]:
			continue
		if i != _hit_index:
			_hit_index = i
			_hit_done = false
			_on_swing(i)
		if not _hit_done and reaches(target, _attack.reach, _attack.arc):
			match target.take_hit(self, _attack):
				HitResult.HIT:
					_hit_done = true
					freeze(0.08)
				HitResult.PARRIED:
					_on_parried()
					return
	if state_time >= _attack.total:
		_rest()


## O golpe saiu. Variações acrescentam aqui projéteis e impactos no chão.
func _on_swing(_index: int) -> void:
	Sfx.play(self, "corte_leve", -4.0)


func _rest() -> void:
	_wait = randf_range(attack_pause.x, attack_pause.y)
	_enter(State.CHASE)


func _process_stunned(duration: float, delta: float) -> void:
	_move_body(Vector3.ZERO, 30.0, delta)
	if state_time < duration:
		return
	if state == State.FLINCH and _flinches >= 2:
		# Não aceita apanhar parado: salta para trás e revida logo.
		_flinches = 0
		_enter(State.HOP, "hop")
	else:
		_wait = randf_range(0.05, 0.35)
		_enter(State.CHASE)


func _process_hop(delta: float) -> void:
	_move_body(-facing() * (8.0 if state_time < 0.3 else 0.0), 90.0, delta)
	if state_time >= HOP_TIME:
		_wait = 0.1
		_enter(State.CHASE)


func _process_broken(delta: float) -> void:
	_move_body(Vector3.ZERO, 30.0, delta)
	if state_time >= broken_time and not _held:
		posture = 0.0
		_rest()


func _process_down(delta: float) -> void:
	_move_body(Vector3.ZERO, 14.0, delta)
	if _held:
		return
	# Treme antes de voltar.
	if state_time > down_time - 1.2:
		model.rotation.z = sin(state_time * 50.0) * 0.03
	if state_time >= down_time:
		health = rise_health
		posture = 0.0
		_set_solid(true)
		_enter(State.RISE, "rise")
		Sfx.play(self, "ghoul_grito")


func _process_rise(delta: float) -> void:
	_move_body(Vector3.ZERO, 30.0, delta)
	if state_time >= RISE_TIME:
		_wait = 0.3
		_enter(State.CHASE)


## Só as criaturas que uivam ou gritam antes de lutar usam.
func _process_roar(_delta: float) -> void:
	_enter(State.CHASE)


func _process_dying(delta: float) -> void:
	_move_body(Vector3.ZERO, 30.0, delta)
	if _ashes:
		_process_ashes()
		return
	# O corpo escurece, para não parecer que ainda vai se levantar.
	model.body.flash(0.55 * smoothstep(0.4, 1.3, state_time), CORPSE_TINT)
	if state_time >= 1.0 and not _gone:
		_gone = true
		destroyed.emit()
	if state_time >= SETTLE_TIME:
		model.rest_for_good()
		set_physics_process(false)


## Clareia como brasa e desmancha: sobra só o monte de cinzas.
func _process_ashes() -> void:
	model.body.flash(minf(1.0, state_time * 4.0), Fx.SPARK if state_time < 0.3 else Fx.ASH)
	if state_time >= 0.55 and not _gone:
		_gone = true
		for part: Node3D in model.get_children().filter(func(child: Node) -> bool: return child is Node3D):
			part.hide()
		add_child(Fx.ash_pile(girth))
		for color: Color in [Fx.ASH, Fx.CINDER]:
			Fx.burst(get_parent(), global_position + Vector3.UP, color, 46, 2.6, Vector3.UP, 0.13, 1.1, 80.0)
		destroyed.emit()
	if state_time >= SETTLE_TIME:
		model.rest_for_good()
		set_physics_process(false)


# --- Golpes recebidos ---

## O virote de Matteo o mata na hora, sem precisar da estaca. Os chefes só levam o dano.
func dies_to_bolt() -> bool:
	return true


func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	if not is_active() or _held:
		return HitResult.EVADED
	# Uma explosão empurra a partir dela, e não de quem a jogou.
	var away := -flat_to(attack.get("from", attacker.global_position)).normalized()
	if attack.get("kills", false) and dies_to_bolt():
		_pierced(away, attack)
		return HitResult.HIT
	health -= attack.damage * (broken_damage if state == State.BROKEN else 1.0)
	_posture_wait = 2.5
	freeze(attack.stop)
	model.flash(PALE_FLASH)
	Sfx.play(self, "acerto_pesado" if attack.heavy else "acerto")
	Fx.burst(get_parent(), global_position + Vector3.UP * 1.1, Fx.BLOOD,
		26 if attack.heavy else 14, 6.0 if attack.heavy else 4.0, away + Vector3.UP * 0.7)
	if health <= 0.0:
		health = 0.0
		push(away * attack.push)
		_fall()
		return HitResult.HIT
	if state == State.BROKEN:
		return HitResult.HIT
	var caught: bool = attack.get("shot", false) and is_warning()
	var stun: float = attack.posture * (WARNING_STUN if caught else 1.0)
	if caught:
		_show_caught(away)
	# O fogo grego enche parte da barra, seja qual for o tamanho dela.
	stun = maxf(stun, max_posture * _fill_share(attack))
	posture += stun
	_stun += stun
	_stun_wait = STUN_MEMORY
	if posture >= max_posture:
		_break()
		return HitResult.HIT
	if attack.has("stun") and _daze(attack.stun):
		push(away * attack.push)
		return HitResult.HIT
	if state == State.DAZED or _stun < stun_limit:
		return HitResult.HIT
	# No meio do próprio ataque, só o golpe pesado ou o tiro no aviso interrompe; o leve deixa o stun para o próximo.
	var committed: bool = state == State.ATTACK and state_time > _attack.hits[0][0] - 0.25
	if attack.heavy or caught or not (committed or state in [State.HOP, State.RISE, State.PARRIED]):
		push(away * attack.push)
		_stun = 0.0
		_flinches += 1
		_flinch_memory = 6.0
		_enter(State.FLINCH, "flinch")
		Sfx.play(self, hurt_sound)
	return HitResult.HIT


func _fill_share(attack: Dictionary) -> float:
	return attack.get("fills", 0.0)


## Atordoa por `time`, interrompendo o que ele fazia. Devolve false se ele resistir.
func _daze(time: float) -> bool:
	_stun = 0.0
	_daze_time = time
	_enter(State.DAZED, "parried")
	Sfx.play(self, hurt_sound)
	return true


## Morto por um virote, que fica cravado no peito.
func _pierced(away: Vector3, attack: Dictionary) -> void:
	health = 0.0
	push(away * attack.push)
	freeze(attack.stop)
	model.flash(PALE_FLASH)
	Sfx.play(self, "estaca")
	Fx.burst(get_parent(), global_position + Vector3.UP * 1.1, Fx.BLOOD, 30, 6.0, away + Vector3.UP * 0.7)
	_fall()
	model.add_stake()
	_die()


## Retorno do tiro que pegou o inimigo no aviso vermelho.
func _show_caught(away: Vector3) -> void:
	model.flash(PALE_FLASH, 0.18)
	freeze(0.14)
	Sfx.play(self, "aparar", -2.0)
	Fx.burst(get_parent(), global_position + Vector3.UP * 1.3, Fx.SPARK, 36, 8.0, away + Vector3.UP, 0.12, 0.5, 90.0)


func _on_parried() -> void:
	freeze(0.12)
	push(-facing() * 3.5)
	posture += parry_posture
	_posture_wait = 3.0
	if posture >= max_posture:
		_break()
	else:
		_enter(State.PARRIED, "parried")


func _break() -> void:
	_stun = 0.0
	posture = max_posture
	_enter(State.BROKEN, "broken")
	Sfx.play(self, "postura")
	Fx.burst(get_parent(), global_position + Vector3.UP * 1.3, Fx.SPARK, 20, 5.0)


func _fall() -> void:
	_stun = 0.0
	extinguish()
	_set_solid(false)
	Sfx.play(self, "queda")
	_enter(State.DOWN, "down")


## Fica imóvel enquanto Matteo prepara a estaca.
func hold_for_stake() -> void:
	_held = true


func stake() -> void:
	health = 0.0
	_set_solid(false)
	Sfx.play(self, "estaca")
	Fx.burst(get_parent(), stake_point() + Vector3.UP * 0.5, Fx.BLOOD, 26, 5.0)
	model.rotation.z = 0.0
	model.play(GhoulMoves.CLIPS["staked" if state == State.DOWN else "staked_kneeling"], true)
	model.add_stake()
	_die()


func _die() -> void:
	extinguish()
	state = State.DYING
	state_time = 0.0
	remove_from_group("ghouls")
	if is_instance_valid(target):
		target.gain_samples(samples)
	if not _orphaned:
		Tally.add_kill(self)
	Sfx.play(self, "cinzas", -6.0)
	Fx.burst(get_parent(), stake_point() + Vector3.UP * 0.5, Fx.ASH, 10, 1.4, Vector3.UP, 0.07, 1.0)


## Cai de vez, sem estaca e sem render amostra: quem o invocou morreu.
func perish() -> void:
	if is_gone():
		return
	samples = 0
	_orphaned = true
	health = 0.0
	if state != State.DOWN:
		_fall()
	_die()


# --- Luz da cruz ---

## Os chefes só se ferem.
func turns_to_ash() -> bool:
	return true


## De costas para o caminho e com os braços no rosto, recua enquanto a luz o tocar. Não ataca.
func _cower() -> void:
	_enter(State.COWER)
	model.play(_clips().get("cower", GhoulMoves.COWER))
	if _basked <= 0.0:
		Sfx.play(self, hurt_sound, -3.0)


func _process_cower(delta: float) -> void:
	if _dark > LIGHT_MEMORY:
		_wait = randf_range(0.3, 0.6)
		_enter(State.CHASE)
		return
	var away := -flat_to(target.global_position).normalized()
	turn_to(-away, turn_rate, delta)
	_move_body(away * COWER_SPEED if _ground_ahead(away) else Vector3.ZERO, 22.0, delta)


## De costas, não cai em buracos nem na água.
func _ground_ahead(direction: Vector3) -> bool:
	var from := global_position + direction * 0.8 + Vector3.UP
	return not get_world_3d().direct_space_state.intersect_ray(
		PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 2.0, WALLS)).is_empty()


## Um quadro dentro da luz da cruz: fere, faz recuar e, com tempo bastante, desfaz em cinzas.
## Vale também para quem está caído ou ajoelhado.
func bask(damage_per_second: float, delta: float) -> void:
	if state == State.DYING or not _can_burn():
		return
	# A luz corta até o golpe já começado. Quem está caído, atordoado ou mudando de fase só se fere.
	if ai_enabled and state in [State.CHASE, State.ATTACK, State.HOP]:
		_cower()
	_basked += delta
	_dark = 0.0
	_light_wait -= delta
	if _light_wait <= 0.0:
		_light_wait += LIGHT_TICK
		model.flash(Fx.SPARK, 0.05)
		var burnt := minf(_basked / Relics.CROSS.ash, 1.0)
		Fx.burst(get_parent(), stake_point() + Vector3.UP * 0.9, Fx.FLAME if burnt < 0.5 else Fx.SPARK,
			roundi(4 + burnt * 12), 2.0, Vector3.UP, 0.12, 0.5)
		if turns_to_ash():
			health = maxf(0.0, health - damage_per_second * LIGHT_TICK)
		elif is_active():
			_scorch(damage_per_second * LIGHT_TICK)
	if turns_to_ash() and (_basked >= Relics.CROSS.ash or (health <= 0.0 and is_active())):
		_burn_to_ashes()


func _burn_to_ashes() -> void:
	health = 0.0
	_ashes = true
	_set_solid(false)
	Sfx.play(self, "fogueira_acende", 2.0)
	if state != State.DOWN:
		model.play(_clips()["broken"])
	_die()


# --- Fogo ---

## Queima por `time` segundos. Pegar fogo de novo só renova o tempo.
func ignite(damage_per_second: float, time: float) -> void:
	if not is_active() or burn_taken <= 0.0:
		return
	_burn_damage = damage_per_second * burn_taken
	_burn_left = time
	if _flames == null:
		_burn_wait = BURN_TICK
		_flames = Fx.flames(0.3, 22)
		_flames.position.y = 0.5
		var glow := OmniLight3D.new()
		glow.light_color = Fx.FLAME
		glow.light_energy = 1.6
		glow.omni_range = 3.0
		glow.position.y = 0.7
		_flames.add_child(glow)
		add_child(_flames)


func is_burning() -> bool:
	return _burn_left > 0.0


func extinguish() -> void:
	_burn_left = 0.0
	if _flames:
		_flames.queue_free()
		_flames = null


## Enquanto isto for falso, o fogo espera sem ferir.
func _can_burn() -> bool:
	return not _held


func _update_burn(delta: float) -> void:
	if not is_burning():
		return
	_flames.visible = _can_burn()
	if not _can_burn():
		return
	_burn_left -= delta
	_burn_wait -= delta
	if _burn_wait <= 0.0:
		_burn_wait += BURN_TICK
		_scorch(_burn_damage * BURN_TICK)
	if _burn_left <= 0.0:
		extinguish()


func _scorch(damage: float) -> void:
	health = maxf(0.0, health - damage)
	model.flash(Fx.FLAME, 0.08)
	if health <= 0.0:
		_fall()


func _set_solid(solid: bool) -> void:
	collision_layer = 4 if solid else 0
	collision_mask = 7 if solid else 1


# --- Movimento em grupo ---

func _attackers() -> int:
	var count := 0
	for other: Ghoul in get_tree().get_nodes_in_group("ghouls"):
		if other != self and other.state == State.ATTACK:
			count += 1
	return count


func _separation() -> Vector3:
	var result := Vector3.ZERO
	for other: Ghoul in get_tree().get_nodes_in_group("ghouls"):
		var offset := flat_to(other.global_position)
		if other != self and offset.length() < 2.2:
			result -= offset.normalized() * (2.2 - offset.length())
	return result


## Com parede no meio, segue o caminho pelas ruas (ver Stage._bake_paths); à vista, vai direto.
func _way_to_target(toward: Vector3, delta: float) -> Vector3:
	_path_age += delta
	if not wall_between(target.global_position):
		_path.clear()
		_path_age = INF
		return toward
	if _path_age > 0.4:
		_path_age = 0.0
		var map := get_world_3d().navigation_map
		if NavigationServer3D.map_get_iteration_id(map) > 0:
			_path = NavigationServer3D.map_get_path(map, global_position, target.global_position, true)
	while not _path.is_empty() and flat_to(_path[0]).length() < 0.5:
		_path.remove_at(0)
	return toward if _path.is_empty() else flat_to(_path[0]).normalized()


## Desvia de colunas e postes: testa a frente e, se houver parede, abre o ângulo.
func _around_walls(direction: Vector3) -> Vector3:
	var space := get_world_3d().direct_space_state
	var from := global_position + Vector3.UP * 0.6
	for angle: float in [0.0, 30.0, 60.0, 90.0, 120.0]:
		for side: float in [signf(_detour) if _detour else 1.0, -signf(_detour) if _detour else -1.0]:
			var tried := direction.rotated(Vector3.UP, deg_to_rad(angle * side))
			var across := tried.cross(Vector3.UP) * 0.4
			var clear := true
			for edge: Vector3 in [-across, across]:
				var query := PhysicsRayQueryParameters3D.create(from + edge, from + edge + tried * 1.8, WALLS)
				clear = clear and space.intersect_ray(query).is_empty()
			if clear:
				# Mantém o lado escolhido até a frente ficar livre.
				_detour = angle * side
				return tried
	return direction
