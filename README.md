# Venator

Soulslike isométrico 3D lowpoly com filtro de pixel art, em Praga no século 19. Feito em Godot 4.8 (GDScript).

## Rodar
Abra `project.godot` na Godot 4.8 e aperte F5.

| Ação | Tecla |
|---|---|
| Andar | WASD |
| Mirar | Mouse |
| Golpe leve (até 3 em sequência) | Clique esquerdo |
| Golpe pesado | Shift + clique esquerdo |
| Aparar | Clique direito |
| Esquivar | Espaço |
| Correr | Shift |
| Travar e soltar a mira | Q ou clique do meio |
| Atirar | F |
| Recarregar: começa um estágio; de novo, com o marcador na faixa, conclui na hora | R |
| Trocar de arma branca | Roda do mouse |
| Trocar de arma de fogo | X |
| Curar | C |
| Jogar fogo grego | G |
| Jogar água benta | B |
| Erguer a cruz e manter a luz por 3 s | V |
| Cravar a estaca em ghoul caído ou ajoelhado; usar fogueira e itens | E |
| No painel de melhorias da fogueira: escolher, melhorar, sair | W/S ou mouse, E ou clique, Espaço |
| Recomeçar a arena com 1, 2 ou 3 ghouls | 1, 2, 3 |
| Trocar a armadura, só na arena | T |
| Mapa da fase | M |
| Pausar (opções, controles, menu principal) | Esc |
| Menu de dev: ir para qualquer fase, mudar características sem gastar amostras, dar amostras, mostrar os controles na tela | F1 |

Na Godot, F5 abre o menu principal (`scenes/menu.tscn`), e "Novo jogo" leva à Ponte Carlos (`scenes/ponte.tscn`). A arena de teste está em `scenes/arena.tscn` (F6 com ela aberta).

## Onde mexer
- `scenes/world.tscn`: cenário. As peças ficam em `scenes/props/` e as cores em `art/materials/`.
- `scenes/player.tscn`: velocidades no nó `Player`.
- `scripts/player_moves.gd`: armas, com dano, alcance, tempos e animações de cada golpe.
- `scripts/gun.gd`: armas de fogo, com dano, alcance e a recarga (duração, faixa de acerto e tempo travado).
- `scenes/weapons/`: modelo de cada arma, com a empunhadura na origem. `melee_found` e `guns_found`, no nó `Player`, dizem quais Matteo já achou.
- `scripts/relics.gd`: fogo grego, água benta e cruz, com dano, área, tempos, queima e recarga. Os frascos no ar e o que fazem ao quebrar ficam em `scripts/thrown_flask.gd`; a queima, em `ignite`, de `scripts/ghoul.gd` (`burn_taken` muda quanto cada criatura sofre); o limite de atordoamento dos chefes, em `DAZE_LIMIT` e `DAZE_REST`, de `scripts/boss.gd`.
- A luz da cruz é desenhada em `scripts/cross_beam.gd` e fere por `bask`, de `scripts/ghoul.gd`; quem não deve virar cinzas devolve `false` em `turns_to_ash`. Enquanto a luz os toca, os inimigos ficam em `COWER`: recuam com a pose `cower` e não atacam. Inimigo novo usa a pose comum; para outra, ponha `"cower"` nos clipes dele.
- Para pôr um deles numa fase, instancie `scenes/props/fogo_grego.tscn`, `agua_benta.tscn` ou `cruz.tscn` na cena: `Stage` cuida de pegar, avisar e guardar. Um segundo frasco igual aumenta em um quantos Matteo leva. Para uma fase aberta direto já começar com eles, preencha `relics_found`, `max_fires` e `max_waters` no nó `Player`.
- `scripts/ghoul_moves.gd`: os ataques do ghoul. Vida, postura e ritmo ficam no nó `Ghoul` de `scenes/ghoul.tscn`.
- Fôlego, esquiva, janela do aparar e cura: nó `Player` de `scenes/player.tscn`.
- `gun_assist`, no mesmo nó: graus para cada lado da mira em que o tiro se corrige para o inimigo mais próximo, com a mira solta.
- `parry_rest`, no mesmo nó: pausa até poder aparar de novo depois de errar. Acertar libera na hora. Aparar corta golpe, tiro, recarga, cura, itens e esquiva a qualquer momento (`_can_parry_out`, em `scripts/player.gd`).
- Para matar Matteo por código, use `player.die()`; com `die("fall")`, ele se debate na queda e a câmera para.
- Ghouls mortos com a estaca ficam no chão até Matteo descansar ou renascer (`Encounter.reset`).
- `tools/gerar_sons.py`: monta os efeitos sonoros a partir das gravações de `tools/fontes_sons/` (precisa de ffmpeg, numpy e scipy). `python3 tools/gerar_sons.py passo` refaz só um.
- `scripts/sfx.gd`: efeitos. `Sfx.play(nó, "acerto")` sorteia entre `acerto.wav`, `acerto_2.wav`...; tudo sai no canal `Efeitos`. Ambientes são `.ogg` e não têm notas nem pingos.
- `scripts/music.gd`: música. `Music.play("lobisomem")` troca a faixa com fusão; o volume de cada uma fica em `TRACKS`. Cada fase escolhe a sua em `music`, no nó raiz.
- `tools/gerar_musicas.py`: recria as faixas de `music/`. O que instalar está no começo do arquivo.
- `scenes/main.tscn`: `target_height` no nó `Main` define o tamanho do pixel.
- `scenes/camera_rig.tscn`: `texel` aproxima ou afasta a câmera; o contorno fica no material de `Outline`.
- `scenes/clima.tscn`: luz da lua e luz ambiente. Instancie em cada mapa para manter o mesmo clima.
- Parâmetro global `character_fill`: luz própria dos personagens, para aparecerem no escuro.
- Prédios usam `scripts/building.gd` e materiais `_predio`: abrem como maquete quando tampam o jogador.
- `art/palette.png`: as cores permitidas na imagem, um pixel por cor.

