# Brief: Protagonista

Herda [_style-base.md](_style-base.md). Referências e paletas: os lutadores dos quatro estilos da campanha, conforme a decisão de 09/11/2026 abaixo. Task 44 em `build/agent_tasks/`. Nenhuma referência própria a exportar.

> Nota de 27/11/2026 (AT-68): a decisão de 09/11 foi revertida pelo autor em 26/11/2026 só para os retratos. O retrato em camadas do protagonista tem brief próprio, escrito na AT-74; os corpos seguem a decisão de 09/11.

> Nota de 27/11/2026 (AT-68): a decisão de 09/11 foi revertida pelo autor em 26/11/2026 só para os retratos. O retrato em camadas do protagonista tem brief próprio, escrito na AT-74; os corpos seguem a decisão de 09/11.

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | escolhido |
| Lâminas | escolhida pelo jogador |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

**Errante** (capa longa azul-ardósia `#3e4a5e`, corpo `#1d222b`, acabamento `#7f90aa`, lenço, sem capuz nem máscara), **Vigia** (capa curta `#454d58`, capuz e máscara) ou **Peregrino** (capa longa terrosa `#51483c`, ombreiras, sem capuz ou máscara); mais Placas claras e Túnica em camadas; e, a pedido do autor, **Batedor** (túnica verde-oliva `#3c4630`, lenço, sem capa); **Nobre** (capa vinho `#4a1c24`, gola alta, acabamento dourado `#c8a45a`); **Cinzas** (capa cinza `#4a4a4e`, capuz sem máscara); **Duelista** (preto `#1c1a1e` com acabamento vermelho `#a83a3a`, gola e ombreiras, sem capa); **Andarilho do deserto** (areia `#8a7450`, capuz e lenço, sem capa); **Sentinela azul** (capa azul-aço `#2c3a52`, placas no peito).

## Referências próprias — histórico substituído

Em 08/11/2026, o autor havia escolhido disponibilizar manequins próprios. Essa decisão foi substituída em 09/11/2026 pela reutilização dos corpos de estilo. A ausência de art/reference/protagonist/ não é uma pendência.

## Escopo encerrado da task 44

Silhueta, roupas, punho, poses e peças de corpo vêm do lutador do estilo escolhido. Não gerar idle, corpos ou braços próprios para a protagonista. A validação das combinações de cabelo e barba sobre os corpos desenhados pertence à integração da task 45. Retratos da task 46 ficam fora desta etapa.

## Resultado —09/11/2026

09/11/2026. 0 imagens geradas,0 selecionadas,0 descartadas. Nenhum pedido enviado ao gerador para este item.

Item encerrado sem geração por decisão do autor. Os corpos desenhados e as verificações de pipeline pertencem aos respectivos lutadores; não há comando frames protagonist a executar nesta etapa. As roupas configuráveis, variantes e integração não foram verificadas. Nenhuma task foi renomeada para DONE; a aprovação visual do restante do lote continua pendente.

## Decisão do autor — 09/11/2026

A protagonista **não terá corpo nem manequins próprios**. Ela continua usando o corpo do lutador do estilo escolhido na campanha (`CampaignData.styles`): Técnica → Guardião, Fúria → Sombra, Voo → Garça, Coldre → Coldre (rig do Guardião). Esses corpos desenhados já saem pelo pipeline de cada lutador. Este item fica **encerrado sem geração de imagens**, e a decisão de 08/11 sobre manequins próprios foi substituída. Nada a exportar em `art/reference/protagonist/`.

Fica para a integração (task 45, Claude Code): conferir no jogo as combinações de cabelo e barba escolhidas pelo jogador sobre cada corpo desenhado de estilo.

## Retrato em camadas (decisão de 26/11/2026)

**Reversão parcial.** Em 26/11/2026 o autor reverteu a decisão de 09/11 **só para retratos**: o protagonista ganha um retrato montado com as peças escolhidas na criação. Os corpos de jogo continuam os do estilo (Técnica → Guardião, Fúria → Sombra, Voo → Garça, Coldre → Coldre, Par → Vespa, Colosso → Bastião). Especificação da AT-74; as imagens são da AT-75 (Codex), depois do G-6a.

### Enquadramento

- Busto: cabeça inteira, pescoço e ombros, base do quadro cortando o peito, como os retratos da task 46. Cabeça levemente em três quartos (cerca de 20°) voltada para a direita, olhar à frente, expressão neutra e firme.
- Grade final 64 × 64; leitura conferida também em 110 × 110 (hub). A fonte quadrada é preservada no tamanho de origem e reamostrada por vizinho mais próximo em tela inteira para **1024 × 1024** (16 px por pixel final), alinhada ao manequim, conforme o G-6b de 30/11/2026.
- Manequim e âncoras: `art/reference/protagonist/portrait/` (`bust_1024.png`, `bust_64.png`, `layout.json` com topo da cabeça, linha dos olhos, queixo, base do pescoço e ombros; `mask_<camada>_1024.png` e `_64.png` com a área onde cada camada pode desenhar).
- Rosto sem traço de pessoa ou personagem conhecido. O protagonista é personalizável: o rosto é neutro e serve a qualquer combinação.

### Camadas e ordem

Ordem de empilhamento, de baixo para cima: **base → barba → traje → cabelo**.

