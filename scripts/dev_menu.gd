class_name DevMenu
extends PauseMenu
## Menu de teste (F1): vai para qualquer fase, muda as características sem gastar amostras e dá amostras.

const GIFTS := [5, 50, 500]


func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_action_pressed("dev_menu"):
		return
	if visible and not _list.locked:
		_resume()
	elif _can_open():
		_pause()
	else:
		return
	get_viewport().set_input_as_handled()


func _first_page() -> Array[Dictionary]:
	return [
		{"label": "Continuar", "action": _resume},
		{"label": "Ir para a fase", "action": _open_phases},
		{"label": "Características", "action": _open_skills},
		{"label": "Dar amostras", "action": _open_samples},
		{"label": "Controles na tela", "action": func() -> void: main.hud.show_controls = not main.hud.show_controls,
			"choice": func() -> String: return "Sim" if main.hud.show_controls else "Não"},
	]


func _open_phases() -> void:
	var list: Array[Dictionary] = []
	for phase: String in Progress.PHASES:
		list.append({"label": Progress.PHASES[phase], "action": _go_to.bind(phase), "note": "Pontos e amostras vão junto"})
	list.append({"label": "Voltar", "action": _list.back})
	_list.push("Ir para a fase", list)


func _go_to(phase: String) -> void:
	_list.locked = true
	get_tree().paused = false
	Progress.jump(main.hud.player, phase)


func _open_skills() -> void:
	var player: Player = main.hud.player
	var list: Array[Dictionary] = []
	for id: String in Player.SKILLS:
		list.append(_skill_row(Player.SKILLS[id].name, [id], func() -> String: return str(player.skills[id])))
	list.append(_skill_row("Todas", Player.SKILLS.keys(), func() -> String: return str(player.level())))
	list.append({"label": "Voltar", "action": _list.back})
	_list.push("Características", list)


func _skill_row(label: String, ids: Array, value: Callable) -> Dictionary:
	var step := _change_skills.bind(ids)
	return {"label": label, "action": func() -> void: step.call(1), "step": step,
		"choice": value, "note": "Direita sobe, esquerda desce, sem gastar"}


func _change_skills(points: int, ids: Array) -> void:
	var player: Player = main.hud.player
	for id: String in ids:
		player.skills[id] = maxi(0, player.skills[id] + points)
	player.apply_skills()


func _open_samples() -> void:
	var player: Player = main.hud.player
	var list: Array[Dictionary] = []
	for amount: int in GIFTS:
		list.append({"label": "+" + str(amount), "action": func() -> void: player.samples += amount,
			"note": "Matteo tem %s amostras", "note_value": func() -> String: return str(player.samples)})
	list.append({"label": "Voltar", "action": _list.back})
	_list.push("Dar amostras", list)
