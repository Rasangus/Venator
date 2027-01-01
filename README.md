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
| Curar | R |
| Cravar a estaca em ghoul caído ou ajoelhado | E |
| Recomeçar a arena com 1, 2 ou 3 ghouls | 1, 2, 3 |
| Trocar a armadura, só na arena | T |
| Esconder os controles | F1 |

F5 abre a arena de teste (`scenes/arena.tscn`). O cenário da ponte está em `scenes/main.tscn` (F6 com ela aberta).

## Onde mexer
- `scenes/world.tscn`: cenário. As peças ficam em `scenes/props/` e as cores em `art/materials/`.
- `scenes/player.tscn`: velocidades no nó `Player`.
- `scripts/player_moves.gd`: armas, com dano, alcance, tempos e animações de cada golpe.
- `scripts/ghoul_moves.gd`: os ataques do ghoul. Vida, postura e ritmo ficam no nó `Ghoul` de `scenes/ghoul.tscn`.
- Fôlego, esquiva, janela do aparar e cura: nó `Player` de `scenes/player.tscn`.
- `tools/gerar_sons.py`: recria os sons provisórios (precisa de numpy).
- `scenes/main.tscn`: `target_height` no nó `Main` define o tamanho do pixel.
- `scenes/camera_rig.tscn`: `texel` aproxima ou afasta a câmera; o contorno fica no material de `Outline`.
- `scenes/clima.tscn`: luz da lua e luz ambiente. Instancie em cada mapa para manter o mesmo clima.
- Parâmetro global `character_fill`: luz própria dos personagens, para aparecerem no escuro.
- Prédios usam `scripts/building.gd` e materiais `_predio`: abrem como maquete quando tampam o jogador.
- `art/palette.png`: as cores permitidas na imagem, um pixel por cor.

## Personagens
- `scenes/characters/*.tscn` são os modelos prontos para usar: `locomotion(velocidade)` escolhe parado, andar ou correr, e `flash()` pisca no dano. Ver `scripts/character_model.gd`.
- No combate, `scripts/pose_animator.gd` aplica os clipes de `player_moves.gd` e `ghoul_moves.gd` ao esqueleto e mantém o pé ou joelho mais baixo no chão. As armas ficam nos nós `Model/Sword` e `Model/Gun` de `scenes/player.tscn`: empunhadura na origem, lâmina ou cano para Y+.
- Os ossos seguem os nomes humanoides da Godot (`Hips`, `LeftUpperArm`...), então animações de outros pacotes podem ser adaptadas.
- `matteo.tscn` tem três armaduras, trocadas por `set_armor(0..2)`: sem sobretudo, com sobretudo e com o reforço do lobisomem.
- `ghoul_domestico_luta.tscn`, `lobisomem_luta.tscn` e `vampiro_luta.tscn` são os modelos prontos para lutar (nó `Model` de um `Fighter`). Ataques e clipes ficam em `domestico_moves.gd`, `lobisomem_moves.gd` e `vampiro_moves.gd`, no formato de `ghoul_moves.gd`. Na segunda fase do vampiro, esconda `Model/Sword`.
- Andar e correr vêm de movimentos prontos em `art/animations/`. `scripts/gait.gd` escolhe e acerta o ritmo pela velocidade, e `scripts/foot_plant.gd` prende cada pé onde ele pisou. Para converter outro movimento, veja `art/animations/fonte/converter.py`.
- Os `.glb` em `art/characters/` são gerados por `art/characters/fonte/personagens.py` (`pip install bpy`). `personagens.blend`, na mesma pasta, abre todos no Blender 5.3 ou mais novo. Rodar o script sobrescreve o que foi editado à mão.

## Teste e build
```
godot --path . --fixed-fps 60 -s tests/smoke_test.gd
godot --headless --path . --fixed-fps 60 -s tests/combat_test.gd
godot --headless --path . -s tests/characters_test.gd
godot --headless --path . --export-release Windows build/windows/Venator.exe
```