## Fases
- `scenes/ponte_world.tscn`: cenário, inimigos e itens da Ponte Carlos. `scripts/bridge.gd` tem as dicas, o sobretudo, a flintlock e o portão.
- `scenes/cidade_world.tscn`: cidade, com praça central e dois ramos. `scripts/city.gd` tem itens, chave, tábuas e portões. `tools/gerar_cidade.py` monta o mapa a partir das áreas livres em `OPEN`; rodá-lo sobrescreve o que foi editado à mão na cena e nas peças que ele cria.
- `scenes/hospital_world.tscn`: hospital. `scripts/hospital.gd` tem o revólver, a chave, o atalho e a luta com o chefe. `tools/gerar_hospital.py` monta o mapa a partir dos cômodos em `OPEN` e sobrescreve edições manuais. Paredes ao sul e ao leste de um cômodo se abrem enquanto Matteo está nele (`opens_for`, em `scripts/building.gd`).
- `scenes/floresta_world.tscn`: floresta entre o hospital e a mansão. `scripts/forest.gd` tem os três fetiches, as raízes que eles prendem e a luta com Jonathan. `tools/gerar_floresta.py` monta o mapa a partir de `GLADES`, `TRAILS` e `STRAIGHTS` e sobrescreve edições manuais. As árvores são `MultiMesh`: o que tampa Matteo se abre pelo `reveal_radius` dos materiais `mata_*`.
- Jonathan: `scripts/warlock.gd` decide os golpes, o voo e a queda; números no nó raiz de `scenes/jonathan.tscn`; golpes, em `jonathan_moves.gd`. No ar só tiros e objetos aparados o alcançam. `scripts/hurled.gd` arremessa qualquer nó do grupo `arremessos`, que volta ao lugar se Matteo morrer.
- `scenes/mansao_world.tscn`: mansão. `scripts/mansion.gd` tem a claymore, as duas metades do brasão, os atalhos, a luta final e o amanhecer. `tools/gerar_mansao.py` monta o mapa e as peças a partir dos cômodos em `OPEN` e sobrescreve edições manuais; paredes, batentes, passagens e grupos vêm de `gerar_hospital.py`.
- Ghoul doméstico: `scripts/domestic_ghoul.gd` e `scenes/ghoul_domestico.tscn`. Num `Encounter`, ponha a cena em `creature`.
- Reforço chamado por chefe: `Encounter.summon`. Não conta para vencer a luta e cai junto com o chefe.
- `scripts/boss.gd`: o que os chefes têm em comum (segunda fase, escolha de golpes por peso, estaca, morte). Um chefe novo o estende e escreve `_choose`.
- Vampiro: `scripts/vampire.gd` decide os golpes, a névoa e a transformação; regeneração e os dois cavaleiros (`scenes/ghoul_cavaleiro.tscn`) da segunda fase também; números no nó raiz de `scenes/vampiro.tscn`; golpes, em `vampiro_moves.gd`; o sangue que ele atira é `scripts/blood_bolt.gd`.
- Final: passar do terraço chama `Progress.finish`, que abre `scenes/final.tscn` (`scripts/ending.gd`), com três páginas: o fim, a contagem da partida e os créditos. O menu abre só os créditos.
- Contagem (`scripts/tally.gd`): todo inimigo morto de vez e todo `Pickup` usado entram sozinhos. Inimigo novo precisa de nome em `GHOULS` ou `BOSSES`; item novo, de tipo em `KINDS` e do total em `ITEMS`. `tests/final_test.gd` acusa o que faltar.
- Créditos: `CREDITS`, em `scripts/ending.gd`. `LICENCAS.txt` (feito por `tools/gerar_licencas.gd`) vai no ZIP ao lado do `.exe`.
- Lobisomem: `scripts/werewolf.gd` decide os golpes e a segunda fase; vida, postura e ritmo ficam no nó raiz de `scenes/lobisomem.tscn`; golpes, em `lobisomem_moves.gd`.
- Van Der Linden, o chefe da cidade: `scripts/linden.gd` escolhe os golpes, a esquiva e a recarga (`loads`, quantos ataques à distância entre duas); números no nó raiz de `scenes/linden.tscn`; golpes, em `linden_moves.gd`. `hunter_bolt.gd` é o virote, que volta se for aparado; `hunter_trap.gd`, a armadilha; `bolt_rain.gd`, a chuva da segunda fase. A luta começa em `COURT_Z`, em `scripts/city.gd`; antes disso nada o acerta.
- Matriarca, a chefe da ponte: `scripts/matriarch.gd` escolhe os golpes e chama os mega ghouls; vida, postura, `brood_health` e onde eles pousam ficam no nó raiz de `scenes/matriarca.tscn`; golpes, em `matriarca_moves.gd`. `scripts/plague_glob.gd` é a praga cuspida e a poça; `scripts/ground_wave.gd`, a onda da segunda fase. A luta começa em `BOSS_Z`, em `scripts/bridge.gd`. Como ela fica fora da ponte, as armas a acertam pelo que estiver ao alcance, mãos, antebraços ou cabeça (`touch_point`); a câmera se inclina para ela e abre (`BOSS_VIEW`). Depois de cada pose, `matriarca_model.gd` tira braços e peito de dentro da mureta e do piso (`_clear`, `_chest_under`); `tests/matriarca_ponte_test.gd` mede isso em todos os golpes, e deve passar depois de qualquer mudança nos clipes.
- Chefe de corpo largo: `girth`, em `Fighter`, é o raio que golpes, tiros e explosões descontam da distância. `camera_rig.lean_to` faz a câmera mostrar também um chefe que fica longe.
- Chefe em outra fase: um `Encounter` com `boss` ligado e a cena dele em `creature`. Vencido, ele não volta. `scripts/fog_wall.gd` é a névoa que fecha a saída; `hud.boss` liga a barra de vida grande.
- `scripts/progress.gd`: armadura, armas, curas, amostras e pontos que passam de uma fase para a outra.
- Melhorias: `SKILLS` e `SKILL_COST`, em `scripts/player.gd`, têm as habilidades, quanto cada ponto soma e o custo, que sobe `COST_STEP` a cada `COST_EVERY` pontos na mesma habilidade. Os chefes crescem com o total de pontos gastos (`*_PER_LEVEL`, em `scripts/boss.gd`). `samples`, em cada inimigo, diz quantas amostras ele rende ao morrer de vez (o mega ghoul, três; o lobisomem, cinco). O painel da fogueira é `scripts/upgrade_panel.gd`; as amostras deixadas ao morrer ficam em `Stage.lost_samples`.
- `scripts/barrier.gd`: passagem fechada. `one_way` só abre pelo lado +Z; `blocker` é o portão ou as tábuas.
- Os ghouls contornam prédios por um mapa de caminhos feito ao abrir a fase (`Stage._bake_paths`). Longe demais, desistem e voltam ao lugar.
- `scripts/stage.gd`: o que toda fase tem (encontros, fogueira, morte, dicas). Uma fase nova estende `Stage` e precisa dos nós `Player` e `CameraRig`.
- Inimigos: cada `Encounter` em `Encontros` é um grupo que desperta junto; cada `Marker3D` filho é um ghoul. Mova, duplique ou apague os marcadores no editor.
- Texto na tela: `enter_zone()` mostra o nome grande e é só para zona nova; `notice()` é o aviso pequeno de itens e acontecimentos, com ícones em `Hud.ICONS`.
- Cenas de itens: `await show_item("machado", $Machado)`, em `Stage`, para o jogo e mostra Matteo pegando o item (sem o segundo argumento, vestindo). Chame depois de mudar o estado do jogador e antes de `notice`. Cada id é uma linha em `SCENES`, em `scripts/item_scene.gd`, com a pose e a frase. Segurar E por 1 segundo pula (`Cutscene.SKIP_HOLD`); nenhuma outra tecla pula. O teste que pega itens sem querer as cenas põe `ItemScene.enabled = false`.
- Áreas: `docs/areas-novas.md` descreve as áreas acrescentadas às quatro fases. Cada fase tem um nó `Areas`, com um filho por cômodo ou rua (`rect`, `label`, `zone`); o mapa da fase e o nome grande da primeira visita saem dele. `tools/gerar_ilha.py` monta a ilha Kampa e as áreas da ponte; `tools/pecas_fases.py`, as peças novas.
- Inimigos por fase: letras em `FOES`, em `tools/gerar_cidade.py`. `foe_strength`, na cena da fase, multiplica a vida e a postura dos ghouls comuns.
- `limits/global_shader_variables/buffer_size`, em `project.godot`, precisa crescer com o número de paredes que se abrem: se faltar, as últimas somem da tela.
- Cenas da história: `show_scene("lobisomem", chefe)`, em `Stage`, toca uma lista de planos de `SCENES`, em `scripts/story_scene.gd` (câmera, pose, som e frase de cada plano). Cada uma toca uma vez por partida, guardada em `Progress.seen_scenes`: depois de morrer, a luta começa direto. `Cutscene.enabled = false` desliga estas e as de itens. Ao mudar de câmera, confira com `tests/historia_test.gd -- --cena=lobisomem --shots=pasta`.
- Água: `shaders/water.gdshader`, com corrente, espuma nos pilares e anéis de queda. `tests/limites_test.gd` acha saídas do mapa e portões que entram na parede; rode-o ao mexer no cenário.
- Fogueira e itens são `Interactable`, usados com E.

