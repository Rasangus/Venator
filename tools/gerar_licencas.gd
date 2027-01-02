extends SceneTree
## Escreve LICENCAS.txt, que vai no ZIP ao lado do Venator.exe: avisos da Godot, das bibliotecas dela, das fontes e dos sons.
## godot --headless --path . -s tools/gerar_licencas.gd


func _initialize() -> void:
	var out := PackedStringArray(["VENATOR: THIRD-PARTY NOTICES / AVISOS DE TERCEIROS", "",
		"Animations: Quaternius (CC0 1.0)",
		"Sound recordings: Kenney; OpenGameArt and Freesound authors (CC0 1.0)",
		"Music instruments: MuseScore General soundfont, S. Christian Collins, Frank Wen, Michael Cowgill and others (MIT); VSCO 2 Community Edition, Versilian Studios (CC0 1.0)",
		"", "==== GODOT ENGINE ====", "", Engine.get_license_text()])
	for font: String in ["jacquard12", "tiny5"]:
		out.append_array(["", "==== FONT: %s ====" % font.to_upper(), "", FileAccess.get_file_as_string("res://art/fonts/%s-OFL.txt" % font)])
	out.append_array(["", "==== LIBRARIES IN GODOT ENGINE ====", ""])
	for component: Dictionary in Engine.get_copyright_info():
		out.append(component.name)
		for part: Dictionary in component.parts:
			for owner: String in part.copyright:
				out.append("    (c) " + owner)
			out.append("    License: " + part.license)
		out.append("")
	var licenses := Engine.get_license_info()
	for id: String in licenses:
		out.append_array(["---- %s ----" % id, "", licenses[id], ""])
	var file := FileAccess.open("res://LICENCAS.txt", FileAccess.WRITE)
	file.store_string("\n".join(out))
	file.close()
	quit()
