# Brief: Haste / Lance

Herda [_style-base.md](_style-base.md). Referência: `art/reference/lance/`. Task 36 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Eclipse |
| Lâminas | `#a46bff`, `#6b7cff`, `#ff6bff` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

túnica cinza-violeta (`#3b3348`), corpo `#1c1924`; sem capuz; cabelo curto; cinto na cor do acabamento. Ereta, longe do oponente. **Cabo de mais de um metro**, como uma lança, com faixas escuras ao longo. Lâmina violeta.

## Direção definida para o caminho B — 08/11/2026

- Silhueta: alta e ereta, corpo estreito, cabelo curto sem capuz, túnica cinza-violeta e haste longa. O próprio manequim define a espessura e os marcos anatômicos.
- Roupa: túnica de tecido pesado com lapelas simples, dobras grandes, cinto violeta e roupa escura de baixo; botas leves de couro muito escuro #25202c, sem caneleira ou painel metálico. Rosto genérico, sem adereços, emblemas ou decoração. Metal só no equipamento do idle, ausente nos corpos sem equipamento.
- Paleta: rampas da Haste em _palettes.md; três tons e contorno colorido. Nenhuma luz de lâmina pintada nas fontes de rig.
- Punho: haste longa escura com faixas lisas espaçadas e emissor metálico na ponta; lâmina violeta. No idle, mãos e ângulo seguem guard_full_x6.png; sem nova coreografia.
- Produção: idle de identidade, 12 corpos sem braços ou equipamentos com tronco completo e ombros fechados, quatro peças guiadas pela espessura de arms_x6.png. Prompts, seleção e contagem em art/source/lance/prompts.md. Aprovação humana pendente.

## Entregáveis da task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Resultado das fontes —08/11/2026

45 geradas,17 selecionadas,28 descartadas. Idle,12 corpos e4 peças completos; frames lance: saída0,zero erros,IoU 0.864–0.998. Seleção/descartes por item em art/source/lance/prompts.md. Os 12 primeiros corpos foram descartados por botas claras, mesmo quando a pose passou; o conjunto final usa botas escuras. A tentativa09 de guard usou o manequim como única referência geométrica e a paleta no texto; identidade comparada visualmente ao idle. Cabo em haste e alcance dos golpes preservados, sem alteração de dados. Revisão e HTML locais em art/source/lance/pilot_b/, fora do commit. Integração e aprovação humana pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/lance.png`; tentativa `art/source/portraits/lance_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Cabelo curto escuro e gola violeta preservados; rim violeta #a46bff. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
