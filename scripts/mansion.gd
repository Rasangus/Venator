class_name Mansion
extends Stage
## Mansão do vampiro: jardim com a claymore, saguão com a fogueira e duas alas. A oeste: jantar, cozinha, adega
## e aposentos do lorde. A leste: biblioteca, cripta, laboratório e capela profana. Cada ala guarda uma metade
## do brasão no fundo e volta para a galeria; as duas abrem o salão de baile, onde o vampiro espera.
## Vencê-lo traz o amanhecer e abre o terraço, que encerra o jogo.

## Passando deste ponto, no terraço, o jogo acaba.
const EXIT_Z := -98.5
const HALVES := 2
const DAWN_TIME := 7.0
const DAWN_SKY := Color("c8643a")
const DAWN_SHADE := Color("8f6f8c")
const DAWN_LIGHT := Color("f2b48c")

## Metades do brasão já achadas.
var halves := 0
var finished := false

@onready var _reception: Encounter = $Encontros/Recepcao
@onready var _boss: Encounter = $Encontros/Vampiro
@onready var _front_door: Gate = $PortaEntrada
@onready var _ballroom: Barrier = $Passagens/PortaSalao
@onready var _fog: FogWall = $Nevoa
@onready var _terrace: Gate = $PortaTerraco


func _ready() -> void:
	super()
	if not Progress.restore(player):
		player.armor = 2
	$Claymore.used.connect(_on_claymore)
	$Mosquete.used.connect(find_gun.bind("mosquete", $Mosquete, "Mosquete", "O tiro mais forte das armas de fogo"))
	$BrasaoAposentos.used.connect(_on_half.bind($BrasaoAposentos, $Encontros/AposentosEmboscada))
	$BrasaoCapela.used.connect(_on_half.bind($BrasaoCapela, $Encontros/ProfanaEmboscada))
	$Frasco.used.connect(gain_vial.bind($Frasco))
	_reception.cleared.connect(_on_reception_cleared)
	_ballroom.used.connect(_on_ballroom)
	for shortcut: Barrier in [$Passagens/AtalhoSaguao, $Passagens/AtalhoCripta,
			$Passagens/AtalhoAposentos, $Passagens/AtalhoCapela]:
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
	if not finished and player.global_position.z < EXIT_Z and player.state != Player.State.DEAD and not busy:
		_finish()


func _on_claymore() -> void:
	player.melee_found.append("claymore")
	player.equip_melee("claymore")
	await show_item("claymore", $Claymore)
	notice("Claymore", "Lenta, com o maior dano e alcance", "claymore")
	hint([["Roda", "trocar de arma branca", func() -> bool: return player.weapon.id != "claymore"]], 12.0)
	_reception.wake()


## Os criados que recebiam Matteo à porta caíram: a mansão o convida a entrar.
func _on_reception_cleared() -> void:
	if not _front_door.opened:
		_front_door.open()
		notice("A porta da mansão se abriu")


func _on_half(half: Pickup, ambush: Encounter) -> void:
	halves += 1
	ambush.wake()
	if halves < HALVES:
		await show_item("brasao_metade", half)
		notice("Metade do brasão", "A outra está na ala oposta", "brasao")
	else:
		_ballroom.label = "Encaixar o brasão"
		await show_item("brasao", half)
		notice("Brasão completo", "Abre a porta no fundo da galeria", "brasao")


func _on_ballroom() -> void:
	if halves >= HALVES:
		_ballroom.clear()
	else:
		_refuse("Falta o brasão inteiro" if halves == 0 else "Falta uma metade do brasão")


# --- Chefe ---

func _on_boss_woken() -> void:
	_fog.close()
	Music.play("vampiro", 1.0)
	if hud:
		hud.boss = _boss.ghouls[0]
		hud.boss_name = "Lorde Dietrich"
	var vampire: Boss = _boss.ghouls[0]
	vampire.raging.connect(show_scene.bind("vampiro_furia", vampire))
	show_scene("vampiro", vampire)


func _on_boss_defeated() -> void:
	_fog.open()
	_terrace.open()
	if hud:
		hud.boss = null
	Music.stop(5.0)
	notice("Amanhece", "O terraço se abriu", "", 6.0)
	light_dawn($Clima, self, DAWN_TIME)


## A luz fria da lua vira a do sol nascendo. A tela final usa a mesma. `owner_node` guarda a animação.
static func light_dawn(climate: Node3D, owner_node: Node, time: float) -> void:
	# A cena do clima é a mesma em todas as fases: muda só a cópia desta.
	var sky: WorldEnvironment = climate.get_node("Environment")
	sky.environment = sky.environment.duplicate()
	var light: DirectionalLight3D = climate.get_node("Lua")
	var dawn := owner_node.create_tween().set_parallel()
	dawn.tween_property(sky.environment, "background_color", DAWN_SKY, time)
	dawn.tween_property(sky.environment, "ambient_light_color", DAWN_SHADE, time)
	dawn.tween_property(light, "light_color", DAWN_LIGHT, time)
	dawn.tween_property(light, "light_energy", 1.5, time)


func _reset_encounters() -> void:
	super()
	_fog.open()
	if hud:
		hud.boss = null


func _finish() -> void:
	finished = true
	busy = true
	player.controls_enabled = false
	await show_scene("final")
	await _fade(1.0)
	Progress.finish()
