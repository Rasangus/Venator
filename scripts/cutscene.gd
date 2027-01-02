class_name Cutscene
extends Node3D
## O que toda cena dentro do jogo tem: para o jogo, leva a câmera para perto dos personagens, mostra as
## faixas com a frase, pode ser pulada e devolve tudo ao lugar. Ver ItemScene e StoryScene.

signal finished

const FADE := 0.16
## Segundos segurando E para pular.
const SKIP_HOLD := 1.0
## Quanto a câmera enxerga para o lado dela, a partir de Matteo: o que estiver além é cortado, e
## uma parede no meio encurta a vista.
const CLEAR_MOST := 9.0
const CLEAR_LEAST := 0.9
## Ângulos tentados para cada plano, em graus a partir do ideal.
const SWINGS := [0.0, 25.0, -25.0, 50.0, -50.0, 80.0, -80.0, 115.0, -115.0, 150.0, -150.0, 180.0]
## Metade da largura do quadro, em metros, para procurar paredes: plano aberto e fechado.
const WIDE := 2.4
const CLOSE := 1.6

## Desligadas nos testes que não são sobre elas.
static var enabled := true

var player: Player
var hud: Hud
## Tempo no plano atual.
var time := 0.0

## Quem se mexe na cena.
var _actors: Array[Fighter] = []
## Há quanto tempo E está apertado; só conta depois de solto, porque ele pode ter pegado o item.
var _skip_time := 0.0
var _released := false
var _rig: CameraRig
var _rig_before := Transform3D.IDENTITY
var _near_before := 1.0
var _light := OmniLight3D.new()
var _spot := Node3D.new()
var _bars: Bars
var _axes := Basis.IDENTITY
var _focus := Vector3.ZERO
var _texel := 0.01
var _clear := CLEAR_MOST
var _closing := false
var _hidden: Array[Ghoul] = []


## Para o jogo. Só `actors` continuam a se mexer, conduzidos pela cena.
func _begin(actors: Array[Fighter]) -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_actors = actors
	_rig = player.camera_rig
	_rig_before = _rig.global_transform
	_near_before = _rig.camera.near
	add_child(_spot)
	_light.light_color = Color(1, 0.85, 0.6)
	_light.omni_range = 2.6
	_light.light_energy = 0.0
	add_child(_light)
	for actor in _actors:
		actor.velocity = Vector3.ZERO
		actor.model.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	if hud:
		hud.hide()
		_bars = Bars.new()
		_bars.hud = hud
		_bars.process_mode = Node.PROCESS_MODE_ALWAYS
		hud.get_parent().add_child(_bars)


func _advance(delta: float) -> void:
	time += delta
	if Input.is_action_pressed("stake"):
		_skip_time = _skip_time + delta if _released else 0.0
	else:
		_released = true
		_skip_time = 0.0
	if _bars:
		_bars.held = _skip_time / SKIP_HOLD
	for actor in _actors:
		actor.model.clear_flash(delta)
		actor.model.advance(delta, actor.velocity.rotated(Vector3.UP, -actor.model.rotation.y))


func _skipped() -> bool:
	return _skip_time >= SKIP_HOLD


## O que a cena mudou e o jogo não espera.
func _restore() -> void:
	pass


func _close() -> void:
	_closing = true
	_light.hide()
	for ghoul in _hidden:
		ghoul.show()
	for actor in _actors:
		actor.velocity = Vector3.ZERO
		actor.model.stop()
		actor.model.process_mode = Node.PROCESS_MODE_INHERIT
	_restore()
	player._update_hands()
	for actor in _actors:
		actor.reset_physics_interpolation()
	_rig.global_transform = _rig_before
	_rig.camera.near = _near_before
	_rig.set_view_height(_rig.get_viewport().size.y)
	_rig.snap_to_target()
	RenderingServer.global_shader_parameter_set("player_position", player.global_position)
	if _bars:
		_bars.queue_free()
		hud.show()
	# A tecla que pulou a cena não pode virar golpe ou esquiva.
	for i in 2:
		await get_tree().physics_frame
	get_tree().paused = false
	finished.emit()
	# O fim dos sons ainda toca.
	await get_tree().create_timer(2.0).timeout
	queue_free()


# --- Câmera ---

