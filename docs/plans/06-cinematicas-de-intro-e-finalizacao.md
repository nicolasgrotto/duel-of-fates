# Plano 06 — Cinemáticas em pixel art detalhado: intros e finalizações (versão 1.3)

> Pedido do autor em 04/12/2026: planejar para a versão 1.3 animações cinematográficas em pixel art de altíssimo detalhe para as intros dos personagens e para as finalizações. Os sprites do jogo continuam no combate. Na intro e na finalização, uma transição troca os sprites por uma representação muito mais detalhada, e outra transição devolve o fluxo normal da partida. A referência é a apresentação das *Dramatic Intros* e *Dramatic Finishes* de Z Legends 3, só como ideia de apresentação e nível de qualidade, nunca como fonte de personagens, animações, poses, composições ou recursos. Proposta para aprovação; nada aqui foi implementado. As tasks estão em `build/1.3/cinematic_tasks/` (citadas como **CN-NN**), geradas junto com este plano. A fila tem a sua própria regra de aprovação, e nenhuma task começa antes dela.

**Decisões do autor já respondidas (04/12/2026):**

- **R-1. Grade.** As cinemáticas usam uma grade 2× mais fina que a do duelo, **1280×720**: 1 pixel = 1 px de tela em 720p, 1,5 px em 1080p e 2 px em 1440p. O duelo continua em 640×360.
- **R-2. Produção.** O **Codex gera os quadros-chave**, o pipeline converte e o autor aprova por lote. É o fluxo do elenco (AT-34 a AT-45) e da intro da Saga (AT-77).
- **R-3. Web.** As cinemáticas vão num **pacote separado, baixado sob demanda**. Enquanto ele não chega, vale o comportamento atual (entradas e finalizações do rig).
- **R-4. MVP.** **Guardião e Ceifador.**

## 1. Objetivo

1. **Contraste.** Dar a cada personagem uma intro e uma finalização cinemáticas, com quadros desenhados, poses expressivas, câmera, luz e efeitos. O contraste com o sprite do combate é parte da experiência.
2. **Transições.** Entrar e sair dessa representação por transições construídas para o estilo do jogo (silhueta, luz da lâmina, revelação em degraus de pixel). Nada de esconder um sprite e mostrar outra imagem.
3. **Simulação intacta.** Sem regra nova, sem tempo novo, sem resultado diferente. Matriz e ouros idênticos do começo ao fim.
4. **Crescer por dados.** Personagem novo, sequência nova ou confronto novo entra como arquivos novos (storyboard, fontes, recurso gerado, linha no catálogo), sem código específico por personagem.
5. **Reserva sempre.** Com ou sem cinemática, o jogo funciona como hoje: personagem sem asset, traje incompatível, protagonista, Web sem o pacote ou opção desligada.

## 2. Conceito

### 2.1 Duas representações

| | Representação de jogo (existe) | Representação cinemática (nova) |
| --- | --- | --- |
| Onde | Todo o combate | Intro antes do round 1; finalização no K.O. decisivo |
| Técnica | Rig (`FighterRig`) com corpo desenhado (`DrawnBody`), pose calculada da simulação | Quadros desenhados, quadro a quadro, roteirizados |
| Grade | 640×360 (1 pixel = 1,5 u) | 1280×720 (R-1) |
| Tamanho do personagem | 92–109 px | Ponte de 184–218 px (exatamente 2×), planos médios de 360–480 px, closes cortados |
| Sincronia | Obedece à simulação tick a tick | Não precisa: é apresentação roteirizada; a simulação espera ou segue escondida |
| Cor | Mapa de material com paleta e rampa do traje | O mesmo mapa de material, com mais tons por slot |
| Luz | Luz da lâmina por normal map | Máscara de luz pintada, tingida pela lâmina escolhida |

### 2.2 Intro cinemática

1. O duelo abre com os sprites nas posições de início.
2. A câmera se aproxima do lutador da esquerda e o mundo escurece. O desenho detalhado aparece **sobre o sprite, na mesma pose e no mesmo lugar**, em degraus de pixel (revelação).
3. A sequência mostra a personalidade, a arma e a ignição.
4. Ela termina na pose de guarda, com a lâmina acesa, no lugar do sprite. A ocultação devolve o sprite e a câmera recua.
5. O mesmo acontece com o lutador da direita.
6. A INTRO curta da simulação (1,6 s, "ROUND 1") toca e a luta começa.

**Intro de confronto:** uma sequência dupla substitui as duas individuais em pares escolhidos pelo autor (D-C16).

### 2.3 Finalização cinemática

1. No K.O. decisivo que já teria uma finalização do rig (`Finisher.Kind` ≠ `NONE`), a sequência do matador que cobre aquela finalização entra por um clarão no impacto.
2. A sequência mostra preparação, impacto e conclusão com quadros próprios: não é o golpe normal com efeitos por cima.
3. Embaixo, a finalização do rig segue escondida até assentar.
4. A saída devolve o mundo já no estado final, coerente com o que a cinemática mostrou, e o fluxo da partida continua: resultado, próxima luta ou próxima exibição.

### 2.4 Glossário

| Termo | Significado |
| --- | --- |
| Cinemática | Sequência quadro a quadro da representação cinemática. No código, `Cinematic*` em `presentation/cinematics/` e `data/cinematics/` |
| Intro cinemática | Cinemática de um personagem antes do round 1 |
| Intro de confronto | Cinemática dupla de um par de personagens, que substitui as duas individuais |
| Finalização cinemática | Cinemática do matador no K.O. decisivo |
| Finalização do rig | O que GAME_DESIGN §10 chama de "finalização cinematográfica" (fase 8: `Finisher.Kind`, `FinisherMotion`, `FinisherPlayer`). Continua existindo e é a reserva. O código não muda de nome |
| Ponte | Desenho fino na pose exata do rig, em escala 2,00, usado na revelação e na ocultação |
| Kit de vítima | De 4 a 6 desenhos de reação de um personagem, reaproveitados por todos os matadores |
| Classe de estado final | Como a finalização termina: cabeça fora, metades, arremessado, carbonizado… Liga a cinemática à finalização do rig escondida |
| Pré-roll | Intervalo em que o duelo já está montado e o executor de ticks ainda não começou; é onde tocam as intros cinemáticas |
| Portão do fim da partida | Espera que segura o replay, o resultado ou a próxima luta até a cinemática terminar |
| Reserva | O comportamento atual, usado sempre que a cinemática não pode tocar |

## 3. Auditoria dos sistemas afetados (04/12/2026)

### 3.1 Método

- Li os documentos da hierarquia (DESIGN, design/, GAME_DESIGN, content/CHARACTERS, ARCHITECTURE, ROADMAP), os planos 04 e 05, as filas `build/agent_tasks/` e `build/emergency_tasks/`, o brief da intro da Saga e as lições do fluxo de arte.
- Consultei o grafo (`graphify-out/GRAPH_REPORT.md`). Ele foi construído no commit `23887724`, e o HEAD é `a051d08b`: está um pouco atrás, então serviu para localizar módulos e cada conclusão foi conferida no código.
- Fiz três investigações dirigidas: intro de ponta a ponta; K.O. e finalização; renderização, cenas, assets, Web e áudio. Li pessoalmente `screens/duel/duel_screen.gd:55-124,293-331,380-545`, `presentation/fighters/fighter_view.gd:146-185,500-563,630-662`, `presentation/fighters/fighter_material.gdshaderinc`, `screens/cutscene/cutscene_player.gd`, `presentation/audio/duel_audio.gd:394-404`, `presentation/hud/hud.gd:100-163` e `modes/duel_mode.gd`.
- Fora do escopo, de propósito: Operações, Naves e Combate em plataformas (não usam `FighterView` nem a tela do duelo), Saga além do embrulho do duelo, IA e balanceamento.

### 3.2 Mapa dos sistemas

