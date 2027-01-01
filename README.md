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
- `scenes/clima.tscn`: luz da lua e luz ambiente. Instancie em cada mapa para manter o mesmo clima.
- Parâmetro global `character_fill`: luz própria dos personagens, para aparecerem no escuro.
- Prédios usam `scripts/building.gd` e materiais `_predio`: abrem como maquete quando tampam o jogador.
- `art/palette.png`: as cores permitidas na imagem, um pixel por cor.

## Teste e build
```
godot --path . --fixed-fps 60 -s tests/smoke_test.gd
godot --headless --path . --export-release Windows build/windows/Venator.exe
```
