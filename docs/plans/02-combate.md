# Auditoria do sistema de combate: relatório e plano de evolução

> Etapa **somente leitura**. Nenhum arquivo do repositório foi alterado, nenhum teste rodado com escrita, nenhum commit. Este arquivo (fora do repositório) é o único produto.

## Contexto

O autor quer um combate mais fluido, responsivo, diverso e impactante, e uma organização que permita novos personagens, armas e estilos sem aumentar o acoplamento. Este relatório mapeia o sistema real (código e dados da branch `1.2`, 12/11/2026), separa o que é comprovado do que é hipótese, e propõe uma evolução incremental que preserva os modos existentes, a identidade dos personagens e o determinismo de 60 Hz.

**Legenda de evidência**
- **[C]** comprovado no código ou nos dados (arquivo e linha citados).
- **[M]** medido por contagem ou log do repositório.
- **[H]** hipótese: precisa de jogo, captura ou medição para confirmar.
- **[R]** recomendação.

**Três premissas do pedido que não batem com o projeto real** (detalhe em K):
1. **"Famílias Tanques, Ágeis, Equilibrados" não existem no código.** O que existe: 9 **famílias de movimento** (`MotionFamily`, `data/families/*.tres`: guardian, aggressor, colossus, wasp, fencer, striker, dancer, reaper, versatile), um **rótulo de estilo** por personagem só para texto (`CharacterData.style_key`, ex.: `STYLE_BASTION = "Tanque, peso"`, `localization/strings.csv:149`) e três **perfis de IA** (Agressivo, Defensivo, Equilibrado; GAME_DESIGN §15). O relatório trata "famílias" como `MotionFamily`, que é o que de fato condiciona animação e finalização.
2. **O modo História tem quatro estilos, não três**: Técnica, Fúria, Voo e Coldre (`data/story/campaign_data.gd:28`, `styles = [guardian, shadow, heron, holster]`).
3. **As premissas da auditoria visual não foram coladas** ("[COLAR AQUI]") e o relatório dela (`audit/RELATORIO.md`) não existe no disco. Uso como premissas **provisórias** os achados do plano [docs/plans/01-modelos-rodada1.md](docs/plans/01-modelos-rodada1.md) (caminho B: corpo desenhado por pose + braços e cabo do rig; pivô do ombro global; peças do manequim visíveis sobre o desenho como causa provável da duplicação). Conflitos em K.

---

## A. Diagnóstico executivo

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

## B. Mapeamento da arquitetura

### B.1 Fluxo de uma ação (duelo)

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

### B.2 Sistemas e arquivos do duelo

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

### B.3 Pontos de acoplamento comprovados [C]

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

### B.4 Modos e o que compartilham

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

## C. Diagnóstico de gameplay

Separação usada aqui: **arquitetura** (como está organizado) × **gameplay** (o que o jogador sente). Vários pontos abaixo são escolhas de design registradas (DESIGN "O que NÃO fazer" e "Mecânicas descartadas": sem juggles, sem alto/baixo, sem barra de postura, sem chip). As recomendações respeitam essas escolhas; as que as tocam vão para K.

### C.1 Dados de quadro reais [C/M]
Tabulação de todos os `.tres` de personagem (explorador do núcleo):
- **Todos os rápidos**: 0,10 / 0,10 / 0,20 s, 10 de dano, 8 de Vigor, hitstun 0,35, blockstun 0,24. Exceções pequenas: Vespa 0,09 s e 7 de dano; Forja 0,11 s e 13; Bastião 11/13; 3º do Ceifador com hitstun 0,5.
- **Todos os fortes**: 0,32 / 0,12 / 0,42 s. **Todos os fortes de avanço**: 0,36 / 0,12 / 0,52 s.
- Varia: alcance (90–150 u), dano (22–30), corte e ângulos, finalização, tamanho da sequência (2 rápidos em 10 personagens, 3 em 8, 4 na Vespa), traços e habilidade.
- Vantagem (aritmética de ticks, [I]): rápido +3 no acerto e −4 na guarda; o rápido seguinte da sequência entra ~12 ticks depois contra 21 de hitstun (combo verdadeiro); forte **−2 no acerto** e −14 na guarda (o knockback de 120 u impede a punição, então o forte "zera" a troca em vez de dar vantagem).

**Consequência de gameplay [H forte]:** o ritmo de todos os personagens é o mesmo. A identidade vem de alcance, traço e habilidade, não da cadência. Isso explica a sensação de "variações visuais de uma mesma configuração" e é o maior ganho de diversidade disponível **sem nenhuma mudança de arquitetura**: é só dado.

### C.2 Ataques e sequências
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

### C.3 Defesa, parry, esquiva e contra-ataque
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

### C.4 Habilidades especiais
- `AbilityData` com cinco tipos sobre os estados existentes (STRIKE 7 personagens, STANCE 4, DASH 5, CHARGE 1, LEAP 2) [C]. Boa reutilização: nenhum código por personagem.
- Poderes: `PowerData.Kind` com 22 valores; `PowerEffects.activate` é um `match` de 16 ramos (`power_effects.gd:30-68`); estados por poder vivem como campos em `FighterState` (~45 variáveis de Fluxo, ex.: 9 de Singularidade, 5 de Instinto) [C].
- **Instinto Superior** (`higher_instinct.tres`: custo 70, nível 7, 4 s, janela 0,35 s): `instinct_ticks` + ramo em `HitResolver._instinct_evade`, encerrado por dano de poder (`match_simulation.gd:316-319`). Não está em nenhum personagem do elenco; aparece na História, na Caçada "A última lição" e na exibição [C].
- **Singularidade:** `SingularityField` (118 linhas) em fases; atração em `_integrate`; bloqueia ações com `RAIN_BLOCKED_ACTIONS` [C].
- **Repulsão:** `REPULSE` (frente, 320 u) e `SUPREME_PUSH` (os dois lados, lançável atingido) [C].
- Avaliação: o desenho "um enum + um ramo + campos no estado" é simples e determinístico. O custo é o crescimento de `FighterState` (127 variáveis) e de `PowerEffects`. **Não recomendo** um framework genérico de habilidades agora (H.6).

### C.5 Feedback de impacto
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
- Recomendação [R]: receitas e sons `block_heavy`, `parry_heavy`; 2–3 variações por som de impacto; reação corporal por força (E.3 passo 3); um recuo curto do atacante no hitstop do forte; relógio das finalizações em tempo de simulação (ou escalado pelo `TickRunner`). Tudo apresentação, sem tocar na matriz. Respeitar VFX.md "Efeitos curtos e fortes, só em momentos importantes": nada de efeito novo no rápido.

### C.6 IA
- `AiController` (613 linhas) pensa por prioridade (16 níveis, `ai_controller.gd:94-128`), lê o estado da simulação e produz `Intent` [C].
- Lê **os ticks exatos** da fase do golpe rival (`opponent.move`, `move_phase`, `phase_ticks` → `ticks_to_active`) e agenda o toque para cair no tick 2 (perfeito) ou 7 (comum) da janela (`:7-8, 176-207`) [C]. Isso respeita a regra "a IA só vê estado e fase" (GAME_DESIGN §15), mas a precisão de tick é maior que a de um humano lendo a animação; a justiça vem só do `reaction_time` e das chances por dificuldade [H].
- Lê os golpes por espaços fixos (`light_chain[0]`, `heavy`, `technique_forward/back`, `ability.kind`) [C]. Qualquer moveset composto precisa entregar esses mesmos espaços à IA (H.4).
- Ordem de passo: o lutador 0 muda de estado antes de o 1 dar o passo, e o 1 vê o estado novo no mesmo tick (`match_simulation.gd:130-131`) [C]. [H] pode haver pequena vantagem de lado; testar com a matriz trocando lados.

## D. Arquitetura de personagens

### D.1 O que existe hoje [C]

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

### D.2 As famílias limitam a diversidade? [C + H]
Sim, em três pontos concretos:
1. **Execuções** dependem da família, então um personagem novo "herda" um pacote de animação inteiro para ganhar finalizações (F1).
2. **Pose** depende da família inteira: não existe "postura de Esgrimista com bastão".
3. **História**: o estilo é um personagem, logo uma família e uma arma fixas (G1).

