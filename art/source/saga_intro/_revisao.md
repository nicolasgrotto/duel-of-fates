# AT-77 — Revisão técnica da intro

| Caminho | Geradas | Selecionadas | Descartadas |
| --- | ---: | ---: | ---: |
| Aurora | 1 | 0 | 1 |
| Eclipse | 0 | 0 | 0 |

Aurora 01, camada de fundo: o planeta e as estrelas têm leitura clara, sem texto nem símbolos visíveis. O PNG original saiu em 1672 × 941. O brief exige 2816 × 1584 para que cada pixel da camada de 704 × 396 corresponda a um bloco de 4 × 4. A tentativa foi arquivada sem alteração em `aurora/discarded/aurora_1_far_01.png`. Veja [o prompt](prompts.md).

Retomar com uma saída de 2816 × 1584 ou aprovar uma especificação que aceite o tamanho nativo disponível e valide a redução, as margens e o registro da paralaxe. G-7 aguarda as folhas dos dois caminhos.

## Proposta para o G-7 — 30/11/2026

Aceitar fontes de **1672 × 941** de cada camada, mantendo o arquivo numerado original. Retirar o mesmo retângulo central de proporção exata 16:9 (`x=4, y=2, largura=1664, altura=936`) das três fontes e amostrar cada uma em **704 × 396** por vizinho mais próximo. Os 32 px laterais e 18 px verticais de reserva continuam fora do quadro de 640 × 360. O `PixelStage` mostra a janela de 640 × 360 a 2× em 720p ou 3× em 1080p.

Aplicar a chave magenta só no meio e na frente, na redução, e restringir a paleta de cada prancha a 16 cores. A camada distante fica opaca. As camadas e a câmera conservam os fatores 0,2 / 0,6 / 1,0 da AT-76. A prova será a primeira prancha completa de Aurora e a correspondente de Eclipse. Os guias representam a mesma estação, com a doca de onde saem os fios e duas silhuetas de naves na frente do Eclipse.

O brief continua vigente. A prova e a proposta vão ao G-7 antes da produção das demais pranchas.

### Resultados — 30/11/2026

As seis fontes mantêm 1672 × 941 e foram conferidas quanto a texto e símbolos. A conversão gera alpha binário. Os fundos usam só os tons escuros da paleta para preservar os planos de cor do céu e do planeta. Os quadros inteiros em 720p e 1080p usam duplicação exata de pixels. Duas execuções em pastas distintas deram os mesmos arquivos byte a byte.

| Prancha | Fundo | Meio | Frente | Varredura de 101 posições |
| --- | --- | --- | --- | --- |
| Aurora 01 | Planeta e estrelas | Anel e doca | Três fios ciano | Sem borda vazia. As três raízes continuam junto à doca em todos os quadros. |
| Eclipse 01 | Espaço vinho e estrelas | Anel e rotas âmbar | Duas naves em silhueta | Sem borda vazia. As naves ocultam de 327 a 332 pixels âmbar por quadro. |

Capturas da tela real de cena em `build/at77_g7_capturas/{720,1080}/`, três posições de câmera por caminho, com as legendas da Saga fora da arte. Foram usados recursos temporários e APPDATA isolado. `test_cutscene` 5/5.

- [Folha de Aurora](g7/preview_final/aurora/folha.png) e [métricas](g7/preview_final/aurora/metrics.json)
- [Folha de Eclipse](g7/preview_final/eclipse/folha.png) e [métricas](g7/preview_final/eclipse/metrics.json)

Para reproduzir, use `python art/source/saga_intro/g7/reproduce.py <aurora|eclipse> <fundo.png> <meio.png> <frente.png> --out <pasta_nova>`. Os originais de cada caminho estão em `g7/sources/`.

Recomendação para G-7: aprovar o formato de origem, a redução e a leitura da paralaxe nos dois pilotos. As dez pranchas restantes aguardam esse portão. A verificação de personagem e de emenda nas demais cenas fica para o lote e para a AT-93.

## Conferência da condição do G-7 — 30/11/2026

Formato de origem 1672 × 941, corte 1664 × 936 e camadas 704 × 396 na grade comum. A conversão reconstrói as bordas por região de cor. O filtro dá pesos às máscaras e reaplica a cor vencedora da paleta, com recuperação das estrelas no fundo e preservação do alpha do anel. A medida usa segmentos horizontais e verticais contínuos de transição RGBA, excluindo os que tocam a moldura. Reprova modo diferente de 1 px, P90 acima de 6 px, ou diferença de P90 acima de 3 px entre camadas. Os fundos antigos foram reprovados (P90 de 7 px).

| Prancha | Modo fundo / meio / frente | P90 fundo / meio / frente | União de cores opacas |
| --- | --- | --- | ---: |
| Aurora 01 | 1 / 1 / 1 px | 3 / 5 / 6 px | 16 |
| Eclipse 01 | 1 / 1 / 1 px | 3 / 4 / 5 px | 15 |

As seis camadas corrigidas passaram. As 101 posições de câmera por caminho ficaram dentro das margens. Foram verificadas 12 capturas em `build/at77_grid_captures/{720,1080}/`; houve avisos de liberação de recursos da Godot ao encerrar. `test_cutscene` 5/5. Folhas e métricas em `art/source/saga_intro/g7/preview_grid/{aurora,eclipse}/`. A conferência do autor precede as outras dez pranchas, a leitura do elenco e a AT-93.


## Lote final para o G-7 — 30/11/2026

Dez pranchas novas. Das 28 gerações, 26 foram selecionadas e duas foram descartadas na revisão de composição. Quatro camadas vazias completam os letreiros. Cada camada usa 704 × 396 e paralaxe 0,2 / 0,6 / 1,0. Nas camadas com desenho, degrau dominante de 1 px e P90 de até 6 px, com diferença de até 3 px por prancha. Nas novas pranchas, 16 cores na união das camadas e 101 posições conferidas sem borda exposta. Folhas e `metrics.json` em `art/source/saga_intro/g7/lote_30_11/`. Cada uma das 12 pranchas tem captura distinta com a interface e a legenda (`*_50.png`) em `build/at77_lot_nov30_capture/final/720/` e `1080/`. Na Godot com APPDATA isolado passaram 5/5 verificações de `test_cutscene`. A conversão reproduziu 40 arquivos byte a byte. Houve avisos de recursos na saída. Recomendo conferir a entrega da lâmina da Aurora, o contraste entre Soberano e Sombra Desperta, e a leitura do Ceifador contra as Salinas. A AT-93 aguarda a decisão sobre o G-7 final.
