# Lições do fluxo de arte

## Piloto B — 08/11/2026

image_gen integrado, uma imagem por pedido, sem CLI/API key. Referências de identidade e pose anexadas em todos os pedidos. Aceita pelo agente não equivale à aprovação do autor.

| Quadro ou peça | Geradas | Aceitas pelo agente | Descartadas | Selecionada em art/source/guardian/pilot_b/ | IoU |
| --- | --- | --- | --- | --- | --- |
| corpo guard | 3 | 1 | 2 | body_guard03.png → body_guard.png | 0.908 |
| corpo attack_1 | 1 | 1 | 0 | body_attack_101.png → body_attack_1.png | 0.890 |
| corpo attack_2 | 2 | 1 | 1 | body_attack_202.png → body_attack_2.png | 0.950 |
| corpo attack_3 | 1 | 1 | 0 | body_attack_301.png → body_attack_3.png | 0.915 |
| corpo defense | 1 | 1 | 0 | body_defense01.png → body_defense.png | 0.920 |
| corpo hit | 3 | 1 | 2 | body_hit03.png → body_hit.png | 0.986 |
| corpo walk_1 | 2 | 1 | 1 | body_walk_102.png → body_walk_1.png | 0.982 |
| corpo walk_2 | 3 | 1 | 2 | body_walk_203.png → body_walk_2.png | 0.945 |
| corpo walk_3 | 2 | 1 | 1 | body_walk_302.png → body_walk_3.png | 0.954 |
| corpo walk_4 | 1 | 1 | 0 | body_walk_401.png → body_walk_4.png | 0.905 |
| corpo dodge_1 | 1 | 1 | 0 | body_dodge_101.png → body_dodge_1.png | 0.916 |
| corpo dodge_2 | 1 | 1 | 0 | body_dodge_201.png → body_dodge_2.png | 0.976 |
| peça upper_arm | 5 | 1 | 4 | armupper_arm_05.png → arm_upper_arm.png | não calculado para peças |
| peça forearm | 5 | 1 | 4 | armforearm_05.png → arm_forearm.png | não calculado para peças |
| peça hand | 3 | 1 | 2 | armhand_03.png → arm_hand.png | não calculado para peças |
| peça hand_open | 5 | 1 | 4 | armhand_open_05.png → arm_hand_open.png | não calculado para peças |
| **Total** | **39** | **16** | **23** | **12 corpos + 4 peças** | **mínimo 0,890 nos corpos** |

**Limite do plano:** não sinalizado; nenhuma interrupção por cota; saldo não exposto. Duas solicitações recusadas pelo filtro de saída, sem arquivo, registradas separadamente em prompts.md, fora da contagem de imagens. Tempo manual: nenhum retoque; tempo de revisão e tempo total de geração não cronometrados com precisão.

`python tools/art/pipeline/run.py frames guardian`: zero erros, todos os corpos com IoU >= 0,85, sem alteração de ferramenta ou tolerâncias. Originais preservados sem edição; seleção verificada por cópia byte a byte. A primeira conferência completa tinha zero erros mas cinco IoUs abaixo do mínimo: é necessário conferir os números, não só o código de saída. Priorizar o manequim como primeira referência, o contorno e as dimensões nativas resolveu os corpos. O enquadramento da peça isolada ampliava demais a grade; margem magenta ampla e pedidos com menos blocos reduziram as peças. Recortes finais: braço 24×5, antebraço 20×5, punho 5×5, mão aberta 7×6; igualdade exata com as peças antigas e encaixe ao girar não comprovados.

A altura aproximada de 95–100 não substitui o manequim: as referências reais têm corpos de 79–91 células conforme a pose, e o resultado convertido tem 80–92. Não declarar correspondência estética perfeita, paleta exata das fontes nem aprovação jogando a partir de IoU. Originais, processados e guardian_drawn ficam locais. Revisão completa em art/source/guardian/pilot_b/_revisao.md. **Continuidade no ROADMAP:** integração do piloto B pelo Claude Code, conferir juntas/IK, comparação com idle e rig em 720p e 1080p, três trajes e cores de lâmina; aprovação humana antes de retomar tasks 34–45. Nenhum código, cena, dado do jogo ou tools/ editado; ROADMAP preservado pelo limite de três documentos versionados deste pedido.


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

## Task 27 — peças do Guardião por abordagem

Relatório completo e capturas em [`docs/tasks/_piloto-guardiao.md`](../tasks/_piloto-guardiao.md). Só números medidos; o que falta medir está marcado.

| Abordagem | Imagens consumidas (geradas / aprovadas / descartadas) | Peças da imagem | Tempo automático | Tempo manual | Tempo de integração | Limite do plano | Problemas de consistência |
| --- | --- | --- | --- | --- | --- | --- | --- |
| (a) Tudo por IA | idle 1 / 1 / 0; ataque 9 / 1 / 8 e hit 1 / 1 / 0 só como referência | 11 | 4,3 s | a medir pelo autor | 31 min de relógio (22:08 → 22:40), ferramenta, as duas versões, capturas, documentos e suíte de testes juntos | não atingido; nenhuma imagem nova | membros fragmentados; 30% dos pixels preenchidos pelo vizinho; tronco encoberto pelos braços |
| (b) Híbrido | igual a (a) | 5 | 4,4 s | a medir pelo autor | (mesmo período) | não atingido | 42% do tronco completado pela peça pintada, com costura visível de perto; olho mais vivo que o atual |

## Estimativa revista para o elenco

Por lutador, com a ferramenta da task 27 pronta: geração de 2 a 8 minutos de imagem (task 26), extração de 5 s, revisão e integração de cerca de 15 minutos, e o retoque, que ainda falta medir no Guardião. Para 18 personagens, a parte automática e a integração dão cerca de 5 horas, mais o retoque. Pedir também uma pose de montagem, com os braços afastados do tronco, e figura de 90 px.