## Mapa
- `scripts/stage_map.gd` tira o chão da malha de caminhos do `Stage` e guarda o que Matteo já viu; `scripts/map_panel.gd` desenha. Nada é feito à mão: mudar a cena muda o mapa.
- Portões aparecem se forem `Gate` e filhos diretos da fase; os de `Edificios` são cenário. Fogueiras, se forem `Bonfire`.
- Nomes de áreas: nó `Areas` na raiz da fase, com um Node3D por área e os metadados `rect` (X e Z) e `label`.
- O que foi visto vai para o jogo salvo ao descansar e ao sair da fase (`Progress.maps`).

## Menu, pausa e jogo salvo
- `scenes/menu_world.tscn`: o cenário do menu. `scripts/main_menu.gd` tem o título e as opções.
- `scripts/menu_list.gd`: a lista usada no menu e na pausa, com as páginas Opções e Controles. `scripts/pause_menu.gd` não abre enquanto `Stage.busy` for verdadeiro.
- `scripts/settings.gd`: volumes, tela cheia e idioma, em `user://opcoes.cfg`. O volume "Efeitos" só aparece se existir um canal de áudio com esse nome.
- Chegar a uma fase nova salva em `user://progresso.save` (`Progress.advance`); "Continuar" recomeça do início dela. O que `Progress.keep` guarda vai inteiro para o arquivo. Fase nova: acrescente em `Progress.PHASES`.

