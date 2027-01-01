extends Node3D
## Animação provisória por código, até entrarem modelo e animações definitivos.

@export var stride_length := 2.6

var _phase := 0.0
var _move := 0.0

@onready var body: CharacterBody3D = owner
@onready var torso: Node3D = $Torso
@onready var cape: Node3D = $Torso/Cape
@onready var arms: Array[Node3D] = [$Torso/ArmL, $Torso/ArmR]
@onready var legs: Array[Node3D] = [$LegL, $LegR]
@onready var knees: Array[Node3D] = [$LegL/Knee, $LegR/Knee]
@onready var _torso_y := torso.position.y


func _physics_process(delta: float) -> void:
	var real := body.get_real_velocity()
	var speed := Vector2(real.x, real.z).length()
	_move = move_toward(_move, clampf(speed / 4.2, 0.0, 1.5), 6.0 * delta)
	_phase = wrapf(_phase + TAU * speed / stride_length * delta, 0.0, TAU)

	var breath := sin(Time.get_ticks_msec() * 0.002) * 0.012
	torso.position.y = _torso_y + breath + absf(cos(_phase)) * 0.05 * _move
	torso.rotation.x = -0.14 * _move
	cape.rotation.x = -0.12 - 0.5 * _move - sin(_phase * 2.0) * 0.06 * _move
	for i in 2:
		var side := 1.0 if i == 0 else -1.0
		var swing := sin(_phase) * side
		legs[i].rotation.x = swing * 0.65 * _move
		knees[i].rotation.x = -maxf(0.0, cos(_phase) * side) * 1.1 * _move
		arms[i].rotation.x = -swing * 0.55 * _move
