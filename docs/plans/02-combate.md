# Plano 02 — Sistema de combate: auditoria e plano de evolução

> **Especificação de implementação, revisão final de 12/11/2026** (branch `1.2`, HEAD `5d5e2bb`). Base para gerar tasks; nada aqui foi implementado. A seção 3 guarda o diagnóstico da auditoria (subseções A–G), e a seção 5 a arquitetura proposta (D.3–D.5, E.3, F.4, G.3, H), com correções marcadas "Revisão". Convenções, conjuntos de validação, **contratos C1–C5**, métricas, sequência, arquivos compartilhados, proteções, decisões pendentes D1–D9, escopo excluído e portões ficam no **Programa comum** (PC.1 a PC.10), no fim, idêntico nos três planos.
>
> **Origem:** auditoria somente leitura de 12/11/2026, sem alterar o repositório.

## 1. Objetivo

Combate mais diverso, legível e com mais impacto, com uma organização que aceite personagens, armas, estilos e finalizações novos **sem reescrever o núcleo**. A evolução está nos dados (arma, estilo de combate, perfil de animação e identidade, resolvidos no carregamento), nas finalizações por requisitos, na apresentação (impacto, reações, poses por arma) e na progressão da História. O núcleo determinístico de 60 Hz, as três simulações separadas e Infiltração, Incursão e Naves ficam como estão. Mudança de ritmo de jogo entra uma de cada vez, com evidência e aprovação.

## 2. Contexto e problemas

O autor quer um combate mais fluido, responsivo, diverso e impactante, e uma organização sem acoplamento crescente. A auditoria mapeou o sistema real (código e dados da branch `1.2`, 12/11/2026), separou o comprovado do hipotético e propôs uma evolução incremental.

**Problemas centrais** (detalhe em 3.A):
- eixos de identidade misturados: `MotionFamily` carrega regra de jogo, e a empunhadura existe em dois lugares;
- moveset de espaços fixos, sem composição;
- finalizações num enum fechado, com pools de inteiros crus;
- solver de pose monolítico;
- ritmo idêntico no elenco;
- reação ao impacto igual para tudo;
- relógio das finalizações fora da escala de tempo do combate.

**Três premissas do pedido original que não batiam com o projeto, já resolvidas:**
1. "Famílias Tanques, Ágeis, Equilibrados" não existem. Existem 9 `MotionFamily`, um rótulo de estilo só de texto (`CharacterData.style_key`, ex.: `STYLE_BASTION = "Tanque, peso"`, `localization/strings.csv:149`) e três perfis de IA. As nove famílias continuam como perfis de animação, sem camada nova.
2. O modo História tem quatro estilos: Técnica, Fúria, Voo e Coldre (`data/story/campaign_data.gd:28`). Os quatro são preservados, com os índices do save.
3. As premissas visuais agora são os planos 01 e 03, com nível de evidência por achado.

**Responsabilidade:**

| Este plano é dono de | Não assume (dono) |
|---|---|
| armas (`WeaponData`), estilos de combate, dados de golpe, finalizações (regra e encenação em dados), progressão e estilos da História | anatomia dos sprites, empunhadura como geometria, `WeaponPoseProfile` (01) |
| organização do `PoseSolver` por arma, reações corporais, impacto (som, efeitos, leitura do corpo), relógio das finalizações | composição, quadros, pipeline visual, shader, ferramenta de inspeção (03) |
| rede de segurança da simulação (ouros) | |

## 3. Diagnóstico e evidências

### A. Diagnóstico executivo

**Estado atual.** O núcleo do duelo é maduro, determinístico e bem testado. Não há caso para reescrita. Os limites estão em três pontos de modelagem de dados e em duas escolhas de design de ritmo, não na arquitetura de simulação.

**Principais qualidades [C]**
- Separação simulação × apresentação real: `MatchSimulation` (630 linhas) dono do tick, resolvedores estáticos sem ciclo de referência, `FighterState` puro, pool de eventos, snapshot com RNG, `MatchRules` por capacidades. Nenhum id de personagem em `simulation/` ou `controllers/` [M: grep vazio]; os únicos ids fixos fora de dados estão em `modes/` e na galeria.
- Golpes, habilidades, poderes, finalizações, introduções e exibições são `Resource`. Números de ritmo centralizados em `CombatConfig` (hitstop por evento, janelas de parry, buffer).
- Rede de segurança forte: ~1039 testes (ROADMAP, 12/11), determinismo e replay por snapshot (`tests/simulation/test_determinism.gd`), **matriz IA × IA com linha de base estável** (hit 50784, clash 2452, lock 114, press 2; ROADMAP:15) e exibições roteirizadas testadas (`tests/modes/test_exhibition.gd:77,97`).
- Feedback graduado por evento: hitstop 0,04/0,08/0,03/0,07/0,10 s (`data/balance/combat_config.gd:91-97`), receitas de VFX por evento (VFX.md, catálogo), câmera lenta só em K.O. e parry perfeito.
- Finalizações já separam movimento (`FinisherMotion`), reação (`FinisherReaction`), efeitos (`FinisherEffects`) e som (`FinisherCue`), com estilo por personagem (`FinisherStyle`).

**Limitações e problemas estruturais**
1. **Eixos de identidade misturados [C].** `MotionFamily` (apresentação, grupo "Look" de `CharacterData`) carrega também **regra de jogo**: `finisher_pool` é lido pela simulação (`simulation/combat/consequences.gd:54-63`). A empunhadura existe duas vezes: `MotionFamily.Grip {TWO_HANDED, ONE_HANDED, DUAL, STAFF}` e `WeaponData.Kind {SINGLE, DUAL, LANCE, STAFF}`. `MoveData` mistura campos de jogo e de pose, e alguns "de pose" têm efeito de regra (`cut` decide o membro em `Consequences.struck_zone`, `technique_style` decide choque e cabeça).
2. **Moveset de slots fixos, sem composição [C].** `CharacterData` (93 linhas) tem `light_chain`, `heavy`, `forward_heavy`, `counter`, `shove`, `aerial_*`, `technique_*`, `ability`. Não existe "estilo" nem "arma" como fonte de golpes. O estilo da História é **uma cópia de um personagem do elenco** (`core/story_campaign.gd:361-373, 440-477`).
3. **Finalizações em enum fechado com nomes de família [C].** `Finisher.Kind` tem 51 valores (`data/finisher.gd`), listas de posicionamento em código (`STAGED`, `BEHIND`, `steps_back`, `is_long`), compatibilidade só "duas lâminas exige vítima de lâmina simples" (`fits`, duplicada em `match_simulation.gd:334`). Os pools de família guardam **inteiros crus do enum** (`finisher_pool = PackedInt32Array(22, 23, 24)` em `data/families/aggressor.tres:7`): reordenar o enum troca execuções em silêncio.
4. **Animação concentrada num solver procedural [M].** `presentation/fighters/pose_solver.gd`: 1553 linhas, 68 funções, 20 `match`, 127 `if/elif`, 77 referências a empunhadura, ~60 constantes de pose no topo. Só finalizações e introduções usam quadros-chave em dados (`PoseTrack`/`PoseKey`).
5. **Gramática de combo linear e sem cancelamentos [C].** A sequência só avança na recuperação, se o golpe conectou e o rápido está no buffer (`simulation/states/attack_state.gd:154-170`). Não há ramos por direção, nem rápido → forte, nem cancelamento em defesa (exceto o saque do Coldre, `_try_burst_cancel`). É intencional (DESIGN: "Peso", recovery = punição), mas limita a diversidade entre estilos.
6. **Reação ao impacto igual para tudo [C].** O estado `HIT` usa a mesma pose para rápido, forte e qualquer direção (`pose_solver.gd:321-335`); `FighterView.on_event` só acende o flash no `HIT` (`fighter_view.gd:233-237`). `CombatEvent.heavy` existe e é ignorado aqui.
7. **Mecânicas que quase não aparecem [M].** Pressão de lâminas: 2 ocorrências na matriz inteira contra 2452 choques. [H] para jogadores humanos.
8. **Suposição de dois lutadores [C].** `MatchSimulation.opponent_of` = `fighters[1 - index]` (`match_simulation.gd:149-150`). Já registrado como obstáculo para "Fases de ação" (GAME_DESIGN §16).

**Oportunidades.** Separar três eixos de dados (arma, estilo de luta, perfil de animação) **resolvidos no carregamento** num `CharacterData` plano que a simulação já entende; finalizações por requisitos; reações e golpes-assinatura por dados no solver existente; estilos da História como recurso próprio. Tudo isso pode entrar **sem mudar a matriz** até a fase em que o autor decidir mudar o ritmo.

---

### B. Mapeamento da arquitetura

#### B.1 Fluxo de uma ação (duelo)

```
InputMap (p1_*, p2_*)                         TouchLayer → InputEventAction
   │
PlayerController / AiController / DummyController / ReplayController / ScriptedController
   │  Intent (direção + bits pressed/held; único dado de entrada)
   ▼
MatchSimulation.step(i1, i2)                  simulation/match_simulation.gd:107-146
   1. ActionStarter.update_buffer ×2          buffer único, 0,15 s, último vence; acorde Poder+Habilidade
   2. _step_fighter ×2 → StateLogic.step      simulation/states/*  (Ground, Air, Attack, Block, Dodge,
                                              BladeLock, Recoil, Power, Held, Dead)
   3. BodyResolver (corpos/paredes) → _update_facing
   4. ClashResolver → HitResolver             choque antes do acerto; acertos coletados e aplicados juntos
   5. ProjectileSystem → HazardSystem → SingularityField
   6. BladeLockResolver → BladePress.observe → _check_round_end
   ▼
CombatEvent[] do tick (pool) + FighterState (leitura)
   ▼
DuelScreen → FighterView (PoseSolver → FighterRig/DrawnBody/BladeView), EffectsDirector,
             CameraRig, AudioDirector, Hud, StatsTracker, DuelRumble, FinisherPlayer
```

#### B.2 Sistemas e arquivos do duelo

| Sistema | Arquivos | Papel |
| --- | --- | --- |
| Tick e regras | `simulation/match_simulation.gd`, `simulation/rules/match_rules.gd`, `simulation/ticks.gd` | ordem do tick, fases, rounds, snapshot, capacidades por modo |
| Estado | `simulation/fighter_state.gd` (433) | dados puros; enums `State`, `Phase`, `Action`, `DodgeKind`, `Wound` |
| Entrada | `simulation/intent.gd`, `simulation/action_starter.gd` (388) | buffer, prioridade (esquiva > evade > empurrão > habilidade > poder > forte > rápido > guarda > pulo, `action_starter.gd:97-118`), início com custo de Vigor |
| Estados | `simulation/states/*.gd` | `AttackState` (218), `BlockState` (63), `DodgeState` (91) etc. |
| Resolução | `simulation/combat/hit_resolver.gd` (319), `clash_resolver.gd`, `blade_lock_resolver.gd`, `blade_press.gd`, `body_resolver.gd`, `bolt_resolver.gd`, `consequences.gd`, `combat_geometry.gd` | acerto, defesa, choque, disputa, disparos, finalização |
| Poderes | `simulation/powers/*` (`power_effects.gd` 377, `singularity_field.gd`, `flow_statuses.gd`...) | Fluxo, projéteis, marcas, status |
| Dados | `data/character_data.gd`, `move_data.gd`, `ability_data.gd`, `weapon_data.gd`, `motion_family.gd`, `finisher*.gd`, `pose_key.gd`, `pose_track.gd`, `data/balance/*` | conteúdo e números |
| IA | `controllers/ai/ai_controller.gd` (613), `ai_powers.gd`, `ai_habit_memory.gd`, `hunt_controller.gd` | intenções a partir do estado visível |
| Apresentação | `presentation/fighters/` (pose_solver 1553, fighter_view 771, fighter_rig 652, finisher_player 438...), `presentation/effects`, `camera`, `hud` | só lê estado e eventos |

#### B.3 Pontos de acoplamento comprovados [C]

| De → para | Onde | Problema |
| --- | --- | --- |
| Simulação → `MotionFamily` (apresentação) | `consequences.gd:54-63` | regra de finalização depende de recurso de animação |
| Simulação → `MoveData.cut` (campo "Presentation") | `consequences.gd:84` | membro cortado depende de campo de pose |
| Simulação → `MoveData.technique_style` | `move_data.gd:218-219`, `consequences.gd:95`, `attack_state.gd:78` | choque, onda e cabeça dependem de estilo visual |
| `HitResolver._respond` → `character.ability` | `hit_resolver.gd:75-87` | a postura de resposta só pode vir da habilidade |
| `AttackState._holds_charge` → `character.ability` | `attack_state.gd:129-138` | carga só pode vir da habilidade |
| IA → slots fixos | `ai_controller.gd:171,336,381-477` | `light_chain[0]`, `heavy`, `technique_forward/back`, `ability.kind` |
| História → id `holster` | `story_campaign.gd:387` | estilo de blaster reconhecido por id |
| Finalização → nome do enum → caminho | `finisher_motion.gd:21-27` | `data/finishers/<kind>.tres` por convenção |

#### B.4 Modos e o que compartilham

**Três simulações independentes [C]**

| Simulação | Modos | Tamanho |
| --- | --- | --- |
| `MatchSimulation` (duelo lateral), via `screens/duel/duel_screen.gd:64` | Versus, 2 Jogadores, CPU × CPU, Arcade, Sobrevivência, História, Caçada, Desafios, Exibição, Galeria, Treino, Tutorial e Treinos guiados (`LessonMode`), Desafio de parry (todos `extends DuelMode`) | ver B.2 |
| `BlasterOpsSimulation extends InfiltrationSimulation` (vista superior) | Infiltração, Incursão, Operação contínua; a classe-base só é instanciada em testes | 1254 + 668 linhas |
| `SpaceSimulation` | Combate de naves | 466 linhas; compartilha só `Ticks` |

**O que o plano superior reaproveita do duelo [C]**
- `CombatConfig` via `InfiltrationConfig.duel_config`: `parry_window`, `parry_lockout`, `perfect_parry_window` **globais** (o duelo usa janelas por personagem com bônus de Lâmina, `fighter_state.gd:189-193`) e os multiplicadores de Ira.
- `Intent.Command` (bits 1–128) + bits próprios (`InfiltrationIntent`, 1<<8 a 1<<14).
- `BoltData` (mesmos campos que `BoltResolver` lê) e `PowerData` embrulhado por `BlasterOpsPowerData`.
- `CharacterData` só entra pelo conjunto (`BlasterOpsArsenal`, `BlasterOpsTraining.mission_loadout`).
- **Não usa** `MatchSimulation`, `FighterState`, `HitResolver`, `MoveData`, `MatchRules` nem `ActionStarter` [M: grep vazio].

**Relação `BlasterOpsSimulation` × `InfiltrationSimulation` [C]**
- Herança, mas `step()` e `_apply_intent()` são **reescritos sem `super`** (`blaster_ops_simulation.gd:48-76, 318-405`): a ordem do tick existe duas vezes.
- Ganchos de lâmina na base: `swing_damage`, `swing_degrees`, `_swing_hit` (`infiltration_simulation.gd:227-235`). Técnicas (`_begin_blade_technique`, `_arm_riposte`) só na subclasse.
- Esquiva só na subclasse (na base, `DODGE` significa correr). Parry de corpo a corpo: na base devolve dano; na subclasse atordoa e arma a resposta.

**Telas [C]**
- `screens/infiltration/infiltration_screen.gd` (1005 linhas): serve `operations_mission` e `endless_room`; monta simulação e controladores pelo modo; acumulador fixo com `MAX_STEPS=5`. Não escreve estado, mas: (a) a compra no terminal chama `step_once` fora do laço fixo (`:425-430`, decisão documentada: pausa e avança um tick); (b) `_stage_measure` e `_incursion_prompt` (`:722-771`) **recalculam predicados de objetivo** que já existem em `BlasterOpsMissionState._stage_done` (duplicação só de leitura).
- `screens/infiltration/infiltration_menu.gd` (556 linhas): lista, escolha de personagem/arma/visual, resultado; sem regra.
- `screens/blaster_ops/blaster_ops_training.gd` (319 linhas): sem rota no `SceneRouter`; só `build/` usa (fixture, conforme ARCHITECTURE).

**Duelo: regras fora do tick e escrita da apresentação [C]**
- Caçada: `HuntTracker` (`modes/objectives/hunt_tracker.gd`) troca poderes, Fluxo e recargas do chefe **depois** de `sim.step`, chamado por `presentation/tick_runner.gd:78-84`. Determinístico (o replay recria o objetivo, `duel_screen.gd:464-470`), mas é regra de jogo fora da simulação.
- Galeria: `presentation/hud/gallery_panel.gd:329-351` escreve `sim.rules.endless_finishers` e chama `equip_powers`/`set_flow_level`.
- `MatchRules`: nenhum modo desliga `exhaustion`, `wounds`, `blade_lock`, `finishers` ou `focus_evade`. GAME_DESIGN §9 diz que o Desafio de parry não tem exaustão, ferimento, disputa e finalizações; `parry_challenge_mode.gd:18-20` só liga `endless` e desliga poderes. **Divergência documento × código.**

**Impacto de mudanças no combate por modo**

| Mudança | Duelo (todos os modos acima) | Exibição (roteiro por tick) | Tutorial/Treinos | Caçada | Operações | Naves |
| --- | --- | --- | --- | --- | --- | --- |
| Tempos e rotas de golpe | sim | **quebra o roteiro** | passos podem mudar | sim | não | não |
| Defesa/parry (`CombatConfig`) | sim | sim | sim | sim | **sim, pelas janelas globais** | não |
| Finalização | sim (K.O. decisivo) | sim (`fixed_finishers`) | não (sem morte) | sim | não | não |
| Pose/efeitos | sim | sim (visual) | sim | sim | não (vista própria) | não |
| `PowerData` | sim | sim | — | sim | sim (adaptado) | não |

---

### C. Diagnóstico de gameplay

Separação usada aqui: **arquitetura** (como está organizado) × **gameplay** (o que o jogador sente). Vários pontos abaixo são escolhas de design registradas (DESIGN "O que NÃO fazer" e "Mecânicas descartadas": sem juggles, sem alto/baixo, sem barra de postura, sem chip). As recomendações respeitam essas escolhas; as que as tocam vão para K.

#### C.1 Dados de quadro reais [C/M]
Tabulação de todos os `.tres` de personagem (explorador do núcleo):
- **Todos os rápidos**: 0,10 / 0,10 / 0,20 s, 10 de dano, 8 de Vigor, hitstun 0,35, blockstun 0,24. Exceções pequenas: Vespa 0,09 s e 7 de dano; Forja 0,11 s e 13; Bastião 11/13; 3º do Ceifador com hitstun 0,5.
- **Todos os fortes**: 0,32 / 0,12 / 0,42 s. **Todos os fortes de avanço**: 0,36 / 0,12 / 0,52 s.
- Varia: alcance (90–150 u), dano (22–30), corte e ângulos, finalização, tamanho da sequência (2 rápidos em 10 personagens, 3 em 8, 4 na Vespa), traços e habilidade.
- Vantagem (aritmética de ticks, [I]): rápido +3 no acerto e −4 na guarda; o rápido seguinte da sequência entra ~12 ticks depois contra 21 de hitstun (combo verdadeiro); forte **−2 no acerto** e −14 na guarda (o knockback de 120 u impede a punição, então o forte "zera" a troca em vez de dar vantagem).

**Consequência de gameplay [H forte]:** o ritmo de todos os personagens é o mesmo. A identidade vem de alcance, traço e habilidade, não da cadência. Isso explica a sensação de "variações visuais de uma mesma configuração" e é o maior ganho de diversidade disponível **sem nenhuma mudança de arquitetura**: é só dado.

#### C.2 Ataques e sequências
| Aspecto | Atual [C] | Avaliação |
| --- | --- | --- |
| Entrada | buffer único de 0,15 s, último vence; prioridade fixa (`action_starter.gd:97-118`) | responsivo; o buffer pausa no hitstop e guarda o toque, bom para sequências |
| Encadear | em **qualquer** tick da recuperação, se o golpe conectou (acerto, guarda, **parry** ou choque leve) e o rápido está no buffer (`attack_state.gd:154-170`) | parry de rápido não corta a sequência: está no GAME_DESIGN §7 ("num rápido, a sequência continua") |
| Rotas | lista linear; `heavy_chain` só Vespa e Haste; `follow_up` só em duas técnicas | sem ramo por direção, sem rápido → forte, sem final alternativo |
| Cancelamentos | nenhum em defesa, exceto o saque do Coldre (`_try_burst_cancel`); finta (traço) troca forte por guarda | coerente com "Peso", mas não há como um estilo ser "ágil" em ritmo, só em mobilidade |
| Dano em sequência | sem escala (`combo_taken` só conta) | aceitável com sequências de 2–4 golpes; vira risco se as rotas crescerem |
| Alcance | `MoveData.reach` em AABB à frente do corpo; **o comprimento da lâmina não afeta a hitbox** (`weapon_data.gd`, `combat_geometry.gd`) | a "arma" hoje não tem efeito de alcance; alcance é do golpe |
| Interrupções | qualquer `change_state` de resolvedor; armadura por golpe; aterrissar corta aéreo | correto |

**Problemas de gameplay**
- G-A1 [M] Cadência idêntica (C.1).
- G-A2 [C] Gramática de rápidos sem escolha: depois do 1º rápido, a única decisão é "continuar ou não". Não há bifurcação (ex.: rápido, rápido, **forte** como finalizador alternativo).
- G-A3 [H] Sem cancelamento em defesa, o jogador sente "travado" quando erra a leitura numa sequência; é a punição pretendida, mas igual para todos os estilos.

#### C.3 Defesa, parry, esquiva e contra-ataque
| Mecanismo | Atual [C] | Diferença entre personagens |
| --- | --- | --- |
| Guarda sustentada | uma guarda só, frontal; custo de Vigor; regeneração a 40%; anda em guarda só com `block_walk_ratio` (Bastião 0,4) | custo (`block_cost_multiplier`, Defesa), dreno extra, reserva por Defesa |
| Parry | toque abre janela: perfeito 0–0,08 s, parry até 0,20 s, falha bloqueia 0,4 s; retocar durante o blockstun abre de novo | Espelho 0,26/0,12; bônus de Lâmina no perfeito |
| Parry perfeito | só contra **forte**: atacante −2× custo, `STAGGERED` 0,5 s, defensor +15 Vigor, câmera lenta | igual para todos |
| Contra-ataque | rápido contra desequilíbrio de parry perfeito → `common/counter.tres` | igual para todos |
| Esquiva | 0,28 s, invulnerável 0,18 s, 20 Vigor; giro (frente, colado) 0,34 s, invulnerável 0,04–0,14 | Garça atravessa; Vespa dash aéreo barato |
| Esquiva de precisão | janela 0,066 s × Agilidade, grátis, 0,4 s total | só pela Agilidade |
| Postura de resposta | habilidade STANCE (Guardião, Brasa, Lince, Espelho) | por habilidade |
| Quebra de guarda | Vigor insuficiente → `STUNNED` 1,3 s (por personagem) | `guard_break_stun` |
| Empurrão | vence guarda e parry; −20 Vigor, `STAGGERED` 0,35 s | igual (golpe comum) |