| Sistema | Evidência | Como funciona hoje | O que muda com as cinemáticas |
| --- | --- | --- | --- |
| Fases da partida e relógio da INTRO | `simulation/match_simulation.gd:6,107-146,368-379`; `data/balance/combat_config.gd:114-117` | `INTRO`, `FIGHT`, `KO`, `OVER`. A INTRO dura 3,6 s no round 1 com entradas (título no último 1 s) e 1,6 s nos outros casos (`intro_seconds`, `plays_fighter_intros`). Pular usa o bit 18 do `Intent` ou um toque de ataque. Toda intent da INTRO é neutra | **Nada.** A intro cinemática toca antes do 1º tick. Quando todas as entradas da partida são cinemáticas, `rules.fighter_intros = false` é decidido na configuração |
| Abertura do duelo | `screens/duel/duel_screen.gd:62-86` | `build_setup` → `MatchSimulation.new` → `start_match` → `_build_scene` → `_runner.start` → `_bind_presentation` | Ponto de extensão: o plano é resolvido entre `build_setup` (`:66`) e `MatchSimulation.new` (`:69`). O executor só liga quando o diretor libera |
| Regras por modo | `modes/versus_mode.gd:12`, `two_player_mode.gd:17`, `spectate_mode.gd:12`, `arcade_mode.gd:39`, `survival_mode.gd:37`, `story_mode.gd:32`, `hunt_mode.gd:53`, `modes/saga/saga_embeds.gd:23-26`, `data/exhibition_bout.gd:20` | Cada modo copia `Settings.fighter_intros`. Na Exibição a entrada fica sempre ligada; no Treino, lições, desafios e galeria, desligada. No CPU×CPU não dá para pular (só o `PlayerController` pede o pulo) | Política por modo (§6.4): um método novo na base `DuelMode` com padrão em dados. Só a Sobrevivência sobrescreve, para limitar a intro à 1ª luta |
| Entradas do rig | `presentation/fighters/fighter_view.gd:633-661`; `pose_solver.gd:478-509`; 17 arquivos em `data/intros/` | Pose, ignição, capuz e capa seguem o relógio da INTRO (`IntroData` estende `PoseTrack`) | Ficam como reserva e como opção "Simples". São suprimidas só no lutador que já teve a cinemática |
| Ignição | `fighter_view.gd:148-155` (`reset_round(ignite)`), `:540-541`; `duel_screen.gd:298` | Na montagem, `reset_round(phase == INTRO)` apaga a lâmina, que reacende sozinha em 0,3 s fora da entrada do rig | O diretor segura a ignição no pré-roll e deixa o round 1 começar aceso depois da cinemática (D-C2) |
| K.O. e escolha da finalização | `match_simulation.gd:329-366,382-383,517-533`; `simulation/combat/consequences.gd:39-66` | Finalização só no K.O. decisivo (`is_deciding`) com `rules.finishers`. O sorteio da família usa `posmod(seed*31 + tick*7 + round_number, n)` com o **tick absoluto**. O K.O. dura 2,6 s, mais 1,6 s com cinemática ou mais 3,4 s na longa (4,2 ou 6,0 s) | **Nada.** O gatilho lê `event.finisher` no `DEATH` |
| Finalização do rig | `fighter_view.gd:266-331,361-391`; `presentation/fighters/finisher_player.gd` (441 linhas); `data/finishers/` (51 tipos, 42 coreografias); `data/finisher_pools/` (9 conjuntos); `data/finishers/catalog.tres` | O matador toca o `FinisherMotion`, a vítima cria o `FinisherPlayer` (cópias do rig, cortes, brasas, fumaça) e as deixas de som saem por `finisher_cue`. Cada personagem tem de 5 a 8 finalizações candidatas | Continua tocando escondida durante a cinemática; os cues ficam mudos; o mundo só reaparece assentado |
| Fim da partida | `duel_screen.gd:449-463,466-513,520-545` | `MATCH_ENDED` → `_on_match_ended` adiado. Exibição chama `after_match`; senão, replay (se ligado e houve morte) ou resultado | Portão: espera o diretor. Replay pulado depois de cinemática (D-C9) |
| Câmera lenta | `presentation/tick_runner.gd:35-43,99-100` | 0,3× por 0,8 s no `DEATH` (só apresentação) | A cinemática anda em tempo real; o mundo escondido segue a própria escala |
| Grade e palco | `presentation/camera/pixel_stage.gd:22-109`; `pixel_upscale.gdshader`; `camera_rig.gd:38-134` | SubViewport com nearest e transformações presas ao pixel, ampliado por sharp bilinear (aceita escala não inteira). A câmera anda em pixels inteiros | Segundo palco 1280×720 com o mesmo shader de ampliação. Foco novo no `CameraRig`: no zoom neutro, 1 px do jogo = 2 px da cinemática em qualquer altura de janela |
| Camadas de tela | `duel_screen.gd:122-202`; `presentation/effects/screen_effects.gd` (camada 30); `hud.gd` (10); `exhibition_card.gd` (6); `debug_overlay.gd` (40) | Dentro da grade: mundo (0), dessaturação (1), brilho aditivo (2). Na tela: palco (0), cartão (6), HUD (10), painéis (11), letterbox e clarão (30), F3 (40) | Cinemática numa CanvasLayer 20: acima do HUD, abaixo do letterbox, do clarão e do F3 |
| Material dos lutadores | `presentation/fighters/fighter_material.gdshaderinc:1-61`; `palette_ramp.gd`; `fighter_rig.gd:28,483-497` | Mapa de material: R = tom, G = slot ÷ 7, B = emissão, A = cobertura. Paleta de 8 cores e rampa de 3 nós por slot vindas do traje. `flash`, cortes, `charred`, `xray`, prótese | A mesma decodificação serve às camadas de personagem, numa variante do shader. Uniform novo `silhouette`, porque `flash` é regravado a cada quadro (`fighter_view.gd:553`); com valor 0 o pixel sai igual |
| Luz da lâmina | `fighter_view.gd:767-823`; `fighter_material_face_light.gdshader` | `PointLight2D` por lâmina com normal map; teto de luz na pele e nos olhos | Máscara de luz pintada, tingida em tempo real pela cor escolhida (prova na CN-04) |
| Cenas da Saga | `screens/cutscene/cutscene_player.gd` (RefCounted); `cutscene_screen.gd`; `data/cutscenes/` | Pranchas estáticas 704×396 (3 camadas), câmera por prancha, letterbox, pular segurando, efeitos reduzidos parados. Só abre como rota de tela cheia | Reaproveitar as convenções, o formato com margem e o palco. `CutsceneData` não é estendido: a semântica é outra (narração com legenda) e mexer nele arrisca a Saga |
| Quadro a quadro | Busca no projeto: nenhum `SpriteFrames`, `AnimatedSprite2D`, `AnimationPlayer`, `hframes` ou `vframes`; `tools/art/pipeline/atlas.py` existe, mas o jogo não usa | O único "troca de desenho" é o `DrawnBody`, por pose mais próxima, não por tempo | Sistema novo, por dados, com o atlas do pipeline |
| Decisão de arte | `design/ART_DIRECTION.md:19` (quadro a quadro descartado), `:32` (conversão não é filtro), `:42-48` (anti-mixel) | — | Exceção documentada (CN-01). O descarte valia para o combate, que precisa sincronizar com a simulação; a cinemática é roteirizada e não precisa |
| Importação | 1.844 arquivos `.import` de textura, todos Lossless (`compress/mode=0`) e sem mipmaps; filtro definido no viewport | — | A mesma regra, sem compressão VRAM |
| Web | `export_presets.cfg:9-11`; build atual com PCK de 70.267.548 B (~67,0 MiB) para um teto de 70 MiB (ROADMAP, 03/12/2026); sem threads; `core/scene_router.gd:105-141` (`required_resources`) | A Web baixa o PCK inteiro antes de abrir; só ~3 MiB livres | Pacote por personagem sob demanda (R-3, prova na CN-05) |
| Áudio | `duel_audio.gd:123-128,261-265,394-404`; `core/audio_director.gd` | Deixas das finalizações por `finisher_cue`. No `DEATH`, nocaute, apagar, `muffle(1,1)` e `duck_music(2,2)`. Ignição por sondagem do comprimento da lâmina na INTRO. `play_sting` existe | Deixas próprias. Cues do rig mudos durante a cinemática. Sem ignição repetida. Música por D-C18 |
| Opções | `core/settings.gd:20-23,160-163,193-196`; `screens/options/options_screen.gd`; `localization/strings.csv:952-953` | `fighter_intros`, `show_finishers`, `final_blow_replay` e `reduced_effects`, todas salvas | Estados novos (D-C3), com migração |
| Testes e ouros | `tests/*/test_fighter_intros.gd` (5 arquivos); `tests/simulation/test_finishers.gd`; `tests/golden/finishers.txt` (3.072 linhas); 25 ouros de personagem; `tests/simulation/test_architecture.gd:4` | Os ouros usam `MatchRules.new()` (entradas desligadas). Os ouros de personagem serializam todos os campos do `CharacterData` | Nenhum campo novo em `CharacterData` ou `FighterArt` (mudaria os 25 ouros). A catraca de arquitetura passa a proibir a simulação de ler cinemáticas |
| Tamanho dos scripts | `fighter_view.gd` 843, `pose_solver.gd` 1392, `fighter_rig.gd` 774, `finisher_player.gd` 441, `duel_screen.gd` 545 linhas | Não existe catraca de tamanho | Diretor, vista e reprodutor ficam em arquivos próprios; nos existentes, só APIs pequenas |
| Plano 04 | `docs/plans/04-arquitetura-e-finalizacoes.md`; nenhum `KoStaging` no código | P1 a P4 aprovadas em 20/11/2026; nenhuma fase virou task | Sem dependência dura. Se a P4-F5 entrar, vai antes ou depois da CN-10 e da CN-12, nunca junto |

### 3.3 O que se reaproveita

- `PixelStage` e `pixel_upscale.gdshader`: palco e ampliação, com encaixe em pixel de tela.
- O mapa de material, `PaletteRamp` e as paletas dos trajes, para que traje e rampa recolorem a cinemática sem textura nova.
- `ScreenEffects` (letterbox de 11% e clarão de até 0,35), `CameraRig` (impulso, recuo, punch-in), `EffectsConfig.fade_steps` e a camada de dessaturação.
- Convenções do `CutscenePlayer` e da tela de cenas: efeitos reduzidos param câmera e paralaxe; a margem de 10% nas camadas permite movimento de câmera.
- `SceneRouter.required_resources`: pré-carga antes do `open()`, com thread no desktop.
- `AudioDirector`/`SoundBank`/`DuelAudio` e as ferramentas de síntese (`tools/audio/synth_audio.py`).
- O pipeline de imagens (`tools/art/pipeline/`: chroma, detecção de bloco, quantização, limpeza, material, relatório, `atlas.py`), o gerador determinístico com `--check` no estilo do `tools/saga/make_intro.py` e a exportação de manequim (`pose_export.tscn`, `run.py poses`).
- A ferramenta de inspeção (`tools/inspect/`) e o padrão de folhas para aprovação.
- O padrão "achado pelo caminho, sem campo no `CharacterData`" (`ReactionIdentity.for_character`, `data/reaction_identity.gd`).

### 3.4 O que precisa ser estendido

| Onde | Extensão | Por quê |
| --- | --- | --- |
| `fighter_material.gdshaderinc`, `FighterRig` | Uniform `silhouette` (cor e quantidade) em `DYNAMIC_PARAMETERS` e `set_silhouette` | Transição por silhueta; o `flash` não serve porque o `FighterView` o regrava a cada quadro |
| `FighterView` | Esconder o lutador (rig, lâmina, luz, reflexo), segurar a ignição, suprimir a entrada do rig, consultar `death_settled()` | Pontes, pré-roll e retorno depois da finalização |
| `CameraRig` | `focus(ponto, zoom, segundos)` e soltura | A ponte exige zoom neutro, onde 1 px do jogo = 2 px da cinemática |
| `DuelAudio` | Silenciar `finisher_cue` enquanto a cinemática toca e aceitar lâmina já acesa sem tocar a ignição | Evitar som duplicado |
| `Hud` | Reenfileirar o título "ROUND 1" quando o executor ligar | No pré-roll, o título apareceria e sumiria antes da INTRO real |
| `DuelScreen` | Resolver o plano, adiar o executor, encaminhar `DEATH` ao diretor, portão em `_on_match_ended` | Integração |
| `DuelMode` | `cinematic_policy()` com padrão em dados; a Sobrevivência sobrescreve | Política por modo |
| `Settings` e Opções | Estados novos e migração | D-C3 |
| `export_presets.cfg` e `.github/workflows/web.yml` | Excluir `assets/cinematics/` do PCK principal e exportar os pacotes | R-3 |
| `tests/simulation/test_architecture.gd` | A simulação não lê `data/cinematics` nem `presentation/cinematics` | Contrato 1 |

### 3.5 Limitações e armadilhas encontradas

1. **Ignição no pré-roll.** Com o executor parado, `_process` do `FighterView` continua e acende a lâmina em 0,3 s (`fighter_view.gd:540-541`).
2. **Ignição repetida no som.** `DuelAudio._update_ignition` toca a ignição sempre que o comprimento sobe de 0 durante a INTRO (`duel_audio.gd:398-402`).
3. **Título fora de hora.** `Hud.setup` enfileira o título e `_show_title` o mostra assim que `phase_ticks ≥ intro_title_tick()`, que é 0 na intro curta (`hud.gd:120-129,159-160`). No pré-roll, ele expiraria antes da INTRO real.
4. **`ROUND_STARTED` do round 1 não chega à apresentação.** Ele é emitido em `start_match`, antes do executor (`duel_screen.gd:73`; o primeiro `step` zera os eventos). Nada da cinemática pode depender desse evento.
5. **O sorteio da família depende do tick absoluto.** Trocar `rules.fighter_intros` muda a duração da INTRO e, com ela, qual finalização da família sai, exatamente como a opção atual já faz. É determinístico por configuração e foi aceito (contrato 1).
6. **CPU×CPU não pula a intro hoje.** O pulo da cinemática é pedido da apresentação, então vale em todo modo.
7. **A opção Finalizações só esconde o desenho.** A simulação escolhe a finalização e alonga o K.O. igualmente (`test_finisher_presentation.gd:415-436`).
8. **O relógio da pose de quem corta não escala com a câmera lenta**, ao contrário da vítima e das deixas (achado do código, não medido). Afeta só o rig escondido; fica registrado para o plano 04.
9. **A Exibição sobrepõe o cartão de título à intro** (`duel_screen.gd:113-119`). Com cinemática, o cartão entra depois dela.
10. **Web: só ~3 MiB livres no PCK principal.** Qualquer cinemática no PCK principal estoura o teto (R-3).
11. **Escala de janela livre.** A grade do jogo no neutro é altura ÷ 360 e a cinemática é altura ÷ 720, então a razão 2 vale em toda altura. O encaixe de escala inteira do `PixelStage` (a menos de 0,4%) exige alinhar as duas grades nas pontes (CN-10).
12. **A cópia da finalização do rig não tem reflexo das metades** (`fighter_reflection.gd:20-24`). Sem efeito aqui, porque o mundo fica escondido enquanto a finalização toca.

### 3.6 Decisões registradas que este plano revê

