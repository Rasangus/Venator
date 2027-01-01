class_name Building
extends StaticBody3D
## Prédio que se abre como maquete quando fica entre a câmera e o jogador.

@export var cut_height := 1.0
## Até onde, para os lados da tela, a vista em volta do jogador fica livre.
@export var side_reach := 9.0
@export var open_time := 0.3
## Interiores: com o jogador em um destes cômodos (X e Z), esta parede fica sempre aberta.
@export var opens_for: Array[Rect2] = []

var _bounds := AABB()
var _meshes: Array[MeshInstance3D] = []
var _open := 0.0


func _ready() -> void:
	var solid := AABB()
	for child in get_children():
		if child is CollisionShape3D:
			var part: AABB = child.transform * child.shape.get_debug_mesh().get_aabb()
			solid = solid.merge(part) if solid.size else part
		if child is MeshInstance3D:
			var box: AABB = child.transform * child.get_aabb()
			_bounds = box if _meshes.is_empty() else _bounds.merge(box)
			_meshes.append(child)
	# A planta é a das paredes: degraus e beirais não contam, senão o prédio se abre para quem está na porta.
	if solid.size:
		_bounds.position = Vector3(solid.position.x, _bounds.position.y, solid.position.z)
		_bounds.size = Vector3(solid.size.x, _bounds.size.y, solid.size.z)


func _process(delta: float) -> void:
	var camera := get_viewport().get_camera_3d()
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if camera == null or player == null:
		return
	var goal := 1.0 if _faces_room(player.global_position) or _hides(player.global_position + Vector3.UP, camera.global_basis) else 0.0
	if _open == goal:
		return
	_open = move_toward(_open, goal, delta / open_time)
	var height := lerpf(_bounds.end.y + 1.0, cut_height, _open)
	for mesh in _meshes:
		mesh.set_instance_shader_parameter("visible_height", height)


func _faces_room(point: Vector3) -> bool:
	return opens_for.any(func(room: Rect2) -> bool: return room.has_point(Vector2(point.x, point.z)))


func _hides(point: Vector3, camera_axes: Basis) -> bool:
	var zone := _bounds.grow(1.0)
	var to_camera := global_basis.inverse() * camera_axes.z
	var center := to_local(point)
	# A folga vale para quem passa atrás; quem está encostado na fachada vê o prédio inteiro.
	if (_bounds if zone.has_point(center) else zone).intersects_ray(center, to_camera) != null:
		return true
	for step in [-1.0, -0.5, 0.5, 1.0]:
		var from := to_local(point + camera_axes.x * side_reach * step)
		# Um ponto dentro do prédio é fachada ao fundo, não algo tampado.
		if not zone.has_point(from) and zone.intersects_ray(from, to_camera) != null:
			return true
	return false
