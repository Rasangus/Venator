# Venator

Soulslike 3D lowpoly com filtro de pixel art, em Praga no século 19. Feito em Godot 4.8 (GDScript).

## Rodar
Abra `project.godot` na Godot 4.8 e aperte F5.

| Ação | Tecla |
|---|---|
| Andar | WASD |
| Correr | Shift |
| Câmera | Mouse |
| Soltar o mouse | Esc (clique para voltar) |

## Onde mexer
- `scenes/world.tscn`: cenário. As peças ficam em `scenes/props/` e as cores em `art/materials/`.
- `scenes/player.tscn`: velocidades no nó `Player`.
- `scenes/main.tscn`: `target_height` no nó `Main` define o tamanho do pixel; `dither_strength` fica no material de `Screen`.
- `art/palette.png`: as cores permitidas na imagem, um pixel por cor.

## Teste e build
```
godot --path . --fixed-fps 60 -s tests/smoke_test.gd
godot --headless --path . --export-release Windows build/windows/Venator.exe
```
