class_name GroundWave
extends Node3D
## Onda que corre pelo chão a partir do impacto. Esquivar na hora em que ela chega a atravessa.

const HIT := {"damage": 20.0, "push": 8.0, "parryable": false}
const SPEED := 10.5
const WIDTH := 0.5
const PIECES := 28

var caster: Ghoul
var target: Player
var radius := 4.0
var reach := 15.0

var _spent := false
var _stones: Array[MeshInstance3D] = []


func _ready() -> void:
	for i in PIECES:
		var stone := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.8, 0.5, 0.35) * randf_range(0.7, 1.2)
		mesh.material = Fx.flat(Fx.FLAME if i % 3 == 0 else Fx.DUST)
		stone.mesh = mesh
		stone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stone.rotation.y = TAU * i / PIECES
		add_child(stone)
		_stones.append(stone)
	_place()
	reset_physics_interpolation()


func _place() -> void:
	var space := get_world_3d().direct_space_state
	for stone in _stones:
		var away := Vector3.FORWARD.rotated(Vector3.UP, stone.rotation.y)
		stone.position = away * radius + Vector3.UP * (0.12 + 0.14 * sin(radius * 5.0 + stone.rotation.y * 9.0))
		# Some fora da ponte e sobre buracos.
		var at := global_position + away * radius + Vector3.UP
		stone.visible = not space.intersect_ray(PhysicsRayQueryParameters3D.create(at, at + Vector3.DOWN * 1.6, Fighter.WALLS)).is_empty()


func _physics_process(delta: float) -> void:
	radius += SPEED * delta
	if radius > reach or not is_instance_valid(caster) or caster.is_gone():
		queue_free()
		return
	_place()
	var gap := target.global_position - global_position
	var distance := Vector2(gap.x, gap.z).length()
	if not _spent and absf(gap.y) < 1.5 and absf(distance - radius) < WIDTH:
		_spent = true
		target.take_hit(caster, HIT)
