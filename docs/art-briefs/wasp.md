# Brief: Vespa / Wasp

Herda [_style-base.md](_style-base.md). Referência: `art/reference/wasp/`. Task 34 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Aurora |
| Lâminas | `#ffd23f`, `#7cff6b`, `#ff6bd5` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

túnica curta cor de areia (`#5c4a33`), corpo `#2a2219`; sem capuz; rabo de cavalo castanho-claro; faixas nos antebraços. Muito inclinada para a frente, baixa. **Duas lâminas curtas e finas**: uma à frente, outra invertida para trás. Cabos com empunhadura.

## Direção definida para o caminho B — 08/11/2026

- Silhueta: baixa, ágil, muito inclinada para a frente, túnica curta e rabo de cavalo castanho-claro sem capuz. Corpo e braços seguem a espessura do próprio manequim; não copiar outro lutador.
- Roupa: tecido de areia com grandes dobras e costura discreta, roupa de baixo marrom-escura, faixas foscas nos antebraços, botas leves e cinto simples; nenhuma marca ou ornamento.
- Paleta: rampas da Vespa em _palettes.md, 16 cores. Rosto feminino genérico e cabelo preso legível na grade. Sem luz de lâmina pintada nos corpos ou peças.
- Armas: duas lâminas curtas finas amarelas, cabos curtos escuros com emissor metálico simples. Uma alta à frente e outra baixa invertida atrás conforme o manequim full. Nenhum pedido muda golpe, mão que corta ou coreografia.
- Produção: idle de identidade; depois 12 corpos inteiros sem braços, mãos, cabos ou lâminas, nas poses exatas; quatro peças de braço guiadas pelo próprio arms_x6.png. Tronco completo e ombros fechados.
- Prompts e contagens em art/source/wasp/prompts.md; seleção do agente separada da aprovação humana.

## Resultado das fontes — 08/11/2026

31 geradas, 17 selecionadas e 14 descartadas. Idle, 12 corpos sem braços e quatro peças completos; reconferência frames wasp após correção autorizada da extração (a892d98): saída 0, zero erros, IoU 0,942–0,989. A medição anterior 0,883–0,979 perdeu alguns tons claros; fontes e contagens não mudaram. Contagens por item, cada descarte e seleção final em art/source/wasp/prompts.md. Revisão e folha HTML locais em art/source/wasp/pilot_b/, fora do commit. Duas lâminas preservadas no idle; nenhuma mudança de golpe, coreografia ou integração. Aprovação humana pendente.

## Entregáveis da task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/wasp.png`; tentativa `art/source/portraits/wasp_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Rabo de cavalo castanho-claro e túnica leve preservados; rim amarelo #ffd23f. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