## Recomendação para a decisão D1

**Híbrido (b)**: rig mantido; cabeça, cabelo, tronco, aba ou capa e cabo da imagem gerada; braços e pernas por código. A decisão é do autor, depois do retoque e de jogar.

## Task 47 — fontes dos ícones, 08/11/2026

image_gen integrado: 23 geradas, 21 selecionadas como fontes, 2 descartadas. Absorção: 2/1/1, descarte por textura e grade irregular; Ira: 2/1/1, descarte por detalhe interno parecido com algarismo. Demais 19 poderes: 1/1/0 cada. Prompts e motivos em art/source/icons/prompts.md. Revisão local em art/source/icons/_revisao.md e contact_sheet.html, fora do commit.

Pedidos de cores chapadas e grade uniforme ainda geram textura tonal. Fontes selecionadas exigem conversão, conferência de chroma e legibilidade a 16×16 por outro processo; nenhuma aprovação humana presumida. Não foi rodada conversão de ícones, fora dos comandos autorizados. Nenhum limite do plano sinalizado; saldo não exposto. Continuidade: task 48 e depois elenco; ROADMAP preservado pelo limite de escrita deste pedido.

## Task 48 — fontes dos fundos, 08/11/2026

Menu: 3/3/0 (céu, nebulosa, estrelas próximas). Arena-piloto Refino: 3/3/0 (fosso, pilares, apoios). Contagens: geradas/selecionadas/descartadas; uma por pedido, sem retoque. Fontes 1672×941. Centro das quatro camadas sobrepostas tem alpha 0; céu e fosso alpha 255. Nebulosa inclui alpha parcial (253 no canto). Textura tonal residual, grade final, paleta, parallax e confronto com o jogo dependem da conversão e integração. Nenhum piso jogável alterado. A pasta de pranchas não está presente; seguiu-se a direção textual aprovada em _design-mockups.md. Nenhum outro pedido de arena foi inventado. Revisões e folhas HTML locais nas pastas menu e arenas/refinery, fora do commit. Aprovação humana pendente; sem limite do plano sinalizado. Continuidade: task 34, Sombra, Bastião e Vespa pelo caminho B.

## Task 34 — Sombra, 08/11/2026

21 geradas, 17 selecionadas e 4 descartadas: idle 1/1/0; guard, attack_2, walk_3, walk_4 2/1/1 cada; demais oito corpos e quatro peças 1/1/0 cada. Primeiras tentativas descartadas por IoU 0,668, 0,686, 0,792 e 0,706. Reforçar as dimensões exatas e aumentar os blocos corrigiu a grade sem retocar originais. frames shadow: zero erros, IoU 0,951–0,997 nos 12 corpos e peças nas dimensões originais. Revisão local em art/source/shadow/pilot_b/_revisao.md; prompts completos em art/source/shadow/prompts.md. Identidade, costura, IK, trajes e desempenho integrados ainda dependem do outro agente e do autor. Nenhum limite do plano sinalizado. Próximos: Bastião e Vespa, sem DONE antes da aprovação humana.

## Task 34 — Bastião, 08/11/2026

36 geradas, 17 selecionadas, 19 descartadas. Contagem por pose e motivo de cada descarte em art/source/bastion/prompts.md. frames bastion: saída 0, zero erros, IoU 0,853–0,993 nos 12 corpos; quatro peças 28×13, 25×12, 8×7, 10×9. Guarda convertida 44×97 contra ocupado 42×92 no manequim; conferir em escala real antes de integrar. Riqueza, emenda e consistência animada não são comprovadas pelo IoU. Revisão e HTML locais em art/source/bastion/pilot_b/, fora do commit; nenhuma edição de original ou integração.

Correção de método: o canvas do export inclui espaço para braços; subtrair 12 de largura/altura não encontra sempre o corpo ocupado. Medir a caixa de pixels do manequim e registrá-la antes do prompt. Referências de acabamento de outra pose podem induzir proporções erradas; manter o manequim prioritário e uma grade única grossa. Nenhuma ferramenta ou tolerância alterada. Sem limite do plano sinalizado. Continuidade: concluir dois quadros de caminhada da Vespa, depois task 36.


## Fontes — Vespa, 08/11/2026

31 geradas, 17 selecionadas, 14 descartadas. Contagem por item e cada motivo em art/source/wasp/prompts.md. frames wasp: saída 0, zero erros, IoU 0.883–0.979. O próprio manequim definiu a espessura; duas lâminas somente no idle, sem alteração de golpe ou coreografia. Peças reduzidas às medidas originais 26×11, 24×10, 8×7, 10×9. A caminhada 4 final mede 40×83 células, igual à caixa ocupada do manequim. Revisão e HTML locais em art/source/wasp/pilot_b/, fora do commit. Sem retoque, integração ou aprovação humana. Sem limite do plano sinalizado.


## Reconferência da task 34 após correção autorizada

O autor autorizou corrigir a remoção de cores de lâmina nos corpos sem braços do caminho B. a892d98 preserva os tons claros nesse fluxo; padrão dos outros fluxos intacto, sem mudar paletas ou tolerâncias. Teste reproduziu a perda do manto claro e a suíte passou com 31 testes. Diagnóstico em _mirror-pipeline.md. Nem todo IoU baixo é desvio de grade: o filtro também apagava tons legítimos da Vespa.

