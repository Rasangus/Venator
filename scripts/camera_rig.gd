class_name CameraRig
extends Node3D
## Câmera isométrica ortográfica, presa à grade de pixels para a imagem não tremer.

@export var target: Node3D
@export var follow_speed := 9.0
## Metros por pixel. Menor = personagem maior na tela.
@export var texel := 0.045
@export var distance := 60.0

## Sobra da posição que não coube na grade, em pixels da imagem. Main a aplica na tela.
var pixel_offset := Vector2.ZERO
## Cursor em pixels da imagem de baixa resolução. Main o atualiza.
var pointer := Vector2.ZERO

var _focus := Vector3.ZERO

@onready var camera: Camera3D = $Camera


func _ready() -> void:
	target.add_to_group("player")
	snap_to_target()


func set_view_height(pixels: int) -> void:
	camera.size = pixels * texel


func snap_to_target() -> void:
	_focus = target.global_position
	_place()


## Ponto do cenário sob o cursor, na altura dada. Serve para mirar ataques.
func mouse_ground_point(height: float = 0.0) -> Vector3:
	var origin := camera.project_ray_origin(pointer)
	var direction := camera.project_ray_normal(pointer)
	return origin + direction * ((height - origin.y) / direction.y)


func _process(delta: float) -> void:
	var goal := target.get_global_transform_interpolated().origin
	_focus = _focus.lerp(goal, 1.0 - exp(-follow_speed * delta))
	_place()
	RenderingServer.global_shader_parameter_set("player_position", goal)


func _place() -> void:
	var axes := global_basis
	var exact := Vector2(_focus.dot(axes.x), _focus.dot(axes.y)) / texel
	var snapped_px := exact.round()
	pixel_offset = exact - snapped_px
	global_position = _focus - (axes.x * pixel_offset.x + axes.y * pixel_offset.y) * texel
	camera.position = Vector3(0, 0, distance)
