class_name Ending
extends Node
## Final do jogo: a Ponte Carlos ao amanhecer, com o tempo jogado e as mortes. Qualquer tecla leva ao menu.

const FADE_TIME := 2.5
## Quando cada linha aparece, em segundos.
const LINES_AT := [2.0, 4.5, 7.5]
const STATS_AT := 9.0
## Antes disto, uma tecla apertada sem querer não pula o final.
const SKIP_AFTER := 4.0

## Como em MainMenu.
@export_range(120, 540) var target_height := 216
@export var texel := 0.06

var _time := 0.0
var _fade := 1.0
var _leaving := false

@onready var world_view: SubViewport = $WorldView
@onready var screen: TextureRect = $Screen
@onready var overlay: Control = $Overlay


func _ready() -> void:
	screen.texture = world_view.get_texture()
	overlay.draw.connect(_draw_overlay)
	get_viewport().size_changed.connect(_update_resolution)
	_update_resolution()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	# No menu ele só tem o sobretudo; aqui já ganhou o chapéu e a bandana.
	$WorldView/World/Matteo.armor = 2
	Mansion.light_dawn($WorldView/World/Clima, self, 0.01)
	Music.play("menu", 3.0)
	var river := AudioStreamPlayer.new()
	river.stream = Sfx.looped("rio_noite")
	river.volume_db = -18.0
	river.bus = Sfx.BUS
	add_child(river)
	river.play()
	_fade_to(0.0)


func _process(delta: float) -> void:
	_time += delta
	overlay.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed() and _time > SKIP_AFTER and not _leaving:
		_leaving = true
		Music.stop(FADE_TIME)
		await _fade_to(1.0)
		get_tree().change_scene_to_file(MainMenu.SCENE)


func _fade_to(value: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "_fade", value, FADE_TIME)
	await tween.finished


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
	var title: Font = preload("res://art/fonts/Jacquard12-Regular.ttf")
	var text: Font = preload("res://art/fonts/Tiny5-Regular.ttf")
	# Sombra em degraus atrás do texto.
	for band in 5:
		overlay.draw_rect(Rect2(0, 0, 190 - band * 24, overlay.size.y), Color(Hud.INK, 0.2))
	var y := floorf(overlay.size.y * 0.3)
	_line(text, Vector2(28, y), tr("O vampiro está morto."), Hud.TEXT_SIZE, Hud.TEXT, LINES_AT[0])
	_line(text, Vector2(28, y + 14), tr("Amanhece em Praga."), Hud.TEXT_SIZE, Hud.TEXT, LINES_AT[1])
	_line(title, Vector2(26, y + 62), tr("Fim"), Hud.TITLE_SIZE, Hud.TEXT, LINES_AT[2])
	_line(text, Vector2(28, y + 84), tr("Tempo de jogo: %s") % _clock(Progress.played), Hud.TEXT_SIZE, Hud.MUTED, STATS_AT)
	_line(text, Vector2(28, y + 96), tr("Mortes: %d") % Progress.deaths, Hud.TEXT_SIZE, Hud.MUTED, STATS_AT)
	_line(text, Vector2(28, overlay.size.y - 18), tr("Aperte qualquer tecla"), Hud.TEXT_SIZE, Hud.POSTURE, STATS_AT + 1.5)
	if _fade > 0.0:
		$Fade.size = screen.size
	$Fade.color = Color(Hud.INK, ceilf(_fade * 5.0) / 5.0)


## Aparece em degraus a partir de `since`.
func _line(font: Font, at: Vector2, text: String, size: int, color: Color, since: float) -> void:
	var alpha := ceilf(clampf(_time - since, 0.0, 1.0) * 5.0) / 5.0
	if alpha > 0.0:
		overlay.draw_string(font, at + Vector2.ONE, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(Hud.INK, alpha))
		overlay.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(color, alpha))


static func _clock(seconds: float) -> String:
	var minutes := int(seconds / 60.0)
	return "%d:%02d:%02d" % [minutes / 60, minutes % 60, int(seconds) % 60]
