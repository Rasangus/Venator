class_name FogWall
extends Gate
## Névoa que fecha a saída durante a luta com um chefe. Começa aberta.


func _ready() -> void:
	opened = true
	hide()
	$Collision.disabled = true


func close() -> void:
	opened = false
	show()
	$Collision.set_deferred("disabled", false)


func open() -> void:
	opened = true
	hide()
	$Collision.set_deferred("disabled", true)
