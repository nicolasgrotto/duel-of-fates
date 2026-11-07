# Câmera na grade 640×360 (task 24)

**Estado: concluído.** O autor manteve o zoom contínuo (D2) e aceitou a altura atual dos lutadores até as peças novas.

## Como foi medido

Ferramenta `build/v12/camera_test.tscn`, que monta o duelo real (Guardião × Sombra, Plataforma de Treino) e desenha um padrão de teste na camada de brilho: colunas e linhas de 1 pixel da grade, em vermelho e azul alternados, com uma coluna verde de referência. Cada quadro é lido na tela e cada faixa vira uma largura em pixels de tela (a cor mais próxima decide o pixel de borda mesclado). Rodou em 1280×720 e em 1920×1080 nativos, nas três formas de zoom:

- **Neutro:** lutadores a 140 u um do outro.
- **Separação:** os dois se afastam até 840 u e voltam, em 4 s; a câmera real decide o zoom.
- **Punch-in:** `CameraRig.impulse` de 3%, como num golpe forte.
- **Panorâmica neutra e panorâmica afastada:** os dois andam juntos 0,3 u por quadro, com o zoom parado.
- **Shimmer:** porcentagem das colunas (identificadas pela distância até a coluna verde) cuja largura muda de um quadro para o seguinte.

No Chrome, a build exportada foi jogada em CPU vs CPU, e cada captura passou por `build/v12/grid_check.py`, que mede a periodicidade das bordas e conta pixels mesclados numa linha.

## Enquadramento neutro

| Onde | Grade visível | Pixel na tela | Larguras medidas | Mudanças na panorâmica |
| --- | --- | --- | --- | --- |
| Nativo 1280×720 | 640×360 | 2 px | todas 2 (horizontal e vertical) | 0 de 23.160 |
| Nativo 1920×1080 | 640×360 | 3 px | todas 3 | 0 de 23.160 |
| Chrome 1280×720 | — | 2,00 px | 100% das bordas na grade, 0 pixel mesclado | — |
| Chrome 1920×1080 | — | 3,00 px | 100% das bordas na grade, 0 pixel mesclado | — |

1440p não foi medido: pela mesma conta, dá 4 px por pixel. Para chegar a isso, foram duas mudanças. O enquadramento neutro passou a ser definido pela altura da grade (`neutral_grid_height` = 360), e não mais pela fração da tela. E o `PixelStage` do duelo encaixa a imagem em pixel inteiro de tela, desenhando com um `Sprite2D`. Com o `TextureRect` anterior, a Godot arredondava a posição em unidades de canvas, e em 720p metade das posições caía no meio de um pixel de tela, borrando todas as bordas numa panorâmica.

## Fora do neutro: as três formas

| Forma | Resolução | Escala percorrida | Larguras | Maior desvio da média | Shimmer na separação | Shimmer na panorâmica afastada | Punch-in |
| --- | --- | --- | --- | --- | --- | --- | --- |
| **Contínuo** (atual) | 720p | 1,31–2,00 | 1–2 px | 0,99 px | 28,6% | 22,8% | 2,00 → 2,06 (visível) |
| **Contínuo** (atual) | 1080p | 1,95–3,00 | 1–3 px | 0,99 px | 23,5% | 11,1% | 3,00 → 3,09 (visível) |
| **Degraus inteiros** | 720p | 1 ou 2 | exatas | 0 | 0,8% (só nos saltos) | 0% | some |
| **Degraus inteiros** | 1080p | 2 ou 3 | exatas | 0 | 1,7% | 0% | some |
| **Transição curta** (0,18 s) | 720p | 1–2 | exatas fora da transição | 0,91 px | 1,5% | 0% | some |
| **Transição curta** (0,18 s) | 1080p | 2–3 | exatas fora da transição | 0,86 px | 2,4% | 0% | some |