| Documento | Decisão atual | Revisão proposta | Task |
| --- | --- | --- | --- |
| `design/ART_DIRECTION.md:19` | Sprites quadro a quadro descartados (volume de arte, sem sincronia com a simulação) | Continuam descartados no combate. Exceção para a representação cinemática, que é roteirizada, curta e não sincroniza com a simulação | CN-01 |
| `design/ART_DIRECTION.md:14-15` | O mundo inteiro numa grade única (1 pixel = 1,5 u) | A cinemática tem grade própria de 1280×720, em razão exata de 2 com a do duelo, nunca misturada na mesma imagem fora das pontes | CN-01 |
| `design/VFX.md:36` | Introduções sem clarões, rastros extras ou câmera adicional | Vale para as entradas do rig. As cinemáticas têm regras próprias (§8), dentro dos limites do VFX | CN-01 |
| `docs/tasks/README.md`, tabela Versões | "Não haverá 1.3" | 1.3 planejada neste plano | Feita junto com este plano |

## 4. Arquitetura proposta

### 4.1 Visão geral

```
Configuração (DuelScreen.open, antes de MatchSimulation.new)
  CinematicResolver.plan(setup, opções, política do modo, CinematicCatalog, disponibilidade dos pacotes)
    → CinematicPlan: intros (ou confronto), finalizações por matador, kits de vítima, recursos a pré-carregar
    → rules.fighter_intros = false quando todas as entradas da partida forem cinemáticas

Simulação (sem mudança) ── estado (só leitura) + eventos ──▶ Apresentação
   FighterView / FighterRig ......... + silhueta, esconder, segurar ignição, suprimir entrada, death_settled
   CameraRig ........................ + foco (zoom neutro na ponte)
   ScreenEffects .................... letterbox e clarão (reaproveitados)
   DuelAudio / AudioDirector ........ + cues do rig mudos, ignição sem repetição, deixas da cinemática
   CinematicDirector (novo, filho do DuelScreen)
     ├ pré-roll da intro (o executor só liga quando a intro termina ou é pulada)
     ├ DEATH coberto → finalização cinemática; portão do fim da partida
     ├ CinematicTransitions: revelação, ocultação, silhueta, clarão, corte por lâmina, degraus
     └ CinematicView (CanvasLayer 20; palco 1280×720 com margem; nearest; pixel_upscale.gdshader)
          ├ CinematicPlayer (RefCounted: tempo, plano, desenho de cada camada, câmera, deixas, pular)
          ├ camadas em pool com cinematic_material.gdshader (inclui fighter_material.gdshaderinc)
          └ CinematicBlade (lâmina, ignição e rastro por código) e partículas (brasa, fumaça, faísca)

Dados: data/cinematics/catalog.tres · data/cinematics/sequences/<seq>.tres (gerados)
       data/cinematics/victim_kits/<id>.tres · data/balance/cinematic_config.gd/.tres
Assets: assets/cinematics/<personagem>/<seq>/ (atlas de material, máscara de luz, fundos) → pacote por personagem na Web
Ferramentas: tools/art/pipeline/run.py cinematic (fontes → grade → material → atlas → .tres, sha256, --check)
             storyboard docs/art-briefs/cinematics/<seq>.md → gerador e animatic · tools/inspect set=cinematic
```

### 4.2 Peças

| Peça | Onde | Papel |
| --- | --- | --- |
| `CinematicConfig` | `data/balance/cinematic_config.gd` + `.tres` | Tempos e degraus das transições, escurecimento do mundo, durações máximas, camada, orçamentos, limites de clarão e de estrobo. Nenhum número solto em script |
| `CinematicSequence` | `data/cinematics/cinematic_sequence.gd`; instâncias geradas em `data/cinematics/sequences/` | id, tipo (`INTRO`, `PAIR_INTRO`, `FINISH`), papéis, duração em ticks, planos, deixas, transições de entrada e saída, pontes, trajes aceitos e, nas finalizações, tipos cobertos e classe de estado final |
| `CinematicShot` | Sub-recurso | Duração, câmera (início e fim, em pixels da grade cinemática, só translação), camadas, corte para o próximo plano |
| `CinematicLayer` | Sub-recurso | Papel (`BACKGROUND`, `ACTOR_A`, `ACTOR_B`, `KILLER`, `VICTIM`, `FX`, `BLADE`, `FOREGROUND`), tira de desenhos, paralaxe, deslocamento por chave, modo de material (`PALETTE`, `DIRECT`, `ADDITIVE`) |
| `CinematicStrip` | Sub-recurso + atlas | Atlas do mapa de material e da máscara de luz, recortes, pivôs, âncoras e quantos ticks cada desenho segura |
| `CinematicCue` | Sub-recurso | Tick e tipo (`SOUND`, `FLASH`, `SHAKE`, `LETTERBOX`, `MUSIC`, `PARTICLES`), com parâmetros: som do banco, volume, tom, barramento, intensidade |
| `CinematicTransition` | Sub-recurso | Tipo (`REVEAL`, `CONCEAL`, `SILHOUETTE`, `IMPACT_FLASH`, `BLADE_WIPE`, `STEPS_TO_BLACK`), duração e degraus |
| `VictimKit` | `data/cinematics/victim_kits/<id>.tres` | Desenhos de reação por pose (§7.4), peça da cabeça e trajes aceitos |
| `CinematicCatalog` | `data/cinematics/catalog.tres` | Regras de intro por personagem, de confronto por par, de finalização por matador (ou família) com tipos cobertos e classe final, de kits e de pacote por personagem. Caminhos guardados como texto, sem carregar |
| `CinematicResolver` | `presentation/cinematics/cinematic_resolver.gd` (estático) | Transforma configuração, opções, política, catálogo e disponibilidade num `CinematicPlan`. Determinístico; roda uma vez por partida |
| `CinematicPlan` | `presentation/cinematics/cinematic_plan.gd` (RefCounted) | Resultado da resolução; linhas para o F3 |
| `CinematicPlayer` | `presentation/cinematics/cinematic_player.gd` (RefCounted) | Relógio, plano atual, desenho de cada camada, câmera, deixas (uma vez), pular, efeitos reduzidos. Testável sem árvore, como o `CutscenePlayer` |
| `CinematicView` | `presentation/cinematics/cinematic_view.gd` | CanvasLayer 20 com SubViewport 1280×720 mais margem, nearest, `pixel_upscale.gdshader` e encaixe em pixel. Camadas em pool, material de paleta por papel, lâminas, partículas e máscara de revelação |
| `cinematic_material.gdshader` | `presentation/cinematics/` | Inclui `fighter_material.gdshaderinc` (uma decodificação só) e soma a máscara de luz tingida pela lâmina, com o teto de pele de `skin_light_ceiling` |
| `CinematicBlade` | `presentation/cinematics/cinematic_blade.gd` | Núcleo, halo, ignição e rastro entre as âncoras de emissor e ponta, na cor escolhida, para lâmina simples, dupla, haste, bastão e emissor no cabo |
| `CinematicTransitions` | `presentation/cinematics/cinematic_transitions.gd` | Revelação e ocultação por dither Bayer 4×4 na grade cinemática, silhueta, clarão, corte por lâmina, degraus para o preto, escurecimento do mundo |
| `CinematicDirector` | `presentation/cinematics/cinematic_director.gd` (filho do `DuelScreen`) | Pré-roll, finalização, portão, pular, HUD, toque, áudio, F3 e liberação de memória |
| `CinematicPacks` | `core/cinematic_packs.gd` (serviço; autoload só se a CN-05 mostrar necessidade) | Na Web: pré-busca, download, montagem e estado por personagem. No desktop: sempre disponível |

### 4.3 Fluxo da intro

1. `DuelScreen.open()`:
   - monta a configuração (`build_setup`, `resolve_characters`, `fill_default_looks`);
   - resolve o `CinematicPlan`;
   - se todas as entradas forem cinemáticas, `setup.rules.fighter_intros = false`;
   - cria a simulação, chama `start_match`, `_build_scene` e `_bind_presentation`;
   - entrega o executor ao diretor, em vez de ligá-lo.
2. O diretor:
   - segura a ignição dos lutadores com cinemática e esconde HUD e toque;
   - espera o fade de entrada do `SceneRouter`;
   - toca, por lado (esquerda e depois direita), revelação, sequência e ocultação.
3. Ao terminar ou ao pular:
   - lâminas acesas nos lutadores que tiveram cinemática;
   - HUD visível, título reenfileirado;
   - `_runner.start(...)`, o objetivo do modo e o resto do `open()` como hoje.
4. A INTRO da simulação segue normalmente: curta (1,6 s) se todas eram cinemáticas, ou 3,6 s com a entrada do rig de quem não tinha.

### 4.4 Fluxo da finalização

1. No `DEATH` com `event.finisher` ≠ `NONE`, fora do replay, o diretor consulta o plano: matador coberto, kit da vítima, opção, política, recursos carregados.
2. Se toca:
   - clarão no impacto (T3);
   - cinemática em tempo real;
   - mundo coberto, com a finalização do rig seguindo por baixo;
   - cues do rig mudos; música abaixada pelo tempo da cinemática.
3. Ao terminar (ou ao pular), espera `death_settled()` da vítima e sai por degraus (T5): mundo em silhueta, depois preenchido.
4. `_on_match_ended` espera o diretor. Depois:
   - Exibição: `after_match`;
   - os outros modos: resultado, com o replay pulado (D-C9).

### 4.5 Contratos

1. **Simulação intocada.**
   - Nenhum arquivo de `simulation/`, `controllers/` ou dado de combate muda.
   - Matriz `--duels 12` e ouros (personagens, finalizações, minimatriz) idênticos em toda task.
   - A única regra tocada é `rules.fighter_intros`, decidida na configuração antes do tick 0.
2. **A cinemática não decide resultado nem tempo de simulação.** O mundo continua; o fluxo depois da partida só espera.
3. **Representação única.** Em nenhum quadro o mesmo lutador aparece inteiro nas duas representações, fora dos degraus de transição.
4. **Sempre há reserva.** Sem sequência, sem pacote, traje incompatível, protagonista, opção desligada, modo sem cinemática ou erro de carga: comportamento atual, sem espera nem erro na tela.
5. **Dados, não código.**
   - Sequência nova = storyboard, fontes, recurso gerado e linha no catálogo.
   - Nenhum campo novo em `CharacterData` ou `FighterArt`: o catálogo acha pelo id.
   - Nenhum `if personagem == ...` em script.
6. **Um relógio.** A cinemática anda em tempo real de apresentação: não escala com câmera lenta nem com o replay e pausa junto com a árvore.
7. **Sem alocação por quadro.** Camadas em pool, regiões de atlas pré-calculadas, deixas sem cópia; texturas liberadas ao fim.
8. **Cor do jogo.**
   - Paleta e rampa do traje, cor da lâmina escolhida, cor do tier do Fluxo.
   - Cores fixas no `UiPalette`, números no `CinematicConfig`.
9. **Efeitos reduzidos e fotossensibilidade.**
   - Clarão com alpha ≤ 0,35; estrobo ≤ 3 Hz.
   - Tremor dentro dos limites do VFX.
   - Com efeitos reduzidos: câmera parada nas pontes, sem clarão, sem tremor, degraus mantidos.
10. **Pular.**
    - Um toque de Confirmar ou de ataque, de qualquer jogador, em todo modo (inclusive CPU×CPU): saída curta em ≤ 0,25 s.
    - Deixas puladas não tocam.
    - Na Exibição, durante a cinemática, Confirmar pula só a cinemática.
11. **F3.** Sequência, plano, desenho, tempo, transição, origem (personagem, confronto ou reserva e o motivo), pacote e memória de textura.
12. **Textos.** Nenhuma letra nos desenhos; textos só em `localization/strings.csv`.

### 4.6 Alternativas avaliadas

**Reprodução e organização dos quadros**

