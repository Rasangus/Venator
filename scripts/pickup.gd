class_name Pickup
extends Interactable
## Item no chão, no nó Item. Some ao ser pego.


func use() -> void:
	enabled = false
	$Item.hide()
	super()