Não limitam a **simulação**: fora as execuções, a família não tem efeito de regra. A falta de diversidade de ritmo (C.1) é de **dados de golpe**, não de família.

### D.3 Proposta: três eixos independentes + identidade [R]

```
CharacterData (identidade)          atributos, traço próprio, habilidade, golpes-assinatura, finalização-assinatura,
   │                                intro, cores, trajes, IA, poderes
   ├── weapon: WeaponData           classe (SINGLE, DUAL, STAFF, LANCE, HEAVY), mãos (1/2), sidearm, geometria
   ├── combat_style: CombatStyleData   cadência e rotas: sequência base, fortes, aéreos, técnicas padrão,
   │                                regras declarativas (cancelamentos, defesa), pool de execuções, viés de IA
   └── animation_profile: MotionFamily (como hoje, sem `finisher_pool` nem `grip`)
```

- **Arma** decide: mãos, segunda lâmina, compatibilidade de finalização (requisito), perfil de pose de arma (E.3), som. Não decide o estilo sozinha.
- **Estilo de luta** decide comportamento de jogo: a sequência e suas rotas, a cadência (tempos), os cancelamentos permitidos, a variante defensiva, o pool de execuções, o viés de IA. Os cinco do pedido têm correspondente atual:

| Estilo | Já existe como | Diferença real de comportamento proposta (sem violar DESIGN) |
| --- | --- | --- |
| Técnico | Guardião, Esgrimista | parry mais largo; rápido → forte só após parry; recuperação curta em golpe bloqueado |
| Agressivo | Agressor | sequência +1; rápidos mais rápidos e mais caros; Vigor no acerto |
| Defensivo | Espelho, Golpeador (resposta) | postura de resposta, guarda que anda, contra-ataque também após parry comum de forte |
| Acrobático | Dançarina, Vespa, Ceifador | cancelar a recuperação **em acerto** numa esquiva curta; pulo na parede; aéreos extras |
| Pesado | Colosso | armadura na preparação do forte; forte de carga; quebra de guarda; base que não recua no bloqueio |

- **Família como classificação secundária:** continua existindo como **perfil de animação** (o "jeito do corpo") e como rótulo de organização na galeria e no editor.
  - Vantagens: não perde nada do trabalho de pose aprovado; o autor continua pensando em "famílias"; a migração é por adaptação.
  - Desvantagens: três recursos por personagem em vez de um; risco de combinações incoerentes (ex.: perfil Colosso com arma DUAL), que a matriz D.5 e um teste de validação precisam barrar.
- **Ordem de resolução** (carregamento, nunca no tick): padrão do estilo → ajuste da arma → sobrescrita do personagem. O resultado é o mesmo `CharacterData` plano de hoje (H.2).

### D.4 Identidade individual [R]
O que já individualiza [C]: traço, habilidade, tamanho da sequência, alcance, golpe-assinatura de finalização (Corsária, Lince, Garça, Ceifador), `FinisherStyle`, introdução, cabo, `lock_style` (Soberano). O que hoje é igual para todos: cadência, poses de forte, reações, defesa básica.

Regra proposta: **todo personagem tem pelo menos uma assinatura em cada camada**:
- jogo: traço próprio **e** habilidade (já existe);
- golpe: pelo menos um golpe próprio (sobrescreve o do estilo), ex.: o 3º rápido do Ceifador, o forte ascendente da Brasa;
- animação: `FinisherStyle` + uma trilha de pose opcional num golpe (E.3 passo 2);
- finalização: uma execução marcante fixa por personagem, além do pool do estilo (já é a regra de GAME_DESIGN §10 para 9 personagens).

Isso evita "variação visual da mesma configuração" sem duplicar sistemas: o estilo dá 80% e o personagem sobrescreve só o que o torna ele.

### D.5 Matriz de compatibilidade [R]

**Arma × estilo** (✓ permitido com o que já existe; ◐ permitido, exige poses ou golpes específicos; ✗ incompatível)

| Arma \ Estilo | Técnico | Agressivo | Defensivo | Acrobático | Pesado |
| --- | --- | --- | --- | --- | --- |
| Simples, 2 mãos | ✓ Guardião | ✓ Sombra | ◐ | ✓ Garça | ◐ (Sombra Desperta) |
| Simples, 1 mão (+ mão livre/blaster) | ✓ Espelho, Versáteis | ◐ | ✓ Espelho | ◐ | ✗ |
| Duas lâminas | ◐ (Brasa) | ✓ Vespa | ◐ (Brasa apara com a curta) | ✓ Vespa | ✗ |
| Bastão (lâmina dupla) | ◐ | ◐ | ◐ (bastão pelo centro) | ✓ Ceifador | ✗ |
| Haste | ✓ Haste | ◐ | ◐ | ✗ | ◐ |
| Pesada | ✗ | ◐ | ◐ | ✗ | ✓ Bastião, Forja |

**Finalização × requisito** (proposta para os dados de F.4)

| Finalização | Arma de quem corta | Mãos livres | Arma da vítima | Golpe | Lado |
| --- | --- | --- | --- | --- | --- |
| Desarme e execução | qualquer lâmina | — | qualquer | forte de avanço / forte | frente |
| Duas lâminas | simples ou pesada | 1 (pega o cabo) | **simples** | forte | frente |
| Tesoura | duas lâminas | — | qualquer | forte, forte de avanço | frente |
| Estocada | simples 1 mão, haste | — | qualquer | forte de avanço | frente |
| Execução por cima | pesada ou 2 mãos | — | qualquer | forte | frente |
| Giro duplo | bastão | — | qualquer | forte | frente |
| Giro (Garça) | simples | — | qualquer | forte de avanço | passa atrás |
| Execução cruzada / Sentença precisa | sidearm BLASTER / HILT_EMITTER | 1 (Corsária) | qualquer | forte | frente / passa atrás |

Ponto a validar: a Haste usa hoje **duas lâminas** no forte parado (GAME_DESIGN §10); com a haste nas duas mãos, pegar o cabo da vítima exige soltar uma mão. Coerente visualmente? (K)

**Personagem × eixo** (estado atual reinterpretado, sem mudar nada)

| Personagem | Arma | Estilo | Perfil de animação | Assinatura |
| --- | --- | --- | --- | --- |
| Guardião, Ancião, Predestinado | simples 2 mãos | Técnico | guardian | Contraguarda / Salto / Passo-reflexo |
| Sombra | simples 2 mãos | Agressivo | aggressor | Ímpeto, Vigor no acerto |
| Sombra Desperta | pesada | Agressivo | aggressor | Ímpeto, chefe |
| Bastião, Forja | pesada | Pesado | colossus | Marreta / Forja (carga) |
| Espelho | simples 1 mão | Defensivo | fencer | Postura de Espera, janelas largas |
| Soberano | simples 1 mão | Técnico | fencer | Investida, disputa por Fluxo |
| Haste | haste | Técnico | fencer | Investida, ponto doce |
| Brasa | duas (longa + curta) | Defensivo (resposta) | striker | Brasa Viva |
| Eco | simples 1 mão | Técnico (finta) | striker | finta, Passo-reflexo |
| Garça | simples 2 mãos | Acrobático | dancer | Voo, pulo na parede |
| Vespa | duas lâminas | Acrobático/Agressivo | wasp | Zumbido, forte em sequência |
| Ceifador | bastão | Acrobático | reaper | Roda Dupla |
| Corsária, Lince | simples 1 mão + sidearm | Técnico | versatile | disparos |

## E. Diagnóstico das animações

### E.1 Organização atual [C]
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

### E.2 Problemas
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

