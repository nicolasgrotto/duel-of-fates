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
