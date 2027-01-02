class_name Fetish
extends Interactable
## Fetiche de Jonathan: um espantalho de ossos que alimenta as raízes. Matteo o queima uma vez.

const BURN_TIME := 2.6


func use() -> void:
	enabled = false
	Sfx.play(self, "fogueira_acende")
	var fire := Fx.flames(0.35, 30)
	fire.position.y = 1.2
	add_child(fire)
	var light: OmniLight3D = $Brilho
	light.light_color = Fx.FLAME
	var burning := create_tween()
	burning.tween_property(light, "light_energy", 3.0, 0.3)
	burning.tween_interval(BURN_TIME)
	burning.tween_callback(_crumble.bind(fire))
	super()


func _crumble(fire: Node3D) -> void:
	fire.queue_free()
	$Brilho.hide()
	$Boneco.hide()
	Sfx.play(self, "cinzas")
	Fx.burst(get_parent(), global_position + Vector3.UP * 1.4, Fx.ASH, 30, 2.5, Vector3.UP, 0.09, 1.2)
