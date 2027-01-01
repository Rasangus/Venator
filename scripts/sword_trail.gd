class_name SwordTrail
extends MeshInstance3D
## Rastro da lâmina: uma faixa entre as últimas posições da ponta e da base.

@export var blade: Node3D
@export var base_point := Vector3(0, 0.35, 0)
@export var tip_point := Vector3(0, 1.12, 0.1)
@export var color := Color("d8dcd2")
@export var samples := 7

const SUBDIVISIONS := 4

var active := false
var _points: Array[PackedVector3Array] = []
var _mesh := ImmediateMesh.new()


func _ready() -> void:
	top_level = true
	global_transform = Transform3D.IDENTITY
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	mesh = _mesh
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	extra_cull_margin = 100.0
	var material := Fx.flat(Color.WHITE)
	material.vertex_color_use_as_albedo = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material_override = material


func sample() -> void:
	if active:
		var at := blade.global_transform
		_points.append(PackedVector3Array([at * base_point, at * tip_point]))
	elif not _points.is_empty():
		_points.pop_front()
	while _points.size() > samples:
		_points.pop_front()
	_rebuild()


func _rebuild() -> void:
	_mesh.clear_surfaces()
	if _points.size() < 2:
		return
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	var last := _points.size() - 1
	for i in last:
		var a := _points[maxi(i - 1, 0)]
		var b := _points[i]
		var c := _points[i + 1]
		var d := _points[mini(i + 2, last)]
		for s in SUBDIVISIONS:
			var x := float(s) / SUBDIVISIONS
			_add(b[0].cubic_interpolate(c[0], a[0], d[0], x),
				b[1].cubic_interpolate(c[1], a[1], d[1], x), (i + x) / last)
	_add(_points[last][0], _points[last][1], 1.0)
	_mesh.surface_end()


func _add(base: Vector3, tip: Vector3, age: float) -> void:
	# O rastro afina e apaga em direção ao passado.
	_mesh.surface_set_color(Color(color, age * 0.75))
	_mesh.surface_add_vertex(tip.lerp(base, age * 0.75))
	_mesh.surface_set_color(Color(color, age * 0.75))
	_mesh.surface_add_vertex(tip)
