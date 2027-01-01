class_name Gate
extends StaticBody3D
## Portão de duas folhas, que abre para o lado de lá (-Z).

var opened := false


func open() -> void:
	if opened:
		return
	opened = true
	Sfx.play(self, "portao", 4.0)
	var swing := create_tween().set_parallel().set_trans(Tween.TRANS_SINE)
	swing.tween_property($Esquerda, "rotation:y", deg_to_rad(84), 2.2)
	swing.tween_property($Direita, "rotation:y", deg_to_rad(-84), 2.2)
	swing.chain().tween_callback(func() -> void: $Collision.disabled = true)
