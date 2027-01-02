extends SceneTree
## Confere as faixas, o laço, a fusão e a música da ponte.
## godot --headless --path . --fixed-fps 60 -s tests/music_test.gd

var failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	await process_frame
	for track: String in Music.TRACKS:
		Music.play(track, 0.1)
		await create_timer(0.3).timeout
		var players := _players()
		_check(players.size() == 1 and players[0].playing, "%s toca sozinha" % track)
		var stream: AudioStreamOggVorbis = players[0].stream
		_check(stream.loop and stream.get_length() > stream.loop_offset + 60.0, "%s repete a partir de %.1f s" % [track, stream.loop_offset])
		_check(players[0].bus == &"Musica" and AudioServer.get_bus_index(&"Musica") > 0, "%s sai no canal Musica" % track)
	var before := _players()[0]
	Music.play(Music.TRACKS.keys()[-1])
	_check(_players() == [before], "pedir a mesma faixa não recomeça")

	var main: Node = load("res://scenes/ponte.tscn").instantiate()
	root.add_child(main)
	await create_timer(0.3).timeout
	var stage: Stage = main.get_node("WorldView/World")
	_check(Music.playing() == "exploracao", "a ponte começa com a música de exploração")
	stage.player.died.emit()
	_check(Music.playing() == "", "a música some quando Matteo cai")
	# A cena de abertura pausa a fase, e a volta espera por ela.
	for i in 40:
		if not stage.busy:
			break
		await create_timer(0.5).timeout
	_check(Music.playing() == "exploracao" and _players().size() == 1, "e volta quando ele se levanta")
	var forest: Stage = load("res://scenes/floresta_world.tscn").instantiate()
	_check(forest.music == "floresta", "a floresta tem música própria")
	forest.free()
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _players() -> Array[Node]:
	return root.get_node("Music").get_children().filter(func(node: Node) -> bool: return not node.is_queued_for_deletion())


func _check(ok: bool, what: String) -> void:
	print("%s %s" % ["ok   " if ok else "FALHA", what])
	failures += 0 if ok else 1
