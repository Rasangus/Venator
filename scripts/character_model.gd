class_name CharacterModel
extends Node3D
## Modelo de personagem com esqueleto. A frente é Z-, como no resto do jogo.
## Toca os ciclos "idle", "walk" e "run" do arquivo ou aceita poses por código.

@export var autoplay := &"idle"
## Velocidades (m/s) em que os pés não deslizam no ritmo normal do ciclo.
@export var walk_speed := 1.5
@export var run_speed := 4.0

@onready var skeleton: Skeleton3D = find_children("*", "Skeleton3D", true, false)[0]
@onready var player: AnimationPlayer = find_children("*", "AnimationPlayer", true, false)[0]
@onready var mesh: MeshInstance3D = skeleton.find_children("*", "MeshInstance3D", false, false)[0]


func _ready() -> void:
	if autoplay:
		player.play(autoplay)


func play(animation: StringName, blend := 0.15, speed := 1.0) -> void:
	player.play(animation, blend, speed)


## Escolhe parado, andar ou correr e acerta o ritmo para os pés não deslizarem.
func locomotion(speed: float) -> void:
	if speed < 0.15:
		play(&"idle", 0.2)
	elif speed < (walk_speed + run_speed) * 0.5:
		play(&"walk", 0.15, speed / walk_speed)
	else:
		play(&"run", 0.15, speed / run_speed)


## Gira um osso em relação ao pai, em radianos e nos eixos do personagem
## (X+ direita, Y+ cima, Z- frente), a partir da pose T. Ordem YXZ, como Node3D.rotation.
## Só vale enquanto nenhuma animação estiver tocando: chame player.stop(true) antes.
func pose_bone(bone: StringName, angles: Vector3) -> void:
	var i := skeleton.find_bone(bone)
	assert(i >= 0, "osso inexistente: %s" % bone)
	# O arquivo olha para Z+ e a cena o vira 180 graus; X e Z trocam de sinal.
	var turn := Basis.from_euler(Vector3(-angles.x, angles.y, -angles.z))
	var parent := skeleton.get_bone_parent(i)
	var parent_rest := Basis.IDENTITY
	if parent >= 0:
		parent_rest = skeleton.get_bone_global_rest(parent).basis.orthonormalized()
	var rest := skeleton.get_bone_global_rest(i).basis.orthonormalized()
	skeleton.set_bone_pose_rotation(i, (parent_rest.inverse() * turn * rest).get_rotation_quaternion())


## Brilho de dano ou aviso de ataque: 0 desliga, 1 cobre o personagem inteiro.
func flash(amount: float, color := Color.WHITE) -> void:
	mesh.set_instance_shader_parameter("flash", amount)
	mesh.set_instance_shader_parameter("flash_color", color)
