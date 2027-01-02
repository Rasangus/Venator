class_name Music
extends Node
## Trilha do jogo: uma faixa de music/ por vez, com fusão suave. Continua tocando entre uma cena e outra.
## Uso: Music.play("exploracao"), Music.stop(). Pedir a faixa que já toca não faz nada.

## `loop` é o segundo para onde a faixa volta ao acabar (tools/gerar_musicas.py informa); antes dele fica a entrada.
## Nos chefes o volume é maior: na exploração a música só acompanha o rio e os passos.
const TRACKS := {
	"menu": {"loop": 18.4138, "volume": -5.0},
	"exploracao": {"loop": 15.6, "volume": -6.0},
	"lobisomem": {"loop": 15.4737, "volume": -6.0},
	"vampiro": {"loop": 19.3333, "volume": -6.0},
	"matriarca": {"loop": 16.0, "volume": -6.0},
	"floresta": {"loop": 17.4286, "volume": -6.0},
	"jonathan": {"loop": 15.5238, "volume": -6.0},
	"cacador": {"loop": 13.7419, "volume": -6.0},
}
const SILENCE := -60.0

static var _instance: Music

var current := ""
var _player: AudioStreamPlayer


static func play(track: String, fade := 2.0) -> void:
	if not is_instance_valid(_instance):
		_instance = Music.new()
		_instance.name = "Music"
		_instance.process_mode = Node.PROCESS_MODE_ALWAYS # segue tocando na pausa
		(Engine.get_main_loop() as SceneTree).root.add_child(_instance)
	_instance._change(track, fade)


static func stop(fade := 2.0) -> void:
	if is_instance_valid(_instance):
		_instance._change("", fade)


static func playing() -> String:
	return _instance.current if is_instance_valid(_instance) else ""


func _change(track: String, fade: float) -> void:
	if track == current:
		return
	current = track
	if _player:
		var old := _player
		_player = null
		var out := create_tween()
		out.tween_property(old, "volume_db", SILENCE, fade)
		out.tween_callback(old.queue_free)
	if track.is_empty():
		return
	var stream: AudioStreamOggVorbis = load("res://music/%s.ogg" % track)
	stream.loop = true
	stream.loop_offset = TRACKS[track].loop
	_player = AudioStreamPlayer.new()
	_player.stream = stream
	_player.bus = &"Musica"
	# A entrada de cada faixa já cresce sozinha: começa no volume cheio.
	_player.volume_db = TRACKS[track].volume
	add_child(_player)
	_player.play()
