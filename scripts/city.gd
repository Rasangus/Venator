class_name City
extends Stage
## Cidade de Praga: uma praça central com dois ramos que voltam a ela por atalhos.
## Oeste: becos, curtumes e cemitério, com o machado. Ele quebra as tábuas do leste.
## Leste: mercado, com o bacamarte, e alfândega, com a chave no armazém. Ela abre o portão da rua do hospital.
## Fora do caminho: pátio dos livreiros, beco dos fardos e capela.
## No pátio do hospital espera o chefe, Van Der Linden; a última fogueira fica antes da névoa.

## Passando deste ponto, já no pátio, a luta começa.
const COURT_Z := -114.2
const COURT_X := Vector2(2, 32)

var has_key := false
var finished := false

@onready var _planks: Barrier = $Passagens/Tabuas
@onready var _hospital_gate: Barrier = $Passagens/PortaoHospital
@onready var _ambush: Encounter = $Encontros/Emboscada
@onready var _warehouse: Encounter = $Encontros/Armazem
@onready var _boss: Encounter = $Encontros/Linden


func _ready() -> void:
	super()
	if not Progress.restore(player):
		player.armor = 1
	$Machado.used.connect(_on_axe)
	$Bacamarte.used.connect(_on_blunderbuss)
	$Chave.used.connect(_on_key)
	$Frasco.used.connect(gain_vial.bind($Frasco))
	$EntradaHospital.used.connect(_finish)
	_planks.used.connect(_on_planks)
	_hospital_gate.used.connect(_on_hospital_gate)
	for shortcut: Barrier in [$Passagens/AtalhoCemiterio, $Passagens/AtalhoMercado,
			$Passagens/AtalhoLivreiros, $Passagens/AtalhoArmazem]:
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
	var at := player.global_position
	if not busy and not _boss.awake and not _boss.defeated and player.state != Player.State.DEAD \
			and at.z < COURT_Z and at.x > COURT_X.x and at.x < COURT_X.y:
		_boss.wake()


func _on_axe() -> void:
	player.melee_found.append("machado")
	player.equip_melee("machado")
	_planks.label = "Quebrar as tábuas"
	await show_item("machado", $Machado)
	notice("Machado", "Lento, desequilibra mais e quebra tábuas", "machado")
	hint([["Roda", "trocar de arma branca", func() -> bool: return player.weapon.id != "machado"]], 25.0)


func _on_blunderbuss() -> void:
	player.guns_found.append("bacamarte")
	player.equip_gun("bacamarte")
	await show_item("bacamarte", $Bacamarte)
	notice("Bacamarte", "Devastador de perto, fraco de longe", "bacamarte")
	_ambush.wake()
	hint([["F", "atirar", func() -> bool: return player.state == Player.State.SHOOT],
		["X", "trocar de arma de fogo", func() -> bool: return player.gun.id != "bacamarte"]], 25.0)


func _on_key() -> void:
	has_key = true
	_hospital_gate.label = "Abrir com a chave"
	await show_item("chave_hospital", $Chave)
	notice("Chave do hospital", "Abre o portão ao norte da praça", "chave")
	_warehouse.wake()


func _on_planks() -> void:
	if "machado" not in player.melee_found:
		_refuse("Tábuas bem pregadas. Um machado daria conta")
		return
	_planks.enabled = false
	player.equip_melee("machado")
	player.strike(player.flat_to(_planks.global_position))
	await get_tree().create_timer(player.weapon.attacks[player.weapon.heavy].hit[0] / player.attack_pace(), false, true).timeout
	_planks.clear()
	player.camera_rig.shake(0.6)


func _on_hospital_gate() -> void:
	if has_key:
		_hospital_gate.clear()
	else:
		_refuse("Trancado. A chave deve estar na alfândega")


# --- Chefe ---

func _on_boss_woken() -> void:
	_set_fog(true)
	Music.play("cacador", 1.0)
	var linden: Linden = _boss.ghouls[0]
	player.camera_rig.lean_to = linden
	if hud:
		hud.boss = linden
		hud.boss_name = "Van Der Linden, Caçador de Caçadores"
	show_scene("linden", linden)


func _on_boss_defeated() -> void:
	_leave_fight()
	Music.play(music, 5.0)
	notice("O caminho do hospital está livre", "", "", 5.0)


func _reset_encounters() -> void:
	super()
	Linden.clear_field(get_tree())
	_leave_fight()


func _leave_fight() -> void:
	_set_fog(false)
	player.camera_rig.lean_to = null
	if hud:
		hud.boss = null


## A rua é mais larga que uma névoa.
func _set_fog(closed: bool) -> void:
	for fog: FogWall in [$Nevoa, $Nevoa2]:
		if closed:
			fog.close()
		else:
			fog.open()


func _finish() -> void:
	if not _boss.ghouls.is_empty():
		_refuse("Van Der Linden ainda está de pé")
		return
	finished = true
	busy = true
	player.controls_enabled = false
	await _fade(1.0)
	Progress.advance(player, Progress.HOSPITAL)
