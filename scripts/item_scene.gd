class_name ItemScene
extends Node3D
## Cena curta de quando Matteo obtém um item importante: ele o pega e o examina, com o jogo parado.
## Quem a toca é Stage.show_item. Um item novo é uma linha em SCENES.

signal finished

## `pose` é como ele segura o item (ver POSES). `line` é a frase de baixo, em português, com tradução
## em translations/en.po; precisa caber em uma linha.
const SCENES := {
	"sobretudo": {"pose": "coat", "line": "Grosso o bastante para cansar as garras."},
	"flintlock": {"pose": "gun", "line": "Uma bala. O guarda não teve tempo de usá-la."},
	"machado": {"pose": "blade", "line": "Feito para lenha. Vai servir para ossos."},
	"bacamarte": {"pose": "gun", "line": "Carregado até a boca. O dono fugiu antes."},
	"revolver": {"pose": "gun", "line": "Um médico não deveria precisar de seis tiros."},
	"besta": {"pose": "long_gun", "line": "Silenciosa e lenta. Basta um virote."},
	"mosquete": {"pose": "long_gun", "line": "Longo, pesado e certeiro. Coisa de exército."},
	"claymore": {"pose": "long_blade", "line": "A estátua a guardou por séculos. Agora pesa em outras mãos."},
	"chapeu": {"pose": "hat", "line": "A fera caiu. Falta o dono dela."},
	"chave_hospital": {"pose": "hold", "line": "Do hospital. Ninguém voltou para trancar a porta."},
	"chave_patio": {"pose": "hold", "line": "Do pátio. É de lá que vêm os uivos."},
	"chave_barqueiro": {"pose": "hold", "line": "O barqueiro não vai mais precisar dela."},
	"chave_diretor": {"pose": "hold", "line": "A chave reserva. Continua na mesa de Matteo."},
	"brasao_metade": {"pose": "hold", "line": "Meio brasão. A casa esconde a outra parte."},
	"brasao": {"pose": "hold", "line": "As duas metades se encaixam. O salão espera."},
	"fogo_grego": {"pose": "hold", "line": "A água não o apaga. Os mortos também não."},
	"cruz": {"pose": "hold", "line": "A fé de Matteo ainda queima."},
	"frasco": {"pose": "hold", "line": "Mais um gole entre ele e o túmulo."},
}

## Duração de cada plano: pegar ou vestir, e examinar.
const TAKE_TIME := 1.25
const SHOW_TIME := 2.9
## Quando a mão chega ao item, no primeiro plano.
const GRAB := 0.72
const FADE := 0.16
## Antes disto, o E que pegou o item não pula a cena.
const SKIP_AFTER := 0.3
const SKIP_ACTIONS := ["stake", "dodge", "attack", "ui_accept", "ui_cancel"]
## Distância entre Matteo e o item ao pegá-lo.
const ARM := 0.8
## Quanto a câmera enxerga para o lado dela, a partir de Matteo: o que estiver além é cortado, e
## uma parede no meio encurta a vista.
const CLEAR_MOST := 9.0
const CLEAR_LEAST := 0.9
## Ângulos tentados para cada plano, em graus a partir do ideal.
const SWINGS := [0.0, 25.0, -25.0, 50.0, -50.0, 80.0, -80.0, 115.0, -115.0, 150.0, -150.0, 180.0]
## Itens acima desta altura são pegos em pé.
const LOW := 0.6

## Metros por pixel, altura do foco e inclinação da câmera, no plano em que ele examina o item.
const POSES := {
	"blade": {"texel": 0.0135, "height": 1.55, "pitch": -6.0, "turn": 28.0},
	"gun": {"texel": 0.0095, "height": 1.4, "pitch": -12.0, "turn": -30.0},
	"long_blade": {"texel": 0.0165, "height": 1.75, "pitch": -6.0, "turn": 28.0},
	"long_gun": {"texel": 0.0125, "height": 1.4, "pitch": -12.0, "turn": -30.0},
	"hold": {"texel": 0.0085, "height": 1.42, "pitch": -12.0, "turn": -24.0},
	"coat": {"texel": 0.0115, "height": 1.15, "pitch": 2.0, "turn": 18.0},
	"hat": {"texel": 0.0085, "height": 1.55, "pitch": -4.0, "turn": 20.0},
}

