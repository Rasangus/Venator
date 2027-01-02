extends PoseAnimator
## Van Der Linden, chefe da cidade: uma besta de mão em cada mão. Nos clipes, "sword" gira a da direita
## e "sword_l" a da esquerda; -180 as alinha ao antebraço. "spin" gira o corpo.

## Ponta do virote, a partir da empunhadura.
const MUZZLE := Vector3(0, 0.46, 0.08)

@onready var _left: Node3D = $SwordL


func _ready() -> void:
	_sword_idle = Vector3(-150, 0, 0)
	super()
	set_burning(false)


## Ponto da ponta da besta "r" ou "l", no mundo.
func muzzle(side: String) -> Vector3:
	return _bow(side).global_transform * MUZZLE


func set_loaded(side: String, loaded: bool) -> void:
	_bow(side).get_node(^"Virote").visible = loaded


## Virotes em chamas, da segunda fase em diante.
func set_burning(burning: bool) -> void:
	for bow: Node3D in [sword, _left]:
		bow.get_node(^"Virote/Fogo").visible = burning


func advance(delta: float, motion: Vector3) -> void:
	super(delta, motion)
	# Uma volta inteira termina onde começou; fora do clipe não há giro a desfazer.
	if not _clip_has("spin"):
		_pose["spin"] = Vector3.ZERO
	body.rotation.y = deg_to_rad(_pose["spin"].y)


func _bow(side: String) -> Node3D:
	return sword if side == "r" else _left


func _read_cycle() -> Dictionary:
	var cycle := super()
	cycle["sword_l"] = _sword_idle
	cycle["spin"] = Vector3.ZERO
	return cycle


func _secondary(delta: float) -> void:
	_swing_coat("Coat", delta)


func _place_props() -> void:
	super()
	_hold_weapon(_left, "sword_l", "l")
	var flicker := 0.8 + 0.35 * sin(Time.get_ticks_msec() * 0.031) * sin(Time.get_ticks_msec() * 0.017)
	for bow: Node3D in [sword, _left]:
		var fire: Node3D = bow.get_node(^"Virote/Fogo")
		if fire.visible:
			fire.scale = Vector3(1.0, flicker + 0.2, 1.0)
