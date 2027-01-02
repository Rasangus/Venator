# Áreas novas das fases

Norte é -Z; tudo em y = 0. Retângulos em X e Z. Cada fase tem um nó `Areas`, com um filho por área:
metadados `rect` (Rect2 de X e Z), `label` (nome em português, vazio em passagens) e `zone` (mostra o nome grande na primeira visita).

- **Ponte**: uma grade fecha a ponte em z -62 e só abre pelo norte. O desvio passa pela Ilha Kampa, a oeste (x -58 a -18, z -92 a -30):
  largo, cais com a chave do barqueiro (emboscada), moinho, pomar e volta à ponte em z -70. Opcional: guarita a leste, em z -110.
- **Cidade**: Curtumes, a oeste do beco (x -76 a -38, z -98 a -60), no caminho do cemitério. Alfândega, a leste do mercado
  (x 60 a 100, z -96 a -48), agora com a chave do hospital. Opcionais: pátio dos livreiros (x -36 a -3, z -62 a -10) e capela (x -6 a 14, z -110 a -102). No pátio do hospital, Van Der Linden; a última fogueira fica na rua, em z -110.
- **Hospital**: o pátio passa a ter duas trancas. Oeste: isolamento e claustro (x -56 a -17, z -74 a -18), com a chave do diretor.
  Leste: capela depois do necrotério (x 41 a 60, z -62 a -42), com a chave do pátio, e a volta pela lavanderia (x 18 a 46, z -42 a -2) até a botica.
- **Mansão**: o brasão continua em duas metades, mais longe. Oeste: adega (x -56 a -34, z -62 a -44) e aposentos do lorde (x -42 a -19, z -90 a -64).
  Leste: laboratório (x 34 a 56, z -64 a -47) e capela profana (x 19 a 42, z -90 a -65). Opcionais: estufa e cocheira ao lado do jardim,
  quartos dos criados (x -56 a -34, z -41 a -25) e observatório (x 34 a 54, z -44 a -27).
- **Floresta** (fase nova): orla, encruzilhada com a fogueira e três fetiches a queimar: charco e árvore dos enforcados a oeste, serraria e capela em ruínas a leste.
  Atalhos de mão única voltam à encruzilhada dos dois lados. Queimados os três, as raízes do norte caem e abrem a trilha da clareira (0, -110), onde está Jonathan. Opcionais: cabana e barranco.

Inimigo diferente em um grupo misto: metadado `creature` (PackedScene) no Marker3D; sem ele, vale o `creature` do Encounter.

Letras dos inimigos nos geradores: g ghoul, c caçador, v gárgula, s sombrio, M mega, d doméstico, m mordomo, k cozinheiro, a criada, b besteiro.

Itens: fogo grego nos curtumes, no beco dos fardos, no refeitório e nos quartos dos criados; cruz na capela do hospital; besta no fim do necrotério; mosquete na sala de jantar; fogo grego na cabana da floresta.
