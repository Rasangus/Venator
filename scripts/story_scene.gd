class_name StoryScene
extends Cutscene
## Cenas da história, feitas com os personagens e o cenário da fase. Quem as toca é Stage.show_scene.
## Nenhuma usa um ponto fixo do mapa: partem de onde Matteo e o chefe estão.

## Cada cena é uma lista de planos. Em cada plano:
## who = quem aparece, "matteo" ou "chefe"; both = o outro também; time = duração;
## line = a frase, em português, com tradução em translations/en.po, e until = quando ela some, se antes do fim;
## yaw = de onde a câmera olha, em graus a partir da frente dele (180 = pelas costas); pitch = inclinação;
## texel = metros por pixel; height = altura do foco, em metros; drift = quanto a câmera desliza;
## clip = movimento, de CLIPS ou dos golpes do chefe; walk = anda para a frente, em m/s;
## human = pose de Stefan em forma humana, de CLIPS ou StefanMoves.CLIPS, e turned = quanto ele está virado, em graus;
## sounds = [[segundo, som, volume]]; shake = [segundo, força]; cue = [segundo, método desta classe].
const SCENES := {
	"abertura": [
		{"who": "matteo", "time": 4.6, "line": "A cidade está dominada pela praga.", "yaw": 155.0, "pitch": -24.0, "texel": 0.027,
			"height": 1.3, "drift": 0.4, "walk": 1.3},
		{"who": "matteo", "time": 3.4, "line": "Preciso derrotar o responsável por isso", "yaw": -50.0, "pitch": -4.0, "texel": 0.0105, "height": 1.4,
			"drift": 0.12, "clip": "look_up"},
		{"who": "matteo", "time": 3.4, "line": "antes do nascer do sol.", "yaw": 50.0, "pitch": -6.0, "texel": 0.0135, "height": 1.35,
			"drift": -0.14, "clip": "draw", "sounds": [[0.45, "aparar_gesto", 0.0]]},
	],
	"matriarca": [
		{"who": "chefe", "both": true, "time": 4.0, "yaw": 20.0, "pitch": -8.0, "texel": 0.045, "height": 3.2, "drift": 0.4, "clip": "rise",
			"sounds": [[0.1, "queda_agua", 0.0], [0.75, "acerto_pesado", 2.0], [0.95, "acerto_pesado", 2.0], [1.9, "matriarca_grito", 3.0]], "shake": [1.95, 1.0]},
		{"who": "matteo", "time": 2.2, "yaw": 28.0, "pitch": -4.0, "texel": 0.0115, "height": 1.45,
			"drift": -0.12, "clip": "draw", "sounds": [[0.45, "aparar_gesto", 0.0]]},
	],
	"linden": [
		{"who": "chefe", "both": true, "time": 2.6, "yaw": 105.0, "pitch": -26.0, "texel": 0.046, "height": 1.0, "drift": 0.4, "walk": 1.0},
		{"who": "chefe", "time": 4.0, "line": "Está na hora do caçador virar a presa.", "yaw": 24.0, "pitch": -2.0, "texel": 0.0125, "height": 1.45,
			"drift": 0.12, "clip": "present", "sounds": [[0.8, "recarga_acerto", 2.0]]},
		{"who": "matteo", "time": 2.0, "yaw": 28.0, "pitch": -4.0, "texel": 0.0115, "height": 1.45,
			"drift": -0.12, "clip": "draw", "sounds": [[0.45, "aparar_gesto", 0.0]]},
	],
	"lobisomem": [
		{"who": "matteo", "both": true, "time": 3.4, "line": "Stefan, sou eu, Matteo, seu amigo.", "yaw": 105.0, "pitch": -26.0, "texel": 0.04, "height": 1.0,
			"drift": 0.4, "human": "stand", "turned": 180.0},
		{"who": "chefe", "time": 3.4, "line": "Fuja, doutor, enquanto ainda dá tempo.", "yaw": 58.0, "pitch": -4.0, "texel": 0.0118, "height": 1.4,
			"drift": 0.1, "human": "reach"},
		{"who": "matteo", "time": 3.8, "line": "Calma, Stefan, eu posso te ajudar. O que houve?", "yaw": -32.0, "pitch": -4.0, "texel": 0.0115, "height": 1.45,
			"drift": -0.12, "clip": "calm"},
		{"who": "chefe", "time": 3.4, "line": "A lua, doutor. Eu estou contaminado.", "yaw": 24.0, "pitch": -2.0, "texel": 0.0105, "height": 1.45,
			"drift": 0.1, "human": "moon"},
		{"who": "chefe", "time": 5.0, "line": "Argh!", "until": 2.6, "yaw": 22.0, "pitch": 4.0, "texel": 0.017, "height": 1.4, "drift": 0.1, "human": "change",
			"sounds": [[0.3, "lobisomem_rosnado", -4.0], [2.8, "lobisomem_uivo", 3.0]], "shake": [2.6, 1.0], "cue": [2.6, "_turn_beast"]},
	],
	"lobisomem_fim": [
		{"who": "chefe", "time": 2.6, "yaw": 24.0, "pitch": -8.0, "texel": 0.0105, "height": 0.85, "drift": 0.1, "human": "fallen"},
		{"who": "chefe", "time": 3.0, "line": "Sinto muito, meu amigo.", "yaw": 24.0, "pitch": -24.0, "texel": 0.015, "height": 0.5, "drift": 0.0, "human": "die"},
		{"who": "matteo", "time": 3.6, "line": "Não pude salvá-lo, mas vou te vingar.", "yaw": 25.0, "pitch": -4.0, "texel": 0.0095, "height": 1.45,
			"drift": 0.12, "clip": "bow_head"},
	],
	"jonathan": [
		{"who": "chefe", "both": true, "time": 2.2, "yaw": 105.0, "pitch": -26.0, "texel": 0.04, "height": 1.0, "drift": 0.4, "clip": "stand"},
		{"who": "chefe", "time": 4.0, "line": "Desista, Matteo. Você nunca vai conseguir me vencer.", "yaw": 24.0, "pitch": -2.0, "texel": 0.0115, "height": 1.45,
			"drift": 0.12, "clip": "greet", "sounds": [[0.7, "feitico", 0.0]], "cue": [0.9, "_light_hand"]},
		{"who": "matteo", "time": 4.0, "line": "Enquanto Deus estiver comigo, o mal nunca prevalecerá.", "yaw": -30.0, "pitch": -4.0, "texel": 0.0115, "height": 1.45,
			"drift": 0.12, "clip": "swear"},
		{"who": "chefe", "time": 3.8, "line": "Existem poderes muito mais fortes do que seu deus.", "yaw": -26.0, "pitch": 2.0, "texel": 0.0098, "height": 1.5,
			"drift": -0.1, "clip": "stand"},
		{"who": "matteo", "time": 4.0, "line": "A Ordem nunca deveria ter confiado em você, traidor.", "yaw": 28.0, "pitch": -4.0, "texel": 0.0115, "height": 1.45,
			"drift": -0.12, "clip": "draw", "sounds": [[0.45, "aparar_gesto", 0.0]]},
	],
	"jonathan_furia": [
		{"who": "chefe", "time": 4.0, "line": "Haec pugna nunc finitur.", "yaw": 15.0, "pitch": -6.0, "texel": 0.023, "height": 2.0, "drift": 0.0, "clip": "transform",
			"sounds": [[0.1, "feitico", 2.0]], "shake": [1.4, 1.0], "cue": [1.4, "_take_off"]},
	],
	"jonathan_fim": [
		{"who": "matteo", "both": true, "time": 3.4, "line": "Você escolheu trair a Ordem,", "yaw": 105.0, "pitch": -30.0, "texel": 0.04, "height": 0.8, "drift": 0.3, "clip": "bow_head"},
		{"who": "matteo", "time": 3.8, "line": "e aonde isso te levou, Jonathan?", "yaw": 25.0, "pitch": -4.0, "texel": 0.0095, "height": 1.45, "drift": 0.12, "clip": "bow_head"},
	],
	"vampiro": [
		{"who": "matteo", "both": true, "time": 2.4, "yaw": 105.0, "pitch": -26.0, "texel": 0.04, "height": 1.0, "drift": 0.4},
		{"who": "chefe", "time": 4.6, "line": "A Igreja ainda manda padres para fazer seu trabalho sujo?", "yaw": -18.0, "pitch": -2.0, "texel": 0.012, "height": 1.4, "drift": 0.12, "clip": "bow"},
		{"who": "matteo", "time": 3.8, "line": "Lorde Dietrich, São Miguel não precisa de convite.", "yaw": 28.0, "pitch": -4.0, "texel": 0.0115, "height": 1.45,
			"drift": -0.12, "clip": "draw", "sounds": [[0.45, "aparar_gesto", 0.0]]},
		{"who": "chefe", "time": 1.5, "yaw": -25.0, "pitch": 4.0, "texel": 0.0155, "height": 1.3, "drift": 0.1, "clip": "ready",
			"sounds": [[0.15, "vampiro_sopro", 0.0]]},
	],
	"vampiro_furia": [
		{"who": "chefe", "time": 2.6, "line": "Chega de modos.", "yaw": 30.0, "pitch": -10.0, "texel": 0.011, "height": 1.05, "drift": 0.1, "clip": "broken",
			"sounds": [[0.2, "vampiro_sopro", 0.0]]},
		{"who": "chefe", "time": 2.9, "yaw": 0.0, "pitch": 4.0, "texel": 0.021, "height": 1.7, "drift": 0.0, "clip": "transform",
			"sounds": [[1.45, "vampiro_grito", 3.0]], "shake": [1.45, 1.0], "cue": [1.45, "_open_wings"]},
	],
	"final": [
		{"who": "matteo", "time": 4.4, "line": "Dietrich foi derrotado e a praga foi exterminada.", "yaw": 165.0, "pitch": -20.0, "texel": 0.028, "height": 1.3, "drift": 0.3, "walk": 1.2},
		{"who": "matteo", "time": 4.6, "line": "A cidade pertence aos vivos mais uma vez.", "yaw": 22.0, "pitch": -4.0, "texel": 0.007, "height": 1.72, "drift": 0.12, "clip": "rest"},
	],
}

