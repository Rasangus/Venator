class_name Settings
## Opções do jogador, guardadas em user://opcoes.cfg. Volumes vão de 0 a 10.

const FILE := "user://opcoes.cfg"
## Opção de volume → canal de áudio. Canal que não existe é ignorado.
const BUSES := {"geral": &"Master", "musica": &"Musica", "efeitos": &"Efeitos"}

static var volumes := {"geral": 10, "musica": 10, "efeitos": 10}
static var fullscreen := false


static func restore() -> void:
	var file := ConfigFile.new()
	if file.load(FILE) == OK:
		for key: String in volumes:
			volumes[key] = clampi(int(file.get_value("volume", key, 10)), 0, 10)
		fullscreen = bool(file.get_value("tela", "cheia", false))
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
	file.save(FILE)
