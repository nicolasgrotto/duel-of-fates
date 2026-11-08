# Brief: Eco / Echo

Herda [_style-base.md](_style-base.md). Referência: `art/reference/echo/`. Task 40 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Eclipse |
| Lâminas | `#ffa6e0`, `#c9a6ff`, `#d6dbe6` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

túnica escura curta (`#23202b`), corpo `#121017`; capuz e máscara lisa; manga rasgada só no braço da frente; cinto escuro. Baixa e torta, imprevisível. Lâmina baixa à frente. Cabo com empunhadura.

## Risco de propriedade intelectual (D8)

Máscara própria, só formas genéricas. Nunca citar franquia, obra ou personagem no prompt.

## A definir na task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Direção das fontes — caminho B

Silhueta baixa e torta, túnica curta escura e capuz, máscara oval lisa genérica sem feições, uma fenda simples. Manga da frente com barra irregular, sem marcas decorativas; cinto e botas escuros. Cabo de empunhadura simples, lâmina rosa-pálido baixa à frente. Corpos sem braços/armas, contorno próprio e quatro peças próprias; sem luz de borda.

## Resultado das fontes —08/11/2026

21 geradas,17 selecionadas,4 descartadas. Idle,12 corpos e4 peças completos; frames echo: saída0,zero erros,IoU 0.956–0.996. Seleção/descartes por item em art/source/echo/prompts.md. guard03 e walk_203 usam só os manequins e materiais descritos; máscara cinza com fenda escura comparada ao idle. As peças de braço são compartilhadas; rasgo exclusivo da manga dianteira e continuidade entre braços frente/trás exigem conferência na integração. Revisão e HTML locais em art/source/echo/pilot_b/, fora do commit. Integração e aprovação humana pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/echo.png`; tentativa `art/source/portraits/echo_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Máscara cinza opaca com fenda vazia, capuz baixo irregular e manga frontal rasgada preservados; rim rosa-claro #ffa6e0. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
