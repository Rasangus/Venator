class_name Bridge
extends Stage
## Ponte Carlos: a primeira metade ensina os controles. Os primeiros ghouls dão o sobretudo e um corpo guarda
## a flintlock. Uma grade que só abre pelo norte obriga o desvio pela Ilha Kampa, onde a chave do barqueiro abre
## o caminho de volta. Diante do portão da cidade espera a Matriarca; vencê-la o abre.

## Passando deste ponto, debaixo da torre, a fase acaba.
const EXIT_Z := -135.0
## Abaixo daqui, quem saiu da ponte não volta mais.
const FALL_Y := -0.8
const WATER_Y := -4.9
## Daqui até o portão, na largura da ponte, é a luta com a Matriarca.
const BOSS_Z := -111.5
const BRIDGE_HALF := 5.0
## Quanto a câmera se afasta na luta.
const BOSS_VIEW := 1.3

var has_key := false
var finished := false

var _taught := {}
var _sunk := false
var _splash_age := -1.0
var _splash_at := Vector3.ZERO

@onready var _first: Encounter = $Encontros/Primeiro
@onready var _carriage: Encounter = $Encontros/Carruagem
@onready var _boss: Encounter = $Encontros/Matriarca
@onready var _fogs: Array[FogWall] = [$Nevoa, $NevoaGuarita]
@onready var _shortcut: Barrier = $Passagens/AtalhoPonte
@onready var _island_gate: Barrier = $Passagens/PortaoIlha
@onready var _gate: Gate = $PortaoCidade
@onready var _river: ShaderMaterial = $Rio.material_override


func _ready() -> void:
	super()
	for encounter: Encounter in [_first, _carriage]:
		encounter.cleared.connect(_on_first_ghouls.bind(encounter))
	_boss.woken.connect(_on_boss_woken)
	_boss.cleared.connect(_on_boss_defeated)
	$Flintlock.used.connect(_on_flintlock)
	$Chave.used.connect(_on_key)
	_shortcut.used.connect(_on_shortcut.bind(_shortcut))
	_island_gate.used.connect(_on_island_gate)


func start() -> void:
	Music.play(music)
	await show_scene("abertura")
	super()
	_teach("move", [
		["WASD", "andar", func() -> bool: return player.velocity.length() > 2.0],
		["Shift", "correr", func() -> bool: return player.velocity.length() > 5.0],
		["Espaço", "esquivar", _doing(Player.State.DODGE)],
		["F1", "todos os controles", func() -> bool: return true],
	])


func _physics_process(delta: float) -> void:
	super(delta)
	if finished:
		return
	_watch_falls(delta)
	_watch_boss()
	_teach_by_events()
	if player.global_position.z < EXIT_Z and player.state != Player.State.DEAD and not busy:
		_finish()


func _teach_by_events() -> void:
	if _first.awake:
		_teach("fight", [
			["Clique esq.", "golpe leve", func() -> bool: return player.state == Player.State.ATTACK],
			["Shift + clique", "golpe pesado", func() -> bool:
				return player.state == Player.State.ATTACK and Input.is_action_pressed("sprint")],
			["Clique dir.", "aparar", _doing(Player.State.PARRY)],
		])
	if player.stake_candidate():
		_teach("stake", [["E", "cravar a estaca, ou ele se levanta", _doing(Player.State.STAKE)]])
	if _carriage.awake:
		_teach("lock", [["Q", "travar a mira", func() -> bool: return player.lock_target != null]])
	if player.health < 55.0 and player.health > 0.0:
		_teach("heal", [["C", "curar", _doing(Player.State.HEAL)]])
	if player.gun and player.gun.ammo == 0:
		_teach("reload", [
			["R", "começar um estágio da recarga", _doing(Player.State.RELOAD)],
			["R", "de novo, com o marcador na faixa", func() -> bool: return player.gun.stage > 0],
			["R", "são 4 estágios, em partes ou seguidos", func() -> bool: return player.gun.can_fire()],
		], 40.0)


