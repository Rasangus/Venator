class_name Bridge
extends Stage
## Ponte Carlos: fase curta e linear que ensina os controles. Os primeiros ghouls dão o sobretudo,
## um corpo guarda a flintlock, e vencer o último grupo abre o portão da cidade.

## Passando deste ponto, debaixo da torre, a fase acaba.
const EXIT_Z := -135.0
## Abaixo daqui, quem saiu da ponte não volta mais.
const FALL_Y := -0.8
const WATER_Y := -4.9

var finished := false

var _taught := {}
var _sunk := false
var _splash_age := -1.0
var _splash_at := Vector3.ZERO

@onready var _first: Encounter = $Encontros/Primeiro
@onready var _carriage: Encounter = $Encontros/Carruagem
@onready var _guards: Encounter = $Encontros/Portao
@onready var _gate: Gate = $PortaoCidade
@onready var _river: ShaderMaterial = $Rio.material_override


func _ready() -> void:
	super()
	for encounter: Encounter in [_first, _carriage]:
		encounter.cleared.connect(_on_first_ghouls.bind(encounter))
	_guards.cleared.connect(_on_guards_cleared)
	$Flintlock.used.connect(_on_flintlock)


func start() -> void:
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
		# A câmera fica na beira; quem desce é Matteo.
		player.camera_rig.process_mode = Node.PROCESS_MODE_DISABLED
	if player.global_position.y < WATER_Y and not _sunk:
		_sunk = true
		_splash(player.global_position)
		player.hide()
		player.set_physics_process(false)
	for ghoul: Ghoul in get_tree().get_nodes_in_group("ghouls"):
		if ghoul.global_position.y < WATER_Y:
			_splash(ghoul.global_position)
			ghoul.stake()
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
		player.show()
		player.set_physics_process(true)
		player.camera_rig.process_mode = Node.PROCESS_MODE_INHERIT
	super()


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
		Sfx.play(player, "cura_efeito")
		notice("Sobretudo", "Matteo sofre 25% menos dano", "sobretudo")


func _on_flintlock() -> void:
	player.guns_found.append("flintlock")
	player.equip_gun("flintlock")
	Sfx.play(player, "recarga_pronta")
	notice("Flintlock", "Um tiro, depois quatro estágios de recarga", "flintlock")
	_teach("shoot", [["F", "atirar na direção do cursor", _doing(Player.State.SHOOT)]], 40.0)


func _on_guards_cleared() -> void:
	if not _gate.opened:
		_gate.open()
		notice("O portão se abriu")


func _finish() -> void:
	finished = true
	busy = true
	player.controls_enabled = false
	await _fade(1.0)
	Progress.keep(player)
	get_tree().change_scene_to_file(Progress.CITY)
