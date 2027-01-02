class_name MainMenu
extends Node
## Menu principal: um canto da Ponte Carlos em pixel art, com o nome do jogo e as opções.

const SCENE := "res://scenes/menu.tscn"
const FADE_TIME := 0.6
const TITLE := "Venator"
const TITLE_SIZE := Hud.TITLE_SIZE * 2

## Altura aproximada da imagem em pixels, como em Main.
@export_range(120, 540) var target_height := 216
## Metros por pixel. Maior que no jogo, para caber a torre.
@export var texel := 0.06

var _fade := 1.0

@onready var world_view: SubViewport = $WorldView
@onready var screen: TextureRect = $Screen
@onready var overlay: Control = $Overlay
@onready var list: MenuList = $Overlay/List


func _ready() -> void:
	get_tree().paused = false
	Settings.restore()
	Progress.clear()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN # a lista desenha o ponteiro
	screen.texture = world_view.get_texture()
	overlay.draw.connect(_draw_overlay)
	get_viewport().size_changed.connect(_update_resolution)
	_update_resolution()
	var entries: Array[Dictionary] = [
		{"label": "Novo jogo", "action": _start.bind(Progress.new_game)},
		{"label": "Opções", "action": list.open_options},
		{"label": "Controles", "action": list.open_controls},
		{"label": "Créditos", "action": _start.bind(Ending.show_credits)},
		{"label": "Sair", "action": get_tree().quit},
	]
	if Progress.load_saved():
		entries.push_front({"label": "Continuar", "action": _start.bind(Progress.resume), "note": "Do início da fase: %s", "note_value": Progress.saved_name()})
	list.open(entries)
	list.cancelled.connect(func() -> void: list.selected = list.entries.size() - 1)
	# Ao abrir o jogo, a raiz ainda está montando a cena e não aceita o nó da música.
	Music.play.call_deferred("menu")
	var river := AudioStreamPlayer.new()
	river.stream = Sfx.looped("rio_noite")
	river.volume_db = -18.0
	if Settings.has_bus("efeitos"):
		river.bus = Settings.BUSES.efeitos
	add_child(river)
	river.play()
	($WorldView/World/Fogueira as Bonfire).ignite()
	_fade_to(0.0)


func _start(go: Callable) -> void:
	list.locked = true
	await _fade_to(1.0)
	go.call()


func _fade_to(value: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "_fade", value, FADE_TIME)
	await tween.finished


func _process(_delta: float) -> void:
	# Embaixo, à esquerda; páginas altas sobem para caber.
	list.position = Vector2(28, maxf(4.0, floorf(minf(overlay.size.y * 0.52, overlay.size.y - list.height() - 24))))
	overlay.queue_redraw()


func _update_resolution() -> void:
	var window_size := get_viewport().get_visible_rect().size
	var pixel_scale := maxi(1, roundi(window_size.y / target_height))
	var low_res := Vector2i((window_size / pixel_scale).ceil())
	world_view.size = low_res
	screen.size = Vector2(low_res * pixel_scale)
	($WorldView/World/Camera as Camera3D).size = low_res.y * texel
	overlay.scale = Vector2.ONE * pixel_scale
	overlay.size = (window_size / pixel_scale).floor()


func _draw_overlay() -> void:
	# Sombra em degraus atrás do texto.
	for band in 5:
		overlay.draw_rect(Rect2(0, 0, 150 - band * 22, overlay.size.y), Color(Hud.INK, 0.2))
	if list.heading.is_empty():
		var font: Font = preload("res://art/fonts/Jacquard12-Regular.ttf")
		var at := Vector2(26, floorf(overlay.size.y * 0.36))
		overlay.draw_string(font, at + Vector2(2, 2), TITLE, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE, Hud.INK)
		overlay.draw_string(font, at, TITLE, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE, Hud.TEXT)
	if _fade > 0.0:
		$Fade.size = screen.size
	$Fade.color = Color(Hud.INK, ceilf(_fade * 5.0) / 5.0)
