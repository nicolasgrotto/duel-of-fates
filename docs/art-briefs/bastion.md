# Brief: Bastião / Bastion

Herda [_style-base.md](_style-base.md). Referência: `art/reference/bastion/`. Task 34 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Aurora |
| Lâminas | `#9dff3f`, `#ffe08a`, `#3fd0ff` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

túnica de armadura verde-oliva (`#3d4636`), corpo `#1f231c`, ombreiras grandes, ombros muito largos; cabeça raspada; duas placas no peito, caneleiras com joelheira, cinto escuro. Postura ereta. Lâmina mais grossa, alta sobre o ombro na guarda (família Colosso). Cabo com empunhadura escura.

## Direção definida para o caminho B — 08/11/2026

- Silhueta: corpo parrudo, ombros muito largos, peito em duas placas, cabeça raspada e base pesada. O próprio manequim define largura, espessura e postura; não copiar o corpo do piloto.
- Roupa: túnica de armadura verde-oliva, placas foscas com bisel discreto, juntas de tecido escuro, cinto simples, caneleiras e joelheiras. Sem ornamento ou insígnia; rosto genérico com a pele da paleta.
- Paleta: rampas de Bastião em _palettes.md, 16 cores; forma em três tons e contorno colorido. Luz de lâmina não é pintada nos corpos ou peças.
- Cabo: grip escuro grosso, anéis metálicos simples e pomo reto; lâmina grossa verde-lima, sem guarda cruzada. Empunhadura alta de duas mãos conforme guard_full_x6.png; não alterar golpes.
- Produção: idle de identidade, 12 corpos inteiros sem braços nas poses exportadas e quatro peças de braço, com espessura própria de arms_x6.png. Tronco completo sob os braços futuros; ombros fechados.
- Prompts e contagens em art/source/bastion/prompts.md; aprovação do agente separada da humana.

## Resultado das fontes — 08/11/2026

36 imagens geradas, 17 selecionadas pelo agente e 19 descartadas. Idle, 12 corpos e quatro peças completos; prompts, contagens por item e motivos em art/source/bastion/prompts.md. frames bastion: saída 0, zero erros e IoU 0,853–0,993. A guarda e caminhadas 2/3 exigem atenção na revisão de proporções. Nenhuma integração ou aprovação humana presumida. Revisão e folha HTML locais em art/source/bastion/pilot_b/.

## Entregáveis da task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/bastion.png`; tentativa `art/source/portraits/bastion_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Cabeça raspada, pele escura e ombreiras largas oliva preservadas; rim verde #9dff3f. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
