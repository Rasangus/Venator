class_name BloodBolt
extends Node3D
## Projétil de sangue do vampiro e da gárgula. Voa reto, não se apara e some na parede. Esquivar na hora o atravessa.

const HIT := {"damage": 18.0, "push": 4.0, "parryable": false}
const REACH := 0.7
const LIFE := 2.6

var caster: Ghoul
var target: Player
var velocity := Vector3.ZERO
var hit := HIT

var _age := 0.0
## Já passou por Matteo: acertou ou foi evitado.
var _spent := false


func _ready() -> void:
	_build()
	reset_physics_interpolation()


func _build() -> void:
	for part: Array in [[0.3, Fx.BLOOD, 0.0], [0.17, Fx.SPARK, 0.0], [0.2, Fx.BLOOD, 0.3], [0.12, Fx.BLOOD, 0.52]]:
		var drop := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3.ONE * part[0]
		mesh.material = Fx.flat(part[1])
		drop.mesh = mesh
		drop.position = -velocity.normalized() * part[2] + (Vector3.UP * 0.1 if part[1] == Fx.SPARK else Vector3.ZERO)
		drop.rotation = Vector3(0.6, 0.8, 0.0)
		drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(drop)
	var glow := OmniLight3D.new()
	glow.light_color = Fx.BLOOD
	glow.light_energy = 2.0
	glow.omni_range = 3.0
	add_child(glow)


func _physics_process(delta: float) -> void:
	_age += delta
	var step := velocity * delta
	var wall := PhysicsRayQueryParameters3D.create(global_position, global_position + step, Fighter.WALLS)
	if _age > LIFE or not is_instance_valid(caster) or caster.is_gone() \
			or not get_world_3d().direct_space_state.intersect_ray(wall).is_empty():
		_splash()
		return
	global_position += step
	var gap := target.global_position - global_position
	if not _spent and Vector2(gap.x, gap.z).length() < REACH:
		_spent = true
		if target.take_hit(caster, hit) == Fighter.HitResult.HIT:
			_splash()


func _splash() -> void:
	Fx.burst(get_parent(), global_position, Fx.BLOOD, 10, 3.0)
	queue_free()
