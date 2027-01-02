extends SceneTree
## Ninguém percebe Matteo quando ele nasce: no começo da fase e em cada fogueira, parado, nenhum grupo desperta.
## Conta também as emboscadas, que depois da primeira vez despertam pela distância.
## godot --headless --path . --fixed-fps 60 -s tests/fogueiras_test.gd

## Folga entre a distância em que o grupo desperta e o mais perto, se ele está à vista.
const SLACK := 2.0

var failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	Cutscene.enabled = false
	for phase: String in ["ponte", "cidade", "hospital", "floresta", "mansao"]:
		var stage: Stage = load("res://scenes/%s_world.tscn" % phase).instantiate()
		root.add_child(stage)
		for i in 5:
			await physics_frame
		var spots := {"início": stage.player.global_position}
		for thing in stage.interactables:
			if thing is Bonfire:
				spots[String(thing.name)] = thing.global_position + Vector3(1.9, 0.1, 0)
		for spot: String in spots:
			var near: Array[String] = []
			for group in stage.encounters:
				group.ambush = false
				for ghoul in group.ghouls:
					var away := ghoul.flat_to(spots[spot]).length()
					if away < group.wake_distance + SLACK and not ghoul.wall_between(spots[spot]):
						near.append("%s a %.1f m" % [group.name, away])
			stage.player.spawn_point = spots[spot]
			stage._reset_encounters()
			stage.player.respawn()
			for i in 240:
				await physics_frame
				for group in stage.encounters:
					if group.awake:
						near.append("%s despertou" % group.name)
				if not near.is_empty():
					break
			if not near.is_empty():
				failures += 1
			print("%s  %s: ninguém perto de %s %s" % ["ok   " if near.is_empty() else "FALHA", phase, spot, ", ".join(near)])
		stage.free()
		await physics_frame
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)
