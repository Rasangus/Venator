class_name StageMap
extends RefCounted
## O que o mapa (M) sabe da fase: o chão alcançável, tirado da malha de caminhos do Stage, e o que Matteo já viu.
## Nada é desenhado à mão: mudar o cenário muda o mapa.

## Metros por célula.
const CELL := 0.5
## Até onde Matteo enxerga, em metros. Paredes e portões fechados tapam o resto.
const SIGHT := 10.0
## Células reveladas por quadro, no máximo, para a exploração não pesar.
const BUDGET := 250
## Maior buraco no chão que o mapa ignora, em células (5 m²).
const SMALL_HOLE := 20
const SIDES: Array[Vector2i] = [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]

## Área do chão, em células.
var rect := Rect2i()
## Um byte por célula de `rect`: 1 onde há chão alcançável; 1 onde Matteo já viu.
var floor_cells := PackedByteArray()
var seen := PackedByteArray()
## Verdadeiro depois que o jogador abriu o mapa uma vez; a dica não aparece mais.
static var consulted := false

var _stage: Stage
## Células que cada portão fecha.
var _gates := {}
var _blocked := {}
var _wave: Array[Vector2i] = []
var _reached := {}
var _center := Vector2.INF


func _init(stage: Stage, paths: NavigationMesh) -> void:
	_stage = stage
	_read_floor(paths)
	for gate in gates():
		var cells: Array[Vector2i] = []
		var shape: CollisionShape3D = gate.get_node("Collision")
		var box: AABB = gate.transform * shape.transform * shape.shape.get_debug_mesh().get_aabb()
		var low := cell_at(box.position)
		var high := cell_at(box.end)
		for z in range(low.y, high.y + 1):
			for x in range(low.x, high.x + 1):
				cells.append(Vector2i(x, z))
		_gates[gate] = cells
	_restore(Progress.maps.get(stage.scene_file_path, {}))


static func cell_at(point: Vector3) -> Vector2i:
	return Vector2i(floori(point.x / CELL), floori(point.z / CELL))


func is_floor(cell: Vector2i) -> bool:
	return rect.has_point(cell) and floor_cells[_index(cell)] == 1


func is_seen(cell: Vector2i) -> bool:
	return rect.has_point(cell) and seen[_index(cell)] == 1


## Há algo já visto a até `reach` metros do ponto?
func knows(point: Vector3, reach := 1.5) -> bool:
	var middle := cell_at(point)
	var steps := ceili(reach / CELL)
	for z in range(-steps, steps + 1):
		for x in range(-steps, steps + 1):
			if is_seen(middle + Vector2i(x, z)):
				return true
	return false


## Limites do que já foi visto, no plano da câmera: X - Z na horizontal, (X + Z) / 2 na vertical.
func seen_on_screen() -> Rect2:
	var low := Vector2.INF
	var high := -Vector2.INF
	var at := seen.find(1)
	while at >= 0:
		var x := (rect.position.x + at % rect.size.x) * CELL
		var z := (rect.position.y + at / rect.size.x) * CELL
		low = low.min(Vector2(x - z - CELL, (x + z) / 2.0))
		high = high.max(Vector2(x - z + CELL, (x + z) / 2.0 + CELL))
		at = seen.find(1, at + 1)
	return Rect2(low, high - low) if low.is_finite() else Rect2()


## Portões que abrem durante a fase. Os de Edificios são cenário, e a névoa dos chefes não conta.
func gates() -> Array[Gate]:
	var found: Array[Gate] = []
	for child in _stage.get_children():
		if child is Gate and child is not FogWall:
			found.append(child)
	return found


## Revela aos poucos o que está em volta de `point`. Chamado a cada quadro de física.
func explore(point: Vector3) -> void:
	if _wave.is_empty():
		var at := Vector2(point.x, point.z)
		if at.distance_to(_center) < 1.0:
			return
		var start := _floor_near(cell_at(point))
		if not is_floor(start):
			return
		_center = at
		_blocked.clear()
		for gate: Gate in _gates:
			if not gate.opened:
				for cell in _gates[gate]:
					_blocked[cell] = true
		_reached = {start: true}
		_wave = [start]
	for i in BUDGET:
		if _wave.is_empty():
			return
		var cell: Vector2i = _wave.pop_back()
		seen[_index(cell)] = 1
		for side in SIDES:
			var next := cell + side
			if not _reached.has(next) and is_floor(next) and not _blocked.has(next) \
					and (Vector2(next) * CELL).distance_to(_center) < SIGHT:
				_reached[next] = true
				_wave.append(next)


## Áreas com nome de que Matteo já viu parte: filhos de "Areas", na cena da fase, com os metadados
## `rect` (X e Z, em metros) e `label`.
func known_areas() -> Array[Node]:
	var areas := _stage.get_node_or_null("Areas")
	if areas == null:
		return []
	return areas.get_children().filter(func(area: Node) -> bool: return area.get_meta("label", "") != "" and _saw_part(area.get_meta("rect")))


