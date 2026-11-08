# Brief: Predestinado / Foretold

Herda [_style-base.md](_style-base.md). Referência: `art/reference/foretold/`. Task 42 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Aurora ou Eclipse |
| Lâminas | `#6fb2ff`, #ff2b45 (variante Eclipse) |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

Túnica clara cor de areia (`#c9c3b5`), corpo `#2a2f3a`, acabamento azul (`#6fb2ff`); sem capuz; cinto com fivela e botas escuras. Variante Eclipse com peças próprias (`foretold_eclipse`).

> **Decisão do autor (D8).** Os trajes Caído, Duelo, Legado e Ocaso são feitos **por código**, sem imagem gerada, e essas descrições nunca vão para um prompt.

## A definir na task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Direção das fontes — caminho B

Apenas visual base: túnica curta clara cor de areia, acabamento azul em gola e cinto, botas escuras, sem capuz. Cabeça genérica e cabelo castanho curto conforme referência. Cabo cilíndrico simples e lâmina azul-aurora em guarda compacta. Corpos sem braços/armas e quatro peças próprias, sem luz de borda. As roupas excluídas da geração continuam por código. A variante Eclipse precisa ser conferida na integração; não há manequins próprios dela nesta pasta.

## Resultado das fontes —09/11/2026

20 geradas,17 selecionadas,3 descartadas. Idle,12 corpos e4 peças completos; frames foretold: saída0,zero erros,IoU 0.912–0.993. Somente traje base. attack_302 e walk_202 usaram os próprios manequins como referência única e materiais no prompt, comparados ao idle areia/azul. Não foram gerados os trajes excluídos pelo autor; variante Eclipse fica para conferência na integração. Contagem e motivos por item em art/source/foretold/prompts.md. Revisão/HTML locais em pilot_b/, fora do commit. Aprovação humana e integração pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/foretold.png`; tentativa `art/source/portraits/foretold_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Somente túnica base areia/azul e cabelo castanho curto; rim azul #6fb2ff. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.


## Retrato — task46,09/11/2026 — variante Eclipse

Fonte: `art/source/portraits/foretold_eclipse.png`; tentativa `art/source/portraits/foretold_eclipse_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Mesmo rosto e túnica areia do retrato base, acabamento vinho #8a2a36, olhos âmbar com centro vermelho e rim #ff2b45, conforme dados da variante. Sem traje adicional e sem símbolos identificados. Não existe pasta própria art/reference/foretold_eclipse; usadas referências próprias da base e cores dos dados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
