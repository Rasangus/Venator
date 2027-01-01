class_name City
extends Stage
## Cidade de Praga: uma praça central com dois ramos que voltam a ela por atalhos.
## Oeste: becos, curtumes e cemitério, com o machado. Ele quebra as tábuas do leste.
## Leste: mercado, com o bacamarte, e alfândega, com a chave no armazém. Ela abre o portão da rua do hospital.
## Fora do caminho: pátio dos livreiros, beco dos fardos e capela.

var has_key := false
var finished := false

@onready var _planks: Barrier = $Passagens/Tabuas
@onready var _hospital_gate: Barrier = $Passagens/PortaoHospital
@onready var _ambush: Encounter = $Encontros/Emboscada
@onready var _warehouse: Encounter = $Encontros/Armazem
@onready var _guards: Encounter = $Encontros/Hospital


func _ready() -> void:
	super()
	if not Progress.restore(player):
		player.armor = 1
	$Machado.used.connect(_on_axe)
	$Bacamarte.used.connect(_on_blunderbuss)
	$Chave.used.connect(_on_key)
	$Frasco.used.connect(_on_vial)
	$EntradaHospital.used.connect(_finish)
	_planks.used.connect(_on_planks)
	_hospital_gate.used.connect(_on_hospital_gate)
	for shortcut: Barrier in [$Passagens/AtalhoCemiterio, $Passagens/AtalhoMercado,
			$Passagens/AtalhoLivreiros, $Passagens/AtalhoArmazem]:
		shortcut.used.connect(_on_shortcut.bind(shortcut))


func start() -> void:
	super()
	if hud:
		hud.fade = 1.0
	_fade(0.0)


func _on_axe() -> void:
	player.melee_found.append("machado")
	player.equip_melee("machado")
	Sfx.play(player, "item")
	_planks.label = "Quebrar as tábuas"
	notice("Machado", "Lento, desequilibra mais e quebra tábuas", "machado")
	hint([["Roda", "trocar de arma branca", func() -> bool: return player.weapon.id != "machado"]], 25.0)


func _on_blunderbuss() -> void:
	player.guns_found.append("bacamarte")
	player.equip_gun("bacamarte")
	Sfx.play(player, "item")
	notice("Bacamarte", "Devastador de perto, fraco de longe", "bacamarte")
	_ambush.wake()
	hint([["F", "atirar", func() -> bool: return player.state == Player.State.SHOOT],
		["X", "trocar de arma de fogo", func() -> bool: return player.gun.id != "bacamarte"]], 25.0)


func _on_key() -> void:
	has_key = true
	_hospital_gate.label = "Abrir com a chave"
	Sfx.play(player, "item")
	notice("Chave do hospital", "Abre o portão ao norte da praça", "chave")
	_warehouse.wake()


func _on_vial() -> void:
	player.max_heals += 1
	player.heals += 1
	Sfx.play(player, "cura_efeito")
	notice("Frasco", tr("Matteo agora leva %d curas") % player.max_heals, "frasco")


func _on_planks() -> void:
	if "machado" not in player.melee_found:
		_refuse("Tábuas bem pregadas. Um machado daria conta")
		return
	_planks.enabled = false
	player.equip_melee("machado")
	player.strike(player.flat_to(_planks.global_position))
	await get_tree().create_timer(player.weapon.attacks[player.weapon.heavy].hit[0], false, true).timeout
	_planks.clear()
	player.camera_rig.shake(0.6)


func _on_hospital_gate() -> void:
	if has_key:
		_hospital_gate.clear()
	else:
		_refuse("Trancado. A chave deve estar na alfândega")


func _finish() -> void:
	if not _guards.ghouls.is_empty():
		_refuse("Ainda há ghouls no pátio")
		return
	finished = true
	busy = true
	player.controls_enabled = false
	await _fade(1.0)
	Progress.advance(player, Progress.HOSPITAL)
