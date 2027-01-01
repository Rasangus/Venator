extends Node
## Renderiza o mundo em baixa resolução e amplia com pixels inteiros.

## Altura aproximada da imagem em pixels. Menor = pixels maiores.
@export_range(120, 540) var target_height := 270

@onready var world_view: SubViewport = $WorldView
@onready var screen: TextureRect = $Screen
@onready var camera_rig: CameraRig = $WorldView/World/CameraRig


func _ready() -> void:
	screen.texture = world_view.get_texture()
	get_viewport().size_changed.connect(_update_resolution)
	_update_resolution()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _update_resolution() -> void:
	var window_size := get_viewport().get_visible_rect().size
	var pixel_scale := maxi(1, roundi(window_size.y / target_height))
	# Arredonda para cima: a sobra de menos de um pixel fica fora da janela.
	var low_res := Vector2i((window_size / pixel_scale).ceil())
	world_view.size = low_res
	screen.size = Vector2(low_res * pixel_scale)


func _unhandled_input(event: InputEvent) -> void:
	var captured := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion and captured:
		camera_rig.look(event.screen_relative)
	elif event is InputEventMouseButton and event.pressed and not captured:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	elif event.is_action_pressed("release_mouse"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
