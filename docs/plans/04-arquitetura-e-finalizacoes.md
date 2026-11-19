# Plano 04 — Arquitetura, tempo e animação das finalizações

> Pedido do autor em 19/11/2026: melhorar a arquitetura, o tempo das finalizações e as animações delas, sem nada que pareça apressado, bugado ou estranho. Proposta para aprovação; nada aqui foi implementado. As tasks nascem pela regra "Tasks acrescentadas" do `build/emergency_tasks/00_README.md` (números depois da 107), uma por vez, depois da aprovação.

## 1. Objetivo

1. Toda finalização com corpo desenhado do começo ao fim (sem o manequim antigo), ritmo legível (preparação, contato, continuação e assentamento) e sem tempo morto até o fim do K.O.
2. Regras de tempo e de pose em dados e medidas pela ferramenta, para que finalização nova ou revisada não dependa de olho e sorte.
3. Uma arquitetura em que o solver de pose e a encenação do K.O. cresçam por módulos pequenos, sem mudar pixel ao reorganizar.

## 2. Diagnóstico (medido em 19/11/2026)

### 2.1 Corpo durante a finalização

No `ghost` do P18 × EV (`86_after`), roteiros `finisher_executor` e `finisher_victim`:

| Quem | Ticks | Corpo desenhado | Onde cai no manequim |
| --- | --- | --- | --- |
| Vítima | 4680 | **15%** | `DEAD`: 3978 de 3978 ticks (o estado não tem categoria de quadro) |
| Matador | 4680 | 68% | coreografia em `IDLE`: 1129 de 3672 ticks; golpe: 353 de 1008 |

É o mesmo defeito do relato do autor (pulo, poderes, tranco), no momento mais visível da luta: a vítima vira o modelo antigo assim que morre, e a Sombra Desperta perde a máscara.

### 2.2 Tempo

- Coreografias (`data/finishers/*.tres`, 41 com trilha): fim entre **1,4 e 2,8 s** (Duas lâminas 3,9 s); a primeira chave chega entre 0,05 e 0,40 s; o menor intervalo entre chaves vai a 0,09 s (5 ticks), com troca grande de ângulo da lâmina (`build/inspect/plan_finisher_timing.md`).
- O K.O. dura `ko_duration` 2,6 s + `cinematic_ko_time` 1,6 s (longo: 3,4 s), ou seja 4,2 s (6,0 s): **1,4 a 2,8 s depois do fim da coreografia** sem nada acontecendo.
- A câmera lenta do K.O. (0,3× por 0,8 s) começa no golpe que mata, não no contato da coreografia; nas finalizações com preparação mais longa, o corte acontece em velocidade normal.
- Relógio único desde a task 47 (matador, vítima e metades no mesmo tempo, replay a 0,45× coberto pela cauda).

### 2.3 Arquitetura

- `presentation/fighters/pose_solver.gd` com 1460 linhas mesmo depois da extração por arma (task 82): estados, técnicas, poderes, reações, acrobacias e trilhas no mesmo arquivo.
- `presentation/fighters/fighter_view.gd` (823) mistura leitura de eventos, morte, pose do matador e efeitos de contato; `finisher_player.gd` (441) faz cortes, metades, brasas e fumaça.
- As coreografias são geradas por `tools/art/make_finishers.py` (454 linhas) para `.tres`; não há medida automática de ritmo nem de corpo desenhado por finalização.
- Já unificado: `PoseTrack` serve a finalizações, introduções e golpes-assinatura (tasks 83–85, 90); o catálogo decide requisitos (task 36).

## 3. Regras (o que "não pode parecer apressado, bugado ou estranho")

Cada regra é medida pela ferramenta e conferida por teste ou relatório:

| Regra | Medida | Meta |
| --- | --- | --- |
| Corpo único e desenhado | % de ticks com quadro desenhado, matador e vítima; duas representações | ≥ 90% cada; 0 duas representações |
| Preparação | tempo da primeira chave até o contato (chave com `accent` ou o corte) | ≥ 0,20 s |
| Contato | pausa no contato (chave segurada ou câmera lenta) | 3 a 6 ticks |
| Continuação | do contato ao fim do movimento | ≥ 0,30 s |
| Sem estalo | maior troca de ângulo da lâmina entre ticks, maior salto da mão | ≤ 45° e ≤ 12 px por tick fora do contato |
| Continuidade | salto da pose no primeiro tick da coreografia (sai do golpe que matou) | ≤ 6 px |
| Fim alinhado | tempo parado entre o fim da coreografia e o fim do K.O. | ≤ 0,6 s, com pose de assentamento |
| Câmera lenta | começa no contato da coreografia | sim, nas encenadas |

## 4. Fases

### P4-F1 — Medida da coreografia (ferramenta)

- `run.py finisher` ganha relatório por finalização com as medidas da seção 3, a partir de uma captura `set=finisher` com registro por tick (o formato do `ghost`), e um teste de dados que lê as trilhas e aponta preparação, intervalos e fim.
- **Critério:** relatório das 41 coreografias no PA, com a linha de base de hoje.
- **Risco:** nenhum para o jogo (só ferramenta).

