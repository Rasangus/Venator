class_name UpgradePanel
extends Control
## Painel de melhorias da fogueira: gasta amostras em pontos de habilidade. O Stage abre depois do descanso.

signal closed

const WIDTH := 158.0
const ROW := 15.0
const ROWS_TOP := 42.0
const HEIGHT := 174.0

var hud: Hud
var selected := 0

var _denied := 0.0
var _bought := 0.0
var _last_mouse := Vector2.ZERO


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()


func open() -> void:
	selected = 0
	_denied = 0.0
	_bought = 0.0
	_last_mouse = get_local_mouse_position()
	show()


func close() -> void:
	hide()
	closed.emit()


func _process(delta: float) -> void:
	if not visible:
		return
	var before := selected
	_denied = maxf(0.0, _denied - delta)
	_bought = maxf(0.0, _bought - delta)
	var count := Player.SKILLS.size()
	if Input.is_action_just_pressed("move_forward") or Input.is_action_just_pressed("ui_up"):
		selected = wrapi(selected - 1, 0, count)
	if Input.is_action_just_pressed("move_back") or Input.is_action_just_pressed("ui_down"):
		selected = wrapi(selected + 1, 0, count)
	var mouse := get_local_mouse_position()
	var pointed := _row_at(mouse)
	if pointed >= 0 and (mouse != _last_mouse or Input.is_action_just_pressed("attack")):
		selected = pointed
	_last_mouse = mouse
	if selected != before:
		Sfx.play(hud.player, "menu_mover")
	if Input.is_action_just_pressed("stake") or (pointed >= 0 and Input.is_action_just_pressed("attack")):
		_buy()
	elif Input.is_action_just_pressed("dodge") or Input.is_action_just_pressed("ui_cancel"):
		Sfx.play(hud.player, "menu_voltar")
		close()
	queue_redraw()


func _buy() -> void:
	if hud.player.raise_skill(Player.SKILLS.keys()[selected]):
		_bought = 0.4
		Sfx.play(hud.player, "melhoria")
	else:
		_denied = 0.4
		Sfx.play(hud.player, "clique_vazio")


## À direita de Matteo, que fica no centro da tela.
func _box() -> Rect2:
	return Rect2(hud.size.x - WIDTH - 10, floorf((hud.size.y - HEIGHT) / 2) + 6, WIDTH, HEIGHT)


func _row_rect(index: int) -> Rect2:
	var box := _box()
	return Rect2(box.position + Vector2(5, ROWS_TOP + index * ROW), Vector2(WIDTH - 10, ROW - 2))


func _row_at(point: Vector2) -> int:
	for i in Player.SKILLS.size():
		if _row_rect(i).has_point(point):
			return i
	return -1


func _draw() -> void:
	var player := hud.player
	var box := _box()
	draw_rect(box.grow(1), Hud.FRAME)
	draw_rect(box, Hud.INK)
	var chosen: String = Player.SKILLS.keys()[selected]
	var cost := player.skill_cost(chosen)
	_write(box.position + Vector2(7, 17), tr("Melhorias"), Hud.TEXT, Hud.TEXT_SIZE * 2)
	_write(Vector2(box.end.x - 7, box.position.y + 16), tr("Nível %d") % player.level(), Hud.MUTED, Hud.TEXT_SIZE, true)
	_write(box.position + Vector2(7, 32), tr("O próximo ponto custa %d amostras") % cost,
		Hud.LIFE_LOST if _denied > 0.0 else Hud.MUTED)

	var affordable := player.samples >= cost
	for i in Player.SKILLS.size():
		var id: String = Player.SKILLS.keys()[i]
		var row := _row_rect(i)
		if i == selected:
			draw_rect(row, Hud.POSTURE if _bought > 0.0 else Hud.FRAME)
		var color := Hud.INK if i == selected else Hud.TEXT
		_write(row.position + Vector2(5, 10), tr(Player.SKILLS[id].name), color)
		_write(Vector2(row.end.x - 5, row.position.y + 10), str(player.skills[id]), color, Hud.TEXT_SIZE, true)

	# O que o próximo ponto muda.
	var top := box.position.y + ROWS_TOP + Player.SKILLS.size() * ROW + 4
	draw_rect(Rect2(box.position.x + 7, top, WIDTH - 14, 1), Hud.FRAME)
	for i: int in Player.SKILLS[chosen].effects.size():
		var effect: Array = Player.SKILLS[chosen].effects[i]
		var now := roundi(effect[1] * player.skills[chosen] * 100.0)
		var y := top + 13 + i * 11
		_write(Vector2(box.position.x + 7, y), tr(effect[0]), Hud.TEXT)
		_write(Vector2(box.end.x - 7, y), "+%d%% > +%d%%" % [now, now + roundi(effect[1] * 100.0)], Hud.POSTURE, Hud.TEXT_SIZE, true)

	_write(Vector2(box.position.x + 7, box.end.y - 7), "E  " + tr("melhorar"), Hud.TEXT if affordable else Hud.FRAME)
	_write(Vector2(box.end.x - 7, box.end.y - 7), tr("Espaço") + "  " + tr("sair"), Hud.TEXT, Hud.TEXT_SIZE, true)


func _write(at: Vector2, text: String, color: Color, font_size := Hud.TEXT_SIZE, from_right := false) -> void:
	if from_right:
		at.x -= hud.text_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	draw_string(hud.text_font, at.floor(), text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
