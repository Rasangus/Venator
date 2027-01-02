class_name Hud
extends Control
## Interface em pixels do jogo: barras, mira travada, avisos e lista de controles.
## Os textos chegam em português e são traduzidos ao desenhar (ver translations/en.po).

const INK := Color("0b0c14")
const FRAME := Color("94704f")
const LIFE := Color("963a30")
const LIFE_LOST := Color("e89a50")
const STAMINA := Color("73834a")
const POSTURE := Color("f6d08a")
const TEXT := Color("d8dcd2")
const MUTED := Color("a6b4bb")
const VIAL := Color("c8503c")

## Tamanhos em que as fontes caem exatamente na grade de pixels.
const TEXT_SIZE := 8
const TITLE_SIZE := 42

const CONTROLS := [
	["WASD", "andar"], ["Mouse", "mirar"], ["Clique esq.", "golpe leve"],
	["Shift + clique", "golpe pesado"], ["Clique dir.", "aparar"], ["Espaço", "esquivar"],
	["Shift", "correr"], ["Q", "travar mira"], ["F", "atirar"], ["R", "recarregar"],
	["Roda", "arma branca"], ["X", "arma de fogo"], ["C", "curar"],
	["G", "fogo grego"], ["B", "água benta"], ["V", "cruz"], ["E", "estaca e usar"],
	["M", "mapa"], ["F1", "esconder"],
]
## Itens especiais, na ordem da tela, e a tecla de cada um.
const RELIC_KEYS := {"fogo_grego": "G", "agua_benta": "B", "cruz": "V"}
## Entrada do nome da zona: aparece, fica e some, em segundos.
const ZONE_FADE := 0.7
const ZONE_TIME := 4.0
## Desenhos dos avisos, um caractere por pixel: cores em ICON_COLORS.
const ICONS := {
	"sobretudo": [
		"....kkkk....", "..kkkllkkk..", ".kkkkllkkkk.", ".kk.kllk.kk.", ".kk.kkkk.kk.", ".kk.rrrr.kk.",
		".kk.kkkk.kk.", "....kkrk....", "...kkkrkk...", "...kkkrkk...", "...kkkrkk...", "...kkkrkk...",
	],
	"flintlock": [
		"............", "............", ".......d....", "lssssssdd...", "lssssssssd..", "..bbbbbbbb..",
		"......d.bbb.", "......ddbbb.", ".........bbb", ".........bbb", "..........ll", "............",
	],
	"machado": [
		"............", ".......ss...", "......sssl..", ".....bssssl.", "....bbbsssl.", "...bb..sssl.",
		"..bb....sl..", ".bb.........", "bb..........", "b...........", "............", "............",
	],
	"bacamarte": [
		"............", "............", "............", "ss......d...", "sssssssddd..", "sssssssssdd.",
		"ssbbbbbbbbb.", "s....d..bbb.", ".....ddd.bbb", "..........bb", "............", "............",
	],
	"revolver": [
		"............", "............", "............", ".......d....", "ssssssssdd..", "ssssssssssd.",
		"....ssssss..", "....ssssbbb.", "......d.bbb.", "......ddbbb.", ".........bb.", "............",
	],
	"mosquete": [
		"............", "s...........", ".ss.........", "..sss.......", "...bsss.....", "....bbssd...",
		"......bbdd..", ".......lbb..", ".........bbb", "..........bb", "............", "............",
	],
	"besta": [
		"...sss......", "..s...ss....", ".s......s...", "s.l.....s...", "s..b....s...", "s...b..s....",
		".s...bs.....", ".s...sb.....", "..sss..bb...", "........bbb.", ".........bb.", "............",
	],
	"chapeu": [
		"....kkkk....", "...kkkkkk...", "...kkkkkk...", "...kkkkkk...", "kkkkkkkkkkkk", ".kkkkkkkkkk.",
		"............", "..kkkkkkkk..", "..kkkkkkkk..", "...kkkkkk...", "....kkkk....", ".....kk.....",
	],
	"claymore": [
		"..........ss", ".........sss", "........sss.", ".......sss..", "......sss...", ".....sss....",
		"..l.sss.....", "..lsss......", "...ls.......", "..bbll......", ".bb.........", "l...........",
	],
	"brasao": [
		"............", "..llllll....", "..lrrrrl....", "..lrllrl....", "..lrrlrl....", "..lrllrl....",
		"..lrrrrl....", "...lrrl.....", "...lrrl.....", "....ll......", "............", "............",
	],
	"amostra": [
		"............", "....bbbb....", "....bbbb....", ".....ss.....", ".....ss.....", "....s..s....",
		"....s..s....", "....srrs....", "....srrs....", "....srrs....", "....srrs....", ".....ss.....",
	],
	"fogo_grego": [
		"......o.....", ".....olo....", ".....oo.....", "....bbb.....", "....ddd.....", "...bbbbb....",
		"..bbbbbbb...", "..blbbbbb...", "..blbbbbd...", "..bbbbbdd...", "...bbddd....", "............",
	],
	"agua_benta": [
		"....bb......", "....bb......", "....ww......", "....ww......", "...w..w.....", "..w....w....",
		".w..ll..w...", ".w.llll.w...", ".wwwllwww...", ".wwwllwww...", "..wwwwww....", "............",
	],
	"cruz": [
		".....ll.....", ".....ll.....", ".....ll.....", "..llllllll..", "..llllllll..", ".....ll.....",
		".....ll.....", ".....ll.....", ".....ll.....", ".....ll.....", ".....ll.....", "............",
	],
	"chave": [
		"............", "...lll......", "..l...l.....", "..l...l.....", "...lll......", "....l.......",
		"....l.......", "....l.......", "....lll.....", "....l.......", "....lll.....", "............",
	],
	"frasco": [
		"............", "....bbb.....", "....bbb.....", "....sss.....", "....s.s.....", "...s...s....",
		"..s.....s...", "..sgggggs...", "..sgggggs...", "..sgggggs...", "...sssss....", "............",
	],
}
const ICON_COLORS := {"o": LIFE_LOST, "k": Color("52627a"), "r": LIFE, "g": VIAL, "b": FRAME, "d": Color("4a3226"), "l": POSTURE, "s": MUTED, "w": Color("a6d0dc")}
const ARENA_CONTROLS := [["1 2 3", "ghouls na arena"], ["T", "trocar armadura"]]

