class_name MotionClip
extends Resource
## Movimento pronto, convertido por art/animations/fonte/converter.py para servir a qualquer personagem.
## Giros nos termos de CharacterModel.turn_bone(); distâncias em comprimentos de perna.

const BONES := ["Hips", "Spine", "Chest", "Neck", "Head", "LeftUpperArm", "LeftLowerArm", "LeftHand",
	"RightUpperArm", "RightLowerArm", "RightHand"]

@export var source := ""
@export var frames := 0
@export var length := 1.0
@export var loop := true
## Nos passos: velocidade natural (pernas por segundo) e fração do ciclo com o pé no chão.
## O pé esquerdo pisa na fase 0 e o direito em 0,5.
@export var speed := 0.0
@export var duty := 0.0
@export var turns: PackedFloat32Array
## Deslocamentos a partir da pose em pé.
@export var hips: PackedVector3Array
@export var feet: PackedVector3Array
@export var foot_turns: PackedFloat32Array
## Para onde cada joelho aponta.
@export var poles: PackedVector3Array

var _means: Array[Quaternion] = []
var _a := 0
var _b := 0
var _f := 0.0


## Escolhe o instante, de 0 a 1, que os outros métodos leem.
func seek(phase: float) -> void:
	var at := fposmod(phase, 1.0) * frames if loop else clampf(phase, 0.0, 1.0) * (frames - 1)
	_a = mini(int(at), frames - 1)
	_b = (_a + 1) % frames if loop else mini(_a + 1, frames - 1)
	_f = at - _a


func turn(bone: int) -> Quaternion:
	return _quaternion(turns, BONES.size(), bone)


func foot_turn(side: int) -> Quaternion:
	return _quaternion(foot_turns, 2, side)


func hip() -> Vector3:
	return hips[_a].lerp(hips[_b], _f)


func foot(side: int) -> Vector3:
	return feet[_a * 2 + side].lerp(feet[_b * 2 + side], _f)


func pole(side: int) -> Vector3:
	return poles[_a * 2 + side].lerp(poles[_b * 2 + side], _f)


## Giro médio do osso ao longo do ciclo.
func mean(bone: int) -> Quaternion:
	if _means.is_empty():
		for b in BONES.size():
			var sum := Vector4.ZERO
			for i in frames:
				var at := (i * BONES.size() + b) * 4
				var q := Vector4(turns[at], turns[at + 1], turns[at + 2], turns[at + 3])
				sum += q if q.dot(sum) >= 0.0 else -q
			sum = sum.normalized()
			_means.append(Quaternion(sum.x, sum.y, sum.z, sum.w))
	return _means[bone]


func _quaternion(from: PackedFloat32Array, width: int, index: int) -> Quaternion:
	var a := (_a * width + index) * 4
	var b := (_b * width + index) * 4
	return Quaternion(from[a], from[a + 1], from[a + 2], from[a + 3]).normalized().slerp(
		Quaternion(from[b], from[b + 1], from[b + 2], from[b + 3]).normalized(), _f)
