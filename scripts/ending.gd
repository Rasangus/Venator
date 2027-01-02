class_name Ending
extends Node
## Final do jogo: a Ponte Carlos ao amanhecer, depois a contagem da partida (ver Tally) e os créditos.
## O menu principal abre só os créditos, por show_credits.

enum Page { END, TALLY, CREDITS }

const FADE_TIME := 2.5
## Quando cada linha aparece, em segundos.
const LINES_AT := [2.0, 4.5, 7.5]
const PROMPT_AT := 9.0
## Antes disto, uma tecla apertada sem querer não pula o final.
const SKIP_AFTER := 4.0

## Contagem: intervalo entre uma linha e outra, altura de cada uma e largura das duas colunas.
const ROW_TIME := 0.12
const ROW := 9
const LEFT_WIDTH := 140
const RIGHT_WIDTH := 160

## Créditos: pixels por segundo, e quantas vezes mais rápido com uma tecla segurada.
const SCROLL := 18.0
const RUSH := 6.0
const LICENSE_WIDTH := 330.0
## Título de cada parte e as linhas dela. Nomes próprios vão em NAMES, sem tradução.
## Sem nome, imagem ou marca do apresentador da jam: o regulamento proíbe.
const CREDITS := [
	["Criado por", ["Ramon Gusmão"]],
	["História, falas e direção", ["Ramon Gusmão"]],
	["Programação, modelos 3D, animações, cenários, músicas, efeitos sonoros e tradução", ["Claude (Anthropic)"]],
	["Imagens de referência dos personagens", ["ChatGPT (OpenAI)"]],
	["Movimentos de andar, correr e guarda", ["Quaternius"]],
	["Gravações dos efeitos sonoros", ["Kenney", "Autores do OpenGameArt e do Freesound"]],
	["Instrumentos das músicas", ["MuseScore General", "S. Christian Collins, Frank Wen, Michael Cowgill", "VSCO 2 Community Edition, Versilian Studios"]],
	["Fontes", ["Jacquard 12, The Soft Type Project Authors", "Tiny5, The Tiny5 Project Authors", "SIL Open Font License 1.1"]],
	["Ferramentas", ["Godot Engine 4.8", "Blender", "FluidSynth", "FFmpeg"]],
	["Agradecimentos especiais", ["Rafael Carboneiro", "Criador do universo Bad Moon, que inspirou este jogo", "", "Organização da AI Game Jam"]],
]
## Linhas de CREDITS que são iguais em todos os idiomas.
const NAMES := ["Ramon Gusmão", "Claude (Anthropic)", "ChatGPT (OpenAI)", "Quaternius", "Kenney", "MuseScore General",
	"S. Christian Collins, Frank Wen, Michael Cowgill", "VSCO 2 Community Edition, Versilian Studios",
	"Jacquard 12, The Soft Type Project Authors", "Tiny5, The Tiny5 Project Authors", "SIL Open Font License 1.1",
	"Godot Engine 4.8", "Blender", "FluidSynth", "FFmpeg", "Rafael Carboneiro", ""]

const TITLE_FONT: Font = preload("res://art/fonts/Jacquard12-Regular.ttf")
const TEXT_FONT: Font = preload("res://art/fonts/Tiny5-Regular.ttf")

## A próxima abertura da cena vai direto aos créditos.
static var _only_credits := false

## Como em MainMenu.
@export_range(120, 540) var target_height := 216
@export var texel := 0.06

var page := Page.END

var _from_menu := false
var _time := 0.0
var _fade := 1.0
var _leaving := false
## Quanto os créditos já subiram, em pixels.
var _scrolled := 0.0
## Linhas dos créditos, prontas: fonte, texto, tamanho, cor e altura de cada uma.
var _credits: Array[Dictionary] = []

@onready var world_view: SubViewport = $WorldView
@onready var screen: TextureRect = $Screen
@onready var overlay: Control = $Overlay


static func show_credits() -> void:
	_only_credits = true
	(Engine.get_main_loop() as SceneTree).change_scene_to_file(Progress.ENDING)


func _ready() -> void:
	_from_menu = _only_credits
	_only_credits = false
	screen.texture = world_view.get_texture()
	overlay.draw.connect(_draw_overlay)
	get_viewport().size_changed.connect(_update_resolution)
	_update_resolution()
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	if not _from_menu:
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
	_credits = _lay_out_credits()
	if _from_menu:
		_turn_to(Page.CREDITS)
	_fade_to(0.0, MainMenu.FADE_TIME if _from_menu else FADE_TIME)