- **Prioridade de resolução** (`hit_resolver.gd:29-52`): janela de esquiva → Instinto → Foco → Barreira → empurrão → postura → guarda/parry → acerto. Escada fixa e correta, mas é o ponto onde qualquer defesa nova entra: cada estilo com defesa própria vira mais um `elif`.
- **Pontos fortes:** triângulo ataque > empurrão > guarda/parry funciona e está testado (`tests/simulation/test_defense.gd`, 14 testes); o parry perfeito reservado ao forte dá o "momento-assinatura" sem banalizar.
- **Problemas**
  - G-D1 [C] Diferenças defensivas entre personagens são numéricas (janelas, custos) ou de habilidade. Nenhum estilo **defende de outro jeito** na guarda comum (ex.: desvio que devolve o golpe, guarda que empurra, parry que vira passo lateral).
  - G-D2 [C] Não há recompensa graduada no parry de rápido além de manter a vantagem e alimentar a Pressão. Por design (rápido só por leitura); registrar como decisão, não como erro.
  - G-D3 [M] Pressão de lâminas: 2 ocorrências na matriz contra 2452 choques e 114 disputas. Na prática a mecânica não existe entre IAs. [H] para humanos: a separação de 120 u por choque torna o 3º contato em 0,6 s raro.
  - G-D4 [C] Hurtbox é o mesmo retângulo em todos os estados (`combat_geometry.gd`): a esquiva depende só de invulnerabilidade. Coerente com "sem alto/baixo".

#### C.4 Habilidades especiais
- `AbilityData` com cinco tipos sobre os estados existentes (STRIKE 7 personagens, STANCE 4, DASH 5, CHARGE 1, LEAP 2) [C]. Boa reutilização: nenhum código por personagem.
- Poderes: `PowerData.Kind` com 22 valores; `PowerEffects.activate` é um `match` de 16 ramos (`power_effects.gd:30-68`); estados por poder vivem como campos em `FighterState` (~45 variáveis de Fluxo, ex.: 9 de Singularidade, 5 de Instinto) [C].
- **Instinto Superior** (`higher_instinct.tres`: custo 70, nível 7, 4 s, janela 0,35 s): `instinct_ticks` + ramo em `HitResolver._instinct_evade`, encerrado por dano de poder (`match_simulation.gd:316-319`). Não está em nenhum personagem do elenco; aparece na História, na Caçada "A última lição" e na exibição [C].
- **Singularidade:** `SingularityField` (118 linhas) em fases; atração em `_integrate`; bloqueia ações com `RAIN_BLOCKED_ACTIONS` [C].
- **Repulsão:** `REPULSE` (frente, 320 u) e `SUPREME_PUSH` (os dois lados, lançável atingido) [C].
- Avaliação: o desenho "um enum + um ramo + campos no estado" é simples e determinístico. O custo é o crescimento de `FighterState` (127 variáveis) e de `PowerEffects`. **Não recomendo** um framework genérico de habilidades agora (H.6).

#### C.5 Feedback de impacto
- **Graduado na simulação** [C]: hitstop rápido 0,04 / forte 0,08 / bloqueio 0,03 / parry 0,07 / perfeito 0,10 / quebra e choque 0,10 s; tremor do atingido 2,5 u no hitstop (`fighter_view.gd:10, 453-454`).
- **Graduado nos efeitos** [C]: receitas por evento (faíscas, luz, tremor, flash, punch-in, vibração), câmera lenta só em K.O. e parry perfeito (VFX.md, catálogo; `effects_config.tres`).
- **Não graduado no corpo** [C]: pose de `HIT` igual para rápido e forte e para qualquer direção (E2); suavização de ~62 ms amortece o tranco (E3).
- **Sincronismo** [C]: o evento sai no tick do contato; a pose antecipa a soltura sem antecipar a hitbox (E.1). [H] O ponto fraco é o corpo do atingido, não a lâmina nem os efeitos.

**Receitas reais (`data/balance/effects_config.tres`) [C]**

| Evento | Faíscas | Tremor / duração | Flash | Punch-in | Anel | Vibração | Som |
| --- | --- | --- | --- | --- | --- | --- | --- |
| rápido acerta | 6–10 | — | — | — | — | — | `hit_light` |
| forte acerta | 12–16 | 5 / 0,18 | 0,12 | 0,03 | — | 0,3/0,5 | `hit_heavy` |
| bloqueio (rápido **e** forte) | 10–16 | 2 / 0,10 | — | — | — | — | `block` único |
| parry (= resposta = devolução) | 10–14 | 3 / 0,12 | — | — | 60 | — | `parry` |
| parry perfeito | 16–22 | 6 / 0,18 | 0,12 | 0,05 | 95 | 0,4/0,6 | `perfect_parry` + abafar, letterbox, dessaturação, 0,5× por 0,25 s |
| choque | 24–32 | 10 / 0,25 | 0,22 | — | — | 0,6/0,8 | `clash` |
| choque de técnicas | 34–44 | 14 / 0,32 | 0,30 | 0,05 | 130 | 0,7/0,9 | |
| quebra de guarda | 18–24 | 8 / 0,22 | 0,12 | 0,04 | — | 0,5/0,7 | `guard_break` |
| K.O. | 10–14 | 12 / 0,30 | 0,35 | 0,06 | — | 0,8/1,0 | `knockout` + `extinguish`, 0,3× por 0,8 s |

Faíscas escaladas pela força do contato (rápido 0,8, forte 1,3, choque de técnicas 1,6; `effects_director.gd:190-196`). Banco de som com um `.wav` por id e variação de altura de ±5%, sem conjunto de variações (`data/audio/sound_bank.tres`, `duel_audio.gd`).

**Diagnóstico de impacto**
- G-F1 [C] **Bloqueio de forte soa e aparece como bloqueio de rápido** (receita e som únicos). Contradiz "um ataque leve, um golpe pesado... não devem transmitir a mesma sensação".
- G-F2 [C] Parry, resposta de postura e devolução de disparo dividem tudo.
- G-F3 [C] Corpo do atingido igual em rápido e forte (E2) e amortecido (E3). Só o atingido treme; o atacante não tem "peso de contato" no hitstop.
- G-F4 [C] Relógio das finalizações usa o `delta` de tela, não o tick (`fighter_view.gd`, `finisher_player.gd`): na câmera lenta do K.O. (0,3×) e no replay (0,45×) a coreografia corre a 1× enquanto a simulação corre devagar. [H] dessincronia visível no replay do golpe final.
- G-F5 [C] Dados sem uso: `EffectRecipe.hit_flash`, receita `evade`, `MotionFamily.Grip.DUAL`.
- G-F6 [C] Escalada clara e correta em parry perfeito, choque, quebra e K.O.: a hierarquia geral já existe; o que falta é o meio (forte bloqueado, forte acertado no corpo).
- Recomendação [R]: receitas e sons `block_heavy`, `parry_heavy`; 2–3 variações por som de impacto; reação corporal por força (E.3 passo 3); um recuo curto do atacante no hitstop do forte; relógio das finalizações escalado pelo `TickRunner`. Tudo apresentação, sem tocar na matriz. Respeitar VFX.md "Efeitos curtos e fortes, só em momentos importantes": nada de efeito novo no rápido.
- **Revisão (relógio das finalizações):** trocar o `delta` de tela por ticks da simulação **não** é seguro. Fatos [C]: a simulação continua avançando durante o K.O. (`MatchSimulation.step` conta `phase_ticks` e sai do K.O. por `_advance_phase`, `match_simulation.gd:143,511-512`), mas para de ser avançada quando a tela não chama mais o `TickRunner` (fim da partida, resultado), salta ticks com `cinematic_ticks` (`:108-110`) e, no replay, roda a 0,45× com a câmera lenta desligada (`duel_screen.gd:481-483`). O relógio certo é o de **apresentação escalado**: `delta` de tela × a escala efetiva do `TickRunner` (`time_scale` × fator da câmera lenta, `tick_runner.gd:42-49`), aplicado ao matador e à vítima juntos. Detalhe e verificações na 02-F3.

#### C.6 IA
- `AiController` (613 linhas) pensa por prioridade (16 níveis, `ai_controller.gd:94-128`), lê o estado da simulação e produz `Intent` [C].
- Lê **os ticks exatos** da fase do golpe rival (`opponent.move`, `move_phase`, `phase_ticks` → `ticks_to_active`) e agenda o toque para cair no tick 2 (perfeito) ou 7 (comum) da janela (`:7-8, 176-207`) [C]. Isso respeita a regra "a IA só vê estado e fase" (GAME_DESIGN §15), mas a precisão de tick é maior que a de um humano lendo a animação; a justiça vem só do `reaction_time` e das chances por dificuldade [H].
- Lê os golpes por espaços fixos (`light_chain[0]`, `heavy`, `technique_forward/back`, `ability.kind`) [C]. Qualquer moveset composto precisa entregar esses mesmos espaços à IA (H.4).
- Ordem de passo: o lutador 0 muda de estado antes de o 1 dar o passo, e o 1 vê o estado novo no mesmo tick (`match_simulation.gd:130-131`) [C]. [H] pode haver pequena vantagem de lado; testar com a matriz trocando lados.

### D. Arquitetura de personagens (diagnóstico)

#### D.1 O que existe hoje [C]

Um personagem é um `CharacterData` plano. Os "eixos" de identidade existem, mas espalhados em campos com papéis misturados:

| Eixo | Onde está | Afeta simulação? | Afeta apresentação? |
| --- | --- | --- | --- |
| Família de movimento | `CharacterData.family` → `MotionFamily` (88 campos) | **só** o pool de execuções | postura, empunhadura, swing, guarda, acrobacia, disputa |
| Arma | `CharacterData.weapon` → `WeaponData` (kind, lâmina, cabo, sidearm) | só sidearm e compatibilidade de "duas lâminas"; **alcance não** | lâminas, mãos, cabo, zumbido |
| "Estilo" | não existe como dado; é a soma de golpes + traços + habilidade + perfil de IA; `style_key` é só texto | — | — |
| Golpes | `light_chain`, `heavy`, `forward_heavy`, `aerial_*`, `technique_*`, compartilhados de `common/` (`counter`, `shove`, `aerial_light` em todos) | sim | campos de pose dentro do golpe |
| Traços | 19 campos em "Traits" | sim | não |
| Habilidade | `AbilityData` (5 tipos) | sim | pose por tipo |
| Finalização | `heavy.cinematic_finisher`, `forward_heavy.cinematic_finisher`, `family.finisher_pool`, `finisher_style` | escolha | coreografia e jeito |

**Famílias e armas reais** (tabulação dos `.tres`):

| Família | Empunhadura da família | Personagens (arma) | Pool de execuções |
| --- | --- | --- | --- |
| guardian | duas mãos | Guardião, Ancião, Predestinado, Predestinado Eclipse (simples); Coldre (simples + coldre) | 4 `GUARDIAN_*` |
| aggressor | duas mãos | Sombra (simples), Sombra Desperta (simples larga) | 3 |
| colossus | duas mãos | Bastião (simples larga 1,35), Forja (simples 1,8) | 3 |
| fencer | uma mão | Espelho, Soberano (simples), **Haste (LANCE)** | 4 |
| striker | uma mão | Eco (simples), **Brasa (DUAL longa + curta)** | 4 |
| dancer | duas mãos | Garça (simples) | 3 |
| wasp | DUAL (não lido) | Vespa (DUAL) | 4 |
| reaper | bastão | Ceifador (STAFF) | 4 |
| versatile | uma mão | Corsária (simples + blaster), Lince (simples + emissor no cabo) | 3 |

**Leitura:** as famílias já são, na prática, combinações de **arma** (simples, dupla, bastão, haste, pesada) com **temperamento** (técnico, agressivo, pesado, acrobático, resposta). A Haste e a Brasa mostram que a família sozinha não descreve a arma; o código resolve isso pela arma, por baixo.

#### D.2 As famílias limitam a diversidade? [C + H]
Sim, em três pontos concretos:
1. **Execuções** dependem da família, então um personagem novo "herda" um pacote de animação inteiro para ganhar finalizações (F1).
2. **Pose** depende da família inteira: não existe "postura de Esgrimista com bastão".
3. **História**: o estilo é um personagem, logo uma família e uma arma fixas (G1).

Não limitam a **simulação**: fora as execuções, a família não tem efeito de regra. A falta de diversidade de ritmo (C.1) é de **dados de golpe**, não de família.

### E. Animações (diagnóstico)

#### E.1 Organização atual [C]
Não há `AnimationPlayer` nem quadros por golpe. A pose é **calculada a cada quadro** a partir do estado:

```
FighterState (estado, fase, ticks, golpe, chain_index)  +  CharacterData (guard_angle, guard_grip)
        │                                                +  MotionFamily (~70 parâmetros)
        ▼                                                +  MoveData (blade_angle_windup/strike, cut,
PoseSolver.solve()  pose_solver.gd:246-457                  technique_style, blade_hand)
   match fighter.state → _walk/_jump_pose/_attack/_block/_dodge/_blade_lock/_cast/HIT/STAGGERED/...
   sobreposições: esquiva segurada, Instinto, introdução (PoseTrack), finalização (FinisherMotion),
                  lâmina fora, cambalhota, recuo de choque
   ArmGeometry.constrain (IK de dois ossos, alcance)
        ▼
FighterView._process  fighter_view.gd:445-484
   _pose.blend_toward(_target, 1 - exp(-follow·dt))   follow = 60/s atacando, 16/s no resto; guarda copia direto
        ▼
FighterRig (Skeleton2D, peças) + DrawnBody (corpo desenhado mais próximo da pose, caminho B) + BladeView
```

- **Golpes de arco** (`_attack`, `:786-875`): preparação → ativo → recuperação com `CUT_WINDUP/CUT_STRIKE[move.cut]`, ângulos do `MoveData` e escalas da família (`windup_pull`, `strike_reach`, `wrist_lag`, `follow_through`, `recover_share`). A sincronização visual antecipa a soltura nos últimos 40% da preparação (`_visual_progress`, `:1498-1508`) sem antecipar a hitbox. Técnicas têm funções próprias por `technique_style` (`_dash_slash`, `_plunge`, `_technique`, `_shot`, `_holster_shot`, `_projected_cut`).
- **Continuidade da sequência:** o golpe seguinte começa na pose em que o anterior estava (`_track_attack`, `:1046-1057`). Qualidade real: o arco nunca salta para a guarda entre rápidos.
- **Guarda responsiva:** `GuardTracker` com mola de segunda ordem e previsão do golpe rival (ART_DIRECTION, "Guarda direcional").
- **Quadros-chave em dados** só existem em introduções (`IntroData`) e finalizações (`FinisherMotion`), ambos `PoseTrack` de `PoseKey` aplicados por `_stage` (`:484-517`).

#### E.2 Problemas
| # | Problema | Tipo | Evidência | Consequência |
| --- | --- | --- | --- | --- |
| E1 | Solver monolítico com condicionais por empunhadura, estado, corte e técnica | [M] | 1553 linhas, 127 `if/elif`, 20 `match`, 77 refs a empunhadura, 94 a `State.` | cada arma nova (híbrida, sabre pesado) mexe em dezenas de ramos; risco alto de regressão visual cruzada |
| E2 | Poses de reação globais (`HIT_GRIP`, `STUN_GRIP`, `STAGGERED` por constantes) iguais para todos e para qualquer golpe | [C] | `:20-23, 321-352` | um forte e um rápido "doem" igual; o golpe por trás e por cima também |
| E3 | Suavização fora do ataque: constante de ~62 ms (63%) e ~190 ms (95%) | [C] | `fighter_view.gd:12-13, 468-475` | esquiva e tranco aparecem atrasados e amortecidos; o pico do impacto some [H: confirmar em captura tick a tick] |
| E4 | Progresso visual usa a duração base do golpe; a simulação usa `recovery_cut` e o tempo de saque | [C] | `pose_solver.gd:1511-1520` × `attack_state.gd:41`, `fighter_state.gd:280-285` | Avanço com corte e Investida descendente (`recovery_on_hit`) saem do ataque com a recuperação visual pela metade; a mistura a 16/s esconde o salto [H] |
| E5 | ~60 constantes de pose no código | [C] | `pose_solver.gd:4-60` | não variam por estilo nem por arma sem editar código |
| E6 | Campos de pose no `MoveData` (`blade_angle_*`, `cut`, `blade_hand`, `technique_style`) | [C] | `move_data.gd:168-173` | o mesmo golpe não pode ter pose diferente em outra arma |
| E7 | Família decide postura, empunhadura, swing, acrobacia e pool de execuções ao mesmo tempo | [C] | `motion_family.gd` | não dá para combinar "postura do Esgrimista" com "lâmina dupla" |
| E8 | Empunhadura decidida em dois lugares: `MotionFamily.grip` e `WeaponData.kind`. `Grip.DUAL` nunca é lido; a lâmina dupla vem de `weapon.kind` (`_holds_two_blades`), e a Brasa (família de uma mão) recebe a lógica de duas lâminas pela arma | [C] | `pose_solver.gd:1319-1337` | a regra real já é "a arma decide as mãos": a família está sobrando nesse eixo |
| E9 | Fortes e fortes de avanço quase iguais em pose: todos os 19 fortes de avanço com −160/60 descendente; a maioria dos fortes −170/40 descendente | [M] | tabulação dos `.tres` | o golpe mais "comprometido" do jogo é o mais parecido entre personagens |
| E10 | `release_start` e `contact_swing` "por família" estão no padrão nas 9 famílias | [M] | `data/families/*.tres` | a sincronização por família documentada não é usada |
| E11 | ~113 leituras de `family.*` no solver, 14 no `GuardTracker` | [M] | grep | o perfil de família é o dado de animação central, e é grande (88 campos) |
| E12 | Relógio das finalizações em tempo de tela | [C] | `fighter_view.gd`, `finisher_player.gd` | ver G-F4 |

**Não encontrei:** animações duplicadas em arquivo (não há arquivos de animação), sobreposição de estados na simulação (o solver tem prioridade explícita), nem dependência por id de personagem no solver [M: grep vazio].

### F. Finalizações (diagnóstico)

#### F.1 Arquitetura atual [C]

**Decisão (simulação), em `MatchSimulation.kill` (`match_simulation.gd:329-357`):**
1. `Consequences.finisher_for`: só no K.O. decisivo com `rules.finishers`; vem do `PowerData.finisher`, senão do `MoveData.cinematic_finisher` do golpe (ou do projétil arremessado).
2. `Consequences.family_finisher` (`consequences.gd:49-63`): se o golpe é `HEAVY` ou `FORWARD_HEAVY` e `rules.fixed_finishers` está desligado, sorteia entre a finalização do golpe e o `finisher_pool` **da família de movimento do matador**, filtrado por `Finisher.fits(kind, arma da vítima)`. Semente: `seed*31 + tick*7 + round` (determinístico, igual no replay).
3. Correção redundante: se saiu `TWIN_BLADES` e a vítima não tem lâmina simples, vira `EXECUTION` (`match_simulation.gd:334`), a mesma regra do `fits`.
4. Posicionamento por listas no código: `DASH_THROUGH` e `passes_behind` (`WHIRL`, `PRECISE_SENTENCE`, `BEHIND`) põem o matador atrás; `is_staged` segura à frente (`execution_clearance`); `steps_back` (só `CROSSED_EXECUTION`) recua; `is_long` alonga o K.O. (`data/finisher.gd:6-27`).
5. Evento `DEATH` com `finisher`, `limb`, `from_front`.

**Execução (apresentação).** `FinisherDirector` e `BodySplit`, citados em ARCHITECTURE.md:228, **não existem** [C]: a implementação real é `FighterView` (lado de quem corta, `_start_cutter_pose`/`_update_cutter`, `fighter_view.gd:278-359`) + `FinisherPlayer` (lado da vítima, 438 linhas) + os dados `FinisherMotion`. Os dois recebem o mesmo `DEATH` no mesmo quadro, compartilham a mesma instância de `FinisherMotion` (cache por tipo e estilo) e cada um tem seu relógio, avançado pelo `delta` de tela. `FighterView._start_death` cria um `FinisherPlayer` (`fighter_view.gd:258-267`), que carrega `FinisherMotion.for_kind(kind, rival.finisher_style)` por **nome do enum → caminho** (`finisher_motion.gd:21-27`), com cache por `kind:estilo`. `FinisherMotion` estende `PoseTrack` (quadros-chave de pose do matador) e aponta para `FinisherReaction` (tempos de braço, perna, cabeça, ajoelhar, partir, cair, empurrar), `FinisherEffects` (rastros, furos, tiros) e `FinisherCue[]` (som por tempo). `FinisherStyle` escala tempo, inclinação, alcance, passo e giro de acento por personagem.

**Inventário:** 51 valores no enum; 41 arquivos em `data/finishers/`; 9 pools de família com 3 a 4 execuções cada; 7 estilos em `data/finisher_styles/`. As do pedido existem: desarme e execução (`EXECUTION`), tesoura (`SCISSORS`), estocada (`STAB`), duas lâminas (`TWIN_BLADES`).

#### F.2 O que funciona bem
- Separação movimento / reação / efeitos / som já é a certa e foi feita em dados [C].
- Decisão na simulação, desenho na apresentação; a opção "Finalizações" desliga só o desenho; o replay repete a mesma escolha [C].
- Cobertura de testes específica: 30 testes em `tests/simulation/test_finishers.gd`, incluindo "duas lâminas nunca contra arma não simples", sorteio igual com mesma semente, pool por família [C].

#### F.3 Limitações
| # | Problema | Evidência | Consequência |
| --- | --- | --- | --- |
| F1 | Compatibilidade **por família de movimento**, não por requisito | `consequences.gd:54` | um personagem novo só ganha execuções escolhendo uma família inteira de animação; a protagonista herda as da família do estilo copiado |
| F2 | Pools com **inteiros crus** do enum | `data/families/*.tres:7` | inserir um valor no meio do enum troca execuções sem erro; o teste `test_each_family_offers_exclusive_finishers...` só confere tamanho e encaixe |
| F3 | Requisito único (`TWIN_BLADES` × vítima `SINGLE`) e **duplicado** | `finisher.gd:26-27`, `match_simulation.gd:334` | não há como dizer "exige matador com duas mãos livres", "exige vítima no chão", "só pela frente" |
| F4 | Posicionamento em listas estáticas no código | `finisher.gd:5-23` | cada finalização nova edita enum + listas + recurso: três lugares |
| F5 | Seleção restrita a `HEAVY`/`FORWARD_HEAVY` | `consequences.gd:52` | rápidos, técnicas e habilidades fortes não variam |
| F6 | Sem entrada/saída/interrupção modeladas | `MatchSimulation` congela os dois no instante da morte e alonga o K.O. | não há risco: a finalização nunca é interrompida porque acontece depois do K.O. Isso é correto e deve continuar assim |
| F7 | Sincronização dos dois corpos implícita | `FinisherReaction` tem tempos absolutos; o matador segue `FinisherMotion.keys` | funciona porque os dois leem o mesmo relógio; quebra se um dos lados mudar de duração sem o outro [H] |