## Viu ao menos um quarto do lado menor, a partir do centro? Espiar pela porta não basta.
func _saw_part(area: Rect2) -> bool:
	var middle := area.get_center()
	return knows(Vector3(middle.x, 0, middle.y), minf(area.size.x, area.size.y) / 4.0)


## Para Progress guardar.
func memory() -> Dictionary:
	return {"rect": rect, "seen": seen.compress(FileAccess.COMPRESSION_ZSTD)}


func _restore(saved: Dictionary) -> void:
	if not (saved.get("rect") is Rect2i and saved.get("seen") is PackedByteArray):
		return
	var before: Rect2i = saved.rect
	var cells: PackedByteArray = saved.seen.decompress(before.get_area(), FileAccess.COMPRESSION_ZSTD)
	if cells.size() != before.get_area():
		return
	# Se a fase mudou de tamanho entre versões, vale o que ainda é chão.
	var common := rect.intersection(before)
	for z in range(common.position.y, common.end.y):
		for x in range(common.position.x, common.end.x):
			var cell := Vector2i(x, z)
			if cells[(z - before.position.y) * before.size.x + x - before.position.x] == 1 and is_floor(cell):
				seen[_index(cell)] = 1


func _index(cell: Vector2i) -> int:
	return (cell.y - rect.position.y) * rect.size.x + cell.x - rect.position.x


func _floor_near(cell: Vector2i) -> Vector2i:
	for reach in 4:
		for z in range(-reach, reach + 1):
			for x in range(-reach, reach + 1):
				if is_floor(cell + Vector2i(x, z)):
					return cell + Vector2i(x, z)
	return cell


## Passa a malha de caminhos para células e guarda só o que se alcança a partir de Matteo, com os portões abertos.
func _read_floor(paths: NavigationMesh) -> void:
	var points := paths.get_vertices()
	var found := {}
	for i in paths.get_polygon_count():
		var corners := PackedVector2Array()
		var low := Vector2.INF
		var high := -Vector2.INF
		# Topos de muros e telhados também entram na malha de caminhos.
		if absf(points[paths.get_polygon(i)[0]].y - _stage.player.position.y) > 0.7:
			continue
		for index in paths.get_polygon(i):
			var corner := Vector2(points[index].x, points[index].z) / CELL
			corners.append(corner)
			low = low.min(corner)
			high = high.max(corner)
		for z in range(floori(low.y), ceili(high.y)):
			for x in range(floori(low.x), ceili(high.x)):
				if Geometry2D.is_point_in_polygon(Vector2(x + 0.5, z + 0.5), corners):
					found[Vector2i(x, z)] = true
	var start := cell_at(_stage.player.position)
	if not found.has(start) and found:
		var nearest: Vector2i = found.keys()[0]
		for cell: Vector2i in found:
			if cell.distance_squared_to(start) < nearest.distance_squared_to(start):
				nearest = cell
		start = nearest
	var reachable := {start: true}
	var wave: Array[Vector2i] = [start]
	while wave:
		var cell: Vector2i = wave.pop_back()
		for side in SIDES:
			if found.has(cell + side) and not reachable.has(cell + side):
				reachable[cell + side] = true
				wave.append(cell + side)
	# A malha para a meio metro das paredes: uma célula a mais para cada lado devolve o chão inteiro.
	var whole := reachable.duplicate()
	for cell: Vector2i in reachable:
		for z in range(-1, 2):
			for x in range(-1, 2):
				whole[cell + Vector2i(x, z)] = true
	rect = Rect2i(start, Vector2i.ONE)
	for cell: Vector2i in whole:
		rect = rect.expand(cell)
	rect.size += Vector2i.ONE
	floor_cells.resize(rect.get_area())
	seen.resize(rect.get_area())
	for cell: Vector2i in whole:
		floor_cells[_index(cell)] = 1
	_fill_small_holes()


## Móveis e barris deixam buracos pequenos no chão, que no mapa viram sujeira.
func _fill_small_holes() -> void:
	var checked := {}
	for i in floor_cells.size():
		var first := rect.position + Vector2i(i % rect.size.x, i / rect.size.x)
		if floor_cells[i] == 1 or checked.has(first):
			continue
		checked[first] = true
		var hole: Array[Vector2i] = [first]
		var inside := true
		var next := 0
		while next < hole.size():
			for side in SIDES:
				var cell := hole[next] + side
				if not rect.has_point(cell):
					inside = false
				elif floor_cells[_index(cell)] == 0 and not checked.has(cell):
					checked[cell] = true
					hole.append(cell)
			next += 1
		if inside and hole.size() <= SMALL_HOLE:
			for cell in hole:
				floor_cells[_index(cell)] = 1
