class_name CrossBeam
extends Node3D
## A luz da cruz: um cone contínuo à frente de Matteo, que para nas paredes. Player o move e o encerra;
## aqui fica só o que se vê e ouve.

const RAYS := 18
## Raios mais fortes, entre os do cone.
const BRIGHT := 7

var reach := 0.0
var arc := 0.0

var _age := 0.0
var _mesh := ImmediateMesh.new()
var _floor := Fx.flat(Fx.SPARK)
var _light := OmniLight3D.new()
var _sparks := CPUParticles3D.new()
var _voice := AudioStreamPlayer3D.new()


func _ready() -> void:
	_floor.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_floor.vertex_color_use_as_albedo = true
	_floor.cull_mode = BaseMaterial3D.CULL_DISABLED
	var shape := MeshInstance3D.new()
	shape.mesh = _mesh
	shape.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shape)
	_light.light_color = Fx.SPARK
	_light.omni_range = reach * 1.5
	_light.position = Vector3(0, 1.6, -2.0)
	add_child(_light)
	var grain := BoxMesh.new()
	grain.size = Vector3.ONE * 0.1
	grain.material = Fx.flat(Fx.HOLY)
	_sparks.mesh = grain
	_sparks.amount = 80
	_sparks.lifetime = 0.55
	_sparks.local_coords = true
	_sparks.position = Vector3(0, 1.45, -0.7)
	_sparks.direction = Vector3.FORWARD
	_sparks.spread = arc * 0.5
	_sparks.flatness = 0.8
	_sparks.gravity = Vector3.ZERO
	_sparks.initial_velocity_min = reach * 0.9
	_sparks.initial_velocity_max = reach * 1.6
	_sparks.scale_amount_min = 0.4
	_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_sparks)
	_voice.stream = Sfx._pick("cruz")
	_voice.bus = Sfx.BUS
	_voice.volume_db = 2.0
	_voice.unit_size = CameraRig.EAR_DISTANCE
	_voice.attenuation_filter_cutoff_hz = 20500.0
	add_child(_voice)
	_voice.play()


## Põe a luz diante de Matteo. Chamado a cada quadro de física.
func follow(at: Vector3, yaw: float, delta: float) -> void:
	_age += delta
	global_position = at
	rotation.y = yaw
	reset_physics_interpolation()
	# Cresce depressa ao acender e treme como chama.
	var grown := reach * smoothstep(0.0, 0.18, _age)
	_floor.albedo_color.a = 0.9 + 0.1 * sin(_age * 23.0)
	_light.light_energy = 5.0 + sin(_age * 31.0)
	var edge: Array[Vector3] = []
	var space := get_world_3d().direct_space_state
	for i in RAYS + 1:
		var ray := Vector3.FORWARD.rotated(Vector3.UP, deg_to_rad(arc * (0.5 - float(i) / RAYS)))
		var from := at + Vector3.UP
		var query := PhysicsRayQueryParameters3D.create(from, from + global_basis * ray * grown, Fighter.WALLS)
		var found := space.intersect_ray(query)
		edge.append(ray * (from.distance_to(found.position) if found else grown))
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _floor)
	for i in RAYS:
		for point: Vector3 in [Vector3.ZERO, edge[i], edge[i + 1]]:
			# Some com a distância, para não cobrir o chão nem quem está nele.
			_mesh.surface_set_color(Color(1, 1, 1, lerpf(0.42, 0.08, point.length() / reach)))
			_mesh.surface_add_vertex(point + Vector3.UP * 0.08)
	_mesh.surface_end()
	# Raios que saem da cruz e varrem o cone.
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, Fx.flat(Fx.SPARK))
	var origin := Vector3(0, 1.55, -0.6)
	for i in BRIGHT:
		var place := (float(i) + 0.5 + 0.45 * sin(_age * 5.0 + i * 1.9)) / BRIGHT * RAYS
		var index := clampi(floori(place), 0, RAYS - 1)
		var end := edge[index].lerp(edge[index + 1], place - index) + Vector3.UP * (0.5 + 0.4 * sin(_age * 7.0 + i * 2.3))
		var side := (end - origin).cross(Vector3.UP).normalized() * 0.05
		for point: Vector3 in [origin, end - side, end + side]:
			_mesh.surface_add_vertex(point)
	_mesh.surface_end()


## Apaga aos poucos, também o som.
func end() -> void:
	_mesh.clear_surfaces()
	_sparks.emitting = false
	var fade := create_tween().set_parallel()
	fade.tween_property(_light, "light_energy", 0.0, 0.25)
	fade.tween_property(_voice, "volume_db", -50.0, 0.35)
	fade.chain().tween_callback(queue_free)