### G. Modo História (diagnóstico)

#### G.1 Como os estilos funcionam hoje [C]
- **Representação:** `CampaignData.styles: Array[StringName] = [guardian, shadow, heron, holster]` e, em paralelo, `style_keys = [STYLE_TECHNIQUE, STYLE_FURY, STYLE_FLIGHT, STYLE_HOLSTER]` (`data/story/campaign_data.gd:5,28,38`). Um estilo **é** o id de um `CharacterData` do elenco (o Coldre tem `data/characters/holster/`, fora do elenco).
- **Montagem:** `StoryCampaign.style_character()` carrega esse personagem; completa espaços vazios com `style_forward_fallback` (Estocada) e `style_air_fallback` (Investida descendente); no Coldre troca técnicas e habilidade pelas do Guardião (`holster_blade_source`) (`core/story_campaign.gd:361-383`). `protagonist()` duplica e sobrescreve atributos, cor, traje, poderes, nós comprados, blaster (`:440-477`).
- **O que o estilo decide:** tudo o que o personagem-base decide: sequência de rápidos, fortes, aéreos, traços (pulo na parede da Garça, Vigor no acerto da Sombra), família de movimento (pose e execuções), arma, IA não (a protagonista é humana).
- **Progressão:** árvore de Lâmina com nós `STYLE_FORWARD`, `STYLE_BACK`, `STYLE_AIR`, `STYLE_ABILITY` que **apontam para os espaços do personagem do estilo** (`data/story/story_tree_node.gd:20-32`), mais `TECHNIQUE` (Corte Projetado). Árvore de Blaster separada (`BLASTER_*`). Pontos de habilidade em `CampaignData`.
- **Desbloqueio:** os quatro estilos estão disponíveis na criação; não há desbloqueio de estilo.

#### G.2 Limitações
| # | Problema | Evidência |
| --- | --- | --- |
| G1 | Estilo = cópia de um personagem: impossível ter "Técnica com duas lâminas" ou "Fúria com haste" sem criar outro personagem | `story_campaign.gd:361-373` |
| G2 | Arrays paralelos `styles`/`style_keys` | `campaign_data.gd:28,38` |
| G3 | Estilo de blaster por id (`== &"holster"`) e fonte de técnicas fixa (`holster_blade_source`) | `story_campaign.gd:377,387` |
| G4 | Técnicas da árvore são os 3 espaços do personagem; não há técnicas exclusivas do estilo além do Corte Projetado | `story_tree_node.gd:20-28` |
| G5 | Cada estilo novo exige **corpo desenhado** para a protagonista (o corpo do estilo cortado no pescoço, ROADMAP:25). O custo real de um estilo novo é arte, não código | ROADMAP, task 45 |
| G6 | Diferença entre estilos vem em grande parte de traços numéricos e de habilidade; a gramática de golpe é a mesma (rápidos em linha, forte, técnica por direção) | `CharacterData` "Traits" |

## 4. Escopo aprovado

**Aprovado pelo autor como direção (avaliação de 12/11/2026, PC.0):**
- separar arma, estilo de combate e família de movimento, e resolvê-los numa configuração coerente do personagem;
- preservar o solver procedural onde ele já funciona;
- organizar poses por arma;
- tornar as finalizações declarativas, com requisitos e pools próprios;
- preservar a simulação determinística de 60 Hz, a máquina de estados e a arquitetura de simulação;
- expandir os estilos da História gradualmente, uma mudança de gameplay por vez.

Não é preciso reconstruir o combate para melhorar sua organização e variedade. A tabela abaixo detalha as decisões tomadas (diretrizes do autor e revisões técnicas desta consolidação). As pendentes estão na seção 13 e em PC.8.

| # | Assunto | Decisão |
|---|---|---|
| 1 | Núcleo | `MatchSimulation`, `FighterState`, ordem do tick, máquina de estados, resolvedores, snapshot e 60 Hz determinísticos preservados; nada de componentes de nó nem framework genérico |
| 2 | Simulações | as três separadas (`MatchSimulation`, `BlasterOpsSimulation`/`InfiltrationSimulation`, `SpaceSimulation`); Infiltração, Incursão e Naves sem mudança de gameplay; `CombatConfig` lido pelas Operações congelado |
| 3 | Famílias | as 9 `MotionFamily` ficam como perfis de animação; sem camada Tanque/Ágil/Equilibrado |
| 4 | Eixos | arma, estilo de combate, perfil de animação e identidade do personagem, independentes e **resolvidos no carregamento** num `CharacterData` plano; o recurso de origem nunca é alterado |
| 5 | `MotionFamily` | vira perfil de animação aos poucos; `finisher_pool` e `grip` saem (02-F1, 02-F5, 02-F10) |
| 6 | Classe pesada | não criar `HEAVY` (D.3); arma pesada (geometria), estilo Pesado (comportamento) e golpe pesado (tipo de ataque) separados |
| 7 | Pools de finalização | `FinisherPool` com ids estáveis; padrão no estilo, sobrescrita no personagem; na migração, cada personagem aponta o pool da sua família atual |
| 8 | Requisitos de finalização | tipados (arma, sidearm, mãos livres, vítima, golpe, lado, `victim_stance`); sem tags livres |
| 9 | `victim_stance` | substitui `victim_airborne` e `victim_grounded`; `ANY` por padrão |
| 10 | Mãos livres | derivado da arma (C2), nunca guardado; preserva Haste e "Duas lâminas" |
| 11 | `Finisher.Kind` | adaptador até a 02-F10 |
| 12 | Relógio das finalizações | apresentação escalada pelo `TickRunner` (câmera lenta e replay), não ticks |
| 13 | Estilo selecionável | só pela História; o elenco mantém identidade fixa |
| 14 | Matriz arma × estilo | revisada (D.5); referência, não obrigação; "?" exige avaliação antes de uso |
| 15 | Assinatura por camada | não obrigatória (D.4) |
| 16 | Passivas da História | sobrescritas tipadas; sem `CombatModifier` por nome de campo |
| 17 | Habilidades | três níveis mantidos (`AbilityData`, técnicas como `MoveData`, `PowerData`); sem framework genérico |
| 18 | Ritmo | matriz idêntica até a 02-F8; cada item da 02-F9 isolado, com nova linha de base aprovada |
| 19 | Limites de jogo | sem juggles, alto/baixo, barra de postura ou chip; cancelamento só em acerto e só para estilos ágeis (avaliado na 02-F9) |
| 20 | Alcance | `MoveData.reach`; o comprimento da lâmina não entra na hitbox |
| 21 | Hitstop e knockback | valores da simulação, inalterados fora de um item aprovado da 02-F9 |
| 22 | Ouro | serialização canônica comparada por texto; `hash(capture())` só dentro do mesmo processo |
| 23 | Exibições | re-roteirizadas na mesma etapa do item da 02-F9 que as quebra |

## 5. Arquitetura e contratos

Os contratos C1–C5 estão em PC.3. Esta seção reúne a arquitetura de combate proposta pela auditoria, já revisada: eixos de dados e matriz (D.3–D.5), animação (E.3), finalizações (F.4), História (G.3) e arquitetura técnica (H). As fases que a implementam estão na seção 6.

### D. Arquitetura de personagens (proposta)

#### D.3 Proposta: três eixos independentes + identidade [R]

```
CharacterData (identidade)          atributos, traços, habilidade, golpes-assinatura, finalização-assinatura,
   │                                intro, cores, trajes, IA, poderes, sobrescritas individuais
   ├── weapon: WeaponData           classe (SINGLE, DUAL, LANCE, STAFF), mãos da empunhadura (1/2), lâminas,
   │                                geometria, sidearm; "mãos livres" é derivado (C2)
   ├── combat_style: CombatStyleData   comportamento: sequência base, fortes, aéreos, técnicas padrão,
   │                                cadência, rotas, cancelamentos, defesa, pool de finalizações padrão, viés de IA
   └── family: MotionFamily         perfil de animação (como hoje; `finisher_pool` e `grip` saem aos poucos)
```

- **Arma** decide: mãos da empunhadura, segunda lâmina, compatibilidade de finalização (requisito), perfil de pose da arma (plano 01, C2), som. Não decide o estilo sozinha.
- **Estilo de luta** decide comportamento de jogo: a sequência e suas rotas, a cadência (tempos), os cancelamentos permitidos, a variante defensiva, o pool de finalizações **padrão**, o viés de IA. Um personagem tem **um estilo principal**; o que o diferencia de outros do mesmo estilo são traços, habilidade, golpes próprios e sobrescritas definidas (D.4), nunca a soma de dois `CombatStyleData`.
- **Revisão (classe pesada):** `HEAVY` saiu da lista. Conferência dos 19 `CharacterData` [C]: só quatro classes em uso (SINGLE em 15; DUAL em Vespa e Brasa; LANCE na Haste; STAFF no Ceifador). Lâmina larga é geometria: `blade_width` 1,35 na Sombra Desperta e no Bastião, 1,8 na Forja, todos SINGLE de duas mãos, em famílias diferentes (aggressor e colossus). Nenhum comportamento atual depende de uma classe "pesada"; a "Execução por cima" vem do golpe do Colosso, não da arma. **Decisão [R]:** não criar `WeaponData.Kind.HEAVY` nesta evolução. Arma pesada (geometria), estilo Pesado (comportamento) e golpe pesado (`MoveData.Kind.HEAVY`, tipo de ataque) continuam conceitos separados. Reavaliar só se surgir uma arma com regra própria (ex.: duas mãos obrigatórias).
- **Pool de finalizações sem quebrar o atual:** os pools de hoje são temáticos por família (ART_DIRECTION, "Execuções de família": quatro por família, com a personalidade dela), e os cinco estilos cortam as famílias (ex.: Espelho é fencer e Brasa é striker, ambos Defensivos). Por isso o pool vira recurso próprio (`FinisherPool`, ids estáveis); o estilo aponta um pool **padrão**, e o personagem pode apontar outro. Na migração, cada personagem do elenco aponta o pool da sua família atual, e a tabela de ouro prova que nada mudou.
- **Estilos como pacotes de comportamento** (os cinco do pedido têm correspondente atual). A coluna da direita são **candidatos** para a 02-F9; nenhum entra sem justificativa, teste e aprovação:

| Estilo | Já existe como | Diferença real de comportamento proposta (sem violar DESIGN) |
| --- | --- | --- |
| Técnico | Guardião, Soberano, Haste, Eco, Versáteis | parry mais largo; rápido → forte só após parry; recuperação curta em golpe bloqueado |
| Agressivo | Sombra, Sombra Desperta, Vespa | sequência +1; rápidos mais rápidos e mais caros; Vigor no acerto |
| Defensivo | Espelho, Brasa (resposta) | postura de resposta, guarda que anda, contra-ataque também após parry comum de forte |
| Acrobático | Garça, Ceifador | cancelar a recuperação **em acerto** numa esquiva curta; pulo na parede; aéreos extras |
| Pesado | Bastião, Forja | armadura na preparação do forte; forte de carga; quebra de guarda; base que não recua no bloqueio |

- **Família como classificação secundária:** continua existindo como **perfil de animação** (o "jeito do corpo") e como rótulo de organização na galeria e no editor.
  - Vantagens: não perde nada do trabalho de pose aprovado; o autor continua pensando em "famílias"; a migração é por adaptação.
  - Desvantagens: três recursos por personagem em vez de um; risco de combinações incoerentes (ex.: perfil Colosso com arma DUAL), que a matriz D.5 e um teste de validação precisam barrar.
- **Ordem de resolução** (carregamento, nunca no tick): padrão do estilo → ajuste da arma → sobrescrita do personagem. O resultado é o mesmo `CharacterData` plano de hoje (H.2).

#### D.4 Identidade individual [R]
O que já individualiza [C]: traço, habilidade, tamanho da sequência, alcance, golpe-assinatura de finalização (Corsária, Lince, Garça, Ceifador), `FinisherStyle`, introdução, cabo, `lock_style` (Soberano). O que hoje é igual para todos: cadência, poses de forte, reações, defesa básica.

**Revisão (regra substituída por diretriz do autor):** a proposta "toda personagem tem pelo menos uma assinatura em cada camada" saiu. Não se exige de todo personagem golpe exclusivo em todos os espaços, animação exclusiva por golpe, finalização própria em todas as categorias, variante para todas as armas nem mecânica compartilhada reimplementada.

A identidade vem da **combinação** de arma, estilo principal, traços, habilidade, animações características e algumas técnicas exclusivas. Conteúdo exclusivo entra quando há ganho real de identidade, e o que já funciona é reaproveitado. Mecanismo: o estilo dá o padrão e o personagem sobrescreve só o que o define (campos não vazios do `CharacterData`, D.3/H.3).

#### D.5 Matriz de compatibilidade (revisada)

**Revisão.** A matriz da auditoria tinha quatro inconsistências, corrigidas aqui: (1) a Sombra Desperta aparecia como "simples, 2 mãos" numa tabela e "pesada" em outra; nos dados ela é SINGLE de duas mãos com `blade_width` 1,35, igual ao Bastião; (2) a linha "Pesada" tratava geometria como classe de arma (D.3, sem `HEAVY`); (3) a Vespa tinha dois estilos; (4) vários ✗ e ◐ não tinham motivo. A matriz é **referência de compatibilidade, não lista de conteúdo a produzir** (escopo excluído 6). Ela vira fonte oficial de configuração na 02-F5b, como teste de dados.

**Legenda:** ✓ compatível (existe no elenco, com recursos atuais) · ◐ compatível com poses, golpes ou finalizações específicos (conteúdo novo) · ✗ incompatível (motivo na nota) · ? não avaliada.

| Arma \ Estilo | Técnico | Agressivo | Defensivo | Acrobático | Pesado |
| --- | --- | --- | --- | --- | --- |
| Simples, 2 mãos (inclui lâmina larga) | ✓ Guardião, Ancião, Predestinado, Coldre | ✓ Sombra, Sombra Desperta | ? | ✓ Garça | ✓ Bastião, Forja |
| Simples, 1 mão (mão livre) | ✓ Soberano, Eco | ? | ✓ Espelho | ? | ✗ (a) |
| Simples, 1 mão + sidearm (blaster ou emissor) | ✓ Corsária, Lince | ? | ? | ? | ✗ (a) |
| Duas lâminas (simétricas ou longa + curta) | ? | ✓ Vespa | ✓ Brasa | ◐ (b) | ✗ (c) |
| Bastão (lâmina dupla) | ? | ? | ? | ✓ Ceifador | ? |
| Haste | ✓ Haste | ? | ? | ? | ? |

- (a) A identidade do Pesado é golpe de duas mãos ("Colosso: duas mãos sempre", ART_DIRECTION); uma mão contradiz a base do estilo.
- (b) As poses acrobáticas da Vespa existem no perfil `wasp` (dash aéreo, parafuso no pulo duplo), mas o pacote de regras do Acrobático (cancelamento em acerto, pulo na parede) teria de ser montado e validado para duas lâminas.
- (c) Duas lâminas leves em mãos separadas contradizem o golpe pesado de duas mãos.
- **Duas lâminas cobre dois desenhos:** a Vespa (64 + 58 u, alterna as lâminas) e a Brasa (88 + 34 u, longa invertida para punir, curta para aparar). A diferença física já está na geometria (`second_blade_length`); a diferença de uso (qual lâmina apara) é do perfil de animação e do estilo. Não se cria uma classe nova.
- **Haste:** segura com as duas mãos em qualquer família (`pose_solver.gd`, regra pela arma). Para os requisitos de finalização, tem uma mão livre (C2): a coreografia pode soltar uma mão.

**Finalização × requisito** (reproduz quem usa cada uma hoje, [C] tabulação dos `cinematic_finisher` em `data/characters/*/*.tres` e `data/techniques/*.tres`)

| Finalização | Quem corta hoje | Arma exigida (02-F4a) | Mãos livres (C2) | Arma da vítima | Golpe | Encenação |
| --- | --- | --- | --- | --- | --- | --- |
| Desarme e execução (`EXECUTION`) | forte de avanço de 14 personagens | qualquer | — | qualquer | forte de avanço | `HOLD_FRONT` |
| Duas lâminas (`TWIN_BLADES`) | forte de Guardião, Ancião, Predestinado (e Eclipse), Coldre, Sombra, Sombra Desperta, Eco, Espelho, Soberano, Garça; forte e forte em sequência da Haste | SINGLE ou LANCE | ≥ 1 | **SINGLE** | forte, forte em sequência | `HOLD_FRONT`, K.O. longo |
| Tesoura (`SCISSORS`) | forte, forte em sequência e forte de avanço da Vespa; forte da Brasa | DUAL | — | qualquer | fortes | `HOLD_FRONT` |
| Estocada (`STAB`) | forte de avanço de Espelho, Soberano e Haste | SINGLE de 1 mão ou LANCE | — | qualquer | forte de avanço | `HOLD_FRONT` |
| Execução por cima (`OVERHEAD`) | forte de Bastião e Forja | SINGLE de 2 mãos | — | qualquer | forte | `HOLD_FRONT` |
| Giro duplo (`DOUBLE_ROTATION`) | forte do Ceifador | STAFF | — | qualquer | forte | `HOLD_FRONT` |
| Giro (`WHIRL`) | forte de avanço da Garça | SINGLE | — | qualquer | forte de avanço | `PASS_BEHIND` |
| Execução cruzada (`CROSSED_EXECUTION`) | forte da Corsária | SINGLE + `BLASTER` | — | qualquer | forte | `STEP_BACK`, K.O. longo |
| Sentença precisa (`PRECISE_SENTENCE`) | forte do Lince | SINGLE + `HILT_EMITTER` | — | qualquer | forte | `PASS_BEHIND`, K.O. longo |
| Execuções de família (`GUARDIAN_*` … `VERSATILE_*`) | sorteio no forte e no forte de avanço, pool da família | as classes dos membros atuais (ex.: `STRIKER_*` aceita SINGLE e DUAL; `FENCER_*`, SINGLE e LANCE; `WASP_*`, DUAL; `REAPER_*`, STAFF) | — | qualquer | forte, forte de avanço | listas atuais (`BEHIND` etc.) |

Na 02-F4a os requisitos replicam exatamente esta tabela e a tabela de ouro prova a igualdade. Ampliar uma coluna (ex.: Execução por cima com outra arma) é conteúdo novo (02-F4c), com aprovação.

**Personagem × eixo** (proposta **pendente de aprovação, D3**; não muda comportamento: o estilo principal só passa a valer como padrão na 02-F5b, e os valores atuais de cada personagem continuam como sobrescritas)

| Personagem | Arma | Estilo principal | Perfil de animação | O que o diferencia no estilo |
| --- | --- | --- | --- | --- |
| Guardião, Ancião, Predestinado (e Eclipse) | simples, 2 mãos | Técnico | guardian | Contraguarda / Salto e pulo na parede / Passo-reflexo |
| Coldre (só História) | simples, 2 mãos + `HOLSTER` | Técnico | guardian | saque e técnicas de disparo |
| Sombra | simples, 2 mãos | Agressivo | aggressor | Ímpeto, Vigor no acerto |
| Sombra Desperta | simples, 2 mãos, lâmina larga (1,35) | Agressivo | aggressor | Ímpeto, chefe |
| Bastião, Forja | simples, 2 mãos, lâmina larga (1,35) e muito larga (1,8) | Pesado | colossus | Marreta, guarda que anda / carga |
| Espelho | simples, 1 mão | Defensivo | fencer | Postura de Espera, janelas 0,26/0,12 |
| Soberano | simples, 1 mão | Técnico | fencer | Investida, disputa por Fluxo |
| Haste | haste, 2 mãos | Técnico | fencer | Investida, ponto doce, alcance |
| Eco | simples, 1 mão | Técnico | striker | finta (traço) |
| Brasa | duas lâminas, longa + curta | Defensivo | striker | Brasa Viva (postura de resposta) |
| Garça | simples, 2 mãos | Acrobático | dancer | Voo, pulo na parede |
| Vespa | duas lâminas | Agressivo | wasp | sequência de 4, forte em sequência; o lado acrobático (dash aéreo barato) é traço individual |
| Ceifador | bastão | Acrobático | reaper | Roda Dupla |
| Corsária, Lince | simples, 1 mão + sidearm | Técnico | versatile | disparos (blaster / emissor no cabo) |

Vespa como Agressiva [R]: o rótulo do autor é "Velocidade, duas lâminas" (`STYLE_WASP`), e o núcleo do jogo dela é pressão (maior sequência do elenco, forte em sequência). Eco como Técnico e Brasa como Defensiva seguem os rótulos "Trapaceira, fintas" e "Resposta, leitura", cujo comportamento vem de traço e habilidade. A classificação inteira é a decisão D3 (PC.8), necessária no início da 02-F5b.

### E. Animações (proposta)

#### E.3 Recomendação [R]
**Manter o solver procedural.** Ele é o que garante "a animação obedece à simulação" (ART_DIRECTION, Princípios) e a guarda contínua; trocar por `AnimationPlayer` ou quadros perderia isso e multiplicaria arte (decisão já registrada contra sprites quadro a quadro). Evoluir em três passos:
1. **Perfil de arma na pose** (`WeaponPoseProfile`, por `WeaponData.Kind`/mãos): empunhadura, espaçamento das mãos, segunda lâmina, guarda contra forte e contra rápido. Extrair os ramos de `_holds_two_blades`, `_place_second_blade`, `_strike_with_*`, `_guard_with_off`, `_cross_guard_blades` para estratégias por arma (`RefCounted` sem estado de simulação), escolhidas uma vez em `setup()`. Reduz os 77 ramos a uma escolha.
2. **Trilha de pose opcional por golpe** (`MoveData.pose_track: PoseTrack`, ou melhor no recurso de pose do estilo, H.3): quando existe, `_attack` usa `_stage` como já faz em finalizações, re-tempado para `startup/active/recovery` do golpe. Serve para golpes-assinatura (tesoura, giro da Garça, desengajamento) sem mexer no caso geral.
3. **Perfil de reação** (`ReactionProfile` no perfil de animação): pose de `HIT` por força (`event.heavy`), por direção do corte (`move.cut`) e por frente/costas; recuo maior no forte; `STAGGERED` e `STUNNED` com variação por família. Os dados já chegam no evento (`CombatEvent.heavy`, `move`).
4. Mover `ATTACK_FOLLOW`/`POSE_FOLLOW` para `EffectsConfig` e testar seguir mais rápido na entrada de `DODGING` e `HIT` (ou copiar direto no primeiro tick, como a guarda já faz). Só apresentação.
5. Calcular o progresso visual com as durações reais do lutador (`fighter.move_startup_ticks()`, `recovery_cut`).

