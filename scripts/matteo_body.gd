class_name MatteoBody
extends CharacterModel
## Modelo de Matteo com as peças de cada armadura.

## Peças visíveis em cada nível: sem sobretudo, com sobretudo e com chapéu e bandana ("Reforco").
const PARTS := [["Camisa"], ["Sobretudo"], ["Sobretudo", "Reforco"]]

@export_range(0, 2) var armor := 0:
	set(value):
		armor = clampi(value, 0, PARTS.size() - 1)
		if is_node_ready():
			_dress()


func _ready() -> void:
	super()
	_dress()


## 0 = sem sobretudo, 1 = sobretudo, 2 = sobretudo, chapéu e bandana.
func set_armor(level: int) -> void:
	armor = level


func _dress() -> void:
	for part: String in ["Camisa", "Sobretudo", "Reforco"]:
		(skeleton.get_node(part) as Node3D).visible = part in PARTS[armor]
