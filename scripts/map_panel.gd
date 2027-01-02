class_name MapPanel
extends Control
## Mapa da fase em tela cheia (M), no mesmo ângulo da câmera. O jogo fica parado enquanto ele está aberto.
## Main o cria em toda fase; o que mostrar vem de StageMap.

## Pixels por metro na horizontal; com estes números, as paredes saem em degraus regulares.
## Usa o maior que couber; se nem o menor couber, o mapa anda com WASD.
const SCALES := [3.0, 2.0, 1.5]
const PAN_SPEED := 160.0
## Espaço do título, em cima, e da legenda, embaixo.
const TOP := 34.0
const BOTTOM := 20.0
const SIDE := 8.0

const GROUND := Color("3b3f52")
const WALL := Color("a6b4bb")
const WALL_SHADE := Color("52627a")
const EMBER := Color("e89a50")
## Símbolos, um caractere por pixel, com a base no ponto que marcam.
const FIRE := ["..#..", ".##..", ".###.", "#####", "#####", ".###."]
const GATE := ["#####", "#.#.#", "#.#.#", "#.#.#", "#.#.#"]
const OPEN_GATE := ["#####", "#...#", "#...#", "#...#", "#...#"]
const VIAL := [".###.", "..#..", ".#.#.", ".###.", ".###.", "..#.."]

var main: Node

var _map: StageMap
var _picture: ImageTexture
var _scale := 1.0
## Canto da imagem no plano do mapa, e quanto ela andou na tela.
var _corner := Vector2.ZERO
var _offset := Vector2.ZERO
var _extent := Vector2i.ZERO
var _time := 0.0
var _blip := AudioStreamPlayer.new()
var _font: Font = preload("res://art/fonts/Tiny5-Regular.ttf")


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_blip.bus = Sfx.BUS
	add_child(_blip)
	hide()


func _input(event: InputEvent) -> void:
	if event is not InputEventKey or event.is_echo():
		return
	if visible:
		if event.is_action_pressed("map") or event.is_action_pressed("ui_cancel"):
			get_viewport().set_input_as_handled()
			close()
	elif event.is_action_pressed("map") and _can_open():
		get_viewport().set_input_as_handled()
		open()


func _can_open() -> bool:
	return main.world is Stage and not get_tree().paused and not main.world.busy \
		and main.world.player.state != Player.State.DEAD


func open() -> void:
	_map = main.world.map
	StageMap.consulted = true
	_time = 0.0
	_fit()
	_paint()
	_center_on_player()
	get_tree().paused = true
	main.hud.hide()
	_sound("menu_confirmar")
	show()


func close() -> void:
	_sound("menu_voltar")
	hide()
	main.hud.show()
	get_tree().paused = false


func _process(delta: float) -> void:
	if not visible:
		return
	_time += delta
	if size != main.hud.size:
		_fit()
		_paint()
		_center_on_player()
	_offset = _held(_offset - Input.get_vector("move_left", "move_right", "move_forward", "move_back") * PAN_SPEED * delta)
	queue_redraw()


func _sound(id: String) -> void:
	_blip.stream = load("res://sounds/%s.wav" % id)
	_blip.play()


# --- Medidas ---

## Onde o mapa pode aparecer.
func _window() -> Rect2:
	return Rect2(SIDE, TOP, size.x - SIDE * 2, size.y - TOP - BOTTOM)


## Mesmo ângulo da câmera: 45 graus, com a profundidade pela metade.
func _flat(x: float, z: float) -> Vector2:
	return Vector2(x - z, (x + z) / 2.0) * _scale


func _fit() -> void:
	scale = main.hud.scale
	size = main.hud.size
	# Só o que já foi visto: o mapa cresce com a exploração e não entrega o tamanho da fase.
	var area := _map.seen_on_screen()
	for option: float in SCALES:
		_scale = option
		if area.size.x * option + 8 <= _window().size.x and area.size.y * option + 8 <= _window().size.y:
			break
	# Quatro pixels de folga para as paredes da borda.
	_corner = (area.position * _scale - Vector2.ONE * 4).floor()
	_extent = Vector2i((area.end * _scale + Vector2.ONE * 4 - _corner).ceil())