## Idiomas
- Inglês é o padrão; português se escolhe em Opções > Idioma, e a escolha fica em `user://opcoes.cfg`.
- No código e nas cenas, escreva os textos em português. `Hud`, `MenuList` e `UpgradePanel` traduzem ao desenhar, com os pares de `translations/en.po`.
- Texto com número: `tr("Matteo agora leva %d curas") % n`, para traduzir antes de pôr o número.
- `tests/idioma_test.gd` acusa texto sem tradução, letra que a fonte não tem e texto que não cabe na tela.

## Personagens
- `scenes/characters/*.tscn` são os modelos prontos para usar: `locomotion(velocidade)` escolhe parado, andar ou correr, e `flash()` pisca no dano. Ver `scripts/character_model.gd`.
- No combate, `scripts/pose_animator.gd` aplica os clipes de `player_moves.gd` e `ghoul_moves.gd` ao esqueleto e mantém o pé ou joelho mais baixo no chão. As armas ficam nos nós `Model/Sword` e `Model/Gun` de `scenes/player.tscn`: empunhadura na origem, lâmina ou cano para Y+.
- Os ossos seguem os nomes humanoides da Godot (`Hips`, `LeftUpperArm`...), então animações de outros pacotes podem ser adaptadas.
- `matteo.tscn` tem três armaduras, trocadas por `set_armor(0..2)`: sem sobretudo, com sobretudo cinza-escuro de detalhes pretos e, depois do lobisomem, com chapéu e bandana preta.
- `ghoul_domestico_luta.tscn`, `lobisomem_luta.tscn` e `vampiro_luta.tscn` são os modelos prontos para lutar (nó `Model` de um `Fighter`). Ataques e clipes ficam em `domestico_moves.gd`, `lobisomem_moves.gd` e `vampiro_moves.gd`, no formato de `ghoul_moves.gd`. Na segunda fase do vampiro, esconda `Model/Sword`.
- Tipos de ghoul em `scenes/`: `ghoul_cacador`, `ghoul_mega`, `ghoul_sombrio`, `ghoul_gargula` e os criados `ghoul_mordomo`, `ghoul_cozinheiro`, `ghoul_criada`, `ghoul_besteiro`. Entram em `creature` de um `Encounter`. Vida e ritmo ficam no nó raiz de cada cena; os golpes, em `scripts/*_moves.gd`; o comportamento, em `scripts/*_ghoul.gd`. Os modelos são gerados por `art/characters/fonte/variacoes.py`.
- Tipo novo: estenda `GhoulVariation`, devolva seus golpes em `_attacks()` e `_clips()` e escolha em `_choose()`. `parryable = false` já cuida do aviso vermelho e do stun em dobro. Projéteis saem em `_on_swing()`.
- Andar e correr vêm de movimentos prontos em `art/animations/`. `scripts/gait.gd` escolhe e acerta o ritmo pela velocidade, e `scripts/foot_plant.gd` prende cada pé onde ele pisou. Para converter outro movimento, veja `art/animations/fonte/converter.py`.
- Os `.glb` em `art/characters/` são gerados por `art/characters/fonte/personagens.py` (`pip install bpy`). `personagens.blend`, na mesma pasta, abre todos no Blender 5.3 ou mais novo. Rodar o script sobrescreve o que foi editado à mão.
- Stefan na forma humana: `art/characters/fonte/stefan.py`, com paleta própria (`cores_stefan.png`). Nas cenas, use `stefan_cena.tscn` com os movimentos de `scripts/stefan_moves.gd`; "stand" e "fallen" começam e terminam iguais, para repetir.
- Personagens dos chefes novos: `art/characters/fonte/chefes.py`, com paleta própria (`cores_chefes.png`). O ghoul doméstico de armadura é `ghoul_cavaleiro_luta.tscn`, com golpes em `scripts/cavaleiro_moves.gd`; "summoned" é a entrada dele. A Matriarca é `matriarca_luta.tscn`, com golpes em `scripts/matriarca_moves.gd`: fica fora da ponte, com a origem na linha do parapeito, e bate no ponto `target` que a luta escreve; as mãos de baixo agarram o parapeito. Juntas e canais a mais estão explicados em `scripts/matriarca_model.gd`. Jonathan é `jonathan_luta.tscn`, com os movimentos em `scripts/jonathan_moves.gd`: a luta escreve `lift` (altura dos pés) e ele flutua sozinho acima de 0,5 m; `hand_transform("r")` dá a palma da mão para os efeitos.
- Van Der Linden, chefe da cidade: `art/characters/fonte/linden.py`, com paleta própria (`cores_linden.png`) e material mais claro (`art/materials/linden.tres`), para o branco não virar bege no escuro. Cena `linden_luta.tscn`, movimentos em `scripts/linden_clips.gd`. Uma besta em cada mão: as juntas `sword` e `sword_l` as giram; `muzzle("r")` dá a ponta, `set_loaded("r", false)` esconde o virote e `set_burning(true)` o acende.
- Figuras e panos do cenário (mortos cobertos, camas, armaduras de enfeite, enforcados, santos da ponte, sacas, manchas de sangue): `art/characters/fonte/cenario.py` gera um `.glb` de cada em `art/props/`, com a paleta `cores_cenario.png` e o material `cenario.tres`. Nos geradores de fase, `Scene.model(nome, peça)` põe uma peça; com várias, `scripts/variant.gd` escolhe uma pelo lugar no mapa, para vizinhas saírem diferentes.
- Corpos caídos: seis moradores de Praga em `scenes/props/corpos/`, já na pose e sem esqueleto, gerados por `art/characters/fonte/corpos.py`. A origem fica no chão; `guarda.tscn` senta de costas para uma parede em Z = 0 e olha para Z-. O nó `Sangue` pode ser escondido.

