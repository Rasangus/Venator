class_name Bonfire
extends Interactable
## Ponto de descanso. Acesa na primeira vez; depois disso, Matteo descansa nela.

var lit := false
var _time := 0.0

@onready var _flame: Node3D = $Chama
@onready var _light: OmniLight3D = $Luz
@onready var _energy := _light.light_energy


func ignite() -> void:
	lit = true
	label = "Descansar"
	_flame.show()
	_light.show()
	Sfx.play(self, "fogueira_acende")
	Fx.burst(self, global_position + Vector3.UP * 0.5, Fx.SPARK, 24, 4.0, Vector3.UP, 0.07, 0.8)
	_add_embers()
	var crackle := AudioStreamPlayer3D.new()
	crackle.stream = Sfx.looped("fogueira")
	crackle.bus = Sfx.BUS
	crackle.unit_size = 4.0
	add_child(crackle)
	crackle.play()


func _process(delta: float) -> void:
	if not lit:
		return
	# A chama muda em saltos, como numa animação de poucos quadros.
	_time += delta
	if _time < 0.11:
		return
	_time = 0.0
	_light.light_energy = _energy * randf_range(0.88, 1.08)
	for tongue: Node3D in _flame.get_children():
		tongue.scale = Vector3(randf_range(0.85, 1.1), randf_range(0.75, 1.25), randf_range(0.85, 1.1))


func _add_embers() -> void:
	var embers := CPUParticles3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3.ONE * 0.05
	mesh.material = Fx.flat(Fx.SPARK)
	embers.mesh = mesh
	embers.amount = 7
	embers.lifetime = 1.6
	embers.direction = Vector3.UP
	embers.spread = 20.0
	embers.gravity = Vector3(0.3, 0.6, 0)
	embers.initial_velocity_min = 0.5
	embers.initial_velocity_max = 1.3
	embers.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	embers.position = Vector3.UP * 0.7
	add_child(embers)
