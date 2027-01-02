class_name Progress
## O que Matteo leva de uma fase para a outra. Ao chegar em uma fase nova, vai também para o disco,
## e "Continuar", no menu, recomeça dela.

const BRIDGE := "res://scenes/ponte.tscn"
const CITY := "res://scenes/cidade.tscn"
const HOSPITAL := "res://scenes/hospital.tscn"
const FOREST := "res://scenes/floresta.tscn"
const MANSION := "res://scenes/mansao.tscn"
const ENDING := "res://scenes/final.tscn"

## Fases em que se pode continuar.
const PHASES := {BRIDGE: "Ponte Carlos", CITY: "Cidade", HOSPITAL: "Hospital", FOREST: "Floresta", MANSION: "Mansão"}

## Os testes trocam, para não apagar o progresso de quem joga.
static var save_path := "user://progresso.save"

## Tempo jogado, em segundos, e mortes desde o começo do jogo. A tela final mostra os dois.
static var played := 0.0
static var deaths := 0

## O que já foi visto de cada fase (ver StageMap.memory), pela cena dela.
static var maps := {}

## Cenas da história já vistas nesta partida; cada uma só toca uma vez.
static var seen_scenes := {}

static var _kept := {}
## Pontos e amostras que atravessam um salto do menu de dev.
static var _points := {}
static var _saved := {}
## Fase em que o jogo salvo desta partida recomeça; vazio enquanto ela não tem um.
static var _phase := ""


static func keep(player: Player) -> void:
	_kept = {
		"armor": player.armor,
		"melee": player.melee_found.duplicate(),
		"guns": player.guns_found.duplicate(),
		"weapon": player.weapon.id,
		"gun": player.gun.id if player.gun else "",
		"heals": player.max_heals,
		"relics": player.relics_found.duplicate(),
		"fires": player.max_fires,
		"waters": player.max_waters,
		"samples": player.samples,
		"skills": player.skills.duplicate(),
		"played": played,
		"deaths": deaths,
		"kills": Tally.kills.duplicate(),
		"items": Tally.items.duplicate(),
	}


static func clear() -> void:
	_kept = {}
	maps = {}
	_phase = ""
	seen_scenes = {}
	played = 0.0
	deaths = 0
	Tally.clear()


## Devolve false se nada foi guardado: a fase foi aberta direto e vale o que está na cena.
static func restore(player: Player) -> bool:
	if _kept.is_empty():
		return false
	player.armor = _kept.armor
	player.melee_found.assign(_kept.melee)
	player.guns_found.assign(_kept.guns)
	player.equip_melee(_kept.weapon)
	if _kept.gun:
		player.equip_gun(_kept.gun)
	player.max_heals = _kept.heals
	player.heals = player.max_heals
	# Jogos salvos antes de cada novidade não têm estas chaves.
	player.relics_found.assign(_kept.get("relics", []))
	player.max_fires = _kept.get("fires", 0)
	player.fires = player.max_fires
	player.max_waters = _kept.get("waters", 0)
	player.waters = player.max_waters
	player.samples = _kept.get("samples", 0)
	player.skills.merge(_kept.get("skills", {}), true)
	player.apply_skills()
	played = _kept.get("played", 0.0)
	deaths = _kept.get("deaths", 0)
	Tally.kills = _kept.get("kills", {}).duplicate()
	Tally.items = _kept.get("items", {}).duplicate()
	return true


## Menu de dev: abre uma fase como se fosse a primeira, com o que está na cena, mas leva pontos e amostras.
static func jump(player: Player, phase: String) -> void:
	clear()
	_points = {"samples": player.samples, "skills": player.skills.duplicate()}
	_change_to(phase)


## Vale uma vez só. Main chama em toda fase.
static func restore_points(player: Player) -> void:
	if _points.is_empty():
		return
	player.samples = _points.samples
	player.skills.merge(_points.skills, true)
	player.apply_skills()
	_points = {}


# --- Jogo salvo ---

static func new_game() -> void:
	clear()
	_change_to(BRIDGE)


## Fim de uma fase: guarda Matteo, salva e abre a próxima.
static func advance(player: Player, phase: String) -> void:
	keep(player)
	_phase = phase
	_write()
	_change_to(phase)


## Atualiza só os mapas do jogo salvo, se esta partida já tem um.
static func save_maps() -> void:
	if _phase:
		_write()


static func _write() -> void:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file:
		file.store_var({"phase": _phase, "kept": _kept, "maps": maps})
	else:
		push_warning("Não foi possível salvar: %s" % error_string(FileAccess.get_open_error()))


## Vampiro vencido: mostra o final. O jogo salvo continua no início da mansão.
static func finish() -> void:
	_change_to(ENDING)


## Lê o jogo salvo; false se não há nenhum que sirva.
static func load_saved() -> bool:
	_saved = {}
	var file := FileAccess.open(save_path, FileAccess.READ)
	if file == null or file.get_length() == 0:
		return false
	var data: Variant = file.get_var()
	if data is Dictionary and PHASES.has(data.get("phase")) and data.get("kept") is Dictionary:
		_saved = data
	return not _saved.is_empty()


## Nome da fase em que "Continuar" recomeça.
static func saved_name() -> String:
	return PHASES[_saved.phase]


## Recomeça da fase salva. Chame load_saved antes.
static func resume() -> void:
	_kept = _saved.kept
	# Jogos salvos antes do mapa não têm esta chave.
	maps = _saved.get("maps", {})
	_phase = _saved.phase
	_change_to(_saved.phase)


static func _change_to(phase: String) -> void:
	(Engine.get_main_loop() as SceneTree).change_scene_to_file(phase)
