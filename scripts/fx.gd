class_name Fx
## Partículas em cubos, feitas por código.

const BLOOD := Color("963a30")
const SPARK := Color("f6d08a")
const DUST := Color("75597a")
const ASH := Color("788a9c")
const HEAL := Color("9da362")


static func burst(parent: Node3D, at: Vector3, color: Color, amount := 14, speed := 4.0,
		direction := Vector3.UP, size := 0.07, lifetime := 0.45) -> void:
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
	particles.spread = 50.0
	particles.initial_velocity_min = speed * 0.4
	particles.initial_velocity_max = speed
	particles.scale_amount_min = 0.5
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	particles.finished.connect(particles.queue_free)
	# A posição vem antes de entrar na cena; depois, as partículas sairiam da origem.
	particles.position = parent.global_transform.affine_inverse() * at
	particles.emitting = true
	parent.add_child(particles)


static func flat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = color
	return material