@export var title_font: Font
@export var text_font: Font

var player: Player
var camera: Camera3D
## Posição da imagem do mundo em relação à janela, em pixels do jogo.
var world_offset := Vector2.ZERO
## Texto grande da morte; vazio quando não há.
var death_text := ""
var show_controls := true
## Chefe em luta: a vida dele aparece na barra grande de baixo.
var boss: Ghoul
var boss_name := ""
## Linhas de dica, preenchidas pela fase (ver Stage.hint).
var hints: Array[Dictionary] = []
## Escurecimento da tela, de 0 a 1.
var fade := 0.0
var upgrades := UpgradePanel.new()

var _lagged_health := 1.0
var _lagged_boss := 1.0
var _zone := {}
var _notices: Array[Dictionary] = []
var _seen_samples := 0
var _samples_flash := 0.0


func _ready() -> void:
	upgrades.hud = self
	# Atrás: a mira e o escurecimento ficam por cima do painel.
	upgrades.show_behind_parent = true
	add_child(upgrades)


## Nome da zona em letras grandes. Só para quando Matteo entra em um lugar novo.
func show_zone(zone_name: String, detail := "") -> void:
	_zone = {"name": zone_name, "detail": detail, "time": 0.0}


## Aviso pequeno embaixo, para itens obtidos e acontecimentos. Vários entram em fila.
## `icon` é uma chave de ICONS, ou vazio.
func show_notice(text: String, detail := "", icon := "", time := 3.5) -> void:
	_notices.append({"text": text, "detail": detail, "icon": icon, "left": time})


func clear_messages() -> void:
	_zone = {}
	_notices.clear()
	death_text = ""


func current_notice() -> String:
	return _notices[0].text if _notices else ""