| Alternativa | Vantagens | Desvantagens | Veredito |
| --- | --- | --- | --- |
| PNG por quadro no jogo | Simples de revisar e de trocar um quadro | Muitos arquivos e imports, borda desperdiçada, carga mais lenta | Só como fonte (`art/source/`) e revisão |
| **Atlas por sequência** (`atlas.py`) num recurso com recortes, pivôs, âncoras e tempos | Poucos arquivos, carga rápida, melhor compressão, sem alocação (região por desenho), tamanho controlado | Reempacotar ao mudar; textura até 4096 na Web | **Escolhido** |
| **Camadas compostas** (fundo, personagem, tecido solto, lâmina, efeitos) | Lâmina e luz na cor escolhida, fundos e efeitos reaproveitados, menos desenhos | Exagero dá aspecto de recorte (o que o autor não quer) | **Escolhido com limite**: o corpo inteiro é um desenho; camadas só para fundo, efeitos, lâmina, tecido solto e objetos |
| `SpriteFrames` / `AnimatedSprite2D` | Nativo | Sem âncora por quadro, material de paleta por papel nem deixas; sem precedente no projeto | Descartado |
| `AnimationPlayer` (uma cena por cinemática) | Linha do tempo rica no editor | Difícil de gerar por ferramenta e de testar sem tela; edição por agentes frágil; foge do padrão "dados + reprodutor" (`PoseTrack`, `ReactionClip`, `CutscenePlayer`) | Descartado |
| Vídeo (Theora) | Barato de tocar | A compressão destrói o pixel art; sem troca de traje nem de cor de lâmina; peso; desempenho na Web | Descartado |
| Rig em alta resolução ou filtro de pixel | Reaproveita o rig | É exatamente o que o autor não quer; filtro proibido (`ART_DIRECTION.md:32`) | Descartado |
| Estender `CutsceneData`/`CutscenePlayer` | Um sistema só | Semântica diferente (pranchas narrativas, legenda, rota de tela cheia); risco de regressão na Saga | Reaproveitar convenções e palco, não os dados |

**Transições**

| Alternativa | Veredito |
| --- | --- |
| Corte seco (esconde o sprite, mostra a imagem) | Recusado pelo autor; só como parte de um clarão |
| Mistura por transparência | Proibida: o anti-mixel não admite transparência parcial em sprite |
| Zoom do pixel art | Reamostra o pixel (mixel); recusado |
| **Revelação em degraus de dither** sobre o rig, na mesma pose e escala 2,00 | **Escolhida** para intros |
| **Silhueta e luz de lâmina** | **Escolhida** como alternativa e na saída das finalizações |
| **Clarão no impacto** | **Escolhido** na entrada das finalizações |

**Vítima nas finalizações**

| Alternativa | Veredito |
| --- | --- |
| Desenhar cada par matador × vítima | Inviável (15 × 15 combinações) |
| Vítima genérica | Fere a identidade e o teste da silhueta |
| **Kit de vítima por personagem**, reaproveitado | **Escolhido** (D-C8) |
| Finalização só com o matador (vítima em silhueta ou fora de quadro) | Recurso de composição permitido dentro das sequências, não regra |

## 5. Formato e pipeline dos assets

### 5.1 Grade, quadro e escalas

- **Grade cinemática:** 1280×720, ampliada pelo `pixel_upscale.gdshader`, encaixada em pixel de tela, sem zoom por reamostragem. O zoom de câmera é sempre desenhado; a câmera só translada em pixel inteiro da grade cinemática.
- **Camadas de fundo:** 1408×792 (64 px de margem em x e 36 px em y de cada lado, os mesmos 10% das pranchas da Saga). Telas mais largas que 16:9 mostram a margem; além dela, barras laterais. O essencial fica na área 16:9.
- **Área útil com letterbox** (barras de 11%, `effects_config.gd:149-152`): **1280×562**. Nada essencial sob as barras; as barras ficam fechadas durante toda cinemática (o letterbox é o motivo cinematográfico do jogo, DESIGN "Identidade").

| Escala | Altura do personagem (px da grade cinemática) | Uso |
| --- | --- | --- |
| Ponte | Exatamente 2× o rig (184–218 px) | Revelação, ocultação, retorno |
| Médio | 360–480 px (figura inteira na área útil) | Ações de corpo inteiro, kits de vítima |
| Busto | 600–900 px (cortado) | Gestos, ignição, olhar |
| Close | Rosto, mãos ou cabo (cortado) | Momentos-assinatura |

- **Proporções:** seguem o rig e a folha de modelo do personagem (cabeça heroica de ~1/6 do corpo, `ART_DIRECTION.md:16`).
- **Espelhamento:** toda sequência é desenhada com o personagem virado para a direita (como o lutador da esquerda). Do lado direito, a tela é espelhada, como o rig no combate. Nenhum desenho pode depender de lado (nada de texto, assimetria de traje que o rig não tem, nem mão trocada).

### 5.2 Cor, material e luz

- **Camadas de personagem** usam o mapa de material do jogo (R = tom relativo ao slot com a rampa do traje, G = slot ÷ 7, B = emissão, A = cobertura binária). Os 8 slots são os do jogo (manto, corpo, acabamento, pele, cabelo, metal, couro, olhos). Trajes e rampas recolorem a cinemática sem textura nova; o olho emissivo fica no slot 7.
- **Até 5 tons por slot** (D-C11), derivados da rampa do traje.
  - Contorno colorido de 1 px, sem preto puro.
  - Luz de forma pintada (frente e cima claras).
  - Nenhum meio-tom criado por redimensionamento; nenhuma cor fora da paleta e da rampa.
  - O checklist anti-mixel (`ART_DIRECTION.md:42-48`) vale inteiro na grade cinemática.
- **Máscara de luz** (D-C12):
  - textura L8 pintada à mão, por desenho: onde e quanto a luz da lâmina bate;
  - em tempo real, `cinematic_material.gdshader` soma `cor da lâmina × máscara × energia`, com o mesmo teto de pele e olho do `fighter_material_face_light.gdshader`;
  - o normal map fica como alternativa medida na CN-04.
- **Formato do material:** RGBA8 (como o jogo) ou indexado L8 (slot, tom e emissão num byte, decodificado no shader). Decisão da CN-04, pelo custo de VRAM (§5.8).
- **Fundos e efeitos:** cor direta, com paleta da sequência de até 32 cores por plano, abaixo da luminância da lâmina (como no `make_intro.py`: nada mais claro que o núcleo de uma lâmina).

### 5.3 Lâminas, Fluxo, efeitos e fundos

- **Lâminas por código** (`CinematicBlade`):
  - núcleo e halo na escala da grade cinemática, ignição da base à ponta, rastro em faixas duras, todos na **cor escolhida pelo jogador**;
  - presas às âncoras de emissor e ponta de cada desenho;
  - cobrem lâmina simples, duas lâminas, haste, bastão (duas pontas) e emissor no cabo (Lince).
- **Fluxo:** efeitos de poder na cor do tier de quem lança (`UiPalette.flow_tiers`), nunca na cor da lâmina.
- **Partículas** (brasa, fumaça, faísca) em pool, com as cores do `UiPalette` e da receita de finalização (`EffectsConfig`), em degraus de opacidade.
- **Fundos:** abstratos por sequência (escuro, faixas de luz, poeira), tingidos pela cor ambiente da arena da partida (D-C10). Placas por arena só se o autor pedir depois do MVP.

### 5.4 Tempo e animação limitada

- **Linha do tempo em ticks de 60 Hz.**
  - Cada desenho segura de 2 a 6 ticks (de 10 a 30 desenhos por segundo; base de 5 ticks).
  - Quadro de impacto: de 3 a 6 ticks (a regra de contato do plano 04).
  - Pausas: de 12 a 60 ticks.
  - Desenhos de movimento (*smear*): de 1 a 2 ticks.
- **Animação corporal de verdade** (ajuste do autor no G-C1, 04/12/2026): antecipação, ação, impacto e recuperação desenhados, com o corpo, o tecido e o rosto se movendo. Os tempos acima são **referência flexível**: quando a ação pede mais intermediários ou desenho a cada 1 ou 2 ticks, ela ganha. A meta inicial de 16 a 28 desenhos únicos por sequência é só estimativa de custo, a medir no MVP, nunca teto artístico. Câmera, paralaxe, lâmina, luz e partículas andam a 60 por segundo e completam a animação, nunca a substituem.
- **Durações** (D-C15):

| Item | Limite |
| --- | --- |
| Intro individual | ≤ 3,5 s (alvo de 2,5 a 3,0 s) |
| Intro de confronto | ≤ 6 s |
| Finalização | ≤ 5 s |
| Cada transição | ≤ 0,6 s |

### 5.5 Pivôs, âncoras e pontes

- **Pivôs e âncoras:**
  - cada desenho tem pivô na pelve (como o `BodyFrame`) e âncoras opcionais: emissor e ponta de cada lâmina, olhos, mão livre, ponto de impacto;
  - o pipeline grava as âncoras e uma conversão única as leva para a tela (como o `DrawnBody.anchor_point`).
- **Pontes:**
  - são desenhadas sobre o **manequim do rig em 2×**, exportado pela ferramenta na pose do momento da transição;
  - erro de silhueta ≤ 2 px cinemáticos;
  - cada personagem tem duas na intro: ponte de entrada, na pose inicial com a lâmina apagada, e ponte de saída, em guarda com a lâmina acesa;
  - na finalização, só se o storyboard pedir.

### 5.6 Produção (R-2)

1. **Folha de modelo cinemática** por personagem (Codex, aprovada pelo autor): perfil, três quartos e frente em escala média; expressões; mãos e cabo; paleta e rampas; comparação lado a lado com o sprite do jogo em 2×. É a referência fixa de todos os pedidos.
2. **Storyboard** (Claude) em `docs/art-briefs/cinematics/<seq>.md`: tabelas de planos, desenhos, escalas, tempos em ticks, câmera, deixas, transições, cobertura e classe final. É lido pelo gerador.
3. **Animatic** gerado do storyboard com marcadores (silhuetas do manequim e retângulos), para o autor aprovar ritmo e enquadramento **antes** de gerar arte.
4. **Fontes** (Codex):
   - um desenho por pedido, com a folha de modelo, o manequim da pose e o desenho anterior do plano como referências;
   - fundo magenta puro;
   - tamanho de fonte de pelo menos 2× o tamanho final;
   - prompts e descartes em `prompts.md`; seleção em `selection.json`; revisão em `_revisao.md`.
5. **Conversão** (`run.py cinematic`, Claude):
   - chroma, detecção da grade e redução para a grade cinemática;
   - quantização por região de slot (como o `extract.quantize_by_region`);
   - reconstrução de contorno, pixels soltos e checklist anti-mixel;
   - mapa de material, máscara de luz e atlas;
   - recurso gerado, sha256 e `--check`.
6. **Retoque** no Pixelorama (LibreSprite como alternativa), na cópia, com tempo registrado à parte (`_time.jsonl`).
7. **Portões:** folha de modelo; storyboard com animatic; quadros de cada personagem; jogo. Lotes de imagem e de integração são entregues **um por vez, parando até o autor dizer "aprovado"**, como nas AT-35 a 51.

### 5.7 Arquivos, nomes e importação

| O quê | Onde | No git |
| --- | --- | --- |
| Fontes, prompts, revisões | `art/source/cinematics/<seq>/` | Não (como todo `art/source`) |
| Storyboard e brief da sequência | `docs/art-briefs/cinematics/<seq>.md` | Sim |
| Brief-base, folha de modelo, formato do storyboard | `docs/art-briefs/cinematics/_base.md`, `_storyboard.md` | Sim |
| Atlas, máscaras, fundos | `assets/cinematics/<personagem>/<seq>/` | Sim (com linha no ASSETS) |
| Recursos gerados | `data/cinematics/sequences/<seq>.tres`, `data/cinematics/victim_kits/<id>.tres` | Sim |
| Catálogo | `data/cinematics/catalog.tres` | Sim |