const CLIPS := {
	# Cabeça baixa; ergue o rosto devagar.
	"look_up": [
		[0.0, "lin", {"torso": Vector3(-8, 0, 0), "head": Vector3(-30, 0, 0), "arm_r": Vector3(6, 0, 10), "elbow_r": Vector3(16, 0, 0),
			"arm_l": Vector3(6, 0, -10), "elbow_l": Vector3(16, 0, 0), "sword": Vector3(-80, 0, 0)}],
		[0.5, "lin", {"head": Vector3(-30, 0, 0)}],
		[1.4, "io", {"torso": Vector3(2, 0, 0), "head": Vector3(4, 8, 0)}],
		[3.4, "lin", {"head": Vector3(6, 10, 0)}],
	],
	# Estende a mão esquerda aberta, com a arma baixa.
	"calm": [
		[0.0, "lin", {"torso": Vector3(-4, 0, 0), "head": Vector3(0, 0, 0), "arm_r": Vector3(2, 0, 12), "elbow_r": Vector3(10, 0, 0),
			"arm_l": Vector3(14, 0, -10), "elbow_l": Vector3(30, 0, 0), "sword": Vector3(-5, 0, 0)}],
		[0.8, "io", {"torso": Vector3(-8, -10, 0), "head": Vector3(4, 8, 0), "arm_l": Vector3(64, 0, -8), "elbow_l": Vector3(22, 0, 0)}],
		[2.2, "io", {"arm_l": Vector3(56, 0, -6), "elbow_l": Vector3(30, 0, 0)}],
		[3.8, "lin", {"torso": Vector3(-9, -10, 0), "arm_l": Vector3(58, 0, -6)}],
	],
	# Stefan: mão no peito; ergue os olhos para a lua.
	"moon": [
		[0.0, "lin", {"torso": Vector3(-14, 0, 0), "head": Vector3(-16, 0, 0), "arm_r": Vector3(44, 34, 0), "elbow_r": Vector3(100, 0, 0),
			"arm_l": Vector3(6, 0, -10), "elbow_l": Vector3(20, 0, 0)}],
		[0.9, "io", {"torso": Vector3(4, 0, 0), "head": Vector3(26, 12, 0)}],
		[2.0, "lin", {"head": Vector3(28, 12, 0)}],
		[3.0, "io", {"torso": Vector3(-20, 0, 0), "head": Vector3(-14, 0, 0), "arm_r": Vector3(50, 34, 0)}],
	],
	# Leva a mão ao peito e ergue o rosto.
	"swear": [
		[0.0, "lin", {"torso": Vector3(-4, 0, 0), "head": Vector3(-8, 0, 0), "arm_r": Vector3(6, 0, 10), "elbow_r": Vector3(16, 0, 0),
			"arm_l": Vector3(6, 0, -10), "elbow_l": Vector3(16, 0, 0), "sword": Vector3(-60, 0, 0)}],
		[1.0, "io", {"torso": Vector3(-2, 0, 0), "head": Vector3(2, 0, 0), "arm_l": Vector3(40, 30, 0), "elbow_l": Vector3(104, 0, 0)}],
		[4.0, "lin", {"torso": Vector3(2, 0, 0), "head": Vector3(8, 0, 0), "arm_l": Vector3(40, 30, 0)}],
	],
	# Olha para o chão e baixa a cabeça.
	"bow_head": [
		[0.0, "lin", {"torso": Vector3(-4, 0, 0), "head": Vector3(-8, 0, 0), "arm_r": Vector3(6, 0, 10), "elbow_r": Vector3(16, 0, 0),
			"arm_l": Vector3(6, 0, -10), "elbow_l": Vector3(16, 0, 0), "sword": Vector3(-60, 0, 0)}],
		[0.5, "lin", {"head": Vector3(-10, 0, 0)}],
		[1.7, "io", {"torso": Vector3(-14, 0, 0), "head": Vector3(-26, 0, 0), "arm_l": Vector3(40, 30, 0), "elbow_l": Vector3(104, 0, 0)}],
		[3.4, "lin", {"torso": Vector3(-15, 0, 0), "head": Vector3(-28, 0, 0)}],
	],
	# Ergue a arma à frente do corpo e fica em guarda.
	"draw": [
		[0.0, "lin", {"torso": Vector3(-6, -14, 0), "head": Vector3(-6, 10, 0), "arm_r": Vector3(4, 0, 10), "elbow_r": Vector3(14, 0, 0),
			"arm_l": Vector3(8, 0, -10), "elbow_l": Vector3(20, 0, 0), "sword": Vector3(-70, 0, 0)}],
		[0.4, "lin", {"torso": Vector3(-6, -18, 0)}],
		[0.9, "out", {"torso": Vector3(-2, 10, 0), "head": Vector3(2, -6, 0), "arm_r": Vector3(40, 4, 0), "elbow_r": Vector3(54, 0, 0), "sword": Vector3(-92, 0, -14)}],
		[3.4, "lin", {"torso": Vector3(0, 12, 0), "head": Vector3(4, -8, 0), "arm_r": Vector3(42, 4, 0)}],
	],
	# Vampiro: mesura com a mão no peito e a capa aberta, sem tirar os olhos de Matteo.
	"bow": [
		[0.0, "lin", {"torso": Vector3(4, 0, 0), "head": Vector3(6, 0, 0), "arm_l": Vector3(4, 0, -10), "elbow_l": Vector3(14, 0, 0),
			"arm_r": Vector3(6, 0, 12), "elbow_r": Vector3(14, 0, 0), "cape": Vector3(0, 0, 0)}],
		[0.5, "lin", {"torso": Vector3(4, 0, 0)}],
		[1.4, "io", {"torso": Vector3(-30, 10, 0), "head": Vector3(26, -8, 0), "arm_l": Vector3(44, -34, 0), "elbow_l": Vector3(96, 0, 0),
			"arm_r": Vector3(-20, 0, 44), "elbow_r": Vector3(20, 0, 0), "cape": Vector3(14, 0, 34)}],
		[2.2, "lin", {"torso": Vector3(-32, 10, 0)}],
		[3.1, "io", {"torso": Vector3(4, 0, 0), "head": Vector3(8, 0, 0), "arm_l": Vector3(4, 0, -12), "elbow_l": Vector3(16, 0, 0), "arm_r": Vector3(8, 0, 14), "cape": Vector3(4, 0, 0)}],
	],
	# Vampiro: aponta o sabre.
	"ready": [
		[0.0, "lin", {"torso": Vector3(0, -30, 0), "head": Vector3(0, 24, 0), "arm_r": Vector3(10, 0, 20), "elbow_r": Vector3(30, 0, 0), "sword": Vector3(-90, 0, 0), "cape": Vector3(0, 0, 0)}],
		[0.5, "out", {"torso": Vector3(-6, 24, 0), "head": Vector3(6, -20, 0), "arm_r": Vector3(84, 20, 0), "elbow_r": Vector3(6, 0, 0), "sword": Vector3(-170, 0, 0),
			"arm_l": Vector3(-30, 0, -30), "elbow_l": Vector3(40, 0, 0), "cape": Vector3(36, 0, 20)}],
		[1.5, "lin", {"torso": Vector3(-6, 26, 0), "cape": Vector3(10, 0, 8)}],
	],
	# Baixa a arma, respira e ergue o rosto para o sol.
	"rest": [
		[0.0, "lin", {"torso": Vector3(-10, 0, 0), "head": Vector3(-26, 0, 0), "arm_r": Vector3(4, 0, 8), "elbow_r": Vector3(10, 0, 0),
			"arm_l": Vector3(4, 0, -8), "elbow_l": Vector3(10, 0, 0), "sword": Vector3(-60, 0, 0)}],
		[1.2, "io", {"torso": Vector3(-14, 0, 0), "head": Vector3(-28, 0, 0)}],
		[2.6, "io", {"torso": Vector3(6, 0, 0), "head": Vector3(16, 10, 0)}],
		[4.2, "lin", {"torso": Vector3(4, 0, 0), "head": Vector3(18, 12, 0)}],
	],
}

