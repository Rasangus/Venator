class_name Sfx
## Toca um som de sounds/ uma vez, na posição de um nó.


static func play(at: Node3D, sound: String, volume_db := 0.0, pitch_range := 0.08) -> void:
	var player := AudioStreamPlayer3D.new()
	player.stream = load("res://sounds/%s.wav" % sound)
	player.volume_db = volume_db
	player.unit_size = 8.0
	player.pitch_scale = randf_range(1.0 - pitch_range, 1.0 + pitch_range)
	player.finished.connect(player.queue_free)
	at.get_parent().add_child(player)
	player.global_position = at.global_position + Vector3.UP
	player.play()


## Versão sem fim de um som de sounds/, para ambiente.
static func looped(sound: String) -> AudioStreamWAV:
	var stream: AudioStreamWAV = load("res://sounds/%s.wav" % sound).duplicate()
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_end = roundi(stream.get_length() * stream.mix_rate)
	return stream
