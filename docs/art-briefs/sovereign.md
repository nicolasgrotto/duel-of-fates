# Brief: Soberano / Sovereign

Herda [_style-base.md](_style-base.md). Referência: `art/reference/sovereign/`. Task 42 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Eclipse |
| Lâminas | `#ff3040` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

manto preto até o chão (`#211c27`, um tom acima do preto puro para a silhueta ler), corpo `#131016`; capuz fundo com o rosto na sombra, só os olhos do Eclipse visíveis; sem ombreiras; tronco curvado para a frente, ombros estreitos; gola alta e mangas largas. Lâmina carmesim apontada para o rival, braço adiantado com cotovelo flexível e mão livre recuada (família Esgrimista).

## Risco de propriedade intelectual (D8)

Por código, ou só formas genéricas e sem prompt de rosto. Nunca citar franquia, obra ou personagem no prompt.

## A definir na task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Direção das fontes — caminho B

Manto quase preto até o chão, capuz fundo, gola alta e ombros estreitos adiantados, sem armadura. Rosto completamente na sombra, apenas olhos âmbar; formas genéricas, sem descrição de feições. Cabo metálico simples de pomo curto; lâmina carmesim adiantada e mão livre recuada conforme referência. Corpos sem braços/armas e quatro peças próprias, sem luz de borda. Traje alternativo fica na integração.

## Resultado das fontes —08–09/11/2026

20 geradas,17 selecionadas,3 descartadas. Idle,12 corpos e4 peças completos; frames sovereign: saída0,zero erros,IoU 0.897–1. Seleção/descartes por item em art/source/sovereign/prompts.md. Idle02 selecionado e copiado byte a byte para idle_01; primeiro idle preservado como idle_01_discard por barra parecida com glifos. Todos os mantos selecionados têm barra lisa sem os desenhos do manequim. guard02/dodge_202 usam manequim como referência única, mantendo capuz sem rosto e olho âmbar; comparar transição das dobras na integração. Revisão e HTML locais em art/source/sovereign/pilot_b/, fora do commit. Integração e aprovação humana pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/sovereign.png`; tentativa `art/source/portraits/sovereign_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Capuz profundo com rosto totalmente oculto e apenas olhos âmbar; tecido liso sem adornos. Rim carmesim #ff3040. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
