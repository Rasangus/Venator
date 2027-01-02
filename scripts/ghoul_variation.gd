class_name GhoulVariation
extends Ghoul
## O que os tipos de ghoul além do comum têm em comum: não pisam em buracos e sabem achar chão firme.


## Ponto do chão em `at`, ou Vector3.INF se ali houver buraco ou degrau alto.
func floor_at(at: Vector3) -> Vector3:
	var from := Vector3(at.x, global_position.y + 1.0, at.z)
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * 2.0, WALLS)
	var found := get_world_3d().direct_space_state.intersect_ray(query)
	return found.position if found else Vector3.INF


## Lugar em que ele cabe: chão firme, à vista de Matteo, longe de paredes e de outros ghouls e dentro do mapa de caminhos da fase.
func is_free_spot(at: Vector3) -> bool:
	var ground := floor_at(at)
	if ground == Vector3.INF or absf(ground.y - target.ground_point.y) > 0.6:
		return false
	# Dois corpos no mesmo lugar se expulsam com força.
	for other: Ghoul in get_tree().get_nodes_in_group("ghouls"):
		if other != self and Vector2(other.global_position.x - ground.x, other.global_position.z - ground.z).length() < 1.3:
			return false
	var space := get_world_3d().direct_space_state
	var chest := ground + Vector3.UP
	var sight := PhysicsRayQueryParameters3D.create(target.global_position + Vector3.UP, chest, WALLS)
	if not space.intersect_ray(sight).is_empty():
		return false
	# O corpo inteiro cabe? Raios não veem o móvel em que já começam dentro.
	var body := PhysicsShapeQueryParameters3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.45
	capsule.height = 1.7
	body.shape = capsule
	body.transform.origin = ground + Vector3.UP * 0.95
	body.collision_mask = WALLS
	if not space.intersect_shape(body, 1).is_empty():
		return false
	for i in 6:
		var edge := Vector3.FORWARD.rotated(Vector3.UP, TAU * i / 6.0) * 0.7
		if not space.intersect_ray(PhysicsRayQueryParameters3D.create(chest, chest + edge, WALLS)).is_empty() \
				or floor_at(ground + edge) == Vector3.INF:
			return false
	var map := get_world_3d().navigation_map
	if NavigationServer3D.map_get_iteration_id(map) > 0 and not NavigationServer3D.map_get_regions(map).is_empty():
		var near := NavigationServer3D.map_get_closest_point(map, ground)
		if Vector2(near.x - ground.x, near.z - ground.z).length() > 0.3:
			return false
	return true


func _move_body(wanted: Vector3, acceleration: float, delta: float) -> void:
	if wanted.length_squared() > 0.01 and is_on_floor() \
			and floor_at(global_position + wanted.normalized() * 0.8) == Vector3.INF:
		wanted = Vector3.ZERO
	super(wanted, acceleration, delta)
