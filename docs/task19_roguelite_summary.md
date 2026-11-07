# Task 19 — Resumo e continuidade da Operação contínua

**Status: entrega aprovada pelo autor.** Implementação na branch `roguelite/1.2`, worktree `C:/dev/dof-roguelite`, baseada na `1.2` em `c9ae465`. Este resumo foi trazido para o projeto principal a pedido do autor; o código continua no worktree separado, aguardando integração com a migração visual. A aprovação desta entrega não publica nem mescla a branch.

## O que foi entregue

- Operação contínua dentro de Jogar › Modos especiais › Operações, com tutorial próprio como primeira opção do submenu.
- Run com sete etapas e três colunas, escolha de caminhos conectados e semente numérica reproduzível.
- Cinco tipos de sala: combate, elite, descanso, evento e chefe. Seis trechos artesanais recortados de quatro mapas existentes.
- Oito melhorias temporárias, com três ofertas por escolha e teto de três níveis; alternativas úteis para quem usa só lâmina.
- Três modificadores, dois sorteados por run; três recompensas cosméticas por marcos, sem moeda ou atributos permanentes.
- Vida persistente entre salas, derrota/abandono encerrando a run e salvar/retomar somente entre salas. Entrar em sala consome o checkpoint.
- Tutorial por ações reais, com rota, melhorias, descanso, evento, elites, defesa de marca sob duas ondas e chefe; sem nota, recorde ou alteração do save normal.

Tudo reutiliza a simulação, o combate, os inimigos, os poderes, a apresentação e o HUD de Operações. O duelo, `presentation/camera/`, `presentation/fighters/` e `tools/art/` ficaram intactos. As barras do HUD leem os máximos locais aumentados pelas melhorias. Nenhuma dependência, arte ou áudio novo.

## Onde encontrar no worktree

| Parte | Caminho relativo a `C:/dev/dof-roguelite` |
| --- | --- |
| Estado da run, montagem e integração | `modes/endless_ops_run.gd`, `endless_ops_builder.gd`, `endless_ops_mode.gd` |
| Checkpoint | `core/endless_ops_checkpoint.gd` |
| Submenu, mapa e ofertas | `screens/blaster_ops/endless_ops_screen.gd`, `endless_ops_route.gd` |
| Catálogo e tutorial | `data/blaster_ops/roguelite/catalog.tres` |
| Cinco tipos de sala | `data/blaster_ops/roguelite/rooms/` |
| Seis trechos | `data/blaster_ops/roguelite/chunks/` |
| Oito melhorias | `data/blaster_ops/upgrades/` |
| Três modificadores | `data/blaster_ops/roguelite/modifiers/` |
| Três recompensas | `data/blaster_ops/roguelite/rewards/` |
| Testes | `tests/blaster_ops/test_endless_operations.gd` |
| Relatório completo e inventário | `docs/task19_roguelite_report.md` |

Os textos estão em `localization/strings.csv`; regras e decisões foram documentadas em GAME_DESIGN, content/BLASTER_OPS, UI_UX e ARCHITECTURE antes das implementações correspondentes. A task local já tem o prefixo `DONE_`.

## Validação registrada

**959 testes passando, zero falhas**, sendo 17 novos: determinismo de rota/salas/ofertas/modificadores, empilhamento e limites, ausência de mutação dos dados, conectividade, checkpoint, tutorial inteiro e run até o chefe. Matriz Difícil com 12 duelos por par: **hit 50801, clash 2350, lock 105, press 1**, exatamente a base.

**153 capturas nativas inspecionadas:** 138 em 720p/PT e 1080p/EN, 11 do fluxo real pelo roteador e quatro de calor ampliado/ondas. Logs e imagens estão em `C:/dev/dof-roguelite/build/task19/`; `build/` é ignorado e não acompanha commits.

Run medida com piloto: **90,595 s de relógio real**, incluindo transições e salvar/retomar. Tutorial: **171,917 s de simulação** (2 min 51,92 s). A duração humana, controle físico, áudio ouvido, build Web e 60 FPS sustentados não foram medidos nesta entrega. A aprovação do autor fica registrada sem atribuir a ela verificações não relatadas.

Para testar: abrir `C:/dev/dof-roguelite/project.godot`, entrar em Operação contínua e usar o treino ou semente `197`. O piloto da medição usa Guardião sem blaster, primeira oferta de cada sala e colunas esquerda → centro → direita → direita → direita → centro → esquerda.

## Retorno do autor e continuidade para o Claude

O autor aprovou a entrega, mas considera os chefes atuais muito simples e parados. A task 19 reutilizou o chefe de três fases existente; não criou um elenco de chefes exclusivos do roguelite.

**Direção para um pedido futuro ao Claude:** criar chefes únicos para a Operação contínua, com mais movimentação, repertórios de poderes e padrões distintos. Ideias citadas pelo autor: robôs, operadores de robôs e usuários do Fluxo. O objetivo é variedade de comportamento e leitura de combate, não apenas aumentar vida ou dano.

Esse aprimoramento será solicitado separadamente pelo autor e não foi iniciado. Antes de implementar, o responsável deve detalhar e documentar o design conforme a hierarquia do projeto, preservar o combate compartilhado e o determinismo, manter o duelo idêntico e usar somente identidade e termos originais.
