# Task 19 — Operação contínua

Concluída na branch `roguelite/1.2`, worktree `C:/dev/dof-roguelite`, a partir de `1.2` em `c9ae465`. Autorização do autor registrada no pedido desta execução. Somente a task 19; sem merge, publicação ou tag. Design registrado primeiro em `7f7b981`.

## Implementação

Camada sobre Operações: mapa de sete etapas × três colunas, conexões entre colunas vizinhas, semente numérica informável, salas de combate/elite/descanso/evento/chefe, escolha de uma entre três melhorias distintas e dois modificadores por run. Vida, equipamento, níveis, rota e oferta persistem entre salas. Calor, Vigor e recargas reiniciam por sala. Derrota ou abandono dentro da sala termina a run, sem reinício local.

`EndlessOpsRun` valida as transições e gera os nós com RNG local. Cada nó tem semente de oferta; mesmas escolhas/intenções geram mesmo resultado. `EndlessOpsBuilder` recorta trechos artesanais dos mapas publicados, copia coberturas, inimigos, conjunto e configurações, e monta as ondas/etapas existentes. Nenhum sorteio ocorre durante ticks. Os inimigos aguardam a onda correspondente; não aparecem antecipadamente.

`EndlessOpsMode` reutiliza a API externa de `BlasterOpsMode`, a simulação, a tela, os controladores, o HUD e as três fases de chefe existentes. Melhorias partem da base, têm teto de três e não alteram Resources compartilhados. Quem joga só de lâmina recebe alternativas úteis para as melhorias de tiro/calor. As barras do HUD usam os máximos locais de Vida, Vigor e Calor.

Checkpoint próprio, versionado e validado em `user://endless_operation.cfg`: só mapa e oferta podem salvar. Entrar em sala consome o arquivo; salvar em combate, derrota, vitória e tutorial é recusado. Progresso normal recebe apenas as chaves cosméticas idempotentes dos marcos. Tutorial não lê, grava ou consome o checkpoint da run, nem concede nota, recorde ou recompensa.

Tutorial primeiro no submenu e sem travar a run normal. Usa Guardião, lâmina e Repulsão, etapas de ação por Resource, dicas atuais de ControlHints, mapa, ofertas e HUD reais. Ensina rota, movimento, esquiva, corte, guarda, poder, extração, melhorias, descanso, evento, elites, defesa de marca sob duas ondas e chefe. Só avança por ação válida. Dano recebido no treino longo em 20% da base; run normal em 60%, sem mudar arquétipos ou combate.

## Dados

| Conteúdo | Quantidade | Caminho |
| --- | --- | --- |
| Tipos de sala | 5 | `data/blaster_ops/roguelite/rooms/*.tres` |
| Trechos artesanais | 6 | `data/blaster_ops/roguelite/chunks/*.tres` |
| Melhorias | 8 | `data/blaster_ops/upgrades/*.tres` |
| Modificadores | 3, dois por run | `data/blaster_ops/roguelite/modifiers/*.tres` |
| Recompensas cosméticas | 3 | `data/blaster_ops/roguelite/rewards/*.tres` |

Catálogo e tutorial: `data/blaster_ops/roguelite/catalog.tres`. Os seis trechos reutilizam quatro mapas atuais, com entrada, saída, terminal e pontos livres explícitos. As três variantes do evento concedem cura, cargas de barreira ou nível disponível; não são três tipos adicionais de sala. Não há arte ou áudio novos, serviço pago, API key ou dependência. Os dados originais foram registrados individualmente em ASSETS.

## Validação