func _process(delta: float) -> void:
	if _zone:
		_zone.time += delta
		if _zone.time >= ZONE_TIME:
			_zone = {}
	if _notices:
		_notices[0].left -= delta
		if _notices[0].left <= 0.0:
			_notices.pop_front()
	if Input.is_action_just_pressed("toggle_help"):
		show_controls = not show_controls
	if player:
		_samples_flash = maxf(0.0, _samples_flash - delta)
		if player.samples > _seen_samples:
			_samples_flash = 0.6
		_seen_samples = player.samples
		var ratio := player.health / player.max_health
		_lagged_health = maxf(ratio, move_toward(_lagged_health, ratio, 0.5 * delta))
	if is_instance_valid(boss):
		var left := boss.health / boss.max_health
		_lagged_boss = maxf(left, move_toward(_lagged_boss, left, 0.25 * delta))
	else:
		_lagged_boss = 1.0
	queue_redraw()


func _draw() -> void:
	if player == null:
		return
	_draw_status()
	_draw_armor()
	_draw_samples()
	_draw_enemies()
	_draw_weapons()
	_draw_relics()
	if player.state == Player.State.RELOAD:
		_draw_reload()
	if show_controls and not upgrades.visible:
		_draw_controls()
	if is_instance_valid(boss):
		_draw_boss()
	_draw_nearby()
	if _notices.is_empty() and not upgrades.visible:
		_draw_hints()
	_draw_cursor()
	if fade > 0.0:
		# Em degraus, como o resto da imagem.
		draw_rect(Rect2(Vector2.ZERO, size), Color(INK, ceilf(fade * 5.0) / 5.0))
	if _zone:
		_draw_zone()
	if _notices:
		_draw_notice(_notices[0])
	if death_text:
		_draw_death()


func _draw_status() -> void:
	# As barras crescem com Vida e Vigor, até onde cabem.
	var life_width := minf(roundf(110.0 * player.bonus("vida")), 230.0)
	var stamina_width := minf(roundf(90.0 * player.bonus("vigor")), 230.0)
	_bar(Rect2(8, 8, life_width, 6), player.health / player.max_health, LIFE, _lagged_health)
	var stamina_color := LIFE_LOST if player.stamina_denied > 0.0 else STAMINA
	_bar(Rect2(8, 17, stamina_width, 4), player.stamina / player.max_stamina, stamina_color)
	for i in player.max_heals:
		var at := Vector2(8 + i * 9, 25)
		draw_rect(Rect2(at + Vector2(2, 0), Vector2(3, 2)), FRAME)
		draw_rect(Rect2(at + Vector2(0, 2), Vector2(7, 7)), INK)
		if i < player.heals:
			draw_rect(Rect2(at + Vector2(1, 3), Vector2(5, 5)), VIAL)


## Amostras não gastas, no canto de cima.
func _draw_samples() -> void:
	var count := str(player.samples)
	var width := text_font.get_string_size(count, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE * 2).x
	var left := floorf(size.x - 10 - width)
	draw_icon("amostra", Vector2(left - 13, 8))
	_text(text_font, Vector2(left, 20), count, TEXT_SIZE * 2, POSTURE if _samples_flash > 0.0 else TEXT)


## As `dark` primeiras linhas, de cima para baixo, saem apagadas.
func draw_icon(icon: String, at: Vector2, dark := 0) -> void:
	var rows: Array = ICONS[icon]
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] != ".":
				var color: Color = ICON_COLORS[rows[y][x]]
				draw_rect(Rect2(at + Vector2(x, y), Vector2.ONE), color.lerp(INK, 0.7) if y < dark else color)


## Armas na mão, balas e estágios de recarga já concluídos.
func _draw_weapons() -> void:
	_text(text_font, Vector2(8, size.y - 27), tr(player.weapon.name), TEXT_SIZE, TEXT)
	var gun := player.gun
	if gun == null:
		return
	var color := LIFE_LOST if player.gun_denied > 0.0 else TEXT
	_text(text_font, Vector2(8, size.y - 17), tr(gun.data.name), TEXT_SIZE, color)
	if gun.stage > 0 or gun.ammo == 0:
		_pips(Vector2(8, size.y - 12), gun)
	else:
		for i: int in gun.data.capacity:
			var at := Vector2(8 + i * 5, size.y - 13)
			draw_rect(Rect2(at, Vector2(3, 5)).grow(1), INK)
			if i < gun.ammo:
				draw_rect(Rect2(at, Vector2(3, 5)), POSTURE)


