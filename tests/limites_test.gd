extends SceneTree
## Procura por onde Matteo sairia do mapa e portões que atravessam a parede, em todas as fases.
## godot --headless --path . --fixed-fps 60 -s tests/limites_test.gd [-- --fase=ponte, cidade, hospital, floresta ou mansao]

const PHASES := {"ponte": "res://scenes/ponte_world.tscn", "cidade": "res://scenes/cidade_world.tscn",
	"hospital": "res://scenes/hospital_world.tscn", "floresta": "res://scenes/floresta_world.tscn",
	"mansao": "res://scenes/mansao_world.tscn"}
## Lugares em que cair é de propósito (X e Z).
const PITS := {"ponte": [Rect2(-6.5, -95, 7.6, 12)], "cidade": [], "hospital": [], "floresta": [], "mansao": []}
const STEP := 0.25
## Daqui em diante a fase já acabou.
const EXIT_Z := {"ponte": Bridge.EXIT_Z, "cidade": -INF, "hospital": Hospital.EXIT_Z, "floresta": Forest.EXIT_Z, "mansao": Mansion.EXIT_Z}

var failures := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	ItemScene.enabled = false # tests/cenas_test.gd cuida delas
	var only := ""
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--fase="):
			only = arg.trim_prefix("--fase=")
	for phase: String in PHASES:
		if only in ["", phase]:
			await _test_phase(phase)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _test_phase(phase: String) -> void:
	var stage: Stage = load(PHASES[phase]).instantiate()
	root.add_child(stage)
	await physics_frame
	await physics_frame
	for fighter in get_nodes_in_group("ghouls") + [stage.player]:
		fighter.collision_layer = 0
	_flood(stage, phase, "fechados")
	for gate: Node3D in stage.find_children("*", "Node3D", true, false).filter(func(node: Node) -> bool: return node is Gate):
		if gate is Gate and gate.has_node("Esquerda"):
			await _test_gate(stage, gate)
		if gate is Gate:
			# Os que ficam em Edificios são cenário e nunca abrem.
			var decoration := gate.get_parent().name == "Edificios"
			for shape in gate.find_children("Collision", "CollisionShape3D", false, false):
				shape.disabled = not decoration
	await physics_frame
	await physics_frame
	_flood(stage, phase, "abertos")
	stage.queue_free()
	await physics_frame


## Espalha-se pelo chão como Matteo andaria e acusa onde dá para ficar sem chão embaixo.
func _flood(stage: Stage, phase: String, gates: String) -> void:
	var space := stage.get_world_3d().direct_space_state
	var body := CapsuleShape3D.new()
	body.radius = 0.33
	body.height = 1.5
	var fits := PhysicsShapeQueryParameters3D.new()
	fits.shape = body
	fits.collision_mask = 1
	var start := Vector2i((Vector2(stage.player.position.x, stage.player.position.z) / STEP).round())
	var seen := {start: true}
	var open: Array[Vector2i] = [start]
	var leaks: Array[Vector2] = []
	while open and seen.size() < 400000:
		var cell: Vector2i = open.pop_back()
		var at := Vector2(cell) * STEP
		var down := PhysicsRayQueryParameters3D.create(Vector3(at.x, 0.6, at.y), Vector3(at.x, -1.0, at.y), 1)
		if space.intersect_ray(down).is_empty():
			if not PITS[phase].any(func(pit: Rect2) -> bool: return pit.has_point(at)):
				leaks.append(at)
			continue
		for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var next := cell + side
			if seen.has(next) or (next.y * STEP < EXIT_Z[phase] and (phase != "hospital" or absf(next.x * STEP) < 6.0)):
				continue
			seen[next] = true
			fits.transform.origin = Vector3(next.x * STEP, 1.05, next.y * STEP)
			if space.intersect_shape(fits, 1).is_empty():
				open.append(next)
	_check(leaks.is_empty(), "%s: sem saída do mapa com os portões %s (%d pontos vistos)%s" % [
		phase, gates, seen.size(), "" if leaks.is_empty() else ": " + str(leaks.slice(0, 6))])


## Gira as folhas de verdade e confere se alguma entra em outra malha do cenário.
func _test_gate(stage: Stage, gate: Gate) -> void:
	var around := StaticBody3D.new()
	around.collision_layer = 1 << 10
	stage.add_child(around)
	var sources := {}
	for mesh: MeshInstance3D in stage.find_children("*", "MeshInstance3D", true, false):
		var near := mesh.global_transform * mesh.get_aabb()
		if mesh.mesh is PlaneMesh or stage.player.is_ancestor_of(mesh) or near.end.y < 0.1 or near.size.length() > 120.0 \
				or not near.intersects(AABB(gate.global_position - Vector3(4, 0, 4), Vector3(8, 7, 8))) \
				or gate.get_node("Esquerda").is_ancestor_of(mesh) or gate.get_node("Direita").is_ancestor_of(mesh):
			continue
		var shape := CollisionShape3D.new()
		shape.shape = mesh.mesh.create_convex_shape()
		around.add_child(shape)
		shape.global_transform = mesh.global_transform
		sources[shape] = mesh
	await physics_frame
	await physics_frame
	var space := stage.get_world_3d().direct_space_state
	var hits := {}
	gate.open()
	for frame in 150:
		await physics_frame
		await process_frame
		for leaf: String in ["Esquerda", "Direita"]:
			for mesh: MeshInstance3D in gate.get_node(leaf).find_children("*", "MeshInstance3D", true, false):
				var query := PhysicsShapeQueryParameters3D.new()
				query.shape = BoxShape3D.new()
				query.shape.size = (mesh.get_aabb().size - Vector3.ONE * 0.05).maxf(0.01)
				query.transform = mesh.global_transform
				query.collision_mask = 1 << 10
				for hit in space.intersect_shape(query, 4):
					var other: Node = sources[around.shape_owner_get_owner(around.shape_find_owner(hit.shape))]
					hits["%s em %s/%s" % [mesh.name, other.get_parent().name, other.name]] = true
	_check(hits.is_empty(), "%s abre sem atravessar nada %s" % [gate.name, hits.keys() if hits else ""])
	around.queue_free()


func _check(ok: bool, label: String) -> void:
	print(("ok     " if ok else "FALHA  ") + label)
	if not ok:
		failures += 1