frames shadow, bastion e wasp executados novamente: saída 0 e zero erros nos três. IoUs atuais: Sombra 0,951–0,997; Bastião 0,853–0,993; Vespa 0,942–0,989. Fontes, contagens e seleção inalteradas; tabelas atuais nos prompts e revisões locais. Dados e motivos anteriores permanecem como histórico, medidos antes da correção. Nenhuma imagem nova, retoque ou integração nesta reconferência. Continuidade: terminar Espelho e Haste, depois Brasa e lotes seguintes; protagonista aguarda manequins próprios conforme decisão do autor.

## Fontes — Espelho,08/11/2026

41 geradas,17 selecionadas,24 descartadas. Contagem e motivo por item em art/source/mirror/prompts.md. frames mirror: saída0,zero erros,IoU 0.851–0.921. A correção autorizada preservou os tecidos claros. attack_1, guard e dodge_2 ficaram próximos do mínimo: revisar altura e encaixe no jogo. Revisão e HTML locais em art/source/mirror/pilot_b/, fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Fontes — Brasa,08/11/2026

22 geradas,17 selecionadas,5 descartadas. Contagem e motivo por item em art/source/ember/prompts.md. frames ember: saída0,zero erros,IoU 0.872–0.998. A identidade manteve a lâmina longa invertida e a curta à frente, sem mudar golpes. As três primeiras walk_2 falharam na detecção da grade; a quarta passou. Corpos sem capa ou equipamentos. Revisão e HTML locais em art/source/ember/pilot_b/, fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Fontes — Haste,08/11/2026

45 geradas,17 selecionadas,28 descartadas. Contagem e motivo por item em art/source/lance/prompts.md. frames lance: saída0,zero erros,IoU 0.864–0.998. Os 12 primeiros corpos foram descartados por botas claras, mesmo quando a pose passou; o conjunto final usa botas escuras. A tentativa09 de guard usou o manequim como única referência geométrica e a paleta no texto; identidade comparada visualmente ao idle. Cabo em haste e alcance dos golpes preservados, sem alteração de dados. Revisão e HTML locais em art/source/lance/pilot_b/, fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Inventário individual das primeiras tentativas

ASSETS.md ganhou linhas complementares para os PNGs versionados de Sombra, Bastião e Vespa que apareciam apenas em grupos ou faixas. Inclui cópias de preservação com _discard; essas cópias não são novas gerações e não alteram as contagens registradas. Nenhuma imagem foi criada ou retocada nesta conferência.

## Fontes — Garça,08/11/2026

19 geradas,17 selecionadas,2 descartadas. Contagem e motivo por item em art/source/heron/prompts.md. frames heron: saída0,zero erros,IoU 0.851–0.975. A guarda manteve mão diante do peito e lâmina para trás na altura do ombro, com rosto/coque livres. walk_2 ficou em0,851, perto do mínimo. Revisar continuidade das pontas do cachecol e do coque em movimento; não foi validada animação do acessório nem variantes de rosto/cabelo. Revisão e HTML locais em art/source/heron/pilot_b/, fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Fontes — Forja,08/11/2026

33 geradas,17 selecionadas,16 descartadas. Contagem e motivo por item em art/source/forge/prompts.md. frames forge: saída0,zero erros,IoU 0.882–0.996. As tentativas04 de defense/walk_1/walk_2/walk_4 usaram só os manequins como referência geométrica, com identidade e paleta no prompt; comparação visual com idle manteve túnica, avental, barba e botas. As dobras ficaram mais simples nessas quatro fontes para manter a grade. Braços próprios mais grossos que os de Garça/Ceifador; sem trocar proporções. Revisão e HTML locais em art/source/forge/pilot_b/, fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Fontes — Ceifador,08/11/2026

20 geradas,17 selecionadas,3 descartadas. Contagem e motivo por item em art/source/reaper/prompts.md. frames reaper: saída0,zero erros,IoU 0.889–1. A guarda03 usou só o manequim como referência geométrica e materiais/paleta no prompt; identidade comparada visualmente ao idle. Bastão longo com duas lâminas curtas mantido no idle, sem trocar golpes. Capa temporária de introdução permanece por código, fora destes corpos de combate. Revisão e HTML locais em art/source/reaper/pilot_b/, fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Fontes — Corsária,08/11/2026

18 geradas,17 selecionadas,1 descartadas. Contagem e motivo por item em art/source/corsair/prompts.md. frames corsair: saída0,zero erros,IoU 0.941–0.996. walk_102 usa o manequim como única referência geométrica e mantém casaco marrom, colete azul, cabelo preso e coldre vazio; identidade comparada ao idle. Arma de fogo só no idle, sem embuti-la nos corpos ou braços; montagem e apontamento ficam na integração. Revisão e HTML locais em art/source/corsair/pilot_b/, fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Fontes — Eco,08/11/2026

21 geradas,17 selecionadas,4 descartadas. Contagem e motivo por item em art/source/echo/prompts.md. frames echo: saída0,zero erros,IoU 0.956–0.996. guard03 e walk_203 usam só os manequins e materiais descritos; máscara cinza com fenda escura comparada ao idle. As peças de braço são compartilhadas; rasgo exclusivo da manga dianteira e continuidade entre braços frente/trás exigem conferência na integração. Revisão e HTML locais em art/source/echo/pilot_b/, fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Fontes — Lince,08/11/2026

19 geradas,17 selecionadas,2 descartadas. Contagem e motivo por item em art/source/lynx/prompts.md. frames lynx: saída0,zero erros,IoU 0.888–0.998. attack_202 e walk_402 usam o próprio manequim como referência única e materiais descritos; casaco longo verde-ardósia, gola clara e cabelo comparados ao idle. attack_1 vira à esquerda conforme seu manequim próprio. A lente lateral do punho não se resolveu claramente no idle; conferir emissor e arma desenhados pelo jogo na integração. Revisão e HTML locais em art/source/lynx/pilot_b/, fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Fontes — Soberano,08–09/11/2026

