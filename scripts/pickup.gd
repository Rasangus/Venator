class_name Pickup
extends Interactable
## Item no chão, no nó Item. Some ao ser pego.

## "fogo_grego", "agua_benta" ou "cruz": Stage cuida do resto, sem código na fase. Vazio para os outros itens.
@export var relic := ""


func use() -> void:
	enabled = false
	$Item.hide()
	super()
