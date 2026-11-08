# Brief: Sombra Desperta / Awakened Shadow

Herda [_style-base.md](_style-base.md). Referência: `art/reference/awakened_shadow/`. Task 44 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Eclipse |
| Lâminas | `#ff3f9e` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

silhueta da Sombra com ombreiras, ombros mais largos, capa ainda mais escura, barra rasgada, placas no peito e lâmina mais grossa. Guarda alta atrás da cabeça (a outra guarda do Agressor), para a silhueta se separar da Sombra. Continua magenta.

## A definir na task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Direção das fontes — caminho B

Mesma identidade genérica da Sombra, com máscara oval lisa e capuz, capa muito escura de barra rasgada, ombros mais largos, ombreiras e placas simples no peito. O manequim próprio manda nos volumes e postura alta atrás da cabeça. Cabo metálico simples, lâmina mais grossa; ciano temporário na fonte para evitar o chroma magenta, troca de cor pelo jogo. Corpos sem braços/armas e quatro peças próprias, sem luz de borda.

## Resultado das fontes —09/11/2026

23 geradas,17 selecionadas,6 descartadas. Idle,12 corpos e4 peças completos; frames awakened_shadow: saída0,zero erros,IoU 0.855–0.996. attack_102/guard02/walk_302/walk_402/walk_203 usaram só os próprios manequins como referência geométrica, com identidade e paleta no prompt; comparação visual com idle. walk_1 está em0,855, próximo do mínimo, e exige conferir a capa em movimento. Lâmina ciano temporária alta atrás da cabeça no idle, com margem esquerda estreita, sem corte reconhecido; cor final e espessura ficam na integração. Contagem e motivos por item em art/source/awakened_shadow/prompts.md. Revisão/HTML locais em pilot_b/, fora do commit. Aprovação humana e integração pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/awakened_shadow.png`; tentativa `art/source/portraits/awakened_shadow_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Capuz angular, máscara cinza genérica e placas largas preservados; rim rosa #ff3f9e distinto do fundo. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