### E.3 Recomendação [R]
**Manter o solver procedural.** Ele é o que garante "a animação obedece à simulação" (ART_DIRECTION, Princípios) e a guarda contínua; trocar por `AnimationPlayer` ou quadros perderia isso e multiplicaria arte (decisão já registrada contra sprites quadro a quadro). Evoluir em três passos:
1. **Perfil de arma na pose** (`WeaponPoseProfile`, por `WeaponData.Kind`/mãos): empunhadura, espaçamento das mãos, segunda lâmina, guarda contra forte e contra rápido. Extrair os ramos de `_holds_two_blades`, `_place_second_blade`, `_strike_with_*`, `_guard_with_off`, `_cross_guard_blades` para estratégias por arma (`RefCounted` sem estado de simulação), escolhidas uma vez em `setup()`. Reduz os 77 ramos a uma escolha.
2. **Trilha de pose opcional por golpe** (`MoveData.pose_track: PoseTrack`, ou melhor no recurso de pose do estilo, H.3): quando existe, `_attack` usa `_stage` como já faz em finalizações, re-tempado para `startup/active/recovery` do golpe. Serve para golpes-assinatura (tesoura, giro da Garça, desengajamento) sem mexer no caso geral.
3. **Perfil de reação** (`ReactionProfile` no perfil de animação): pose de `HIT` por força (`event.heavy`), por direção do corte (`move.cut`) e por frente/costas; recuo maior no forte; `STAGGERED` e `STUNNED` com variação por família. Os dados já chegam no evento (`CombatEvent.heavy`, `move`).
4. Mover `ATTACK_FOLLOW`/`POSE_FOLLOW` para `EffectsConfig` e testar seguir mais rápido na entrada de `DODGING` e `HIT` (ou copiar direto no primeiro tick, como a guarda já faz). Só apresentação.
5. Calcular o progresso visual com as durações reais do lutador (`fighter.move_startup_ticks()`, `recovery_cut`).

Nada disso muda a simulação; a matriz deve ficar idêntica em todos os passos.

## F. Diagnóstico das finalizações

### F.1 Arquitetura atual [C]

**Decisão (simulação), em `MatchSimulation.kill` (`match_simulation.gd:329-357`):**
1. `Consequences.finisher_for`: só no K.O. decisivo com `rules.finishers`; vem do `PowerData.finisher`, senão do `MoveData.cinematic_finisher` do golpe (ou do projétil arremessado).
2. `Consequences.family_finisher` (`consequences.gd:49-63`): se o golpe é `HEAVY` ou `FORWARD_HEAVY` e `rules.fixed_finishers` está desligado, sorteia entre a finalização do golpe e o `finisher_pool` **da família de movimento do matador**, filtrado por `Finisher.fits(kind, arma da vítima)`. Semente: `seed*31 + tick*7 + round` (determinístico, igual no replay).
3. Correção redundante: se saiu `TWIN_BLADES` e a vítima não tem lâmina simples, vira `EXECUTION` (`match_simulation.gd:334`), a mesma regra do `fits`.
4. Posicionamento por listas no código: `DASH_THROUGH` e `passes_behind` (`WHIRL`, `PRECISE_SENTENCE`, `BEHIND`) põem o matador atrás; `is_staged` segura à frente (`execution_clearance`); `steps_back` (só `CROSSED_EXECUTION`) recua; `is_long` alonga o K.O. (`data/finisher.gd:6-27`).
5. Evento `DEATH` com `finisher`, `limb`, `from_front`.

**Execução (apresentação).** `FinisherDirector` e `BodySplit`, citados em ARCHITECTURE.md:228, **não existem** [C]: a implementação real é `FighterView` (lado de quem corta, `_start_cutter_pose`/`_update_cutter`, `fighter_view.gd:278-359`) + `FinisherPlayer` (lado da vítima, 438 linhas) + os dados `FinisherMotion`. Os dois recebem o mesmo `DEATH` no mesmo quadro, compartilham a mesma instância de `FinisherMotion` (cache por tipo e estilo) e cada um tem seu relógio, avançado pelo `delta` de tela. `FighterView._start_death` cria um `FinisherPlayer` (`fighter_view.gd:258-267`), que carrega `FinisherMotion.for_kind(kind, rival.finisher_style)` por **nome do enum → caminho** (`finisher_motion.gd:21-27`), com cache por `kind:estilo`. `FinisherMotion` estende `PoseTrack` (quadros-chave de pose do matador) e aponta para `FinisherReaction` (tempos de braço, perna, cabeça, ajoelhar, partir, cair, empurrar), `FinisherEffects` (rastros, furos, tiros) e `FinisherCue[]` (som por tempo). `FinisherStyle` escala tempo, inclinação, alcance, passo e giro de acento por personagem.

**Inventário:** 51 valores no enum; 41 arquivos em `data/finishers/`; 9 pools de família com 3 a 4 execuções cada; 7 estilos em `data/finisher_styles/`. As do pedido existem: desarme e execução (`EXECUTION`), tesoura (`SCISSORS`), estocada (`STAB`), duas lâminas (`TWIN_BLADES`).

### F.2 O que funciona bem
- Separação movimento / reação / efeitos / som já é a certa e foi feita em dados [C].
- Decisão na simulação, desenho na apresentação; a opção "Finalizações" desliga só o desenho; o replay repete a mesma escolha [C].
- Cobertura de testes específica: 30 testes em `tests/simulation/test_finishers.gd`, incluindo "duas lâminas nunca contra arma não simples", sorteio igual com mesma semente, pool por família [C].

### F.3 Limitações
| # | Problema | Evidência | Consequência |
| --- | --- | --- | --- |
| F1 | Compatibilidade **por família de movimento**, não por requisito | `consequences.gd:54` | um personagem novo só ganha execuções escolhendo uma família inteira de animação; a protagonista herda as da família do estilo copiado |
| F2 | Pools com **inteiros crus** do enum | `data/families/*.tres:7` | inserir um valor no meio do enum troca execuções sem erro; o teste `test_each_family_offers_exclusive_finishers...` só confere tamanho e encaixe |
| F3 | Requisito único (`TWIN_BLADES` × vítima `SINGLE`) e **duplicado** | `finisher.gd:26-27`, `match_simulation.gd:334` | não há como dizer "exige matador com duas mãos livres", "exige vítima no chão", "só pela frente" |
| F4 | Posicionamento em listas estáticas no código | `finisher.gd:5-23` | cada finalização nova edita enum + listas + recurso: três lugares |
| F5 | Seleção restrita a `HEAVY`/`FORWARD_HEAVY` | `consequences.gd:52` | rápidos, técnicas e habilidades fortes não variam |
| F6 | Sem entrada/saída/interrupção modeladas | `MatchSimulation` congela os dois no instante da morte e alonga o K.O. | não há risco: a finalização nunca é interrompida porque acontece depois do K.O. Isso é correto e deve continuar assim |
| F7 | Sincronização dos dois corpos implícita | `FinisherReaction` tem tempos absolutos; o matador segue `FinisherMotion.keys` | funciona porque os dois leem o mesmo relógio; quebra se um dos lados mudar de duração sem o outro [H] |

### F.4 Melhorias recomendadas [R]
- `FinisherData` (renomeia/estende `FinisherMotion` sem quebrar o carregamento) ganha **requisitos e posicionamento em dados**:
  - `killer_weapons` (máscara de `WeaponData.Kind`), `killer_hands_free` (0, 1, 2), `victim_weapons`, `move_kinds` (máscara de `MoveData.Kind`), `approach` (frente, costas, qualquer), `victim_airborne` (permitido/proibido), `tags` (ex.: `guardian`, `aggressor`, `dual`, `staff`, `blaster`).
  - `staging` (`HOLD_FRONT`, `PASS_BEHIND`, `STEP_BACK`, `DASH_THROUGH`, `NONE`) e `long_ko` (bool), substituindo `STAGED`, `BEHIND`, `steps_back`, `is_long`.
- Pools passam a ser **listas de recursos ou `StringName`** (nunca inteiros), ligados ao **estilo de luta** (H.3), não à família de animação. A família continua dando o "jeito" (`FinisherStyle`) e o conjunto de poses.
- `FinisherCatalog` (um `.tres`) lista todas as finalizações com id estável; a simulação filtra por requisitos, **ordena por id** e sorteia com a mesma fórmula de semente. Determinismo preservado.
- O enum fica como adaptador enquanto houver código e testes que o usam (galeria, `FinisherPlayer`, testes); some só no fim (I, fase 6).

