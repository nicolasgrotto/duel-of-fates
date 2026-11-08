# Brief: Sombra / Shadow

Herda [_style-base.md](_style-base.md). Referência: `art/reference/shadow/`. Task 34 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Eclipse |
| Lâminas | `#ff3f9e`, `#c23cff`, `#ff2a3a` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

capa longa até o chão, quase preta (`#1f2029`), corpo `#121319`; capuz levantado e pontudo; barra da capa rasgada em pontas desiguais; botas altas quase pretas. Postura inclinada para a frente, predatória. Guarda baixa: lâmina para baixo e para a frente. Cabo com pomo curvado. Olhos do Eclipse brilhando dentro do capuz.

## Risco de propriedade intelectual (D8)

Só formas genéricas; conferência manual reforçada. Nunca citar franquia, obra ou personagem no prompt.

## Direção definida para o caminho B — 08/11/2026

- Silhueta: esguia, ombros estreitos, tronco adiantado, capuz alto pontudo e capa longa com barra irregular. Proporções e espessura seguem os manequins de shadow, sem copiar o corpo do piloto.
- Roupa: tecido pesado quase preto em camadas grandes, costuras discretas nas bordas, dobras de tensão no quadril, botas altas de couro fosco; nenhuma decoração. Rosto lateral genérico parcialmente exposto sob o capuz, olho âmbar, sem máscara ou insígnia.
- Paleta: rampas de Sombra em _palettes.md, 16 cores; sem luz colorida pintada no corpo. Lâmina do idle em ciano temporário para separação do magenta; a cor final é do jogo.
- Cabo: grip curto escuro com pomo discretamente curvado e emissor metálico simples, sem guarda cruzada ou ornamento.
- Produção: idle de identidade, depois os 12 corpos sem braços das poses exportadas e quatro peças de braço nas medidas próprias de arms_x6.png. Nos corpos, cabeça, tronco, capa e pernas inteiros; ombros fechados; sem mão, arma ou sombra no chão.
- Prompts e contagens serão registrados em art/source/shadow/prompts.md. Seleção pelo agente não representa aprovação humana.

Conferência técnica: 21 geradas, 17 selecionadas (idle, 12 corpos e 4 peças), 4 descartadas; frames shadow com zero erros, IoU 0,951–0,997. Prompts e motivos em art/source/shadow/prompts.md; revisão local em pilot_b/_revisao.md. Integração e aprovação do autor pendentes.

## Entregáveis da task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/shadow.png`; tentativa `art/source/portraits/shadow_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Capuz pontudo, rosto angular genérico e tecido quase preto preservados; rim rosa #ff3f9e distinto do fundo magenta. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