Nada disso muda a simulação; a matriz deve ficar idêntica em todos os passos.

**Revisão (dependências visuais e cobertura de quadros):**
- Os passos 4 e 5 não dependem da anatomia e entram cedo (02-F2b), depois da regra de seleção de quadro (03-F11b).
- O passo 1 (estratégias por arma) só começa depois do modelo de braço aprovado e dos pontos de empunhadura do contrato C2 (01-F6), com camadas estabilizadas (03-F2). Estratégia de empunhadura com coordenada provisória está proibida.
- O passo 3 (reações) esbarra na cobertura de quadros: cada personagem tem **um** quadro `hit` (12 quadros, [C] `assets/characters/*_drawn/body_frames.tres`). Uma reação nova que se afaste mais que `match_limit` desse quadro volta ao manequim. A 02-F7 ou fica dentro desse limite, ou pede quadros novos aprovados, personagem por personagem.
- `PoseTrack` só para o que pede controle artístico (golpes-assinatura e finalizações). O solver continua respondendo à simulação, e nada é trocado por quadros-chave em massa.

### F. Finalizações (proposta)

#### F.4 Melhorias recomendadas (revisadas) [R]
- **Requisitos e encenação em dados**, num recurso próprio (`FinisherRequirements`) referenciado pela finalização (`FinisherMotion` continua sendo carregado como hoje; nada é renomeado na primeira migração):
  - `killer_weapons` (classes de `WeaponData`), `killer_sidearms` (quando a coreografia usa o sidearm), `killer_free_hands` (mínimo de mãos livres, **derivado da arma pelo contrato C2**, nunca guardado no personagem), `victim_weapons`, `move_kinds` (tipos de `MoveData`), `approach` (frente, costas, qualquer) e `victim_stance`.
  - **`victim_stance` unifica os conceitos de estado da vítima** que a auditoria escrevia de dois jeitos (`victim_airborne` em F.4 e `victim_grounded` em H.5): um único enum `ANY`, `GROUNDED`, `AIRBORNE`, com `ANY` como padrão. Na primeira migração todas as finalizações ficam em `ANY`, porque hoje nenhuma filtra pelo estado da vítima.
  - `staging` (`HOLD_FRONT`, `PASS_BEHIND`, `STEP_BACK`, `DASH_THROUGH`, `NONE`) e `long_ko` (bool), substituindo `STAGED`, `BEHIND`, `steps_back`, `passes_behind` e `is_long` (`data/finisher.gd`).
  - Sem campo `tags` livre: as restrições de família (ex.: execuções do Agressor) são expressas pelos requisitos de arma e pelo pool em que a finalização está, não por texto.
- **Mãos livres** (C2): 2 − mãos ocupadas por lâminas (DUAL 2; as outras 1) − 1 se o sidearm é blaster na mão. Lâmina simples de qualquer largura e empunhadura, haste e bastão = 1; Corsária e DUAL = 0. A empunhadura de duas mãos do Guardião não ocupa a segunda mão para requisito, porque a coreografia pode soltá-la. É isso que hoje permite "Duas lâminas" na Haste e na Sombra Desperta.
- **Pools** passam a ser `FinisherPool` (recurso com lista de ids estáveis `StringName`, iguais ao nome atual em minúsculas, ex.: `&"guardian_disarm"`; nunca inteiros). Primeiro ficam no `CharacterData` (cada personagem aponta o pool da sua família, 02-F1b); depois o `CombatStyleData` passa a dar o pool padrão (02-F5). A família continua dando o "jeito" (`FinisherStyle`) e o conjunto de poses; a simulação deixa de ler `MotionFamily`.
- `FinisherCatalog` (um `.tres`) lista todas as finalizações com id estável; a simulação filtra por requisitos, **ordena por id** e sorteia com a mesma fórmula de semente. Determinismo preservado; a seleção da primeira migração é idêntica à atual (tabela de ouro).
- `Finisher.Kind` fica como **adaptador** enquanto houver leitor (galeria, `FinisherPlayer`, `FinisherMotion.for_kind`, testes). Sai só na 02-F10, quando busca e testes provarem que ninguém mais o lê.

### G. Modo História (proposta)

#### G.3 Expansão recomendada (revisada) [R]
- **`StoryStyleData` não é sinônimo de `CombatStyleData`.** O estilo da História é um pacote de experiência e progressão da protagonista; o estilo de combate descreve só o comportamento de luta. Um `StoryStyleData` **combina**: `id`, `name_key`, `combat_style` (H.3), `weapon` (`WeaponData`), `family` (perfil de animação), `body_art` (corpo desenhado da protagonista), configuração de técnicas (`blade_tree` próprio, técnicas por espaço), `uses_blaster`, `starting_blaster` e as habilidades e passivas específicas como **sobrescritas tipadas** aplicadas na resolução (H.6), não como modificadores genéricos por nome de campo.
- **Saves:** `CampaignData.styles` vira `Array[StoryStyleData]`, e o save continua guardando o índice inteiro (`core/story_campaign.gd:580`, lido com `clampi` em `:594`). A ordem atual (Técnica 0, Fúria 1, Voo 2, Coldre 3) é congelada: estilo novo só entra no fim da lista, e um teste falha se a ordem dos quatro mudar.
- **Os estilos novos da tabela abaixo são candidatos, não compromissos.** Cada um entra sozinho (02-F8c) com identidade de jogo clara, compatibilidade de arma (D.5), perfil de animação, técnicas, corpo visual próprio aprovado (pipeline e plano 01) e validação do autor. Nenhum é criado automaticamente.
- **Cada estilo precisa de identidade de jogo clara, uma por linha:**

| Estilo proposto | Arma | O que muda de verdade | Reaproveita |
| --- | --- | --- | --- |
| Técnica (existe) | lâmina simples, 2 mãos | parry mais largo, contraguarda | Guardião |
| Fúria (existe) | lâmina simples | Vigor no acerto, sequência de 3 | Sombra |
| Voo (existe) | lâmina simples | pulo na parede, aéreos | Garça |
| Coldre (existe) | lâmina 2 mãos + blaster | saque e técnicas de disparo | Guardião + Arsenal |
| **Par** (novo) | duas lâminas | sequência longa de dano baixo, forte em sequência, defesa alternada | Vespa (golpes, poses, tesoura) |
| **Haste** (novo) | lâmina em haste | alcance e ponto doce, investida | Haste/Soberano |
| **Bastão** (novo) | lâmina dupla | golpe que acerta atrás, giro duplo | Ceifador |
| **Colosso** (novo) | lâmina simples larga, 2 mãos | armadura, carga, quebra de guarda | Bastião/Forja |

  Todos já existem como golpes, poses, finalizações e traços no elenco: o código novo é só a composição (H). O custo dominante é o corpo desenhado da protagonista para cada nova arma.
- **Técnicas desbloqueáveis por estilo** (árvore de 5 nós por estilo, como hoje), **passivas** como sobrescritas tipadas (H.6) e **variações de finalização** pelo pool do estilo. Evitar "estilos" que só mudam números: cada um precisa de pelo menos uma regra de jogo própria (traço, habilidade ou rota de sequência).
- Não criar árvore cruzada entre estilos: troca de estilo só na criação (como hoje) evita combinações de save difíceis de manter.

### H. Arquitetura técnica recomendada

#### H.1 Princípio: compor nos dados, manter o núcleo
A simulação já tem a forma certa (tick fixo, resolvedores estáticos, estados pequenos, eventos, snapshot). **Não há ganho em reescrevê-la nem em trocar por componentes de nó.** O que precisa mudar é a forma como o `CharacterData` é **montado** antes de chegar à simulação, como a finalização é **escolhida** e como a pose é **organizada** por arma. Por isso a recomendação é:

1. **Composição por `Resource`**, resolvida **uma vez no carregamento** num `CharacterData` plano (o formato que `FighterState`, resolvedores e IA já leem).
2. **Herança só onde já existe** (`StateLogic`, `FinisherMotion extends PoseTrack`). Nada de hierarquia de personagens.
3. **Contratos por dados**: requisitos declarativos (finalização), máscaras de ação (cancelamentos, já usadas em `ActionStarter.try_buffered`), perfis (pose, reação).
4. **Estratégias sem estado** na apresentação (pose por arma), escolhidas em `setup()`, nunca por quadro.
5. Máquina de estados atual mantida; nenhum estado novo é necessário para as propostas até a 02-F9.

#### H.2 Responsabilidades

| Fica compartilhado (um só lugar) | Fica independente (por recurso) |
| --- | --- |
| `MatchSimulation`, ordem do tick, `StateLogic`, resolvedores, `CombatEvent`, snapshot | `WeaponData` (classe, mãos, geometria, sidearm) |
| `CombatConfig` (ritmo global, hitstop, janelas base) | `CombatStyleData` (golpes base, rotas, cancelamentos, defesa, pool de execuções, viés de IA) |
| Escada de defesa do `HitResolver` (prioridade é regra do jogo) | `MotionFamily` como perfil de animação (sem regra) |
| `PoseSolver` (casos gerais, IK, guarda responsiva) | `WeaponPoseStrategy` (mãos, segunda lâmina, guarda por arma) |
| `FinisherPlayer` e o motor de `PoseTrack` | `FinisherMotion` + requisitos + encenação |
| `EffectsDirector`, `DuelAudio` | receitas e sons por evento e força |
| `AbilityData` (5 tipos), `PowerData` (enum + `match`) | traço, habilidade, assinaturas do personagem |

#### H.3 Como o personagem combina arma e estilo (exemplo conceitual, não implementar)

```
# data/styles/technical.tres            (CombatStyleData)
id = &"technical"
light_chain = [guardian_light_1, guardian_light_2]     # golpes reaproveitados, por referência
heavy = guardian_heavy ; forward_heavy = guardian_forward_heavy
aerial_light = common/aerial_light ; aerial_heavy = common/aerial_heavy
traits = StyleTraits { parry_window = 0.0, block_walk_ratio = 0.0, ... }   # 0 = usar o global
finisher_pool = data/finisher_pools/guardian.tres     # FinisherPool: ids estáveis, nunca inteiros
ai_profile = technical_ai.tres
variants = [ StyleVariant { weapon_class = DUAL, light_chain = [...], heavy = ... } ]  # só quando uma combinação ◐ for aprovada

# data/characters/elder/elder.tres      (CharacterData)
combat_style = technical.tres
weapon = elder_weapon (SINGLE, 2 mãos)
family = guardian.tres                  # perfil de animação
light_chain = [elder_light_1, elder_light_2, elder_light_3]   # sobrescreve: assinatura
ability = elder_leap ; wall_jump = true
```

**Resolução** (`CharacterResolver.resolve(data) -> CharacterData`, função estática pura):
`estilo` → `variante do estilo para a classe da arma` → `campos não vazios do personagem` → `sobrescritas do estilo da História` (só para a protagonista). Roda **no carregamento ou na preparação da partida**, nunca por tick: em `DuelSetup`/`DuelMode.character`/`StoryCampaign.protagonist` (ou no início de `FighterState.setup`, para cobrir testes e ferramentas). Sem custo por tick, sem efeito no determinismo, sem mudança na IA (que lê os mesmos espaços). Um `CharacterData` sem `combat_style` resolve para ele mesmo, e é assim que a migração começa.

Cuidados [C]: `CharacterData` e `MoveData` são compartilhados entre os dois lutadores e entre partidas; a resolução **nunca** pode alterar o recurso de origem (duplicar só o `CharacterData` de saída; golpes por referência). `AbilityData._stance_move` é um cache mutável num recurso compartilhado (`ability_data.gd:35-51`): manter como está, sem depender dele por personagem.

#### H.4 Como as animações são selecionadas
```
PoseSolver.setup(data)
  family    = data.family                         # perfil de corpo (postura, swing, guarda, acrobacia)
  weapon_pose = WeaponPoseStrategies.for(data.weapon)   # SINGLE_1H, SINGLE_2H, DUAL, STAFF, LANCE; lê o WeaponPoseProfile (C2)
  reactions = data.family.reactions ?? default    # HIT por força/direção, STAGGERED, STUNNED
solve():
  estado → caso geral (como hoje)
  golpe com pose_track → _stage(track re-tempada pelas fases do golpe)
  golpe sem pose_track → _attack (corte, ângulos) + weapon_pose (mãos, segunda lâmina)
```
O golpe diz **o quê** (corte, ângulos, mão), a arma diz **com o quê** (mãos, lâminas), a família diz **com que corpo**. Combinação incoerente (perfil × arma) é barrada por teste de validação da matriz D.5, não por código no solver.

#### H.5 Como as finalizações verificam compatibilidade
```
FinisherMotion (por arquivo)  + requirements: FinisherRequirements
    killer_weapons, killer_sidearms, killer_free_hands (derivado, C2), victim_weapons, move_kinds, approach,
    victim_stance (ANY | GROUNDED | AIRBORNE)
  + staging (HOLD_FRONT | PASS_BEHIND | STEP_BACK | DASH_THROUGH | NONE), long_ko
FinisherCatalog (um .tres)   lista ordenada por id estável
Consequences.finisher_for(...)        # mesma assinatura
  base   = power.finisher | move.cinematic_finisher
  pool   = resolved.finisher_pool (do personagem ou, se vazio, do estilo) filtrado por requirements.accepts(killer, victim, move, from_front)
  escolha = pool[posmod(seed*31 + tick*7 + round, n)]    # mesma fórmula, determinismo igual
MatchSimulation.kill → staging lido do recurso (substitui STAGED/BEHIND/steps_back/is_long)
```
A simulação passa a ler **só dados de jogo** (requisitos, encenação); a apresentação continua com `FinisherMotion` + `FinisherStyle`. Uma finalização nova = um `.tres` + uma linha no catálogo, sem tocar no enum (depois da fase de limpeza).

#### H.6 Como as habilidades se organizam
- **Manter** os três níveis atuais: `AbilityData` (habilidade do personagem, 5 tipos), técnicas como `MoveData` de tipo `TECHNIQUE`, `PowerData` (Fluxo, enum + `match`). Isso já evita duplicação: 19 personagens usam 5 tipos de habilidade e 15 técnicas compartilhadas.
- **Não criar** um framework genérico de habilidades agora: o custo seria reescrever `PowerEffects`, `FlowStatuses` e o snapshot sem ganho de jogo.
- Dois cuidados [R]: (1) a postura de resposta e a carga hoje supõem que vêm da `character.ability` (`hit_resolver.gd:75-87`, `attack_state.gd:129-138`); **só** mudar essa origem quando um estilo concreto precisar de postura ou carga como técnica (02-F8c ou 02-F9), sem abstração nova antes disso; (2) **não agrupar** campos de status de `FighterState` em objetos aninhados: `capture()` reflete variáveis de script e guarda referências (`fighter_state.gd:417-433`); um objeto aninhado quebraria o snapshot sem um `capture` próprio.
- **Revisão:** passivas da História **não** viram modificadores genéricos por nome de campo (`CombatModifier { field, op, value }` saiu): seriam reflexão sem tipo e um começo de framework genérico. Ficam como **sobrescritas tipadas** do `StoryStyleData`, aplicadas na resolução, nunca por tick, nos mesmos campos que o `CharacterData` já tem. O −10% de lâmina do Coldre já é assim (`blade_damage_multiplier = 0.9`). Passiva que precise de campo novo entra com o estilo que a usa.
- Reuso entre modos: o padrão `BlasterOpsPowerData` (adaptar `PowerData` ao plano superior) continua o certo. As Operações não recebem diferenças por estilo nesta evolução.

#### H.7 Como os modos reutilizam
- **Duelo:** todos os modos passam por `DuelMode`/`DuelSetup`; a resolução entra ali, uma vez. Exibição e Caçada recebem `CharacterData` já resolvido. Mover a troca de fase da Caçada para dentro da simulação foi **adiado** (fora desta evolução): é uma refatoração que não serve aos objetivos atuais e o comportamento já é determinístico.
- **Operações:** continuam com núcleo próprio e **sem mudança de gameplay**; as janelas de parry seguem globais (seção 4). **Restrição cruzada [C]:** Infiltração e Incursão leem `parry_window`, `parry_lockout`, `perfect_parry_window` e os multiplicadores de Ira do mesmo `CombatConfig` do duelo (`InfiltrationConfig.duel_config`, `infiltration_simulation.gd:115,191,366`, `blaster_ops_simulation.gd:742,765,1051`). Toda diferença defensiva por estilo (02-F9) entra como campo do estilo ou do personagem, **nunca** mudando esses valores globais; um teste confere que eles não mudaram.
- **Naves:** nada muda.
- **Fases de ação (futuro):** `opponent_of` precisa virar um provedor de alvo; fora do escopo desta evolução, mas nenhuma proposta aqui deve aprofundar a suposição de dois lutadores.

#### H.8 Como evitar dependências circulares
- Recursos só apontam "para baixo": `CharacterData` → `CombatStyleData` → `MoveData`/`FinisherMotion`; `MoveData` nunca aponta para personagem ou estilo.
- Resolvedores e o `CharacterResolver` continuam **estáticos** (padrão registrado em ARCHITECTURE, "Resolvedores estáticos", contra ciclo de `RefCounted`).
- Simulação nunca lê `MotionFamily`, `FinisherStyle` nem estratégias de pose. Teste de arquitetura: grep em `simulation/` por `MotionFamily|FinisherStyle|PoseSolver` deve dar zero.

#### H.9 Conteúdo novo com o mínimo de código central
| Conteúdo | Hoje | Depois |
| --- | --- | --- |
| Personagem | `CharacterData` completo + arte | `CharacterData` com estilo, arma, perfil e só as assinaturas + arte |
| Estilo de luta | não existe | `CombatStyleData` (dados); código só se trouxer regra nova |
| Classe de arma | enum + ramos no solver | enum + uma `WeaponPoseStrategy` + requisitos de finalização |
| Finalização | enum + listas + `.tres` + pool com inteiro | `.tres` com requisitos + linha no catálogo |
| Estilo da História | id de personagem + chave paralela | `StoryStyleData` + corpo desenhado |

### Contratos visuais consumidos

Os contratos estão em PC.3. Pontos de contato deste plano:

| Contrato | Onde este plano consome | Regra |
|---|---|---|
| C1 âncoras | indiretamente, pelo plano 01 (ombros) | nenhuma pose de combate assume ombro global depois da 01-F2a |
| C2 empunhadura | 02-F4 (mãos livres), 02-F6 (estratégias), 02-F4c (finalizações novas) | estratégia sem coordenada provisória, só depois da 01-F6 |
| C3 composição e representação única | 02-F2b (suavização de pose influencia a escolha do quadro), 02-F3 (cópias do rig), 02-F6, 02-F7, 02-F4c | nenhuma pose nova cria duas representações; a cópia do rig das finalizações segue a mesma regra do lutador |
| C4 perfis | 02-F5 (o que vai para `WeaponData`, `CombatStyleData`, `MotionFamily`, `FinisherPool`) | um dado, um recurso |
| C5 escala | 02-F6, 02-F7 (capturas) | validação em pixels inteiros, em 720p e 1080p |

**Corpo desenhado (caminho B): compatível**, com uma ressalva: poses novas (reações, fortes próprios, trilhas) caem nos 12 quadros existentes e passam pela regra de seleção da 03-F11b. Se ficarem fora dela, o corpo volta ao manequim. Cada pose nova pede quadro aprovado (D9) ou aceitação explícita do manequim, medida pela % de corpo desenhado coerente (PC.4).


## 6. Fases

**Regras de todas as fases deste plano**
- Até a 02-F8, toda fase termina com **matriz idêntica** e ouros idênticos. Só os itens da 02-F9 mudam o ritmo.
- Nada é removido antes de uma busca provar que não há leitores e os ouros continuarem iguais (02-F10).
- Resolução do personagem no carregamento ou na preparação da partida, nunca por tick.
- Infiltração, Incursão e Naves com testes atuais iguais em toda fase (`tests/blaster_ops/`, `tests/simulation/test_infiltration*.gd`, `tests/controllers/test_space_controllers.gd`, `tools/ops_routes.tscn`).
- Antes de fase com visual ou som, ler DESIGN.md e o documento de `design/` e atualizá-lo **antes** de implementar (AGENTS.md).
- Toda migração de dados segue a regra de PC.7 (adaptador, ouro, um commit por passo, rollback).

### 02-F0 — Rede de segurança da simulação

- **Objetivo:** congelar o comportamento atual em testes antes de qualquer mudança estrutural.
- **Origem:** lacunas de teste [C/M] (seção 10.1); diretriz do autor (rede de segurança primeiro).
- **Entregas:**
  - **02-F0a, serialização canônica** (em `tests/support/`):
    - percorre `MatchSimulation.capture()`; troca referências a `Resource` por id estável (`id` de `CharacterData` e `MoveData`, `resource_path` dos demais; um recurso sem caminho, como o `CharacterData` duplicado da protagonista, usa o id); escreve números em texto fixo e chaves em ordem;
    - comparação por texto, com diff legível; hash só como resumo.
    - `hash(capture())`, usado pelas outras simulações (`infiltration_simulation.gd:498`, `space_simulation.gd:465`), não serve como ouro em arquivo: o `capture()` do `FighterState` guarda referências a recursos (`character`, `move`, `powers`; `fighter_state.gd:417-426`), cujo hash depende do endereço na memória, que muda entre execuções; colisões são possíveis e o hash não mostra o que mudou.
    - Um `MatchSimulation.state_hash()` pode existir por simetria, documentado como válido só dentro do mesmo processo.
    - **Critério:** dois processos diferentes geram o mesmo texto para o mesmo duelo.
  - **02-F0b, determinismo** para todos os pares do elenco e com lados trocados (hoje só Guardião × Sombra, `tests/simulation/test_determinism.gd`), e snapshot/restore no meio de finalização, disputa e Singularidade. **Critério:** todos passam no código atual.
  - **02-F0c, tabela de ouro das finalizações:** matador × vítima × tipo de golpe × 3 sementes → finalização, encenação e K.O. longo.
  - **02-F0d, ouro do personagem resolvido:** serialização canônica de cada `CharacterData` do elenco e da protagonista nos quatro estilos.
  - **02-F0e, mini-matriz** em teste: elenco do `CharacterRoster`, 1 duelo curto por lado, semente fixa, contagens comparadas a um arquivo de ouro. Mede também o tempo de um duelo headless, que dimensiona a amostra da D5.
  - **02-F0f, fonte única do elenco:** `DuelMode.CAST`, `tools/simulate.gd` (`MATRIX_CAST`) e a lista de `test_cast.gd` leem `CharacterRoster`.
  - **02-F0g, catraca de arquitetura:** `simulation/` não lê `MotionFamily`, `FinisherStyle` nem `PoseSolver`. Exceção conhecida: `consequences.gd:54`, até a 02-F1b.
  - **02-F0h, congelamento das Operações:** teste que fixa os valores do `CombatConfig` lidos por Infiltração e Incursão.
  - **02-F0i, travessias:** exibições, Tutorial e Treinos guiados atravessados por teste. Já existem `tests/modes/test_exhibition.gd` e `test_lesson_*.gd`; completar o que faltar.
