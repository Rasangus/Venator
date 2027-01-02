class_name Hospital
extends Stage
## Hospital: saguão com a fogueira, enfermaria, corredor e sala de cirurgia com o revólver.
## O portão do pátio, onde o lobisomem espera, tem duas trancas. A oeste, isolamento e claustro levam ao gabinete
## de Matteo, diretor do hospital, onde ficou a chave reserva; a leste, o necrotério leva à capela, com a outra. Cada ramo volta por um atalho que só abre por dentro.

## Passando deste ponto, depois do pátio, a fase acaba.
const EXIT_Z := -73.0
## O refeitório, a oeste, também passa deste Z.
const EXIT_WIDTH := 4.0

## Trancas do portão do pátio: capela e diretor.
var keys := {}
var finished := false
var _stefan: Werewolf

@onready var _court_gate: Barrier = $Passagens/PortaoPatio
@onready var _ambush: Encounter = $Encontros/Emboscada
@onready var _chapel: Encounter = $Encontros/Capela
@onready var _office: Encounter = $Encontros/Diretor
@onready var _boss: Encounter = $Encontros/Lobisomem
@onready var _fog: FogWall = $Nevoa
@onready var _exit: Gate = $PortaoMansao


func _ready() -> void:
	super()
	if not Progress.restore(player):
		player.armor = 1
	$Revolver.used.connect(_on_revolver)
	$Besta.used.connect(find_gun.bind("besta", $Besta, "Besta", "Um virote mata qualquer ghoul"))
	$Chave.used.connect(_on_key.bind("capela"))
	$ChaveDiretor.used.connect(_on_key.bind("diretor"))
	$Frasco.used.connect(gain_vial.bind($Frasco))
	_court_gate.used.connect(_on_court_gate)
	for shortcut: Barrier in [$Passagens/Atalho, $Passagens/AtalhoDiretor, $Passagens/AtalhoLavanderia]:
		shortcut.used.connect(_on_shortcut.bind(shortcut))
	_boss.woken.connect(_on_boss_woken)
	_boss.cleared.connect(_on_boss_defeated)
	_hide_beast()


func start() -> void:
	super()
	if hud:
		hud.fade = 1.0
	_fade(0.0)


func _physics_process(delta: float) -> void:
	super(delta)
	if not finished and player.global_position.z < EXIT_Z and absf(player.global_position.x) < EXIT_WIDTH \
			and player.state != Player.State.DEAD and not busy:
		_finish()


func _on_revolver() -> void:
	player.guns_found.append("revolver")
	player.equip_gun("revolver")
	await show_item("revolver", $Revolver)
	notice("Revólver", "Seis tiros antes de recarregar", "revolver")
	hint([["F", "atirar", func() -> bool: return player.state == Player.State.SHOOT]], 15.0)
	_ambush.wake()


func _on_key(from: String) -> void:
	keys[from] = true
	(_chapel if from == "capela" else _office).wake()
	if from == "capela":
		await show_item("chave_patio", $Chave)
	else:
		await show_item("chave_diretor", $ChaveDiretor)
	var title := "Chave do pátio" if from == "capela" else "Chave do gabinete"
	if keys.size() == 2:
		_court_gate.label = "Abrir com as chaves"
		notice(title, "As duas trancas do pátio já podem ser abertas", "chave")
	else:
		notice(title, "O portão do pátio tem outra tranca", "chave")


func _on_court_gate() -> void:
	if keys.size() == 2:
		_court_gate.clear()
	elif keys.is_empty():
		_refuse("Duas trancas. Algo respira do outro lado")
	else:
		_refuse("Falta a chave do gabinete" if keys.has("capela") else "Falta a chave da capela")


# --- Chefe ---

## Até a cena em que ele se transforma, quem espera no pátio é Stefan em forma humana.
func _hide_beast() -> void:
	if Cutscene.enabled and not Progress.seen_scenes.has("lobisomem"):
		for stefan: Werewolf in _boss.ghouls:
			stefan.show_human(StefanMoves.CLIPS["stand"])


func _on_boss_woken() -> void:
	_fog.close()
	Music.play("lobisomem", 1.0)
	if hud:
		hud.boss = _boss.ghouls[0]
		hud.boss_name = "Stefan, tenente da guarda"
	_stefan = _boss.ghouls[0]
	show_scene("lobisomem", _stefan)


func _on_boss_defeated() -> void:
	_fog.open()
	_exit.open()
	if hud:
		hud.boss = null
	Music.play(music, 5.0)
	await show_scene("lobisomem_fim", _stefan)
	if player.armor < 2:
		player.armor = 2
		Tally.add_item("roupa")
		await show_item("chapeu")
		notice("Traje de caçador", "Matteo sofre 40% menos dano", "chapeu", 5.0)
	notice("O portão da floresta se abriu")


func _reset_encounters() -> void:
	super()
	_hide_beast()
	_fog.open()
	if hud:
		hud.boss = null


func _finish() -> void:
	finished = true
	busy = true
	player.controls_enabled = false
	await _fade(1.0)
	Progress.advance(player, Progress.FOREST)
