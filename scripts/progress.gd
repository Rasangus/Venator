class_name Progress
## O que Matteo leva de uma fase para a outra. Vale enquanto o jogo está aberto.

const BRIDGE := "res://scenes/ponte.tscn"
const CITY := "res://scenes/cidade.tscn"
const HOSPITAL := "res://scenes/hospital.tscn"

static var _kept := {}


static func keep(player: Player) -> void:
	_kept = {
		"armor": player.armor,
		"melee": player.melee_found.duplicate(),
		"guns": player.guns_found.duplicate(),
		"weapon": player.weapon.id,
		"gun": player.gun.id if player.gun else "",
		"heals": player.max_heals,
		"samples": player.samples,
		"skills": player.skills.duplicate(),
	}


static func clear() -> void:
	_kept = {}


## Devolve false se nada foi guardado: a fase foi aberta direto e vale o que está na cena.
static func restore(player: Player) -> bool:
	if _kept.is_empty():
		return false
	player.armor = _kept.armor
	player.melee_found.assign(_kept.melee)
	player.guns_found.assign(_kept.guns)
	player.equip_melee(_kept.weapon)
	if _kept.gun:
		player.equip_gun(_kept.gun)
	player.max_heals = _kept.heals
	player.heals = player.max_heals
	# Jogos salvos antes das melhorias não têm estas chaves.
	player.samples = _kept.get("samples", 0)
	player.skills.merge(_kept.get("skills", {}), true)
	player.apply_skills()
	return true
