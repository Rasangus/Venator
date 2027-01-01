class_name City
extends Stage
## Cidade de Praga: uma praça central com dois ramos que voltam a ela por atalhos.
## Oeste: becos e cemitério, com o machado. Ele quebra as tábuas do leste.
## Leste: mercado, com o bacamarte e a chave. Ela abre o portão da rua do hospital.

var has_key := false
var finished := false

@onready var _planks: Barrier = $Passagens/Tabuas
@onready var _hospital_gate: Barrier = $Passagens/PortaoHospital
@onready var _ambush: Encounter = $Encontros/Emboscada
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
	for shortcut: Barrier in [$Passagens/AtalhoCemiterio, $Passagens/AtalhoMercado]:
		shortcut.used.connect(_on_shortcut.bind(shortcut))


func start() -> void:
	super()
	if hud:
		hud.fade = 1.0
	_fade(0.0)


func _physics_process(delta: float) -> void:
	super(delta)
	if finished and not busy and Input.is_action_just_pressed("stake"):
		get_tree().change_scene_to_file(Progress.CITY)


func _on_axe() -> void:
	player.melee_found.append("machado")
	player.equip_melee("machado")
	Sfx.play(player, "recarga_pronta")
	_planks.label = "Quebrar as tábuas"
	notice("Machado", "Lento, desequilibra mais e quebra tábuas", "machado")
	hint([["Roda", "trocar de arma branca", func() -> bool: return player.weapon.id != "machado"]], 25.0)


func _on_blunderbuss() -> void:
	player.guns_found.append("bacamarte")
	player.equip_gun("bacamarte")
	Sfx.play(player, "recarga_pronta")
	notice("Bacamarte", "Devastador de perto, fraco de longe", "bacamarte")
	hint([["F", "atirar", func() -> bool: return player.state == Player.State.SHOOT],
		["X", "trocar de arma de fogo", func() -> bool: return player.gun.id != "bacamarte"]], 25.0)


func _on_key() -> void:
	has_key = true
	_hospital_gate.label = "Abrir com a chave"
	Sfx.play(player, "recarga_acerto")
	notice("Chave do hospital", "Abre o portão ao norte da praça", "chave")
	_ambush.wake()


func _on_vial() -> void:
	player.max_heals += 1
	player.heals += 1
	Sfx.play(player, "cura_efeito")
	notice("Frasco", "Matteo agora leva %d curas" % player.max_heals, "frasco")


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
		_refuse("Trancado. A chave deve estar na cidade")


func _on_shortcut(shortcut: Barrier) -> void:
	if shortcut.on_opening_side(player.global_position):
		shortcut.clear()
	else:
		_refuse("Não abre deste lado")


func _refuse(reason: String) -> void:
	Sfx.play(player, "clique_vazio")
	if hud and hud.current_notice() != reason:
		notice(reason, "", "", 2.0)


func _finish() -> void:
	if not _guards.ghouls.is_empty():
		_refuse("Ainda há ghouls no pátio")
		return
	finished = true
	busy = true
	Music.stop(3.0)
	player.controls_enabled = false
	await _fade(1.0)
	hud.clear_messages()
	notice("Fim da cidade por enquanto", "E recomeça", "", INF)
	busy = false