- Importação no worktree realizada com o executável solicitado antes dos testes; cache de classes atualizado nas adições de scripts.
- **959 testes passando, zero falhas**: 942 anteriores + 17 novos, em `build/task19/tests_release_all.log`. A suíte compila também todos os scripts do jogo.
- Os 17 testes novos verificam 25 sementes, rota/salas/trechos/ofertas/modificadores, reexecução de 600 ticks, empilhamento/tetos, alternativas de lâmina, ausência de mutação dos dados, conectividade de todas as âncoras, checkpoint real e versão inválida, recusa em combate/tutorial, marcos cosméticos, bindings/textos e percurso completo do tutorial/run até o chefe. O teste da defesa exige inimigos vivos da onda de reforço durante a permanência na marca.
- Matriz completa: `--script res://tools/simulate.gd -- --matrix all --duels 12 --difficulty hard`: **hit 50801, clash 2350, lock 105, press 1**, exatamente a base. Log `build/task19/matrix.log`.
- **138 capturas nativas**: 69 em 1280×720/PT e 69 em 1920×1080/EN, em `build/task19/captures_720_pt_BR_release/` e `captures_1080_en_release/`. Incluem todas as salas, ofertas, passos de tutorial e as três fases do chefe. Proporções das barras melhoradas verificadas durante os percursos. Folhas `build/task19/sheet_release_*.png` inspecionadas.
- Mais **11 capturas e 24 verificações** no fluxo real pelo roteador: salvar/retomar na oferta, entrada nas sete salas, vitória, InputMap, pausa com tick congelado, ausência de retry, abandono e checkpoint normal intacto ao sair do tutorial. Log `build/task19/flow_release.log`; imagens `build/task19/flow/`. Total de verificações das ferramentas de captura/fluxo: 2312.
- Mais **quatro capturas de cenários de verificação** em `build/task19/extra/`: rifle com calor máximo 160 e vida máxima 145, elite e as duas ondas da defesa com reforços vivos. Quatro verificações passaram; calor 145,448/160 mostrado com proporção 0,90905. Log `build/task19/extra.log`.
- Capturas iniciam com `SaveService.path = "user://capture_progress.cfg"` e usam checkpoints de captura separados. Nenhuma gravação no save ou checkpoint do autor.
- O tutorial antigo de Incursão emite avisos de normalização de vetor não finito. Reproduzem no teste isolado, que passa; não foram alterados por esta task. Não são falhas da suíte.

## Duração medida e como jogar

Run completa pelo roteador com piloto por intenções: **90.595 s de relógio real**, incluindo transições e um salvar/retomar, e **85.250 s** de ticks das salas. Semente 197, Guardião sem blaster, primeira melhoria oferecida, colunas esquerda → centro → direita → direita → direita → centro → esquerda. Piloto headless sem telas: **85.267 s**. Tutorial completo: **171.917 s** de simulação, dentro de 2–4 minutos. A duração humana ainda não foi medida.

Abrir `C:/dev/dof-roguelite/project.godot` na Godot indicada. Jogar › Modos especiais › Operações › Operação contínua. Começar pelo Treino, ou informar semente 197 e escolher Nova operação. Para reproduzir a medição, usar Guardião só de lâmina no painel de Operações e o caminho acima. Atalhos atuais aparecem no HUD e na pausa; no padrão, movimento, corte, guarda, esquiva, poderes e interação são os mesmos das missões existentes. Salvar e sair aparece somente entre salas; entrar em sala consome o checkpoint.

## Limites e continuidade

Não verificados: controle físico, áudio ouvido, equilíbrio e duração por jogador humano, build Web e estabilidade prolongada a 60 FPS. Capturas nativas e pilotos não substituem essas avaliações. Nenhum critério funcional da task foi retirado. Próximo recomendado: autor jogar PLAYTEST 28.1–28.10 e avaliar dificuldade, leitura e ritmo; migração visual continua no worktree/branch principal com o outro agente. Nenhuma outra task da fila foi iniciada.

Nenhum arquivo de `simulation/`, duelo, `presentation/camera/`, `presentation/fighters/` ou `tools/art/` foi alterado. A pasta principal só recebe a renomeação autorizada do arquivo local da task para `DONE_19_roguelite_operations_codex.md` após validação e commits.

## Arquivos alterados