func _center_on_player() -> void:
	var at := main.world.to_local(main.world.player.global_position) as Vector3
	_offset = _held(_window().get_center() - (_flat(at.x, at.z) - _corner))


## Centraliza o que cabe; o que não cabe para na borda.
func _held(offset: Vector2) -> Vector2:
	var window := _window()
	var extent := Vector2(_extent)
	for axis in 2:
		if extent[axis] <= window.size[axis]:
			offset[axis] = window.get_center()[axis] - extent[axis] / 2
		else:
			offset[axis] = clampf(offset[axis], window.end[axis] - extent[axis], window.position[axis])
	return offset


func _can_pan() -> bool:
	return _extent.x > _window().size.x or _extent.y > _window().size.y


# --- Desenho ---

## Pinta chão visto e paredes em volta dele. Feito uma vez, ao abrir.
func _paint() -> void:
	var wide := _extent.x
	var high := _extent.y
	# 0 = nada, 1 = chão visto, 2 = chão que falta ver.
	var kinds := PackedByteArray()
	kinds.resize(wide * high)
	for y in high:
		var down := (_corner.y + y + 0.5) * 2.0 / _scale
		for x in wide:
			var across := (_corner.x + x + 0.5) / _scale
			var cell := Vector2i(floori((down + across) / 2.0 / StageMap.CELL), floori((down - across) / 2.0 / StageMap.CELL))
			if _map.is_floor(cell):
				kinds[y * wide + x] = 1 if _map.is_seen(cell) else 2
	var image := Image.create_empty(wide, high, false, Image.FORMAT_RGBA8)
	for y in range(2, high - 2):
		for x in range(1, wide - 1):
			var at := y * wide + x
			if kinds[at] == 1:
				image.set_pixel(x, y, GROUND)
				continue
			var below := kinds[at + wide] == 1 or kinds[at + wide * 2] == 1
			var beside := kinds[at - 1] == 1 or kinds[at + 1] == 1 or kinds[at - wide] == 1
			if not below and not beside:
				continue
			if kinds[at] == 2:
				# A beira do que falta ver se desfaz em pontos.
				if (x + y) % 2 == 0:
					image.set_pixel(x, y, Color(GROUND, 0.6))
			else:
				# As paredes do fundo, que a câmera vê de frente, são mais claras e mais altas.
				image.set_pixel(x, y, WALL if below else WALL_SHADE)
	_picture = ImageTexture.create_from_image(image)