const CLIPS := {
	# Estende a mão direita até algo na altura da cintura.
	"reach": [
		[0.15, "io", {"torso": Vector3(4, 0, 0), "arm_r": Vector3(10, 0, 10), "elbow_r": Vector3(40, 0, 0)}],
		[0.68, "io", {"torso": Vector3(-24, 16, 0), "head": Vector3(-10, 0, 0), "arm_r": Vector3(66, 4, 0), "elbow_r": Vector3(8, 0, 0),
			"arm_l": Vector3(-14, 0, -14), "elbow_l": Vector3(20, 0, 0)}],
		[0.84, "lin", {"torso": Vector3(-25, 16, 0), "arm_r": Vector3(66, 4, 0)}],
		[1.25, "io", {"torso": Vector3(-6, 4, 0), "arm_r": Vector3(40, 0, 0), "elbow_r": Vector3(62, 0, 0)}],
	],
	# Ajoelha e alcança o chão com a mão direita.
	"kneel": [
		[0.5, "io", {"pos": Vector3(0, -0.36, 0), "torso": Vector3(-30, 8, 0), "head": Vector3(-14, 0, 0),
			"leg_l": Vector3(84, 0, 0), "knee_l": Vector3(-88, 0, 0), "leg_r": Vector3(-8, 0, 0), "knee_r": Vector3(-78, 0, 0),
			"arm_r": Vector3(40, 0, 6), "elbow_r": Vector3(30, 0, 0), "arm_l": Vector3(40, 10, 0), "elbow_l": Vector3(50, 0, 0)}],
		[0.7, "io", {"torso": Vector3(-52, 20, 0), "arm_r": Vector3(64, 0, 0), "elbow_r": Vector3(4, 0, 0)}],
		[0.86, "lin", {"torso": Vector3(-53, 20, 0), "arm_r": Vector3(64, 0, 0)}],
		[1.25, "io", {"torso": Vector3(-24, 6, 0), "arm_r": Vector3(46, 0, 0), "elbow_r": Vector3(60, 0, 0)}],
	],
	# Ergue a lâmina diante do rosto e a percorre com os olhos.
	"blade": [
		[0.0, "lin", {"torso": Vector3(-10, 10, 0), "head": Vector3(-14, 0, 0), "arm_r": Vector3(20, 0, 8), "elbow_r": Vector3(50, 0, 0),
			"sword": Vector3(-60, 0, 0), "arm_l": Vector3(4, 0, -10), "elbow_l": Vector3(14, 0, 0)}],
		[0.75, "io", {"torso": Vector3(2, 6, 0), "head": Vector3(4, -14, 0), "arm_r": Vector3(44, 8, 0), "elbow_r": Vector3(58, 0, 0),
			"sword": Vector3(-96, 0, 0)}],
		[1.3, "io", {"head": Vector3(18, -16, 0), "sword": Vector3(-96, 0, 0)}],
		[2.1, "io", {"head": Vector3(2, -14, 0), "arm_r": Vector3(46, 10, 0), "sword": Vector3(-96, 50, 0)}],
		[2.9, "io", {"torso": Vector3(4, 4, 0), "head": Vector3(2, -6, 0), "arm_r": Vector3(48, 10, 0), "sword": Vector3(-96, 56, 0)}],
	],
	# Arma de fogo na esquerda, erguida de lado; a direita a confere.
	"gun": [
		[0.0, "lin", {"torso": Vector3(-10, 0, 0), "head": Vector3(-18, 0, 0), "arm_l": Vector3(20, 0, -6), "elbow_l": Vector3(60, 0, 0),
			"arm_r": Vector3(4, 0, 10), "elbow_r": Vector3(20, 0, 0)}],
		[0.7, "io", {"torso": Vector3(0, 6, 0), "head": Vector3(-14, 8, 0), "arm_l": Vector3(52, -30, 0), "elbow_l": Vector3(72, 0, 0)}],
		[1.3, "io", {"arm_l": Vector3(52, -30, 0), "elbow_l": Vector3(72, 0, 0), "arm_r": Vector3(44, 34, 0), "elbow_r": Vector3(92, 0, 0)}],
		[1.6, "io", {"arm_l": Vector3(54, -30, 0), "arm_r": Vector3(38, 34, 0), "elbow_r": Vector3(104, 0, 0)}],
		[2.2, "io", {"head": Vector3(0, 10, 0), "arm_l": Vector3(66, -22, 0), "elbow_l": Vector3(76, 0, 0), "arm_r": Vector3(8, 0, 10), "elbow_r": Vector3(24, 0, 0)}],
		[2.9, "io", {"head": Vector3(4, 8, 0), "arm_l": Vector3(68, -22, 0)}],
	],
	# Item pequeno na mão esquerda, à altura dos olhos.
	"hold": [
		[0.0, "lin", {"torso": Vector3(-12, 0, 0), "head": Vector3(-20, 0, 0), "arm_l": Vector3(20, 0, -6), "elbow_l": Vector3(60, 0, 0),
			"arm_r": Vector3(4, 0, 10), "elbow_r": Vector3(16, 0, 0)}],
		[0.8, "io", {"torso": Vector3(0, 4, 0), "head": Vector3(-8, 22, 0), "arm_l": Vector3(44, 24, 0), "elbow_l": Vector3(74, 0, 0)}],
		[1.9, "io", {"head": Vector3(-4, 24, 0), "arm_l": Vector3(47, 24, 0), "elbow_l": Vector3(77, 0, 0)}],
		[2.9, "io", {"head": Vector3(2, 14, 0), "arm_l": Vector3(45, 26, 0), "elbow_l": Vector3(80, 0, 0)}],
	],
	# Passa os braços pelas mangas; o corte entra no meio do gesto.
	"coat_on": [
		[0.45, "io", {"torso": Vector3(-14, 0, 0), "head": Vector3(-16, 0, 0), "arm_r": Vector3(-46, 0, 30), "arm_l": Vector3(-46, 0, -30),
			"elbow_r": Vector3(40, 0, 0), "elbow_l": Vector3(40, 0, 0)}],
		[1.0, "io", {"torso": Vector3(8, 0, 0), "head": Vector3(-6, 0, 0), "arm_r": Vector3(30, 0, 70), "arm_l": Vector3(30, 0, -70),
			"elbow_r": Vector3(60, 0, 0), "elbow_l": Vector3(60, 0, 0)}],
		[1.25, "in", {"torso": Vector3(4, 0, 0), "arm_r": Vector3(70, 0, 40), "arm_l": Vector3(70, 0, -40)}],
	],
	# Ajeita a gola com as duas mãos e ergue o rosto.
	"coat": [
		[0.0, "lin", {"torso": Vector3(4, 0, 0), "head": Vector3(-20, 0, 0), "arm_r": Vector3(64, 0, 34), "elbow_r": Vector3(80, 0, 0),
			"arm_l": Vector3(64, 0, -34), "elbow_l": Vector3(80, 0, 0)}],
		[0.45, "out", {"torso": Vector3(-4, 0, 0), "head": Vector3(-22, 0, 0), "arm_r": Vector3(44, 26, 0), "elbow_r": Vector3(112, 0, 0),
			"arm_l": Vector3(44, -26, 0), "elbow_l": Vector3(112, 0, 0)}],
		[0.8, "io", {"torso": Vector3(-6, 0, 0), "arm_r": Vector3(34, 28, 0), "arm_l": Vector3(34, -28, 0)}],
		[1.1, "io", {"torso": Vector3(-2, 0, 0), "arm_r": Vector3(44, 26, 0), "arm_l": Vector3(44, -26, 0)}],
		[1.8, "io", {"torso": Vector3(4, 0, 0), "head": Vector3(6, -8, 0), "arm_r": Vector3(6, 0, 12), "elbow_r": Vector3(16, 0, 0),
			"arm_l": Vector3(6, 0, -12), "elbow_l": Vector3(16, 0, 0)}],
		[2.9, "lin", {"head": Vector3(8, -10, 0)}],
	],
	# Baixa a cabeça e leva as mãos a ela.
	"hat_on": [
		[0.55, "io", {"torso": Vector3(-16, 0, 0), "head": Vector3(-30, 0, 0), "arm_r": Vector3(70, 10, 0), "elbow_r": Vector3(70, 0, 0),
			"arm_l": Vector3(70, -10, 0), "elbow_l": Vector3(70, 0, 0)}],
		[1.25, "io", {"torso": Vector3(-14, 0, 0), "head": Vector3(-34, 0, 0), "arm_r": Vector3(126, 14, 0), "elbow_r": Vector3(98, 0, 0),
			"arm_l": Vector3(126, -14, 0), "elbow_l": Vector3(98, 0, 0)}],
	],
	# Mão na aba, rosto escondido; depois ele ergue os olhos.
	"hat": [
		[0.0, "lin", {"torso": Vector3(-10, 0, 0), "head": Vector3(-36, 0, 0), "arm_r": Vector3(118, 22, 0), "elbow_r": Vector3(92, 0, 0),
			"arm_l": Vector3(8, 0, -10), "elbow_l": Vector3(16, 0, 0)}],
		[0.9, "lin", {"head": Vector3(-34, 0, 0), "arm_r": Vector3(118, 22, 0), "elbow_r": Vector3(92, 0, 0)}],
		[1.7, "io", {"torso": Vector3(2, 0, 0), "head": Vector3(8, -6, 0), "arm_r": Vector3(112, 30, 0), "elbow_r": Vector3(80, 0, 0)}],
		[2.3, "io", {"arm_r": Vector3(8, 0, 12), "elbow_r": Vector3(18, 0, 0)}],
		[2.9, "lin", {"head": Vector3(10, -6, 0)}],
	],
}

