class_name MenuList
extends Control
## Lista de menu em pixels, usada no menu principal e na pausa. Teclado (setas ou W/S, Enter, Esc) e mouse.
## Uma entrada é {"label", "action"} ou, para volumes, {"label", "volume"}; "note" é a linha de aviso embaixo,
## com "note_value" (texto ou Callable) no lugar do %s. "choice" devolve o valor atual, que a ação troca;
## com "step", as setas chamam step(-1) ou step(1) no lugar da ação.
## Os textos chegam em português e são traduzidos ao desenhar.

## Esc na primeira página.
signal cancelled

const ROW := 13
const WIDTH := 140
## Onde começam as barras de volume, e a largura de cada passo.
const BAR_X := 72
const STEP := 6
const POINTER := ["#......", "##.....", "#o#....", "#oo#...", "#ooo#..", "#oooo#.", "#oo###.", "###...."]

static var controls := Hud.CONTROLS

@export var text_font: Font

var heading := ""
var entries: Array[Dictionary] = []
var selected := 0
## Parada durante transições.
var locked := false

var _showing_controls := false
var _before: Array[Dictionary] = []
var _blip: AudioStreamPlayer


func _ready() -> void:
	_blip = AudioStreamPlayer.new()
	_blip.bus = Sfx.BUS
	add_child(_blip)


## Troca tudo pela primeira página.
func open(list: Array[Dictionary], first := 0) -> void:
	_before.clear()
	_show_page("", list, first)


func open_options() -> void:
	var list: Array[Dictionary] = [{"label": "Volume geral", "volume": "geral"}, {"label": "Música", "volume": "musica"}]
	if Settings.has_bus("efeitos"):
		list.append({"label": "Efeitos", "volume": "efeitos"})
	list.append({"label": "Tela cheia", "action": func() -> void: Settings.set_fullscreen(not Settings.fullscreen),
		"choice": func() -> String: return "Sim" if Settings.fullscreen else "Não"})
	list.append({"label": "Idioma", "action": Settings.next_language,
		"choice": func() -> String: return Settings.LANGUAGES[Settings.language]})
	list.append({"label": "Voltar", "action": back})
	push("Opções", list)


func open_controls() -> void:
	var list: Array[Dictionary] = [{"label": "Voltar", "action": back}]
	push("Controles", list)
	_showing_controls = true


func back() -> void:
	if _before.is_empty():
		cancelled.emit()
		return
	var page: Dictionary = _before.pop_back()
	_show_page(page.heading, page.entries, page.selected)


## Abre uma página nova; back() volta para a atual.
func push(title: String, list: Array[Dictionary]) -> void:
	_before.append({"heading": heading, "entries": entries, "selected": selected})
	_show_page(title, list, 0)


func _show_page(title: String, list: Array[Dictionary], at: int) -> void:
	heading = title
	entries = list
	selected = at
	_showing_controls = false


func _process(_delta: float) -> void:
	queue_redraw()


func _input(event: InputEvent) -> void:
	if locked or not is_visible_in_tree():
		return
	if event is InputEventMouseMotion:
		var over := _row_at(get_local_mouse_position())
		if over >= 0 and over != selected:
			_select(over)
	elif event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var at := get_local_mouse_position()
			var over := _row_at(at)
			if over >= 0:
				selected = over
				if entries[over].has("volume"):
					# À esquerda da barra zera; em cima dela, vai até o passo apontado.
					if at.x >= BAR_X - STEP:
						_set_volume(ceili((at.x - BAR_X) / STEP))
				else:
					_activate()
	elif event is InputEventKey:
		if event.is_action_pressed("ui_cancel"):
			_sound("menu_voltar")
			back()
		elif event.is_action_pressed("ui_up", true) or event.is_action_pressed("move_forward", true):
			_select(wrapi(selected - 1, 0, entries.size()))
		elif event.is_action_pressed("ui_down", true) or event.is_action_pressed("move_back", true):
			_select(wrapi(selected + 1, 0, entries.size()))
		elif event.is_action_pressed("ui_left", true) or event.is_action_pressed("move_left", true):
			_nudge(-1)
		elif event.is_action_pressed("ui_right", true) or event.is_action_pressed("move_right", true):
			_nudge(1)
		elif event.is_action_pressed("ui_accept"):
			_activate()
		else:
			return
	else:
		return
	# A ação pode ter trocado a cena.
	if is_inside_tree():
		get_viewport().set_input_as_handled()


