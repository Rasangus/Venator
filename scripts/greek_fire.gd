class_name GreekFire
extends Node3D
## Fogo grego no ar: voa em arco até o ponto mirado e explode no primeiro cenário que tocar.

const MODEL := preload("res://scenes/weapons/fogo_grego.tscn")
const GRAVITY := 22.0
const SPEED := 13.0
## Sem chão embaixo, some depois deste tempo.
const LIFE := 3.0

var thrower: Player
var target := Vector3.ZERO

var _velocity := Vector3.ZERO
var _age := 0.0
var _model: Node3D


func _ready() -> void:
	_model = MODEL.instantiate()
	add_child(_model)
	var glow := OmniLight3D.new()
	glow.light_color = Fx.FLAME
	glow.light_energy = 2.0
	glow.omni_range = 3.5
	add_child(glow)
	var gap := target - global_position
	var time := maxf(Vector2(gap.x, gap.z).length() / SPEED, 0.28)
	_velocity = gap / time + Vector3.UP * GRAVITY * time * 0.5
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	_age += delta
	_velocity.y -= GRAVITY * delta
	var step := _velocity * delta
	var query := PhysicsRayQueryParameters3D.create(global_position, global_position + step, Fighter.WALLS)
	var found := get_world_3d().direct_space_state.intersect_ray(query)
	if found:
		# Um pouco para fora da parede, para ela não tampar a explosão.
		explode(found.position + found.normal * 0.25)
		return
	global_position += step
	_model.rotation.x -= 11.0 * delta
	if _age > LIFE:
		queue_free()


func explode(at: Vector3) -> void:
	set_physics_process(false)
	global_position = at
	var hit := Relics.FIRE.duplicate()
	hit.from = at
	for ghoul: Ghoul in get_tree().get_nodes_in_group("ghouls"):
		var gap := ghoul.touch_point(at) - at
		if Vector2(gap.x, gap.z).length() - ghoul.girth > hit.radius or absf(gap.y) > 2.0 or _blocked(at, ghoul):
			continue
		if ghoul.take_hit(thrower, hit) == Fighter.HitResult.HIT:
			ghoul.ignite(hit.burn[0], hit.burn[1])
	Sfx.play(self, "fogo_grego", 2.0)
	Fx.blast(get_parent(), at, hit.radius)
	thrower.camera_rig.shake(hit.shake)
	queue_free()


func _blocked(at: Vector3, ghoul: Ghoul) -> bool:
	var query := PhysicsRayQueryParameters3D.create(
		at + Vector3.UP * 0.7, ghoul.touch_point(at) + Vector3.UP, Fighter.WALLS)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()
