class_name Hospital
extends Stage
## Hospital: saguão com a fogueira, enfermaria, sala de cirurgia com o revólver e necrotério com a chave.
## Ela abre o pátio, onde o lobisomem espera. O portão do saguão, aberto por dentro, encurta o caminho até ele.

## Passando deste ponto, depois do pátio, a fase acaba.
const EXIT_Z := -73.0

var has_key := false
var finished := false

@onready var _court_gate: Barrier = $Passagens/PortaoPatio
@onready var _shortcut: Barrier = $Passagens/Atalho
@onready var _ambush: Encounter = $Encontros/Emboscada
@onready var _boss: Encounter = $Encontros/Lobisomem
@onready var _fog: FogWall = $Nevoa
@onready var _exit: Gate = $PortaoMansao


func _ready() -> void:
	super()
	if not Progress.restore(player):
		player.armor = 1
	$Revolver.used.connect(_on_revolver)
	$Chave.used.connect(_on_key)
	$Frasco.used.connect(_on_vial)
	_court_gate.used.connect(_on_court_gate)
	_shortcut.used.connect(_on_shortcut)
	_boss.woken.connect(_on_boss_woken)
	_boss.cleared.connect(_on_boss_defeated)


func start() -> void:
	super()
	if hud:
		hud.fade = 1.0
	_fade(0.0)


func _physics_process(delta: float) -> void:
	super(delta)
	if finished:
		if not busy and Input.is_action_just_pressed("stake"):
			get_tree().change_scene_to_file(Progress.HOSPITAL)
	elif player.global_position.z < EXIT_Z and player.state != Player.State.DEAD and not busy:
		_finish()


func _on_revolver() -> void:
	player.guns_found.append("revolver")
	player.equip_gun("revolver")
	Sfx.play(player, "recarga_pronta")
	notice("Revólver", "Seis tiros antes de recarregar", "revolver")
	hint([["F", "atirar", func() -> bool: return player.state == Player.State.SHOOT]], 15.0)
	_ambush.wake()


func _on_key() -> void:
	has_key = true
	_court_gate.label = "Abrir com a chave"
	Sfx.play(player, "recarga_acerto")
	notice("Chave do pátio", "Abre o portão do corredor", "chave")


func _on_vial() -> void:
	player.max_heals += 1
	player.heals += 1
	Sfx.play(player, "cura_efeito")
	notice("Frasco", "Matteo agora leva %d curas" % player.max_heals, "frasco")


func _on_court_gate() -> void:
	if has_key:
		_court_gate.clear()
	else:
		_refuse("Trancado. Algo respira do outro lado")


func _on_shortcut() -> void:
	if _shortcut.on_opening_side(player.global_position):
		_shortcut.clear()
	else:
		_refuse("Não abre deste lado")


# --- Chefe ---

func _on_boss_woken() -> void:
	_fog.close()
	Music.play("lobisomem", 1.0)
	if hud:
		hud.boss = _boss.ghouls[0]
		hud.boss_name = "Lobisomem"


func _on_boss_defeated() -> void:
	_fog.open()
	_exit.open()
	if hud:
		hud.boss = null
	Music.play(music, 5.0)
	if player.armor < 2:
		player.armor = 2
		Sfx.play(player, "cura_efeito")
		notice("Sobretudo reforçado", "Pelo do lobisomem: 40% menos dano", "pele", 5.0)
	notice("O portão da mansão se abriu")


func _reset_encounters() -> void:
	super()
	_fog.open()
	if hud:
		hud.boss = null


func _finish() -> void:
	finished = true
	busy = true
	Music.stop(3.0)
	player.controls_enabled = false
	await _fade(1.0)
	hud.clear_messages()
	notice("Fim do hospital por enquanto", "E recomeça", "", INF)
	busy = false
