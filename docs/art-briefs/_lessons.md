# Lições do fluxo de arte

Piloto da task 26 iniciado em 07/11/2026. Aprovação do agente e do autor são registradas separadamente.

## Custo medido

| Lutador | Pose ou etapa | Imagens geradas | Aprovadas pelo agente | Aprovadas pelo autor | Descartadas | Tempo | Limite do plano atingido? |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Guardião | idle | 1 | 1 | 0 (aguardando) | 0 | geração ~32 s; pipeline ~4 s; revisão não cronometrada | Não sinalizado |
| Guardião | attack | 0 | 0 | 0 | 0 | não iniciada | Não sinalizado |
| Guardião | hit | 0 | 0 | 0 | 0 | não iniciada | Não sinalizado |

Parada atual: revisão do autor de `idle_01.png`, antes de gerar `attack`. A cota restante do plano não é exposta pela ferramenta.

## Consistência entre imagens

O que mudou sem querer, e o que ajudou a manter.

## Ajustes no prompt-base

## Pipeline

`idle_01.png`: zero `magenta_residue` com o comando e tolerâncias padrão. Saída 1 por 341 `off_palette`, 96 `rim_light` na região da própria lâmina e um `color_count`; cinco detalhes isolados para revisão. Não houve ajuste de ferramenta ou tolerância. A imagem bruta foi preservada em 1202×1308; o pipeline detectou bloco 8 e grade 150×164. Adequação das peças ao rig e altura lógica exata ficam sem validação nesta etapa. Paleta e separação da lâmina exigem revisão na task 27.

## Estimativa revista para o elenco

## Recomendação para a decisão D1