## G. Diagnóstico do modo História

### G.1 Como os estilos funcionam hoje [C]
- **Representação:** `CampaignData.styles: Array[StringName] = [guardian, shadow, heron, holster]` e, em paralelo, `style_keys = [STYLE_TECHNIQUE, STYLE_FURY, STYLE_FLIGHT, STYLE_HOLSTER]` (`data/story/campaign_data.gd:5,28,38`). Um estilo **é** o id de um `CharacterData` do elenco (o Coldre tem `data/characters/holster/`, fora do elenco).
- **Montagem:** `StoryCampaign.style_character()` carrega esse personagem; completa espaços vazios com `style_forward_fallback` (Estocada) e `style_air_fallback` (Investida descendente); no Coldre troca técnicas e habilidade pelas do Guardião (`holster_blade_source`) (`core/story_campaign.gd:361-383`). `protagonist()` duplica e sobrescreve atributos, cor, traje, poderes, nós comprados, blaster (`:440-477`).
- **O que o estilo decide:** tudo o que o personagem-base decide: sequência de rápidos, fortes, aéreos, traços (pulo na parede da Garça, Vigor no acerto da Sombra), família de movimento (pose e execuções), arma, IA não (a protagonista é humana).
- **Progressão:** árvore de Lâmina com nós `STYLE_FORWARD`, `STYLE_BACK`, `STYLE_AIR`, `STYLE_ABILITY` que **apontam para os espaços do personagem do estilo** (`data/story/story_tree_node.gd:20-32`), mais `TECHNIQUE` (Corte Projetado). Árvore de Blaster separada (`BLASTER_*`). Pontos de habilidade em `CampaignData`.
- **Desbloqueio:** os quatro estilos estão disponíveis na criação; não há desbloqueio de estilo.

### G.2 Limitações
| # | Problema | Evidência |
| --- | --- | --- |
| G1 | Estilo = cópia de um personagem: impossível ter "Técnica com duas lâminas" ou "Fúria com haste" sem criar outro personagem | `story_campaign.gd:361-373` |
| G2 | Arrays paralelos `styles`/`style_keys` | `campaign_data.gd:28,38` |
| G3 | Estilo de blaster por id (`== &"holster"`) e fonte de técnicas fixa (`holster_blade_source`) | `story_campaign.gd:377,387` |
| G4 | Técnicas da árvore são os 3 espaços do personagem; não há técnicas exclusivas do estilo além do Corte Projetado | `story_tree_node.gd:20-28` |
| G5 | Cada estilo novo exige **corpo desenhado** para a protagonista (o corpo do estilo cortado no pescoço, ROADMAP:25). O custo real de um estilo novo é arte, não código | ROADMAP, task 45 |
| G6 | Diferença entre estilos vem em grande parte de traços numéricos e de habilidade; a gramática de golpe é a mesma (rápidos em linha, forte, técnica por direção) | `CharacterData` "Traits" |

### G.3 Expansão recomendada [R]
- `StoryStyleData` (recurso): `id`, `name_key`, `combat_style` (H.3), `weapon` (`WeaponData`), `animation_profile` (`MotionFamily`), `body_art` (corpo desenhado), `uses_blaster`, `starting_blaster`, `blade_tree` próprio (técnicas exclusivas por espaço), `passives` (lista curta de modificadores, H.5). `CampaignData.styles` vira `Array[StoryStyleData]`; o save continua guardando o índice (migração por posição, sem mudar o arquivo).
- **Cada estilo novo precisa de identidade de jogo clara, uma por linha:**

| Estilo proposto | Arma | O que muda de verdade | Reaproveita |
| --- | --- | --- | --- |
| Técnica (existe) | lâmina simples, 2 mãos | parry mais largo, contraguarda | Guardião |
| Fúria (existe) | lâmina simples | Vigor no acerto, sequência de 3 | Sombra |
| Voo (existe) | lâmina simples | pulo na parede, aéreos | Garça |
| Coldre (existe) | lâmina 2 mãos + blaster | saque e técnicas de disparo | Guardião + Arsenal |
| **Par** (novo) | duas lâminas | sequência longa de dano baixo, forte em sequência, defesa alternada | Vespa (golpes, poses, tesoura) |
| **Haste** (novo) | lâmina em haste | alcance e ponto doce, investida | Haste/Soberano |
| **Bastão** (novo) | lâmina dupla | golpe que acerta atrás, giro duplo | Ceifador |
| **Colosso** (novo) | lâmina pesada | armadura, carga, quebra de guarda | Bastião/Forja |

  Todos já existem como golpes, poses, finalizações e traços no elenco: o código novo é só a composição (H). O custo dominante é o corpo desenhado da protagonista para cada nova arma.
- **Técnicas desbloqueáveis por estilo** (árvore de 5 nós por estilo, como hoje), **passivas** como modificadores declarativos (H.5) e **variações de finalização** pelo pool do estilo. Evitar "estilos" que só mudam números: cada um precisa de pelo menos uma regra de jogo própria (traço, habilidade ou rota de sequência).
- Não criar árvore cruzada entre estilos: troca de estilo só na criação (como hoje) evita combinações de save difíceis de manter.

## H. Arquitetura técnica recomendada

### H.1 Princípio: compor nos dados, manter o núcleo
A simulação já tem a forma certa (tick fixo, resolvedores estáticos, estados pequenos, eventos, snapshot). **Não há ganho em reescrevê-la nem em trocar por componentes de nó.** O que precisa mudar é a forma como o `CharacterData` é **montado** antes de chegar à simulação, como a finalização é **escolhida** e como a pose é **organizada** por arma. Por isso a recomendação é:

1. **Composição por `Resource`**, resolvida **uma vez no carregamento** num `CharacterData` plano (o formato que `FighterState`, resolvedores e IA já leem).
2. **Herança só onde já existe** (`StateLogic`, `FinisherMotion extends PoseTrack`). Nada de hierarquia de personagens.
3. **Contratos por dados**: requisitos declarativos (finalização), máscaras de ação (cancelamentos, já usadas em `ActionStarter.try_buffered`), perfis (pose, reação).
4. **Estratégias sem estado** na apresentação (pose por arma), escolhidas em `setup()`, nunca por quadro.
5. Máquina de estados atual mantida; nenhum estado novo é necessário para as propostas até a fase 7.

### H.2 Responsabilidades

| Fica compartilhado (um só lugar) | Fica independente (por recurso) |
| --- | --- |
| `MatchSimulation`, ordem do tick, `StateLogic`, resolvedores, `CombatEvent`, snapshot | `WeaponData` (classe, mãos, geometria, sidearm) |
| `CombatConfig` (ritmo global, hitstop, janelas base) | `CombatStyleData` (golpes base, rotas, cancelamentos, defesa, pool de execuções, viés de IA) |
| Escada de defesa do `HitResolver` (prioridade é regra do jogo) | `MotionFamily` como perfil de animação (sem regra) |
| `PoseSolver` (casos gerais, IK, guarda responsiva) | `WeaponPoseStrategy` (mãos, segunda lâmina, guarda por arma) |
| `FinisherPlayer` e o motor de `PoseTrack` | `FinisherMotion` + requisitos + encenação |
| `EffectsDirector`, `DuelAudio` | receitas e sons por evento e força |
| `AbilityData` (5 tipos), `PowerData` (enum + `match`) | traço, habilidade, assinaturas do personagem |

### H.3 Como o personagem combina arma e estilo (exemplo conceitual, não implementar)

