# Brief: Corsária / Corsair

Herda [_style-base.md](_style-base.md). Referência: `art/reference/corsair/`. Task 40 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Eclipse |
| Lâminas | `#3f6bff`, `#3fe0e0`, `#ffb08a` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

casaco curto de abas, colete justo e faixa cruzada no peito, cabelo preso; cinto com coldre. Corpo `#2c3440`, casaco `#6a4a2e` (couro), acabamento `#c9a46a`. **Blaster** compacto na mão livre, cano curto e grosso com aleta, desenhado pelo jogo na cor de metal do traje.

## A definir na task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Direção das fontes — caminho B

Casaco curto de couro castanho com abas, colete azul-escuro justo, faixa diagonal simples e cabelo preso. Cinto e coldre mantidos dentro do próprio contorno. Cabo simples metálico de lâmina cobalto; mão auxiliar baixa diante do quadril conforme referência, arma compacta desenhada pelo jogo. Corpos sem braços/armas, quatro peças próprias; sem luz de borda.

## Resultado das fontes —08/11/2026

18 geradas,17 selecionadas,1 descartadas. Idle,12 corpos e4 peças completos; frames corsair: saída0,zero erros,IoU 0.941–0.996. Seleção/descartes por item em art/source/corsair/prompts.md. walk_102 usa o manequim como única referência geométrica e mantém casaco marrom, colete azul, cabelo preso e coldre vazio; identidade comparada ao idle. Arma de fogo só no idle, sem embuti-la nos corpos ou braços; montagem e apontamento ficam na integração. Revisão e HTML locais em art/source/corsair/pilot_b/, fora do commit. Integração e aprovação humana pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/corsair.png`; tentativa `art/source/portraits/corsair_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Cabelo preso baixo, lapelas de couro, colete azul e faixa cruzada preservados; rim azul #3f6bff. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