## Cenas que terminam no escuro, porque a fase acaba com elas.
const ENDS_DARK := ["final"]
const DARK_FADE := 1.0

var id := ""
var boss: Boss
## O chefe, quando é ele.
var stefan: Werewolf

var _shots: Array = []
var _shot := {}
var _index := -1
var _played := 0
var _shaken := false
var _cued := false
var _homes := {}


func play() -> void:
	_shots = SCENES[id]
	# O que ele fazia ao começar a cena fica para trás.
	player._buffer = ""
	player._set_lock(null)
	player._enter(Player.State.MOVE)
	var actors: Array[Fighter] = [player]
	if _lies_dead():
		player.face(player.flat_to(boss.global_position))
	elif boss:
		actors.append(boss)
		stefan = boss as Werewolf
		boss.face(boss.flat_to(player.global_position))
		player.face(player.flat_to(boss.global_position))
		# O grito de quando ele desperta; a cena tem o dela.
		for sound: Node in boss.get_parent().find_children("*", "AudioStreamPlayer3D", false, false):
			sound.queue_free()
	for actor in actors:
		_homes[actor] = actor.global_position
	_begin(actors)
	_next_shot()


## Chefe vencido que fica no chão como caiu; Stefan volta a ser homem e ainda atua.
func _lies_dead() -> bool:
	return boss and boss.is_gone() and not boss is Werewolf