20 geradas,17 selecionadas,3 descartadas. Contagem e motivo por item em art/source/sovereign/prompts.md. frames sovereign: saída0,zero erros,IoU 0.897–1. Idle02 selecionado e copiado byte a byte para idle_01; primeiro idle preservado como idle_01_discard por barra parecida com glifos. Todos os mantos selecionados têm barra lisa sem os desenhos do manequim. guard02/dodge_202 usam manequim como referência única, mantendo capuz sem rosto e olho âmbar; comparar transição das dobras na integração. Revisão e HTML locais em art/source/sovereign/pilot_b/, fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Fontes — Ancião,08–09/11/2026

18 geradas,17 selecionadas,1 descartadas. Contagem e motivo por item em art/source/elder/prompts.md. frames elder: saída0,zero erros,IoU 0.878–0.991. guard02 usa só o manequim como referência geométrica, com barba branca e materiais descritos, comparados ao idle. Última execução completa de frames saiu0; a execução anterior interrompida foi repetida sem alteração no pipeline. Conferir continuidade da barba longa e da barra do manto nas transições; variante Eremita não verificada. Revisão e HTML locais em art/source/elder/pilot_b/, fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Fontes — Predestinado,09/11/2026

20 geradas,17 selecionadas,3 descartadas. frames foretold: saída0,zero erros,IoU 0.912–0.993. Somente traje base. attack_302 e walk_202 usaram os próprios manequins como referência única e materiais no prompt, comparados ao idle areia/azul. Não foram gerados os trajes excluídos pelo autor; variante Eclipse fica para conferência na integração. Contagens e motivos por item em art/source/foretold/prompts.md; revisão/HTML locais fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Fontes — Sombra Desperta,09/11/2026

23 geradas,17 selecionadas,6 descartadas. frames awakened_shadow: saída0,zero erros,IoU 0.855–0.996. attack_102/guard02/walk_302/walk_402/walk_203 usaram só os próprios manequins como referência geométrica, com identidade e paleta no prompt; comparação visual com idle. walk_1 está em0,855, próximo do mínimo, e exige conferir a capa em movimento. Lâmina ciano temporária alta atrás da cabeça no idle, com margem esquerda estreita, sem corte reconhecido; cor final e espessura ficam na integração. Contagens e motivos por item em art/source/awakened_shadow/prompts.md; revisão/HTML locais fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Fontes candidatas — Coldre,09/11/2026

17 geradas,17 candidatas selecionadas visualmente,0 descartadas; idle,12 corpos e4 peças. Referências próprias usadas; não alongar capa ausente no manequim-base. frames holster saiu1: base art.tres ausente, embora dados usem Guardião. Claude disponibilizará a base por decisão do autor; pipeline não foi alterado. Conversão/IoU/medidas finais pendentes; não liberar o conjunto. Detalhes em art/source/holster/prompts.md e docs/art-briefs/_holster-pipeline.md; revisão/HTML locais fora do commit.

## Protagonista — histórico da pendência,09/11/2026

0 geradas,0 selecionadas,0 descartadas. A solicitação anterior de manequins próprios estava pendente nesta conferência; foi substituída pela decisão do autor de09/11/2026 registrada abaixo. Não representa um bloqueio atual.

## Protagonista — encerrada sem geração,09/11/2026

Por decisão do autor, Técnica usa Guardião, Fúria usa Sombra, Voo usa Garça e Coldre usa Coldre (rig do Guardião). Não gerar corpo, manequins ou peças próprios; usar as fontes e a saída de pipeline de cada lutador de estilo. A task45, de integração pelo Claude Code, deve conferir todas as combinações de cabelo e barba escolhidas pelo jogador sobre os quatro corpos desenhados. Totais da sequência inalterados:457 geradas,316 selecionadas,141 descartadas; protagonista0/0/0. Brief e registro atualizados, revisões locais fora do commit. Nenhum asset novo ou alteração de pipeline nesta decisão.

## Fontes — Coldre,09/11/2026

21 geradas,17 selecionadas,4 descartadas. frames holster: saída0,zero erros,IoU 0.85–1. Esta seleção final substitui o ponto de parada de17 candidatas. A dependência foi resolvida por Claude no commit94d05be: base de rig lida dos próprios dados de Coldre, sem copiar recursos para uma pasta nova. frames holster repetido após essa correção, saída0 e16 arquivos no relatório. attack_302/hit02/walk_102/walk_402 usam manequins próprios como única referência geométrica, com materiais no prompt, comparados ao idle. walk_2 ficou exatamente em0,850, no limite adotado: conferir transição e pés em movimento. Túnica curta terrosa sem acrescentar capa ou arma de fogo; variantes da História ficam na integração. Contagens e motivos por item em art/source/holster/prompts.md; revisão/HTML locais fora do commit. Sem retoque manual ou integração. Sem limite do plano sinalizado.

## Task46 — retratos candidatos,09/11/2026

19 geradas,19 selecionadas tecnicamente,0 descartadas;16 selecionáveis mais awakened_shadow,holster,foretold_eclipse. Originais1254×1254 e cópias canônicas byte a byte em art/source/portraits/, sem redução ou quantização. Uma chamada por lutador, referências próprias do rig e idle desenhado, rim na cor padrão da lâmina. Predestinado Eclipse usa o mesmo retrato base e somente as diferenças de cor dos dados; nenhum traje excluído foi descrito ou gerado. Não existe pasta própria de referência da variante, portanto foram anexadas as fontes próprias do Predestinado.

