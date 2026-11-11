# Brief: Ancião / Elder

Herda [_style-base.md](_style-base.md). Referência: `art/reference/elder/`. Task 42 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Aurora |
| Lâminas | `#3fd07a` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

manto longo cor de pergaminho (`#8a7c5c`), corpo `#3c3a2c`, acabamento `#c9b98a`; sem capuz; barba longa branca; mangas largas; ombros estreitos, levemente curvado. Guarda alta. Lâmina verde-jade. Movimento da família Guardião.

## A definir na task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Direção das fontes — caminho B

Manto longo de pergaminho, túnica interna oliva escura, acabamento areia, sem capuz. Cabeça genérica com barba longa branca e cabelo claro, ombros estreitos levemente curvados; mangas largas. Cabo cilíndrico simples de metal fosco, lâmina jade em guarda alta. Dobras amplas dentro dos manequins próprios. Corpos sem braços/armas, quatro peças próprias, sem luz de borda. Eremita e encaixe das variantes ficam na integração.

## Resultado das fontes —08–09/11/2026

18 geradas,17 selecionadas,1 descartadas. Idle,12 corpos e4 peças completos; frames elder: saída0,zero erros,IoU 0.878–0.991. Seleção/descartes por item em art/source/elder/prompts.md. guard02 usa só o manequim como referência geométrica, com barba branca e materiais descritos, comparados ao idle. Última execução completa de frames saiu0; a execução anterior interrompida foi repetida sem alteração no pipeline. Conferir continuidade da barba longa e da barra do manto nas transições; variante Eremita não verificada. Revisão e HTML locais em art/source/elder/pilot_b/, fora do commit. Integração e aprovação humana pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/elder.png`; tentativa `art/source/portraits/elder_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Cabelo e barba longos brancos, sem capuz, e manto pergaminho preservados; rim jade #3fd07a. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.

## Revisão de sombreado — task 58, 15/11/2026

14 geradas / 12 selecionadas / 2 descartadas. Pedido do autor: retirar faixas diagonais, preservar roupa, paleta e pose. Fontes _v2 com áreas chapadas e dobras verticais, sem faixas atravessando tecido. Canônicos atuais preservados; sem frames. Revisão docs/art-briefs/_coat-folds-review.md; folha local art/source/elder/pilot_b/contact_sheet_v2.html. Aprovação humana e integração pendentes.