- `ARCHITECTURE.md`
- `ASSETS.md`
- `GAME_DESIGN.md`
- `PLAYTEST.md`
- `ROADMAP.md`
- `content/BLASTER_OPS.md`
- `core/endless_ops_checkpoint.gd`
- `core/endless_ops_checkpoint.gd.uid`
- `core/scene_router.gd`
- `data/blaster_ops/roguelite/catalog.tres`
- `data/blaster_ops/roguelite/chunks/approach.tres`
- `data/blaster_ops/roguelite/chunks/core.tres`
- `data/blaster_ops/roguelite/chunks/corridor.tres`
- `data/blaster_ops/roguelite/chunks/gate.tres`
- `data/blaster_ops/roguelite/chunks/relays.tres`
- `data/blaster_ops/roguelite/chunks/yard.tres`
- `data/blaster_ops/roguelite/endless_ops_catalog.gd`
- `data/blaster_ops/roguelite/endless_ops_catalog.gd.uid`
- `data/blaster_ops/roguelite/endless_ops_chunk.gd`
- `data/blaster_ops/roguelite/endless_ops_chunk.gd.uid`
- `data/blaster_ops/roguelite/endless_ops_modifier.gd`
- `data/blaster_ops/roguelite/endless_ops_modifier.gd.uid`
- `data/blaster_ops/roguelite/endless_ops_reward.gd`
- `data/blaster_ops/roguelite/endless_ops_reward.gd.uid`
- `data/blaster_ops/roguelite/endless_ops_room.gd`
- `data/blaster_ops/roguelite/endless_ops_room.gd.uid`
- `data/blaster_ops/roguelite/endless_ops_upgrade.gd`
- `data/blaster_ops/roguelite/endless_ops_upgrade.gd.uid`
- `data/blaster_ops/roguelite/modifiers/fragile.tres`
- `data/blaster_ops/roguelite/modifiers/haste.tres`
- `data/blaster_ops/roguelite/modifiers/heat.tres`
- `data/blaster_ops/roguelite/rewards/elite.tres`
- `data/blaster_ops/roguelite/rewards/veteran.tres`
- `data/blaster_ops/roguelite/rewards/victory.tres`
- `data/blaster_ops/roguelite/rooms/boss.tres`
- `data/blaster_ops/roguelite/rooms/combat.tres`
- `data/blaster_ops/roguelite/rooms/elite.tres`
- `data/blaster_ops/roguelite/rooms/event.tres`
- `data/blaster_ops/roguelite/rooms/rest.tres`
- `data/blaster_ops/upgrades/blade.tres`
- `data/blaster_ops/upgrades/cadence.tres`
- `data/blaster_ops/upgrades/capacity.tres`
- `data/blaster_ops/upgrades/cooling.tres`
- `data/blaster_ops/upgrades/deflection.tres`
- `data/blaster_ops/upgrades/dodge.tres`
- `data/blaster_ops/upgrades/health.tres`
- `data/blaster_ops/upgrades/power.tres`
- `design/UI_UX.md`
- `docs/task19_roguelite_report.md`
- `localization/strings.csv`
- `modes/endless_ops_builder.gd`
- `modes/endless_ops_builder.gd.uid`
- `modes/endless_ops_mode.gd`
- `modes/endless_ops_mode.gd.uid`
- `modes/endless_ops_run.gd`
- `modes/endless_ops_run.gd.uid`
- `screens/blaster_ops/endless_ops_route.gd`
- `screens/blaster_ops/endless_ops_route.gd.uid`
- `screens/blaster_ops/endless_ops_screen.gd`
- `screens/blaster_ops/endless_ops_screen.gd.uid`
- `screens/blaster_ops/endless_ops_screen.tscn`
- `screens/infiltration/infiltration_menu.gd`
- `screens/infiltration/infiltration_screen.gd`
- `tests/blaster_ops/test_endless_operations.gd`
- `tests/blaster_ops/test_endless_operations.gd.uid`
