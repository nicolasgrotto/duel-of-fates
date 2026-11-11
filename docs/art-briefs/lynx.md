# Brief: Lince / Lynx

Herda [_style-base.md](_style-base.md). Referência: `art/reference/lynx/`. Task 40 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Aurora |
| Lâminas | `#e0ff3f`, `#ffe68a`, `#8a7bff` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

sobretudo longo e fechado até o pescoço, mangas justas, botas altas, cabelo curto raspado dos lados. Corpo `#1f2a2a`, sobretudo `#3e4f4a` (verde-ardósia), acabamento `#b7c4b0`. **Emissor no cabo**: um anel com lente na lateral do cabo, que acende na cor do disparo ao atirar.

## A definir na task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Direção das fontes — caminho B

Sobretudo verde-ardósia comprido e fechado com gola alta, mangas justas, botas escuras altas e cabelo curto com laterais raspadas. Costuras e dobras amplas dentro do contorno próprio. Cabo com anel lateral simples para emissor, lâmina lima à frente e mão livre recolhida atrás. Corpos sem braços/armas e quatro peças próprias; sem luz de borda.

## Resultado das fontes —08/11/2026

19 geradas,17 selecionadas,2 descartadas. Idle,12 corpos e4 peças completos; frames lynx: saída0,zero erros,IoU 0.888–0.998. Seleção/descartes por item em art/source/lynx/prompts.md. attack_202 e walk_402 usam o próprio manequim como referência única e materiais descritos; casaco longo verde-ardósia, gola clara e cabelo comparados ao idle. attack_1 vira à esquerda conforme seu manequim próprio. A lente lateral do punho não se resolveu claramente no idle; conferir emissor e arma desenhados pelo jogo na integração. Revisão e HTML locais em art/source/lynx/pilot_b/, fora do commit. Integração e aprovação humana pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/lynx.png`; tentativa `art/source/portraits/lynx_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Cabelo curto e gola alta fechada verde-ardósia preservados; rim lima #e0ff3f. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.

## Revisão de sombreado — task 58, 15/11/2026

14 geradas / 12 selecionadas / 2 descartadas. Pedido do autor: retirar faixas diagonais, preservar roupa, paleta e pose. Fontes _v2 com áreas chapadas e dobras verticais, sem faixas atravessando tecido. Canônicos atuais preservados; sem frames. Revisão docs/art-briefs/_coat-folds-review.md; folha local art/source/lynx/pilot_b/contact_sheet_v2.html. Aprovação humana e integração pendentes.