## Fogo grego e água benta, com quantos restam, e a cruz, que se acende de baixo para cima enquanto recarrega.
func _draw_relics() -> void:
	var left := 8.0
	for id: String in RELIC_KEYS:
		if id not in player.relics_found:
			continue
		var at := Vector2(left, size.y - 53)
		draw_rect(Rect2(at, Vector2(25, 13)).grow(2), Color(INK, 0.75))
		var denied := player.relic_denied == id and player.relic_denied_time > 0.0
		var left_over := player.waters if id == "agua_benta" else player.fires
		var count := str(left_over)
		var usable := left_over > 0
		if id == "cruz":
			usable = player.cross_wait <= 0.0
			count = "" if usable else str(ceili(player.cross_wait))
			draw_icon(id, at, ceili(12.0 * player.cross_wait / Relics.CROSS.recharge))
		else:
			draw_icon(id, at, 0 if usable else 12)
		_text(text_font, at + Vector2(16, 5), RELIC_KEYS[id], TEXT_SIZE, POSTURE if usable else MUTED)
		_text(text_font, at + Vector2(16, 13), count, TEXT_SIZE, LIFE_LOST if denied else TEXT)
		left += 32.0


func _pips(at: Vector2, gun: Gun) -> void:
	for i: int in gun.data.stages.size():
		var pip := Rect2(at + Vector2(i * 10, 0), Vector2(8, 3))
		draw_rect(pip.grow(1), INK)
		draw_rect(pip, STAMINA if i < gun.stage else Color(MUTED, 0.35))


## Barra do estágio sobre Matteo: apertar com o marcador dentro da faixa conclui na hora.
func _draw_reload() -> void:
	var gun := player.gun
	var width := 64.0
	var at := _on_screen(player.global_position + Vector3.UP * 2.3) + Vector2(-width / 2, -10)
	var jammed := gun.jam_time > 0.0
	_text(text_font, at + Vector2(width / 2, -4), tr("Travou!" if jammed else gun.stage_name()), TEXT_SIZE,
		LIFE_LOST if jammed else TEXT, HORIZONTAL_ALIGNMENT_CENTER)
	draw_rect(Rect2(at, Vector2(width, 6)).grow(1), INK)
	draw_rect(Rect2(at, Vector2(width, 6)), LIFE if jammed else Color("3b3f52"))
	if not gun.missed:
		draw_rect(Rect2(at + Vector2(floorf(width * gun.zone_start), 0), Vector2(ceilf(width * gun.data.zone), 6)), POSTURE)
	var marker := Rect2(at + Vector2(floorf((width - 2) * gun.progress), -2), Vector2(2, 10))
	draw_rect(marker.grow(1), INK)
	draw_rect(marker, TEXT)
	_pips(at + Vector2(width / 2 + 1 - gun.data.stages.size() * 5, 11), gun)


func _draw_armor() -> void:
	for i in Player.ARMORS.size() - 1:
		var at := Vector2(8 + i * 9, 38)
		draw_colored_polygon(PackedVector2Array([at, at + Vector2(7, 0), at + Vector2(7, 5), at + Vector2(3.5, 9), at + Vector2(0, 5)]), INK)
		if i < player.armor:
			draw_rect(Rect2(at + Vector2(1, 1), Vector2(5, 4)), MUTED)
			draw_rect(Rect2(at + Vector2(2, 5), Vector2(3, 1)), MUTED)
	_text(text_font, Vector2(28, 45), tr(Player.ARMORS[player.armor].name), TEXT_SIZE, TEXT)


