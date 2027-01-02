extends "res://scripts/variation_model.gd"
## Gárgula: os ossos dos braços são as asas. Batem no ar e se fecham nas costas no chão.

const FOLDED := {"arm": Vector3(-34, 24, 16), "elbow": Vector3(10, 0, 6)}
## Pernas soltas e corpo inclinado enquanto voa.
const FLY := [[0.25, "io", {"torso": Vector3(-38, 0, 0), "head": Vector3(34, 0, 0), "pos": Vector3(0, 0.05, 0), "root": Vector3.ZERO,
	"leg_l": Vector3(-24, 0, -6), "knee_l": Vector3(-40, 0, 0), "leg_r": Vector3(-34, 0, 6), "knee_r": Vector3(-58, 0, 0)}]]

var lift := 0.0
var _beat := 0.0


func advance(delta: float, motion: Vector3) -> void:
	var open := smoothstep(0.1, 0.5, lift)
	_beat += delta * lerpf(9.0, 13.0, clampf(motion.length() / 5.0, 0.0, 1.0))
	var flap := sin(_beat)
	# Em T, para a frente e para trás do peito inclinado: a batida.
	var arm: Vector3 = FOLDED.arm.lerp(Vector3(0, -10.0 - 46.0 * flap, 92), open)
	var elbow: Vector3 = FOLDED.elbow.lerp(Vector3(0, 0, 14.0 + 22.0 * cos(_beat)), open)
	carry = {"arm_r": arm, "elbow_r": elbow, "arm_l": Vector3(arm.x, -arm.y, -arm.z), "elbow_l": Vector3(elbow.x, -elbow.y, -elbow.z)}
	if open > 0.5 and _clip.is_empty():
		play(FLY)
		_attacking = false
		relax = 0.0
	elif open < 0.5 and _clip == FLY:
		stop()
	super(delta, motion)
	position.y += lift + 0.1 * open * -cos(_beat)
