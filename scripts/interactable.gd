class_name Interactable
extends Node3D
## Algo que Matteo usa com E quando está perto.

signal used

@export var label := "Usar"
@export var radius := 2.0

var enabled := true


func use() -> void:
	used.emit()
