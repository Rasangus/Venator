class_name GargoyleGhoul
extends GhoulVariation
## Gárgula: sem braços, com asas e quase sem vida. No alto, a arma branca não a alcança: cospe sangue de longe
## e, a cada poucas cusparadas, mergulha e fica um instante no chão. Um tiro a derruba na hora.
## O voo é só do modelo; o corpo segue pelo chão, então ela não passa de paredes nem sai do mapa.

@export_group("Voo")
@export var height := 1.7
## Acima disto a arma branca passa por baixo.
@export var out_of_reach := 0.9
## Cusparadas entre dois mergulhos.
@export var spits_per_dive := 2
## Tempo no chão depois de derrubada por um tiro.
@export var grounded_time := 1.6

const SPIT_SPEED := 9.5
const SPIT := {"damage": 13.0, "push": 3.0, "parryable": false}
const MOUTH := Vector3(0, 1.6, -0.5)

var lift := 0.0
var _spits := 0
var _grounded := 0.0


func _attacks() -> Dictionary:
	return GargulaMoves.ATTACKS


func _clips() -> Dictionary:
	return GargulaMoves.CLIPS


func is_airborne() -> bool:
	return lift > out_of_reach


func _physics_process(delta: float) -> void:
	_grounded -= delta
	lift = move_toward(lift, _wanted_lift(), delta * (3.0 if state == State.CHASE else 6.5))
	model.lift = lift
	super(delta)


func _wanted_lift() -> float:
	if not ai_enabled or _grounded > 0.0:
		return 0.0
	match state:
		State.CHASE: return height
		State.HOP: return height * 0.5
		State.ATTACK:
			if attack_name == "spit":
				return height
			return lerpf(height, 0.0, smoothstep(0.45, 0.8, state_time))
	return 0.0


func _choose(distance: float, delta: float) -> String:
	if lift < height * 0.9:
		return ""
	if _spits >= spits_per_dive or distance < 2.6:
		return "dive" if distance < 7.0 else ""
	return "spit" if distance < 11.0 and randf() < 4.0 * delta else ""


func start_attack(new_attack: String) -> void:
	super(new_attack)
	_spits = _spits + 1 if new_attack == "spit" else 0


func _on_swing(index: int) -> void:
	if attack_name != "spit":
		super(index)
		return
	Sfx.play(self, "vampiro_sangue", -4.0)
	var bolt := BloodBolt.new()
	bolt.caster = self
	bolt.target = target
	bolt.hit = SPIT
	var from := global_position + Vector3.UP * lift + MOUTH.rotated(Vector3.UP, model.rotation.y)
	bolt.velocity = (target.global_position + Vector3.UP * 0.9 - from).normalized() * SPIT_SPEED
	bolt.position = get_parent().global_transform.affine_inverse() * from
	get_parent().add_child(bolt)


func take_hit(attacker: Fighter, attack: Dictionary) -> HitResult:
	if is_airborne():
		if not attack.get("shot", false):
			return HitResult.EVADED
		_grounded = grounded_time
		_stun = stun_limit
	return super(attacker, attack)
