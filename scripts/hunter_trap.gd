class_name HunterTrap
extends Node3D
## Armadilha de urso de Van Der Linden. Voa em arco, abre no chão e fecha em quem pisar. Dá para contornar,
## passar esquivando (ela fecha no vazio) ou esperar: depois de um tempo, some.

const HIT := {"damage": 18.0, "push": 0.0, "parryable": false}
const GROUP := &"armadilhas_linden"
## Quantas ele joga de cada vez.
const THROWN := 3
const RADIUS := 0.75
const FLIGHT := 0.5
## No chão, leva isto para ficar pronta.
const ARMING := 0.35
const LIFE := 16.0
const STEEL := preload("res://art/materials/arma_aco.tres")
const IRON := preload("res://art/materials/arma_ferro.tres")

var caster: Ghoul
var target: Player
## De onde sai, no mundo.
var from := Vector3.ZERO

var _age := 0.0
var _shut := false
var _body := Node3D.new()
var _jaws: Array[Node3D] = []
var _ring: MeshInstance3D


func _ready() -> void:
	add_to_group(GROUP)
	add_child(_body)
	_piece(_body, Vector3(0.34, 0.07, 0.34), Vector3(0, 0.05, 0), IRON)
	for side: float in [-1.0, 1.0]:
		var jaw := Node3D.new()
		jaw.position.y = 0.06
		_body.add_child(jaw)
		_jaws.append(jaw)
		_piece(jaw, Vector3(0.9, 0.07, 0.09), Vector3(0, 0, side * 0.42), STEEL)
		for end: float in [-1.0, 1.0]:
			_piece(jaw, Vector3(0.09, 0.07, 0.42), Vector3(end * 0.42, 0, side * 0.21), STEEL)
		for i in 5:
			_piece(jaw, Vector3(0.07, 0.2, 0.07), Vector3((i - 2) * 0.19, 0.12, side * 0.42), STEEL)
	# No escuro, só o aço não bastaria para vê-la.
	_ring = Fx.disc(self, RADIUS, Color(Fx.BLOOD, 0.35))
	_ring.hide()
	_body.global_position = from
	reset_physics_interpolation()


func _piece(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> void:
	var piece := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	piece.mesh = mesh
	piece.material_override = material
	piece.position = at
	parent.add_child(piece)


func _physics_process(delta: float) -> void:
	_age += delta
	if _shut:
		if _age > 0.8:
			queue_free()
		return
	if not is_instance_valid(caster) or _age > LIFE:
		queue_free()
		return
	if _age < FLIGHT:
		var x := _age / FLIGHT
		_body.global_position = from.lerp(global_position, x) + Vector3.UP * 6.0 * x * (1.0 - x)
		_body.rotation.y = x * TAU
		return
	if not _ring.visible:
		_ring.show()
		_body.position = Vector3.ZERO
		_body.rotation.y = 0.0
		Sfx.play(self, "recarga_acerto")
	if is_ready() and touches(target):
		_snap()


func is_ready() -> bool:
	return not _shut and _age >= FLIGHT + ARMING


func touches(who: Node3D) -> bool:
	var gap := who.global_position - global_position
	return Vector2(gap.x, gap.z).length() < RADIUS and absf(gap.y) < 1.0


func _snap() -> void:
	_shut = true
	_age = 0.0
	remove_from_group(GROUP)
	_ring.hide()
	_jaws[0].rotation.x = deg_to_rad(75.0)
	_jaws[1].rotation.x = deg_to_rad(-75.0)
	Sfx.play(self, "portao", -6.0, 0.15)
	Sfx.play(self, "aparar", -6.0)
	Fx.burst(get_parent(), global_position + Vector3.UP * 0.3, Fx.SPARK, 12, 4.0)
	target.take_hit(caster, HIT)
