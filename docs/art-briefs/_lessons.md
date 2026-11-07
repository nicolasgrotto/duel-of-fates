# Lições do fluxo de arte

Piloto da task 26 iniciado em 07/11/2026. Aprovação do agente e do autor são registradas separadamente.

## Custo medido

| Lutador | Pose ou etapa | Imagens geradas | Aprovadas pelo agente | Aprovadas pelo autor | Descartadas | Tempo | Limite do plano atingido? |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Guardião | idle | 1 | 1 | 1 | 0 | geração ~32 s; pipeline ~4 s; revisão não cronometrada | Não sinalizado |
| Guardião | attack | 9 | 1 | 1 | 8 | geração acumulada ~343 s; nove execuções do pipeline ~4 s cada; revisão não cronometrada | Não sinalizado |
| Guardião | hit | 1 | 1 | 1 | 0 | geração ~85 s; pipeline ~4 s; revisão não cronometrada | Não sinalizado |

Task 26 concluída em 07/11/2026: o autor aprovou, em sequência, `idle_01.png`, `attack_09.png` e `hit_01.png`. Total: onze imagens geradas, três aprovadas pelo agente e pelo autor e oito descartadas. Nenhum limite do plano sinalizado; a cota restante não é exposta pela ferramenta. Continuidade: task 27, por outro processo, para extração, paleta e comparação das peças.

## Consistência entre imagens

O ataque usou a referência do jogo e o idle aprovado em todos os pedidos. Rosto, cabelo, roupa e equipamento permaneceram reconhecíveis. A geração variou enquadramento e tamanho dos blocos, mesmo pedindo uma grade uniforme; adequação final ao rig ainda não validada.

## Ajustes no prompt-base

## Pipeline

Reconferência final conjunta das três selecionadas, com o comando padrão: **zero `magenta_residue` em cada imagem**, com os mesmos resultados dos registros individuais abaixo. O relatório local `art/processed/guardian/report.txt` agora contém as três. O retorno global continua 1 pelos demais erros, sem falha de chroma. Nenhuma tolerância alterada.

`hit_01.png`: **zero `magenta_residue`** na primeira geração, com o comando e tolerâncias padrão. Saída 1 por 210 `off_palette`, 43 `rim_light` na lâmina e um `color_count`; três detalhes para revisão manual. Bloco 9, grade 134×146, original 1202×1309 intacto. Sem limpeza manual nem alteração do pipeline.

Ataque: tentativas 01 a 08 descartadas por `magenta_residue` (respectivamente 1, 3, 1, 1, 1, 1, 1 e 1). Nenhum original foi retocado. Reforçar o fundo e simplificar as bordas no prompt não garantiu chroma limpo em cada pedido. Tentativa 09: **zero `magenta_residue`**, saída 1 por 366 `off_palette`, 92 `rim_light` na lâmina e um `color_count`; quatro detalhes para revisão manual. Grade detectada 162×176, bloco 7,45; original 1202×1309 preservado. Nenhuma tolerância do pipeline foi modificada. Resumos completos e prompts por tentativa em `art/source/guardian/prompts.md`.

`idle_01.png`: zero `magenta_residue` com o comando e tolerâncias padrão. Saída 1 por 341 `off_palette`, 96 `rim_light` na região da própria lâmina e um `color_count`; cinco detalhes isolados para revisão. Não houve ajuste de ferramenta ou tolerância. A imagem bruta foi preservada em 1202×1308; o pipeline detectou bloco 8 e grade 150×164. Adequação das peças ao rig e altura lógica exata ficam sem validação nesta etapa. Paleta e separação da lâmina exigem revisão na task 27.

## Estimativa revista para o elenco

## Recomendação para a decisão D1
