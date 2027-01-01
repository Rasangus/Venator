class_name PoseAnimator
extends Node3D
## Animação provisória por código. Cada pose é {junta: graus}; "pos" desloca o corpo em metros.
## Um clipe é uma lista de [tempo, suavização, pose]; juntas ausentes seguem a locomoção.

const JOINTS := {
	"torso": ^"Torso", "head": ^"Torso/Head",
	"arm_l": ^"Torso/ArmL", "elbow_l": ^"Torso/ArmL/Elbow",
	"arm_r": ^"Torso/ArmR", "elbow_r": ^"Torso/ArmR/Elbow",
	"sword": ^"Torso/ArmR/Elbow/Sword",
	"leg_l": ^"LegL", "knee_l": ^"LegL/Knee",
	"leg_r": ^"LegR", "knee_r": ^"LegR/Knee",
}
const BLEND_SPEED := 16.0

var phase := 0.0
## Poses que substituem as da locomoção, conforme a arma na mão.
var carry := {}
var _nodes := {}
var _pose := {}
var _from := {}
var _clip: Array = []
var _time := 0.0
var _hold := false
var _meshes: Array[GeometryInstance3D] = []
var _flash := 0.0


func _ready() -> void:
	for joint: String in JOINTS:
		var node := get_node_or_null(JOINTS[joint]) as Node3D
		if node:
			_nodes[joint] = node
			_pose[joint] = node.rotation_degrees
	_pose["root"] = Vector3.ZERO
	_pose["pos"] = Vector3.ZERO
	for node in find_children("*", "GeometryInstance3D", true, false):
		_meshes.append(node)


## Toca um clipe a partir da pose atual. O último quadro fica parado até stop().
## Com `hold`, as juntas fora do clipe também ficam paradas, em vez de seguir a locomoção.
func play(clip: Array, hold := false) -> void:
	_clip = clip
	_hold = hold
	_time = 0.0
	_from = _pose.duplicate()


func stop() -> void:
	_clip = []
	_hold = false


## Avança a animação. `motion` é a velocidade no referencial do corpo (x = direita, z = trás).
func advance(delta: float, motion: Vector3) -> void:
	_time += delta
	var target := _locomotion(delta, motion)
	target.merge(carry, true)
	var blend := 1.0 - exp(-BLEND_SPEED * delta)
	var animated := _sample()
	for joint: String in _pose:
		if animated.has(joint):
			_pose[joint] = animated[joint]
		elif not _hold:
			_pose[joint] = _pose[joint].lerp(target.get(joint, Vector3.ZERO), blend)
	_apply()


func flash(material: Material, time := 0.07) -> void:
	_flash = time
	_set_overlay(material)


func clear_flash(delta: float) -> void:
	if _flash > 0.0:
		_flash -= delta
		if _flash <= 0.0:
			_set_overlay(null)


func _set_overlay(material: Material) -> void:
	for mesh in _meshes:
		mesh.material_overlay = material


## Pose de andar e de repouso; cada personagem define a sua.
func _locomotion(_delta: float, _motion: Vector3) -> Dictionary:
	return {}


func _sample() -> Dictionary:
	if _clip.is_empty():
		return {}
	var result := {}
	var joints := {}
	for key: Array in _clip:
		for joint: String in key[2]:
			joints[joint] = true
	for joint: String in joints:
		var value: Vector3 = _from.get(joint, Vector3.ZERO)
		var start := 0.0
		for key: Array in _clip:
			if not key[2].has(joint):
				continue
			var goal: Vector3 = key[2][joint]
			if _time < key[0]:
				value = value.lerp(goal, _ease(key[1], (_time - start) / (key[0] - start)))
				break
			value = goal
			start = key[0]
		result[joint] = value
	return result


func _ease(kind: String, x: float) -> float:
	match kind:
		"in": return x * x
		"out": return 1.0 - (1.0 - x) * (1.0 - x)
		"io": return smoothstep(0.0, 1.0, x)
	return x


func _apply() -> void:
	for joint: String in _nodes:
		_nodes[joint].rotation_degrees = _pose[joint]
	var tilt: Vector3 = _pose["root"]
	rotation.x = deg_to_rad(tilt.x)
	rotation.z = deg_to_rad(tilt.z)
	position = Basis(Vector3.UP, rotation.y) * _pose["pos"]