### P4-F2 — Corpo desenhado no K.O. (depende da task 99)

- A task 99 abre categorias de quadro para pulo, poderes e tranco; esta fase usa o mesmo mecanismo para `DEAD` (quadros `hit` e `dodge` nas quedas e no ajoelhar) e para a coreografia do matador (categoria `attack` enquanto a trilha toca, em vez de `guard`).
- Onde nenhuma categoria couber dentro do `match_limit`: ajustar a chave da coreografia para perto do quadro (a coreografia se adapta ao desenho), e só então quadro novo por D9.
- **Critério:** ≥ 90% de corpo desenhado nos dois lados das 41 finalizações; 0 duas representações; máscara e capuz sempre presentes.

### P4-F3 — Relógio do K.O. derivado da coreografia

- Cada entrada do catálogo guarda a duração da sua coreografia e o tempo do contato (calculados pelo gerador, conferidos por teste); o K.O. dura o maior entre o mínimo atual e coreografia + assentamento; a câmera lenta passa a começar no contato.
- **Atenção:** o fim do K.O. é tempo de simulação (fim do round). A duração continua determinística (vem de dado), mas os ouros de K.O. e o tempo dos rounds mudam: **decisão do autor (P1)**. Os contatos da matriz não mudam.
- **Critério:** espera parada ≤ 0,6 s em todas; replay e "Finalizações desligada" iguais aos testes da task 47.

### P4-F4 — Ritmo das coreografias, por família

- Revisão das 41 trilhas pelas regras da seção 3, em lotes de família (Guardião, Agressor, Colosso, Esgrimista, Atacante, Dançarina, Ceifador, Vespa, Versátil, mais as comuns), cada lote com tira tick a tick e captura renderizada antes/depois e aprovação.
- **Critério por lote:** relatório da P4-F1 dentro das metas; aprovação do autor.

### P4-F5 — Arquitetura sem mudar pixel

- **Solver:** extrair do `PoseSolver`, como na task 82, os blocos com estado próprio em módulos sem estado de simulação: reações (`_hit`, cambaleio, atordoamento; **passaram ao plano 05 e foram extraídas na task 111 em 23/11/2026: `ReactionPlayer`, a P4-F5 fica com poderes, técnicas e acrobacias**), poderes (`_cast`, `_repulse`, `_pull`), técnicas (`_technique`, `_dash_slash`, `_plunge`, `_projected_cut`) e acrobacias. Cada extração é um commit com P18 × EV, `ghost` e finalizações pixel a pixel iguais.
- **K.O.:** tirar do `FighterView` a morte, a pose do matador e o `FinisherPlayer` para uma encenação de K.O. própria (`KoStaging`), que o `FighterView` só alimenta com eventos; mesmo critério de pixel.
- **Catraca de tamanho:** teste que avisa quando um script de `presentation/` passa de 800 linhas (exceções catalogadas, como as outras catracas), para o solver não voltar a crescer.
- **Critério:** capturas iguais; suíte e matriz idênticas; ARCHITECTURE atualizado a cada passo.

## 5. Ordem e dependências

1. P4-F1 (ferramenta) — pode começar já; não toca o jogo.
2. Task 99 → P4-F2 (o mesmo mecanismo de categoria).
3. P4-F5 (arquitetura) antes da P4-F4, para a revisão das trilhas nascer no módulo novo; nunca junto com tasks que editem `pose_solver.gd` (PC.6).
4. P4-F3 (relógio) depois da decisão P1.
5. P4-F4 (ritmo) por último, lote a lote.

As tasks 92–96 (02-F9, simulação) e esta fila não se cruzam em arquivo, salvo `fighter_view.gd` na P4-F5 (sequencial).

## 6. Decisões do autor

| # | Pergunta | Recomendação |
| --- | --- | --- |
| P1 | O K.O. passa a durar o tempo da coreografia + assentamento (rounds mudam de duração; ouros de K.O. mudam)? | Sim: tira a espera parada sem cortar finalização nenhuma. |
| P2 | Câmera lenta no contato da coreografia em vez do golpe que mata? | Sim nas encenadas; nas sem trilha, fica como está. |
| P3 | Quadros novos de K.O. (D9, por personagem) se a P4-F2 não chegar a 90%? | Só depois de medir a P4-F2. |
| P4 | Revisão de ritmo em lotes por família, com aprovação por lote? | Sim (o autor prefere revisar em lote). |

**Decisão do autor (20/11/2026):** P1 a P4 aprovadas conforme a recomendação.

## 7. Riscos

- Coreografia ajustada ao quadro pode perder expressão: cada lote tem aprovação com captura renderizada, não só tira.
- Mudar o tempo do K.O. altera a duração dos rounds e os ouros: commit próprio, ouro só com a mudança esperada (PC.7).
- Extrações grandes no solver: uma por commit, sempre com captura pixel a pixel.
