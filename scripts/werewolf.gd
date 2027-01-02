class_name Werewolf
extends Boss
## Lobisomem, o primeiro chefe. Uiva ao despertar, alterna garras de perto com saltos e investidas
## de longe e, com metade da vida, uiva de novo e passa a emendar golpes.
## Postura quebrada abre espaço para a estaca, que aqui fere muito, mas não mata sozinha.

## Postura que ele perde ao bater numa parede durante a investida.
@export var crash_posture := 70.0

const STEFAN := preload("res://scenes/characters/stefan_cena.tscn")
const ROAR_TIME := 2.4
## Momento do uivo em que a cabeça já está erguida.
const ROAR_SHAKE := 0.85
const CLOSE := 3.1

## Stefan em forma humana: antes da primeira luta e depois de vencido.
var human: PoseAnimator
var _roared := false
var _slammed := false


func _attacks() -> Dictionary:
	return LobisomemMoves.ATTACKS


func _clips() -> Dictionary:
	return LobisomemMoves.CLIPS


func wake() -> void:
	super()
	show_beast()
	_roar()


func _physics_process(delta: float) -> void:
	super(delta)
	if human and human.visible and human.is_physics_processing():
		# À espera, "stand" termina como começa.
		if human._time >= 3.0:
			human.play(StefanMoves.CLIPS["stand"])
		human.advance(delta, Vector3.ZERO)


# --- Forma humana ---

## `clip` é de StefanMoves.CLIPS, ou no formato deles; `turned`, em radianos, a partir de para onde o lobisomem olha.
func show_human(clip: Array, turned := 0.0) -> void:
	if human == null:
		human = STEFAN.instantiate()
		add_child(human)
	model.hide()
	human.show()
	human.rotation.y = model.rotation.y + turned
	human.play(clip)


func show_beast() -> void:
	model.show()
	if human:
		human.hide()
		human.process_mode = PROCESS_MODE_INHERIT


## Fica no chão como homem, já no fim da queda.
func rest_human() -> void:
	show_human(StefanMoves.CLIPS["die"])
	for i in 2:
		human.advance(5.0, Vector3.ZERO)
	human.rest_for_good()
	human.process_mode = PROCESS_MODE_INHERIT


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
	super()
	Sfx.play(self, wake_sound)
	_roar()
	raging.emit()


## Vazio = continuar se aproximando.
func _choose(distance: float, delta: float) -> String:
	if _leap_next:
		_leap_next = false
		if distance > 2.2:
			return _pick({"pounce": 1.0, "charge": 1.0})
	if distance < CLOSE:
		# Quem fica colado nas costas dele leva o impacto em volta.
		return _pick({"claws": 4.0, "swipe": 3.0, "slam": 6.0 if _target_behind() else (2.5 if enraged else 1.2)})
	if distance > 4.5 and distance < 12.0 and randf() < (3.0 if enraged else 1.8) * delta:
		return _pick({"pounce": 3.0 if distance < 9.0 else 0.5, "charge": 2.0 if distance > 6.0 else 0.0})
	return ""


func start_attack(new_attack: String) -> void:
	_slammed = false
	super(new_attack)
	_pass_through(new_attack in ["pounce", "charge"])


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
