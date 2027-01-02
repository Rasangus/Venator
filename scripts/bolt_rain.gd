class_name BoltRain
extends Node3D
## Virote em chamas que Van Der Linden atirou para o alto: cai no círculo marcado e deixa fogo no chão por um instante.

const HIT := {"damage": 20.0, "push": 4.0, "parryable": false}
const GROUP := &"chuva_linden"
const RADIUS := 1.3
const DELAY := 0.95
const HEIGHT := 14.0
## Só nos últimos instantes o virote aparece caindo.
const FALL := 0.3
const FIRE_TIME := 2.0
const FIRE_TICK := 0.5
const FIRE_DAMAGE := 3.0

var caster: Ghoul
var target: Player

var _age := 0.0
var _landed := false
var _tick := FIRE_TICK
var _bolt := Node3D.new()
var _mark: MeshInstance3D
var _fill: MeshInstance3D


func _ready() -> void:
	add_to_group(GROUP)
	_mark = Fx.disc(self, RADIUS, Color(Fx.BLOOD, 0.45))
	_fill = Fx.disc(self, RADIUS, Color(Fx.FLAME, 0.5))
	_fill.position.y += 0.02
	_fill.scale = Vector3.ONE * 0.05
	for part: Array in [[Vector3(0.07, 0.9, 0.07), Color("94704f"), 0.5], [Vector3(0.14, 0.3, 0.14), Fx.SPARK, 0.0]]:
		var piece := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = part[0]
		mesh.material = Fx.flat(part[1])
		piece.mesh = mesh
		piece.position.y = part[2]
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_bolt.add_child(piece)
	add_child(_bolt)
	_bolt.hide()
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	_age += delta
	if not is_instance_valid(caster) or caster.is_gone():
		queue_free()
		return
	if _landed:
		_burn(delta)
		return
	_fill.scale = Vector3.ONE * maxf(minf(_age / DELAY, 1.0), 0.05)
	_bolt.visible = _age > DELAY - FALL
	_bolt.position.y = HEIGHT * maxf(0.0, DELAY - _age) / FALL
	if _age >= DELAY:
		_land()


func _land() -> void:
	_landed = true
	_age = 0.0
	_mark.hide()
	_fill.scale = Vector3.ONE * 0.75
	var fire := Fx.flames(RADIUS * 0.6, 20)
	fire.name = "Fogo"
	add_child(fire)
	Sfx.play(self, "fogo_grego", -10.0)
	Fx.burst(get_parent(), global_position + Vector3.UP * 0.1, Fx.FLAME, 20, 5.0, Vector3.UP, 0.12, 0.5, 75.0)
	Fx.light(get_parent(), global_position + Vector3.UP, Fx.FLAME, 4.0, 4.0, 0.5)
	if touches(target, RADIUS):
		target.take_hit(caster, HIT)


func _burn(delta: float) -> void:
	_tick -= delta
	if _tick <= 0.0:
		_tick = FIRE_TICK
		if touches(target, RADIUS * 0.75):
			target.sicken(FIRE_DAMAGE)
	if _age >= FIRE_TIME:
		queue_free()


func touches(who: Node3D, radius: float) -> bool:
	var gap := who.global_position - global_position
	return Vector2(gap.x, gap.z).length() < radius and absf(gap.y) < 1.5
