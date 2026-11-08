# Brief: Garça / Heron

Herda [_style-base.md](_style-base.md). Referência: `art/reference/heron/`. Task 38 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Aurora |
| Lâminas | `#5fffc0`, `#a6e8ff`, `#ff8a6b` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

túnica curta azul-acinzentada (`#2f4a52`), corpo `#16232a`; **cachecol longo** que voa atrás; sem capuz; cabelo preso em coque; botas altas. Leve, inclinada, sempre pronta para pular. Guarda com a mão à frente do peito e a lâmina apontando para trás na altura dos ombros (ajuste do autor: braço natural, rosto e cabelo livres; vale também para o estilo Voo da História). Cabo com anel.

## A definir na task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Direção das fontes — caminho B

Túnica curta azul-acinzentada, botas altas escuras e cabelo em coque, sem capuz. Cachecol longo mantém o contorno do próprio manequim; dobras amplas ficam dentro dele. Corpo estreito e inclinado, sem copiar volumes de outro lutador. Cabo com anel simples; mão diante do peito, lâmina verde-menta voltada para trás na altura dos ombros, rosto e cabelo livres. Corpos sem braços ou armas e quatro peças finas próprias. Sem luz de borda. Variantes de cabelo/rosto e encaixe no rig dependem da integração.

## Resultado das fontes —08/11/2026

19 geradas,17 selecionadas,2 descartadas. Idle,12 corpos e4 peças completos; frames heron: saída0,zero erros,IoU 0.851–0.975. Seleção/descartes por item em art/source/heron/prompts.md. A guarda manteve mão diante do peito e lâmina para trás na altura do ombro, com rosto/coque livres. walk_2 ficou em0,851, perto do mínimo. Revisar continuidade das pontas do cachecol e do coque em movimento; não foi validada animação do acessório nem variantes de rosto/cabelo. Revisão e HTML locais em art/source/heron/pilot_b/, fora do commit. Integração e aprovação humana pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/heron.png`; tentativa `art/source/portraits/heron_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Coque e cachecol azul-acinzentado preservados, rosto livre; rim verde-água #5fffc0. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
