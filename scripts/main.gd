extends Node
## Renderiza o mundo em baixa resolução e amplia com pixels inteiros.

## Borda extra que esconde o deslocamento fino da tela.
const MARGIN := 1

## Altura aproximada da imagem em pixels. Menor = pixels maiores.
@export_range(120, 540) var target_height := 216

var pixel_scale := 1

@onready var world_view: SubViewport = $WorldView
@onready var screen: TextureRect = $Screen
@onready var camera_rig: CameraRig = $WorldView/World/CameraRig


func _ready() -> void:
	process_priority = 10 # depois da câmera
	screen.texture = world_view.get_texture()
	get_viewport().size_changed.connect(_update_resolution)
	_update_resolution()


func _update_resolution() -> void:
	var window_size := get_viewport().get_visible_rect().size
	pixel_scale = maxi(1, roundi(window_size.y / target_height))
	var low_res := Vector2i((window_size / pixel_scale).ceil()) + Vector2i.ONE * MARGIN * 2
	world_view.size = low_res
	screen.size = Vector2(low_res * pixel_scale)
	camera_rig.set_view_height(low_res.y)


func _process(_delta: float) -> void:
	# A câmera anda de pixel em pixel; a tela desliza a fração que falta.
	var offset := camera_rig.pixel_offset * Vector2(-1, 1)
	screen.position = ((offset - Vector2.ONE * MARGIN) * pixel_scale).round()
	camera_rig.pointer = (get_viewport().get_mouse_position() - screen.position) / pixel_scale