## Desligada nos testes que não são sobre ela.
static var enabled := true

var player: Player
var hud: Hud
var id := ""
## Modelo do item no cenário; vazio nas armaduras.
var source: Node3D
## 0 até o primeiro plano, 1 no segundo.
var shot := -1
var time := 0.0

var _data := {}
var _pose := {}
var _rig: CameraRig
var _rig_before := Transform3D.IDENTITY
var _near_before := 1.0
var _yaw_before := 0.0
var _gun_before := false
var _source_at := Transform3D.IDENTITY
## Item pequeno na mão.
var _held: Node3D
var _light := OmniLight3D.new()
var _spot := Node3D.new()
var _bars: Bars
var _axes := Basis.IDENTITY
var _focus := Vector3.ZERO
var _texel := 0.01
var _clear := CLEAR_MOST
var _closing := false
var _hidden: Array[Ghoul] = []


## Para o jogo e começa. Chamar com Matteo livre (Player.State.MOVE) e no chão.
func play() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_data = SCENES[id]
	_pose = POSES[_data.pose]
	_rig = player.camera_rig
	_rig_before = _rig.global_transform
	_near_before = _rig.camera.near
	add_child(_spot)
	if source:
		_source_at = source.global_transform
		_step_closer()
	_yaw_before = player.model.rotation.y
	_light.light_color = Color(1, 0.85, 0.6)
	_light.omni_range = 2.6
	_light.light_energy = 0.0
	add_child(_light)
	player.velocity = Vector3.ZERO
	player.model.process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	if hud:
		hud.hide()
		_bars = Bars.new()
		_bars.hud = hud
		_bars.line = _data.line
		_bars.process_mode = Node.PROCESS_MODE_ALWAYS
		hud.get_parent().add_child(_bars)
	_start_take()