Inspeção individual e página no Chrome com exibição CSS64×64: traços principais legíveis, sem símbolos identificados.19 arquivos decodificados, dimensões iguais e19 hashes/cópias conferidos; margem superior livre em todos. Fundo pedido#FF00FF tem pequenas variações do gerador, distância máxima27,18 na borda superior, dentro da tolerância72 documentada; originais preservados para conversão posterior. Rim rosa das Sombras precisa ser preservado pelo processo de retratos. Ainda não houve conferência com todo o elenco integrado nem teste dos arquivos finais quantizados; aprovação humana pendente, sem DONE_. Nenhuma alteração no pipeline, rig ou telas. Próximo: revisão do autor e integração correspondente, depois conversão para64×64 antes da task50. Totais acumulados da sequência:476 geradas,335 selecionadas,141 descartadas. Sem limite do plano sinalizado.

## Task 35 — integração de Sombra, Bastião e Vespa (Claude Code), 11/11/2026

`run.py frames` de novo nos três: saída 0, zero erros, IoU iguais à reconferência do Codex (Sombra 0,951–0,997; Bastião 0,853–0,993; Vespa 0,942–0,989). Tempo automático: 35,1 s, 33,1 s e 29,5 s; manual: zero, nenhum retoque. Os dados dos três apontam para `<id>_drawn/art.tres`; a arte original continua intacta, e trocar a linha de volta desfaz a integração. Nenhum `MoveData`, nada em `simulation/`.

- **Medição IA × IA, 12 s por lutador:** desenho visível em 97,9% (Sombra), 100% (Bastião) e 94,4% (Vespa) dos quadros; trocas curtas de até 2 quadros: 2, 1 e 1. A Vespa cai mais para o rig porque pula e gira mais (acrobacias e pulo duplo fora das seis categorias), e isso não aparece como piscada.
- **Silhueta em preto:** o jeito simples e exato é esconder arena, camada de brilho, rival e reflexos e ligar `transparent_bg` no `SubViewport` do `PixelStage`; o alfa da imagem é a silhueta. Diferença entre imagens com e sem o lutador pega a luz da lâmina no cenário.
- **Execuções na captura:** com `MatchRules.endless` não existe K.O. decisivo, e nenhuma execução dispara. A captura de execução precisa de `rounds_to_win = 1` sem `endless`.
- **Peças maiores que o manequim:** o ombro desenhado do Bastião (ombreira escura) fica por cima da peça `pad` do rig sem emenda visível nos três trajes; a guarda convertida 44×97 contra 42×92 do manequim não apareceu como salto em jogo.
- O que só o autor confere: sensação jogando, leitura do capuz da Sombra em movimento rápido e a jaqueta curta da Vespa nas trocas de quadro.

## Task 37 — integração de Espelho, Haste e Brasa (Claude Code), 11/11/2026

`run.py frames mirror|lance|ember`: saída 0, zero erros (IoU 0,851–0,921, 0,864–0,998, 0,872–0,998). Tempo automático 38,9 s, 35,2 s e 34,1 s; manual zero. IA × IA 12 s: desenho em 97,1% / 97,1% / 100% dos quadros; trocas de até 2 quadros 1 / 1 / 0.

- **Capuz pintado × traje sem capuz.** Seis lutadores mostram capuz por padrão (Sombra, Espelho, Brasa, Eco, Soberano, Sombra Desperta), e o segundo traje de todos esconde capuz e máscara. As fontes do Codex seguem o manequim do traje padrão, então o capuz vem pintado no corpo: no traje sem capuz ele aparecia mesmo assim (passou despercebido no lote 1, na Sombra). Correção: `baked_parts` no conjunto de quadros e volta ao rig no traje que esconde a peça. Para ter o corpo desenhado também nesse traje, seriam precisos corpos sem capuz, gerados à parte.
- **Comparar original × novo traje por traje** pega diferenças de peça que a folha só do novo esconde; olhar sempre as duas linhas.
- A Haste com a lâmina em haste e a Brasa com a lâmina curta na outra mão não precisaram de nada: as armas e mãos continuam no rig.

## Task 39 — integração de Forja, Garça e Ceifador (Claude Code), 11/11/2026

`run.py frames forge|heron|reaper`: saída 0, zero erros (IoU 0,882–0,996, 0,851–0,975, 0,889–1,0). Tempo automático 50,1 s, 34,7 s e 43,6 s; manual zero. IA × IA 12 s: desenho em 97,2% / 99,2% / 100%; trocas de até 2 quadros 1 / 0 / 0.

- Nenhum dos três usa capuz por padrão, então nenhum traje volta ao rig. O segundo traje do Ceifador **mostra** capuz e capa: as peças do rig entram por cima do corpo desenhado e ficaram coerentes.
- Em preto, o Ceifador é o mais próximo do Guardião (os dois de túnica curta); separam-se pelo corpo mais fino, pela cabeça menor e pelo bastão de duas lâminas.
- **Traje sem capuz (task 56):** `run.py poses <id> --costume 1` exporta os manequins de outro traje sempre com a arte original (`FighterArt.identity()`), mesmo com o lutador já ligado ao corpo desenhado; `run.py frames <id> --costume 1` grava num `<id>_drawn_c1/` separado, sem tocar no conjunto aprovado.

## Task 41 — integração de Eco, Corsária e Lince (Claude Code), 11/11/2026

`run.py frames echo|corsair|lynx`: saída 0, zero erros (IoU 0,956–0,996, 0,941–0,996, 0,888–0,998). Tempo automático 40,5 s, 41,7 s e 42,4 s; manual zero. IA × IA 12 s: desenho em 94,2% / 97,2% / 97,1%; trocas de até 2 quadros 2 / 2 / 1.

