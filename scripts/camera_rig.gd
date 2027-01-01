class_name CameraRig
extends Node3D
## Câmera em terceira pessoa: segue o alvo e gira com o mouse.

@export var target: Node3D
@export var height := 1.6
@export var mouse_sensitivity := 0.0025
@export var follow_speed := 12.0
@export_range(-89, 0) var min_pitch := -60.0
@export_range(0, 89) var max_pitch := 35.0

@onready var arm: SpringArm3D = $Arm


func _ready() -> void:
	if target is CollisionObject3D:
		arm.add_excluded_object(target.get_rid())
	snap_to_target()


func look(mouse_delta: Vector2) -> void:
	rotation.y = wrapf(rotation.y - mouse_delta.x * mouse_sensitivity, -PI, PI)
	arm.rotation.x = clampf(
		arm.rotation.x - mouse_delta.y * mouse_sensitivity,
		deg_to_rad(min_pitch), deg_to_rad(max_pitch))


func snap_to_target() -> void:
	global_position = target.global_position + Vector3.UP * height


func _process(delta: float) -> void:
	var goal := target.get_global_transform_interpolated().origin + Vector3.UP * height
	global_position = global_position.lerp(goal, 1.0 - exp(-follow_speed * delta))