## O ângulo mais perto do ideal sem parede entre a câmera e `subject`; guarda em _clear até onde há vista.
## `width` é metade da largura do quadro, em metros.
func _open_yaw(subject: Vector3, ideal: float, width: float) -> float:
	var best := ideal
	var best_score := -INF
	for swing: float in SWINGS:
		var yaw := ideal + deg_to_rad(swing)
		var view := Vector3.BACK.rotated(Vector3.UP, yaw)
		var open := CLEAR_MOST
		for aside: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			open = minf(open, _free_path(subject, view, view.cross(Vector3.UP) * aside * width))
		var score := minf(open, 4.0) - absf(swing) / 40.0
		if score > best_score:
			best_score = score
			best = yaw
			_clear = clampf(open - 0.15, CLEAR_LEAST, CLEAR_MOST)
	return best


func _free_path(subject: Vector3, view: Vector3, aside: Vector3) -> float:
	# Raios paralelos, como os da câmera. Do outro lado de uma parede não há o que tampar.
	var from := subject + Vector3.UP * 1.3 + aside
	var query := PhysicsRayQueryParameters3D.create(from, from + view * CLEAR_MOST, Fighter.WALLS)
	var found := player.get_world_3d().direct_space_state.intersect_ray(query)
	return absf((found.position - from).dot(view)) if found else CLEAR_MOST


func _frame(subject: Vector3, yaw: float, pitch: float, texel: float, height: float) -> void:
	_axes = Basis.from_euler(Vector3(deg_to_rad(pitch), yaw, 0))
	_texel = texel
	_focus = subject + Vector3.UP * height
	_place(_focus)
	# Inimigo de fora da cena entre a câmera e quem aparece sai de quadro.
	for ghoul: Ghoul in _hidden:
		ghoul.show()
	_hidden.clear()
	for ghoul: Ghoul in get_tree().get_nodes_in_group("ghouls"):
		if ghoul.visible and ghoul not in _actors and (ghoul.global_position - subject).dot(_axes.z) > -0.2:
			ghoul.hide()
			_hidden.append(ghoul)


func _place(focus: Vector3) -> void:
	var at := CameraRig.to_pixels(focus, _axes, _texel).round() * _texel
	_rig.global_transform = Transform3D(_axes, _axes.x * at.x + _axes.y * at.y + _axes.z * focus.dot(_axes.z))
	_rig.camera.size = _rig.get_viewport().size.y * _texel
	_rig.camera.near = _rig.distance - _clear
	get_tree().call_group(&"pixel_snapped", &"snap_to_pixels", _axes, _texel)


## Os sons precisam de um vizinho que não pare com o jogo.
func _sound_spot(at: Vector3) -> Node3D:
	_spot.global_position = at
	return _spot


## Faixas pretas, a frase e como pular.
class Bars:
	extends Control

	const HEIGHT := 24.0

	var hud: Hud
	var line := ""
	## Escurecimento do corte e presença da frase, de 0 a 1.
	var shade := 1.0
	var shown := 0.0
	## Quanto de E já foi segurado para pular, de 0 a 1.
	var held := 0.0

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(_delta: float) -> void:
		scale = hud.scale
		size = hud.size
		queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(0, 0, size.x, HEIGHT), Hud.INK)
		draw_rect(Rect2(0, size.y - HEIGHT, size.x, HEIGHT), Hud.INK)
		var words := tr(line)
		var width := hud.text_font.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.TEXT_SIZE).x
		_write(Vector2((size.x - width) / 2, size.y - 9), words, Color(Hud.TEXT, ceilf(shown * 5.0) / 5.0))
		var skip := tr("segure para pular")
		width = hud.text_font.get_string_size(skip, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.TEXT_SIZE).x
		var key := Rect2(floorf(size.x - width - 24), 7, 11, 11)
		draw_rect(key, Color(Hud.MUTED, 0.6))
		_write(key.position + Vector2(3, 9), "E", Hud.INK)
		_write(key.position + Vector2(15, 9), skip, Hud.TEXT if held > 0.0 else Hud.MUTED)
		if held > 0.0:
			var bar := Rect2(key.position.x, key.end.y + 2, 15 + width, 2)
			draw_rect(bar, Color(Hud.MUTED, 0.4))
			draw_rect(Rect2(bar.position, Vector2(ceilf(bar.size.x * minf(held, 1.0)), 2)), Hud.TEXT)
		if shade > 0.0:
			draw_rect(Rect2(Vector2.ZERO, size), Color(Hud.INK, ceilf(shade * 5.0) / 5.0))

	func _write(at: Vector2, words: String, color: Color) -> void:
		draw_string(hud.text_font, at.floor(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.TEXT_SIZE, color)
