extends Node3D
## Deixa só um dos filhos, escolhido pelo lugar no mapa: peças repetidas lado a lado saem diferentes.


func _ready() -> void:
	var at := global_position
	var pick := posmod(hash(Vector2i(roundi(at.x), roundi(at.z))) >> 5, get_child_count())
	for i in get_child_count():
		if i != pick:
			get_child(i).queue_free()