## Teste e build
```
godot --path . --fixed-fps 60 -s tests/smoke_test.gd
godot --headless --path . --fixed-fps 60 -s tests/combat_test.gd
godot --headless --path . --fixed-fps 60 -s tests/weapons_test.gd
godot --headless --path . --fixed-fps 60 -s tests/reliquias_test.gd
godot --headless --path . --fixed-fps 60 -s tests/ponte_test.gd
godot --headless --path . --fixed-fps 60 -s tests/matriarca_test.gd
godot --headless --path . --fixed-fps 60 -s tests/linden_test.gd
godot --headless --path . --fixed-fps 60 -s tests/limites_test.gd
godot --headless --path . --fixed-fps 60 -s tests/fogueiras_test.gd
godot --headless --path . --fixed-fps 60 -s tests/partida_test.gd -- --fase=cidade  # um robô joga a fase inteira e mede a duração
godot --headless --path . --fixed-fps 60 -s tests/melhorias_test.gd
godot --headless --path . --fixed-fps 60 -s tests/cenas_test.gd -- --fase=ponte
godot --headless --path . --fixed-fps 60 -s tests/historia_test.gd -- --cena=abertura
godot --headless --path . --fixed-fps 60 -s tests/cidade_test.gd
godot --headless --path . --fixed-fps 60 -s tests/hospital_test.gd
godot --headless --path . --fixed-fps 60 -s tests/mansao_test.gd
godot --headless --path . --fixed-fps 60 -s tests/floresta_test.gd
godot --headless --path . -s tests/characters_test.gd
godot --headless --path . --fixed-fps 60 -s tests/variacoes_test.gd
godot --headless --path . --fixed-fps 60 -s tests/music_test.gd
godot --headless --path . --fixed-fps 60 -s tests/menu_test.gd
godot --headless --path . --fixed-fps 60 -s tests/sequencia_test.gd
godot --headless --path . --fixed-fps 60 -s tests/idioma_test.gd
godot --headless --path . --fixed-fps 60 -s tests/mapa_test.gd
godot --headless --path . --export-release Windows build/windows/Venator.exe
```
