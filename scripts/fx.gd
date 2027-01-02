class_name Fx
## Partículas em cubos, feitas por código.

const BLOOD := Color("963a30")
const SPARK := Color("f6d08a")
const DUST := Color("75597a")
const ASH := Color("788a9c")
const HEAL := Color("9da362")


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
