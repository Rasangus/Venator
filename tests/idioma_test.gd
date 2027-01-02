extends SceneTree
## Idiomas: todo texto do código e das cenas tem tradução, as fontes têm as letras e tudo cabe na tela.
## godot --headless --path . --fixed-fps 60 -s tests/idioma_test.gd
## Com -- --shots=pasta (e sem --headless), só salva imagens das telas nos dois idiomas.

const PO := "res://translations/en.po"
## Menor largura da interface, em pixels do jogo (1280x720).
const SCREEN := 426.0
const QUOTED := "\"((?:[^\"\\\\]|\\\\.)+)\""
## Onde há texto para o jogador. Cada grupo capturado é um texto.
const PATTERNS := [
	"\\btr\\(" + QUOTED,
	"(?:notice|show_zone|enter_zone)\\(" + QUOTED, "(?:notice|show_zone|enter_zone)\\((?:[^\"\\n]|\"[^\"\\n]*\")*?, " + QUOTED + "(?:,|\\))",
	"_refuse\\(" + QUOTED, "\\[" + QUOTED + ", \"[^\"]+\", (?:func|_doing)", "\\[\"[^\"]+\", " + QUOTED + ", (?:func|_doing)",
	"\\blabel = " + QUOTED, "\"(?:label|note|name)\": " + QUOTED, "(?:stage_name|stage_subtitle|boss_name|death_text) :?= " + QUOTED,
	"\\[" + QUOTED + ", 0\\.\\d+\\]", "const LOSS := " + QUOTED, "return " + QUOTED + " if Settings", "if Settings\\.\\w+ else " + QUOTED,
	"_legend\\(x, y, " + QUOTED,
	"label = \"[^\"]+\" if .* else \"([^\"]+)\"",
]

var failures := 0
var small: Font = load("res://art/fonts/Tiny5-Regular.ttf")
var large: Font = load("res://art/fonts/Jacquard12-Regular.ttf")
var shots := ""


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="):
			shots = arg.trim_prefix("--shots=")
	_run()


func _run() -> void:
	ItemScene.enabled = false # tests/cenas_test.gd cuida delas
	# Nada aqui pode mudar as opções de quem joga.
	Settings.file_path = "user://teste_opcoes.cfg"
	Progress.save_path = "user://teste_idioma.save"
	DirAccess.remove_absolute(Settings.file_path)
	if shots:
		await _take_shots()
	else:
		_check_texts()
		_check_widths()
		await _check_choice()
	DirAccess.remove_absolute(Settings.file_path)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _check_texts() -> void:
	var english: Translation = load(PO)
	var known := english.get_message_list()
	var found := _find_texts()
	_check(found.size() > 100, "achou os textos do jogo (%d)" % found.size())
	var missing: Array = found.keys().filter(func(text: String) -> bool: return text not in known)
	_check(missing.is_empty(), "todo texto tem tradução %s" % [missing.map(func(text: String) -> String: return "%s (%s)" % [text, found[text]]) if missing else ""])
	var wrong := []
	for text in known:
		var other := str(english.get_message(text))
		if other.is_empty() or text.count("%d") != other.count("%d") or text.count("%s") != other.count("%s"):
			wrong.append(text)
		for letter in text + other:
			if not small.has_char(letter.unicode_at(0)):
				wrong.append("%s: falta a letra %s" % [text, letter])
	_check(wrong.is_empty(), "traduções completas e com letras que a fonte tem %s" % [wrong if wrong else ""])


func _find_texts() -> Dictionary:
	var found := {}
	for pair: Array in [["gd", "res://scripts"], ["tscn", "res://scenes"]]:
		for path in _files(pair[1], pair[0]):
			var content := RegEx.create_from_string("(?m)^\\s*#.*$").sub(FileAccess.get_file_as_string(path), "", true)
			for pattern: String in PATTERNS:
				for hit in RegEx.create_from_string(pattern).search_all(content):
					# Teclas de uma letra e ícones não são texto.
					if hit.get_group_count() and hit.get_string(1).length() > 2 and not Hud.ICONS.has(hit.get_string(1)):
						found[hit.get_string(1)] = path.get_file()
	for line: Array in Hud.CONTROLS + Hud.ARENA_CONTROLS:
		for text: String in line:
			if text.length() > 2 and text != "1 2 3":
				found[text] = "Hud.CONTROLS"
	for gun: Dictionary in Gun.TABLE.values():
		for text: String in gun.stages:
			found[text] = "Gun.TABLE"
	for scene: Dictionary in ItemScene.SCENES.values():
		if scene.has("line"):
			found[scene.line] = "ItemScene.SCENES"
	for shots: Array in StoryScene.SCENES.values():
		for shot: Dictionary in shots:
			if shot.has("line"):
				found[shot.line] = "StoryScene.SCENES"
	for text: String in Progress.PHASES.values():
		found[text] = "Progress.PHASES"
	for text: String in Tally.GHOULS.values() + Tally.BOSSES.values() + Tally.ITEMS.values().map(func(item: Array) -> String: return item[0]):
		found[text] = "Tally"
	for text: String in ["Inimigos mortos", "Chefes", "Itens encontrados", "Partida", "Tempo de jogo", "Mortes de Matteo"]:
		found[text] = "ending.gd"
	for part: Array in Ending.CREDITS:
		for text: String in [part[0]] + part[1]:
			if text not in Ending.NAMES:
				found[text] = "Ending.CREDITS"
	return found