func _worn() -> bool:
	return _data.pose in ["coat", "hat"]


func _physics_process(delta: float) -> void:
	if _closing:
		return
	time += delta
	player.model.clear_flash(delta)
	player.model.advance(delta, Vector3.ZERO)
	if _held:
		_hold_item()
	if time > SKIP_AFTER or shot > 0:
		for action: String in SKIP_ACTIONS:
			if Input.is_action_just_pressed(action):
				_close()
				return
	if shot == 0:
		if source and source.visible and time >= GRAB:
			_grab()
		if time >= TAKE_TIME:
			_start_show()
	elif time >= SHOW_TIME:
		_close()


func _process(_delta: float) -> void:
	if shot < 0 or _closing:
		return
	var length := TAKE_TIME if shot == 0 else SHOW_TIME
	# A câmera desliza devagar, de pixel em pixel.
	var drift := (time / length - 0.5) * (0.16 if shot == 0 else 0.12)
	_place(_focus + _axes.x * drift)
	if shot == 1:
		_light.light_energy = 1.6 * smoothstep(0.1, 0.9, time)
	if _bars:
		_bars.shade = 1.0 - smoothstep(0.0, FADE, time) if shot == 0 else smoothstep(length - FADE, length, time)
		_bars.shown = smoothstep(0.35, 0.8, time) if shot == 1 else 0.0


# --- Planos ---

