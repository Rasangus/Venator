class_name SampleDrop
extends Interactable
## Amostras que Matteo perdeu ao morrer. Ficam onde ele caiu até serem recuperadas.

var amount := 0:
	set(value):
		amount = value
		label = "Recuperar 1 amostra" if value == 1 else tr("Recuperar %d amostras") % value

var _time := 0.0

@onready var _light: OmniLight3D = $Brilho
@onready var _energy := _light.light_energy


func _notification(what: int) -> void:
	# O número já entra no texto traduzido: refaz se o idioma mudar.
	if what == NOTIFICATION_TRANSLATION_CHANGED:
		amount = amount


## Pulsa em degraus lentos, para ser achado no escuro.
func _process(delta: float) -> void:
	_time += delta
	_light.light_energy = _energy * (0.75 + 0.25 * roundf(sin(_time * 2.5) * 2.0) / 2.0)
