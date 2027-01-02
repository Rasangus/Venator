extends SceneTree
## Nenhum golpe da Matriarca pode enfiar os braços no piso ou no parapeito.
## godot --headless --path . --fixed-fps 60 -s tests/matriarca_ponte_test.gd
## Com -- --clip=a,b, só esses; com --detalhe, mostra o pior de cada parte em cada golpe.

## A ponte vista da origem dela: meio e meia largura das muretas, altura delas e fundo do piso.
const PARAPETS := [0.0, -10.4]
const HALF := 0.35
const TOP := 1.17
const BOTTOM := -1.5
## Quanto pode afundar: a carne achata um pouco, e não se vê.
const LIMIT := 0.2
const STEP := 0.3
const SPOTS := [Vector2(0, -4.5), Vector2(0, -1.6), Vector2(0, -9), Vector2(4, -1.6), Vector2(4, -5), Vector2(8, -1.6), Vector2(8, -5), Vector2(8, -9),
	Vector2(-4, -1.6), Vector2(-4, -5), Vector2(-8, -1.6), Vector2(-8, -5), Vector2(-8, -9)]

var only := ""
var detail := false
var model: Node3D
## Pontos da malha: [parte, [[osso, peso, posição no osso], ...]]
var points: Array = []


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--clip="):
			only = arg.trim_prefix("--clip=")
		detail = detail or arg == "--detalhe"
	_run()


func _run() -> void:
	model = load("res://scenes/characters/matriarca_luta.tscn").instantiate()
	root.add_child(model)
	await process_frame
	_read_mesh()
	var failures := 0
	for clip: String in ["posture"] + MatriarcaMoves.CLIPS.keys():
		if only and clip not in only.split(","):
			continue
		var worst := {}
		for spot: Vector2 in (SPOTS if clip not in ["rise", "death", "posture", "broken"] else [SPOTS[0]]):
			_play(clip, spot, worst)
		var most := 0.0
		for part: String in worst:
			most = maxf(most, worst[part][0])
			if detail and worst[part][0] > 0.05:
				print("       %-14s %.2f m aos %.2f s, alvo %s, em %s" % ([part] + worst[part]))
		print("%s %s: %.2f m dentro da ponte" % ["ok    " if most <= LIMIT else "FALHA ", clip, most])
		failures += int(most > LIMIT)
	print("RESULTADO: %s" % ("OK" if failures == 0 else "%d FALHA(S)" % failures))
	quit(1 if failures else 0)


func _play(clip: String, spot: Vector2, worst: Dictionary) -> void:
	model.stop()
	model.target = Vector3(spot.x, 0, spot.y)
	if clip == "rise":
		model.play([[0.01, "lin", MatriarcaMoves.CLIPS.rise[0][2]]], true)
	for i in 50:
		model.advance(1.0 / 60.0, Vector3.ZERO)
	var length := 4.0
	if clip != "posture":
		model.play(MatriarcaMoves.CLIPS[clip], clip in ["broken", "death"])
		length = MatriarcaMoves.CLIPS[clip][-1][0] + (0.0 if clip in ["broken", "death"] else 0.4)
	for frame in int(length * 60.0):
		if clip != "posture" and frame == int(MatriarcaMoves.CLIPS[clip][-1][0] * 60.0):
			model.stop()
		model.advance(1.0 / 60.0, Vector3.ZERO)
		if frame % 3 == 0:
			_measure(frame / 60.0, spot, worst)


func _measure(time: float, spot: Vector2, worst: Dictionary) -> void:
	var skeleton: Skeleton3D = model.body.skeleton
	var poses: Array[Transform3D] = []
	var to_model := (model.transform * model.body.transform) as Transform3D
	to_model = to_model * model.body.global_transform.affine_inverse() * skeleton.global_transform
	for i in skeleton.get_bone_count():
		poses.append(to_model * skeleton.get_bone_global_pose(i))
	for point: Array in points:
		var at := Vector3.ZERO
		for bind: Array in point[1]:
			at += poses[bind[0]] * bind[2] * bind[1]
		if at.z > HALF or at.z < PARAPETS[1] - HALF or at.y < BOTTOM:
			continue
		var surface := TOP if PARAPETS.any(func(z: float) -> bool: return absf(at.z - z) < HALF) else 0.0
		var depth := surface - at.y
		if depth > worst.get(point[0], [0.0])[0]:
			worst[point[0]] = [depth, time, spot, at.snappedf(0.1)]


## Vértices e pontos ao longo das arestas: nos braços as faces são compridas.
func _read_mesh() -> void:
	var body: CharacterModel = model.body
	var skin := body.mesh.skin
	var found := {}
	for surface in body.mesh.mesh.get_surface_count():
		var arrays := body.mesh.mesh.surface_get_arrays(surface)
		var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bones: PackedInt32Array = arrays[Mesh.ARRAY_BONES]
		var weights: PackedFloat32Array = arrays[Mesh.ARRAY_WEIGHTS]
		var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX]
		var each := bones.size() / vertices.size()
		for i in range(0, indices.size(), 3):
			for e in 3:
				var a := indices[i + e]
				var b := indices[i + (e + 1) % 3]
				var steps := maxi(1, ceili(vertices[a].distance_to(vertices[b]) / STEP))
				for s in steps:
					var x := float(s) / steps
					var at := vertices[a].lerp(vertices[b], x)
					if found.has(at.snappedf(0.02)):
						continue
					found[at.snappedf(0.02)] = true
					var binds := []
					for end: Array in [[a, 1.0 - x], [b, x]]:
						for k in each:
							var weight: float = weights[end[0] * each + k] * end[1]
							if weight > 0.001:
								var bind := bones[end[0] * each + k]
								binds.append([_bone(skin, bind), weight, skin.get_bind_pose(bind) * vertices[end[0]]])
					binds.sort_custom(func(p: Array, q: Array) -> bool: return p[1] > q[1])
					points.append([body.skeleton.get_bone_name(binds[0][0]), binds])


func _bone(skin: Skin, bind: int) -> int:
	var bone := skin.get_bind_bone(bind)
	return bone if bone >= 0 else model.body.skeleton.find_bone(skin.get_bind_name(bind))
