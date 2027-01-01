class_name Player
extends CharacterBody3D
## Movimento do jogador, relativo à câmera.

@export var camera_rig: CameraRig
@export var run_speed := 4.2
@export var sprint_speed := 6.8
@export var acceleration := 28.0
@export var turn_speed := 11.0

@onready var model: Node3D = $Model
@onready var spawn_point := global_position


func _physics_process(delta: float) -> void:
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Vector3(input.x, 0, input.y).rotated(Vector3.UP, camera_rig.rotation.y)
	var speed := sprint_speed if Input.is_action_pressed("sprint") else run_speed

	var horizontal := Vector3(velocity.x, 0, velocity.z)
	horizontal = horizontal.move_toward(direction * speed, acceleration * delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	if not is_on_floor():
		velocity += get_gravity() * delta

	if direction.length_squared() > 0.01:
		var yaw := atan2(-direction.x, -direction.z)
		model.rotation.y = lerp_angle(model.rotation.y, yaw, 1.0 - exp(-turn_speed * delta))

	move_and_slide()

	if global_position.y < -20.0:
		respawn()


func respawn() -> void:
	global_position = spawn_point
	velocity = Vector3.ZERO
	reset_physics_interpolation()
	camera_rig.snap_to_target()