func _on_map(point: Vector3) -> Vector2:
	return (_flat(point.x, point.z) - _corner + _offset).floor()


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Hud.INK)
	draw_texture(_picture, _offset.floor())
	var stage: Stage = main.world
	for gate in _map.gates():
		if _map.knows(gate.position):
			_draw_gate(_on_map(gate.position), gate.opened)
	for thing in stage.interactables:
		if thing is Bonfire and _map.knows(stage.to_local(thing.global_position)):
			_draw_fire(_on_map(stage.to_local(thing.global_position)), thing.lit)
	if is_instance_valid(stage.lost_samples) and stage.lost_samples.visible:
		_draw_samples(_on_map(stage.lost_samples.position))
	for area in _map.known_areas():
		var middle: Vector2 = area.get_meta("rect").get_center()
		_text(_on_map(Vector3(middle.x, 0, middle.y)) + Vector2(0, 3), tr(area.get_meta("label")), Hud.TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	_draw_player(_on_map(stage.to_local(stage.player.global_position)), _flat(stage.player.facing().x, stage.player.facing().z).normalized())
	_draw_frame(stage)


func _draw_frame(stage: Stage) -> void:
	# Tampa o que passar da janela quando o mapa anda.
	draw_rect(Rect2(0, 0, size.x, TOP), Hud.INK)
	draw_rect(Rect2(0, size.y - BOTTOM, size.x, BOTTOM), Hud.INK)
	_text(Vector2(size.x / 2, 20), tr(stage.stage_name), Hud.TEXT, HORIZONTAL_ALIGNMENT_CENTER, Hud.TEXT_SIZE * 2)
	draw_rect(Rect2(SIDE, 27, size.x - SIDE * 2, 1), Hud.FRAME)
	draw_rect(Rect2(SIDE, size.y - 17, size.x - SIDE * 2, 1), Hud.FRAME)
	var y := size.y - 5
	var x := SIDE + 4
	_draw_player(Vector2(x, y - 3), Vector2.ZERO)
	x = _legend(x, y, "Matteo")
	_draw_fire(Vector2(x, y - 2), true)
	x = _legend(x, y, "Fogueira")
	_draw_gate(Vector2(x, y - 1), false)
	x = _legend(x, y, "Fechado")
	_draw_gate(Vector2(x, y - 1), true)
	x = _legend(x, y, "Aberto")
	if is_instance_valid(stage.lost_samples) and stage.lost_samples.visible:
		_draw_samples(Vector2(x, y - 2))
		_legend(x, y, "Amostras")
	var right := size.x - SIDE
	right -= _text(Vector2(right, y), "M  " + tr("fechar"), Hud.MUTED, HORIZONTAL_ALIGNMENT_RIGHT) + 10
	if _can_pan():
		_text(Vector2(right, y), "WASD  " + tr("mover"), Hud.MUTED, HORIZONTAL_ALIGNMENT_RIGHT)


## Escreve ao lado do símbolo em `x` e devolve onde fica o próximo.
func _legend(x: float, y: float, label: String) -> float:
	return x + 7 + _text(Vector2(x + 7, y), tr(label), Hud.MUTED) + 12


func _draw_player(at: Vector2, facing: Vector2) -> void:
	# Pulsa em dois tempos, para ser achado logo.
	var bright := fmod(_time, 0.8) < 0.5
	if facing != Vector2.ZERO:
		var tip := (at + facing * 6).round()
		draw_rect(Rect2(tip - Vector2.ONE, Vector2(3, 3)), Hud.INK)
		draw_rect(Rect2(tip, Vector2.ONE), Hud.POSTURE)
	for row in [[0, 2], [1, 1], [2, 0]]:
		for side in [-1, 1]:
			draw_rect(Rect2(at + Vector2(-row[1] - 1, row[0] * side), Vector2(row[1] * 2 + 3, 1)).grow_individual(0, 1, 0, 1), Hud.INK)
	for row in [[0, 2], [1, 1], [2, 0]]:
		for side in [-1, 1]:
			draw_rect(Rect2(at + Vector2(-row[1], row[0] * side), Vector2(row[1] * 2 + 1, 1)), Hud.TEXT if bright else Hud.LIFE)


func _draw_fire(at: Vector2, lit: bool) -> void:
	_symbol(FIRE, at, EMBER if lit else Hud.MUTED)


func _draw_gate(at: Vector2, opened: bool) -> void:
	_symbol(OPEN_GATE if opened else GATE, at, Hud.MUTED if opened else Hud.POSTURE)


func _draw_samples(at: Vector2) -> void:
	_symbol(VIAL, at, Color("c8503c"))


## Símbolo com a base em `at`, sobre um fundo escuro que o separa do chão.
func _symbol(rows: Array, at: Vector2, color: Color) -> void:
	var corner := at - Vector2(2, rows.size() - 1)
	draw_rect(Rect2(corner, Vector2(5, rows.size())).grow(1), Hud.INK)
	for y in rows.size():
		for x in 5:
			if rows[y][x] == "#":
				draw_rect(Rect2(corner + Vector2(x, y), Vector2.ONE), color)


## Devolve a largura do texto.
func _text(at: Vector2, text: String, color: Color, align := HORIZONTAL_ALIGNMENT_LEFT, font_size := Hud.TEXT_SIZE) -> float:
	var width := _font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		at.x -= width / 2
	elif align == HORIZONTAL_ALIGNMENT_RIGHT:
		at.x -= width
	at = at.floor()
	for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		draw_string(_font, at + side, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Hud.INK)
	draw_string(_font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
	return width
