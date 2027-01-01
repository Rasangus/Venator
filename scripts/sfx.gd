class_name Sfx
## Toca um som de sounds/ uma vez, na posição de um nó. Se houver variações (nome_2.wav, nome_3.wav...),
## sorteia uma, sem repetir a última.

const BUS := &"Efeitos"

static var _variants := {}
static var _last := {}
## Sorteio próprio, para os sons não mudarem o acaso das lutas.
static var _dice := RandomNumberGenerator.new()


static func play(at: Node3D, sound: String, volume_db := 0.0, pitch_range := 0.08) -> void:
	var player := AudioStreamPlayer3D.new()
	player.stream = _pick(sound)
	player.bus = BUS
	player.volume_db = volume_db
	# Volume cheio junto de Matteo; cai com a distância, sem abafar.
	player.unit_size = CameraRig.EAR_DISTANCE
	player.attenuation_filter_cutoff_hz = 20500.0
	player.pitch_scale = randf_range(1.0 - pitch_range, 1.0 + pitch_range)
	player.finished.connect(player.queue_free)
	at.get_parent().add_child(player)
	player.global_position = at.global_position + Vector3.UP
	player.play()


static func _pick(sound: String) -> AudioStream:
	if not _variants.has(sound):
		var found: Array[AudioStream] = [load("res://sounds/%s.wav" % sound)]
		while ResourceLoader.exists("res://sounds/%s_%d.wav" % [sound, found.size() + 1]):
			found.append(load("res://sounds/%s_%d.wav" % [sound, found.size() + 1]))
		_variants[sound] = found
	var options: Array[AudioStream] = _variants[sound]
	var index := _dice.randi() % options.size()
	if options.size() > 1 and index == _last.get(sound, -1):
		index = (index + 1) % options.size()
	_last[sound] = index
	return options[index]


## Som de ambiente de sounds/, que repete sem fim.
static func looped(sound: String) -> AudioStreamOggVorbis:
	var stream: AudioStreamOggVorbis = load("res://sounds/%s.ogg" % sound)
	stream.loop = true
	return stream
