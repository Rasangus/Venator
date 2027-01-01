class_name Planks
extends Gate
## Tábuas pregadas de um lado ao outro da passagem. O machado as quebra.


func open() -> void:
	if opened:
		return
	opened = true
	$Collision.set_deferred("disabled", true)
	$Tabuas.hide()
	Sfx.play(self, "madeira_quebra", 3.0)
	for side: float in [-1.2, 0.0, 1.2]:
		Fx.burst(get_parent(), to_global(Vector3(side, 1.2, 0)), Color("70503a"), 16, 5.0, -global_basis.z + Vector3.UP, 0.16, 0.9)
