# Brief: Forja / Forge

Herda [_style-base.md](_style-base.md). Referência: `art/reference/forge/`. Task 38 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Eclipse |
| Lâminas | `#ff4038`, `#ff9a3f`, `#b0ff3f` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

túnica de couro (`#4a3a30`), corpo `#211a15`, ombros largos; sem capuz, cabeça grande, barba curta; avental de couro escuro, braçadeiras grossas, cinto com fivela. Firme, pesada. **Lâmina muito larga**, alta sobre o ombro na guarda. Cabo com guarda atravessada na base da lâmina.

## A definir na task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Direção das fontes — caminho B

Ombros largos, cabeça grande e barba curta, sem capuz. Túnica de couro terroso, avental escuro em camadas e botas pesadas; costuras e dobras amplas sem ornamentos. Braçadeiras grossas; cabo com guarda transversal simples e lâmina vermelha muito larga alta sobre o ombro. O próprio manequim determina volumes e posição; detalhes ficam dentro do contorno. Corpos sem braços ou equipamento, quatro peças isoladas da espessura própria. Sem luz de borda. Variantes, retrato e integração ficam pendentes.

## Resultado das fontes —08/11/2026

33 geradas,17 selecionadas,16 descartadas. Idle,12 corpos e4 peças completos; frames forge: saída0,zero erros,IoU 0.882–0.996. Seleção/descartes por item em art/source/forge/prompts.md. As tentativas04 de defense/walk_1/walk_2/walk_4 usaram só os manequins como referência geométrica, com identidade e paleta no prompt; comparação visual com idle manteve túnica, avental, barba e botas. As dobras ficaram mais simples nessas quatro fontes para manter a grade. Braços próprios mais grossos que os de Garça/Ceifador; sem trocar proporções. Revisão e HTML locais em art/source/forge/pilot_b/, fora do commit. Integração e aprovação humana pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/forge.png`; tentativa `art/source/portraits/forge_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Barba curta, ombros largos, couro e avental escuro preservados; rim vermelho #ff4038. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
