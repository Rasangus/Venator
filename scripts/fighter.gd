class_name Fighter
extends CharacterBody3D
## O que Matteo e os inimigos têm em comum: vida, congelamento no impacto, empurrão e alcance.

enum HitResult { EVADED, PARRIED, HIT }

const WALLS := 1
const HIT_FLASH := Color("d8dcd2")

@export var max_health := 100.0

var health := 0.0
## Raio do corpo além do comum. Golpes, tiros e explosões o descontam da distância.
var girth := 0.0
## Multiplica o dano que causa a Matteo.
var might := 1.0
var state_time := 0.0
var _freeze := 0.0
var _knockback := Vector3.ZERO

@onready var model: PoseAnimator = $Model


func _ready() -> void:
	health = max_health
	add_to_group(&"pixel_snapped")


## Desenha o personagem encaixado na grade de pixels da câmera. Só muda o desenho, não a física.
func snap_to_pixels(axes: Basis, pixel: float) -> void:
	var exact := CameraRig.to_pixels(get_global_transform_interpolated().origin, axes, pixel)
	var missing := (exact.round() - exact) * pixel
	var shift := axes.x * missing.x + axes.y * missing.y
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		part.set_instance_shader_parameter(&"pixel_shift", shift)


## Recebe um golpe. `attack` é a entrada da tabela de golpes de quem atacou.
func take_hit(_attacker: Fighter, _attack: Dictionary) -> HitResult:
	return HitResult.EVADED


func facing() -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, model.rotation.y)


func flat_to(other: Vector3) -> Vector3:
	var offset := other - global_position
	return Vector3(offset.x, 0, offset.z)


func turn_to(direction: Vector3, speed: float, delta: float) -> void:
	if direction.length_squared() > 0.0001:
		var yaw := atan2(-direction.x, -direction.z)
		model.rotation.y = lerp_angle(model.rotation.y, yaw, 1.0 - exp(-speed * delta))


func face(direction: Vector3) -> void:
	turn_to(direction, 1000.0, 1.0)


## Onde golpes e tiros vindos de `_from` o encontram. Chefes gigantes devolvem a parte do corpo ao alcance.
func touch_point(_from: Vector3) -> Vector3:
	return global_position


func reaches(target: Fighter, reach: float, arc: float) -> bool:
	var point := target.touch_point(global_position)
	var offset := flat_to(point)
	if offset.length() - target.girth > reach or absf(point.y - global_position.y) > 1.5:
		return false
	if offset.length() > 0.5 and rad_to_deg(facing().angle_to(offset)) > arc * 0.5:
		return false
	return not wall_between(point)


func wall_between(point: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(
		global_position + Vector3.UP, point + Vector3.UP, WALLS)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()


## Congela o personagem por um instante: é o que dá peso ao golpe.
func freeze(time: float) -> void:
	_freeze = maxf(_freeze, time)


func push(impulse: Vector3) -> void:
	_knockback = impulse


## Devolve true enquanto o personagem está congelado.
func _update_freeze(delta: float) -> bool:
	model.clear_flash(delta)
	if _freeze > 0.0:
		_freeze -= delta
		return true
	return false


func _move_body(wanted: Vector3, acceleration: float, delta: float) -> void:
	var own := Vector3(velocity.x, 0, velocity.z) - _knockback
	own = own.move_toward(wanted, acceleration * delta)
	_knockback = _knockback.move_toward(Vector3.ZERO, 30.0 * delta)
	velocity.x = own.x + _knockback.x
	velocity.z = own.z + _knockback.z
	if not is_on_floor():
		velocity += get_gravity() * delta
	move_and_slide()


func _animate(delta: float) -> void:
	model.advance(delta, get_real_velocity().rotated(Vector3.UP, -model.rotation.y))
