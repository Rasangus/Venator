extends PoseAnimator
## Guarda curvada do ghoul.


func _guard() -> Dictionary:
	return {
		"pos": Vector3(0, -0.1, 0),
		"torso": Vector3(-34, 0, 0), "head": Vector3(30, 0, 0),
		"arm_l": Vector3(38, 0, -12), "elbow_l": Vector3(32, 0, 0),
		"arm_r": Vector3(38, 0, 12), "elbow_r": Vector3(32, 0, 0),
		"leg_l": Vector3(20, 0, 0), "knee_l": Vector3(-34, 0, 0),
		"leg_r": Vector3(20, 0, 0), "knee_r": Vector3(-34, 0, 0),
	}
