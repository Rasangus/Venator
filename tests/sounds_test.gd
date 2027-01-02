extends SceneTree
## Confere se todo som pedido pelo código existe, as variações, os ambientes e o canal Efeitos.
## godot --headless --path . -s tests/sounds_test.gd

## Pedidos de um jeito que a busca não enxerga, ou por telas que ainda vão entrar.
const OTHERS := ["acerto", "item", "amostra", "melhoria", "amostras_recuperadas", "menu_mover", "menu_confirmar", "menu_voltar"]

var failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	_check(AudioServer.get_bus_index(Sfx.BUS) > 0, "existe o canal Efeitos")
	var asked := {}
	var pattern := RegEx.create_from_string("(?:Sfx\\.play(?:\\.bind)?\\([^,]+, |\"?(?:\\bsound|_sound)\"?(?: :?= ?|: ))\"(\\w+)\"|finish_stage\\(\"(\\w+)\"")
	for folder: String in ["res://scripts/", "res://scenes/"]:
		for file in DirAccess.get_files_at(folder):
			if file.get_extension() in ["gd", "tscn"]:
				for found in pattern.search_all(FileAccess.get_file_as_string(folder + file)):
					var id := found.get_string(1) + found.get_string(2)
					asked[id] = true
	for id: String in OTHERS:
		asked[id] = true
	_check(asked.size() > 35, "%d sons pedidos pelo código" % asked.size())
	for id: String in asked:
		if not ResourceLoader.exists("res://sounds/%s.wav" % id):
			_check(false, "falta sounds/%s.wav" % id)
	var at := Node3D.new()
	root.add_child(at)
	var heard := {}
	var repeated := false
	var last: AudioStream
	for i in 40:
		var stream := Sfx._pick("passo")
		repeated = repeated or stream == last
		last = stream
		heard[stream] = true
	_check(heard.size() == 6 and not repeated, "os 6 passos se alternam sem repetir o último")
	Sfx.play(at, "amostra")
	var player: AudioStreamPlayer3D = root.get_child(-1)
	_check(player.playing and player.bus == &"Efeitos", "Sfx.play sai no canal Efeitos")
	for id: String in ["rio_noite", "cidade_noite", "hospital_noite", "floresta_noite", "mansao_noite", "fogueira"]:
		var loop := Sfx.looped(id)
		_check(loop.loop and loop.get_length() >= 20.0, "%s repete a cada %.0f s" % [id, loop.get_length()])
	var main: Node = load("res://scenes/ponte.tscn").instantiate()
	root.add_child(main)
	await process_frame
	var matteo: Player = main.get_node("WorldView/World").player
	var ear := matteo.get_viewport().get_audio_listener_3d()
	_check(ear != null and ear.global_position.distance_to(matteo.global_position) < CameraRig.EAR_DISTANCE + 2.0,
		"o jogo escuta de perto de Matteo, e não da câmera")
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _check(ok: bool, what: String) -> void:
	print("%s %s" % ["ok   " if ok else "FALHA", what])
	failures += 0 if ok else 1
