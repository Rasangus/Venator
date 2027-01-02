class_name Roots
extends Gate
## Raízes enfeitiçadas que fecham a trilha. Cada fetiche queimado seca uma parte; sem nenhum, caem.

const SINK := 4.0
const TIME := 1.6

var _withered := 0


## Seca o próximo feixe de raízes; o último abre a passagem.
func wither() -> void:
	var parts := $Feixes.get_children()
	if _withered >= parts.size():
		return
	var part: Node3D = parts[_withered]
	_withered += 1
	Sfx.play(self, "raizes", 3.0)
	Fx.burst(get_parent(), global_position + Vector3.UP * 1.2, Fx.ASH, 26, 3.5, Vector3.UP, 0.1, 1.0, 80.0)
	var sinking := create_tween().set_trans(Tween.TRANS_SINE)
	sinking.tween_property(part, "position:y", -SINK, TIME)
	sinking.tween_callback(part.hide)
	if _withered == parts.size():
		open()


func open() -> void:
	if opened:
		return
	opened = true
	while _withered < $Feixes.get_child_count():
		wither()
	$Collision.set_deferred("disabled", true)
