# Venator

Soulslike isométrico 3D lowpoly com filtro de pixel art, em Praga no século 19. Feito em Godot 4.8 (GDScript).

## Rodar
Abra `project.godot` na Godot 4.8 e aperte F5.

| Ação | Tecla |
|---|---|
| Andar | WASD |
| Correr | Shift |

## Onde mexer
- `scenes/world.tscn`: cenário. As peças ficam em `scenes/props/` e as cores em `art/materials/`.
- `scenes/player.tscn`: velocidades no nó `Player`.
- `scenes/main.tscn`: `target_height` no nó `Main` define o tamanho do pixel.
- `scenes/camera_rig.tscn`: `texel` aproxima ou afasta a câmera; o contorno fica no material de `Outline`.
- Prédios usam `scripts/building.gd` e materiais `_predio`: abrem como maquete quando tampam o jogador.
- `art/palette.png`: as cores permitidas na imagem, um pixel por cor.

## Personagens
- `scenes/characters/*.tscn` são os modelos prontos para usar: `locomotion(velocidade)` escolhe parado, andar ou correr, e `flash()` pisca no dano. Ver `scripts/character_model.gd`.
- Os ossos seguem os nomes humanoides da Godot (`Hips`, `LeftUpperArm`...), então animações de outros pacotes podem ser adaptadas.
- Os `.glb` em `art/characters/` são gerados por `art/characters/fonte/personagens.py` (`pip install bpy`). `personagens.blend`, na mesma pasta, abre todos no Blender 5.3 ou mais novo. Rodar o script sobrescreve o que foi editado à mão.

## Teste e build
```
godot --path . --fixed-fps 60 -s tests/smoke_test.gd
godot --headless --path . -s tests/characters_test.gd
godot --headless --path . --export-release Windows build/windows/Venator.exe
```
