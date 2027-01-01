extends PoseAnimator
## Lobisomem: a junta "jaw" abre a boca e o rabo segue o corpo com atraso.

var _tail := Vector2.ZERO
var _tail_speed := Vector2.ZERO


func _ready() -> void:
	own_posture = 1.0
	super()


func _read_cycle() -> Dictionary:
	var cycle := super()
	cycle["jaw"] = Vector3(-12.0 - 4.0 * sin(Time.get_ticks_msec() * 0.004), 0, 0)
	return cycle


func _secondary(delta: float) -> void:
	_set_turn("Jaw", _basis("jaw"))
	# Mola: sobe quando ele corre ou se inclina e balança com o giro do tronco.
	var bend := _basis("torso").get_euler()
	var goal := Vector2(-minf(_speed, 8.0) * 0.07 + bend.x * 0.35, -bend.y * 0.5)
	_tail_speed += ((goal - _tail) * 90.0 - _tail_speed * 11.0) * delta
	_tail += _tail_speed * delta
	var hips := _turn("Hips").inverse()
	for i in 3:
		var turn := Basis.from_euler(Vector3(_tail.x, _tail.y, 0.0) * (1.0 if i == 0 else 0.45))
		_set_turn("Tail%d" % (i + 1), hips * turn if i == 0 else turn)