func _next_shot() -> void:
	_index += 1
	if _index >= _shots.size():
		_close()
		return
	_shot = _shots[_index]
	time = 0.0
	_played = 0
	_shaken = false
	_cued = false
	var who: Fighter = player if _shot.who == "matteo" else boss
	for actor in _actors:
		actor.velocity = Vector3.ZERO
		actor.global_position = _homes[actor]
		actor.visible = actor == who or _shot.get("both", false)
		actor.reset_physics_interpolation()
	if stefan and _shot.has("human"):
		stefan.show_human(CLIPS.get(_shot.human, StefanMoves.CLIPS.get(_shot.human)), deg_to_rad(_shot.get("turned", 0.0)))
		stefan.human.process_mode = Node.PROCESS_MODE_ALWAYS
	if _shot.has("clip"):
		who.model.play(CLIPS[_shot.clip] if CLIPS.has(_shot.clip) else boss._clips()[_shot.clip])
	else:
		who.model.stop()
	if _shot.has("walk"):
		who.velocity = who.facing() * _shot.walk
	var front := atan2(who.facing().x, who.facing().z)
	var yaw := _open_yaw(who.global_position, front + deg_to_rad(_shot.yaw), 108.0 * 1.78 * _shot.texel)
	# O foco vai à frente de quem anda, para ele atravessar o quadro.
	var center: Vector3 = who.global_position + who.velocity * _shot.time * 0.5
	if _shot.get("both", false):
		center = (player.global_position + boss.global_position) * 0.5
	_frame(center, yaw, _shot.pitch, _shot.texel, _shot.height)
	if _lies_dead() and _shot.get("both", false):
		boss.show()
	_light.global_position = who.global_position + _axes.z * 1.3 + _axes.x * 0.6 + Vector3.UP * 2.0
	if _bars:
		_bars.line = _shot.get("line", "")


