class_name Forest
extends Stage
## Floresta entre o hospital e a mansão. Raízes enfeitiçadas fecham a trilha do norte; três fetiches as alimentam:
## um no charco dos enforcados, a oeste, um na serraria e um na capela da ordem, a leste. Cada ramo volta à encruzilhada,
## onde fica a fogueira, por um atalho que só abre por dentro. Depois das raízes, na clareira, espera Jonathan.

## Passando deste ponto, depois da clareira, a fase acaba.
const EXIT_Z := -135.5
const EXIT_WIDTH := 4.0
const ARENA := Vector3(0, 0, -110)
const ARENA_RADIUS := 13.0
const FETISHES := 3

var burned := 0
var finished := false

## Vencido, ele sai da lista do encontro.
var _jonathan: Warlock

@onready var _roots: Roots = $FechoRaizes
@onready var _roots_spot: Barrier = $Passagens/Raizes
@onready var _boss: Encounter = $Encontros/Jonathan
@onready var _fog: FogWall = $Nevoa
@onready var _exit: Gate = $PortaoMansao


func _ready() -> void:
	super()
	if not Progress.restore(player):
		player.armor = 2
	for fetish: Fetish in $Fetiches.get_children():
		fetish.used.connect(_on_fetish.bind(fetish))
	_roots_spot.used.connect(_on_roots)
	$Frasco.used.connect(gain_vial.bind($Frasco))
	for shortcut: Barrier in [$Passagens/AtalhoOeste, $Passagens/AtalhoLeste]:
		shortcut.used.connect(_on_shortcut.bind(shortcut))
	_boss.woken.connect(_on_boss_woken)
	_boss.cleared.connect(_on_boss_defeated)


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


# --- Fetiches e raízes ---

## Cada fetiche tem um grupo de mesmo nome, que salta quando ele queima.
func _on_fetish(fetish: Fetish) -> void:
	burned += 1
	_roots.wither()
	var ambush: Encounter = $Encontros.get_node("Fetiche" + fetish.name)
	ambush.wake()
	if burned == FETISHES:
		_roots_spot.enabled = false
		notice("O último fetiche queimou", "As raízes da trilha do norte caíram", "", 5.0)
	else:
		notice("Fetiche queimado", tr("Ainda há %d prendendo as raízes do norte") % (FETISHES - burned), "", 5.0)


func _on_roots() -> void:
	_refuse("Três fetiches alimentam estas raízes" if burned == 0 else "As raízes ainda não secaram")


# --- Chefe ---

func _on_boss_woken() -> void:
	_fog.close()
	Music.play("lobisomem", 1.0)
	_jonathan = _boss.ghouls[0]
	_jonathan.arena_center = ARENA
	_jonathan.arena_radius = ARENA_RADIUS
	player.camera_rig.lean_to = _jonathan
	if hud:
		hud.boss = _jonathan
		hud.boss_name = "Jonathan, traidor da Ordem"
	_jonathan.raging.connect(show_scene.bind("jonathan_furia", _jonathan))
	show_scene("jonathan", _jonathan)


func _on_boss_defeated() -> void:
	_fog.open()
	_exit.open()
	player.camera_rig.lean_to = null
	if hud:
		hud.boss = null
	Music.play(music, 5.0)
	await show_scene("jonathan_fim", _jonathan)
	notice("O portão da mansão se abriu", "", "", 5.0)


func _reset_encounters() -> void:
	super()
	get_tree().call_group(Hurled.LOOSE, &"cancel")
	player.camera_rig.lean_to = null
	_fog.open()
	if hud:
		hud.boss = null
	# O que Jonathan quebrou volta ao lugar enquanto ele não for vencido.
	if not _boss.defeated:
		for thing: Node3D in get_tree().get_nodes_in_group(Hurled.GROUP):
			Hurled.restore(thing)


func _finish() -> void:
	finished = true
	busy = true
	player.controls_enabled = false
	await _fade(1.0)
	Progress.advance(player, Progress.MANSION)