```
# data/styles/technical.tres            (CombatStyleData)
id = &"technical"
light_chain = [guardian_light_1, guardian_light_2]     # golpes reaproveitados, por referência
heavy = guardian_heavy ; forward_heavy = guardian_forward_heavy
aerial_light = common/aerial_light ; aerial_heavy = common/aerial_heavy
traits = StyleTraits { parry_window = 0.0, block_walk_ratio = 0.0, ... }   # 0 = usar o global
finisher_pool = [guardian_disarm, guardian_return, guardian_counter, guardian_bow]   # recursos, não inteiros
ai_profile = technical_ai.tres
variants = [ StyleVariant { weapon_class = DUAL, light_chain = [...], heavy = ... } ]  # combo por arma × estilo

# data/characters/elder/elder.tres      (CharacterData)
combat_style = technical.tres
weapon = elder_weapon (SINGLE, 2 mãos)
family = guardian.tres                  # perfil de animação
light_chain = [elder_light_1, elder_light_2, elder_light_3]   # sobrescreve: assinatura
ability = elder_leap ; wall_jump = true
```

**Resolução** (`CharacterResolver.resolve(data) -> CharacterData`, função estática pura):
`estilo` → `variante do estilo para a classe da arma` → `campos não vazios do personagem` → `modificadores` (passivas da História). Roda em `DuelSetup`/`DuelMode.character`/`StoryCampaign.protagonist` (ou no início de `FighterState.setup`, para cobrir testes e ferramentas). Sem custo por tick, sem efeito no determinismo, sem mudança na IA (que lê os mesmos espaços).

Cuidados [C]: `CharacterData` e `MoveData` são compartilhados entre os dois lutadores e entre partidas; a resolução **nunca** pode alterar o recurso de origem (duplicar só o `CharacterData` de saída; golpes por referência). `AbilityData._stance_move` é um cache mutável num recurso compartilhado (`ability_data.gd:35-51`): manter como está, sem depender dele por personagem.

### H.4 Como as animações são selecionadas
```
PoseSolver.setup(data)
  family    = data.family                         # perfil de corpo (postura, swing, guarda, acrobacia)
  weapon_pose = WeaponPoseStrategies.for(data.weapon)   # SINGLE_1H, SINGLE_2H, DUAL, STAFF, LANCE, HEAVY
  reactions = data.family.reactions ?? default    # HIT por força/direção, STAGGERED, STUNNED
solve():
  estado → caso geral (como hoje)
  golpe com pose_track → _stage(track re-tempada pelas fases do golpe)
  golpe sem pose_track → _attack (corte, ângulos) + weapon_pose (mãos, segunda lâmina)
```
O golpe diz **o quê** (corte, ângulos, mão), a arma diz **com o quê** (mãos, lâminas), a família diz **com que corpo**. Combinação incoerente (perfil × arma) é barrada por teste de validação da matriz D.5, não por código no solver.

### H.5 Como as finalizações verificam compatibilidade
```
FinisherMotion (por arquivo)  + requirements: FinisherRequirements
    killer_weapon_classes, killer_free_hands, victim_weapon_classes, move_kinds, approach, victim_grounded
  + staging (HOLD_FRONT | PASS_BEHIND | STEP_BACK | DASH_THROUGH | NONE), long_ko
FinisherCatalog (um .tres)   lista ordenada por id estável
Consequences.finisher_for(...)        # mesma assinatura
  base   = power.finisher | move.cinematic_finisher
  pool   = resolved.finisher_pool (do estilo) filtrado por requirements.accepts(killer, victim, move, from_front)
  escolha = pool[posmod(seed*31 + tick*7 + round, n)]    # mesma fórmula, determinismo igual
MatchSimulation.kill → staging lido do recurso (substitui STAGED/BEHIND/steps_back/is_long)
```
A simulação passa a ler **só dados de jogo** (requisitos, encenação); a apresentação continua com `FinisherMotion` + `FinisherStyle`. Uma finalização nova = um `.tres` + uma linha no catálogo, sem tocar no enum (depois da fase de limpeza).

### H.6 Como as habilidades se organizam
- **Manter** os três níveis atuais: `AbilityData` (habilidade do personagem, 5 tipos), técnicas como `MoveData` de tipo `TECHNIQUE`, `PowerData` (Fluxo, enum + `match`). Isso já evita duplicação: 19 personagens usam 5 tipos de habilidade e 15 técnicas compartilhadas.
- **Não criar** um framework genérico de habilidades agora: o custo seria reescrever `PowerEffects`, `FlowStatuses` e o snapshot sem ganho de jogo.
- Dois ajustes pontuais [R]: (1) a postura de resposta e a carga deixam de supor que vêm da `character.ability` (aceitar o golpe/estado que as iniciou), para um estilo poder ter postura como técnica; (2) **não agrupar** campos de status de `FighterState` em objetos aninhados: `capture()` reflete variáveis de script e guarda referências (`fighter_state.gd:417-433`); um objeto aninhado quebraria o snapshot sem um `capture` próprio.
- Passivas da História como **modificadores declarativos aplicados na resolução** (`CombatModifier { field, op, value }`), nunca por tick. O −10% de lâmina do Coldre já é exatamente isso (`blade_damage_multiplier = 0.9`).
- Reuso entre modos: o padrão `BlasterOpsPowerData` (adaptar `PowerData` ao plano superior) é o certo; repetir para estilos se as Operações quiserem diferenças por estilo.

### H.7 Como os modos reutilizam
- **Duelo:** todos os modos passam por `DuelMode`/`DuelSetup`; a resolução entra ali, uma vez. Exibição e Caçada recebem `CharacterData` já resolvido. A Caçada deveria mover a troca de fase para dentro da simulação (uma regra por modo no `MatchRules`, ou um "roteiro de fases" lido no tick) [R, prioridade baixa].
- **Operações:** continuam com núcleo próprio. Decisão a tomar: usar as janelas de parry **resolvidas do personagem** em vez das globais (K).
- **Naves:** nada muda.
- **Fases de ação (futuro):** `opponent_of` precisa virar um provedor de alvo; fora do escopo desta evolução, mas nenhuma proposta aqui deve aprofundar a suposição de dois lutadores.

### H.8 Como evitar dependências circulares
- Recursos só apontam "para baixo": `CharacterData` → `CombatStyleData` → `MoveData`/`FinisherMotion`; `MoveData` nunca aponta para personagem ou estilo.
- Resolvedores e o `CharacterResolver` continuam **estáticos** (padrão registrado em ARCHITECTURE, "Resolvedores estáticos", contra ciclo de `RefCounted`).
- Simulação nunca lê `MotionFamily`, `FinisherStyle` nem estratégias de pose. Teste de arquitetura: grep em `simulation/` por `MotionFamily|FinisherStyle|PoseSolver` deve dar zero.

### H.9 Conteúdo novo com o mínimo de código central
| Conteúdo | Hoje | Depois |
| --- | --- | --- |
| Personagem | `CharacterData` completo + arte | `CharacterData` com estilo, arma, perfil e só as assinaturas + arte |
| Estilo de luta | não existe | `CombatStyleData` (dados); código só se trouxer regra nova |
| Classe de arma | enum + ramos no solver | enum + uma `WeaponPoseStrategy` + requisitos de finalização |
| Finalização | enum + listas + `.tres` + pool com inteiro | `.tres` com requisitos + linha no catálogo |
| Estilo da História | id de personagem + chave paralela | `StoryStyleData` + corpo desenhado |

## I. Plano de migração

Regra geral: **cada fase termina com a matriz idêntica**, exceto a fase 7, que muda o ritmo de propósito e exige nova linha de base aprovada pelo autor. Nada é removido antes de um grep provar que não há mais leitores e os testes de ouro continuarem iguais. Antes de qualquer fase que toque visual ou som, ler DESIGN.md e o documento de `design/` correspondente e atualizá-lo **antes** de implementar (AGENTS.md).

### Fase 0 — Rede de segurança (sem mudar comportamento)
- **Objetivo:** congelar o comportamento atual em testes de ouro.
- **Sistemas e arquivos:** `simulation/match_simulation.gd` (só `state_hash()`, como as outras simulações), `tests/simulation/test_determinism.gd`, novos `tests/simulation/test_golden_*.gd`, `tools/simulate.gd`, `data/character_roster.gd`.
- **Entregas:**
  1. `MatchSimulation.state_hash()` = `hash(capture())`.
  2. Determinismo para **todos** os pares do elenco (hoje só Guardião × Sombra) e com lados trocados.
  3. **Tabela de ouro de finalizações:** para cada matador × vítima × tipo de golpe × 3 sementes, a finalização escolhida.
  4. **Ouro do personagem resolvido:** serialização plana de cada `CharacterData` (e da protagonista nos 4 estilos) → hash por personagem.
  5. **Mini-matriz** em teste (13×13, 1 duelo curto por lado, semente fixa) comparando contagens com um arquivo de ouro; a matriz completa continua na ferramenta.
  6. Fonte única do elenco: `DuelMode.CAST`, `tools/simulate.gd:6` e a lista de `test_cast.gd` passam a ler `CharacterRoster`.