## De lado: Matteo alcança o item, ou veste a armadura.
func _start_take() -> void:
	shot = 0
	time = 0.0
	var toward := player.facing()
	if source:
		toward = player.flat_to(_center(source))
		player.face(toward)
	var iso := _rig_before.basis.get_euler().y
	# Dos dois lados possíveis, o que dá para a câmera do jogo.
	var yaw := atan2(-toward.x, -toward.z) + deg_to_rad(115.0)
	if cos(yaw + deg_to_rad(130.0) - iso) > cos(yaw - iso):
		yaw += deg_to_rad(130.0)
	yaw = _open_yaw(yaw)
	var low := source != null and _center(source).y - player.global_position.y < LOW
	_hide_hands()
	if _worn():
		yaw = _open_yaw(iso)
		player.face(Vector3.BACK.rotated(Vector3.UP, yaw + deg_to_rad(-50.0)))
		player.model.play(CLIPS[_data.pose + "_on"])
		player.model.body.set_armor(player.armor - 1)
		_frame(yaw, 4.0, 0.0135, 1.1)
	else:
		var clip: Array = CLIPS["kneel" if low else "reach"]
		player.model.play(clip if _data.pose.ends_with("blade") else PoseAnimator.mirrored(clip))
		_frame(yaw, -14.0, 0.0145, 0.8 if low else 1.1)
		_focus += toward * 0.5
	Sfx.play(_sound_spot(player.global_position), "esquiva" if _worn() else "aparar_gesto", -8.0)


## De frente e mais perto: ele examina o que pegou.
func _start_show() -> void:
	shot = 1
	time = 0.0
	if source and source.visible:
		_grab()
	var yaw := _open_yaw(_rig_before.basis.get_euler().y)
	player.face(Vector3.BACK.rotated(Vector3.UP, yaw + deg_to_rad(_pose.turn)))
	player.model.play(CLIPS[_data.pose.trim_prefix("long_")])
	if _worn():
		player.model.body.set_armor(player.armor)
	match _data.pose:
		"blade", "long_blade": player._melee_mount.show()
		"gun", "long_gun": player._gun_mount.show()
		"hold": _make_held()
	_frame(yaw, _pose.pitch, _pose.texel, _pose.height)
	_light.global_position = player.global_position + _axes.z * 1.1 + _axes.x * 0.5 + Vector3.UP * 1.9
	Sfx.play(_sound_spot(player.global_position), "cura_efeito" if _worn() else "item")


func _grab() -> void:
	source.hide()
	var at := _center(source)
	Fx.burst(self, at, Fx.SPARK, 7, 1.4, Vector3.UP, 0.025, 0.5)
	Sfx.play(_sound_spot(at), "troca_arma")


func _close() -> void:
	_closing = true
	if source:
		source.hide()
		source.global_transform = _source_at
	if _held:
		_held.queue_free()
		_held = null
	_light.hide()
	for ghoul in _hidden:
		ghoul.show()
	var model := player.model
	model.stop()
	model.rotation.y = _yaw_before
	model.process_mode = Node.PROCESS_MODE_INHERIT
	if _worn():
		model.body.set_armor(player.armor)
	player._update_hands()
	player.reset_physics_interpolation()
	_rig.global_transform = _rig_before
	_rig.camera.near = _near_before
	_rig.set_view_height(_rig.get_viewport().size.y)
	_rig.snap_to_target()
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

## O ângulo mais perto do ideal sem parede entre a câmera e Matteo; guarda em _clear até onde há vista.
func _open_yaw(ideal: float) -> float:
	var best := ideal
	var best_score := -INF
	for swing: float in SWINGS:
		var yaw := ideal + deg_to_rad(swing)
		var view := Vector3.BACK.rotated(Vector3.UP, yaw)
		var open := CLEAR_MOST
		for aside: float in [-1.0, -0.5, 0.0, 0.5, 1.0]:
			open = minf(open, _free_path(view, view.cross(Vector3.UP) * aside * (2.4 if shot == 0 else 1.6)))
		var score := minf(open, 4.0) - absf(swing) / 40.0
		if score > best_score:
			best_score = score
			best = yaw
			_clear = clampf(open - 0.15, CLEAR_LEAST, CLEAR_MOST)
	return best


func _free_path(view: Vector3, aside: Vector3) -> float:
	# Raios paralelos, como os da câmera. Do outro lado de uma parede não há o que tampar.
	var from := player.global_position + Vector3.UP * 1.3 + aside
	var query := PhysicsRayQueryParameters3D.create(from, from + view * CLEAR_MOST, Fighter.WALLS)
	var found := player.get_world_3d().direct_space_state.intersect_ray(query)
	return absf((found.position - from).dot(view)) if found else CLEAR_MOST