func _physics_process(delta: float) -> void:
	if _closing:
		return
	_advance(delta)
	if stefan and stefan.human and stefan.human.visible:
		stefan.human.advance(delta, Vector3.ZERO)
	for actor in _actors:
		actor.global_position += actor.velocity * delta
	if _skipped():
		_close()
		return
	var who: Fighter = player if _shot.who == "matteo" else boss
	var sounds: Array = _shot.get("sounds", [])
	while _played < sounds.size() and time >= sounds[_played][0]:
		Sfx.play(_sound_spot(who.global_position), sounds[_played][1], sounds[_played][2], 0.03)
		_played += 1
	if _shot.has("cue") and not _cued and time >= _shot.cue[0]:
		_cued = true
		call(_shot.cue[1])
	if time >= _shot.time:
		_next_shot()


func _process(_delta: float) -> void:
	if _closing:
		return
	var along: float = time / _shot.time
	var focus: Vector3 = _focus + _axes.x * (along - 0.5) * _shot.drift
	if _shot.has("shake"):
		var left: float = maxf(0.0, 1.0 - (time - _shot.shake[0]) / 0.9) if time >= _shot.shake[0] else 0.0
		var reach: float = left * _shot.shake[1] * 4.0 * _texel
		focus += _axes.x * randf_range(-reach, reach) + _axes.y * randf_range(-reach, reach)
	_place(focus)
	_light.light_energy = 1.2 if _shot.texel < 0.03 else 0.0
	if _bars:
		var ending := DARK_FADE if id in ENDS_DARK else FADE
		var dark := 1.0 - smoothstep(0.0, FADE * 3.0, time) if _index == 0 else 0.0
		if _index == _shots.size() - 1:
			dark = maxf(dark, smoothstep(_shot.time - ending, _shot.time, time))
		_bars.shade = dark
		_bars.shown = smoothstep(0.25, 0.6, time) if time < _shot.get("until", INF) else 0.0


