class_name HunterBolt
extends CrossbowBolt
## Virote de Van Der Linden. Aparado, volta para ele. Na segunda fase vem em chamas.

const GROUP := &"virotes_linden"
## O que ele leva do próprio virote.
const COUNTER := {"damage": 40.0, "posture": 30.0, "push": 0.0, "stop": 0.08, "heavy": false, "shot": true}
const RETURN_SPEED := 26.0

var burning := false

var _returned := false


func _build() -> void:
	super()
	add_to_group(GROUP)
	if burning:
		var fire := Fx.flames(0.1, 12)
		fire.position.z = -0.3
		add_child(fire)
		var glow := OmniLight3D.new()
		glow.light_color = Fx.FLAME
		glow.light_energy = 1.8
		glow.omni_range = 3.0
		add_child(glow)


func _physics_process(delta: float) -> void:
	_age += delta
	if not is_instance_valid(caster) or caster.is_gone() or _age > LIFE:
		_splash()
		return
	if _returned:
		_fly_back(delta)
		return
	var step := velocity * delta
	var wall := PhysicsRayQueryParameters3D.create(global_position, global_position + step, Fighter.WALLS)
	if not get_world_3d().direct_space_state.intersect_ray(wall).is_empty():
		_splash()
		return
	# O mais rápido anda meio metro por quadro: mede pelo trecho percorrido.
	var flat := Vector3(1, 0, 1)
	var near := Geometry3D.get_closest_point_to_segment(target.global_position * flat, global_position * flat, (global_position + step) * flat)
	global_position += step
	if _spent or near.distance_to(target.global_position * flat) > REACH:
		return
	_spent = true
	match target.take_hit(caster, hit):
		Fighter.HitResult.HIT:
			_splash()
		Fighter.HitResult.PARRIED:
			_returned = true
			_age = 0.0
			Sfx.play(self, "arremesso", 2.0)


func _fly_back(delta: float) -> void:
	var chest := caster.global_position + Vector3.UP * 1.3
	if global_position.distance_to(chest) < 0.6:
		caster.take_hit(target, COUNTER)
		_splash()
		return
	look_at(chest)
	global_position = global_position.move_toward(chest, RETURN_SPEED * delta)
