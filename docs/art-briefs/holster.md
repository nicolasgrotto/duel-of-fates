# Brief: Coldre / Holster

Herda [_style-base.md](_style-base.md). Referência: `art/reference/holster/`. Task 44 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Aurora |
| Lâminas | as do Guardião |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

**Errante** (capa longa azul-ardósia `#3e4a5e`, corpo `#1d222b`, acabamento `#7f90aa`, lenço, sem capuz nem máscara), **Vigia** (capa curta `#454d58`, capuz e máscara) ou **Peregrino** (capa longa terrosa `#51483c`, ombreiras, sem capuz ou máscara); mais Placas claras e Túnica em camadas; e, a pedido do autor, **Batedor** (túnica verde-oliva `#3c4630`, lenço, sem capa); **Nobre** (capa vinho `#4a1c24`, gola alta, acabamento dourado `#c8a45a`); **Cinzas** (capa cinza `#4a4a4e`, capuz sem máscara); **Duelista** (preto `#1c1a1e` com acabamento vermelho `#a83a3a`, gola e ombreiras, sem capa); **Andarilho do deserto** (areia `#8a7450`, capuz e lenço, sem capa); **Sentinela azul** (capa azul-aço `#2c3a52`, placas no peito).

## A definir na task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Direção das fontes — caminho B

Fonte-base conforme manequim próprio e paleta atual: túnica e capa terrosas em camadas, botas escuras, cabelo castanho curto e rosto genérico. Cinto com coldre simples no quadril; arma original desenhada pelo jogo, sem gravar pistola ou rifle no corpo. Guarda compacta de lâmina ciano, mão auxiliar na posição da referência. Corpos sem braços/armas e quatro peças próprias, sem luz de borda. Roupas, rostos e cabelos configuráveis da História ficam na integração, sem prometer cobertura por uma única identidade.

## Conferência do manequim próprio —08/11/2026

Os 12 pares body/full estão presentes e mostram túnica curta terrosa, sem capa externa; a fonte-base seguirá essa silhueta, sem alongar tecido. As capas configuráveis ficam para integração. Falta poses/arms_x6.png nesta pasta. A referência própria dos quatro braços foi solicitada ao autor; não substituir pela de outro lutador. Idle e corpos podem avançar com os manequins disponíveis, mas o conjunto não será declarado completo sem as quatro peças próprias.

## Referência dos braços disponível —09/11/2026

O autor informou que Claude criou Coldre; poses/arms_x6.png e arms.png foram encontrados e inspecionados. A dependência anterior está resolvida e as quatro peças seguem essas medidas próprias.

## Fontes candidatas —09/11/2026

17 geradas,17 candidatas selecionadas visualmente,0 descartadas; idle,12 corpos e4 peças completos. Referência dos braços disponível. frames holster saiu1 por falta de assets/characters/holster/art.tres; zero erros/IoU/medidas finais ainda não verificados. O autor decidiu que Claude disponibilizará a base. Ver _holster-pipeline.md e art/source/holster/prompts.md. Revisão/HTML locais fora do commit. Não liberado para integração até passar pelo pipeline e pela aprovação humana.

## Resultado das fontes —09/11/2026

21 geradas,17 selecionadas,4 descartadas. Idle,12 corpos e4 peças completos; frames holster: saída0,zero erros,IoU 0.85–1. Esta seleção final substitui o ponto de parada de17 candidatas. A dependência foi resolvida por Claude no commit94d05be: base de rig lida dos próprios dados de Coldre, sem copiar recursos para uma pasta nova. frames holster repetido após essa correção, saída0 e16 arquivos no relatório. attack_302/hit02/walk_102/walk_402 usam manequins próprios como única referência geométrica, com materiais no prompt, comparados ao idle. walk_2 ficou exatamente em0,850, no limite adotado: conferir transição e pés em movimento. Túnica curta terrosa sem acrescentar capa ou arma de fogo; variantes da História ficam na integração. Contagem e motivos por item em art/source/holster/prompts.md. Revisão/HTML locais em pilot_b/, fora do commit. Aprovação humana e integração pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/holster.png`; tentativa `art/source/portraits/holster_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Túnica base terrosa em camadas e cabeça descoberta preservadas; rim ciano #7fe4ff. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
