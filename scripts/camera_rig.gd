class_name CameraRig
extends Node3D
## Câmera isométrica ortográfica, presa à grade de pixels para a imagem não tremer.

## Maior tremor, em pixels da imagem. A borda extra de Main precisa cobri-lo.
const MAX_SHAKE := 4.0
## Distância do ponto de escuta até Matteo. Ouvir da câmera, a 60 m, deixava os efeitos 17 dB abaixo do certo e abafados.
const EAR_DISTANCE := 12.0

@export var target: Node3D
@export var follow_speed := 9.0
## Metros por pixel. Menor = personagem maior na tela.
@export var texel := 0.045
@export var distance := 60.0

## Cursor em pixels da imagem de baixa resolução. Main o atualiza.
var pointer := Vector2.ZERO

## Tremor de impacto, em pixels inteiros da imagem. Main o aplica na tela.
var shake_offset := Vector2.ZERO

## O que a câmera também procura mostrar, além do alvo: um chefe que fica parado, visto de longe.
var lean_to: Node3D
const LEAN_SHARE := 0.45
const LEAN_MOST := 5.5

## Parada onde está, sem seguir o alvo.
var hold := false

var _focus := Vector3.ZERO
## Distância do alvo até a câmera, em pixels inteiros da imagem.
var _lag := Vector2.ZERO
var _trauma := 0.0
var _lean := Vector3.ZERO
var _widening: Tween

@onready var camera: Camera3D = $Camera
@onready var _usual_texel := texel


func _ready() -> void:
	target.add_to_group("player")
	var ear := AudioListener3D.new()
	ear.position.z = EAR_DISTANCE
	add_child(ear)
	ear.make_current()
	snap_to_target()


func set_view_height(pixels: int) -> void:
	camera.size = pixels * texel


## Afasta a vista `times` vezes, aos poucos, para caber um chefe gigante; 1 volta ao normal. Os pixels continuam
## do mesmo tamanho na tela: são os personagens que diminuem.
func widen(times: float, time := 1.2) -> void:
	if _widening:
		_widening.kill()
	_widening = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_widening.tween_method(_set_texel, texel, _usual_texel * times, time)
	# Parada, a distância volta a ser de pixels inteiros.
	_widening.tween_callback(func() -> void: _lag = _lag.round())


func _set_texel(value: float) -> void:
	# A distância até Matteo, guardada em pixels, muda de escala junto.
	_lag *= texel / value
	texel = value
	set_view_height(get_viewport().size.y)


func snap_to_target() -> void:
	_lean = _wanted_lean(target.global_position)
	_focus = target.global_position + _lean
	_lag = (to_pixels(target.global_position, global_basis, texel) - to_pixels(_focus, global_basis, texel)).round()
	_place(target.global_position)


## Ponto do cenário sob o cursor, na altura dada. Serve para mirar ataques.
func mouse_ground_point(height: float = 0.0) -> Vector3:
	var origin := camera.project_ray_origin(pointer)
	var direction := camera.project_ray_normal(pointer)
	return origin + direction * ((height - origin.y) / direction.y)


## Tremor de impacto, de 0 a 1. Some sozinho.
func shake(amount: float) -> void:
	_trauma = maxf(_trauma, minf(amount, 1.0))


func _process(delta: float) -> void:
	_trauma = move_toward(_trauma, 0.0, 2.6 * delta)
	var reach := _trauma * MAX_SHAKE
	shake_offset = Vector2(randf_range(-reach, reach), randf_range(-reach, reach)).round()
	var goal := target.get_global_transform_interpolated().origin
	if not hold:
		_lean = _lean.lerp(_wanted_lean(goal), 1.0 - exp(-2.5 * delta))
		_focus = _focus.lerp(goal + _lean, 1.0 - exp(-follow_speed * delta))
		_place(goal)
	get_tree().call_group(&"pixel_snapped", &"snap_to_pixels", global_basis, texel)
	RenderingServer.global_shader_parameter_set("player_position", goal)


func _wanted_lean(from: Vector3) -> Vector3:
	if not is_instance_valid(lean_to):
		return Vector3.ZERO
	return ((lean_to.global_position - from) * LEAN_SHARE).limit_length(LEAN_MOST)


## Câmera e personagens andam de pixel em pixel, na mesma grade. Se um deles andasse em frações,
## Matteo tremeria na tela e seria redesenhado a cada quadro, o que o olho vê como borrão.
func _place(goal: Vector3) -> void:
	var goal_px := to_pixels(goal, global_basis, texel)
	var wanted := goal_px - to_pixels(_focus, global_basis, texel)
	# A folga evita que a distância fique alternando entre dois valores vizinhos.
	if absf(wanted.x - _lag.x) > 0.75:
		_lag.x = roundf(wanted.x)
	if absf(wanted.y - _lag.y) > 0.75:
		_lag.y = roundf(wanted.y)
	var place := (goal_px.round() - _lag) * texel
	var axes := global_basis
	global_position = axes.x * place.x + axes.y * place.y + axes.z * _focus.dot(axes.z)
	camera.position = Vector3(0, 0, distance)


## Posição no plano da tela, em pixels da imagem a partir da origem do mundo.
static func to_pixels(point: Vector3, axes: Basis, pixel: float) -> Vector2:
	return Vector2(point.dot(axes.x), point.dot(axes.y)) / pixel