- **Arquivos:** `tests/support/` (novo), `tests/simulation/test_determinism.gd`, novos `tests/simulation/test_golden_*.gd` e arquivos de ouro, `tests/modes/`, `tools/simulate.gd`, `data/character_roster.gd`, `modes/duel_mode.gd`, `simulation/match_simulation.gd` (só `state_hash()`, opcional).
- **Dependências:** nenhuma.
- **Riscos:** tempo da suíte; ouro frágil a mudanças legítimas (campo novo entra num commit próprio, com diff limitado ao campo, PC.7).
- **Critério de conclusão:** os 1039 testes e os novos passando no código atual; matriz igual à base; ouros estáveis em dois processos.

### 02-F1 — Higiene de dados, sem efeito de jogo

- **Objetivo:** tirar fragilidades comprovadas e entregar os campos que os outros planos consomem. Cada entrega é independente.
- **02-F1a, `WeaponData.hands`** (1 ou 2):
  - preenchido a partir de `MotionFamily.grip` de cada personagem (TWO_HANDED, DUAL e STAFF → 2; ONE_HANDED → 1; LANCE → 2);
  - **só dado**, sem trocar leitores; a 01-F1b consome.
  - **Arquivos:** `data/weapon_data.gd`, `data/characters/*/*.tres`.
  - **Critério:** teste de equivalência prova `hands` = mãos da família em todos; ouro do personagem com diff limitado ao campo novo; matriz idêntica. **Libera a 01-F1b:** a conclusão registra o nome do teste, que a 01-F1b confere antes de começar (PC.5).
- **02-F1b, `FinisherPool` no personagem:**
  - os 9 pools atuais viram recursos com ids estáveis (`data/finisher_pools/<família>.tres`);
  - `CharacterData.finisher_pool` aponta o pool da família de cada personagem (19, incluindo Coldre e Predestinado Eclipse; a protagonista herda do personagem do estilo);
  - `Consequences` lê do personagem e para de ler `MotionFamily`.
  - **Arquivos:** novo `data/finisher_pool.gd`, `data/finisher_pools/*.tres`, `data/character_data.gd`, `data/characters/*/*.tres`, `simulation/combat/consequences.gd`.
  - **Critério:** tabela de ouro das finalizações idêntica; catraca de arquitetura sem exceção; nenhum `PackedInt32Array` de finalização (busca).
- **02-F1c, regra única de "Duas lâminas":**
  - uma só fonte para "exige vítima de lâmina simples" (hoje em `finisher.gd:26-27` e `match_simulation.gd:334`).
  - **Arquivos:** `data/finisher.gd`, `simulation/match_simulation.gd`.
  - **Critério:** tabela de ouro idêntica; busca: uma só ocorrência da regra.
- **02-F1d, documentação e dados sem uso:**
  - ARCHITECTURE corrigido (`FinisherDirector`/`BodySplit` → `FighterView`/`FinisherPlayer`);
  - destino de `EffectRecipe.hit_flash`, receita `evade` e `MotionFamily.Grip.DUAL`: ligar, com dono e fase, ou marcar para a 02-F10.
  - **Arquivos:** `ARCHITECTURE.md`, comentários de decisão neste plano.
  - **Critério:** nenhum documento cita classe inexistente; cada dado sem uso com destino registrado.
  - **Decisão registrada (task 27, 15/11/2026):** ARCHITECTURE corrigido para `FighterView` (`_start_cutter_pose`, `_update_cutter`, `_start_death`) + `FinisherPlayer` + `FinisherMotion`. Os três dados ficam sem ligar e vão para a remoção da 02-F10 (task 97), porque ligar qualquer um deles mudaria o que já se vê ou duplicaria uma regra existente:
    - `EffectRecipe.hit_flash`: ninguém lê o campo; o clarão do corpo é decidido por `FighterView` nos eventos `HIT`, `GUARD_BREAK`, `BLADE_LOCK_ENDED`, `BLADE_PRESS_ENDED`, `BOLT_HIT` e `DEATH`, com `EffectsConfig.hit_flash_duration`. As receitas marcadas (`hit_light`, `hit_heavy`, `blade_lock_end`, `blade_press_end`, `bolt_hit`, `knockout`, `power_hit`) não batem com isso: a quebra de guarda pisca sem a marca e o golpe de poder tem a marca sem piscar. Ligar a marca tiraria o clarão da quebra de guarda ou poria um no poder, o que a task 29 não pode mudar. Destino: remover na task 97 (dono: task 97).
    - Receita `evade` (`EffectsConfig.evade`): `EffectsDirector` não tem receita para `EVADE_SUCCESS`, e a receita tem zero faíscas e nenhum outro efeito. A esquiva já tem brilho próprio (`evade_glow_*` no `FighterView`) e o som `evade`. Destino: remover na task 97.
    - `MotionFamily.Grip.DUAL`: só a família `wasp` usa, e a arma da Vespa é `WeaponData.Kind.DUAL`, que o `PoseSolver._place_off_hand` trata antes do `match family.grip`: o ramo nunca seria alcançado. Destino: sai com `MotionFamily.grip` na task 97 (02-F10), depois de a task 40 migrar os leitores para `WeaponData.hands`.
- **02-F1e, Desafio de parry:**
  - a divergência entre GAME_DESIGN e código é resolvida pelo autor (D4) **antes** de qualquer alteração do modo; até lá, nem o documento nem o código mudam;
  - depois da resposta, aplicar a interpretação escolhida. Na (b), só `GAME_DESIGN.md` §9 muda; na (a), `modes/parry_challenge_mode.gd` desliga as quatro regras e o recorde ganha estratégia de compatibilidade (PC.7).
  - **Critério:** documento e código dizem a mesma coisa; teste do modo atualizado; recorde tratado conforme D4.
- **Dependências:** 02-F0 (todas); D4 (02-F1e); 02-F1c depois da 02-F1b (mesmo arquivo de simulação).
- **Riscos:** protagonista herdando pool errado; `duplicate()` raso no `CharacterData` da protagonista.

### 02-F2 — Impacto sem depender da anatomia (apresentação)

- **Objetivo:** rápido e forte, bloqueio leve e pesado, parry e resposta sentidos diferentes, sem tocar na simulação nem na anatomia.
- **Fora desta fase:** valores de hitstop e knockback (simulação; só como item aprovado da 02-F9); reações corporais por força (02-F7); finalizações (02-F3, 02-F4).
- **02-F2a, som e efeito:**
  - receita e som `block_heavy`; `parry_heavy` só se a captura mostrar que o parry de forte precisa de distinção (senão, registrar "não necessário");
  - 2–3 variações para `hit_light`, `hit_heavy`, `block` e `clash` (síntese offline, como o resto do banco, com linha no ASSETS.md); a escolha da variação usa aleatoriedade da apresentação, nunca o RNG da simulação;
  - nada de efeito novo no rápido (VFX: "curtos e fortes, só em momentos importantes");
  - quebra de guarda, parry perfeito, choque e K.O. ficam como estão (já graduados, C.5).
  - **Arquivos:** `design/VFX.md` e `design/AUDIO.md` (primeiro), `data/balance/effects_config.tres`, `presentation/effects/effects_director.gd`, `presentation/audio/duel_audio.gd`, `data/audio/sound_bank.tres`, `tools/audio/synth_audio.py`, `assets/audio/`, `ASSETS.md`.
  - **Critério:**
    - bloqueio de forte usa receita e som próprios (teste: o `EffectsDirector` escolhe a receita pelo `CombatEvent.heavy` no bloqueio);
    - cada som de impacto tem 2–3 arquivos registrados;
    - receita do rápido inalterada;
    - matriz idêntica; 60 FPS no duelo mais pesado e na Web;
    - aprovação do autor jogando.
- **02-F2b, leitura do corpo:**
  - passo 1: `ATTACK_FOLLOW` e `POSE_FOLLOW` movidos para `EffectsConfig` com os mesmos valores (pixel a pixel idêntico);
  - passo 2: cópia direta no 1º tick de `DODGING` e `HIT`, **só se** a captura tick a tick confirmar o amortecimento (E3 é [H]);
  - passo 3: progresso visual com as durações reais (E4) para golpes com `recovery_cut` e saque.
  - **Arquivos:** `presentation/fighters/fighter_view.gd`, `data/balance/effects_config.gd` e `.tres`, `presentation/fighters/pose_solver.gd` (`_visual_progress`).
  - **Critério:**
    - passo 1 pixel a pixel idêntico;
    - passo 2 aprovado em captura, ou registrado como não necessário;
    - passo 3: no último tick do ataque, o progresso visual de Avanço com corte e Investida descendente é 1 (teste);
    - `test_blade_sync.gd` passando;
    - invariante de representação única preservado (modo `ghost` em P6 × EV com zero duplicações).
- **02-F2c, recuo do atacante:**
  - deslocamento curto do corpo do atacante no hitstop do forte em contato (acerto e bloqueio), sem pose nova de braço; valor em `EffectsConfig`.
  - **Arquivos:** `presentation/fighters/fighter_view.gd` ou `pose_solver.gd`, `data/balance/effects_config.*`.
  - **Critério:** aparece só em contato de forte; `FighterState.x` inalterado (teste); aprovação.
- **Dependências:** 02-F0; 02-F2b e 02-F2c depois da 03-F11b.
- **Riscos:** excesso de efeito; custo de som; leitura com efeitos reduzidos; `pose_solver.gd` e `fighter_view.gd` compartilhados (PC.6).

### 02-F3 — Relógio de apresentação das finalizações

- **Objetivo:** coreografia, vítima, efeitos e som no mesmo relógio, coerente com a velocidade do combate, a câmera lenta e o replay.
- **Origem:** G-F4 e E12 [C]; dessincronia visível [H].
- **Escopo:** o `TickRunner` expõe a escala efetiva (`time_scale` × câmera lenta, `tick_runner.gd:42-49`); o matador (`FighterView._update_cutter`) e a vítima (`FinisherPlayer.update`) avançam com `delta × escala`; `FinisherCue` e efeitos no mesmo relógio. **Não** usar ticks da simulação.
- **Verificações antes de trocar** (registradas no relatório da fase):
  - (a) a simulação avança no K.O. até `ko_duration + cinematic_seconds()` [C];
  - (b) no fim da partida e na tela de resultado, a tela pode parar o runner, e a coreografia não pode congelar no meio;
  - (c) replay a 0,45×, sem câmera lenta: a coreografia precisa caber em `_replay_end` (`replay_tail`, `long_replay_tail`), e `_replay_done` espera a lâmina voltar; se não couber, ajustar só o tempo de cauda do replay;
  - (d) `cinematic_ticks` (salto de ticks) não adianta a coreografia;
  - (e) no modo `endless`, o round reinicia ao fim do K.O. e a finalização é limpa (`fighter_view.gd:168-170`);
  - (f) com "Finalizações" desligada, só o desenho some.
- **Arquivos:** `presentation/tick_runner.gd`, `presentation/fighters/fighter_view.gd`, `finisher_player.gd`, `screens/duel/duel_screen.gd` (ligação), `tests/presentation/test_finisher_presentation.gd`.
- **Dependências:** 03-F2d (cópias do rig); 02-F2c (mesmo arquivo).
- **Riscos:** finalização longa cortada no replay; dessincronia se só um lado mudar.
- **Critério de conclusão:**
  - teste: a escala efetiva do runner = `time_scale` × câmera lenta;
  - teste: matador e vítima com a mesma idade de coreografia em todo quadro, ao vivo, com câmera lenta e no replay;
  - captura: replay do golpe final mostra a finalização inteira, em uma finalização por classe e nas de K.O. longo (Duas lâminas, Execução cruzada, Sentença precisa);
  - (e) e (f) cobertos por teste;
  - matriz idêntica.

### 02-F4 — Finalizações por requisitos

- **02-F4a, requisitos e encenação em dados** (F.4), replicando a tabela de D.5 e as listas atuais de `data/finisher.gd`.
  - **Critério:** tabela de ouro igual; matriz idêntica.
- **02-F4b, catálogo** com ids estáveis, filtro, ordenação por id e sorteio com a mesma fórmula; a galeria lê o catálogo.
  - **Critério:** tabela de ouro igual; simulação sem listas estáticas de encenação (busca); toda finalização de todo pool aceita pelo menos um alvo do elenco (teste de dados).
- **02-F4c (etapa de conteúdo), finalizações novas** ou compatibilidade ampliada, uma por vez, com aprovação, usando os pontos de empunhadura e a composição aprovados (C2, C3). Nenhuma finalização exclusiva obrigatória por personagem.
  - **Critério por finalização:** requisitos e encenação em dados; capturas como vítima e executor em PA; aprovação.
- **Arquivos:** `data/finisher_motion.gd`, novo `data/finisher_requirements.gd`, novo `data/finishers/catalog.tres`, `data/finishers/*.tres`, `data/finisher.gd` (adaptador), `simulation/combat/consequences.gd`, `simulation/match_simulation.gd` (`kill`), `presentation/hud/gallery_panel.gd`, `tests/simulation/test_finishers.gd`.
- **Dependências:** 02-F1b, 02-F1c, 02-F0c; 02-F4c também 01-F3 e 03-F2.
- **Riscos:** galeria e testes que iteram o enum (manter o adaptador); `victim_stance` mal interpretado.

### 02-F5 — Eixos de dados e resolução do personagem

- **02-F5a, resolvedor com identidade:** `CharacterResolver` (função estática pura); um personagem sem estilo resolve para ele mesmo; ligado em `DuelSetup`, `DuelMode.character` e `StoryCampaign.protagonist`.
  - **Critério:** ouro do personagem igual; teste "nenhum recurso de origem mudou depois da resolução"; a IA recebe os mesmos espaços (`ai_controller.gd:171,336,381-477`).
- **02-F5b, estilos de combate:** `CombatStyleData` para os cinco estilos (Técnico, Agressivo, Defensivo, Acrobático, Pesado), com pool padrão e golpes padrão. Cada personagem do elenco aponta o estilo principal aprovado em D3 e mantém **todos** os valores atuais como sobrescritas. A matriz D.5 vira teste de dados: nenhum personagem em combinação ✗, e combinação "?" exige aprovação.
  - **Critério:** ouro igual; matriz idêntica.
- **02-F5c, remoção de duplicações provadas,** uma por vez, com ouro igual (ex.: golpes do Coldre copiados do Guardião, `holster.tres:32-112`).
  - **Critério por remoção:** ouro igual; o recurso removido não tem mais leitor (busca).
- **02-F5d, leitores migrados:** `MotionFamily.grip` → `WeaponData.hands` (no `PoseSolver` e no resto); `MotionFamily.finisher_pool` sem leitor. Os campos ficam marcados obsoletos até a 02-F10.
  - **Critério:** capturas pixel a pixel idênticas em PA; ouro igual; busca sem leitor dos campos obsoletos.
- **Arquivos:** novo `data/combat_style_data.gd`, `data/styles/*.tres`, novo `data/character_resolver.gd`, `data/character_data.gd`, `data/characters/*/*.tres`, `modes/duel_setup.gd`, `modes/duel_mode.gd`, `core/story_campaign.gd`, `data/motion_family.gd`, `presentation/fighters/pose_solver.gd` (só na 02-F5d), testes de dados.
- **Dependências:** 02-F0; 02-F1a e 02-F1b (02-F5a); D3 (02-F5b); 02-F5d nunca junto com 01-F4.
- **Riscos:** mutação de recursos compartilhados; `duplicate()` raso × profundo; exibições e IA lendo espaços fixos.

### 02-F6 — Poses organizadas por arma (apresentação)

- **02-F6a, extração pura:** os ramos de empunhadura do `PoseSolver` (`_holds_two_blades`, `_place_second_blade`, `_strike_with_*`, `_guard_with_off`, `_cross_guard_blades`) viram estratégias sem estado por classe de arma, escolhidas em `setup()` e lendo o `WeaponPoseProfile` (C2).
  - **Critério:** capturas pixel a pixel iguais pela ferramenta em P18 × EV; os 77 pontos de decisão por empunhadura reduzidos a uma escolha em `setup()` (busca).
- **02-F6b, trilhas por golpe:** `PoseTrack` por golpe-assinatura, caso a caso aprovado (tesoura, giro da Garça, desengajamento), re-tempado pelas fases do golpe.
  - **Critério por trilha:** a lâmina cruza a hitbox no ativo (`test_blade_sync.gd`); representação única preservada; aprovação.
- **02-F6c (etapa de conteúdo), fortes com pose própria:** fortes e fortes de avanço com pose por estilo ou arma (E9), com aprovação, dentro da regra de seleção de quadro ou com quadro novo aprovado (D9).
  - **Critério:** % de corpo desenhado coerente ≥ patamar; aprovação.
- **Arquivos:** `presentation/fighters/pose_solver.gd`, novos `presentation/fighters/weapon_pose_*.gd`, `data/move_data.gd` (trilha opcional), `data/families/*.tres`.
- **Dependências:** 02-F5d; 01-F6; 03-F2.
- **Riscos:** regressão visual cruzada; poses novas fora dos quadros desenhados.

### 02-F7 — Reações corporais por força e direção (apresentação)

- **Objetivo:** rápido e forte, frente e costas, atordoamento e quebra de guarda doendo diferente.
- **Escopo:**
  - `ReactionProfile` no perfil de animação: pose de `HIT` por força (`CombatEvent.heavy`), por direção do corte (`move.cut`) e por frente/costas; `STAGGERED`, `STUNNED` e quebra de guarda com variação por família;
  - **sem perfil configurado, a pose é exatamente a atual**;
  - só dados do evento que já existe; nenhuma regra de dano muda; nenhum sistema genérico de animação.
- **Arquivos:** `presentation/fighters/pose_solver.gd`, `data/motion_family.gd` (ou recurso de reação referenciado), `data/families/*.tres`, `fighter_view.gd`.
- **Dependências:** 01-F6; 02-F2b; 03-F11b; nunca junto com 02-F6.
- **Riscos:** queda da % de corpo desenhado coerente (há um só quadro `hit` por personagem); pose que leia como regra nova (alto/baixo).
- **Critério de conclusão:**
  - sem perfil: pixel a pixel idêntico (teste e captura);
  - com perfil: forte e rápido distinguíveis em captura sem som, em P6;
  - % de corpo desenhado coerente ≥ patamar;
  - matriz idêntica;
  - aprovação do autor.

### 02-F8 — Estilos da História como recurso

- **02-F8a, os quatro estilos atuais** como `StoryStyleData` (G.3).
  - **Critério:** protagonista resolvida igual ao ouro nos quatro; índice do save inalterado; teste que congela a ordem (Técnica 0, Fúria 1, Voo 2, Coldre 3); save antigo abre com o mesmo estilo.
- **02-F8b, dados no lugar de código:** `uses_blaster` e fonte de técnicas em dados (sai o `== &"holster"` de `story_campaign.gd:387` e o `holster_blade_source`); os arrays paralelos `styles`/`style_keys` são substituídos.
  - **Critério:** ouro igual; busca sem id de personagem em `core/story_campaign.gd`.
- **02-F8c (etapa de conteúdo), estilos novos, um por vez:** cada um com identidade de jogo, compatibilidade de arma (D.5), perfil de animação, técnicas, corpo visual da protagonista aprovado (pipeline e plano 01) e validação do autor.
  - **Critério por estilo:** testes da História; protagonista nova no ouro; estilo no fim da lista; aprovação.
- **Arquivos:** novo `data/story/story_style_data.gd`, `data/story/styles/*.tres`, `data/story/campaign_data.gd`, `core/story_campaign.gd`, `data/story/story_tree_node.gd`, `screens/story/story_new.gd`, `content/STORY.md`, testes da História.
- **Dependências:** 02-F5a; para a 02-F8c, 02-F5b, 01-F6 e o pipeline de arte.
- **Riscos:** saves antigos; árvore de Lâmina por estilo; custo de arte.

### 02-F9 — Diversidade de jogo (muda a matriz, item a item)

- **Objetivo:** cadência e decisões diferentes por estilo, sem quebrar decisões registradas.
- **Cada item exige:**
  - justificativa de design;
  - GAME_DESIGN atualizado antes;
  - testes de simulação do comportamento novo;
  - avaliação de equilíbrio pelo método da seção 10.4 (D5);
  - nova linha de base da matriz aprovada;
  - exibições, Tutorial e IA ajustados na mesma etapa;
  - aprovação antes do item seguinte.
- **Itens candidatos, na ordem sugerida:**
  - **02-F9.1, cadência por estilo** (C.1): o maior ganho, e é só dado.
  - **02-F9.2, rotas de sequência** (`ChainRoute`, absorvendo `heavy_chain` e `follow_up`), incluindo rápido → forte como fecho. Nenhuma rota lança.
  - **02-F9.3, cancelamento da recuperação só em acerto**, para estilos ágeis (`MoveData.cancel_on_connect`, em `AttackState` com `ActionStarter.try_buffered`, padrão do saque do Coldre). Nunca em golpe errado ou bloqueado.
  - **02-F9.4, variantes defensivas por estilo**, como campos do estilo, nunca mudando os valores globais do `CombatConfig` lidos pelas Operações.
  - **02-F9.5, Pressão de lâminas:** só se o playtest humano mostrar problema (2 ocorrências na matriz entre IAs não bastam); ajuste de entrada, sem reestruturar.
- **Regras:** escala de dano em sequência só se alguma rota passar de 4 golpes. Continuam: sem juggles, sem alto/baixo, sem barra de postura, sem chip; parry de rápido só por leitura; empurrão vence guarda.
- **Arquivos:** `simulation/states/attack_state.gd`, `simulation/action_starter.gd`, `data/move_data.gd`, `data/styles/*.tres`, `controllers/ai/ai_controller.gd`, `data/exhibition/*.tres`, lições do Tutorial, `GAME_DESIGN.md`.
- **Dependências:** 02-F0, 02-F5b, D5; 02-F8 para itens que tocam a História; o item anterior aprovado.
- **Riscos:** exibições roteirizadas por tick quebram; a IA precisa conhecer rotas e cancelamentos; equilíbrio.
- **Critério de conclusão por item:**
  - pares afetados dentro da faixa aprovada, pelo método da seção 10.4;
  - 6–9 golpes limpos até o K.O.; round de ~15 s (GAME_DESIGN §12);
  - exibições terminando na finalização esperada;
  - Tutorial e Treinos guiados atravessados por teste;
  - Operações e Naves com testes iguais.

### 02-F10 — Limpeza