func _select(row: int) -> void:
	selected = row
	_sound("menu_mover")


func _activate() -> void:
	var entry := entries[selected]
	if entry.has("action"):
		_sound("menu_voltar" if entry.action == back else "menu_confirmar")
		entry.action.call()


func _nudge(direction: int) -> void:
	var entry := entries[selected]
	if entry.has("volume"):
		_set_volume(Settings.volumes[entry.volume] + direction)
	elif entry.has("step"):
		_sound("menu_mover")
		entry.step.call(direction)
	elif entry.has("choice"):
		_activate()


func _set_volume(value: int) -> void:
	Settings.set_volume(entries[selected].volume, value)
	_sound("menu_mover")


func _sound(id: String) -> void:
	_blip.stream = load("res://sounds/%s.wav" % id)
	_blip.play()


# --- Desenho ---

func _top() -> float:
	return (22.0 if heading else 0.0) + (controls.size() * 8.0 + 8.0 if _showing_controls else 0.0)


func height() -> float:
	return _top() + entries.size() * ROW


func _row_at(at: Vector2) -> int:
	var row := floori((at.y - _top()) / ROW)
	return row if at.x >= -10 and at.x < WIDTH and row >= 0 and row < entries.size() else -1


func _draw() -> void:
	if heading:
		_text(Vector2(0, 9), tr(heading), Hud.POSTURE)
		draw_rect(Rect2(0, 14, WIDTH, 1), Hud.FRAME)
	if _showing_controls:
		for i in controls.size():
			_text(Vector2(0, 29 + i * 8), tr(controls[i][0]), Hud.POSTURE)
			_text(Vector2(BAR_X, 29 + i * 8), tr(controls[i][1]), Hud.TEXT)
	for i in entries.size():
		var entry := entries[i]
		var y := _top() + i * ROW
		var color := Hud.TEXT if i == selected else Hud.MUTED
		if i == selected:
			# Cravo ao lado da opção, como a ponta de uma estaca.
			for x in 4:
				draw_rect(Rect2(-9 + x, y + 2 + x, 1, 7 - x * 2), Hud.LIFE_LOST)
		_text(Vector2(0, y + 9), tr(entry.label), color)
		if entry.has("volume"):
			for step in 10:
				var pip := Rect2(BAR_X + step * STEP, y + 2, STEP - 2, 7)
				draw_rect(pip.grow(1), Hud.INK)
				draw_rect(pip, Hud.LIFE_LOST if step < Settings.volumes[entry.volume] else Color("3b3f52"))
		elif entry.has("choice"):
			_text(Vector2(BAR_X, y + 9), tr(entry.choice.call()), color)
	if selected < entries.size() and entries[selected].has("note"):
		var note := tr(entries[selected].note)
		if entries[selected].has("note_value"):
			var value: Variant = entries[selected].note_value
			note = note % tr(value.call() if value is Callable else value)
		_text(Vector2(0, height() + 14), note, Hud.LIFE_LOST)
	if not locked:
		_draw_pointer(get_local_mouse_position().floor())


func _draw_pointer(at: Vector2) -> void:
	for y in POINTER.size():
		for x in POINTER[y].length():
			if POINTER[y][x] != ".":
				draw_rect(Rect2(at + Vector2(x, y), Vector2.ONE), Hud.INK if POINTER[y][x] == "#" else Hud.TEXT)


func _text(at: Vector2, text: String, color: Color) -> void:
	draw_string(text_font, at + Vector2.ONE, text, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.TEXT_SIZE, Hud.INK)
	draw_string(text_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.TEXT_SIZE, color)
