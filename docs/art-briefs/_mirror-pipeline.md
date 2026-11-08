# Espelho — impedimento na extração de corpos

08/11/2026. Fontes intactas, sem alteração de pipeline ou tolerâncias.

## Evidência

frames mirror retorna saída 0 e Erros: 0, mas os 12 corpos têm IoU 0,300–0,723. A inspeção de art/processed/mirror/drawn/body_guard_color.png mostra grandes áreas transparentes dentro do manto. Não são apenas diferenças de pose ou grade.

tools/art/pipeline/frames.py chama reduce_raw em body_frame; reduce_raw chama extract.body_only. Em tools/art/pipeline/extract.py, body_only remove cores com distância RGB menor que 90 da lâmina e também branco com todos os canais >=225. A lâmina padrão é #e8eeff; o cinza-base #b9bcc7 do manto tem distância aproximadamente 89 dela, e a luz #f9f9fa também satisfaz os filtros. São cores aprovadas do próprio traje, removidas antes da quantização por região.

## Correção proposta para revisão

Nos corpos inteiros sem braços do caminho B, preservar todos os pixels após chroma e redução da grade, sem aplicar o filtro que remove lâmina. Esses corpos são gerados sem lâmina, cabo ou mãos; a inspeção deve continuar verificando isso. Manter o comportamento de remoção de lâmina em fluxos que recebem figura armada. Não mudar paleta, limites RGB ou tolerâncias globais. Acrescentar teste com manto claro e reconferir os corpos existentes. Esta proposta ainda não foi implementada: o pedido atual proíbe editar tools/art/.

Escurecer o traje para passar no filtro mudaria a direção aprovada e não corrige a extração. Regerar as mesmas cores também não resolve a remoção determinística. Nenhuma fonte foi retocada ou recolorida.

## Implementação autorizada pelo autor

O autor autorizou explicitamente esta correção restrita e seus testes na conversa em 08/11/2026. frames.reduce_raw ganhou strip_blade=True por padrão; somente body_frame passa False. Assim, o fluxo de corpo armless preserva os pixels depois do chroma/redução, e os demais chamadores continuam filtrando lâmina como antes. Nenhuma tolerância ou paleta mudou.

Teste de regressão reproduziu IoU 0,481 no corpo claro antes da correção. Depois, preserva a silhueta completa e os tons claros; o mesmo teste verifica que reduce_raw no modo padrão ainda remove esses tons. A suíte inteira passou: 31 testes, zero falhas. O fixture antigo de frames não tinha boot_front/boot_back exigidos pela medição dos pés; essas âncoras foram incluídas somente no fixture. Um ResourceWarning preexistente em test_pipeline.py informa uma imagem não fechada; não impede a suíte.

Nova execução frames mirror: saída 0, zero erros; não há mais vazios no manto. IoU 0,730–0,921. Quatro corpos passaram o mínimo do piloto (guard, walk_3, walk_4 e dodge_1); oito ainda precisam de nova geração por proporção/grade. Esses números substituem a avaliação anterior à correção; nenhuma fonte foi alterada.

## Estado das fontes

20 imagens geradas: um idle, 12 corpos, sete peças. Idle e quatro peças selecionados como fontes visuais; três peças descartadas e preservadas (braço com mão anexada, antebraço com traços pequenos suspeitos, mão aberta com manga anexada). Os 12 corpos ficam pendentes de nova extração e revisão, sem aceite para integração. Prompts completos em art/source/mirror/prompts.md. Nenhum limite do plano sinalizado.

## Seleção final após novas gerações

41 imagens geradas, 17 selecionadas e 24 descartadas preservadas. Os 12 corpos e quatro peças passaram: frames mirror, saída 0, zero erros; IoU 0,851–0,921. O estado de 20 fontes acima é histórico. Contagem por item e motivos em art/source/mirror/prompts.md. Aprovação humana e integração pendentes.