func _draw_enemies() -> void:
	var prompt := player.stake_candidate()
	for ghoul: Ghoul in get_tree().get_nodes_in_group("ghouls"):
		# As barras ficam sob os pés, para não tampar quem está atrás.
		var at := _on_screen(ghoul.stake_point()) + Vector2(0, 7)
		if not ghoul.small_bars:
			pass
		elif ghoul.state == Ghoul.State.DOWN:
			# Quanto falta para ele se levantar.
			_bar(Rect2(at.x - 11, at.y, 22, 2), 1.0 - ghoul.state_time / ghoul.down_time, MUTED)
		else:
			if ghoul.health < ghoul.max_health or ghoul == player.lock_target:
				_bar(Rect2(at.x - 12, at.y, 24, 2), ghoul.health / ghoul.max_health, LIFE)
			if ghoul.posture > 1.0:
				_bar(Rect2(at.x - 12, at.y + 3, 24, 1), ghoul.posture / ghoul.max_posture, POSTURE)
		if ghoul == player.lock_target:
			_draw_reticle(ghoul)
		if ghoul == prompt and player.state != Player.State.STAKE:
			_key_prompt(at + Vector2(0, 16), "E", tr("Estaca"))


## Nome, vida e postura do chefe, embaixo.
func _draw_boss() -> void:
	var width := floorf(size.x * 0.5)
	var at := Vector2(floorf((size.x - width) / 2), size.y - 14)
	_text(text_font, at + Vector2(0, -3), tr(boss_name), TEXT_SIZE, TEXT)
	_bar(Rect2(at, Vector2(width, 5)), boss.health / boss.max_health, LIFE, _lagged_boss)
	if boss.posture > 1.0:
		_bar(Rect2(at + Vector2(0, 6), Vector2(width, 1)), boss.posture / boss.max_posture, POSTURE)


## Borda de baixo dos avisos e dicas, acima da barra do chefe.
func _bottom() -> float:
	return size.y - (20.0 if is_instance_valid(boss) else 0.0)


func _on_screen(point: Vector3) -> Vector2:
	return (camera.unproject_position(point) + world_offset).floor()


func _draw_reticle(ghoul: Ghoul) -> void:
	var at := _on_screen(ghoul.touch_point(player.global_position) + Vector3.UP * 0.9)
	for side: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
		var corner := at + side * 7
		draw_rect(Rect2(corner, Vector2.ONE).grow(1), INK)
		draw_rect(Rect2(corner, Vector2.ONE), TEXT)


func _key_prompt(at: Vector2, key: String, label: String) -> void:
	var width := text_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE).x + 15
	var left := (at.x - width / 2.0)
	var box := Rect2(floorf(left), at.y - 9, 11, 11)
	draw_rect(box.grow(1), INK)
	draw_rect(box, POSTURE)
	draw_string(text_font, box.position + Vector2(3, 9), key, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE, INK)
	_text(text_font, box.position + Vector2(15, 9), label, TEXT_SIZE, TEXT)


## O que o E usa agora: fogueira ou item.
func _draw_nearby() -> void:
	var stage := player.get_parent() as Stage
	if stage and stage.nearby:
		_key_prompt(_on_screen(stage.nearby.global_position) + Vector2(0, 24), "E", tr(stage.nearby.label))


func _draw_hints() -> void:
	for i in hints.size():
		var line := hints[i]
		var key := tr(line.key)
		var label := tr(line.label)
		var key_width := text_font.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE).x + 5
		var width := key_width + 5 + text_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE).x
		var at := Vector2(floorf((size.x - width) / 2), _bottom() - 12 - (hints.size() - i) * 14)
		draw_rect(Rect2(at, Vector2(width, 11)).grow(2), Color(INK, 0.75))
		draw_rect(Rect2(at, Vector2(key_width, 11)), STAMINA if line.done else POSTURE)
		draw_string(text_font, at + Vector2(3, 9), key, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE, INK)
		_text(text_font, at + Vector2(key_width + 5, 9), label, TEXT_SIZE, MUTED if line.done else TEXT)