- **Nomes de sequência:** `<personagem>_intro`, `<personagem>_finish_<n>`, `pair_<a>_<b>`, `kit_<personagem>`.
- **Importação:** Lossless, sem mipmaps (o padrão dos 1.844 arquivos atuais); filtro nearest no SubViewport; nenhuma compressão VRAM. Atlas de até 2048 de lado, nunca acima de 4096 (WebGL 2).

### 5.8 Memória, carga e orçamento

- O `CinematicResolver` lista, na configuração, os recursos que a partida pode usar: intros (ou confronto), finalizações dos dois lutadores, kits de vítima dos dois. O `DuelMode.required_resources()` os entrega ao `SceneRouter` (pré-carga com thread no desktop; na Web, depois do fade).
- As intros são liberadas assim que terminam. As finalizações e os kits, ao sair da tela.
- **Conta que justifica a prova L8:**
  - um desenho médio de 600×600 em RGBA8 ocupa 1,4 MiB de VRAM;
  - 24 desenhos, mais as máscaras L8, dão ~43 MiB por sequência;
  - com o material indexado em L8, ~17 MiB.
- **Metas iniciais** (fixadas na CN-04 e medidas no MVP, D-C20):
  - até **24 MiB de VRAM por sequência**;
  - até **4 MiB por sequência no pacote**;
  - até **10 MiB por personagem**.

### 5.9 Web: pacote por personagem (R-3)

- **Pacote:** `cinematics_<id>.pck`, com o hash do conteúdo no nome para não ficar preso em cache. Contém as sequências, os kits e os atlas do personagem. O PCK principal ganha só o catálogo e o código.
- **Pré-busca e montagem:**
  - a pré-busca começa na seleção de personagem (os dois lutadores conhecidos) ou no menu ocioso;
  - o download vai por HTTP para `user://cinematics/` e a montagem usa `ProjectSettings.load_resource_pack`;
  - o estado por personagem aparece no F3.
- **Sem pacote** na configuração da partida: reserva, sem espera.
- **Export e workflow:**
  - `export_presets.cfg` exclui `assets/cinematics/*` do PCK principal;
  - uma ferramenta exporta os pacotes;
  - o workflow do Pages publica os pacotes ao lado do `index.pck`.
- **O que a CN-05 confere antes de qualquer código:**
  - montagem na Web sem threads;
  - IndexedDB;
  - pacotes servidos pelo Pages, sem problema de CORS;
  - comportamento sem rede;
  - tempos.

### 5.10 Áudio e sincronização

- **Deixas:**
  - `CinematicCue` no tick exato, disparada **uma vez**;
  - deixas puladas não tocam, menos as de restauração (música e abafamento), que sempre voltam ao normal;
  - os sons saem pelo `AudioDirector` no barramento certo, com posição estéreo do lado do personagem.
- **Sons novos:** só pelas ferramentas de síntese (`tools/audio/synth_audio.py`), com linha no ASSETS. Nada da franquia, nem imitação reconhecível (AUDIO "Regras").
- **Durante uma finalização cinemática:**
  - os `finisher_cue` do rig escondido ficam mudos;
  - o som do nocaute no `DEATH` continua;
  - abafamento e música baixa duram até o fim da cinemática.
- **Música** (D-C18): durante a intro, a faixa da partida toca no nível nominal e cai para o nível de combate (−8,5 dB) quando o duelo começa. Vinhetas por personagem ficam para a CN-44.
- **Ignição:** o som da ignição é da cinemática; o rig aceso depois dela não toca de novo.

### 5.11 Reaproveitar sem descaracterizar

| Compartilhado (um sistema) | Próprio de cada personagem |
| --- | --- |
| Kit de transições, desenho de lâmina, ignição e rastro, brasa, fumaça e faísca, fundos parametrizados, kits de vítima (cada um usado por todos os matadores), deixas comuns, reprodutor e vista | Storyboard, poses, desenhos, câmera (gramática da família mais identidade), tempo, luz, momento-assinatura, som-assinatura |

Regra de revisão: duas sequências de personagens diferentes nunca compartilham desenho de personagem nem storyboard. Personagens da mesma família compartilham a gramática de câmera (§9.1), não os planos.

## 6. Intros

### 6.1 Fluxo

| Momento | O que acontece |
| --- | --- |
| Abertura | Duelo montado; executor parado; lutadores parados na guarda, com a lâmina apagada nos que têm cinemática; HUD e toque escondidos; letterbox fechando |
| Fade do `SceneRouter` (0,18 s) | Plano de abertura do mundo |
| Lutador da esquerda | T1 revelação (≤ 0,55 s) → sequência (≤ 3,5 s) → T1' ocultação (≤ 0,55 s); termina em guarda, aceso |
| Lutador da direita | Igual, se tiver cinemática |
| Fim do pré-roll | Câmera solta, HUD visível, título reenfileirado, executor liga |
| INTRO da simulação | 1,6 s com "ROUND 1" (todas cinemáticas) ou 3,6 s, em que quem não teve cinemática faz a entrada do rig |
| `FIGHT_STARTED` | Luta |

- **Ignição** (D-C2): a ignição acontece na cinemática, com a luz da lâmina revelando o personagem. O round 1 começa aceso para quem teve a cinemática; a ignição do round só vale para os rounds seguintes e para quem não teve.

### 6.2 Disponibilidade mista (D-C4)

- Quem tem cinemática a toca no pré-roll. Quem não tem faz a entrada do rig durante a INTRO de 3,6 s; no lutador que já teve a cinemática, a entrada do rig fica suprimida (guarda e lâmina acesa).
- `rules.fighter_intros` só vira `false` quando todas as entradas da partida são cinemáticas (individuais ou confronto). A decisão é tomada na configuração, antes do tick 0, a partir do catálogo, das opções, da política e da disponibilidade: é determinística por partida.

### 6.3 Intros de confronto (D-C16)

- Uma sequência dupla (papéis `ACTOR_A`, `ACTOR_B`), com revelação dos dois e ocultação dos dois. Substitui as individuais.
- É desenhada para "A à esquerda". Com os lados trocados, a tela é espelhada e os papéis acompanham o lado.
- Lista inicial proposta: Guardião × Sombra, Sombra × Sombra Desperta, Ancião × Soberano, Predestinado Aurora × Predestinado Eclipse. Cada um entra depois dos lotes dos seus personagens.

### 6.4 Política por modo (D-C5)

| Modo | Intro cinemática | Finalização cinemática | Observação |
| --- | --- | --- | --- |
| Duelar 1 Jogador | Sim | Sim | |
| 2 Jogadores | Sim | Sim | Qualquer jogador pula |
| CPU × CPU | Sim | Sim | Qualquer jogador pula (hoje a intro não pula) |
| Arcade | Sim, em toda luta | Sim | |
| Sobrevivência | Só na 1ª luta | Sim | Evita cansaço |
| História | Sim, a do adversário (o protagonista vai na reserva) | Sim, quando o matador tem cinemática | Protagonista: D-C14 |
| Saga (duelos e caçadas) | Sim | Sim | Herda do modo embrulhado |
| Caçada a chefes | Sim | Sim | Despertar e fases não mudam |
| Exibição | Sim | Sim (finalizações fixas) | O cartão de título entra depois da cinemática |
| Treino, Tutorial, Treinos guiados, Desafios, Desafio de parry | Não | Não | Sem K.O. que decida |
| Galeria de poderes e execuções | Não | Não | Continua só com as finalizações do rig; as cinemáticas têm a Galeria de cinemáticas, tela própria (CN-43) |
| Combate em plataformas, Operações, Naves | Não | Não | Outra tela |
| Replay do golpe final | — | Não toca | Pulado depois de finalização cinemática (D-C9) |

### 6.5 Pular, pausa e toque

- **Pular** (D-C6): um toque de Confirmar ou de ataque, de qualquer jogador, pula a intro inteira (as duas cinemáticas). A saída é curta (≤ 0,25 s), termina com os lutadores em guarda e acesos, e o executor liga.
- **Pausa:** a pausa do `SceneRouter` congela o diretor, o reprodutor e o áudio da cinemática; Continuar retoma do mesmo tick.
- **Toque:** um toque na tela pula; a dica de pular sai do `ControlHints` (atalhos atuais, nunca texto fixo).

## 7. Finalizações

### 7.1 Gatilho e cobertura (D-C7)

A finalização cinemática toca quando **tudo** abaixo vale. Senão, toca a finalização do rig, como hoje:

1. Opção Finalizações em "Cinemáticas" (D-C3) e `show_finishers` ligado.
2. Política do modo permite (§6.4) e a tela não está em replay.
3. `DEATH` com `event.finisher` ≠ `NONE` (K.O. decisivo com finalização do rig).
4. O matador tem uma sequência que **cobre** aquele `Finisher.Kind` e aceita o traje dele.
5. A vítima tem kit compatível com o traje, ou a sequência declara que não precisa de kit.
6. Os recursos estão carregados (no desktop, sempre; na Web, se o pacote estava montado na configuração).

Cada sequência declara os tipos que cobre. Os candidatos de cada personagem vêm do catálogo das finalizações do rig (base do forte e do forte de avanço, conjunto da família, técnicas, poderes). A tabela por personagem sai da CN-08 e das tasks de storyboard.

### 7.2 Classes de estado final

Cada `Finisher.Kind` termina, no rig, numa classe. A cinemática que o cobre precisa terminar na mesma classe, porque o mundo reaparece com o rig assentado. Proposta inicial (a tabela final, com teste, é da CN-08):

| Classe | Exemplos de tipos | Estado do mundo ao reaparecer |
| --- | --- | --- |
| `HEAD` | Duas lâminas, desarme e execução, tesoura, giro, giro duplo, execuções de família com corte no pescoço | Corpo de joelhos ou caído para a frente, cabeça no chão, cabo da vítima no chão e apagado |
| `STAB` | Estocada | De joelhos ou caído para a frente, anel de brasa no peito |
| `SHOT` | Execução cruzada (para trás), sentença precisa | Furo em brasa; queda para o lado indicado |
| `SPLIT_VERTICAL` | Execução por cima, investida descendente, corte ascendente | Metades caídas para os lados |
| `SPLIT_WAIST` / `SPLIT_DIAGONAL` | Avanço com corte, Corte Projetado, Puxão / Arremesso da lâmina | Metades caídas |
| `THROWN` | Repulsão, Repulsão Suprema, Singularidade | Corpo arremessado, deitado longe |
| `CHARRED` | Raio | Corpo carbonizado, caído |
| `CHOKED` | Estrangular | Caído |

Um teste exige que todo tipo coberto por uma sequência tenha, no rig, a mesma classe da sequência. A classe sai dos dados (`FinisherReaction`, catálogo e estilo da execução), nunca de uma lista escrita à mão sem conferência.

### 7.3 Fluxo

1. **Entrada (T3):**
   - no `DEATH`, o jogo mostra de 2 a 4 ticks do impacto (com o punch-in e a câmera lenta que já existem);
   - o clarão do `ScreenEffects` (alpha ≤ 0,35) sobe;
   - no pico, o 1º plano da cinemática entra (um quadro de impacto desenhado);
   - HUD e toque somem.
2. **Durante:**
   - a cinemática toca em tempo real;
   - por baixo, a simulação segue o K.O. e a finalização do rig anda escondida até assentar;
   - os cues do rig ficam mudos; música abafada e baixa.