- **Riscos:** tempo de teste (mini-matriz curta); ouro frágil a mudanças legítimas (regenerar só com aprovação).
- **Critério de conclusão:** 1039 + novos testes passando no código atual; matriz igual à linha de base (hit 50784, clash 2452, lock 114, press 2).

### Fase 1 — Higiene sem efeito de jogo
- **Objetivo:** tirar fragilidades comprovadas.
- **Arquivos:** `data/families/*.tres` (pools), `data/finisher.gd`, `simulation/match_simulation.gd:334`, `simulation/combat/consequences.gd`, `ARCHITECTURE.md`, `GAME_DESIGN.md` §9, `modes/parry_challenge_mode.gd` (se o autor decidir pelo código).
- **Entregas:** pools de execução por referência a recurso ou `StringName` (com teste que prova o mesmo mapeamento); uma só fonte para "duas lâminas exige lâmina simples"; ARCHITECTURE corrigido (`FinisherDirector`/`BodySplit` → `FinisherPlayer`/`FighterView`); resolver a divergência do Desafio de parry; decidir o destino de `EffectRecipe.hit_flash`, receita `evade` e `Grip.DUAL` (ligar ou remover).
- **Dependências:** fase 0 (tabela de finalizações).
- **Critério:** tabela de ouro de finalizações e matriz idênticas.

### Fase 2 — Impacto e reação (só apresentação; maior ganho de sensação por risco)
- **Objetivo:** forte e rápido, bloqueio leve e pesado, parry e resposta sentidos diferentes.
- **Arquivos:** `design/VFX.md`, `design/AUDIO.md`, `design/ART_DIRECTION.md` (primeiro), `data/balance/effects_config.*`, `presentation/effects/effects_director.gd`, `presentation/audio/duel_audio.gd`, `data/audio/sound_bank.tres` + `ASSETS.md`, `presentation/fighters/pose_solver.gd` (reações), `fighter_view.gd` (follow em config, relógio da finalização), `finisher_player.gd`.
- **Entregas:** receitas `block_heavy`/`parry_heavy`; 2–3 variações por som de impacto (síntese offline, como o resto do banco); `ReactionProfile` (HIT por força, corte e lado); recuo curto do atacante no hitstop do forte; `POSE_FOLLOW`/`ATTACK_FOLLOW` em `EffectsConfig` com cópia direta no 1º tick de `DODGING`/`HIT`; progresso visual com durações reais; relógio da finalização no tempo da simulação.
- **Dependências:** premissas visuais confirmadas (pontos de empunhadura, camadas) para a reação corporal.
- **Riscos:** excesso de efeito (VFX "curtos e fortes"); custo de som; leitura com efeitos reduzidos.
- **Critério:** matriz idêntica; capturas tick a tick (rápido × forte × costas) aprovadas; 60 FPS no duelo mais pesado; replay do golpe final sem dessincronia.

### Fase 3 — Finalizações por requisito
- **Objetivo:** compatibilidade por arma, mãos, golpe, lado; encenação em dados.
- **Arquivos:** `data/finisher_motion.gd` (+ `FinisherRequirements`), novo `data/finishers/catalog.tres`, `data/finishers/*.tres`, `simulation/combat/consequences.gd`, `simulation/match_simulation.gd` (`kill`), `presentation/hud/gallery_panel.gd`.
- **Etapas:** 3a requisitos e encenação replicando exatamente as listas atuais → tabela de ouro igual; 3b pools lidos de `CharacterData` (provisório) em vez de `MotionFamily`; 3c novas finalizações, só então.
- **Dependências:** fase 1.
- **Riscos:** galeria e testes que iteram o enum; manter o enum como adaptador.
- **Critério:** tabela de ouro igual em 3a/3b; simulação sem nenhuma leitura de `MotionFamily` (grep).

### Fase 4 — Eixos de dados (arma, estilo, perfil) com resolução no carregamento
- **Objetivo:** composição sem mudar a simulação.
- **Arquivos:** `data/weapon_data.gd` (classe, mãos; `HEAVY` ou derivado da largura, ver K), novo `data/combat_style_data.gd` + `data/styles/*.tres`, `data/character_data.gd` (`combat_style` opcional), novo `data/character_resolver.gd`, `modes/duel_setup.gd`, `core/story_campaign.gd`, `data/motion_family.gd` (marca `grip` e `finisher_pool` como obsoletos).
- **Etapas:** 4a estilos espelhando o que os personagens já têm (resolvido == original pelo ouro); 4b pools de execução migram para o estilo; 4c remover duplicações provadas (ex.: golpes do Coldre copiados do Guardião em `holster.tres:32-112`), uma por vez, com ouro igual.
- **Dependências:** fases 0 e 3.
- **Riscos:** mutação de recursos compartilhados; `duplicate()` raso × profundo; exibições e IA lendo espaços. Teste de "nenhum recurso de origem mudou depois da resolução".
- **Critério:** ouro do personagem resolvido e matriz idênticos.

### Fase 5 — Animação organizada por arma (apresentação)
- **Objetivo:** tirar os ramos de empunhadura do solver; abrir trilha de pose por golpe; diferenciar os fortes.
- **Arquivos:** `presentation/fighters/pose_solver.gd`, novos `presentation/fighters/weapon_pose_*.gd`, `weapon_pose.gd`, `data/move_data.gd` (pose opcional), `data/motion_family.gd`.
- **Etapas:** 5a extração pura (capturas pixel a pixel iguais em todos os personagens × estados-chave); 5b trilhas de pose para golpes-assinatura; 5c fortes e fortes de avanço com poses próprias por estilo/arma (aprovação do autor).
- **Dependências:** auditoria visual concluída (modelo de braço, pivô do ombro, pontos de empunhadura); fase 4 (classe e mãos na arma).
- **Riscos:** regressão visual cruzada; corpo desenhado escolhido "pela pose mais próxima" pode trocar de quadro se a pose mudar (medir % de quadros desenhados, como nas tasks 39–45).
- **Critério:** 5a sem diferença de pixel; matriz idêntica sempre; % de corpo desenhado em IA × IA ≥ o atual.

### Fase 6 — Estilos da História como recurso
- **Objetivo:** estilo = arma + estilo de luta + perfil + corpo, não um personagem copiado.
- **Arquivos:** novo `data/story/story_style_data.gd` + `data/story/styles/*.tres`, `data/story/campaign_data.gd`, `core/story_campaign.gd`, `data/story/story_tree_node.gd`, `screens/story/story_new.gd`, `content/STORY.md`.
- **Etapas:** 6a os quatro estilos atuais como `StoryStyleData` (protagonista resolvida igual ao ouro, save inalterado: o índice continua o mesmo); 6b `uses_blaster` e fonte de técnicas em dados (remove `== &"holster"`); 6c estilos novos, **um por vez**, cada um com corpo desenhado aprovado.
- **Dependências:** fase 4; pipeline de arte (corpo desenhado por estilo).
- **Riscos:** saves antigos; árvore de Lâmina por estilo; custo de arte.
- **Critério:** 41 testes da História + migração de save; protagonista dos 4 estilos igual ao ouro.