## Stefan some num jorro de sangue, e o lobisomem uiva no lugar dele.
func _turn_beast() -> void:
	stefan.show_beast()
	stefan.model.play(stefan._clips()["howl"])
	Fx.burst(self, boss.global_position + Vector3.UP * 1.1, Fx.BLOOD, 70, 7.0, Vector3.UP, 0.06, 0.9, 120.0)


## A capa do vampiro se abre e o sabre some.
func _open_wings() -> void:
	boss.model.sword.hide()
	Fx.burst(self, boss.global_position + Vector3.UP * 1.6, Fx.BLOOD, 60, 7.0, Vector3.UP, 0.05, 0.9, 120.0)


## Fogo-fátuo na mão erguida de Jonathan.
func _light_hand() -> void:
	var at := boss.global_position + Vector3.UP * 1.6 + boss.facing() * 0.35 + boss.facing().cross(Vector3.UP) * 0.35
	Fx.burst(self, at, HexBolt.GLOW, 24, 1.6, Vector3.UP, 0.035, 1.3, 60.0)
	Fx.light(self, at, HexBolt.GLOW, 3.0, 3.0, 1.6)


## Jonathan deixa o chão num redemoinho de folhas.
func _take_off() -> void:
	var jonathan: Warlock = boss
	jonathan.rise_burst(self)
	var rising := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	rising.tween_property(jonathan, "lift", jonathan.height, 0.9)


func _restore() -> void:
	for actor in _actors:
		actor.show()
		actor.global_position = _homes[actor]
	if stefan and id == "lobisomem_fim":
		stefan.rest_human()
	elif boss and not _lies_dead():
		if stefan:
			stefan.show_beast()
		boss.start_fighting()
	if hud and id in ENDS_DARK:
		hud.fade = 1.0