- O Eco mostra capuz e máscara por padrão: `baked_parts` registra os dois, e o segundo traje volta ao rig até chegarem os corpos da task 56.
- **Listras diagonais no casaco do Lince:** vêm das fontes do Codex (um brilho de tecido em faixas), não do pipeline; o mapa de material só preserva o que está desenhado. Nos trajes recoloridos elas ficam mais fortes que no traje base. Se não agradar, o caminho é regenerar as fontes pedindo sombreamento por dobras, sem faixas, ou retocar no Pixelorama.
- Corsária e Lince (família Versáteis): blaster na mão e emissor no cabo continuam no rig, sem mudança.

## Garça alternando entre dois modelos (pedido do autor, 11/11/2026)

- **Causa 1, quadro errado no lugar:** a escolha só pela distância dos ângulos deixava a pose de respiração da Garça parada no meio do caminho entre a guarda e `walk_3`, e o desenho trocava a cada ~1,7 s na seleção e em luta. Agora o estado escolhe a categoria (guarda, caminhada, ataque, defesa, hit, esquiva) e a distância só desempata dentro dela.
- **Causa 2, olho que pisca:** seis lutadores sem olho brilhante na arte original (Guardião, Bastião, Vespa, Haste, Forja, Garça) tinham de 0 a 4 pixels no slot Olhos, variando por quadro. O slot é emissivo, então cada troca de quadro acendia ou apagava um ponto âmbar. O pipeline agora limpa esses pixels quando a cabeça original não tem olho; Sombra, Brasa, Ceifador e Soberano, que têm olho brilhante, mantêm.
- **Para o Codex:** pedir o olho igual ao da arte original (ou nenhum) em todos os quadros.

## Task 43 — integração de Soberano, Ancião e Predestinado (Claude Code), 11/11/2026

`run.py frames sovereign|elder|foretold`: saída 0, zero erros (IoU 0,897–1,0, 0,878–0,991, 0,912–0,993). Tempo automático 39,1 s, 33,5 s e 32,6 s; manual zero. IA × IA 12 s: desenho em 100% / 95,2% / 100%, sem trocas curtas.

- Soberano: capuz pintado (`baked_parts`); o segundo traje, sem capuz, com máscara e capa, volta ao rig até a task 56/57.
- Predestinado: os cinco trajes funcionam sobre o corpo desenhado; capuz, máscara, ombreira, gola e capa dos trajes 2 a 5 entram pelo rig por cima. A **variante Eclipse** (`foretold_eclipse`) tem arte própria (olho brilhante e manga diferente) e continua na arte original: não houve fontes dela.
- O manto do Ancião tem as mesmas faixas diagonais do casaco do Lince, vindas das fontes; incluído como opcional no pedido 58.
- Em preto, o Predestinado é o mais próximo do Guardião, como já era na arte original.

## Task 45 — Sombra Desperta, Coldre e protagonista (Claude Code), 11/11/2026

`run.py frames awakened_shadow|holster`: saída 0, zero erros (IoU 0,855–0,996 e 0,85–1,0). Tempo automático 42,0 s e 35,7 s; manual zero. IA × IA 12 s: desenho em 98,3% / 97,2%.

- **Coldre** usa o rig do Guardião: os dados agora apontam para `holster_drawn/art.tres`, cuja arte-base é a do Guardião. Em preto, Coldre e Guardião continuam parecidos (mesmo rig, decisão do autor); o que separa os dois é o coldre e a pistola no quadril.
- **Protagonista:** o corpo desenhado do estilo trazia o rosto, o cabelo e o capuz do lutador original. Agora ele é cortado no pescoço, e cabeça, cabelo, barba, capuz e máscara saem do rig, pelo traje e pela escolha do jogador. Conferidas as 240 combinações de cabelo (12) × barba (5) sobre os quatro corpos de estilo e os 11 trajes da História (`build/v12_batch6/protagonista.png`).
- O corte no pescoço não pega a gola alta de alguns trajes: a gola do rig entra por cima, e na escala do jogo a emenda não aparece.

## Task 60 — Predestinado Eclipse, 15/11/2026

20 geradas / 16 selecionadas / 4 descartadas (12 corpos e 4 peças, sem idle novo). Uma imagem por pedido, originais sem retoque, cópias canônicas byte a byte. IoU 0,871–0,986 e zero erros de peça por frames.body_frame + extract.check_part, sem rodar frames nem escrever em assets. Relatório completo docs/art-briefs/_foretold-eclipse-review.md; folha local art/source/foretold_eclipse/pilot_b/contact_sheet.html.

Referência única de geometria resolveu ataque 3 e caminhadas 3/4; o tecido ficou mais simples e precisa de revisão conjunta. Zero erros não garante IoU: walk_301 tinha 0,418 por detecção da grade. Descartar também manchas que parecem algarismos, sem tentar apagá-las (attack_302). Olho âmbar presente nas fontes, persistência de emissão após conversão ainda não verificada. Manga superior no Corpo escuro. Integração e validação completa reservadas ao Claude Code; aprovação humana pendente. Sem limite do plano sinalizado. Totais desta nova fila: 20/16/4; não somar novamente a história das integrações.

## Task 56 — trajes sem capuz, 15/11/2026

80 geradas / 60 selecionadas / 20 descartadas. Detalhes por personagem e 60 IoU em docs/art-briefs/_hoodless-review.md. Uma imagem por chamada, fontes sem retoque e cópias byte a byte. Verificação individual body_frame/check_part sem frames nem escrita em assets; integração task 57 pelo Claude Code. Aprovação humana pendente.

A referência de roupa não pode substituir a geometria poses_c1. Fundo branco não é removido pelo chroma magenta: quatro fontes de Eco descartadas, prompt corrigido. IoU sozinho não basta: no Espelho, roupa simplificada demais levou ao descarte de duas fontes que passavam. Conferir continuidade de gola, tecido e cabeça lado a lado. Sem limite de imagens sinalizado.