func _files(folder: String, extension: String) -> Array[String]:
	var all: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.get_extension() == extension:
			all.append(folder.path_join(file))
	for inner in DirAccess.get_directories_at(folder):
		all.append_array(_files(folder.path_join(inner), extension))
	return all


func _check_widths() -> void:
	for id: String in Settings.LANGUAGES:
		TranslationServer.set_locale(id)
		var wide := []
		for text: String in (load(PO) as Translation).get_message_list():
			if text != Ending.CREDITS[2][0]: # quebra em linhas
				_fits(wide, text, SCREEN - 60)
		for line: Array in Hud.CONTROLS + Hud.ARENA_CONTROLS:
			_fits(wide, line[0], 48)
			_fits(wide, line[1], 68)
		for text: String in ["Volume geral", "Música", "Efeitos", "Tela cheia", "Idioma", "Controles na tela", "Todas"]:
			_fits(wide, text, MenuList.BAR_X - 4)
		for skill: Dictionary in Player.SKILLS.values():
			for effect: Array in skill.effects:
				_fits(wide, effect[0], UpgradePanel.WIDTH - 18 - _width("+100% > +105%"))
		_fits(wide, "O próximo ponto custa %d amostras", UpgradePanel.WIDTH - 14)
		for text: String in _find_zones() + ["Matteo caiu"]:
			if large.get_string_size(tr(text), HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.TITLE_SIZE).x > SCREEN - 40:
				wide.append(text)
		_check(wide.is_empty(), "textos cabem na tela em %s %s" % [Settings.LANGUAGES[id], wide if wide else ""])


func _find_zones() -> Array:
	var zones := []
	for path in _files("res://scenes", "tscn"):
		for hit in RegEx.create_from_string("stage_name = " + QUOTED).search_all(FileAccess.get_file_as_string(path)):
			zones.append(hit.get_string(1))
	return zones


func _fits(wide: Array, text: String, limit: float) -> void:
	if _width(tr(text)) > limit:
		wide.append("%s (%d de %d)" % [tr(text), _width(tr(text)), limit])


func _width(text: String) -> float:
	return small.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, Hud.TEXT_SIZE).x


func _check_choice() -> void:
	TranslationServer.set_locale("pt_BR")
	change_scene_to_file(MainMenu.SCENE)
	await _wait(10)
	_check(Settings.language == "en" and tr("Novo jogo") == "New game", "sem escolha, o jogo abre em inglês mesmo em Windows em português")
	var list: MenuList = current_scene.list
	list.open_options()
	list.selected = list.entries.find_custom(func(entry: Dictionary) -> bool: return entry.label == "Idioma")
	list._activate()
	_check(tr("Novo jogo") == "Novo jogo" and tr("Idioma") == "Idioma", "a opção troca para português na hora")
	Settings.language = "en"
	Settings._restored = false
	Settings.restore()
	_check(Settings.language == "pt" and tr("Sair") == "Sair", "e a escolha fica salva")
	list._activate()
	_check(tr("Sair") == "Quit", "e volta para inglês")


func _take_shots() -> void:
	for id: String in Settings.LANGUAGES:
		Settings.restore()
		Settings.set_language(id)
		change_scene_to_file(MainMenu.SCENE)
		await _wait(60)
		await _shot("menu_" + id)
		current_scene.list.open_options()
		await _shot("opcoes_" + id)
		change_scene_to_file(Progress.BRIDGE)
		await _wait(100)
		var stage: Stage = current_scene.world
		current_scene.hud.show_controls = true
		await _shot("zona_" + id)
		await _wait(200)
		stage.player.armor = 2
		stage.player.guns_found.append("bacamarte")
		stage.player.equip_gun("bacamarte")
		stage.notice("Morrer de novo antes de voltar lá as perde", "Tábuas bem pregadas. Um machado daria conta", "amostra")
		await _shot("aviso_" + id)
		current_scene.hud.clear_messages()
		current_scene.hud.upgrades.selected = 2
		stage.busy = true
		current_scene.hud.upgrades.show()
		await _shot("melhorias_" + id)
		current_scene.hud.upgrades.hide()
		current_scene.hud.show_controls = false
		current_scene.hud.death_text = "Matteo caiu"
		await _shot("morte_" + id)


func _wait(frames: int) -> void:
	# Só os quadros das imagens são desenhados. Precisa de --fixed-fps 60.
	RenderingServer.render_loop_enabled = shots.is_empty() or frames < 5
	for i in frames:
		await physics_frame


func _shot(shot_name: String) -> void:
	await _wait(4)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s.png" % [shots, shot_name])


func _check(ok: bool, what: String) -> void:
	print("%s %s" % ["ok   " if ok else "FALHA", what])
	failures += 0 if ok else 1