### Fase 7 — Diversidade de jogo (muda a matriz, item a item)
- **Objetivo:** cadência e decisões diferentes por estilo.
- **Itens candidatos** (cada um com GAME_DESIGN atualizado e aprovação antes): tempos por estilo (C.1); rotas de sequência (`ChainRoute`, absorvendo `heavy_chain` e `follow_up` como casos particulares); cancelamento em acerto por máscara (`MoveData.cancel_on_connect`, aplicado em `AttackState` com `ActionStarter.try_buffered`, padrão já usado no saque); variantes defensivas por estilo; revisão da Pressão de lâminas (2 ocorrências).
- **Arquivos:** `simulation/states/attack_state.gd`, `simulation/action_starter.gd`, `data/move_data.gd`, `data/styles/*.tres`, `controllers/ai/ai_controller.gd`, `data/exhibition/*.tres`, lições do Tutorial, `GAME_DESIGN.md`.
- **Riscos:** exibições roteirizadas por tick quebram (re-roteirizar ou congelar os golpes delas); IA precisa conhecer rotas e cancelamentos; equilíbrio.
- **Critério:** nova linha de base da matriz aprovada (taxa de vitória de cada par dentro de uma faixa definida pelo autor, golpes até o K.O. 6–9, round ~15 s, GAME_DESIGN §12); exibições terminando na finalização esperada; Tutorial e Treinos guiados atravessados por teste.

### Fase 8 — Limpeza
- Remover `Finisher.Kind` e listas (depois de galeria, `FinisherPlayer` e testes migrados), `MotionFamily.finisher_pool`/`grip`, campos de personagem que viraram do estilo. Só com grep zero e ouro igual.

**Opcional, fora da sequência:** Caçada com troca de fase dentro da simulação; janelas de parry por personagem nas Operações (depende de K).

## J. Priorização

Escala: Alto / Médio / Baixo.

| # | Melhoria | Impacto no jogo | Impacto arquitetural | Complexidade | Risco | Depende de |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | Rede de segurança (fase 0) | Baixo | Alto | Média | Baixo | — |
| 2 | Bloqueio/parry pesado, variações de som, reação corporal por força (fase 2) | **Alto** | Baixo | Média | Baixo | 1, premissas visuais |
| 3 | Suavização de pose em config + cópia no 1º tick de esquiva e acerto (fase 2) | Médio | Baixo | Baixa | Baixo | 1 |
| 4 | Relógio das finalizações em tempo de simulação (fase 2) | Médio | Baixo | Baixa | Baixo | 1 |
| 5 | Pools de execução sem inteiros + regra única de duas lâminas (fase 1) | Baixo | Médio | Baixa | Baixo | 1 |
| 6 | Finalizações por requisito e encenação em dados (fase 3) | Médio | **Alto** | Média | Médio | 5 |
| 7 | Eixos arma/estilo/perfil com resolução no carregamento (fase 4) | Baixo (sozinho) | **Alto** | Alta | Médio | 1, 6 |
| 8 | Estratégias de pose por arma + trilha por golpe (fase 5) | Médio | Alto | Alta | Médio | 7, auditoria visual |
| 9 | Fortes com poses próprias (fase 5c) | Médio | Baixo | Média | Baixo | 8 |
| 10 | `StoryStyleData` (fase 6a/6b) | Baixo | Médio | Média | Médio | 7 |
| 11 | Estilos novos da História (fase 6c) | **Alto** | Baixo | Média (código) / **Alta** (arte) | Médio | 10, arte |
| 12 | Cadência por estilo (fase 7) | **Alto** | Baixo | Baixa (dados) | **Alto** (equilíbrio, exibições) | 1, 7 |
| 13 | Rotas de sequência e cancelamentos em acerto (fase 7) | **Alto** | Médio | Média | **Alto** | 7, 12 |
| 14 | Pressão de lâminas revisada (fase 7) | Médio | Baixo | Baixa | Médio | 1 |
| 15 | Caçada com fases dentro da simulação | Baixo | Médio | Média | Baixo | — |
| 16 | Janelas de parry por personagem nas Operações | Baixo | Baixo | Baixa | Médio (missões) | decisão |

**Ordem recomendada:** 1 → 2/3/4 (sensação, sem risco de jogo) → 5 → 6 → 7 → 10 → 8/9 → 11 → 12/13/14. A diversidade de ritmo (12) é o maior ganho de jogo, mas é a de maior risco e deve vir com a rede de segurança e a composição prontas.

## K. Decisões que exigem validação

### K.1 Premissas e terminologia
1. **Famílias.** O pedido cita "Tanques, Ágeis, Equilibrados"; o projeto tem 9 famílias de movimento, rótulos de estilo só de texto e 3 perfis de IA. Confirmar que "família" = `MotionFamily` (o que este relatório assumiu) ou se a classificação de três grupos é uma **nova** camada desejada (ex.: filtro na seleção).
2. **Estilos da História.** São quatro (Técnica, Fúria, Voo, Coldre). Confirmar que o Coldre conta como estilo para a expansão.
3. **Premissas visuais ausentes.** Validar as provisórias tiradas de `docs/plans/01-modelos-rodada1.md` ou colar as aprovadas.

### K.2 Decisões arquiteturais
4. Composição por **resolução no carregamento** num `CharacterData` plano (recomendado) × leitura de três recursos durante o tick (descartado: espalha consultas pela simulação e pela IA).
5. `MotionFamily` vira só **perfil de animação** (sai `finisher_pool`, sai `grip`). A família continua como classificação de organização.
6. Classe de arma **pesada**: valor novo `HEAVY` em `WeaponData.Kind` × derivar de `blade_width` + estilo Pesado. Recomendo valor explícito (requisito de finalização e estratégia de pose ficam claros).
7. Onde mora o pool de execuções: **estilo de luta** (recomendado) × personagem × família.
8. Manter `Finisher.Kind` como adaptador até a fase 8 (recomendado) × trocar de uma vez.
9. Caçada: mover a troca de fase para dentro da simulação (recomendado, baixa prioridade) × manter no `TickRunner`.
10. Galeria escrevendo em `sim.rules`: aceitar como ferramenta de vitrine × passar pelo modo.

### K.3 Arma × estilo e identidade
11. Estilo de luta **selecionável só na História** (recomendado; o elenco mantém identidade fixa, DESIGN "Cada personagem muda a forma de jogar") × selecionável para todo o elenco (multiplica equilíbrio e arte).
12. Aprovar a matriz arma × estilo (D.5), em especial ✗ (Pesado com duas lâminas, bastão ou uma mão; Acrobático com haste ou pesada).
13. Haste usando **duas lâminas** (pegar o cabo da vítima com a haste nas duas mãos): manter, ou trocar pelo desarme e execução.
14. "Toda personagem tem uma assinatura por camada" (D.4) como regra do elenco.

### K.4 Ritmo (mexe em decisões já registradas)
15. **Cadência por estilo** (C.1): hoje todos os rápidos e fortes têm os mesmos tempos. Diferenciar muda o equilíbrio e as exibições. É o maior ganho de diversidade.
16. **Cancelamentos em acerto** por estilo: toca "Peso" e "a recovery é a janela de punição" (DESIGN, GAME_DESIGN §6). Proposta: só em acerto (nunca no vazio nem bloqueado), só para estilos ágeis.
17. **Rotas de sequência** (rápido, rápido, forte; direção): toca "6 botões, variedade de direção + botão" (permitido) e "sem juggles" (respeitado: nenhuma rota lança).
18. **Pressão de lâminas** quase inexistente na matriz: revisar entrada (distância, janela de 0,6 s) ou aceitar como raridade.
19. **IA lendo ticks exatos** para o parry: manter (justiça só por reação e chance) ou acrescentar erro de tempo por dificuldade.
20. **Escala de dano em sequência:** desnecessária enquanto as sequências tiverem 2–4 golpes; obrigatória se as rotas crescerem.
21. **Janelas de parry nas Operações:** globais (hoje) × do personagem resolvido.
22. **Desafio de parry:** o documento manda desligar exaustão, ferimento, disputa e finalizações; o código não desliga. Qual vale?

### K.5 Migração
23. Aceitar a regra "matriz idêntica até a fase 7" e uma nova linha de base aprovada a cada item da fase 7.
24. Re-roteirizar as exibições quando a fase 7 mudar tempos, ou congelar os golpes usados nelas.
25. Ordem: sensação primeiro (fase 2) ou composição primeiro (fase 4). Recomendo sensação primeiro: maior ganho percebido, risco mínimo.

