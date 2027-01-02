extends Node
## Renderiza o mundo em baixa resolução e amplia com pixels inteiros.

## Borda extra que esconde o tremor de impacto.
const MARGIN := 6

## Altura aproximada da imagem em pixels. Menor = pixels maiores.
@export_range(120, 540) var target_height := 216

## Cenário carregado, com os nós Player e CameraRig.
@export var world_scene: PackedScene

var pixel_scale := 1

@onready var world_view: SubViewport = $WorldView
@onready var screen: TextureRect = $Screen
@onready var hud: Hud = $Hud
@onready var world: Node3D = $WorldView/World
@onready var camera_rig: CameraRig = $WorldView/World/CameraRig


func _enter_tree() -> void:
	var loaded := world_scene.instantiate()
	loaded.name = "World"
	$WorldView.add_child(loaded)


func _ready() -> void:
	Settings.restore()
	process_priority = 10 # depois da câmera
	screen.texture = world_view.get_texture()
	get_viewport().size_changed.connect(_update_resolution)
	_update_resolution()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN # a interface desenha a mira
	hud.player = world.get_node("Player")
	hud.camera = camera_rig.camera
	if world is Arena or world is Stage:
		world.hud = hud
	var pause := PauseMenu.new()
	pause.name = "Pause"
	pause.main = self
	add_child(pause)
	var map := MapPanel.new()
	map.name = "Map"
	map.main = self
	add_child(map)


func _update_resolution() -> void:
	var window_size := get_viewport().get_visible_rect().size
	pixel_scale = maxi(1, roundi(window_size.y / target_height))
	var low_res := Vector2i((window_size / pixel_scale).ceil()) + Vector2i.ONE * MARGIN * 2
	world_view.size = low_res
	screen.size = Vector2(low_res * pixel_scale)
	camera_rig.set_view_height(low_res.y)
	hud.scale = Vector2.ONE * pixel_scale
	hud.size = (window_size / pixel_scale).floor()


## Atalhos de teste: F2 abre a ponte; F3, a cidade; F4, o hospital; F5, a mansão; F6, a floresta.
func _unhandled_key_input(event: InputEvent) -> void:
	for phase: Array in [["phase_bridge", Progress.BRIDGE], ["phase_city", Progress.CITY],
			["phase_hospital", Progress.HOSPITAL], ["phase_mansion", Progress.MANSION], ["phase_forest", Progress.FOREST]]:
		if event.is_action_pressed(phase[0]):
			Progress.clear()
			get_tree().change_scene_to_file(phase[1])


func _process(_delta: float) -> void:
	# Só pixels inteiros da imagem: a tela nunca para no meio de um.
	screen.position = (camera_rig.shake_offset - Vector2.ONE * MARGIN) * pixel_scale
	hud.world_offset = screen.position / pixel_scale
	camera_rig.pointer = (get_viewport().get_mouse_position() - screen.position) / pixel_scale
