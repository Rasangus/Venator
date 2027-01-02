class_name Settings
## Opções do jogador, guardadas em user://opcoes.cfg. Volumes vão de 0 a 10.

## Opção de volume → canal de áudio. Canal que não existe é ignorado.
const BUSES := {"geral": &"Master", "musica": &"Musica", "efeitos": &"Efeitos"}
## Idioma → nome dele, no próprio idioma.
const LANGUAGES := {"en": "English", "pt": "Português"}

## Os testes trocam, para não mexer nas opções de quem joga.
static var file_path := "user://opcoes.cfg"

static var volumes := {"geral": 10, "musica": 10, "efeitos": 10}
static var fullscreen := false
## Sempre inglês até o jogador trocar, seja qual for o idioma do sistema.
static var language := "en"

static var _restored := false


## Chamada pelo menu e por cada fase; só lê o arquivo na primeira vez.
static func restore() -> void:
	if _restored:
		return
	_restored = true
	var file := ConfigFile.new()
	if file.load(file_path) == OK:
		for key: String in volumes:
			volumes[key] = clampi(int(file.get_value("volume", key, 10)), 0, 10)
		fullscreen = bool(file.get_value("tela", "cheia", false))
		var saved := str(file.get_value("jogo", "idioma", language))
		if LANGUAGES.has(saved):
			language = saved
	TranslationServer.set_locale(language)
	for key: String in volumes:
		_apply_volume(key)
	# Só muda a janela se for preciso: a build já abre maximizada.
	if fullscreen:
		_apply_window()


static func set_volume(key: String, value: int) -> void:
	volumes[key] = clampi(value, 0, 10)
	_apply_volume(key)
	_store()


static func set_fullscreen(on: bool) -> void:
	fullscreen = on
	_apply_window()
	_store()


static func next_language() -> void:
	var all := LANGUAGES.keys()
	set_language(all[(all.find(language) + 1) % all.size()])


static func set_language(id: String) -> void:
	language = id
	TranslationServer.set_locale(id)
	_store()


static func has_bus(key: String) -> bool:
	return AudioServer.get_bus_index(BUSES[key]) >= 0


static func _apply_volume(key: String) -> void:
	var bus := AudioServer.get_bus_index(BUSES[key])
	if bus >= 0:
		AudioServer.set_bus_mute(bus, volumes[key] == 0)
		# Ao quadrado, para cada passo soar parecido.
		AudioServer.set_bus_volume_db(bus, linear_to_db(maxf(pow(volumes[key] / 10.0, 2.0), 0.001)))


static func _apply_window() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_MAXIMIZED)


static func _store() -> void:
	var file := ConfigFile.new()
	for key: String in volumes:
		file.set_value("volume", key, volumes[key])
	file.set_value("tela", "cheia", fullscreen)
	file.set_value("jogo", "idioma", language)
	file.save(file_path)
