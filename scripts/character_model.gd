class_name CharacterModel
extends Node3D
## Modelo de personagem com esqueleto. A frente é Z-, como no resto do jogo.
## Toca os ciclos "idle", "walk" e "run" do arquivo e aceita giros de osso por código.

@export var autoplay := &"idle"
## Velocidades (m/s) em que os pés não deslizam no ritmo normal do ciclo.
@export var walk_speed := 1.5
@export var run_speed := 4.0

# O arquivo olha para Z+ e a cena o vira 180 graus; X e Z trocam de sinal.
const FLIP := Basis(Vector3(-1, 0, 0), Vector3(0, 1, 0), Vector3(0, 0, -1))

var _rest: Array[Basis] = []
var _parent_rest_inverse: Array[Basis] = []

@onready var skeleton: Skeleton3D = find_children("*", "Skeleton3D", true, false)[0]
@onready var player: AnimationPlayer = find_children("*", "AnimationPlayer", true, false)[0]
@onready var mesh: MeshInstance3D = skeleton.find_children("*", "MeshInstance3D", false, false)[0]


func _ready() -> void:
	for i in skeleton.get_bone_count():
		_rest.append(skeleton.get_bone_global_rest(i).basis.orthonormalized())
		var parent := skeleton.get_bone_parent(i)
		_parent_rest_inverse.append(_rest[parent].inverse() if parent >= 0 else Basis.IDENTITY)
	if autoplay:
		player.play(autoplay)


func play(animation: StringName, blend := 0.15, speed := 1.0) -> void:
	player.play(animation, blend, speed)


## Escolhe parado, andar ou correr e acerta o ritmo para os pés não deslizarem.
## Velocidade negativa anda de costas.
func locomotion(speed: float) -> void:
	var pace := absf(speed)
	if pace < 0.15:
		play(&"idle", 0.2)
	elif pace < (walk_speed + run_speed) * 0.5:
		play(&"walk", 0.15, speed / walk_speed)
	else:
		play(&"run", 0.15, speed / run_speed)


## Gira um osso em relação ao pai, nos eixos do personagem (X+ direita, Y+ cima, Z- frente),
## a partir da pose T. Uma animação tocando depois sobrescreve o giro.
func turn_bone(bone: int, turn: Basis) -> void:
	var local := _parent_rest_inverse[bone] * FLIP * turn * FLIP * _rest[bone]
	skeleton.set_bone_pose_rotation(bone, local.get_rotation_quaternion())


## O giro atual do osso, nos mesmos termos de turn_bone().
func bone_turn(bone: int) -> Basis:
	return (FLIP * _parent_rest_inverse[bone].inverse() * Basis(skeleton.get_bone_pose_rotation(bone))
		* _rest[bone].inverse() * FLIP)


## Posição de um osso nos eixos e na origem deste nó.
func bone_position(bone: int) -> Vector3:
	return FLIP * skeleton.get_bone_global_pose(bone).origin


## Brilho de dano ou aviso de ataque: 0 desliga, 1 cobre o personagem inteiro.
func flash(amount: float, color := Color.WHITE) -> void:
	for part in skeleton.find_children("*", "MeshInstance3D", false, false):
		part.set_instance_shader_parameter("flash", amount)
		part.set_instance_shader_parameter("flash_color", color)