func _frame(yaw: float, pitch: float, texel: float, height: float) -> void:
	_axes = Basis.from_euler(Vector3(deg_to_rad(pitch), yaw, 0))
	_texel = texel
	_focus = player.global_position + Vector3.UP * height
	_place(_focus)
	# Inimigo entre a câmera e Matteo sai de quadro.
	for ghoul: Ghoul in _hidden:
		ghoul.show()
	_hidden.clear()
	for ghoul: Ghoul in get_tree().get_nodes_in_group("ghouls"):
		if ghoul.visible and player.flat_to(ghoul.global_position).dot(_axes.z) > -0.2:
			ghoul.hide()
			_hidden.append(ghoul)


func _place(focus: Vector3) -> void:
	var at := CameraRig.to_pixels(focus, _axes, _texel).round() * _texel
	_rig.global_transform = Transform3D(_axes, _axes.x * at.x + _axes.y * at.y + _axes.z * focus.dot(_axes.z))
	_rig.camera.size = _rig.get_viewport().size.y * _texel
	_rig.camera.near = _rig.distance - _clear
	get_tree().call_group(&"pixel_snapped", &"snap_to_pixels", _axes, _texel)


# --- Item ---

## Chega à distância do braço, sem atravessar nada.
func _step_closer() -> void:
	var offset := player.flat_to(_center(source))
	if offset.length() > ARM:
		player.move_and_collide(offset.normalized() * (offset.length() - ARM))
		player.reset_physics_interpolation()
	source.show()


func _hide_hands() -> void:
	player._melee_mount.hide()
	player._gun_mount.hide()


func _make_held() -> void:
	_held = Node3D.new()
	var copy: Node3D = source.duplicate()
	copy.show()
	_held.add_child(copy)
	player.model.add_child(_held)
	copy.transform = Transform3D(source.transform.basis)
	var box := _bounds(copy)
	# Do tamanho de algo que cabe na mão, com a parte mais longa em pé.
	var longest := box.size[box.size.max_axis_index()]
	var turn := Basis(Vector3.RIGHT, -PI / 2) if box.size.max_axis_index() == Vector3.AXIS_Z else Basis.IDENTITY
	copy.transform = Transform3D(turn.scaled(Vector3.ONE * minf(1.0, 0.34 / longest)), Vector3.ZERO) \
		* Transform3D(Basis.IDENTITY, -box.get_center()) * copy.transform
	for lamp: Light3D in copy.find_children("*", "Light3D", true, false):
		lamp.hide()
	_hold_item()


func _hold_item() -> void:
	# Em pé, acima da palma, virado para a câmera.
	_held.position = player.model.hand_transform("l").origin + Vector3(0, 0.14, -0.05)
	_held.rotation.y = PI + 0.5 * sin(time * 1.3)


func _center(item: Node3D) -> Vector3:
	return item.global_transform * _bounds(item, false).get_center()


## Caixa das malhas de um item: nos eixos do pai, ou nos dele.
func _bounds(item: Node3D, in_parent := true) -> AABB:
	var base := item.global_transform.affine_inverse()
	if in_parent:
		base = (item.get_parent() as Node3D).global_transform.affine_inverse()
	var box := AABB()
	for mesh: MeshInstance3D in item.find_children("*", "MeshInstance3D", true, false):
		var part: AABB = base * mesh.global_transform * mesh.get_aabb()
		box = box.merge(part) if box.size else part
	return box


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
		var skip := tr("pular")
		width = hud.text_font.get_string_size(skip, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.TEXT_SIZE).x
		var key := Rect2(floorf(size.x - width - 24), 7, 11, 11)
		draw_rect(key, Color(Hud.MUTED, 0.6))
		_write(key.position + Vector2(3, 9), "E", Hud.INK)
		_write(key.position + Vector2(15, 9), skip, Hud.MUTED)
		if shade > 0.0:
			draw_rect(Rect2(Vector2.ZERO, size), Color(Hud.INK, ceilf(shade * 5.0) / 5.0))

	func _write(at: Vector2, words: String, color: Color) -> void:
		draw_string(hud.text_font, at.floor(), words, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.TEXT_SIZE, color)
