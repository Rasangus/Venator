class_name Tally
## A contagem mostrada no fim do jogo: inimigos mortos de vez, por tipo, e itens achados.
## Progress guarda e devolve os números junto com o resto.

## Classe do inimigo e o nome na tela final, na ordem em que aparece.
const GHOULS := {
	"Ghoul": "Ghouls", "HunterGhoul": "Caçadores", "MegaGhoul": "Mega ghouls", "ShadowGhoul": "Sombrios",
	"GargoyleGhoul": "Gárgulas", "DomesticGhoul": "Domésticos", "MaidGhoul": "Criadas", "ButlerGhoul": "Mordomos",
	"CookGhoul": "Cozinheiros", "CrossbowGhoul": "Besteiros", "KnightGhoul": "Cavaleiros",
}
const BOSSES := {
	"Matriarch": "Matriarca", "Linden": "Van Der Linden", "Werewolf": "Stefan", "Warlock": "Jonathan",
	"Vampire": "Lorde Dietrich",
}
## Nome na tela final e quantos há nas cinco fases. tests/final_test.gd acusa se o total mudar.
const ITEMS := {
	"arma": ["Armas", 7], "roupa": ["Roupas", 2], "frasco": ["Frascos de cura", 4], "fogo_grego": ["Fogo grego", 5],
	"agua_benta": ["Água benta", 3], "cruz": ["Cruz", 1], "maleta": ["Maletas de amostras", 15], "chave": ["Chaves e brasão", 6],
}
## De que tipo é o item de cada cena de scenes/props/.
const KINDS := {
	"corpo_flintlock": "arma", "machado_no_cepo": "arma", "bacamarte_na_barraca": "arma", "mesa_cirurgia": "arma",
	"besta_no_caixote": "arma", "claymore_no_jardim": "arma", "mosquete_no_caixote": "arma",
	"sobretudo_no_cabide": "roupa", "frasco_extra": "frasco", "maleta": "maleta",
	"fogo_grego": "fogo_grego", "agua_benta": "agua_benta", "cruz": "cruz",
	"corpo_chave": "chave", "corpo_chave_barqueiro": "chave", "mesa_diretor": "chave", "brasao": "chave",
}

static var kills := {}
static var items := {}


static func clear() -> void:
	kills = {}
	items = {}


static func add_kill(ghoul: Ghoul) -> void:
	var kind: String = ghoul.get_script().get_global_name()
	kills[kind] = kills.get(kind, 0) + 1


static func add_item(kind: String) -> void:
	items[kind] = items.get(kind, 0) + 1


static func kind_of(pickup: Pickup) -> String:
	return KINDS.get(pickup.scene_file_path.get_file().get_basename(), "")


static func total_kills() -> int:
	return _sum(kills.values())


static func total_items() -> int:
	return _sum(items.values())


static func items_in_game() -> int:
	return _sum(ITEMS.values().map(func(item: Array) -> int: return item[1]))


static func _sum(numbers: Array) -> int:
	return numbers.reduce(func(sum: int, number: int) -> int: return sum + number, 0)