func _process(delta: float) -> void:
	_time += delta
	if page == Page.CREDITS:
		_scrolled += SCROLL * delta * (RUSH if Input.is_anything_pressed() and _time > 0.5 else 1.0)
		if _scrolled > overlay.size.y + _credits_height():
			_leave()
	overlay.queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventMouseButton) or not event.is_pressed() or event.is_echo():
		return
	match page:
		Page.END:
			if _time > SKIP_AFTER:
				_turn_to(Page.TALLY)
		Page.TALLY:
			# A primeira tecla só mostra o que falta.
			if _time < _tally_time():
				_time = _tally_time()
			else:
				_turn_to(Page.CREDITS)
		Page.CREDITS:
			if event.is_action_pressed("ui_cancel"):
				_leave()


func _turn_to(next: Page) -> void:
	page = next
	_time = 0.0


func _leave() -> void:
	if _leaving:
		return
	_leaving = true
	if not _from_menu:
		Music.stop(FADE_TIME)
	await _fade_to(1.0, MainMenu.FADE_TIME if _from_menu else FADE_TIME)
	get_tree().change_scene_to_file(MainMenu.SCENE)


func _fade_to(value: float, time: float) -> void:
	var tween := create_tween()
	tween.tween_property(self, "_fade", value, time)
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
	match page:
		Page.END: _draw_end()
		Page.TALLY: _draw_tally()
		Page.CREDITS: _draw_credits()
	if _fade > 0.0:
		$Fade.size = screen.size
	$Fade.color = Color(Hud.INK, ceilf(_fade * 5.0) / 5.0)


# --- Fim ---

func _draw_end() -> void:
	# Sombra em degraus atrás do texto.
	for band in 5:
		overlay.draw_rect(Rect2(0, 0, 190 - band * 24, overlay.size.y), Color(Hud.INK, 0.2))
	var y := floorf(overlay.size.y * 0.3)
	_line(TEXT_FONT, Vector2(28, y), tr("O vampiro está morto."), Hud.TEXT_SIZE, Hud.TEXT, LINES_AT[0])
	_line(TEXT_FONT, Vector2(28, y + 14), tr("Amanhece em Praga."), Hud.TEXT_SIZE, Hud.TEXT, LINES_AT[1])
	_line(TITLE_FONT, Vector2(26, y + 62), tr("Fim"), Hud.TITLE_SIZE, Hud.TEXT, LINES_AT[2])
	_line(TEXT_FONT, Vector2(28, overlay.size.y - 18), tr("Aperte qualquer tecla"), Hud.TEXT_SIZE, Hud.POSTURE, PROMPT_AT)


# --- Contagem ---

func _tally_time() -> float:
	return (Tally.GHOULS.size() + Tally.BOSSES.size() + 4) * ROW_TIME


func _draw_tally() -> void:
	overlay.draw_rect(Rect2(Vector2.ZERO, overlay.size), Color(Hud.INK, 0.8))
	var gap := 24.0
	var left := floorf((overlay.size.x - LEFT_WIDTH - RIGHT_WIDTH - gap) / 2.0)
	var right := left + LEFT_WIDTH + gap
	var top := floorf((overlay.size.y - 190.0) / 2.0) + 8.0

	var rows := [["Inimigos mortos", str(Tally.total_kills())]]
	for kind: String in Tally.GHOULS:
		rows.append([Tally.GHOULS[kind], str(Tally.kills.get(kind, 0))])
	var y := _rows(rows, Vector2(left, top), LEFT_WIDTH, 0.0)
	rows = [["Chefes", str(Tally.BOSSES.keys().filter(func(kind: String) -> bool: return Tally.kills.has(kind)).size())]]
	for kind: String in Tally.BOSSES:
		rows.append([Tally.BOSSES[kind], str(Tally.kills.get(kind, 0))])
	_rows(rows, Vector2(left, y + 8), LEFT_WIDTH, (Tally.GHOULS.size() + 1) * ROW_TIME)

	rows = [["Itens encontrados", tr("%d de %d") % [Tally.total_items(), Tally.items_in_game()]]]
	for kind: String in Tally.ITEMS:
		rows.append([Tally.ITEMS[kind][0], tr("%d de %d") % [Tally.items.get(kind, 0), Tally.ITEMS[kind][1]]])
	y = _rows(rows, Vector2(right, top), RIGHT_WIDTH, 0.0)
	_rows([["Partida", ""], ["Tempo de jogo", _clock(Progress.played)], ["Mortes de Matteo", str(Progress.deaths)]],
		Vector2(right, y + 8), RIGHT_WIDTH, (Tally.ITEMS.size() + 1) * ROW_TIME)
	_line(TEXT_FONT, Vector2(right, top + 177), tr("Aperte qualquer tecla"), Hud.TEXT_SIZE, Hud.POSTURE, _tally_time())