### K.6 Conflitos com as premissas da auditoria visual (provisórias)
| Premissa visual | Ponto de contato no combate | Conflito? |
| --- | --- | --- |
| Corpo desenhado por pose + braços e cabo do rig (caminho B) | `PoseSolver` continua calculando mãos e cabo por IK; o corpo escolhe o quadro mais próximo (`DrawnBody`, `BodyFrameSet.category_for`) | **Compatível**, com uma ressalva: novas poses (reações por força, fortes próprios, trilhas por golpe) caem em quadros de corpo existentes; se ficarem longe demais, o corpo volta ao manequim. Cada pose nova pede quadro desenhado ou aceitação do recuo |
| Pivô do ombro global (`ArmGeometry.FRONT_SHOULDER/BACK_SHOULDER`) | alcance dos braços em `ArmGeometry.constrain`; posições de mão das finalizações (`PoseKey.grip`) | **Possível conflito:** se a auditoria visual decidir ombro por personagem ou por quadro, as finalizações e as estratégias de pose por arma precisam ler o pivô do personagem; poses autoradas em coordenadas do corpo podem deslocar |
| Braço com espessura corrigida | nenhum (só desenho) | não |
| Duplicação por peças do manequim sobre o desenho | nenhum na simulação; afeta `FinisherPlayer` (cópia do rig para metades) | **Atenção:** a finalização usa uma segunda cópia do rig para a metade cortada (ART_DIRECTION, Finalizações); a correção das camadas precisa valer para a cópia |
| Pontos de empunhadura | `WeaponPoseStrategy` proposta (H.4) usaria pontos de empunhadura por arma | **Dependência:** a fase 5 precisa dos pontos aprovados antes de extrair as estratégias |
| Imagens residuais e reflexo intencionais | esquiva, giro, avanço com corte | não, mantidos |

## Testes e validação

### Estado atual [C/M]
- Executor próprio `tools/run_tests.gd` (`godot --headless --path . --script res://tools/run_tests.gd [-- --filter X]`); **1039 métodos**: simulation 455, blaster_ops 273, presentation 114, core 44, story 41, controllers 35, data 33, modes 31, ui 13.
- Combate do duelo bem coberto por nome: parry 26, esquiva 23, finalização 23 (+30 em `test_finishers.gd`), sequência 18, técnica 16, choque 9, disputa 6, ferimento 6, exaustão 7, poder 45.
- **Lacunas**
  - Nenhum teste roda a matriz; ela vive em `tools/simulate.gd` com lista de elenco própria (`MATRIX_CAST`), diferente de `DuelMode.CAST` e da lista fixa de `test_cast.gd`.
  - Determinismo só Guardião × Sombra (`test_determinism.gd`); `MatchSimulation` não tem `state_hash()`.
  - 0 testes de "combo" e de escala de dano; nenhum de assimetria de lado.
  - Nenhum teste de compatibilidade arma × finalização além de "duas lâminas" e de família.
  - Nenhum teste de "a simulação não lê apresentação" (grep de arquitetura).
  - Visual: capturas manuais (`build/v12_*`), sem comparação automática de pixel.

### O que validar em cada fase
| Tipo | Validação |
| --- | --- |
| Unidade | requisitos de finalização; `CharacterResolver` (ordem de precedência, sem mutar origem); máscaras de cancelamento; rotas |
| Integração | todos os modos de duelo montam e jogam N ticks com cada personagem; protagonista nos estilos |
| Simulação 60 Hz | determinismo por par e com lados trocados; snapshot/restore no meio de finalização, disputa e Singularidade |
| Regressão | mini-matriz de ouro; tabela de ouro de finalizações; ouro do personagem resolvido; exibições terminando na finalização roteirizada |
| Compatibilidade | matriz D.5 como teste de dados: nenhum personagem com combinação ✗; toda finalização do pool aceita pelo menos um alvo do elenco |
| Animação | capturas pixel a pixel em estados-chave (fase 5a); % de corpo desenhado em IA × IA |
| Modos | Operações e naves: testes atuais iguais (nada deve mudar); `ops_routes.tscn` igual |
| Desempenho | 60 FPS no duelo mais pesado (pendente no ROADMAP, fase 8) e no Web |

### Critérios objetivos de conclusão
- Fases 0–6: todos os testes passam, **matriz idêntica** (hit 50784, clash 2452, lock 114, press 2), ouros idênticos, grep `simulation/` por `MotionFamily|FinisherStyle|PoseSolver` = 0 a partir da fase 3.
- Fase 2: forte e rápido distinguíveis em captura sem som; bloqueio de forte com receita e som próprios; replay do golpe final sincronizado.
- Fase 7: por item, taxa de vitória de cada par dentro da faixa aprovada, 6–9 golpes limpos até o K.O., round ~15 s (GAME_DESIGN §12), Tutorial e exibições atravessados por teste.

## Respostas aos critérios de sucesso (resumo)
1. **Organização atual:** simulação determinística com resolvedores estáticos e estados; personagem como `CharacterData` plano; pose procedural por família (A, B).
2. **Limitações:** eixos de identidade misturados, moveset fixo, finalizações em enum por família, solver monolítico, ritmo idêntico no elenco, reação corporal única (A, C, E, F).
3. **Responsividade e fluidez:** suavização de pose e progresso visual (E.3), feedback de forte/bloqueio (C.5), cancelamentos e rotas como decisão (K.4).
4. **Separar famílias, armas e estilos:** três eixos resolvidos no carregamento; família vira perfil de animação (D.3, H.3).
5. **Identidade individual:** assinatura por camada sobre os padrões do estilo (D.4).
6. **Ataques e combos escaláveis:** golpes por referência no estilo, variantes por arma, `ChainRoute` absorvendo `heavy_chain`/`follow_up` (H.3, fase 7).
7. **Defesas, parries e esquivas:** escada mantida; variantes por estilo em dados; Pressão revisada (C.3, K.4).
8. **Finalizações flexíveis:** requisitos e encenação em dados, catálogo, pool no estilo (F.4, H.5).
9. **Estilos da História:** `StoryStyleData` + estilos novos por arma, um por vez com arte (G.3).
10. **Habilidades:** manter os três níveis; passivas como modificadores; não agrupar status (H.6).
11. **Equilíbrio reutilização × individualidade:** estilo dá o padrão, personagem sobrescreve o que o define (D.3, D.4).
12. **Migrar sem quebrar modos:** fases 0–8 com ouro e matriz idênticos até a fase 7 (I).
13. **Validar:** seção "Testes e validação".
14. **Auditoria visual:** K.6.

## Verificação desta auditoria
- **Nenhum arquivo do repositório alterado:** só leitura (Read, Grep, Glob, `cat`, `wc`, `grep`, `ls`) e este arquivo de plano fora do repositório. Conferir com `git status --porcelain` (igual ao estado inicial da sessão: os `.tres` de `data/hunts`, `data/infiltration` e `data/space` já estavam modificados antes, por outro trabalho).
- **Reproduzir as medições:**
  - ramos do solver: `grep -c '^\s*if \|^\s*elif ' presentation/fighters/pose_solver.gd` (127), `grep -c 'match ' …` (20), `wc -l` (1553);
  - ids de personagem fora de dados: `grep -rn '&"guardian"' simulation controllers` (vazio);
  - leituras de família na simulação: `grep -rn '\.family' simulation` (só `consequences.gd:54`);
  - pools de execução: `grep -n finisher_pool data/families/*.tres`;
  - matriz: `godot --headless --path . --script res://tools/simulate.gd -- --matrix all --duels 10 --difficulty hard` (linha de base no ROADMAP:15);
  - testes: `godot --headless --path . --script res://tools/run_tests.gd`.
- **Hipóteses que pedem execução antes de virar decisão:** E3/E4 e G-F4 (captura tick a tick e replay), G-D3 com humanos (playtest), vantagem de lado (matriz com lados trocados, já alternados pela ferramenta), ganho real de "sensação" (playtest do autor).
