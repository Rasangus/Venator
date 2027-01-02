class_name RootStrike
extends Node3D
## Raízes que brotam do chão num ponto marcado, um instante depois do aviso.

const HIT := {"damage": 24.0, "push": 5.0, "parryable": false}
## As marcas que ainda vão brotar.
const GROUP := &"raizes_bruxo"
const RADIUS := 1.35
const DELAY := 0.85
const STAY := 0.5
const SPIKES := 7
const WOOD := preload("res://art/materials/mata_raiz.tres")

var caster: Ghoul
var target: Player

var _age := 0.0
var _risen := false
var _spikes := Node3D.new()


func _ready() -> void:
	add_to_group(GROUP)
	# O disco encolhe até o instante do golpe.
	Fx.sector(get_parent(), global_position, Vector3.FORWARD, RADIUS, 360.0, Color(HexBolt.DEEP, 0.75), DELAY + 0.25)
	Fx.burst(get_parent(), global_position, Boss.DUST, 10, 2.0, Vector3.UP, 0.08, 0.6, 80.0)
	add_child(_spikes)
	for i in SPIKES:
		var spike := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.top_radius = 0.02
		mesh.bottom_radius = 0.2
		mesh.height = 1.9 if i == 0 else 1.3
		mesh.radial_segments = 5
		mesh.rings = 1
		spike.mesh = mesh
		spike.material_override = WOOD
		var around := TAU * i / (SPIKES - 1)
		if i > 0:
			spike.position = Vector3(cos(around), 0, sin(around)) * 0.85
			spike.rotation = Vector3(sin(around), 0, -cos(around)) * 0.45
		spike.position.y = mesh.height * 0.45
		_spikes.add_child(spike)
	_spikes.position.y = -2.2


func _physics_process(delta: float) -> void:
	_age += delta
	if _age >= DELAY and not _risen:
		_risen = true
		remove_from_group(GROUP)
		Sfx.play(self, "raizes")
		Fx.burst(get_parent(), global_position, Boss.DUST, 20, 5.0, Vector3.UP, 0.1, 0.6, 60.0)
		if is_instance_valid(caster) and not caster.is_gone():
			if flat_gap(target).length() < RADIUS and absf(target.global_position.y - global_position.y) < 1.5:
				target.take_hit(caster, HIT)
	if _risen:
		var up := minf((_age - DELAY) / 0.08, 1.0) if _age < DELAY + STAY else 1.0 - (_age - DELAY - STAY) / 0.4
		_spikes.position.y = lerpf(-2.2, 0.0, up)
	if _age > DELAY + STAY + 0.4:
		queue_free()


## Da marca até alguém, pelo chão.
func flat_gap(to: Node3D) -> Vector3:
	return (to.global_position - global_position) * Vector3(1, 0, 1)