3. **Saída (T5):**
   - a imagem escurece em degraus até o preto entre as barras;
   - o diretor espera `death_settled()`, se ainda faltar;
   - o mundo volta em silhueta, já assentado, e é preenchido em degraus.
4. **Portão:** `_on_match_ended` só segue quando o diretor termina. Se o `MATCH_ENDED` chegar antes (sequência mais longa que o K.O.), ele espera.
5. **Pular:** saída curta por T5 (≤ 0,25 s até o preto), espera do assentamento, retorno.

### 7.4 Vítima: kits (D-C8)

- **Kit por personagem:** de 4 a 6 desenhos em escala média, mais a peça da cabeça:
  - `struck` (recebe o impacto);
  - `disarmed` (antebraços cortados, de joelhos);
  - `kneel` (de joelhos, sem corte);
  - `fall_forward`;
  - `fall_back`;
  - `thrown`.
- **Peça da cabeça:** com capuz, máscara ou cabelo, **sem rosto visível** (DESIGN "Finalização estilizada").
- **Efeitos do corte** sobre os desenhos do kit, pelo shader:
  - cortes pelos planos de corte (`clip_*`), com a borda em brasa desenhada por código;
  - carbonização por `charred`;
  - raio-X por `xray`.

  Sem sangue, corte cauterizado, como nas finalizações do rig.
- **Traje:** os kits são desenhados na silhueta do traje padrão e recoloridos pela paleta. Traje que muda a silhueta usa a reserva (D-C13).
- **No MVP,** só Guardião e Ceifador têm kit. Por isso, no MVP, a finalização cinemática só toca quando a vítima é um dos dois. A 06-F5 faz os kits do elenco antes dos lotes, para as finalizações valerem contra todos.

### 7.5 Replay, resultado e modos

- **Replay** (D-C9): depois de uma finalização cinemática, o replay do golpe final é pulado, porque a cinemática já é o destaque do golpe final e o replay mostraria a finalização do rig, diferente da que o jogador viu. Alternativa: replay até o contato, cortando para o resultado.
- **Durante o replay**, o diretor ignora os eventos (nada toca).
- **Exibição:** `after_match` depois da cinemática. **Sobrevivência:** a próxima luta depois do resultado. **História, Saga e Caçada:** o fluxo atual.
- **Galeria de poderes e execuções:** continua só com as finalizações do rig (o modo é sem fim e reinicia o round sozinho). As cinemáticas ganham a **Galeria de cinemáticas**, uma tela própria em Extras, sem duelo (CN-43).

## 8. Transições

### 8.1 Princípios

- **Continuidade de pose, posição e escala.** A ponte fica no lugar do rig, na mesma pose e em escala 2,00; a troca de detalhe acontece em degraus de pixel.
- **Luz de lâmina como fio condutor:** o mundo escurece e só as lâminas e os olhos do Eclipse ficam com cor. É a mesma assinatura do parry perfeito (DESIGN "Momentos-assinatura").
- **Nada de transparência parcial:** dither binário em padrão Bayer 4×4 na grade cinemática, em poucos degraus (`fade_steps`).
- O letterbox fica fechado durante toda a cinemática.

### 8.2 Kit

**T1 Revelação** (entrada da intro), 33 ticks:

| Ticks | O quê |
| --- | --- |
| 0–17 | `CameraRig.focus`: a câmera vai à pelve do lutador, no zoom neutro, e o mundo escurece em 3 degraus até o escurecimento configurado. Lâminas e olhos ficam na camada de brilho. O outro lutador fica no escuro |
| 18–29 | A ponte de entrada aparece sobre o rig, alinhada pela pelve, por dither Bayer em 4 degraus de 3 ticks. No último degrau, o rig se esconde |
| 30–32 | O fundo da cinemática entra em degraus, ou o plano corta (T4) |

**T1' Ocultação** (saída da intro), 33 ticks: a ponte de saída (guarda, lâmina acesa) sai em 4 degraus de dither sobre o rig, já em guarda e aceso por baixo; o mundo clareia em 3 degraus; a câmera volta ao enquadramento normal em 0,3 s.

**Demais transições:**

| Transição | Uso | Como |
| --- | --- | --- |
| T2 Silhueta | Alternativa às pontes; saída das finalizações | `silhouette` = 1 no rig e no desenho (cor de sombra do `UiPalette`, com aro de 1 px na cor da lâmina se aprovado na CN-10); corte entre silhuetas; preenchimento em 3 degraus de 3 ticks |
| T3 Clarão no impacto | Entrada das finalizações | De 2 a 4 ticks do impacto no jogo; clarão ≤ 0,35; corte no pico para um quadro de impacto desenhado |
| T4 Corte por lâmina | Entre planos de uma sequência | Máscara no arco de uma lâmina (por código), de 4 a 6 ticks, revelando o plano seguinte |
| T5 Degraus para o preto | Saída das finalizações; efeitos reduzidos | Escurece por dither em 3 degraus de 4 ticks até o preto; o mundo volta em silhueta e é preenchido |

### 8.3 Efeitos reduzidos

A animação dos personagens é preservada inteira, desenho por desenho; muda só o que agride a vista (ajuste do autor no G-C1):

- T1 e T1' sem movimento de câmera: o enquadramento já começa em foco.
- T3 vira T5 curto, sem clarão.
- Os degraus de dither são mantidos (não piscam).
- Sem tremor nem estrobo; luz de lâmina e brilhos intensos limitados; partículas reduzidas.

### 8.4 Medidas

Na ferramenta de inspeção (CN-14), em toda sequência:

| Medida | Meta |
| --- | --- |
| Silhueta da ponte × rig | ≤ 2 px cinemáticos de diferença na borda; IoU ≥ 0,92 |
| Escala da ponte | Exatamente 2,00 |
| Posição da pelve na ponte | ≤ 1 px de tela |
| Quadros com as duas representações completas do mesmo lutador | 0 |
| Duração de cada transição | ≤ 0,6 s |
| Do toque de pular ao início da saída | ≤ 1 tick |

## 9. Identidade por personagem

### 9.1 Gramática por família

Referência artística, não regra de arquitetura (ajuste do autor no G-C1): nenhum sistema depende da família, e cada personagem tem liberdade de composição pela classe de arma, pela personalidade e pelo estilo próprio.

| Família (personagens) | Câmera e ritmo | Luz | Gesto de partida (das introduções em CHARACTERS.md) |
| --- | --- | --- | --- |
| Guardião (Guardião; Ancião e Predestinado com ritmo próprio) | Simétrica, frontal, aproximação lenta, cortes calmos, sem tremor | De baixo para cima na ignição, revelando o rosto | Cabo vertical diante do rosto |
| Agressor (Sombra, Sombra Desperta) | Contra-plongée, aproximação rápida, cortes secos | Recorte pelas costas, olhos do Eclipse | Acende tarde, junto ao quadril |
| Colosso (Bastião, Forja) | Pausas pesadas, pouso com tremor curto | Dura, de cima | Corte de teste pesado; arma sobre o ombro |
| Vespa | Cortes rápidos, tela dividida para as duas lâminas | Duas fontes de luz, uma de cada lado do corpo, na mesma cor | Duas lâminas girando em sentidos opostos |
| Esgrimista (Espelho, Haste, Soberano) | Perfil, linhas retas, enquadramento preciso | Lateral, fria | Lâmina vertical diante da máscara; ponta ao rival |
| Golpeador (Brasa, Eco) | Falso início: o plano engana e corta para o outro ângulo | Baixa, quente | Lâmina invertida junto ao quadril |
| Dançarina (Garça) | Câmera circulando (paralaxe), movimento contínuo | Suave, contornos | Arco ascendente e volta do corpo |
| Ceifador | Giros, desenhos de movimento, cortes no ritmo do giro | Vermelha das duas pontas, em degraus (estrobo ≤ 3 Hz) | Capuz baixado em degraus, capa solta, duas pontas |
| Versáteis (Corsária, Lince) | Montagem cruzada de lâmina e disparo | Clarão curto do disparo | Blaster junto ao rosto; emissor como mira |

Secretos e chefe, com ritmo próprio:

- Soberano: lento e ereto.
- Ancião: econômico.
- Predestinado: sem esforço.
- Sombra Desperta: curvada e pesada.

A tabela entra no ART_DIRECTION pela CN-01, como "Cinemáticas: linguagem por família".

### 9.2 Briefs conceituais do MVP

São conceitos para o autor validar a direção. Os storyboards de verdade, com tempos em ticks e animatic, são da CN-16.

**Guardião, intro "Fundamentos" (~3,0 s)**

| # | Plano | Escala | Desenhos | Tempo |
| --- | --- | --- | --- | --- |
| 1 | Ponte de entrada: em pé, cabo apagado na mão, na pose do rig | Ponte | 1 | T1 |
| 2 | Frontal, simétrico: ergue o cabo vertical diante do rosto, olhos fechados; túnica e cabelo assentam | Médio | 3 | 0,8 s |
| 3 | Rosto atrás do cabo; ignição da base à ponta, a luz sobe pelo rosto; os olhos abrem | Close | 3 + lâmina | 0,8 s |
| 4 | Desce à guarda compacta de duas mãos, meio passo econômico | Busto → médio | 3 | 0,7 s |
| 5 | Ponte de saída: guarda, lâmina acesa | Ponte | 1 | T1' |

**Guardião, finalização "Corte limpo" (~4,0 s)**, classe `HEAD`:

| # | Plano | Escala | Desenhos | Tempo |
| --- | --- | --- | --- | --- |
| 1 | Clarão → a lâmina do Guardião prende e desvia a da vítima; faíscas | Close | 2 | 0,4 s |
| 2 | Vítima desarmada, de joelhos (kit); o cabo dela cai e apaga | Médio | Kit + 1 | 0,8 s |
| 3 | Olhos do Guardião; um expirar; a lâmina recolhe atrás do ombro | Close | 2 | 0,7 s |
| 4 | Contraluz: um corte horizontal, rastro na cor da lâmina, contato segurado 4 ticks | Médio | 2 + rastro | 0,6 s |
| 5 | Baixa a lâmina e a apaga, cabeça baixa; ao fundo, a vítima cai para a frente, cabeça fora do quadro | Médio | 2 + kit | 1,0 s |
| 6 | T5 → mundo assentado | — | — | 0,5 s |

**Ceifador, intro "Roda vermelha" (~3,4 s)**

| # | Plano | Escala | Desenhos | Tempo |
| --- | --- | --- | --- | --- |
| 1 | Ponte de entrada: imóvel, de capa e capuz (os temporários da entrada do rig) | Ponte | 1 | T1 |
| 2 | Plano baixo: a figura de capa e capuz, sal correndo, vento na capa | Médio | 2 | 0,6 s |
| 3 | A mão baixa o capuz em degraus; o olhar ao rival | Close | 3 | 0,7 s |
| 4 | Solta a capa (camada de tecido voando) e gira o bastão (desenhos de movimento) | Médio | 4 | 0,7 s |
| 5 | Acende uma ponta, depois a outra; cada ignição banha o corpo de vermelho em degraus | Busto | 2 + lâminas | 0,8 s |
| 6 | Ponte de saída: guarda baixa e larga, duas pontas acesas | Ponte | 1 | T1' |

**Ceifador, finalização "Roda dupla" (~4,2 s)**, classe `HEAD`:

