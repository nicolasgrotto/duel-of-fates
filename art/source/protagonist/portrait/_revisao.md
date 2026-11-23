# AT-75 — Revisão técnica do retrato

| Lote | Geradas | Selecionadas | Descartadas |
| --- | ---: | ---: | ---: |
| Base | 1 | 0 | 1 |
| Trajes, cabelos e barbas | 0 | 0 | 0 |

A tentativa `discarded/base_01.png` saiu em 1254 × 1254. O brief pede uma fonte original em 1024 × 1024 e `make_portrait_layers.py` rejeita o tamanho entregue. A inspeção visual mostrou a silhueta do busto e o rosto em três quartos, sem texto ou símbolos. A tentativa está preservada byte a byte. Veja [o prompt](prompts.md).

As máscaras da AT-74 definem áreas permitidas compartilhadas. O bigode provisório tem 16 pixels na máscara de 598 (IoU 0,0268); o cabelo curto tem 218 na máscara de 1888 (IoU 0,1155). Chegar a 0,85 exigiria preencher pelo menos 509 e 1605 pixels, respectivamente. Para retomar, recomenda-se validar os 95% de contenção contra a área permitida e aprovar uma silhueta-alvo por variante para aplicar o IoU de 0,85. Também é necessário obter exportação nativa em 1024 × 1024 ou aprovar fonte canônica normalizada pelo pipeline.

## Proposta para o G-6b — 29/11/2026

Aceitar uma fonte **quadrada**, mantendo o PNG original numerado. A prova de conversão reamostra toda a tela para 1024 × 1024 pelo vizinho mais próximo, sem cortar ou transladar. Isso mantém as âncoras proporcionais do manequim e preserva as cores amostradas. A redução de 1024 × 1024 para 64 × 64 usa a cobertura e o pipeline aprovado da AT-74. O teste mede a silhueta antes de qualquer recorte por máscara. Comparação com a prova de 1254 × 1254:

| Método | Dentro da área | IoU da base |
| --- | ---: | ---: |
| Enquadramento inteiro, vizinho mais próximo | 99,35% | 0,9935 |
| Corte central, 115 px por lado | 85,82% | 0,8123 |

Para cada camada, medir **contenção ≥ 95%** pela área permitida da AT-74 e **IoU ≥ 0,85** pela silhueta-alvo fixa em 64 × 64. A base continua usando a silhueta do manequim. Os 11 cabelos, as quatro barbas e o traje de prova Wanderer usam alvos derivados dos provisórios da AT-74. O alvo do bigode foi deslocado três pixels à direita e os dois cantos de cima foram recuados para casar com o nariz e a boca da base em três quartos. As silhuetas ficam em `g6b/targets/target_masks.json`, definidas antes das imagens e dentro das áreas permitidas. Raster de alvo branco ou colorido serve apenas como guia de geração. Os PNGs de teste normalizados e a folha são saídas derivadas locais.

Esta proposta cobre uma amostra por camada. A mudança de critério e o formato entram no brief após decisão do autor no G-6b.

Na primeira montagem, a capa deixou faixas de pele junto ao lenço. Para a segunda prova do traje, o alvo cobre os pixels do ombro da base a partir da linha 44. Essa extensão foi desenhada no guia antes do segundo pedido e permanece dentro da área permitida.

### Resultado da prova — 30/11/2026

| Camada | Original selecionado | Contenção | IoU contra o alvo |
| --- | --- | ---: | ---: |
| Base | `base_01.png` | 99,35% | 0,99351 |
| Traje Wanderer | `outfit_wanderer_02.png` | 100% | 1,00000 |
| Cabelo curto | `hair_short_01.png` | 100% | 1,00000 |
| Bigode | `beard_mustache_01.png` | 100% | 1,00000 |

Uma base reaproveitada, quatro novas gerações, três selecionadas e uma descartada. Os quatro originais escolhidos são de 1254 × 1254. Todos foram conferidos visualmente quanto a texto, marcas e símbolos. A segunda prova do traje cobriu todos os pixels de ombro da base abaixo da linha 44. A composição foi conferida com e sem bigode em grade 64 × 64 e no tamanho 110 × 110 do hub. Duas execuções da conversão, em pastas distintas, produziram os mesmos arquivos byte a byte.

- [Folha composta](g6b/preview_final/folha_composta.png)
- [Silhuetas de cabelo e barba](g6b/preview_final/folha_silhuetas.png)
- [Métricas e hashes dos quatro originais](g6b/preview_final/metrics.json)

Para reproduzir a medição e a folha, rode da raiz e use um diretório de saída novo:

```powershell
python art/source/protagonist/portrait/g6b/reproduce.py sheet base=g6b/sources/base_01.png outfit_wanderer=g6b/sources/outfit_wanderer_02.png hair_short=g6b/sources/hair_short_01.png beard_mustache=g6b/sources/beard_mustache_01.png --out build/at75_g6b_repeticao
```

Recomendação para o G-6b: aprovar a reamostragem da tela inteira e os alvos individuais, mantendo 95% de contenção e IoU 0,85. Aprovação do critério permite completar as demais 23 camadas. A AT-94 depende desse lote e da sua aprovação.

## Conferência da condição do G-6b — 30/11/2026

O novo alvo do cabelo curto tem 287 células, ante 218. As duas têmporas chegam à linha 27 da grade 64 × 64 (índices a partir de zero); na testa, a borda termina entre as linhas 18 e 21. O mesmo contorno de implantação foi aplicado aos alvos das 11 variantes, preservando as extensões específicas de cada estilo e a máscara permitida. A geração `hair_short_02.png` atingiu IoU 1,000 e contenção 100%. A folha em `art/source/protagonist/portrait/g6b/preview_temples/folha_composta.png` mostra as quatro combinações de tamanho e bigode. `metrics.json` registra a geometria. Godot com APPDATA isolado: retrato 5/5 e ouros 3/3. Aguardando conferência antes das outras 23 camadas e da AT-94.


## Lote final para o G-6b — 30/11/2026

38 gerações novas, 23 selecionadas e 15 descartadas. As quatro provas aprovadas completam as 27 camadas. IoU mínimo 0.855649 e contenção mínima 99.01%. Todos os trajes cobrem os ombros da base desde a linha 44. A folha de cada grupo mostra a composição em 64 e 110 px. Folhas e `metrics.json` em `art/source/protagonist/portrait/g6b/lote_30_11/review/`. As fontes selecionadas preservam o tamanho original e estão no acervo local. Na Godot com APPDATA isolado passaram 5/5 verificações de `test_protagonist_portrait`. A conferência reproduziu 46 arquivos byte a byte. Recomendo conferir primeiro a implantação nos cabelos amarrados e a leitura das golas e dos ombros em 64 px. A montagem na Saga fica para a AT-94 depois da aprovação do G-6b final.
