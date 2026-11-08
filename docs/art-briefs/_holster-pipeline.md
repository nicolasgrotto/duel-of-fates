# Coldre — histórico da dependência e resolução

09/11/2026. A referência própria de braços já foi disponibilizada e inspecionada. As fontes estão sendo concluídas sem alterar proporções ou usar outro manequim.

`python tools/art/pipeline/run.py frames holster` termina com saída1: FileNotFoundError para assets/characters/holster/art.tres em variant.write_variant. Não grava report.json final. A ausência desse recurso impede declarar zero erros ou medir o conjunto pelo comando autorizado. Os PNGs gerados continuam intactos.

frames.build monta base_art diretamente pelo id, consulta esse recurso para pivôs/medidas dos braços e o passa para variant.write_variant. A referência exportada não supre o recurso ausente. Não copiar recursos ou braços de outro lutador sem conferir a origem do rig.

Correção mínima na integração: disponibilizar assets/characters/holster/art.tres com as texturas e pivôs da base efetivamente usada para exportar Coldre, e manter suas medidas de braço; depois repetir exatamente frames holster. Alternativa que exige autorização separada: ajustar apenas a resolução dessa base no pipeline conforme o recurso real do personagem, com teste de regressão. Nenhuma dessas alterações foi aplicada: o prompt do autor exclui assets/characters e código do pipeline, salvo a correção já autorizada do Espelho.

Conferência adicional: data/characters/holster/holster.tres aponta explicitamente para res://assets/characters/guardian/art.tres como 10_art. Resolver essa base para holster preservaria o rig já definido nos dados, mantendo os corpos dos manequins próprios e sua paleta terrosa. O pipeline atual ignora esse vínculo e constrói o caminho pelo id.

## Resolução (Claude Code, 09/11/2026)

Aplicada a alternativa da causa raiz, com autorização do autor: `variant.base_art_path(root, id)` lê a arte declarada em `data/characters/<id>/<id>.tres` e segue o vínculo `base_art` até a arte original. `frames.build`, `run.py` (peças e `poses`) usam esse resolvedor. Coldre resolve para `assets/characters/guardian/art.tres`, o rig que os dados já usam; os demais lutadores resolvem para o mesmo arquivo de antes (o Guardião, cujos dados apontam para `guardian_drawn`, volta à arte original pelo `base_art`). Nenhum recurso foi copiado para `assets/characters/holster/`. Testes em `tools/art/pipeline/tests/test_base_art.py`; suíte do pipeline com 34 testes, zero falhas. Próximo passo do Codex: repetir exatamente `python tools/art/pipeline/run.py frames holster`. A protagonista usa o mesmo caminho quando chegar a vez dela.

Decisão do autor —09/11/2026: Claude disponibilizará a base de Coldre para o pipeline. Não aplicar correção alternativa no código. Ao encontrar o recurso, repetir frames holster e conferir zero erros e os 12 IoU antes de liberar o conjunto.

## Verificação final do Codex —09/11/2026

A correção94d05be de Claude resolveu o acesso à base. Repetido frames holster: saída0,zero erros,12 corpos e4 braços no relatório. Quatro corpos regenerados após IoU baixo: attack_3,hit,walk_1,walk_4. Seleção final:21 geradas,17 selecionadas,4 descartadas; IoU0,850–1,000. walk_2 está no limite e merece revisão em movimento. O histórico de falta de base acima não é mais um bloqueio. Não foi aplicada outra alteração de código por este agente. Revisão e folha de contato em art/source/holster/pilot_b/; integração e aprovação humana pendentes.