| # | Plano | Escala | Desenhos | Tempo |
| --- | --- | --- | --- | --- |
| 1 | Clarão → o bastão começa a girar à frente do corpo | Close | 2 | 0,4 s |
| 2 | O primeiro giro leva os dois antebraços (kit: desarmada) | Médio | 3 + kit | 0,8 s |
| 3 | O rosto do Ceifador entre as duas pontas | Close | 2 | 0,5 s |
| 4 | Segundo giro, mais largo, pelo pescoço; dois rastros; contato segurado | Médio | 3 + rastros | 0,7 s |
| 5 | Gira até parar, baixo; apaga uma ponta e depois a outra; ao fundo, a vítima cai | Médio | 3 + kit | 1,2 s |
| 6 | T5 → mundo assentado | — | — | 0,5 s |

### 9.3 O que garante a individualidade

- A tabela de gramática por família e as notas de identidade por personagem entram no brief de cada lote.
- Revisão de cada lote com uma folha comparativa: os planos de dois personagens da mesma família lado a lado não podem ter a mesma composição nem o mesmo gesto central.
- O momento-assinatura de cada sequência (ignição, olhar, gesto da arma) vem da introdução e do estilo descritos em `content/CHARACTERS.md`, nunca de uma pose genérica reaproveitada.

## 10. Regras de qualidade (medidas)

| Regra | Medida | Meta |
| --- | --- | --- |
| Ponte | Silhueta, escala, posição (§8.4) | ≤ 2 px cinemáticos; 2,00; ≤ 1 px de tela |
| Representação única | Quadros com as duas representações completas | 0 |
| Estado final | Classe do rig × classe da cinemática | Igual em 100% dos tipos cobertos |
| Mundo assentado | Finalização do rig terminada quando o mundo reaparece | 100% |
| Durações | §5.4 | Dentro dos limites |
| Pular | Toque → início da saída; duração da saída | ≤ 1 tick; ≤ 0,25 s |
| Deixas | Erro entre som e quadro | ± 1 tick |
| Anti-mixel | Erros do checklist por desenho | 0 |
| Cor | Pixels fora da paleta e da rampa nas camadas de personagem | 0 |
| Identidade | Máscara, capuz e peças de cobertura do traje presentes | 100% dos desenhos |
| Desempenho | Quadro mais longo no desktop; FPS na Web | ≤ 16,7 ms; ≥ FPS do duelo na mesma máquina e resolução |
| Memória | VRAM por sequência; pico na partida | ≤ D-C20 |
| Tamanho | Pacote por personagem; PCK principal | ≤ D-C20; ≤ 70 MiB |
| Alocação | Alocações por quadro no reprodutor, na vista e no diretor | 0 |
| Regressão | Matriz, ouros, suíte, capturas P18 × EV com as cinemáticas desligadas | Idênticos e verdes |

## 11. Fases

A ordem segue as dependências reais da auditoria, não a ordem do pedido. A numeração de fase identifica, não ordena: a ordem está na lista da fila.

| Fase | Conteúdo | Por que nessa posição |
| --- | --- | --- |
| **06-F0** Decisões, documentos e provas (fora do jogo) | Direção nos documentos, brief-base e formato, fontes de prova, prova do pipeline 1280, prova do pacote Web | AGENTS.md exige documento antes do código. As duas maiores incertezas técnicas (conversão para 1280 e pacote na Web) decidem formato e carga antes de qualquer código |
| **06-F1** Infraestrutura | Dados e reprodutor, vista e palco, catálogo e resolvedor, carga e pacotes | Tudo depois depende disso; usa uma sequência de teste gerada por código, sem arte |
| **06-F2** Transições e duelo | Kit de transição, diretor de intro, diretor de finalização, opções, inspeção | Integração no duelo com a sequência de teste, fluxos e testes prontos antes da arte |
| **06-F3** Pipeline | `run.py cinematic`, gerador do storyboard, animatic, manequins 2× | Corre em paralelo com a F1 e a F2 depois da prova; precisa existir antes dos storyboards |
| **06-F4** MVP vertical | Storyboards e animatics, folhas de modelo, quadros do Guardião e do Ceifador, integração, medição e portão | Valida qualidade, arquitetura e fluxo completo com dois personagens de armas opostas |
| **06-F5** Kits do elenco | Brief, imagens e integração dos kits | Faz as finalizações valerem contra qualquer vítima antes da expansão |
| **06-F6** Expansão por lotes | Cinco lotes de três personagens | Ordem da integração do elenco (AT-34 a 45) |
| **06-F7** Intros de confronto | Regras, storyboards, imagens, integração | Precisa das folhas de modelo dos dois personagens |
| **06-F8** Fechamento | Galeria, áudio, desempenho e acessibilidade, documentos, release | Depende do conteúdo |

## 12. Tasks

Arquivos em `build/1.3/cinematic_tasks/NN_<slug>_<agente>.md`. Regras comuns, contratos, arquivos compartilhados, conflitos e portões ficam no `00_README.md` da fila.

| # | Task | Agente | Fase | Depende de | Portão |
| --- | --- | --- | --- | --- | --- |
| CN-01 | Direção cinemática nos documentos de design | Claude | F0 | Plano aprovado | G-C1 |
| CN-02 | Brief-base, folha de modelo e formato do storyboard | Claude | F0 | — (junto com a CN-01) | G-C1 |
| CN-03 | Fontes de prova do Guardião | Codex | F0 | CN-02 | — (aceite pela CN-04) |
| CN-04 | Prova do pipeline na grade 1280×720 | Claude | F0 | CN-03 | G-C2 |
| CN-05 | Prova do pacote Web sob demanda | Claude | F0 | — | G-C2 |
| CN-06 | Dados e reprodutor de sequência | Claude | F1 | G-C1, G-C2, AT-55 | — |
| CN-07 | Palco, vista e lâmina na grade cinemática | Claude | F1 | CN-06 | — |
| CN-08 | Catálogo, cobertura, política por modo e resolução | Claude | F1 | CN-06 | — |
| CN-09 | Carga, memória e pacotes Web | Claude | F1 | CN-05, CN-08 | — |
| CN-10 | Kit de transição e APIs de apresentação | Claude | F2 | CN-07 | G-C2b (folha das transições) |
| CN-11 | Diretor: intros no duelo | Claude | F2 | CN-08, CN-09, CN-10 | — |
| CN-12 | Diretor: finalizações e fim da partida | Claude | F2 | CN-11 | — |
| CN-13 | Opções, textos, toque e acessibilidade | Claude | F2 | CN-11 | — |
| CN-14 | Inspeção, medidas e folhas das cinemáticas | Claude | F2 | CN-10 | — |
| CN-15 | Pipeline `run.py cinematic`, gerador e animatic | Claude | F3 | CN-04, CN-06 | — |
| CN-16 | Storyboards, animatics e cobertura do MVP | Claude | F4 | CN-02, CN-08, CN-15 | G-C3 |
| CN-17 | Folhas de modelo cinemáticas do MVP | Codex | F4 | CN-02, G-C2 | G-C4 |
| CN-18 | Quadros do Guardião: intro, finalização e kit | Codex | F4 | CN-16, CN-17 | G-C5a |
| CN-19 | Quadros do Ceifador: intro, finalização e kit | Codex | F4 | CN-16, CN-17 | G-C5b |
| CN-20 | Integração do MVP | Claude | F4 | CN-12, CN-13, CN-14, CN-18, CN-19 | G-C6 |
| CN-21 | Medição do MVP e portão de expansão | Claude | F4 | CN-20 | G-C7 |
| CN-22 | Brief dos kits de vítima do elenco | Claude | F5 | G-C7 | — |
| CN-23 | Kits de vítima do elenco | Codex | F5 | CN-22 | G-C8 |
| CN-24 | Integração dos kits de vítima | Claude | F5 | CN-23 | — |
| CN-25 | Lote 1 (Sombra, Bastião, Vespa): storyboards | Claude | F6 | G-C7 | G-C9-L1a |
| CN-26 | Lote 1: folhas de modelo e quadros | Codex | F6 | CN-25 | G-C9-L1b |
| CN-27 | Lote 1: integração | Claude | F6 | CN-26 | G-C9-L1c |
| CN-28 | Lote 2 (Espelho, Haste, Brasa): storyboards | Claude | F6 | CN-27 | G-C9-L2a |
| CN-29 | Lote 2: folhas de modelo e quadros | Codex | F6 | CN-28 | G-C9-L2b |
| CN-30 | Lote 2: integração | Claude | F6 | CN-29 | G-C9-L2c |
| CN-31 | Lote 3 (Forja, Garça, Eco): storyboards | Claude | F6 | CN-30 | G-C9-L3a |
| CN-32 | Lote 3: folhas de modelo e quadros | Codex | F6 | CN-31 | G-C9-L3b |
| CN-33 | Lote 3: integração | Claude | F6 | CN-32 | G-C9-L3c |
| CN-34 | Lote 4 (Corsária, Lince, Sombra Desperta): storyboards | Claude | F6 | CN-33 | G-C9-L4a |
| CN-35 | Lote 4: folhas de modelo e quadros | Codex | F6 | CN-34 | G-C9-L4b |
| CN-36 | Lote 4: integração | Claude | F6 | CN-35 | G-C9-L4c |
| CN-37 | Lote 5 (Soberano, Ancião, Predestinado Aurora e Eclipse): storyboards | Claude | F6 | CN-36 | G-C9-L5a |
| CN-38 | Lote 5: folhas de modelo e quadros | Codex | F6 | CN-37 | G-C9-L5b |
| CN-39 | Lote 5: integração | Claude | F6 | CN-38 | G-C9-L5c |
| CN-40 | Intros de confronto: regras e storyboards | Claude | F7 | CN-27, CN-36, CN-39 (por par) | G-C10a |
| CN-41 | Intros de confronto: quadros | Codex | F7 | CN-40 | G-C10b |
| CN-42 | Intros de confronto: integração | Claude | F7 | CN-41 | G-C10c |
| CN-43 | Galeria de cinemáticas | Claude | F8 | CN-20 | — |
| CN-44 | Áudio das cinemáticas: vinhetas e mixagem | Claude | F8 | CN-20 | G-C11a (escuta) |
| CN-45 | Desempenho, memória e acessibilidade em todos os modos | Claude | F8 | CN-39, CN-42 | — |
| CN-46 | Fechamento da 1.3: documentos, PLAYTEST e auditoria | Claude | F8 | CN-43, CN-44, CN-45 | G-C11 |
| CN-47 | Release 1.3 | Claude + autor | F8 | CN-46, todas com `DONE_` | Autor |

## 13. MVP (portão G-C6)

**Escopo:**
- Guardião e Ceifador: intro, finalização e kit de vítima de cada um.
- Todas as reservas.
- Opções novas, pacote Web dos dois personagens e inspeção.

**Critérios de aceitação:**

1. **Intro:**
   - Guardião × Ceifador (e espelhos) com as duas cinemáticas, INTRO curta e luta;
   - contra qualquer outro personagem, disponibilidade mista (o outro faz a entrada do rig);
   - pular por qualquer jogador em todos os modos da política;
   - título "ROUND 1" na INTRO real;
   - nenhuma ignição repetida (imagem e som).
2. **Finalização:**
   - a cinemática toca nos tipos cobertos, contra vítima com kit;
   - cues do rig mudos; mundo assentado na volta;
   - portão do fim da partida em Duelar, Arcade, Sobrevivência, História, Caçada e Exibição;
   - replay conforme a D-C9.
