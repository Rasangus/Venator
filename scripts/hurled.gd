class_name Hurled
extends Node3D
## Um objeto do cenário nas mãos de Jonathan: sai do chão, paira ao lado dele, voa e se quebra.
## Aparado na hora certa, volta e derruba quem o jogou.

enum Phase { LIFTED, FLYING, RETURNED }

const ONE := {"damage": 30.0, "push": 8.0, "parryable": true}
const MANY := {"damage": 20.0, "push": 5.0, "parryable": true}
## O que Jonathan leva do próprio arremesso.
const COUNTER := {"damage": 90.0, "posture": 60.0, "push": 0.0, "stop": 0.12, "heavy": true, "shot": true}
const GROUP := &"arremessos"
## Os que estão no ar ou na mão dele agora.
const LOOSE := &"arremessados"
const SPEED := 16.0
const RETURN_SPEED := 26.0
const REACH := 0.95
const LIFE := 2.5
const CHUNK := preload("res://scenes/props/pedra_solta.tscn")

var caster: Warlock
var target: Player
var hit := ONE
## Onde paira, a partir do corpo dele: direita, acima da cabeça e para trás.
var slot := Vector3.ZERO
var prop: Node3D

var _phase := Phase.LIFTED
var _age := 0.0
var _velocity := Vector3.ZERO
var _spin := Vector3.ZERO
var _spent := false
var _own := false


## O objeto livre mais perto de `near`, ou null.
static func pick(tree: SceneTree, near: Vector3, reach: float) -> Node3D:
	var best: Node3D = null
	for thing: Node3D in tree.get_nodes_in_group(GROUP):
		var away := thing.global_position.distance_to(near)
		if not thing.has_meta("gasto") and away < reach:
			best = thing
			reach = away
	return best


## De volta ao lugar, para a próxima tentativa.
static func restore(thing: Node3D) -> void:
	if not thing.has_meta("gasto"):
		return
	thing.remove_meta("gasto")
	thing.transform = thing.get_meta("lugar")
	thing.reset_physics_interpolation()
	thing.show()
	_solid(thing, true)


static func _solid(thing: Node3D, on: bool) -> void:
	for shape: CollisionShape3D in thing.find_children("*", "CollisionShape3D", true, false):
		shape.set_deferred("disabled", not on)


func _ready() -> void:
	add_to_group(LOOSE)
	if prop == null:
		_own = true
		prop = CHUNK.instantiate()
		var side := Vector3.FORWARD.rotated(Vector3.UP, randf() * TAU) * 1.6
		prop.position = get_parent().to_local(caster.global_position + side + Vector3.DOWN * 0.6)
		get_parent().add_child(prop)
	else:
		prop.set_meta("lugar", prop.transform)
		prop.set_meta("gasto", true)
	_solid(prop, false)
	_spin = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).normalized()
	Fx.burst(get_parent(), prop.global_position, Boss.DUST, 14, 3.0, Vector3.UP, 0.1, 0.7, 80.0)


func _physics_process(delta: float) -> void:
	_age += delta
	if not is_instance_valid(caster) or caster.is_gone():
		shatter()
		return
	match _phase:
		Phase.LIFTED:
			var turned := slot.rotated(Vector3.UP, caster.model.rotation.y)
			var to := caster.global_position + turned + Vector3.UP * (caster.lift + sin(_age * 6.0) * 0.08)
			prop.global_position = prop.global_position.lerp(to, 1.0 - exp(-5.0 * delta))
			prop.rotate(_spin, 1.4 * delta)
		Phase.FLYING:
			_fly(delta)
		Phase.RETURNED:
			var chest := caster.global_position + Vector3.UP * (1.1 + caster.lift)
			prop.global_position = prop.global_position.move_toward(chest, RETURN_SPEED * delta)
			prop.rotate(_spin, 14.0 * delta)
			if prop.global_position.distance_to(chest) < 0.5:
				caster.struck_back(target, COUNTER)
				shatter()


func launch() -> void:
	_phase = Phase.FLYING
	_age = 0.0
	var lead := Vector3(target.velocity.x, 0, target.velocity.z) * 0.2
	_velocity = (target.global_position + lead + Vector3.UP * 0.8 - prop.global_position).normalized() * SPEED
	Sfx.play(prop, "arremesso", 3.0)


func _fly(delta: float) -> void:
	var step := _velocity * delta
	var wall := PhysicsRayQueryParameters3D.create(prop.global_position, prop.global_position + step, Fighter.WALLS)
	if _age > LIFE or not get_world_3d().direct_space_state.intersect_ray(wall).is_empty():
		shatter()
		return
	prop.global_position += step
	prop.rotate(_spin, 9.0 * delta)
	var gap := target.global_position + Vector3.UP * 0.9 - prop.global_position
	if _spent or Vector2(gap.x, gap.z).length() > REACH or absf(gap.y) > 1.3:
		return
	_spent = true
	match target.take_hit(caster, hit):
		Fighter.HitResult.HIT:
			shatter()
		Fighter.HitResult.PARRIED:
			_phase = Phase.RETURNED
			_age = 0.0
			Sfx.play(prop, "arremesso", 4.0)


## A luta recomeçou: some sem quebrar nada.
func cancel() -> void:
	set_physics_process(false)
	if _own:
		prop.queue_free()
	queue_free()


func shatter() -> void:
	set_physics_process(false)
	Sfx.play(prop, "pedra_quebra")
	Fx.burst(get_parent(), prop.global_position, Color("788a9c"), 18, 5.0, Vector3.UP, 0.16, 0.7, 90.0)
	Fx.burst(get_parent(), prop.global_position, Color("70503a"), 12, 4.0, Vector3.UP, 0.14, 0.7, 90.0)
	if _own:
		prop.queue_free()
	else:
		prop.hide()
	queue_free()