## Quem cai pelo buraco morre ao bater no rio.
func _watch_falls(delta: float) -> void:
	if player.global_position.y < FALL_Y and player.state != Player.State.DEAD:
		player.die("fall")
	if player.global_position.y < WATER_Y and not _sunk:
		_sunk = true
		_splash(player.global_position)
		player.model.hide()
		player.set_physics_process(false)
	for ghoul: Ghoul in get_tree().get_nodes_in_group("ghouls"):
		if ghoul.global_position.y < WATER_Y:
			_splash(ghoul.global_position)
			ghoul.stake()
			ghoul.hide()
	if _splash_age >= 0.0:
		_splash_age += delta
		_river.set_shader_parameter("splash", Vector3(_splash_at.x, _splash_at.z, _splash_age if _splash_age < 3.0 else -1.0))
		if _splash_age >= 3.0:
			_splash_age = -1.0


func _splash(at: Vector3) -> void:
	_splash_at = at
	_splash_age = 0.0
	var surface := Vector3(at.x, WATER_Y + 0.1, at.z)
	# A coluna de água sobe acima da beira: do alto, o ponto da queda fica atrás da ponte.
	Fx.burst(self, surface, Color("a6b4bb"), 46, 11.0, Vector3.UP, 0.13, 1.5, 9.0)
	Fx.burst(self, surface, Color("52627a"), 34, 8.0, Vector3.UP, 0.16, 1.3, 16.0)
	Sfx.play(player, "queda_agua", 4.0)


## Antes de Matteo renascer, desfaz a queda.
func _reset_encounters() -> void:
	if _sunk:
		_sunk = false
		player.set_physics_process(true)
	super()
	_usual_view(0.02)
	for fog in _fogs:
		fog.open()
	if hud:
		hud.boss = null


## Cada dica aparece uma vez só.
func _teach(id: String, lines: Array, time := 18.0) -> void:
	if not _taught.has(id):
		_taught[id] = true
		hint(lines, time)


func _doing(state: Player.State) -> Callable:
	return func() -> bool: return player.state == state


func _on_first_ghouls(encounter: Encounter) -> void:
	_taught[encounter] = true
	if player.armor == 0 and _taught.has(_first) and _taught.has(_carriage):
		player.armor = 1
		await show_item("sobretudo")
		notice("Sobretudo", "Matteo sofre 25% menos dano", "sobretudo")


func _on_flintlock() -> void:
	player.guns_found.append("flintlock")
	player.equip_gun("flintlock")
	await show_item("flintlock", $Flintlock)
	notice("Flintlock", "Um tiro, depois quatro estágios de recarga", "flintlock")
	_teach("shoot", [["F", "atirar na direção do cursor", _doing(Player.State.SHOOT)]], 40.0)


func _on_key() -> void:
	has_key = true
	_island_gate.label = "Abrir com a chave"
	$Ilha/Encontros/Emboscada.wake()
	await show_item("chave_barqueiro", $Chave)
	notice("Chave do barqueiro", "Abre o portão ao lado do moinho", "chave")


func _on_island_gate() -> void:
	if has_key:
		_island_gate.clear()
	else:
		_refuse("Trancado. O barqueiro devia ter a chave")


# --- Chefe ---

func _watch_boss() -> void:
	if not _boss.awake and not _boss.defeated and not busy and player.state != Player.State.DEAD \
			and player.global_position.z < BOSS_Z and absf(player.global_position.x) < BRIDGE_HALF:
		_boss.wake()


func _on_boss_woken() -> void:
	for fog in _fogs:
		fog.close()
	Music.play("matriarca", 1.0)
	player.camera_rig.lean_to = _boss.ghouls[0].get_node("Foco")
	player.camera_rig.widen(BOSS_VIEW)
	if hud:
		hud.boss = _boss.ghouls[0]
		hud.boss_name = "Matriarca, Flagelo da Praga"
	show_scene("matriarca", _boss.ghouls[0])


func _usual_view(time: float) -> void:
	player.camera_rig.lean_to = null
	player.camera_rig.widen(1.0, time)


func _on_boss_defeated() -> void:
	_usual_view(2.0)
	for fog in _fogs:
		fog.open()
	if hud:
		hud.boss = null
	Music.play(music, 5.0)
	if not _gate.opened:
		_gate.open()
		notice("O portão se abriu")


func _finish() -> void:
	finished = true
	busy = true
	player.controls_enabled = false
	await _fade(1.0)
	Progress.advance(player, Progress.CITY)