3. **Reservas:** demais personagens, traje sem capuz, protagonista, Web sem pacote, opções "Simples" e "Desligada": comportamento atual, conferido por teste.
4. **Qualidade:** medidas do §10 dentro das metas; folhas aprovadas; anti-mixel 0; nenhuma duplicação.
5. **Regressão:** suíte verde; matriz `--duels 12` e ouros idênticos; capturas P18 × EV pixel a pixel iguais com as cinemáticas desligadas.
6. **Desempenho:** desktop a 60 FPS na cinemática e nas transições; na Web, FPS da cinemática ≥ FPS do duelo na mesma máquina; nenhum quadro acima de 50 ms nas transições.
7. **Tamanho:** pacotes do Guardião e do Ceifador medidos; PCK principal ≤ 70 MiB.
8. **Áudio:** deixas a ± 1 tick; música conforme a D-C18.
9. **Documentos:** ARCHITECTURE, ART_DIRECTION, VFX, UI_UX, AUDIO, GAME_DESIGN, ASSETS, PLAYTEST e ROADMAP.

**Portão de expansão (CN-21, G-C7):**
- **Custo real por sequência:**
  - imagens geradas, aprovadas e descartadas;
  - tempo de retoque;
  - disco, VRAM e FPS.
- **O que o portão decide:**
  - orçamentos (D-C20);
  - modelo de lote (3 personagens ou outro tamanho);
  - corte de escopo, se o custo pedir (por exemplo, finalização só da execução marcante).

## 14. Ordem, paralelismo e conflitos

- **Antes da release 1.2:** só a 06-F0 (documentos e provas fora do jogo). O código da 1.3 começa depois da AT-55, numa branch `1.3` criada a partir da `1.2` (D-C17).
- **Trilhas depois do G-C2:**
  - Código: CN-06 → CN-07 → CN-08 → CN-09 → CN-10 → CN-11 → CN-12 → (CN-13 e CN-14).
  - Ferramenta: CN-15.
  - Documento: CN-16, cujo animatic depende da CN-15.
  - Codex, imagem: CN-17, depois CN-18 e CN-19.
- **Proibido em paralelo:**
  - CN-10 com qualquer task que edite `fighter_view.gd`, `fighter_rig.gd` ou o material (plano 04 P4-F5, integrações de pipeline como AT-57/98/99, C-08 da fila AT);
  - CN-11 e CN-12 entre si (`duel_screen.gd`);
  - tasks de integração de lote entre si (`data/cinematics/catalog.tres`, `assets/cinematics/`, pacotes).
- **Arquivos compartilhados com outras filas:**
  - `localization/strings.csv`: só o próprio prefixo, `CINEMATIC_*` e as linhas de opção;
  - `core/settings.gd`, `export_presets.cfg`, `.github/workflows/web.yml`, `ASSETS.md`;
  - ROADMAP, ARCHITECTURE, PLAYTEST: cada task na própria linha.
- **Arquivos locais do autor sem commit:** intocados (N-7 da fila AT).

## 15. Riscos e limitações

| # | Risco | Efeito | Mitigação | Onde |
| --- | --- | --- | --- | --- |
| 1 | Desenhos gerados pelo Codex não se mantêm consistentes ao longo de uma animação | Personagem muda entre quadros | Folha de modelo aprovada; folhas de referência por plano; referência do desenho anterior em cada pedido; silhueta contra o manequim; portão por lote; câmera e efeitos por código | CN-02, CN-16 a CN-19, lotes |
| 2 | A conversão para 1280×720 fica com cara de filtro de pixel | Fere `ART_DIRECTION.md:32` | A prova CN-04 decide antes de qualquer código. Se falhar, a R-1 volta ao autor com números (alternativas: 960×540, ou grade do jogo com closes) | CN-04 |
| 3 | Pacote na Web sem threads (montagem, IndexedDB, CORS, cache) | Cinemáticas não aparecem na Web | A prova CN-05; reserva sempre; hash no nome | CN-05, CN-09 |
| 4 | Tamanho e VRAM (4× os pixels por desenho) | Carga lenta, memória alta no celular | Atlas, L8, liberação, orçamentos medidos, pacote por personagem | CN-04, CN-09, CN-21, CN-45 |
| 5 | Volume de produção (15+ personagens, kits, confrontos) | Cronograma | MVP mede o custo; lotes; corte de escopo previsto no G-C7 | CN-21 |
| 6 | Estado final incoerente depois da finalização | Mundo mostra algo diferente da cinemática | Classes de estado com teste; mundo só reaparece assentado; replay pulado | CN-08, CN-12 |
| 7 | Cansaço em Arcade e Sobrevivência | Ritmo de partida pior | Durações máximas, pular, política por modo, opção "Simples" | CN-08, CN-13 |
| 8 | Arquivos grandes e compartilhados (`fighter_view.gd` com 843 linhas, `duel_screen.gd`) | Conflito e crescimento | APIs pequenas; diretor e vista fora deles; sequência com o plano 04 | CN-10, CN-11, CN-12 |
| 9 | Combinações de vítima | Arte inviável | Kits por personagem; reserva | CN-22 a CN-24 |
| 10 | Trajes que mudam a silhueta e o protagonista | Desenho errado | Reserva (D-C13, D-C14); variantes só por decisão posterior | CN-08 |
| 11 | Propriedade intelectual | Asset inválido | Nada de Z Legends nem da franquia em prompts, código, assets ou textos; conferência de símbolos; imagem com símbolo é descartada, nunca retocada | Todas as de imagem |
| 12 | Fotossensibilidade | Acessibilidade | Clarão ≤ 0,35; estrobo ≤ 3 Hz; efeitos reduzidos | CN-01, CN-10, CN-45 |
| 13 | Revisão de decisões de arte e VFX | Documentos contraditórios | Exceções justificadas na CN-01, antes de qualquer código | CN-01 |
| 14 | Áudio sobreposto (cues do rig, nocaute, cinemática) | Mistura confusa | Cues do rig mudos; regras de mixagem | CN-12, CN-44 |
| 15 | Desempenho nas transições (mundo e cinemática renderizando juntos) | Queda de FPS na Web (o duelo já fica abaixo de 60 em 1080p) | Mundo sem atualização de render nos planos de tela cheia; medida por transição | CN-10, CN-45 |

**Limitações aceitas nesta versão:** sem cinemática para o protagonista, para trajes que mudam a silhueta, para o Combate em plataformas, as Operações e as Naves; sem voz.

## 16. Decisões do autor

**Respondidas:**

| # | Pergunta | Resposta (04/12/2026) |
| --- | --- | --- |
| R-1 | Grade das cinemáticas | 1280×720, 2× mais fina que a do duelo |
| R-2 | Produção dos quadros | Codex gera as chaves, pipeline converte, autor aprova por lote |
| R-3 | Web | Pacote separado baixado sob demanda; reserva no rig enquanto não chega |
| R-4 | MVP | Guardião e Ceifador |

**Decisões D-C (respostas de 04/12/2026; o detalhe de cada resposta está no `DECISOES.md`).** O autor responde no arquivo único `build/1.3/cinematic_tasks/DECISOES.md`, que também guarda as decisões de processo (P-n). A resposta e a data são copiadas para esta tabela, e as tasks citam a decisão de que dependem.

| # | Pergunta | Recomendação | Pedida por | Situação |
| --- | --- | --- | --- | --- |
| D-C1 | Nome e glossário | "Cinemática"; código `Cinematic*`; nos documentos novos, a finalização da fase 8 é "finalização do rig" (sem renomear código) | CN-01 | respondida em 04/12/2026: ok |
| D-C2 | Ignição | Na cinemática; round 1 começa aceso para quem a teve | CN-01, CN-11 | respondida em 04/12/2026: ok; sem cinemática, a ignição acontece na entrada do rig; ninguém começa o combate com a lâmina apagada |
| D-C3 | Opções | "Introdução dos lutadores: Cinemática / Simples / Desligada" e "Finalizações: Cinemáticas / Simples / Desligadas"; padrão Cinemática; saves antigos com "ligada" viram Cinemática | CN-13 | respondida em 04/12/2026: ok; a migração preserva a preferência anterior |
| D-C4 | Disponibilidade mista na intro | §6.2 | CN-11 | respondida em 04/12/2026: ok; as duas apresentações numa linha temporal sincronizada (leitura aprovada em 04/12/2026: D-C4a no DECISOES.md) |
| D-C5 | Política por modo | §6.4 | CN-08 | respondida em 04/12/2026: ok |
| D-C6 | Pular | Toque único de Confirmar ou ataque, de qualquer jogador, em todo modo | CN-11 | respondida em 04/12/2026: ok; o comando que pula é consumido e não vaza para o gameplay |
| D-C7 | Gatilho da finalização | Cobertura por tipo com classe de estado final (§7.1, §7.2) | CN-08, CN-12 | respondida em 04/12/2026: ok; nenhum gatilho independente do resultado real |
| D-C8 | Vítima | Kit por personagem (§7.4) | CN-02, CN-16 | respondida em 04/12/2026: ok; variação extra só se uma finalização realmente pedir |
| D-C9 | Replay depois da cinemática | Pular (alternativa: até o contato) | CN-12 | respondida em 04/12/2026: ok |
| D-C10 | Fundos | Abstratos, tingidos pela arena; placas por arena só se pedidas depois do MVP | CN-02 | respondida em 04/12/2026: ok; placas por arena só com necessidade aprovada depois |
| D-C11 | Tons por slot | Até 5 | CN-02, CN-04 | limite de 5 aprovado em 04/12/2026; confirmação definitiva na CN-04 |
| D-C12 | Luz | Máscara pintada, condicionada à CN-04 | CN-04 | preferência do autor (04/12/2026): máscara pintada; decisão definitiva na CN-04 |
| D-C13 | Trajes que mudam a silhueta | Reserva no rig | CN-08 | respondida em 04/12/2026: ok |
| D-C14 | Protagonista e Coldre | Reserva no rig | CN-08 | respondida em 04/12/2026: ok |
| D-C15 | Durações máximas | §5.4 | CN-01 | respondida em 04/12/2026: ok; são limites, não durações obrigatórias |
| D-C16 | Confrontos | §6.3 | CN-40 | respondida em 04/12/2026: ok; não expandir sem nova decisão |
| D-C17 | Branch e ordem | Código depois da AT-55, na branch `1.3`; 06-F0 antes | Fila | respondida em 04/12/2026: ok |
| D-C18 | Música | Nominal na intro, nível de combate na luta; vinhetas na CN-44 | CN-01, CN-44 | respondida em 04/12/2026: ok |
| D-C19 | Galeria | Cada cinemática liberada depois de vista uma vez | CN-43 | respondida em 04/12/2026: ok; só a sequência vista inteira libera |
| D-C20 | Orçamentos | Fixados na CN-04, medidos no MVP (CN-21) | CN-04, CN-21 | sem número antes das provas (04/12/2026); medidos na CN-04 e validados na CN-21 |

## 17. Relação com outros planos e filas

- **Plano 04 (finalizações):**
  - **P4-F2** (corpo desenhado no K.O.) melhora o mundo que reaparece depois da finalização cinemática, mas não é dependência.
  - **P4-F3** (relógio do K.O. derivado da coreografia): se entrar, muda a duração do K.O.; o portão do diretor continua funcionando, porque espera o próprio fim.
  - **P4-F5** (`KoStaging`) seria o lugar natural do `death_settled()`; se entrar antes da CN-12, a CN-12 usa o `KoStaging`.
- **Plano 05 (reações):** sem cruzamento de arquivo. Os kits de vítima são desenhos da cinemática, não clipes de reação.
- **Cenas da Saga (AT-76, AT-93):** convenções compartilhadas (pular, letterbox, efeitos reduzidos, formato com margem). `CutsceneData` não muda.
- **Fila AT:** AT-55 (release 1.2) vem antes do código da 1.3. AT-57, 98 e 99 (pipeline, `fighter_rig.gd`) não rodam junto com a CN-10. A AT-51 (arenas) fornece a cor ambiente usada nos fundos.
- **Fila de emergência:** nada em andamento que cruze; a regra "Tasks acrescentadas" não se aplica, porque a 1.3 tem fila própria.