func _draw_controls() -> void:
	var controls := CONTROLS + (ARENA_CONTROLS if player.get_parent() is Arena else [])
	var line := 8
	var height := controls.size() * line + 6
	var box := Rect2(size.x - 130, size.y - height - 6, 124, height)
	draw_rect(box, Color(INK, 0.75))
	for i in controls.size():
		var y := box.position.y + 9 + i * line
		draw_string(text_font, Vector2(box.position.x + 5, y), tr(controls[i][0]), HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE, POSTURE)
		draw_string(text_font, Vector2(box.position.x + 54, y), tr(controls[i][1]), HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE, TEXT)


func _draw_cursor() -> void:
	var at := get_local_mouse_position().floor()
	for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		var tick := Rect2(at + side * 3, Vector2.ONE).expand(at + side * 5 + Vector2.ONE).expand(at + side * 5)
		draw_rect(tick.grow(1), INK)
	for side: Vector2 in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
		for step in [3, 4, 5]:
			draw_rect(Rect2(at + side * step, Vector2.ONE), TEXT)


func _draw_zone() -> void:
	var shown := minf(_zone.time, ZONE_TIME - _zone.time) / ZONE_FADE
	var alpha := ceilf(clampf(shown, 0.0, 1.0) * 5.0) / 5.0
	var at := Vector2(size.x / 2, floorf(size.y * 0.3))
	var zone_name := tr(_zone.name)
	_text(title_font, at, zone_name, TITLE_SIZE, Color(TEXT, alpha), HORIZONTAL_ALIGNMENT_CENTER)
	var half := floorf(title_font.get_string_size(zone_name, HORIZONTAL_ALIGNMENT_LEFT, -1, TITLE_SIZE).x / 2) + 8
	draw_rect(Rect2(floorf(at.x) - half, at.y + 8, half * 2, 1), Color(FRAME, alpha))
	_text(text_font, at + Vector2(0, 21), tr(_zone.detail), TEXT_SIZE, Color(MUTED, alpha), HORIZONTAL_ALIGNMENT_CENTER)


func _draw_notice(notice: Dictionary) -> void:
	var icon: Array = ICONS.get(notice.icon, [])
	var left := 22.0 if icon else 6.0
	var width := 0.0
	var text := tr(notice.text)
	var detail := tr(notice.detail)
	for line: String in [text, detail]:
		width = maxf(width, text_font.get_string_size(line, HORIZONTAL_ALIGNMENT_LEFT, -1, TEXT_SIZE).x)
	var height := 24.0 if notice.detail else 15.0
	var box := Rect2(floorf((size.x - width - left - 6) / 2), _bottom() - 16 - height, ceilf(width + left + 6), height)
	draw_rect(box.grow(1), FRAME)
	draw_rect(box, INK)
	if icon:
		draw_icon(notice.icon, box.position + Vector2(5, floorf((height - 12) / 2)))
	_text(text_font, box.position + Vector2(left, 11), text, TEXT_SIZE, TEXT)
	_text(text_font, box.position + Vector2(left, 20), detail, TEXT_SIZE, MUTED)


func _draw_death() -> void:
	var middle := floorf(size.y * 0.42)
	draw_rect(Rect2(0, middle - 28, size.x, 42), Color(INK, 0.8))
	_text(title_font, Vector2(size.x / 2, middle + 4), tr(death_text), TITLE_SIZE, LIFE, HORIZONTAL_ALIGNMENT_CENTER)


func _bar(rect: Rect2, ratio: float, color: Color, lagged := 0.0) -> void:
	draw_rect(rect.grow(1), INK)
	if lagged > ratio:
		draw_rect(Rect2(rect.position, Vector2(ceilf(rect.size.x * lagged), rect.size.y)), LIFE_LOST)
	draw_rect(Rect2(rect.position, Vector2(ceilf(rect.size.x * clampf(ratio, 0, 1)), rect.size.y)), color)


func _text(font: Font, at: Vector2, text: String, font_size: int, color: Color,
		align := HORIZONTAL_ALIGNMENT_LEFT) -> void:
	if align == HORIZONTAL_ALIGNMENT_CENTER:
		at.x -= font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x / 2.0
	at = at.floor()
	draw_string(font, at + Vector2.ONE, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(INK, color.a))
	draw_string(font, at, text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)