| Camada | Arquivos | Desenha | Slots permitidos |
| --- | --- | --- | --- |
| Base | `base.png` | Rosto, olhos, nariz, boca, orelhas, pescoço e ombros nus | Pele |
| Barba | `beard_short.png`, `beard_full.png`, `beard_long.png`, `beard_mustache.png` | Só os pelos do rosto | Cabelo |
| Traje | `outfit_<id>.png` para os 11 trajes de `data/story/outfits/` | Roupa, gola, capa, ombreiras, placas, lenço, capuz e máscara do traje | Manto, Corpo, Acabamento, Metal, Couro |
| Cabelo | `hair_<estilo>.png` para os 11 estilos (o raspado não tem camada) | Só o cabelo | Cabelo |

Total: 27 camadas, todas em `art/source/protagonist/portrait/<camada>.png`.

### Cores-chave (codificação de slot)

Cada camada é pintada só com as cores-chave dos seus slots, em três tons por slot (sombra, meio, luz), sem degradê, sem dither e sem luz de borda. O pipeline reconhece o slot pela cor e guarda só o tom; no jogo, a pele, o cabelo e o traje vêm da paleta escolhida na criação, como nos lutadores. A luz de borda (`[RIM]`) fica de fora: a camada precisa trocar de cor.

- Pele: **#c4936c** (tom de meio; sombra e luz mais escuras e mais claras da mesma cor).
- Cabelo e barba: **#5a3d26**.
- Traje: as cores do próprio traje, do `CostumeData`:

| Traje | Manto | Corpo | Acabamento | Metal | Couro | Peças visíveis |
| --- | --- | --- | --- | --- | --- | --- |
| `wanderer` | #3e4a5e | #1d222b | #7f90aa | #9aa3ad | #3a2c22 | capa, lenço |
| `watcher` | #454d58 | #222730 | #83909e | #9aa3ad | #2c2a2a | capuz, máscara, capa |
| `pilgrim` | #51483c | #28231e | #a0957e | #9aa3ad | #3a2c22 | capa, ombreiras |
| `plate` | #b9bcc7 | #2a2d33 | #e4e2dc | #9aa3ad | #3a3530 | placa, ombreiras |
| `layered` | #2b2119 | #120f0d | #4d3c2d | #6b6f78 | #1a1412 | gola, capa |
| `scout` | #3c4630 | #1c2018 | #8a946a | #7a7e86 | #2a2218 | lenço |
| `noble` | #4a1c24 | #1c0f12 | #c8a45a | #8a8f96 | #2a1814 | gola, capa |
| `ash` | #4a4a4e | #202024 | #9a9aa0 | #6a6e74 | #1c1c20 | capuz, capa |
| `duelist` | #1c1a1e | #0e0d10 | #a83a3a | #7a7e86 | #141012 | gola, ombreiras |
| `desert` | #8a7450 | #3a3024 | #d8c49a | #8a8478 | #4a3a28 | capuz, lenço |
| `sentry` | #2c3a52 | #141a26 | #9ab0cc | #a0a8b4 | #1c2028 | placa, capa |

Nos trajes com Corpo e Couro muito próximos (`layered`, `duelist`), o Couro aparece só em tiras e cintos, nunca encostado em área grande de Corpo, para o slot não ser confundido.

### Oclusão (em dados, `data/story/protagonist_portrait.tres`)

| Peça do traje | Efeito | Trajes |
| --- | --- | --- |
| Capuz | Esconde a camada de cabelo | `watcher`, `ash`, `desert` |
| Máscara | Esconde a camada de barba | `watcher` |
| Gola alta ou lenço | A barba longa vira a barba cheia | `wanderer`, `layered`, `scout`, `noble`, `duelist`, `desert` |

Por isso o capuz é desenhado inteiro na camada do traje (sem buraco para cabelo), e o cabelo nunca precisa passar por cima de gola ou capa.

### Entrega para a AT-75

- Uma imagem por pedido, fundo magenta #FF00FF puro, tela quadrada alinhada a `bust_1024.png` (anexar o manequim e a máscara da camada a cada pedido).
- Na grade 64 × 64, exigir contenção ≥ 95% na máscara permitida da AT-74 e IoU ≥ 0,85 contra o alvo da variante, medido antes de qualquer recorte pela máscara. O cabelo curto e as demais variantes em forma de calota têm contorno irregular na testa e descem pelas têmporas até a linha da orelha. A folha da correção é conferida antes do lote restante.
- Sem texto, letra, emblema, insígnia, logo ou símbolo, inclusive em placas, golas e fivelas. Imagem com símbolo é descartada, nunca apagada depois.
- Registrar prompts, descartes e seleção em `art/source/protagonist/portrait/prompts.md`, `_revisao.md` e `docs/art-briefs/_lessons.md`.
- Conversão: `python tools/art/make_portrait_layers.py build --verify` grava `assets/ui/portraits/protagonist/` e o `manifest.json` com a fração dentro da máscara, o IoU e o hash de cada camada. Duas execuções iguais.

### Provisórios e teste

As camadas atuais em `assets/ui/portraits/protagonist/` são **provisórias**, geradas por código (`make_portrait_layers.py provisional` + `build`): formas simples na grade, só para provar a montagem. A folha `build/inspect/74/74_portrait_sheet.png` mostra 12 combinações em 64 e 110 px; `74_live_*.png` mostra a troca de cor de cabelo e de pele ao vivo no mesmo componente.
