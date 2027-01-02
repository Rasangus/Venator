class_name Fx
## Partículas em cubos, feitas por código.

const BLOOD := Color("963a30")
const SPARK := Color("f6d08a")
const DUST := Color("75597a")
const ASH := Color("788a9c")
const CINDER := Color("3b3f52")
const HEAL := Color("9da362")
const FLAME := Color("e89a50")
## Cura de Matteo.
const CURE := Color("c8503c")
const HOLY := Color("d8dcd2")


static func burst(parent: Node3D, at: Vector3, color: Color, amount := 14, speed := 4.0,
		direction := Vector3.UP, size := 0.07, lifetime := 0.45, spread := 50.0) -> void:
	var particles := CPUParticles3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * size
	mesh.material = flat(color)
	particles.mesh = mesh
	particles.amount = amount
	particles.one_shot = true
	particles.explosiveness = 0.95
	particles.lifetime = lifetime
	particles.direction = direction
	particles.spread = spread
	particles.initial_velocity_min = speed * 0.4
	particles.initial_velocity_max = speed
	particles.scale_amount_min = 0.5
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	particles.finished.connect(particles.queue_free)
	# A posição vem antes de entrar na cena; depois, as partículas sairiam da origem.
	particles.position = parent.global_transform.affine_inverse() * at
	particles.emitting = true
	parent.add_child(particles)


## Risco claro que a bala deixa por um instante.
static func tracer(parent: Node3D, from: Vector3, to: Vector3) -> void:
	var line := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.05, 0.05, maxf(from.distance_to(to), 0.05))
	mesh.material = flat(SPARK)
	line.mesh = mesh
	line.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	line.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	parent.add_child(line)
	line.look_at_from_position((from + to) * 0.5, to)
	var fade := line.create_tween()
	fade.tween_property(line, "scale", Vector3(0.1, 0.1, 1.0), 0.1)
	fade.tween_callback(line.queue_free)


## Virote em voo, rápido o bastante para o acerto parecer imediato.
static func bolt(parent: Node3D, from: Vector3, to: Vector3) -> void:
	var flying: Node3D = load("res://scenes/weapons/virote.tscn").instantiate()
	flying.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	parent.add_child(flying)
	flying.look_at_from_position(from, to)
	# A ponta do modelo aponta para Y+.
	flying.rotate_object_local(Vector3.RIGHT, -PI / 2)
	var flight := flying.create_tween()
	flight.tween_property(flying, "global_position", to, from.distance_to(to) / 45.0)
	flight.tween_callback(flying.queue_free)


static func flat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	return material


## Setor de círculo luminoso no chão, que some em `time`. Com arc = 360, um disco.
static func sector(parent: Node3D, at: Vector3, direction: Vector3, reach: float, arc: float, color: Color, time: float) -> void:
	var shape := _sector_shape(direction, reach, arc, color)
	shape.position = parent.global_transform.affine_inverse() * (at + Vector3.UP * 0.08)
	parent.add_child(shape)
	var fade := shape.create_tween()
	fade.tween_property(shape.material_override, "albedo_color:a", 0.0, time)
	fade.tween_callback(shape.queue_free)


static func _sector_shape(direction: Vector3, reach: float, arc: float, color: Color) -> MeshInstance3D:
	var points := PackedVector3Array()
	var steps := maxi(4, roundi(arc / 12.0))
	for i in steps:
		points.append(Vector3.ZERO)
		for edge: int in [i, i + 1]:
			var angle := deg_to_rad(lerpf(arc * 0.5, -arc * 0.5, float(edge) / steps))
			points.append(direction.normalized().rotated(Vector3.UP, angle) * reach)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = points
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var material := flat(color)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	var shape := MeshInstance3D.new()
	shape.mesh = mesh
	shape.material_override = material
	shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shape.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return shape


## Disco no chão que fica até ser retirado, filho de `parent` e na origem dele.
static func disc(parent: Node3D, radius: float, color: Color) -> MeshInstance3D:
	var shape := _sector_shape(Vector3.FORWARD, radius, 360.0, color)
	shape.position.y = 0.08
	parent.add_child(shape)
	return shape


## Disco que se abre de um raio a outro enquanto some.
static func pulse(parent: Node3D, at: Vector3, from: float, to: float, color: Color, time: float) -> void:
	var shape := _sector_shape(Vector3.FORWARD, 1.0, 360.0, color)
	shape.position = parent.global_transform.affine_inverse() * (at + Vector3.UP * 0.08)
	shape.scale = Vector3.ONE * from
	parent.add_child(shape)
	var spread := shape.create_tween()
	spread.tween_property(shape, "scale", Vector3.ONE * to, time)
	spread.parallel().tween_property(shape.material_override, "albedo_color:a", 0.0, time)
	spread.tween_callback(shape.queue_free)


