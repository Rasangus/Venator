class_name HangingCoat
extends Node3D
## O sobretudo de Matteo, do próprio modelo dele, pendurado num cabide: só o casaco aparece, de braços caídos.

const MATTEO := preload("res://scenes/characters/matteo.tscn")
## Giro de cada osso a partir da pose T, em graus.
const POSE := {
	"RightUpperArm": Vector3(4, 0, -78), "LeftUpperArm": Vector3(4, 0, 78),
	"RightLowerArm": Vector3(10, 0, -4), "LeftLowerArm": Vector3(6, 0, 4),
}


func _ready() -> void:
	var body: MatteoBody = MATTEO.instantiate()
	body.autoplay = ""
	add_child(body)
	body.player.stop()
	for part in body.skeleton.get_children():
		if part is Node3D:
			part.visible = part.name == "Sobretudo"
	for bone: String in POSE:
		var turn: Vector3 = POSE[bone] * PI / 180.0
		body.turn_bone(body.skeleton.find_bone(bone), Basis.from_euler(turn))
