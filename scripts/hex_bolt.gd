class_name HexBolt
extends BloodBolt
## Feitiço de Jonathan: um fogo-fátuo que se curva um pouco na direção de Matteo. Não se apara.

const HEX := {"damage": 16.0, "push": 4.0, "parryable": false}
const SPEED := 10.5
const GLOW := Color("c9c78a")
const GREEN := Color("73834a")
## Por quanto tempo ele ainda persegue, e quantos graus vira por segundo.
const SEEK_TIME := 0.7
const SEEK_TURN := 75.0


func _init() -> void:
	hit = HEX


func _build() -> void:
	for part: Array in [[0.32, GREEN, 0.0], [0.2, GLOW, 0.0], [0.2, GREEN, 0.32], [0.12, GREEN, 0.56]]:
		var spark := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3.ONE * part[0]
		mesh.material = Fx.flat(part[1])
		spark.mesh = mesh
		spark.position = Vector3.BACK * part[2] + (Vector3.UP * 0.12 if part[1] == GLOW else Vector3.ZERO)
		spark.rotation = Vector3(0.6, 0.8, 0.0)
		spark.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(spark)
	var glow := OmniLight3D.new()
	glow.light_color = GLOW
	glow.light_energy = 2.2
	glow.omni_range = 3.5
	add_child(glow)
	_point()


func _physics_process(delta: float) -> void:
	if _age < SEEK_TIME and not _spent:
		var wanted := target.global_position + Vector3.UP * 0.9 - global_position
		var angle := velocity.angle_to(wanted)
		if angle > 0.01:
			velocity = velocity.slerp(wanted.normalized() * velocity.length(), minf(1.0, deg_to_rad(SEEK_TURN) * delta / angle))
		_point()
	super(delta)


## A cauda fica para trás.
func _point() -> void:
	if not velocity.is_zero_approx():
		basis = Basis.looking_at(velocity.normalized())


func _splash() -> void:
	Fx.burst(get_parent(), global_position, GREEN, 12, 3.0)
	queue_free()
