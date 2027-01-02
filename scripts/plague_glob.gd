class_name PlagueGlob
extends Node3D
## Praga cuspida pela Matriarca: sobe em arco e cai num círculo marcado no chão. Fere quem estiver nele e deixa
## por alguns segundos uma poça que corrói aos poucos, sem interromper Matteo.

const HIT := {"damage": 20.0, "push": 5.0, "parryable": false}
const RADIUS := 1.45
const PUDDLE_TIME := 4.5
const PUDDLE_TICK := 0.5
const PUDDLE_DAMAGE := 3.0
const PLAGUE := Color("9da362")
const DARK := Color("73834a")

var caster: Ghoul
var target: Player
## Onde cai, no chão.
var landing := Vector3.ZERO
var flight := 1.3

var _from := Vector3.ZERO
var _age := 0.0
var _landed := false
var _tick := 0.0
var _blob := Node3D.new()
var _mark: MeshInstance3D
var _fill: MeshInstance3D
var _peak := 0.0


func _ready() -> void:
	_from = global_position
	global_position = landing
	_peak = maxf(_from.y, landing.y) + 3.2
	_mark = Fx.disc(self, RADIUS, Color(DARK, 0.4))
	_fill = Fx.disc(self, RADIUS, Color(PLAGUE, 0.55))
	_fill.position.y += 0.02
	_fill.scale = Vector3.ONE * 0.05
	for part: Array in [[0.42, PLAGUE, Vector3.ZERO], [0.26, DARK, Vector3(0.2, 0.16, 0.05)], [0.22, DARK, Vector3(-0.18, -0.12, 0.14)]]:
		var drop := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3.ONE * part[0]
		mesh.material = Fx.flat(part[1])
		drop.mesh = mesh
		drop.position = part[2]
		drop.rotation = Vector3(0.6, 0.8, 0.0)
		drop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_blob.add_child(drop)
	add_child(_blob)
	_blob.global_position = _from
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	_age += delta
	if _landed:
		_rot(delta)
		return
	if not is_instance_valid(caster) or caster.is_gone():
		queue_free()
		return
	var x := minf(_age / flight, 1.0)
	_blob.global_position = _from.lerp(landing, x)
	# Parábola que passa pelo ponto mais alto no meio do voo.
	_blob.global_position.y += 4.0 * x * (1.0 - x) * (_peak - (_from.y + landing.y) * 0.5)
	_blob.rotate_y(6.0 * delta)
	_fill.scale = Vector3.ONE * maxf(x, 0.05)
	if x >= 1.0:
		_splash()


func _splash() -> void:
	_landed = true
	_age = 0.0
	_blob.hide()
	_mark.hide()
	_fill.scale = Vector3.ONE
	Sfx.play(self, "matriarca_praga")
	Fx.burst(get_parent(), landing + Vector3.UP * 0.1, PLAGUE, 26, 6.0, Vector3.UP, 0.11, 0.6, 70.0)
	if _touches():
		target.take_hit(caster, HIT)


func _touches() -> bool:
	var gap := target.global_position - landing
	return Vector2(gap.x, gap.z).length() < RADIUS and absf(gap.y) < 1.5


func _rot(delta: float) -> void:
	_fill.scale = Vector3.ONE * (1.0 - smoothstep(PUDDLE_TIME - 0.8, PUDDLE_TIME, _age) * 0.95)
	_tick -= delta
	if _tick <= 0.0 and _age < PUDDLE_TIME - 0.5:
		_tick = PUDDLE_TICK
		Fx.burst(get_parent(), landing + Vector3(randf_range(-0.9, 0.9), 0.1, randf_range(-0.9, 0.9)), PLAGUE, 4, 1.6, Vector3.UP, 0.08, 0.6, 20.0)
		if _touches() and _age > 0.4:
			target.sicken(PUDDLE_DAMAGE)
	if _age >= PUDDLE_TIME:
		queue_free()