- **Escopo:** remover `Finisher.Kind` e as listas estáticas (depois de galeria, `FinisherPlayer`, `FinisherMotion.for_kind` e testes migrados), `MotionFamily.finisher_pool` e `grip`, campos de personagem que viraram do estilo e os adaptadores de `parts`/`baked_parts` (plano 03).
- **Critério:** busca zerada para cada item removido; ouros iguais; suíte verde.
- **Registro (task 97, 20/11/2026):** removidos, um por commit e com busca zerada, `MotionFamily.grip` (campo, enum e valores das nove famílias), o adaptador `parts`/`baked_parts` do `BodyFrameSet` (só vale a lista gravada em `painted_parts`), `EffectRecipe.hit_flash` e a receita `evade` do `EffectsConfig`. Ouros iguais a cada passo; matriz igual à base da task 95. Já resolvidos antes: as listas estáticas de encenação (o `Finisher` lê tudo do catálogo desde as tasks 35 e 36) e o `finisher_pool` da família (task 26). Campos do personagem que viraram do estilo: nenhum; desde a task 38 os golpes, o pool e o perfil de IA do personagem são sobrescritas lidas pelo resolvedor antes do estilo, com leitores vivos.
- **`Finisher.Kind` fica** como identificador numérico do evento e do estado (`CombatEvent.finisher`, `FighterState.finisher_kind`, snapshot; PC.7, conflito K-07). **Proposta para o autor, fora deste programa:** migrar o evento e o estado para ids estáveis (`StringName` do catálogo), o que tiraria o enum; exige nova versão do snapshot e regravar os ouros, por isso é decisão nova.

## 7. Dependências

A ordem e o paralelismo valem como em PC.5, e os arquivos compartilhados como em PC.6. Cada dependência entre planos tem a forma de verificação em PC.5 ("Dependências entre planos e como verificar"); a primeira task de cada fase confere e registra. Resumo deste plano:

- **02-F0 → 02-F1a, 02-F1b → 02-F1c, 02-F1d, 02-F1e (D4).**
- 02-F2a a partir da 02-F0; 02-F2b → 02-F2c depois da 03-F11b.
- **02-F3** depois da 03-F2d e da 02-F2c.
- **02-F4a → 02-F4b** depois da 02-F1b e da 02-F1c.
- **02-F5a** depois da 02-F1a e da 02-F1b → **02-F5b (D3) → 02-F5c**; **02-F5d** fora da janela da 01-F4.
- **02-F8a → 02-F8b** depois da 02-F5a.
- **02-F6** depois da 02-F5d, da 01-F6 e da 03-F2; **02-F7** depois da 01-F6, da 02-F2b e da 03-F11b.
- **02-F9** item a item, depois da 02-F5b e da D5; 02-F4c, 02-F6c e 02-F8c na etapa de conteúdo; **02-F10** por último.

Paralelos seguros dentro do plano: 02-F4 com 02-F5 (arquivos disjuntos: finalizações e simulação × estilos, personagens e modos); 02-F8 com 02-F6 e 02-F7.

**Prioridade relativa:**

| # | Melhoria | Fase | Impacto no jogo | Impacto arquitetural | Complexidade | Risco |
|---|---|---|---|---|---|---|
| 1 | Rede de segurança | 02-F0 | Baixo | Alto | Média | Baixo |
| 2 | Higiene de dados | 02-F1 | Baixo | Médio | Baixa | Baixo |
| 3 | Som e efeito de impacto | 02-F2a | **Alto** | Baixo | Média | Baixo |
| 4 | Leitura do corpo, recuo do atacante | 02-F2b/c | Médio | Baixo | Baixa | Baixo |
| 5 | Relógio das finalizações | 02-F3 | Médio | Baixo | Baixa | Médio (replay) |
| 6 | Finalizações por requisitos | 02-F4a/b | Médio | **Alto** | Média | Médio |
| 7 | Eixos e resolução | 02-F5 | Baixo (sozinho) | **Alto** | Alta | Médio |
| 8 | `StoryStyleData` dos quatro estilos | 02-F8a/b | Baixo | Médio | Média | Médio (save) |
| 9 | Poses por arma e trilhas | 02-F6a/b | Médio | Alto | Alta | Médio |
| 10 | Reações por força e direção | 02-F7 | **Alto** | Baixo | Média | Médio |
| 11 | Fortes com pose própria | 02-F6c | Médio | Baixo | Média | Baixo |
| 12 | Cadência por estilo | 02-F9.1 | **Alto** | Baixo | Baixa | **Alto** |
| 13 | Rotas e cancelamento em acerto | 02-F9.2–3 | **Alto** | Médio | Média | **Alto** |
| 14 | Estilos novos da História | 02-F8c | **Alto** | Baixo | Média (código) / **Alta** (arte) | Médio |
| 15 | Finalizações novas | 02-F4c | Médio | Baixo | Média | Baixo |

## 8. Arquivos e sistemas

| Sistema | Arquivos | Fases |
|---|---|---|
| Testes e ouros | `tests/support/`, `tests/simulation/test_golden_*.gd`, `test_determinism.gd`, `test_finishers.gd`, `tests/modes/`, `tools/simulate.gd`, `data/character_roster.gd` | 02-F0, todas |
| Armas | `data/weapon_data.gd` | 02-F1a, 02-F5 |
| Finalizações (dados e regra) | `data/finisher.gd`, `data/finisher_motion.gd`, `data/finisher_pool.gd` (novo), `data/finisher_requirements.gd` (novo), `data/finishers/`, `data/finisher_pools/` (novo), `simulation/combat/consequences.gd`, `simulation/match_simulation.gd` | 02-F1b, 02-F1c, 02-F4 |
| Personagens e estilos | `data/character_data.gd`, `data/characters/*/*.tres`, `data/combat_style_data.gd` (novo), `data/styles/` (novo), `data/character_resolver.gd` (novo), `data/motion_family.gd`, `data/families/*.tres` | 02-F1, 02-F5, 02-F9 |
| Modos | `modes/duel_setup.gd`, `modes/duel_mode.gd`, `modes/parry_challenge_mode.gd` | 02-F0f, 02-F1e, 02-F5a |
| História | `core/story_campaign.gd`, `data/story/*`, `screens/story/story_new.gd`, `content/STORY.md` | 02-F5a, 02-F8 |
| Impacto | `presentation/effects/effects_director.gd`, `presentation/audio/duel_audio.gd`, `data/balance/effects_config.*`, `data/audio/sound_bank.tres`, `tools/audio/synth_audio.py`, `assets/audio/` | 02-F2 |
| Pose e reações | `presentation/fighters/pose_solver.gd`, `fighter_view.gd`, `weapon_pose_*.gd` (novos), `data/move_data.gd` | 02-F2b, 02-F5d, 02-F6, 02-F7 |
| Finalizações (apresentação) | `presentation/tick_runner.gd`, `presentation/fighters/finisher_player.gd`, `fighter_view.gd`, `screens/duel/duel_screen.gd`, `presentation/hud/gallery_panel.gd` | 02-F3, 02-F4b |
| Gameplay | `simulation/states/attack_state.gd`, `simulation/action_starter.gd`, `controllers/ai/ai_controller.gd`, `data/exhibition/*.tres` | 02-F9 |
| Documentos | `ARCHITECTURE.md`, `GAME_DESIGN.md`, `design/VFX.md`, `design/AUDIO.md`, `ASSETS.md` | conforme a fase |

## 9. Critérios de conclusão (resumo)

| Fase | Critério principal | Inalterado |
|---|---|---|
| 02-F0 | ouros estáveis em dois processos; determinismo em todos os pares | todos os testes atuais; matriz |
| 02-F1 | `hands` = família; pools por id; uma regra de duas lâminas; Desafio de parry coerente | ouros (diff só do campo novo); matriz |
| 02-F2 | bloqueio de forte com receita e som próprios; variações; leitura e recuo aprovados | hitstop e knockback; matriz; representação única |
| 02-F3 | matador e vítima no mesmo relógio, ao vivo, com câmera lenta e no replay | escolha da finalização; matriz |
| 02-F4 | requisitos e catálogo com tabela de ouro igual | seleção atual |
| 02-F5 | resolução no carregamento com ouro igual; matriz D.5 como teste | comportamento de todo o elenco |
| 02-F6 | extração pixel a pixel; trilhas aprovadas | matriz; sincronia lâmina × hitbox |
| 02-F7 | reações distinguíveis; sem perfil = atual | matriz; regras de dano |
| 02-F8 | quatro estilos como recurso, ouro igual, save compatível | índices do save |
| 02-F9 | por item, método da seção 10.4 | modos especiais; decisões de PC.9 |
| 02-F10 | busca zerada | ouros |

## 10. Testes e validação

### 10.1 Estado atual [C/M]

- Executor próprio `tools/run_tests.gd` (`godot --headless --path . --script res://tools/run_tests.gd [-- --filter X]`); **1039 métodos**: simulation 455, blaster_ops 273, presentation 114, core 44, story 41, controllers 35, data 33, modes 31, ui 13.
- Combate do duelo bem coberto por nome: parry 26, esquiva 23, finalização 23 (+30 em `test_finishers.gd`), sequência 18, técnica 16, choque 9, disputa 6, ferimento 6, exaustão 7, poder 45.
- **Lacunas** (cobertas pela 02-F0, menos a última, coberta pela 03-F0):
  - nenhum teste roda a matriz; ela vive em `tools/simulate.gd` com elenco próprio (`MATRIX_CAST`, 13 personagens), diferente de `DuelMode.CAST` e da lista de `test_cast.gd`;
  - determinismo só Guardião × Sombra; `MatchSimulation` não tem `state_hash()`;
  - 0 testes de combo e de escala de dano; nenhum de assimetria de lado;
  - nenhum teste de compatibilidade arma × finalização além de "duas lâminas" e de família;
  - nenhum teste de "a simulação não lê apresentação";
  - visual: capturas manuais (`build/v12_*`), sem comparação automática de pixel.

### 10.2 O que validar em cada fase

| Tipo | Validação | Fases |
|---|---|---|
| Unidade | requisitos e `victim_stance`; mãos livres derivadas; `CharacterResolver` (precedência, sem alterar a origem); máscaras de cancelamento; rotas; escolha de receita por força; escala efetiva do runner | 02-F2, 02-F3, 02-F4, 02-F5, 02-F9 |
| Integração | todos os modos de duelo montam e jogam N ticks com cada personagem; protagonista nos quatro estilos | todas |
| Simulação 60 Hz | determinismo por par e com lados trocados; snapshot/restore em finalização, disputa e Singularidade; serialização canônica | 02-F0 e todas |
| Regressão | mini-matriz; tabela de ouro das finalizações; ouro do personagem; exibições; Tutorial e Treinos guiados | todas |
| Compatibilidade | matriz D.5 como teste de dados; toda finalização de pool aceita um alvo; save antigo da História | 02-F4, 02-F5, 02-F8 |
| IA | mesmos espaços depois da resolução; uso de rotas e cancelamentos novos | 02-F5, 02-F9 |
| Animação | capturas pela ferramenta (03-F0); modo `ghost` (representação única); % de corpo desenhado coerente | 02-F2b, 02-F6, 02-F7 |
| Modos | Operações e Naves com testes iguais; `ops_routes.tscn` igual; `CombatConfig` congelado | todas |
| Desempenho | 60 FPS no duelo mais pesado e na Web | 02-F2a, 02-F6, 02-F7 |

### 10.3 Critérios objetivos gerais

- 02-F0 a 02-F8: todos os testes passam, **matriz idêntica** (hit 50784, clash 2452, lock 114, press 2), ouros idênticos (salvo campo novo em commit próprio), catraca de arquitetura sem exceção a partir da 02-F1b.
- Nenhuma fase substitui teste de regressão por validação só manual.

### 10.4 Método de equilíbrio (D5)

- **Duas camadas.**
  - A matriz de 12 duelos por par é **impressão digital** de regressão. O intervalo de 95% numa taxa de 50% com 12 duelos é de ±28 pontos, então ela não julga equilíbrio.
  - A decisão de equilíbrio usa amostra própria.
- **Confrontos:** para um item que afeta um estilo, cada membro do estilo contra cada personagem de `MATRIX_CAST` (13); mais um agregado por personagem (contra todos).
- **Amostra:**
  - ≥ 200 duelos por par (±6,9 pontos no intervalo de Wilson a 95% em torno de 50%), metade em cada lado;
  - nas dificuldades Difícil e Normal;
  - sementes fixas e registradas (`tools/simulate.gd -- --p1 X --p2 Y --duels N --difficulty D --seed S`). [H] Conferir se o modo de par alterna os lados; se não alternar, rodar as duas ordens;
  - agregado por personagem com ≥ 1200 duelos (±2,8 pontos).
- **Leitura:**
  - um par só está **fora** da faixa de referência (40–60%) quando o intervalo de 95% inteiro fica fora dela;
  - intervalo que cruza a borda é **inconclusivo**: dobrar a amostra (400 por par, ±4,9 pontos) antes de concluir;
  - registrar também golpes limpos até o K.O. (6–9) e duração do round (~15 s).
- **Custo:** o tempo de um duelo headless medido na 02-F0e dimensiona a amostra; se for alto demais, restringir aos pares afetados, nunca reduzir abaixo de 200 por par.
- **Limite do método:** a IA lê os ticks exatos do golpe rival para aparar (C.6), então IA × IA não é jogador humano. Cada item fecha também com playtest do autor em três pares do estilo afetado: o melhor, o pior e um espelho.
- **Aprovação:** a faixa é referência inicial (D5), não aprovação automática. O autor aprova a nova linha de base de cada item.

### 10.5 Reprodução das medições da auditoria

- Ramos do solver: `grep -c '^\s*if \|^\s*elif ' presentation/fighters/pose_solver.gd` (127), `grep -c 'match ' …` (20), `wc -l` (1553).
- Ids de personagem fora de dados: `grep -rn '&"guardian"' simulation controllers` (vazio).
- Leituras de família na simulação: `grep -rn '\.family' simulation` (só `consequences.gd:54`).
- Pools de execução: `grep -n finisher_pool data/families/*.tres`.
- Matriz: `godot --headless --path . --script res://tools/simulate.gd -- --matrix all --duels 10 --difficulty hard`.
- Testes: `godot --headless --path . --script res://tools/run_tests.gd`.
- **Hipóteses que pedem execução antes de virar decisão:** E3, E4 e G-F4 (captura tick a tick e replay: 02-F2b e 02-F3); G-D3 com humanos (playtest: 02-F9.5); vantagem de lado (lados trocados: 02-F0b); ganho real de "sensação" (playtest do autor: 02-F2).

## 11. Riscos e compatibilidade

| Risco | Fase | Mitigação |
|---|---|---|
| Recurso compartilhado alterado pela resolução | 02-F5 | teste "origem intacta"; duplicar só a saída |
| Ouro frágil a campo novo | 02-F1, 02-F5 | campo novo em commit próprio, diff limitado (PC.7) |
| Galeria e testes iterando o enum de finalização | 02-F4 | adaptador até a 02-F10 |
| Replay corta finalização longa | 02-F3 | verificação (c); ajustar só a cauda do replay |
| Exibições roteirizadas quebram | 02-F9 | re-roteirizar no mesmo item |
| IA não usa rota ou cancelamento novo | 02-F9 | ensinar a IA no mesmo item; teste de IA |
| Queda de corpo desenhado coerente com poses novas | 02-F6c, 02-F7 | regra de seleção; D9 |
| Save antigo da História | 02-F8 | índice congelado; teste de save antigo |
| Mudança do Desafio de parry | 02-F1e | só conforme D4; estratégia para o recorde |

**Compatibilidade:** PC.7, em especial índices dos estilos, recorde do Desafio de parry, ids de personagens e trajes, valores de `WeaponData`, as três simulações e o `CombatConfig` lido pelas Operações. **Rollback:** cada passo de migração é um commit; ouro ou matriz divergente bloqueia o passo seguinte, e reverter o commit devolve o estado anterior sem migração de save.

## 12. Itens excluídos e adiados

Valem PC.9. Especificamente para este plano: nada de reescrever o motor, de framework genérico de habilidades, de classe `HEAVY`, de `CombatModifier` genérico, de tags livres, de assinatura obrigatória, de todas as combinações de arma e estilo, de finalização exclusiva obrigatória, de juggles, alto/baixo, postura ou chip, de mudança de gameplay nas Operações e Naves, de mudança simultânea de equilíbrio no elenco. Adiados com motivo: Caçada na simulação, galeria escrevendo em `sim.rules`, janelas de parry nas Operações, erro de tempo da IA, `opponent_of`, comprimento da lâmina na hitbox, hitstop e knockback (só como item da 02-F9).

## 13. Decisões pendentes

Detalhe, alternativas e impacto em PC.8. Afetam este plano:

- **D3, estilo principal do elenco:** bloqueia 02-F5b e 02-F8c. O agente recomenda (Vespa Agressiva, Eco Técnico, Brasa Defensiva; resto na tabela D.5) e aguarda aprovação. Nenhum comportamento muda por causa da classificação.
- **D4, Desafio de parry:** bloqueia 02-F1e. A divergência é resolvida antes de qualquer alteração da mecânica. Recomendação técnica: alinhar o documento ao código.
- **D5, faixa de equilíbrio:** bloqueia cada item da 02-F9. 40–60% é referência inicial de avaliação, pelo método da seção 10.4, **não aprovação automática** de qualquer mudança; cada item continua precisando da aprovação do autor.
- **D9, cobertura de quadros:** afeta 02-F6c e 02-F7 se pedirem quadros novos.

## 14. Relação com os outros planos

| Plano | Recebe deste | Entrega a este |
|---|---|---|
| 01 | `WeaponData.hands` (02-F1a) para a 01-F1b; suavização de pose estável (02-F2b) antes da 01-F4 | C2 e `WeaponPoseProfile` (01-F1b, 01-F3) para 02-F4 e 02-F6; modelo de braço aprovado (01-F6) para 02-F6, 02-F7 e 02-F8c; corpo visual de estilos novos da História |
| 03 | nada de dados visuais; o plano 02 não altera pipeline, quadros nem shader | C3 nas cópias de finalização (03-F2d) para a 02-F3; regra de seleção de quadro e representação única (03-F11b) para 02-F2b e 02-F7; ferramenta de inspeção para as capturas da 02-F2b, 02-F6 e 02-F7 |

---

## Programa comum (bloco idêntico nos três planos)

> Repetido sem alteração em `01-modelos-rodada1.md`, `02-combate.md` e `03-modelos-rodada2.md`. Ao mudar uma linha, mudar nos três e conferir que os três blocos continuam iguais. Contém: situação aprovada pelo autor (PC.0), convenções (PC.1), conjuntos de validação (PC.2), contratos C1–C5 (PC.3), métricas comuns (PC.4), sequência de execução (PC.5), arquivos compartilhados (PC.6), proteções de compatibilidade (PC.7), decisões pendentes D1–D9 (PC.8), escopo excluído e adiado (PC.9) e portões (PC.10).

### PC.0 Situação aprovada pelo autor (avaliação de 12/11/2026)

| Grupo | Situação | Fases |
|---|---|---|
| **Composição visual e duplicações de peças:** escala dupla do `DrawnBody`; regra única de visibilidade das peças pintadas; a mesma regra nas cópias das finalizações; olho do Eclipse, barba, ombreiras, joelheiras e demais peças duplicadas; âncoras por quadro (pescoço, olho, ombros); ferramenta de inspeção e testes automatizados | **aprovado, obrigatório e prioritário.** São correções com evidência na Rodada 2, não melhorias cosméticas opcionais. Os tecidos dinâmicos são decididos por acessório (D8) | 03-F0, 03-F1, 03-F2, 03-F3, 03-F4, 03-F5d |
| **Duplicação do corpo em movimento** (corpo neutro atrás da versão animada) | **aprovado como defeito prioritário próprio.** Não se fecha com a correção das peças pintadas. Critério: durante movimento, ataque, defesa e esquiva, uma só representação corporal coerente, exceto efeitos intencionais (imagens residuais, reflexos) | 03-F11, com checagens também na 01-F0 |
| **Anatomia e braços:** Rodada 1 executada antes de fechar a solução; `FighterAnatomy` e dados de pose da arma nos locais definidos (C4); ombro global trocado por âncoras; espessura, comprimento, juntas e empunhaduras por personagem, corrigindo a origem (o ajuste do pipeline), nunca por redução global; validação em movimento, não em pose parada | **aprovado, condicionado ao portão da Rodada 1 (01-F0).** Nenhuma arquitetura alternativa de braços (sprites articulados, animação manual) está aprovada; solução híbrida só no portão 01-F6, para o personagem ou movimento que continuar reprovado | 01-F0 a 01-F6 |
| **Combate:** arma, estilo de combate e família de movimento separados e resolvidos numa configuração coerente do personagem; solver procedural preservado onde já funciona; poses organizadas por arma; finalizações declarativas com requisitos e pools próprios; simulação de 60 Hz, máquina de estados e arquitetura de simulação preservadas; estilos da História expandidos gradualmente | **aprovado como direção.** Mudança de gameplay só uma por vez, com validação (02-F9) | 02-F0 a 02-F8b |
| **Pipeline do rosto:** olhos apagados, Metal na pele, `denoise`, consistência entre quadros | aprovado | 03-F5 |
| **Pele e cabelo com 3 tons; rampa por slot no shader** | **só o protótipo está autorizado.** Nenhuma alteração em massa antes do portão D6, com antes/depois, fidelidade de cor e validação em `PaletteBake`, Operações e Arsenal | 03-F6a, 03-F7a; expansão (03-F6b, 03-F7b) só com D6 |
| Cinco rostos sem olho, altura da cabeça, estilo principal, Desafio de parry, faixa de equilíbrio, luz no rosto, elementos artísticos, cobertura de quadros | **pendentes** (PC.8). O agente recomenda; não decide | conforme PC.8 |

### PC.1 Convenções e glossário

- **Identificadores de fase** (`01-F2a`, `02-F5b`, `03-F11b`) são estáveis e **não indicam ordem**. A ordem é a da tabela PC.5. Um identificador sem letra (ex.: `01-F2`) designa todas as entregas com letra daquela fase; `02-F9.1` a `02-F9.5` são os itens da 02-F9.
- **`D1` a `D9`, sem ponto, são decisões pendentes do autor** (PC.8). `D.3`, com ponto, é uma seção do plano 02.
- **Origem de cada requisito:** [O] observado em execução ou captura · [C] confirmado no código ou nos dados · [M] medido por script ou contagem reproduzível, sem rodar o jogo · [H] hipótese, com o modo de validar · [R] recomendação · **diretriz do autor (12/11/2026)** · **aprovado pelo autor** (avaliação de 12/11/2026, PC.0) · **pendente (Dn)**. Uma hipótese nunca vira critério de conclusão sem passar por validação.