## Clarão que ilumina o cenário por um instante.
static func light(parent: Node3D, at: Vector3, color: Color, energy: float, reach: float, time: float) -> void:
	var lamp := OmniLight3D.new()
	lamp.light_color = color
	lamp.light_energy = energy
	lamp.omni_range = reach
	lamp.position = parent.global_transform.affine_inverse() * at
	parent.add_child(lamp)
	var fade := lamp.create_tween()
	fade.tween_property(lamp, "light_energy", 0.0, time)
	fade.tween_callback(lamp.queue_free)


## Explosão do fogo grego: o disco mostra a área atingida.
static func blast(parent: Node3D, at: Vector3, radius: float) -> void:
	sector(parent, at, Vector3.FORWARD, radius, 360.0, Color(FLAME, 0.75), 0.4)
	light(parent, at + Vector3.UP * 1.5, FLAME, 9.0, radius * 3.0, 0.7)
	burst(parent, at + Vector3.UP * 0.3, SPARK, 40, 9.0, Vector3.UP, 0.16, 0.45, 90.0)
	burst(parent, at + Vector3.UP * 0.3, FLAME, 60, 7.0, Vector3.UP, 0.24, 0.6, 80.0)
	burst(parent, at + Vector3.UP * 0.5, BLOOD, 30, 5.0, Vector3.UP, 0.22, 0.8, 60.0)
	burst(parent, at + Vector3.UP * 0.8, Color("3b3f52"), 24, 3.0, Vector3.UP, 0.3, 1.2, 40.0)
	var fire := flames(radius * 0.7, 44)
	fire.position = parent.global_transform.affine_inverse() * at
	parent.add_child(fire)
	var end := fire.create_tween()
	end.tween_interval(0.9)
	end.tween_property(fire, "emitting", false, 0.0)
	end.tween_interval(0.8)
	end.tween_callback(fire.queue_free)


## Contorno de um círculo no chão, sem posição nem duração.
static func ring(radius: float, width: float, color: Color) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.outer_radius = radius
	mesh.inner_radius = radius - width
	mesh.rings = 40
	mesh.ring_segments = 3
	mesh.material = flat(color)
	var shape := MeshInstance3D.new()
	shape.mesh = mesh
	shape.scale.y = 0.2
	shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shape.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	return shape


## Monte que sobra de quem a cruz desfez.
static func ash_pile(girth: float) -> Node3D:
	var pile := Node3D.new()
	var size := 1.35 + girth
	for part: Array in [[0.55, 0.14, Vector3.ZERO, CINDER], [0.34, 0.24, Vector3(0.06, 0, -0.05), ASH], [0.22, 0.1, Vector3(-0.5, 0, 0.3), CINDER]]:
		var heap := MeshInstance3D.new()
		var mesh := CylinderMesh.new()
		mesh.bottom_radius = part[0] * size
		mesh.top_radius = part[0] * size * 0.25
		mesh.height = part[1] * size
		mesh.radial_segments = 7
		mesh.rings = 0
		var material := StandardMaterial3D.new()
		material.albedo_color = part[3]
		mesh.material = material
		heap.mesh = mesh
		heap.position = part[2] * size + Vector3.UP * mesh.height * 0.5
		pile.add_child(heap)
	return pile


## Água benta que se quebra: respingo claro, sem nada que continue depois.
static func holy_splash(parent: Node3D, at: Vector3, radius: float) -> void:
	sector(parent, at, Vector3.FORWARD, radius, 360.0, Color(HOLY, 0.7), 0.45)
	light(parent, at + Vector3.UP * 1.2, HOLY, 7.0, radius * 2.6, 0.5)
	burst(parent, at + Vector3.UP * 0.2, HOLY, 60, 7.5, Vector3.UP, 0.13, 0.6, 75.0)
	burst(parent, at + Vector3.UP * 0.2, ASH, 36, 5.0, Vector3.UP, 0.17, 0.7, 60.0)
	burst(parent, at + Vector3.UP * 0.4, SPARK, 16, 4.0, Vector3.UP, 0.08, 0.8, 50.0)


## Labaredas contínuas, do amarelo ao vermelho, em volta da origem.
static func flames(radius: float, amount: int) -> CPUParticles3D:
	var fire := CPUParticles3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * 0.17
	var material := flat(Color.WHITE)
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	mesh.material = material
	fire.mesh = mesh
	fire.amount = amount
	fire.lifetime = 0.6
	fire.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	fire.emission_box_extents = Vector3(radius, 0.1, radius)
	fire.direction = Vector3.UP
	fire.spread = 12.0
	fire.gravity = Vector3.UP * 2.0
	fire.initial_velocity_min = 0.8
	fire.initial_velocity_max = 2.2
	fire.scale_amount_min = 0.5
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 1))
	shrink.add_point(Vector2(1, 0.2))
	fire.scale_amount_curve = shrink
	var colors := Gradient.new()
	colors.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
	colors.offsets = PackedFloat32Array([0.0, 0.3, 0.7])
	colors.colors = PackedColorArray([SPARK, FLAME, BLOOD])
	fire.color_ramp = colors
	fire.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return fire