- **Contínuo** cumpre o critério de largura: nenhum pixel passa de 1 px de tela da média. Mas, sempre que o zoom sai do neutro, uma em cada quatro ou cinco colunas muda de largura entre dois quadros. Na tela, isso é um tremido fino nas bordas durante a aproximação, o recuo e as panorâmicas com zoom aberto. O `pixel_upscale.gdshader` suaviza a borda e deixa o tremido discreto, mas ele existe.
- **Degraus inteiros** elimina o tremido, mas o zoom passa a saltar. Em 720p, os únicos degraus possíveis são 2× e 1×: já na distância média (440 u entre os lutadores) a câmera cai para 1×, os lutadores ficam com metade do tamanho e aparece o vazio além das bordas da arena. Em 1080p o salto é de 3× para 2×, menos brusco. O punch-in de 3% desaparece, porque nunca alcança o degrau seguinte.
- **Transição curta** é a mesma coisa, só que o salto vira um zoom de 0,18 s. O tremido fica restrito a esses instantes, e os problemas de enquadramento e de punch-in continuam.

Capturas, com as três formas lado a lado (perto, meio, longe e punch-in): `build/v12/camera/sheet_modes_720.png` e `sheet_modes_1080.png`. Detalhe ampliado 4×: `sheet_pixels_720.png` e `sheet_pixels_1080.png`. Medidas por quadro: `build/v12/camera/camera_<res>_m<forma>.csv`.

## Recomendação

**Manter o zoom contínuo.** O neutro, onde o duelo passa a maior parte do tempo, ficou perfeito: escala inteira, todos os pixels iguais e nenhum tremido na panorâmica. Fora dele, o desvio fica dentro do critério, e o tremido é fino e passageiro. As duas alternativas trocam esse tremido por saltos de enquadramento que, em 720p, deixam os lutadores minúsculos e eliminam o punch-in, um dos momentos-assinatura do jogo. A forma fica num dado (`EffectsConfig.zoom_mode`), então trocar é mudar um valor.

## Altura dos lutadores

Medida do chão ao topo da cabeça, na grade, com o lutador ereto (`RigPose` padrão) e em guarda:

| Lutador | Ereto | Em guarda |
| --- | --- | --- |
| Guardião, Haste, Garça, Corsária, Lince, Ancião, Predestinado (as duas versões), Coldre | 95 | 89–93 |
| Espelho, Soberano | 98 | 96 |
| Brasa, Eco | 98 | 89 |
| Bastião | 100 | 91 |
| Sombra, Forja | 102 | 93–95 |
| Ceifador | 94 | 87 |
| Vespa | 92 | 84 |
| Sombra Desperta (chefe) | 109 | 101 |

A caixa do corpo na simulação tem 150 u, exatamente 100 px. Os sprites, porém, chegam a cerca de 142 u no lutador padrão, por causa da proporção atual das peças. Por isso o critério de 100 ± 4 px ereto é cumprido por Espelho, Soberano, Brasa, Eco, Bastião, Sombra e Forja, e fica 1 a 8 px abaixo nos demais. Pôr todos em 100 px exige mudar a proporção das peças, não a grade: a cabeça de ~11 px e o corpo de ~7 cabeças do ART_DIRECTION. Isso cabe nas peças novas das tasks 27 e 35 a 45.

## Punch-in

Os golpes do jogo pedem de 2% a 6% de aproximação (`EffectsConfig`). O teste usou 3%, valor de golpe forte, e a escala subiu de 2,00 para 2,06 em 720p e de 3,00 para 3,09 em 1080p. Parry perfeito e K.O. pedem mais, então ficam ainda mais visíveis.

## Cabos na grade nova

A task 23 deixou três pares de cabos parecidos na grade de 2 u: Sombra e Sombra Desperta, Corsária e Predestinado, Vespa e Espelho. Em 1,5 u, as peças que os diferenciam passam a aparecer: as duas aletas da Sombra Desperta, o capuz e o arco de mão da Corsária, a ponta da agulha e o enrolado da Vespa. Folha: `build/v12/hilts24/sheet_pairs.png` (antes e depois, ampliada 8×). Nenhuma mudança no catálogo.

## Decisões do autor

1. **Forma do zoom: contínuo.** `EffectsConfig.zoom_mode` fica em `Continuous`. As outras duas formas continuam no código, para comparação.
2. **Altura: medida atual aceita.** O critério de 100 ± 4 px passa a valer para as peças novas, das tasks 27 e 35 a 45, e não para as atuais.