| Termo | Significado |
|---|---|
| corpo desenhado | `DrawnBody`: figura inteira por pose, sem braços (caminho B) |
| quadro | `BodyFrame`: um desenho do corpo. São 12 por personagem (Q12, PC.2) |
| conjunto de quadros | `BodyFrameSet` |
| rig, peças do rig | `FighterRig`: `Skeleton2D` com sprites por osso, IK, tecidos (`ClothStrip`) e cabo |
| manequim | as peças de corpo do rig (`torso`, `head`, `hair`, `thigh`, `shin`, `boot`, `skirt`) desenhadas quando nenhum quadro é usado |
| representação corporal | o corpo de um lutador num quadro de jogo: o quadro desenhado **ou** o manequim. Braços, mãos, cabo, acessórios permitidos e efeitos não contam |
| partes pintadas | o que o quadro já mostra e o rig não desenha por cima (C3) |
| âncoras do quadro | pontos anatômicos em texels de cada quadro (C1) |
| espaço do corpo | origem na pelve, eixos girados pelo `torso_angle`, em u, +x para a frente e +y para baixo (convenção atual, ARCHITECTURE "Espaço dos braços") |
| perfil anatômico | `FighterAnatomy` (novo, plano 01) |
| perfil de animação | `MotionFamily`: as 9 famílias atuais |
| perfil de pose da arma | `WeaponPoseProfile` (novo, plano 01) |
| estilo de combate | `CombatStyleData` (novo, plano 02): comportamento de luta |
| estilo da História | `StoryStyleData` (novo, plano 02): pacote de experiência da protagonista |
| reprocessar | rodar o pipeline sobre as imagens-fonte existentes (`python tools/art/pipeline/run.py frames <id>`) |
| regenerar | pedir imagens-fonte novas ao gerador; só com aprovação, personagem por personagem |
| matriz | `godot --headless --path . --script res://tools/simulate.gd -- --matrix all --duels 12 --difficulty hard`; base atual: hit 50784, clash 2452, lock 114, press 2. É uma **impressão digital de regressão**, não uma medida de equilíbrio (PC.4) |
| ouro | arquivo de referência gerado pela 02-F0 (serialização canônica), comparado por texto |
| ferramenta de inspeção | `tools/inspect/` (03-F0) |

### PC.2 Conjuntos de validação

Os critérios das fases citam estes conjuntos. O que uma fase não cobrir é registrado no relatório com o motivo.

| Sigla | Conteúdo |
|---|---|
| **P18** | os 18 personagens com corpo desenhado: Guardião, Ancião, Predestinado, Coldre, Sombra, Sombra Desperta, Bastião, Forja, Espelho, Soberano, Haste, Eco, Brasa, Garça, Vespa, Ceifador, Corsária, Lince. O Predestinado Eclipse usa arte original e entra só onde indicado |
| **P6** | Vespa, Guardião, Sombra, Bastião, Garça, Forja (profundidade tick a tick) |
| **PA** | uma por configuração de arma: Guardião (simples, 2 mãos), Espelho (simples, 1 mão), Corsária (1 mão + blaster), Lince (1 mão + emissor no cabo), Coldre (2 mãos + coldre), Bastião (lâmina larga 1,35), Forja (lâmina muito larga 1,8), Sombra Desperta (lâmina larga, família Agressor), Vespa (duas lâminas simétricas), Brasa (longa + curta), Ceifador (bastão), Haste (haste) |
| **PT** | um personagem por tipo físico do perfil anatômico (`body_type`), definidos no fim da 01-F1a |
| **PS** | os 6 com escala ≠ 1: Vespa 0,97, Garça 0,98, Lince 0,99, Forja 1,04, Sombra Desperta 1,05, Bastião 1,06 |
| **Q12** | os 12 quadros: `guard`, `attack_1`–`3`, `defense`, `hit`, `walk_1`–`4`, `dodge_1`–`2` |
| **EV** | estados vivos: guarda parada; caminhada para a frente e para trás; cada passo da sequência de rápidos, em cada fase; forte; forte de avanço; forte em sequência (Vespa, Haste); Avanço com corte; rápido e forte aéreos; Investida descendente; pulo e pulo duplo; defesa contra rápido e contra forte; parry e parry perfeito; atingido por rápido e por forte; desequilíbrio; atordoado (quebra de guarda); esquiva no chão, aérea e com giro; esquiva de precisão segurada; disputa de lâminas; lançar poder; recuperação acrobática; finalização como vítima e como executor (uma por classe de arma) |
| **IA20** | IA × IA, 20 s por personagem contra a Sombra no Refino, dificuldade Difícil, luz da arena |
| **Luzes** | neutra (`CanvasModulate` branco, glow desligado, luz da lâmina zerada, `screen._powers.base_ambient` branco) e Refino; Cidadela (ambiente 0,30) nas fases de cor e luz |
| **Telas** | grade nativa; 720p e 1080p; Web (`tools/web/web_drive.js`, porta própria, id `dof-<sha>` conferido) no fechamento de 03-F1, 03-F7b, 03-F9, 01-F5a e 02-F2a |

### PC.3 Contratos C1–C5

O plano 03 é dono da especificação. A coluna "dono" diz quem implementa cada parte.

#### C1 — Âncoras do quadro (dono: 03-F3)

- **Consumidores:** 01-F2a (ombros), 03-F4 e 03-F5d (Eclipse), corte do pescoço (protagonista e corte de cabeça nas finalizações, 03-F3), ferramenta de inspeção; 02-F6 e 02-F7 indiretamente, pelo plano 01.
- **Dados:** `BodyFrame` ganha campos tipados `neck`, `eye`, `shoulder_front`, `shoulder_back` (`Vector2`, em texels da textura do quadro, origem no canto superior esquerdo, o mesmo espaço do `pivot`) e `eye_visible` (falso em quadro sem olho visível ou com máscara).
- **Conversão:** ponto no rig = posição do `DrawnBody` + (âncora − `pivot`) × tamanho do texel pela regra C5. O `DrawnBody` expõe essa função, e nenhum consumidor refaz a conta.
- **Origem:** detecção no pipeline. Ombro: topo da manga fechada, na borda do tronco à altura do peito, no referencial do tronco. Pescoço: menor largura entre cabeça e tronco. Olho: centróide dos pixels de olho **na imagem-fonte**, antes da redução, ou do glifo do Eclipse. Correções manuais ficam em `art/source/<id>/pilot_b/anchors.json` (versionado, porque o `.gitignore` só exclui PNG em `art/source`) e são aplicadas em todo reprocessamento; a ferramenta edita esse arquivo.
- **Não são fonte:** os ossos do rig e as âncoras do `poses.json`, que vêm da constante de `ArmGeometry`.
- **Validação:** âncora dentro da silhueta ou na borda; ombro abaixo do pescoço; olho dentro da cabeça.
- **Reserva:** sem quadro visível, o ombro vem do perfil anatômico (01) e o olho do Eclipse vem do cálculo atual pelo osso da cabeça. Nunca as duas fontes ao mesmo tempo.

#### C2 — Empunhadura em quatro níveis (dono: plano 01; dados na 01-F1b, comportamento na 01-F3)

- **Consumidores:** `PoseSolver`, `GuardTracker`, `HiltView`, `WeaponPose`, chaves de finalização (`PoseKey`), 02-F4 (mãos livres), 02-F6 (estratégias por arma).
- **Espaço:** espaço do corpo.

| Nível | Recurso | Define | Sem configuração |
|---|---|---|---|
| 1. Arma | `WeaponPoseProfile`, por classe de `WeaponData` e mãos da empunhadura | posição padrão e faixa permitida de cada mão no cabo; ancoragem do cabo à mão principal; espaçamento físico de haste e bastão; segunda lâmina (DUAL) ou ponta oposta (STAFF) | não pode faltar: um perfil por combinação usada no elenco (SINGLE de 1 e de 2 mãos, DUAL, LANCE, STAFF), com os valores atuais de `WeaponPose`. Teste de dados reprova combinação sem perfil |
| 2. Família | `MotionFamily` | posição escolhida dentro da faixa do nível 1 (mão de trás no pomo do Guardião), mão livre, troca de mão da Dançarina | usa a posição padrão do nível 1. Valor fora da faixa reprova no teste de dados, sem correção silenciosa em execução |
| 3. Personagem | `FighterAnatomy.grip_adjust` | deslocamento pequeno por anatomia ([R] limite proposto: ±2 px renderizados) | (0, 0) |
| 4. Alvo de pose | `PoseKey.grip`/`off_hand`, trilha de golpe, curvas de golpe, `MotionFamily.block_*_grip`, `CharacterData.guard_grip`, reação, reserva `threat_line` | para onde vai o ponto de empunhadura principal | prioridade atual do solver: trilha de finalização ou introdução > trilha de golpe-assinatura > alvo do estado > reserva da família; sem nenhum, a guarda do personagem |

- **Precedência:** posição da mão no cabo = padrão do nível 1 → trocada pelo nível 2, se definido → + nível 3. O nível 4 move o ponto de empunhadura principal; a mão de trás e a segunda lâmina derivam dos níveis 1–3. Tudo passa por `ArmGeometry.constrain`, com os ombros de C1.
- **Na textura da mão:** um texel de empunhadura, por onde passa o eixo do cabo.
- **Mãos da empunhadura × mãos livres.** `WeaponData.hands` (1 ou 2) é a empunhadura padrão, só de apresentação. "Mãos livres", requisito de finalização, é **derivado** e nunca guardado: 2 − mãos ocupadas por lâminas (DUAL 2; as outras 1) − 1 se o sidearm é blaster na mão (`BLASTER`). `HOLSTER` e `HILT_EMITTER` não ocupam mão. Resultado hoje: lâmina simples (qualquer largura e empunhadura), haste e bastão = 1; Corsária e DUAL = 0. Isso reproduz quem usa "Duas lâminas" hoje, Haste incluída.
- **Lâmina larga é geometria** (`blade_width`), não classe de arma. Não existe `WeaponData.Kind.HEAVY`.
- **Proibido:** coordenada física de mão ou cabo fora dos níveis 1 e 3.

#### C3 — Composição, partes pintadas e representação única (dono: 03-F2 e 03-F11)

- **Consumidores:** `FighterRig`, `DrawnBody`, `FinisherPlayer`, `Afterimages`, `FighterReflection`, troca de traje, protagonista (`drawn_head = false`), acessórios temporários da introdução, ferramenta.
- **Dados:** `BodyFrameSet.painted_parts` (`PackedStringArray`), gravado pelo pipeline, substitui `parts` + `baked_parts` (adaptador até a 02-F10). Tecido pintado só em parte declara até onde está pintado (`painted_cloth`: nome → fração do comprimento a partir da âncora); o rig desenha só o restante. A declaração é manual por personagem, no manifesto de origem do pipeline.
- **Regra única de visibilidade no `FighterRig`:** a peça aparece se está no traje (`costume.parts_for`), não está cortada e não está pintada enquanto o quadro está visível.
- **Caminhos em que a regra é recalculada:** `build`; troca de quadro e troca quadro ↔ manequim; troca de estado (categoria); `sever`; `restore`; troca de traje; acessórios da introdução (`wear_intro_cloak`, `remove_intro_cloak`); modo de cabeça da protagonista; criação das cópias do `FinisherPlayer`.
- **Cópias de finalização:** cada cópia (`FinisherPlayer._new_piece`) recebe do rig principal o estado de corte (`_cuts`, bloqueio do quadro), o quadro e a categoria atuais, o traje e as partes visíveis, a prótese e o ferimento.
- **Mantido:** `BodyFrameSet.fits` (traje que esconde uma parte pintada não usa o quadro).
- **Mapa de categorias (task 99, 21/11/2026, aguarda aprovação do autor jogando):** `BodyFrameSet.STATE_CATEGORIES` dá `guard` a lançar e canalizar poder e o grupo `airborne` ao pulo (`BodyFrameSet.CATEGORY_GROUPS`: quadros `dodge` e `attack`, cada um com o limite da própria categoria); permanência, tempo mínimo e histerese não mudam. A esquiva aérea continua no manequim (nenhuma categoria cabe; quadro novo só por D9). Toda cobertura do rosto que o quadro pinta (capuz, máscara) está também nas peças padrão da arte, para o manequim não mudar o rosto (máscara da Sombra Desperta).
- **Categoria pelo clipe (task 117, plano 05, 25/11/2026, aprovada pelo autor em 26/11/2026):** nos estados de reação (`HIT`, `STAGGERED`, `STUNNED`, `HELD`), o clipe de reação ativo declara a categoria preferida (`ReactionClip.frame_category`; um clipe em `hit` deixa a do estado) e o `BodyFrameSet` usa a categoria do estado como reserva (`nearest` e `accepts` com `reserve`) antes do manequim; `HELD`, que não tem categoria de estado, só usa quadro quando o clipe declara uma (frio: `attack`; Estrangular: grupo `airborne`, quadros de esquiva e ataque, porque o corpo sobe). Permanência, tempo mínimo e histerese não mudam.
- **Permitido sobre o quadro:** braços, mãos (`hand`, `hand_open`), cabo, sidearm e blaster carregado, acessórios do traje que o quadro não mostra, pontas dinâmicas declaradas, marcas de corte e efeitos. Qualquer outra peça visível é defeito.
- **Representação corporal única** (invariante, 03-F11):
  - em cada lutador e em cada cópia, no máximo uma representação corporal por quadro de jogo: nunca quadro e manequim juntos, nem pedaço de um com pedaço do outro;
  - o quadro só aparece se for coerente com a pose, pela regra explícita de seleção da 03-F11b (categoria do estado e limite de distância), nunca por busca livre em todos os quadros para estados que têm categoria;
  - trocas quadro ↔ manequim respeitam histerese e tempo mínimo, e são medidas (trocas por segundo);
  - nenhuma outra instância de `FighterRig` visível no duelo além dos dois lutadores e das cópias ativas de finalização.
- **Efeitos intencionais**, preservados e distintos de duplicação: imagens residuais (silhueta tingida pelo shader `silhouette.gdshader`, alfa ≤ 0,35, 0,22 s, em esquiva, esquiva segurada e avanço com corte); reflexo no chão (abaixo da linha do chão, escurecido); brilho de esquiva. A ferramenta classifica cada silhueta extra como corpo duplicado (corpo neutro renderizado, duas instâncias ativas, quadro e manequim juntos), problema de ordem de desenho ou camada, peça do manequim, acessório duplicado, acessório legítimo de traje alternativo, imagem residual, reflexo ou efeito. Corrigir peças pintadas não encerra a verificação de corpo duplicado.

#### C4 — Quem guarda cada dado (um dado, um recurso)

| Dado | Recurso | Dono |
|---|---|---|
| tipo físico, espessura do braço e do antebraço, mão, ombro de reserva, ajuste individual de empunhadura | `FighterAnatomy` (novo) | 01 |
| comprimentos dos membros | `FighterArt.dims` (existente) | 01 ajusta; o pipeline grava |
| âncoras por quadro | `BodyFrame` | 03 |
| partes pintadas | `BodyFrameSet` | 03 |
| presença e posição do olho | os próprios quadros (âncora `eye`, `eye_visible`); Eclipse em `CharacterData.eclipse_eyes`; manter o olho escuro é configuração do personagem no pipeline. Não existe campo de estilo de olho no perfil anatômico | 03 |
| postura, swing, guarda, acrobacia, estilo de empunhadura na faixa da arma, reações | `MotionFamily` (perfil de animação) | 02; o grupo de braço e IK (`arm_reach`, `arm_extension`, `arm_fold_margin`, preferências de cotovelo) é do 01 |
| pontos físicos de empunhadura, ancoragem do cabo, espaçamento de haste e bastão, segunda lâmina | `WeaponPoseProfile` (novo) | 01 cria; a 02-F6 lê |
| classe, mãos da empunhadura, lâminas, geometria, sidearm | `WeaponData` | 02 |
| sequência, golpes, cadência, rotas, cancelamentos, defesa, pool padrão de finalizações, viés de IA | `CombatStyleData` (novo) | 02 |
| pool de finalizações | `FinisherPool` (novo); padrão no estilo, sobrescrita no `CharacterData` | 02 |
| pacote de experiência da protagonista | `StoryStyleData` (novo) | 02 |

#### C5 — Escala única e espaço de render (dono: 03-F1)

- Grade: 1 pixel = 1,5 u (`EffectsConfig.units_per_pixel`).
- A escala do personagem s (`FighterArt.dims.scale`) vale para a **geometria** do esqueleto (posições e comprimentos dos ossos), não para o tamanho do texel. Nada aplica s duas vezes.
- Toda textura do lutador, em repouso (sem rotação), aparece a 1 texel = 1 pixel da grade: quadros (compensação no `DrawnBody`, 03-F1); braços e mãos (gerados no tamanho renderizado, 01-F2b); demais peças auditadas na 03-F1 (escondidas por C3, reprocessadas, ou aceitas quando giram).
- O deslocamento dos pés (`DrawnBody._foot_shift` contra `BodyFrame.foot_drop`) e a emenda do ombro (`foot_follow_limit`) são calculados no mesmo espaço do quadro.
- Peças que giram: nearest com snap, como hoje. O achatamento horizontal dos giros (`_turn_factor`) é efeito de design (ART_DIRECTION), validado por leitura, não por igualdade de pixels.
- Import: sem perdas, sem mipmaps, filtro nearest; G = slot/7 e B = emissão (`fighter_material.gdshader:35-37`) preservados; nenhuma compressão em mapa de material.
- Tela: ampliação inteira 2× em 720p e 3× em 1080p (sharp bilinear); validar nas duas e na Web.

### PC.4 Métricas comuns

| Métrica | Definição | Uso |
|---|---|---|
| % corpo desenhado | quadros de jogo com `DrawnBody` visível ÷ total (métrica das tasks 35–45, ≥ 95%) | registrada, mas deixa de ser critério a partir da 03-F11b, porque um quadro fora de pose conta como sucesso |
| % corpo desenhado coerente | quadros com `DrawnBody` visível, quadro escolhido pela regra da 03-F11b e nenhuma peça do manequim visível ÷ total | critério a partir da 03-F11b; patamar aprovado em D9 |
| trocas por segundo | trocas de quadro e trocas quadro ↔ manequim, em IA20 | não pode piorar em relação à linha de base |
| duplicação | ticks com mais de uma representação corporal (C3) | zero |
| sobras | peças fora da lista permitida com o quadro visível (C3) | zero, depois da 03-F2 |
| matriz | impressão digital de regressão (12 duelos por par). Intervalo de 95% numa taxa de 50% com 12 duelos: ±28 pontos | idêntica até a 02-F8; não serve para julgar equilíbrio |
| equilíbrio | método da D5 (plano 02, seção 10.4) | só na 02-F9 |

### PC.5 Sequência de execução

Uma fase só começa quando **todas** as entregas e decisões da coluna "Começa quando" existem. Uma entrega existe quando a fase está concluída: critério de conclusão atendido, testes e ouros verdes, capturas registradas e, se for portão (PC.10), aprovação do autor registrada no ROADMAP. Uma decisão existe quando a resposta está registrada em PC.8. "Paralelo seguro" exige arquivos disjuntos (PC.6) e nenhum contrato em comum ainda aberto.

| Etapa | Fase | Entrega | Começa quando | Paralelo seguro com |
|---|---|---|---|---|
| E0 | 03-F0 | ferramenta de inspeção e linha de base | — | 02-F0 |
| E0 | 02-F0 | rede de segurança da simulação (ouros) | — | 03-F0, 01-F0, 03-F11a |
| E0 | 01-F0 | auditoria da Rodada 1 em execução | 03-F0 | 02-F0, 03-F11a, 02-F1 |
| E0 | 03-F11a | diagnóstico da duplicação corporal | 03-F0 | 01-F0, 02-F0 |
| E1 | 03-F1 | escala única | 03-F0 | 02-F1, 02-F2a, 01-F1a, 01-F5a |
| E1 | 03-F11b | representação corporal única | 03-F1, 03-F11a; D9 se a cobertura cair | 02-F1, 02-F2a, 01-F1a, 01-F5a |
| E1 | 03-F2a → 03-F2d | partes pintadas, tecidos, cortes e cópias | 03-F11b; D8 para 03-F2c | 02-F1, 02-F2a, 02-F2b, 01-F1a, 01-F5a |
| E1 | 03-F3 | âncoras do quadro | 03-F2 | 02-F2b, 02-F4, 02-F5, 01-F1b |
| E1 | 03-F4 | círculo do Eclipse ancorado | 03-F3; 01-F5a fora de `blade_view.gd`; D8 | 02-F4, 02-F5, 01-F1b |
| E1 | 02-F1a | `WeaponData.hands` (só dado) | 02-F0 | fases visuais |
| E1 | 02-F1b → 02-F1c | `FinisherPool` no personagem; regra única de duas lâminas | 02-F0 | fases visuais, 02-F1a |
| E1 | 02-F1d | documentação e dados sem uso | 02-F0 | qualquer |
| E1 | 02-F1e | Desafio de parry | D4 | qualquer |
| E1 | 02-F2a | som e efeito de impacto | 02-F0 | fases visuais |
| E1 | 02-F2b → 02-F2c | leitura do corpo; recuo do atacante | 02-F0, 03-F11b | 03-F2, 03-F3 |
| E1 | 01-F1a | perfil anatômico, sem mudança visual | 01-F0 (portão aprovado) | 03-F1, 03-F11b; nunca junto com quem reprocessa `assets/characters/*_drawn/` (referência no `FighterArt`) nem com 02-F1a e 02-F1b (referência no `CharacterData`) |
| E1 | 01-F5a | camadas da lâmina | 01-F0 (portão aprovado); nunca junto com 03-F4 ou 03-F5d | 03-F1, 03-F11b, 03-F2 |
| E2 | 01-F1b | perfil de pose da arma | 01-F1a, 02-F1a | 03-F3, 03-F4 |
| E2 | 02-F3 | relógio das finalizações | 03-F2d; 02-F2c concluída | 02-F4, 02-F5, 01-F2 |
| E2 | 02-F4a → 02-F4b | finalizações por requisitos | 02-F1b, 02-F1c | 02-F5, fases visuais |
| E2 | 02-F5a | resolvedor com identidade | 02-F0, 02-F1a, 02-F1b | 02-F4 |
| E2 | 02-F5b → 02-F5c | estilos de combate; remoção de duplicações | 02-F5a, D3 | 02-F4 |
| E2 | 02-F5d | leitores de mãos e de pool migrados | 02-F5a; nunca junto com 01-F4 | 02-F4 |
| E2 | 01-F2a | ombros pelas âncoras | 01-F1a, 03-F1, 03-F3 | 01-F2b, 02-F4, 02-F5a–c |
| E2 | 01-F2b → 01-F2c | espessura e juntas; comprimentos | 01-F1a, 03-F1, 03-F3; pipeline livre | 01-F2a |
| E2 | 01-F3 | empunhaduras | 01-F1b, 01-F2a, 01-F2b | 02-F4, 02-F5a–c |
| E2 | 01-F4 | movimento nos estados | 01-F3, 02-F2b | 01-F5b |
| E2 | 01-F5b | cabo e conexão com a mão | 01-F3 | 01-F4 |
| E2 | 01-F6 | portão do modelo corporal | 01-F4, 01-F5a, 01-F5b, saída da E1 | 03-F5 |
| E3 | 03-F5a → 03-F5e | pipeline do rosto | 03-F2b, 03-F3, 03-F4; pipeline livre (nunca junto com 01-F2b/c) | 01-F2a, 01-F3, 01-F4 |
| E3 | 03-F6a → 03-F7a | protótipo de paleta e de rampa | 03-F5 | E2 |
| E3 | 03-F6b → 03-F7b | expansão da paleta e da rampa | D6 aprovada | — |
| E3 | 03-F8 | cinco rostos sem olho | 03-F5, D1, e 03-F6b concluída ou D6 recusada | — |
| E3 | 03-F9 | luz no rosto | D7, e 03-F7b concluída ou D6 recusada | — |
| E4 | 02-F6a → 02-F6b | poses por arma; trilhas por golpe | 02-F5d, 01-F6, 03-F2 | 02-F8 |
| E4 | 02-F7 | reações por força e direção | 01-F6, 02-F2b, 03-F11b; nunca junto com 02-F6 | 02-F8 |
| E4 | 02-F8a → 02-F8b | estilos da História como recurso | 02-F5a | 02-F6, 02-F7 |
| E5 | 02-F9.1 a 02-F9.5 | itens de gameplay, um por vez | 02-F0, 02-F5b, D5, item anterior aprovado | — |
| E5 | 02-F4c | finalizações novas | 02-F4b, 01-F3, 03-F2 | 02-F8c |
| E5 | 02-F6c | fortes com poses próprias | 02-F6a; D9 se pedir quadro novo | — |
| E5 | 02-F8c | estilos novos da História, um por vez | 02-F8b, 02-F5b, 01-F6 | 02-F4c |
| E5 | 03-F10 | padrão visual de novos personagens | 03-F5, 03-F9, 01-F6 (a D2 é respondida depois da medição, no primeiro passo da fase) | — |
| E5 | 02-F10 | limpeza | 02-F4b, 02-F5d, 03-F2a e todos os leitores antigos migrados | — |

