# AT-75 — Revisão técnica do retrato

| Lote | Geradas | Selecionadas | Descartadas |
| --- | ---: | ---: | ---: |
| Base | 1 | 0 | 1 |
| Trajes, cabelos e barbas | 0 | 0 | 0 |

A tentativa `discarded/base_01.png` saiu em 1254 × 1254. O brief pede uma fonte original em 1024 × 1024 e `make_portrait_layers.py` rejeita o tamanho entregue. A inspeção visual mostrou a silhueta do busto e o rosto em três quartos, sem texto ou símbolos. A tentativa está preservada byte a byte. Veja [o prompt](prompts.md).

As máscaras da AT-74 definem áreas permitidas compartilhadas. O bigode provisório tem 16 pixels na máscara de 598 (IoU 0,0268); o cabelo curto tem 218 na máscara de 1888 (IoU 0,1155). Chegar a 0,85 exigiria preencher pelo menos 509 e 1605 pixels, respectivamente. Para retomar, recomenda-se validar os 95% de contenção contra a área permitida e aprovar uma silhueta-alvo por variante para aplicar o IoU de 0,85. Também é necessário obter exportação nativa em 1024 × 1024 ou aprovar fonte canônica normalizada pelo pipeline.
