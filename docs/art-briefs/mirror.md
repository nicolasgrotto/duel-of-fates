# Brief: Espelho / Mirror

Herda [_style-base.md](_style-base.md). Referência: `art/reference/mirror/`. Task 36 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Aurora |
| Lâminas | `#e8eeff`, `#9fd8ff`, `#ffe2b0` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

manto longo cinza-claro (`#b9bcc7`) — o único personagem claro do elenco —, corpo `#3a3d47`; capuz levantado e máscara lisa com uma fenda; mangas largas e gola alta. Totalmente ereto, imóvel. Lâmina vertical à frente do rosto. Cabo liso.

## Risco de propriedade intelectual (D8)

Máscara própria, só formas genéricas. Nunca citar franquia, obra ou personagem no prompt.

## Direção definida para o caminho B — 08/11/2026

- Silhueta: ereta e imóvel, capuz alto e manto claro até perto dos pés, gola alta e mangas largas. O próprio manequim define corpo, largura e postura em cada quadro.
- Roupa: tecido cinza-claro pesado com grandes dobras, costuras discretas e abertura sobre roupa cinza-escura; luvas claras lisas conforme o idle selecionado. Máscara própria lisa, sem feições, com uma fenda horizontal estreita; nenhuma decoração ou marca. Não acrescentar peças que mudem o contorno do manequim.
- Paleta: rampas do Espelho em _palettes.md. Três tons nos tecidos; contorno colorido. Sem luz de lâmina pintada em corpo ou peças.
- Punho: cilindro metálico liso com emissor curto, sem guarda ou ornamento. Lâmina branco-prata vertical diante do rosto no idle, seguindo guard_full_x6.png; não mudar coreografia.
- Produção: idle de identidade, 12 corpos sem braços com tronco completo e ombros fechados, quatro peças de braço guiadas por arms_x6.png. Espessura própria, sem copiar outro lutador.
- Prompts, seleção, contagens e descartes em art/source/mirror/prompts.md. Aprovação humana pendente.

## Entregáveis da task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Resultado das fontes —08/11/2026

41 geradas,17 selecionadas,24 descartadas. Idle,12 corpos e4 peças completos; frames mirror: saída0,zero erros,IoU 0.851–0.921. Seleção/descartes por item em art/source/mirror/prompts.md. A correção autorizada preservou os tecidos claros. attack_1, guard e dodge_2 ficaram próximos do mínimo: revisar altura e encaixe no jogo. Revisão e HTML locais em art/source/mirror/pilot_b/, fora do commit. Integração e aprovação humana pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/mirror.png`; tentativa `art/source/portraits/mirror_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Manto claro e máscara oval genérica com fenda única preservados; rim branco-frio #e8eeff. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
