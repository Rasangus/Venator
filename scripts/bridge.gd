class_name Bridge
extends Stage
## Ponte Carlos: fase curta e linear que ensina os controles. Os primeiros ghouls dão o sobretudo,
## um corpo guarda a flintlock, e vencer o último grupo abre o portão da cidade.

## Passando deste ponto, debaixo da torre, a fase acaba.
const EXIT_Z := -135.0

var finished := false

var _taught := {}

@onready var _first: Encounter = $Encontros/Primeiro
@onready var _carriage: Encounter = $Encontros/Carruagem
@onready var _guards: Encounter = $Encontros/Portao
@onready var _gate: Gate = $PortaoCidade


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
		if not busy and Input.is_action_just_pressed("stake"):
			get_tree().reload_current_scene()
		return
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
		announce("Sobretudo obtido", "Matteo agora sofre 25% menos dano", 3.5)


func _on_flintlock() -> void:
	player.guns_found.append("flintlock")
	player.equip_gun("flintlock")
	Sfx.play(player, "recarga_pronta")
	announce("Flintlock obtida", "Um tiro só, depois quatro estágios de recarga", 3.0)
	_teach("shoot", [["F", "atirar na direção do cursor", _doing(Player.State.SHOOT)]], 40.0)


func _on_guards_cleared() -> void:
	if not _gate.opened:
		_gate.open()
		announce("Portão aberto", "A cidade espera do outro lado", 3.0)


func _finish() -> void:
	finished = true
	busy = true
	Music.stop(3.0)
	player.controls_enabled = false
	await _fade(1.0)
	announce("Ponte atravessada", "A cidade vem na próxima fase.  E recomeça a ponte", INF)
	busy = false