## Task 58 — Lince e Ancião, 15/11/2026

28 geradas / 24 selecionadas / 4 descartadas. Originais sem retoque; 24 cópias _v2 byte a byte, 24 canônicos atuais inalterados por hash. Uma imagem por pedido. Sem frames. Folhas locais contact_sheet_v2.html em art/source/lynx/pilot_b/ e art/source/elder/pilot_b/; revisão docs/art-briefs/_coat-folds-review.md.

Pedir somente dobras verticais, áreas chapadas e sombra traseira removeu as faixas diagonais. Não pedir acabamento genérico de barra: isso pode acrescentar uma borda inexistente em certas poses; duas fontes do Lince refeitas com proibição explícita de completar acabamento. Conferir barba e recoloridos na integração pelo Claude Code. Aprovação humana pendente; sem limite do plano sinalizado.

## Task 59 — onze arenas, 15/11/2026

38 geradas / 33 selecionadas / 5 descartadas. Contagens por arena, dimensões, alpha residual e emendas em docs/art-briefs/arenas/_review_task59.md. Índice local art/source/backgrounds/arenas/contact_sheet_task59.html. Uma imagem por pedido; fontes intactas.

Pedir estruturas só no topo de 30–35% deixa margem para o limite da metade superior. Solicitar resolução com folga: o primeiro mid do Santuário veio 1672×940 e foi descartado; mid_02 substitui o canônico, original em mid_01_discard.png. As três primeiras camadas do Neon foram descartadas por descontinuidade de nuvens, janelas parecendo símbolos e degrau no duto lateral; as substitutas deixam faixas laterais livres e evitam janelas acesas. O primeiro far das Salinas criou um retângulo de céu entre margens pretas: as faixas horizontais precisam atravessar toda a largura. Conferir alpha nativo: o gerador deixa resíduos de alpha 1 quase invisíveis. Conferir cada camada repetida, não só a composição; igualdade matemática das bordas não é garantida pela instrução no prompt. Sem retoque para esconder falhas. Paleta/grade e movimento ainda precisam da integração. Aprovação humana pendente. Totais desta fila: 166/133/33.


## Task 118 — corpos de reação da R3 (26/11/2026)

Uma imagem por pedido no image_gen integrado. Fontes numeradas sem retoque e cópias canônicas conferidas byte a byte. Folhas locais com manequim, fonte e guarda integrada visualizada na paleta do personagem. IoU medido em memória, sem gravação em assets.

| Personagem | Geradas | Selecionadas | Descartadas | IoU por pose |
| --- | ---: | ---: | ---: | --- |
| heron | 4 | 3 | 1 | force 0,998, held 0,966, shove 0,980 |
| mirror | 3 | 3 | 0 | force 0,913*, force_toward 0,910, guard_break 0,952* |
| lance | 2 | 2 | 0 | force 0,990, guard_break 0,970 |
| guardian | 1 | 1 | 0 | force 0,967 |
| elder | 1 | 1 | 0 | force 0,961 |
| foretold | 1 | 1 | 0 | force 0,912* |
| holster | 2 | 1 | 1 | force 0,952 |
| sovereign | 1 | 1 | 0 | force 0,994 |
| echo | 1 | 1 | 0 | force 1,0 |
| ember | 1 | 1 | 0 | force 0,997 |
| wasp | 1 | 1 | 0 | force 0,993 |
| reaper | 1 | 1 | 0 | force 0,998 |
| corsair | 1 | 1 | 0 | force 0,986 |
| lynx | 1 | 1 | 0 | force 0,966* |
| bastion | 1 | 1 | 0 | force_toward 0,999 |
| forge | 1 | 1 | 0 | force_toward 0,935 |
| shadow | 1 | 1 | 0 | force_toward 1,0 |

**Total:** 24 geradas / 22 selecionadas / 2 descartadas. Os 66 arquivos de entrada abriram e os 17 PNGs das folhas foram verificados. As 22 cópias conferem byte a byte. Nenhum limite do plano foi sinalizado.

* A escala do canvas deu a grade estimada para dois quadros do Espelho, para o Predestinado e para o Lince. As leituras automáticas menores estão nos respectivos arquivos de prompts. Os cantos das fontes selecionadas ficaram a 22 a 45,74 de distância euclidiana RGB de `#FF00FF`, dentro da tolerância 72 do chroma do projeto. A task 119 verifica o chroma no contorno, a grade e paleta finais, as âncoras e as reações no jogo após a aprovação do autor.

### Refação da task 118 (26/11/2026)

manequim só dá a pose; traje e rosto vêm da fonte canônica

| Personagem | Geradas | Selecionadas | Descartadas |
| --- | ---: | ---: | ---: |
| mirror | 3 | 3 | 0 |
| echo | 1 | 1 | 0 |
| ember | 3 | 1 | 2 |
| forge | 1 | 1 | 0 |
| foretold | 1 | 1 | 0 |
| corsair | 1 | 1 | 0 |
| lynx | 1 | 1 | 0 |
| bastion | 1 | 1 | 0 |
| **Total** | **12** | **10** | **2** |

As oito folhas e as dez cópias de seleção foram verificadas. Fontes preservadas sem retoque; os cantos do magenta gerado ficaram a até 46.36 de #FF00FF em distância RGB, dentro da tolerância 72. A validação em jogo, na grade e nos mapas de material fica para a task 119, após a revisão do autor. Nenhum limite do plano de imagens foi sinalizado.

### Refação de pose da task 118 (27/11/2026)

manequim só dá a pose; traje e rosto vêm da fonte canônica

Usar o manequim ampliado para editar e medir com `build/t118_iou.py` antes de copiar a seleção. O limiar é 0,90, com a identidade visual conferida em paralelo.