**Verificações explícitas:**
- a ferramenta (03-F0) vem antes da Rodada 1 (01-F0);
- o portão da Rodada 1 (relatório da 01-F0 aprovado) vem antes de qualquer correção do plano 01 (01-F1 a 01-F5);
- `WeaponData.hands` (02-F1a) vem antes do perfil de pose da arma (01-F1b), e a 01-F1 só é concluída com a 01-F1b. O perfil anatômico (01-F1a) não consome o campo e pode começar antes;
- a duplicação do corpo (03-F11b) e as peças pintadas (03-F2) são fechadas separadamente; a saída da E1 exige as duas;
- escala e partes pintadas (03-F1, 03-F2b) vêm antes do pipeline do rosto (03-F5);
- âncoras (03-F3) vêm antes de ombros (01-F2a), Eclipse (03-F4, 03-F5d) e corte do pescoço;
- perfil anatômico e empunhaduras (01-F1, 01-F3) vêm antes das poses por arma (02-F6);
- 03-F2d vem antes da sincronização das finalizações (02-F3);
- 01-F6 vem antes de 02-F6, 02-F7 e 02-F8c;
- 02-F5 vem antes de 02-F6, 02-F8 e 02-F9.

**Dependências entre planos e como verificar antes de começar.** A primeira task de cada fase confere a linha correspondente e registra o resultado.

| Dependência | Entrega exigida | Verificação |
|---|---|---|
| 03-F0 → 01-F0, 03-F11a | ferramenta com os modos `sheet`, `overlay`, `layers`, `live`, `finisher`, `compare` e `ghost`, e linha de base | comandos documentados em ARCHITECTURE; SHA da linha de base registrado; `tools/inspect/tests` e `test_visual_contract.gd` verdes |
| 01-F0 → 01-F1a, 01-F5a e todo o resto do plano 01 | relatório da Rodada 1 | seção "Resultados da Rodada 1" no plano 01 e aprovação do autor registrada no ROADMAP (portão) |
| **02-F1a → 01-F1b** (e, por ela, a conclusão da 01-F1) | `WeaponData.hands` preenchido em todo o elenco | o teste de equivalência `hands` × mãos da família passa; o ouro do personagem mostra diff só do campo novo; nenhuma task da 01-F1a lê o campo |
| 03-F1 → 01-F2a, 01-F2b | escala única | teste de escala líquida do `test_drawn_body.gd` verde, sem exceção na catraca |
| 03-F3 → 01-F2a, 03-F4, 03-F5 | âncoras nos 216 quadros | teste de dados das âncoras verde, sem exceção; função de conversão exposta pelo `DrawnBody` |
| 03-F11b → 02-F2b, 02-F7, saída da E1 | regra de seleção e representação única | teste headless da 03-F11b verde; modo `ghost` com zero duplicações em P18 × EV |
| 03-F2d → 02-F3 | cópias com o estado do rig principal | teste das cópias em `test_finisher_presentation.gd` verde |
| 01-F1b e 01-F3 → 02-F4c, 02-F6 | perfil de pose da arma e empunhaduras | testes de dados dos perfis e de eixo do cabo × mão verdes |
| 01-F6 → 02-F6, 02-F7, 02-F8c, 03-F10 | modelo corporal aprovado | aprovação do autor registrada no ROADMAP |
| 02-F0 → todas as fases do plano 02 | ouros | ouros gerados e estáveis em dois processos |
| 02-F5a → 02-F8 | resolvedor | ouro do personagem igual; teste "origem intacta" verde |
| 02-F5d → 02-F6 | leitores migrados | busca sem leitor de `MotionFamily.grip`; capturas de PA iguais |
| Dn → fase bloqueada | resposta do autor | coluna "Situação" da decisão em PC.8 preenchida com a resposta e a data |

**Sem ciclo:** o plano 01 só consome do 02 o campo `WeaponData.hands` (02-F1a), e o plano 02 só consome o 01 a partir da 01-F6 (e da 01-F3 na 02-F4c).

### PC.6 Arquivos compartilhados: não editar em paralelo

| Arquivo ou pasta | Fases que tocam |
|---|---|
| `presentation/fighters/fighter_rig.gd` | 03-F1, 03-F11b, 03-F2, 03-F3, 03-F4, 01-F2a, 01-F3 |
| `presentation/fighters/drawn_body.gd`, `body_frame_set.gd`, `body_frame.gd` | 03-F1, 03-F11b, 03-F2, 03-F3, 01-F2a |
| `presentation/fighters/arm_geometry.gd`, `two_bone_ik.gd` | 01-F1a, 01-F2a, 01-F4 |
| `presentation/fighters/weapon_pose.gd`, `hilt_view.gd`, `hilt_painter.gd` | 01-F1b, 01-F3, 01-F5b |
| `presentation/fighters/pose_solver.gd` | 02-F2b, 01-F4, 02-F5d, 02-F6, 02-F7 |
| `presentation/fighters/fighter_view.gd` | 02-F2b, 02-F2c, 02-F3, 02-F7, 03-F4 |
| `presentation/fighters/finisher_player.gd`, `presentation/tick_runner.gd` | 03-F2d, 02-F3 |
| `presentation/fighters/blade_view.gd` | 01-F5a, 03-F4, 03-F5d |
| `presentation/fighters/afterimages.gd` | 03-F11b (só se a causa B4 se confirmar) |
| `presentation/fighters/fighter_material.gdshader`, `palette_bake.gd` | 03-F7a, 03-F7b, 03-F9 |
| `tools/art/pipeline/`, `assets/characters/*_drawn/`, `art/source/*/pilot_b/anchors.json` | 03-F2, 03-F3, 03-F5, 03-F6, 03-F8, 01-F2b, 01-F2c; 01-F1a (só os `art.tres`, se a referência ao perfil ficar no `FighterArt`). Um agente por vez |
| `data/characters/*/*.tres` (personagem e trajes) | 02-F1a, 02-F1b, 02-F5, 02-F9, 03-F5a (cor do olho nos trajes), 03-F6b, 03-F7b; 01-F1a (só se a referência ao perfil ficar no `CharacterData`) |
| `data/families/*.tres` | 01-F1b, 01-F4, 02-F5d, 02-F6, 02-F7 |
| `simulation/combat/consequences.gd`, `simulation/match_simulation.gd` | 02-F0 (opcional), 02-F1b, 02-F1c, 02-F4 |
| `data/finisher*.gd`, `data/finishers/` | 02-F1c, 02-F4 |
| `tools/inspect/` | 03-F0 (dono), 03-F3 (edição de âncoras); outras fases só acrescentam modos, com aviso ao dono |

### PC.7 Proteções de compatibilidade

- **Modos:** IDs de missões, notas e recompensas de Operações, Naves, Caçadas e Desafios não mudam. Infiltração, Incursão e Naves não mudam de gameplay, e os valores do `CombatConfig` que elas leem (`parry_window`, `parry_lockout`, `perfect_parry_window`, multiplicadores de Ira) ficam congelados por teste.
- **Saves:** índice dos estilos da História (Técnica 0, Fúria 1, Voo 2, Coldre 3; estilo novo só no fim); recorde do Desafio de parry (`SaveService.parry_best`); formato de `settings.cfg` e do save da campanha.
- **Personagens e armas:** ids, ordem e ids dos trajes, cores e chaves de texto; valores atuais de `WeaponData`; campos novos têm padrão que reproduz o atual.
- **Apresentação:** imagens residuais, reflexos e brilho de esquiva; import sem perdas e sem mipmaps; filtro nearest; G = slot/7 e B = emissão; as escolhas artísticas registradas (D8).
- **Simulação:** as três simulações separadas; `Intent`, `FighterState` (lido pela apresentação), `CombatEvent`, ordem do tick, snapshot e 60 Hz determinísticos; resolvedores e máquina de estados.
- **Regra de migração de dados:**
  1. adaptador enquanto houver leitor antigo;
  2. ouro provando igualdade antes e depois;
  3. um commit por passo;
  4. rollback = reverter o commit do passo. Ouro ou matriz divergente bloqueia o passo seguinte até a divergência ser explicada;
  5. campo novo entra no ouro num commit próprio, com o diff limitado às linhas do campo novo.

### PC.8 Decisões pendentes do autor

**Nenhuma destas está aprovada.** O agente apresenta recomendação técnica, mas não trata nenhuma escolha como decidida. As recomendações que o próprio autor fez na avaliação de 12/11/2026 estão registradas como recomendação ou condição, não como aprovação. A fase que depende de uma decisão não começa (ou não fecha, conforme a coluna "Bloqueia") antes da resposta. Quando o autor decidir, a resposta e a data entram na coluna "Situação".

| Id | Decisão | Recomendação, alternativas e condições | Impacto | Bloqueia | Situação |
|---|---|---|---|---|---|
| **D1** | Cinco rostos sem olho já na fonte (Corsária, Lince, Ancião, Predestinado, Coldre) | **Recomendação (também do autor):** retoque manual, um personagem por vez, em cópias das fontes. Alternativa: regenerar só as cabeças. **Não há autorização para regenerar as cabeças automaticamente** | retoque: custo manual, identidade preservada; regenerar: menos trabalho por rosto, risco de perder a identidade aprovada e de variar entre quadros | 03-F8 | **aprovada (13/11/2026): (a) retoque manual, um personagem por vez, em cópias das fontes** |
| **D2** | Altura da cabeça na direção de arte (hoje "~11 px", `design/ART_DIRECTION.md:16`) | **Direção do autor:** atualizar para 14–16 px **se** a comparação com os lotes aprovados confirmar. **Medição de confirmação** (03-F10, depois da 03-F3): do topo do cabelo à âncora `neck`, no quadro `guard`, nos rostos descobertos de P18 (sem capuz nem máscara). Confirma se todos ficarem em 14–16 px ±1 px; senão, a faixa medida volta ao autor como alternativa. Medidas atuais só indicativas: Rodada 2 [O] 14–18 px; esta revisão [M] 15–18 px do topo do quadro à menor largura do pescoço (Guardião 15, Corsária 16, Eco 17, Vespa 17, Bastião 18, Predestinado 18, Coldre 18, Haste 18), método que inclui parte do pescoço | só documento; nenhum personagem existente muda | fechamento da 03-F10 | **respondida pelo autor em 19/11/2026:** medição da task 88 (13,5–18,5 px nos 12 descobertos, mediana 15; Bastião 18,5 e Forja 17,5 fora); regra: **14–16 px, Colosso até 19** |
| **D3** | Estilo principal de cada personagem (plano 02, D.5) | **Recomendação:** Vespa Agressiva, Eco Técnico, Brasa Defensiva; demais na tabela D.5. Aguarda aprovação | nenhum comportamento muda: os valores atuais ficam como sobrescritas. Vale só como padrão para conteúdo novo | 02-F5b, 02-F8c | **aprovada integralmente (13/11/2026):** estilos da tabela D.5 sem alteração; valem como padrão para conteúdo novo, preservando sobrescritas e comportamentos atuais |
| **D4** | Desafio de parry: GAME_DESIGN §9 diz que o modo não tem exaustão, ferimento, disputa nem finalizações; o código só liga `endless` e desliga poderes (`modes/parry_challenge_mode.gd:18-20`) | **A divergência é resolvida antes de qualquer alteração do modo.** (a) **Seguir o documento:** desligar as quatro regras. O jogador não se cansa nem é interrompido por disputa, a pontuação tende a subir, e o recorde salvo (`parry_best`) deixa de ser comparável (exige estratégia: manter, zerar ou separar a chave). (b) **Alinhar o documento ao código:** nenhum gameplay muda e o recorde continua comparável. **Recomendação técnica:** (b) | (a) muda gameplay e um dado salvo; (b) só texto | 02-F1e | **aprovada (13/11/2026): (b) alinhar o documento ao código;** as quatro regras ficam ligadas e os recordes existentes continuam válidos |
| **D5** | Faixa de equilíbrio da 02-F9 | **Referência inicial de avaliação, não aprovação automática de qualquer mudança:** 40–60% de vitória por par. Método no plano 02, seção 10.4 (amostra mínima por par, intervalo de confiança, confrontos representativos, playtest do autor). Cada item continua precisando da aprovação explícita do autor | define quando um item de gameplay pode ser levado à aprovação | cada item da 02-F9 | **aprovada (13/11/2026): 40–60% como referência;** intervalo de 95%, amostra adicional quando necessário, playtest obrigatório nos três pares; resultados separados por lado e por dificuldade, sem misturar Normal e Difícil |
| **D6** | Pele e cabelo com 3 tons e rampa por slot no shader | **Só o protótipo está autorizado** (03-F6a, 03-F7a), num subconjunto representativo, com antes/depois, ΔE ≤ 3 na luz neutra quando aplicável (não substitui a inspeção visual), canal G preservado, `PaletteBake`, Operações, Arsenal e trajes conferidos. Expansão só com aprovação visual; se o protótipo não convencer, a expansão para e a alternativa é revista | altera todos os trajes; risco médio a alto | 03-F6b, 03-F7b; afeta 03-F8 e 03-F9 | **aprovada (17/11/2026): rampa por slot no shader para todos os trajes**; terceiro tom só onde a fonte tem massa tonal correspondente, sem inventar tons; critério de ΔE revisto para **≤ 5** na luz neutra (5–6 tolerável com justificativa de luz, relevo ou quadro e aprovação visual; acima de 6, investigar); prioridade é a fidelidade à fonte; implementação reversível (traje sem rampa renderiza como antes) e trajes que não precisam de correção preservados |
| **D7** | Luz da lâmina no rosto | **A decisão fica pendente até a comparação em execução.** (a) aceitar como está: máximo brilho, o rosto perde olho e boca (12–27 cores viram 66–131); (b) degraus no shader: luz em 2–3 níveis, leitura de pixel art, vale para o corpo todo; (c) teto de tinta na pele: limita a mistura nos slots de pele e olho, preserva o rosto, menos dramático; (d) relevo no normal do quadro: hoje o interior tem normal plana (`tools/art/pipeline/frames.py:17`); a luz pegaria volumes em vez de lavar o rosto; custo no pipeline. **Recomendação:** rodar (b) e (c) no jogo junto com o protótipo da D6, no Refino e na Cidadela, e só então decidir | direção de arte da luz ("a lâmina iluminando rostos") | 03-F9 | **aprovada (17/11/2026): (c) teto de intensidade só na pele e nos olhos**; a luz da lâmina continua perceptível, sem lavar as cores nem a leitura do rosto; iluminação geral do personagem, traje e resto do corpo sem mudança |
| **D8** | Elementos artísticos | (a) guarda alta de Bastião e Forja: **mantida**, nenhuma fase altera. (b) halo do Soberano: proposta "só a fenda, sem disco" (diretriz de 12/11: evitar disco marrom), aprovação visual na 03-F4. (c) capa, cachecol e faixa: decisão por acessório na 03-F2c (esconder, ponta dinâmica ou manter). (d) efeito do Eclipse sobre máscara: proposta "nenhum efeito com máscara" (diretriz de 12/11), conferido na 03-F4. (e) lâmina vertical do Espelho e as outras escolhas do ART_DIRECTION: nenhuma fase altera | nenhum elemento artístico sai sem aprovação | 03-F2c, 03-F4 | **(c) respondida (16/11/2026): ponta dinâmica em todos os acessórios** (capas da Sombra, Sombra Desperta, Espelho e Soberano; faixas da Brasa e do Ceifador; cachecol da Garça), com as frações da comparação da task 34 (0,75 nas capas, 0,5 nas faixas e no cachecol); (b) e (d) pendentes |
| **D9** | Cobertura de quadros (condicional: só se a 03-F11b reduzir a % de corpo desenhado coerente) | (a) aceitar o manequim nos estados sem quadro coerente; (b) pedir quadros novos (forte, aéreo, disputa, poder) por personagem ao gerador, regeneração pontual aprovada; e definir o novo patamar da métrica | (a) mais manequim em tela; (b) custo de arte por personagem | fechamento da 03-F11b; quadros novos da 02-F6c e da 02-F7 | **respondida (15/11/2026): (a)**, manequim nos estados sem quadro coerente, sem quadros novos; **novo patamar da % de corpo desenhado coerente: 69,1%** em P18 × EV (luz neutra, semente 7), medido na task 24 com a regra da 03-F11b (patamar calculado sobre a linha de base: 69,87%); aceitas trocas por segundo do IA20 acima da linha de base em até 0,25/s (Sombra Desperta, Forja, Lince) |

### PC.9 Escopo excluído e adiado

**Fora do escopo.** Não são objetivos desta iniciativa, salvo justificativa nova aprovada; o que parecer necessário vira decisão pendente com impacto, nunca entra em silêncio.

1. Reescrita do motor de combate (`MatchSimulation`, `FighterState`, ordem do tick, estados, resolvedores, snapshot) ou mudança no determinismo.
2. Substituição do sistema atual de braços em todo o elenco (por sprites articulados, segmentos por código ou animação manual) e das poses procedurais por animação manual.
3. Regeneração de todos os sprites ou rostos (só retoque ou regeneração pontual aprovada: D1, D9).
4. Recriação do pipeline gráfico sem diagnóstico.
5. Framework genérico de habilidades.
6. Todas as combinações possíveis de arma e estilo.
7. Finalização exclusiva obrigatória por personagem em todas as categorias.
8. Juggles, alto/baixo, barra de postura ou dano por chip.
9. Mudança de gameplay em Infiltração, Incursão ou Combate de naves.
10. Remoção indiscriminada de capas e acessórios dinâmicos.
11. Remoção de imagens residuais e reflexos intencionais.
12. Mudança de equilíbrio simultânea no elenco inteiro.
13. Mudança em saves sem estratégia de compatibilidade.
14. Migração destrutiva de dados sem adaptador e testes.
15. Estilos novos da História em lote, sem validação individual.
16. Classe de arma `HEAVY`.
17. Modificador genérico por nome de campo (`CombatModifier`).
18. Tags livres nos requisitos de finalização.
19. Assinatura obrigatória de cada personagem em cada camada.
20. Refatoração ampla sem necessidade comprovada.
21. Expansão da paleta ou da rampa do shader para todo o elenco antes do protótipo aprovado (D6).

**Confirmados pelo autor na avaliação de 12/11/2026** ("o que eu não faria agora"): itens 1 (simulação de 60 Hz e contratos centrais), 2, 3, 9, 12, 16, 17, 19 e 21; e manter os adiados abaixo fora do escopo.

**Adiados**, com o motivo. Nenhum é requisito implícito de outra fase.

| Item | Motivo |
|---|---|
| troca de fase da Caçada dentro da simulação | refatoração sem ganho para os objetivos; o comportamento já é determinístico |
| galeria escrevendo em `sim.rules` | ferramenta de vitrine, sem efeito em partida real |
| janelas de parry por personagem nas Operações | mudaria o gameplay das Operações (item 9) |
| erro de tempo da IA no parry | mudança de IA sem evidência de playtest |
| `opponent_of` como provedor de alvo | só serve às Fases de ação, fora desta evolução |
| comprimento da lâmina na hitbox | exige decisão de design; o alcance é `MoveData.reach` |
| mudar hitstop e knockback | são valores da simulação; mudança de ritmo só como item aprovado da 02-F9 |

### PC.10 Portões do autor e saída das etapas

**Portões** (a sequência para até a aprovação): relatório da Rodada 1 (01-F0); tipos físicos da 01-F1a; lotes de braços da 01-F2b; 01-F4 (silhueta); 01-F6; 03-F2c (cada acessório); 03-F2d (aparência das finalizações); 03-F4 (halo do Soberano, máscara); 03-F5e (folha antes/depois por lote); D6 (protótipo); 03-F8 (cada rosto); 03-F9; 02-F2a e 02-F2b (sensação); 02-F6c; cada item da 02-F9 (nova linha de base); cada estilo novo da 02-F8c; cada finalização nova da 02-F4c. E as decisões D1–D9 nas fases que elas bloqueiam.

**Saída das etapas:**

| Etapa | Critério |
|---|---|
| E0 | a ferramenta reproduz os defeitos conhecidos da Rodada 2 e a duplicação corporal (ou registra que não a reproduziu e com que cobertura); ouros da simulação estáveis em dois processos; relatório da Rodada 1 aprovado (portão 01-F0) |
| E1 | representação corporal única (03-F11b) **e** zero sobras (03-F2) em P18 × EV × Luzes, verificadas separadamente; escala única nos PS; âncoras nos 216 quadros; matriz idêntica |
| E2 | portão 01-F6 aprovado |
| E3 | critérios de rosto da 03-F5 em P18; D6 resolvida e aplicada (ou recusada); 03-F8 e 03-F9 conforme D1 e D7 |
| E4 | ouros e matriz idênticos; 02-F6a sem diferença de pixel; % de corpo desenhado coerente ≥ patamar |
| E5 | por item, conforme a fase |
