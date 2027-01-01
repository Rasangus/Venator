class_name PauseMenu
extends Control
## Pausa com Esc. Main a cria em toda fase; não abre em transições nem na morte (Stage.busy).

const LOSS := "A fase recomeça do início"

var main: Node

var _list: MenuList
## `busy` no quadro anterior: o Esc que fecha outro painel não abre a pausa.
var _was_busy := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_list = MenuList.new()
	_list.text_font = preload("res://art/fonts/Tiny5-Regular.ttf")
	add_child(_list)
	_list.cancelled.connect(_resume)
	hide()


func _unhandled_key_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not visible and not _was_busy and not _busy():
		get_viewport().set_input_as_handled()
		_pause()


func _process(_delta: float) -> void:
	_was_busy = _busy()
	if visible:
		scale = main.hud.scale
		size = main.hud.size
		_list.position = ((size - Vector2(MenuList.WIDTH, _list.height())) / 2).floor()
		queue_redraw()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(Hud.INK, 0.8))


func _busy() -> bool:
	return main.world is Stage and main.world.busy


func _pause() -> void:
	get_tree().paused = true
	main.hud.hide()
	_list.locked = false
	_list.open([
		{"label": "Continuar", "action": _resume},
		{"label": "Opções", "action": _list.open_options},
		{"label": "Controles", "action": _list.open_controls},
		{"label": "Menu principal", "action": _to_menu, "note": LOSS},
		{"label": "Sair do jogo", "action": get_tree().quit, "note": LOSS},
	] as Array[Dictionary])
	show()


func _resume() -> void:
	_list.locked = true
	# O clique ou Espaço que fechou a pausa não pode virar golpe ou esquiva.
	await get_tree().physics_frame
	await get_tree().physics_frame
	hide()
	main.hud.show()
	get_tree().paused = false


func _to_menu() -> void:
	_list.locked = true
	get_tree().paused = false
	get_tree().change_scene_to_file(MainMenu.SCENE)