| Personagem | Geradas | Selecionadas | Descartadas |
| --- | ---: | ---: | ---: |
| echo | 1 | 1 | 0 |
| mirror | 14 | 3 | 11 |
| lynx | 3 | 1 | 2 |
| **Total** | **18** | **5** | **13** |

IoU final de 0,903 a 0,940, medido com o script da revisão. As cinco seleções conferem byte a byte com as tentativas numeradas, e as três folhas PNG abriram. A validação no jogo fica para a task 119.

## Lição da AT-65 (26/11/2026): rig e quadros têm de concordar antes de pedir imagens

O manequim de pose e de reação é renderizado com a cabeça do rig. O rig do Ceifador era careca, enquanto o brief, o idle e os 12 quadros desenhados têm cabelo curto; o manequim saiu careca e o quadro de reação da EM-118 também. Antes de pedir imagens a partir de manequins, conferir que a cabeça do rig concorda com os quadros desenhados (`build/t65/hair_check.py` compara o topo da cabeça nos 18 personagens).

## AT-66 — Repulsão do Ceifador (27/11/2026)

2 geradas / 1 selecionada / 1 descartada. `body_force_02.png`: IoU 0,874135178, abaixo de 0,90. `body_force_03.png`: IoU 0,932372506 e cópia byte a byte para `body_force.png`. A rejeitada original da EM-118 (01, careca e com pele acinzentada) foi arquivada separadamente, fora da contagem da AT-66. A pose veio do manequim com cabelo e sua ampliação 6×. Cabelo curto escuro, pele marrom-escura e olho âmbar foram conferidos contra `pilot_b/body_defense.png`. Folha de quatro colunas verificada. Nenhum limite do plano de imagens foi sinalizado.

## AT-75 — Base do retrato (29/11/2026)

1 gerada / 0 selecionadas / 1 descartada. Arquivo original fora da dimensão exigida. A máscara de contenção é mais ampla que a silhueta dos estilos curtos. Diagnóstico em `art/source/protagonist/portrait/_revisao.md`.

## AT-77 — Prova da primeira prancha (29/11/2026)

1 gerada / 0 selecionadas / 1 descartada. O fundo orbital preservou a direção visual e saiu em resolução inferior ao formato 4× do brief. O original foi guardado em `art/source/saga_intro/aurora/discarded/`.


## AT-75 — Prova de conversão para o G-6b (30/11/2026)

4 geradas / 3 selecionadas / 1 descartada, mais a base reaproveitada. Vizinhança mais próxima em tela inteira preservou a geometria melhor que o corte central. Guias pintados na área exata (mesma tela e sem máscara aplicada depois) deram IoU 1,0 no traje, cabelo curto e bigode. Testar as camadas empilhadas encontrou uma fresta de ombro no primeiro traje, corrigida na segunda geração com o guia contínuo.


## AT-77 — Prova de paralaxe para G-7 (30/11/2026)

5 geradas / 5 selecionadas / 0 descartadas, mais o fundo de Aurora reaproveitado. Guias em tela inteira mantiveram as três camadas registradas. Corte 1664 × 936 comum e vizinho mais próximo mantiveram as margens; escolher tons próprios para o fundo evitou ruído do terminador de Aurora na quantização. Em Eclipse, as rotas fazem parte da camada do Anel e as naves passam na frente.

## AT-75 — Implantação do cabelo

Uma geração curta com guia de têmporas e frente irregular, selecionada. O controle visual da folha composta é o próximo passo.

## AT-77 — Escala de pixel na intro

As seis fontes foram reaproveitadas, com reconstrução das bordas na grade final. A catraca mede os comprimentos dos degraus em cada camada e a união das paletas.


## AT-75 — Lote de 30/11/2026

38 gerações novas, 23 selecionadas e 15 descartadas. As quatro provas aprovadas completam as 27 camadas. IoU mínimo 0.855649 e contenção mínima 99.01%. Todos os trajes cobrem os ombros da base desde a linha 44. A folha de cada grupo mostra a composição em 64 e 110 px. Folhas e `metrics.json` em `art/source/protagonist/portrait/g6b/lote_30_11/review/`. As fontes selecionadas preservam o tamanho original e estão no acervo local. Na Godot com APPDATA isolado passaram 5/5 verificações de `test_protagonist_portrait`. A conferência reproduziu 46 arquivos byte a byte. Recomendo conferir primeiro a implantação nos cabelos amarrados e a leitura das golas e dos ombros em 64 px. A montagem na Saga fica para a AT-94 depois da aprovação do G-6b final.


## AT-77 — Lote de 30/11/2026

Dez pranchas novas. Das 28 gerações, 26 foram selecionadas e duas foram descartadas na revisão de composição. Quatro camadas vazias completam os letreiros. Cada camada usa 704 × 396 e paralaxe 0,2 / 0,6 / 1,0. Nas camadas com desenho, degrau dominante de 1 px e P90 de até 6 px, com diferença de até 3 px por prancha. Nas novas pranchas, 16 cores na união das camadas e 101 posições conferidas sem borda exposta. Folhas e `metrics.json` em `art/source/saga_intro/g7/lote_30_11/`. Cada uma das 12 pranchas tem captura distinta com a interface e a legenda (`*_50.png`) em `build/at77_lot_nov30_capture/final/720/` e `1080/`. Na Godot com APPDATA isolado passaram 5/5 verificações de `test_cutscene`. A conversão reproduziu 40 arquivos byte a byte. Houve avisos de recursos na saída. Recomendo conferir a entrega da lâmina da Aurora, o contraste entre Soberano e Sombra Desperta, e a leitura do Ceifador contra as Salinas. A AT-93 aguarda a decisão sobre o G-7 final.
