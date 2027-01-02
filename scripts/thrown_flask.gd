class_name ThrownFlask
extends Node3D
## Fogo grego ou água benta no ar: voa em arco até o ponto mirado e se quebra no primeiro cenário que tocar.

const KINDS := {
	"fogo_grego": {"hit": Relics.FIRE, "model": preload("res://scenes/weapons/fogo_grego.tscn"), "color": Fx.FLAME},
	"agua_benta": {"hit": Relics.WATER, "model": preload("res://scenes/weapons/agua_benta.tscn"), "color": Fx.HOLY},
}
const GRAVITY := 22.0
const SPEED := 13.0
## Sem chão embaixo, some depois deste tempo.
const LIFE := 3.0

var id := "fogo_grego"
var thrower: Player
var target := Vector3.ZERO
## Círculo no chão que mostra a área; some quando o frasco se quebra.
var marker: Node3D

var _velocity := Vector3.ZERO
var _age := 0.0
var _model: Node3D


func _ready() -> void:
	_model = KINDS[id].model.instantiate()
	add_child(_model)
	var glow := OmniLight3D.new()
	glow.light_color = KINDS[id].color
	glow.light_energy = 2.0
	glow.omni_range = 3.5
	add_child(glow)
	var gap := target - global_position
	var time := maxf(Vector2(gap.x, gap.z).length() / SPEED, 0.28)
	_velocity = gap / time + Vector3.UP * GRAVITY * time * 0.5
	reset_physics_interpolation()


func _exit_tree() -> void:
	if is_instance_valid(marker):
		marker.queue_free()


func _physics_process(delta: float) -> void:
	_age += delta
	_velocity.y -= GRAVITY * delta
	var step := _velocity * delta
	var query := PhysicsRayQueryParameters3D.create(global_position, global_position + step, Fighter.WALLS)
	var found := get_world_3d().direct_space_state.intersect_ray(query)
	if found:
		# Um pouco para fora da parede, para ela não tampar a explosão.
		shatter(found.position + found.normal * 0.25)
		return
	global_position += step
	_model.rotation.x -= 11.0 * delta
	if _age > LIFE:
		queue_free()


func shatter(at: Vector3) -> void:
	set_physics_process(false)
	global_position = at
	var hit: Dictionary = KINDS[id].hit.duplicate()
	hit.from = at
	for ghoul: Ghoul in get_tree().get_nodes_in_group("ghouls"):
		var gap := ghoul.touch_point(at) - at
		if Vector2(gap.x, gap.z).length() - ghoul.girth > hit.radius or absf(gap.y) > 2.0 or _blocked(at, ghoul.touch_point(at)):
			continue
		if ghoul.take_hit(thrower, hit) == Fighter.HitResult.HIT and hit.has("burn"):
			ghoul.ignite(hit.burn[0], hit.burn[1])
	Sfx.play(self, id, 2.0)
	if id == "fogo_grego":
		Fx.blast(get_parent(), at, hit.radius)
	else:
		Fx.holy_splash(get_parent(), at, hit.radius)
	var gap := thrower.global_position - at
	if hit.has("own_damage") and thrower.controls_enabled and Vector2(gap.x, gap.z).length() < hit.radius \
			and absf(gap.y) < 2.0 and not _blocked(at, thrower.global_position):
		thrower.take_hit(thrower, {"damage": hit.own_damage, "push": 7.0, "parryable": false, "from": at})
	thrower.camera_rig.shake(hit.shake)
	queue_free()


func _blocked(at: Vector3, point: Vector3) -> bool:
	var query := PhysicsRayQueryParameters3D.create(
		at + Vector3.UP * 0.7, point + Vector3.UP, Fighter.WALLS)
	return not get_world_3d().direct_space_state.intersect_ray(query).is_empty()
