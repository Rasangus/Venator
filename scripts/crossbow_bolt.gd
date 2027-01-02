class_name CrossbowBolt
extends BloodBolt
## Virote do besteiro: mais rápido que o sangue, sem brilho próprio.


func _build() -> void:
	for part: Array in [[Vector3(0.05, 0.05, 0.6), Color("94704f"), 0.0], [Vector3(0.1, 0.1, 0.14), Fx.SPARK, -0.34], [Vector3(0.14, 0.14, 0.14), Color("d8dcd2"), 0.28]]:
		var piece := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = part[0]
		mesh.material = Fx.flat(part[1])
		piece.mesh = mesh
		piece.position.z = part[2]
		piece.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(piece)
	look_at(global_position + velocity)


func _splash() -> void:
	Sfx.play(self, "clique_vazio", -4.0)
	Fx.burst(get_parent(), global_position, Color("94704f"), 7, 3.0)
	queue_free()
