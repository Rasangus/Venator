class_name FootPlant
extends RefCounted
## Prende um pé ao chão. Enquanto apoiado, ele fica onde pisou, mesmo que o corpo ande ou gire;
## se o corpo se afasta demais, dá um passo curto até o lugar que a pose pede.

## Correção a somar à pose, no referencial do corpo.
var offset := Vector3.ZERO
var yaw := 0.0
var stepping := false
var planted := false

var _anchor := Vector3.ZERO
var _anchor_yaw := 0.0
var _time := 0.0
var _duration := 0.2
var _from := Vector3.ZERO
var _from_yaw := 0.0
var _lift := 0.0


func reset() -> void:
	offset = Vector3.ZERO
	yaw = 0.0
	stepping = false
	planted = false


## `sole` é a bola do pé pedida pela pose e `ground` leva do corpo ao mundo, sem inclinação.
## `reach` é a folga antes de dar um passo; zero só prende, como no meio de uma passada.
## Um pé espera o outro pousar e só se ergue se o outro estiver apoiado.
func advance(delta: float, sole: Vector3, ground: Transform3D, contact: bool, reach: float, duration: float, other: FootPlant) -> void:
	var facing := ground.basis.get_euler().y
	if stepping:
		_time += delta
		_lift = minf(_lift, 0.06) if other.planted else maxf(0.0, _lift - delta)
		var x := minf(_time / _duration, 1.0)
		var left := 1.0 - smoothstep(0.0, 1.0, x)
		offset = _from * left + Vector3.UP * sin(x * PI) * _lift * minf(1.0, _from.length() * 4.0)
		yaw = _from_yaw * left
		stepping = x < 1.0 and contact
		if stepping:
			return
	if not contact:
		planted = false
		offset *= exp(-11.0 * delta)
		yaw *= exp(-11.0 * delta)
		return
	offset.y *= exp(-25.0 * delta)
	if not planted:
		planted = true
		_anchor = ground * (sole + offset)
		_anchor_yaw = facing + yaw
	var error := ground.affine_inverse() * _anchor - sole
	error.y = 0.0
	if error.length() > 1.2:
		reset()
		return
	var twist := wrapf(_anchor_yaw - facing, -PI, PI)
	if reach > 0.0 and (error.length() > reach or absf(twist) > 0.6) and (not other.stepping or error.length() > 0.45):
		stepping = true
		planted = false
		_time = 0.0
		_duration = duration
		_lift = 0.07 if other.planted else 0.01
		_from = Vector3(error.x, offset.y, error.z)
		_from_yaw = twist
		return
	offset = error.limit_length(0.5) + Vector3.UP * offset.y
	yaw = clampf(twist, -0.8, 0.8)
