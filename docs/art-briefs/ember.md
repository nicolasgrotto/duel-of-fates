# Brief: Brasa / Ember

Herda [_style-base.md](_style-base.md). Referência: `art/reference/ember/`. Task 36 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Eclipse |
| Lâminas | `#ff7a2a`, `#ffcf3f`, `#ff3f5a` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

túnica curta vermelho-queimado (`#5a2c1e`), corpo `#24140f`; capuz levantado, sem capa; faixa na cintura com pontas, ataduras claras nos antebraços. Baixa, à espreita. **Empunhadura invertida**: lâmina longa para trás e para baixo. **Lâmina curta na outra mão**, alta, à frente do peito, nas mesmas cores. Cabos com empunhadura.

## Direção definida para o caminho B — 08/11/2026

- Silhueta: baixa, à espreita, capuz levantado e túnica curta sem capa, faixa na cintura com pontas. Corpo e braços mantêm a espessura do próprio manequim.
- Roupa: tecido vermelho-queimado com dobras grandes, roupa marrom muito escura, faixa lisa e ataduras claras nos antebraços. Rosto genérico sob o capuz; nenhum ornamento ou símbolo.
- Paleta: rampas da Brasa em _palettes.md, três tons e contorno colorido; sem luz de lâmina pintada em corpo ou peças.
- Punhos: dois cabos escuros com grip simples e emissor metálico curto. Lâmina longa laranja invertida para trás e para baixo, curta alta à frente do peito na outra mão, conforme guard_full_x6.png. Nenhuma alteração de golpe ou mão que corta.
- Produção: idle de identidade, 12 corpos sem braços ou equipamentos com tronco completo e ombros fechados, quatro peças guiadas por arms_x6.png. Prompts, seleção e contagem em art/source/ember/prompts.md. Aprovação humana pendente.

## Entregáveis da task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Resultado das fontes —08/11/2026

22 geradas,17 selecionadas,5 descartadas. Idle,12 corpos e4 peças completos; frames ember: saída0,zero erros,IoU 0.872–0.998. Seleção/descartes por item em art/source/ember/prompts.md. A identidade manteve a lâmina longa invertida e a curta à frente, sem mudar golpes. As três primeiras walk_2 falharam na detecção da grade; a quarta passou. Corpos sem capa ou equipamentos. Revisão e HTML locais em art/source/ember/pilot_b/, fora do commit. Integração e aprovação humana pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/ember.png`; tentativa `art/source/portraits/ember_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Capuz curto vermelho-queimado, sem capa, preservado; rim laranja #ff7a2a. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