## Título com um fio embaixo e, depois, uma linha por par: nome à esquerda, número à direita.
## Devolve a altura em que a próxima parte pode começar.
func _rows(rows: Array, at: Vector2, width: float, since: float) -> float:
	var y := at.y
	for i in rows.size():
		var color: Color = Hud.POSTURE if i == 0 else (Hud.MUTED if rows[i][1].begins_with("0") and i > 0 and ":" not in rows[i][1] else Hud.TEXT)
		var shown := since + i * ROW_TIME
		_line(TEXT_FONT, Vector2(at.x, y), tr(rows[i][0]), Hud.TEXT_SIZE, color, shown)
		_line(TEXT_FONT, Vector2(at.x + width - _width(rows[i][1]), y), rows[i][1], Hud.TEXT_SIZE, color, shown)
		if i == 0:
			if _time >= shown:
				overlay.draw_rect(Rect2(at.x, y + 4, width, 1), Hud.FRAME)
			y += 5
		y += ROW
	return y


# --- Créditos ---

func _lay_out_credits() -> Array[Dictionary]:
	var lines: Array[Dictionary] = []
	lines.append({"font": TITLE_FONT, "text": MainMenu.TITLE, "size": MainMenu.TITLE_SIZE, "color": Hud.TEXT, "height": 44})
	for part: Array in CREDITS:
		for text in _wrap(tr(part[0]), 210.0):
			lines.append(_credit(text, Hud.POSTURE, 10))
		for text: String in part[1]:
			lines.append(_credit(text if text in NAMES else tr(text), Hud.TEXT, 10))
		lines.append(_credit("", Hud.TEXT, 16))
	lines.append(_credit(tr("Obrigado por jogar."), Hud.TEXT, 50))
	# A licença da Godot pede que o aviso acompanhe o jogo. Fica no original, em inglês.
	lines.append(_credit("Godot Engine", Hud.MUTED, 12))
	for paragraph in Engine.get_license_text().strip_edges().split("\n\n"):
		for text in _wrap(paragraph.replace("\n", " "), LICENSE_WIDTH):
			lines.append(_credit(text, Hud.MUTED, 9))
		lines.append(_credit("", Hud.MUTED, 6))
	return lines


func _credit(text: String, color: Color, height: int) -> Dictionary:
	return {"font": TEXT_FONT, "text": text, "size": Hud.TEXT_SIZE, "color": color, "height": height}


func _credits_height() -> float:
	return _credits.reduce(func(sum: float, line: Dictionary) -> float: return sum + line.height, 0.0)


func _draw_credits() -> void:
	overlay.draw_rect(Rect2(Vector2.ZERO, overlay.size), Color(Hud.INK, 0.8))
	# Só pixels inteiros, como no resto do jogo.
	var y := overlay.size.y - floorf(_scrolled) + 30.0
	for line in _credits:
		if line.text and y > -60.0 and y < overlay.size.y + 60.0:
			var width: float = line.font.get_string_size(line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, line.size).x
			var at := Vector2(floorf((overlay.size.x - width) / 2.0), y)
			overlay.draw_string(line.font, at + Vector2.ONE, line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, line.size, Hud.INK)
			overlay.draw_string(line.font, at, line.text, HORIZONTAL_ALIGNMENT_LEFT, -1, line.size, line.color)
		y += line.height
	# A dica some quando o texto já passou por ela algumas vezes.
	if _time < 6.0:
		overlay.draw_rect(Rect2(0, overlay.size.y - 16, overlay.size.x, 16), Hud.INK)
		var hint := tr("Segure uma tecla para acelerar. Esc para sair")
		_line(TEXT_FONT, Vector2(floorf((overlay.size.x - _width(hint)) / 2.0), overlay.size.y - 5), hint, Hud.TEXT_SIZE, Hud.MUTED, 0.0)


static func _wrap(text: String, limit: float) -> Array[String]:
	var lines: Array[String] = [""]
	for word in text.split(" ", false):
		var longer := (lines[-1] + " " + word).strip_edges()
		if _width(longer) > limit:
			lines.append(word)
		else:
			lines[-1] = longer
	return lines


static func _width(text: String) -> float:
	return TEXT_FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.TEXT_SIZE).x


## Aparece em degraus a partir de `since`.
func _line(font: Font, at: Vector2, text: String, size: int, color: Color, since: float) -> void:
	var alpha := ceilf(clampf(_time - since, 0.0, 1.0) * 5.0) / 5.0
	if page != Page.END:
		alpha = 1.0 if _time >= since else 0.0
	if alpha > 0.0:
		overlay.draw_string(font, at + Vector2.ONE, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(Hud.INK, alpha))
		overlay.draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(color, alpha))


static func _clock(seconds: float) -> String:
	var minutes := int(seconds / 60.0)
	return "%d:%02d:%02d" % [minutes / 60, minutes % 60, int(seconds) % 60]
