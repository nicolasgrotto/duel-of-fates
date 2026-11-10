# Auditoria visual dos personagens — Rodada 1 (núcleo): plano de execução

## Contexto

O autor quer saber se o pipeline visual atual (corpo desenhado por pose + braços do rig, "caminho B", task 27 → tasks 34–51) consegue chegar ao nível das imagens-fonte do Codex (`art/source/<id>/`), ou se o método precisa mudar. Problemas relatados: braços desproporcionais/grossos (Vespa), braços nascendo acima do ombro, movimento artificial, juntas ruins, sabre diferente e uma "cópia" do corpo visível atrás do personagem.

**Etapa só de auditoria.** Nada muda no repositório: sem edição, commit, sprite, modelo ou refactor. Tudo o que for gerado (scripts de captura, cenas temporárias, imagens, medições, relatório) fica em
`C:\Users\nickg\AppData\Local\Temp\claude\c392f71ca3e65e23\0c207f31-36f4-42ef-9dcf-ee8e48b85c3a\scratchpad\audit\`.

## O que a leitura já estabeleceu (vai para o relatório, com nível de evidência)

| # | Achado | Evidência |
| --- | --- | --- |
| 1 | **Braço desenhado 2,2× mais grosso que o do manequim.** `frames.fitted_part` (`tools/art/pipeline/frames.py:91-106`) redimensiona o recorte do braço do Codex para a **textura inteira** da peça original (26×11, 24×10), mas no manequim o membro ocupa só 5 px de espessura (3 px de margem transparente em cima e embaixo). Resultado: braço de 11 px e antebraço de 10 px em **todos** os 18 personagens (Bastião/Forja 13/12). A redimensão não preserva a proporção da fonte: a espessura ganha de 1,4× a 2,4× em relação ao comprimento (Vespa 1,95×; Lince 2,40×; Garça 2,13×). Origem: o pedido "braço mais grosso" do piloto (`docs/tasks/_piloto-b-guardiao.md:48`), aplicado como "medidas da textura". | CONFIRMADO NO CÓDIGO + medido (máscaras alfa) |
| 2 | **Braço nasce no pescoço.** Pivô do ombro = constante global `ArmGeometry.FRONT_SHOULDER (2,4)`/`BACK_SHOULDER (-3,4)` (`arm_geometry.gd:3-9`), igual para todos; `shoulder_half` e `arm_width` só existem no pintor offline. Com o braço de 11 px centrado no pivô, a borda superior sobe 5,5 px: na guarda da Vespa cai na linha do pescoço (linhas 15–17 do quadro `guard`). Os segmentos também passam ~5 px além do cotovelo e do punho (manequim: ~2 px), empilhando blocos na junta. | CONFIRMADO NO CÓDIGO + medido |
| 3 | **Corpo desenhado não acompanha o tronco vivo.** `DrawnBody.update_pose` (`drawn_body.gd:36-37`) só posiciona o quadro na pelve (sem rotação); os ombros saem do ângulo vivo do tronco. Toda diferença entre o tronco vivo e a chave do quadro (limite `match_limit = 1,2` rad ponderado) desloca o braço em relação ao corpo pintado. | CONFIRMADO NO CÓDIGO; magnitude a medir |
| 4 | **Peças do manequim continuam visíveis sobre o corpo pintado.** `BodyFrameSet.parts` padrão = torso, head, hair, thigh, shin, boot, skirt (`body_frame_set.gd:8`); nenhum `body_frames.tres` sobrescreve. No traje padrão sobram: capa física (Sombra, Sombra Desperta, Espelho, Soberano), ombreira e joelheira (Bastião, Sombra Desperta), barba (Forja, Ancião), faixa (Brasa, Ceifador), cachecol (Garça). A capa já está **pintada** nos quadros (o manequim exportado inclui a capa), então ela aparece duas vezes. Trajes alternativos acrescentam gola, lenço, ombreira, capuz e capa em quase todos. Nenhum teste cobre isso (`tests/presentation/test_drawn_body.gd` só checa tronco/coxa/braços). | CONFIRMADO NO CÓDIGO + dados; principal suspeita da "duplicação", falta a captura |
| 5 | Imagens residuais intencionais (`Afterimages`, aditivas, 3 cópias, 0,22 s) em esquiva, esquiva segurada e avanço com corte, incluindo o quadro desenhado; reflexo no chão em 6 arenas; reflexo da protagonista sem o corte do pescoço. | CONFIRMADO NO CÓDIGO; separar de duplicação na captura |
| 6 | Cadeia de render: grade 1,5 u/px, `SubViewport` nearest com snap, 640×360 no neutro, ampliação inteira (2× em 720p, 3× em 1080p) por sharp bilinear; import sem perdas e sem mipmaps; imports em dia (576/576). **Escala não inteira do rig**: Vespa 0,97, Garça 0,98, Lince 0,99, Forja 1,04, Sombra Desperta 1,05, Bastião 1,06 (nearest derruba ou duplica linhas); achatamento horizontal em giros (`_turn_factor`). `CanvasModulate` da arena (0,30–0,72), luz da lâmina sobre normal com bisel, glow com limiar 0,72. | CONFIRMADO NO CÓDIGO; efeito a medir |
| 7 | **Pipeline:** corpo reduzido por cor mais comum no bloco detectado (16,6–18,8 px da fonte, não inteiro); a geometria é preservada (Vespa `guard`: 1224 px → 1224 px), mas a cor cai de 644 para 12 tons, com slot por região. Erros de slot: botas da Vespa no slot Cabelo (trocam de cor com o traje). **Olhos removidos** dos quadros em 13 dos 18 (`frames.without_eyes`, decisão contra piscadas). Braços: redução por média de caixa + quantização, outro algoritmo, sem contorno (braço da Vespa = bloco de 3 tons escuros). | CONFIRMADO NO CÓDIGO + medido |
| 8 | **Sabre e cabo não vêm da referência:** `BladeView` desenha 4–5 camadas aditivas por código (núcleo 3 u × `blade_width`; Vespa 0,75 → núcleo de 1,5 px, abaixo do pixel) + glow; cabo por `HiltPainter` em todos os desenhados. | CONFIRMADO NO CÓDIGO; perfil a medir |

## Execução (depois da aprovação)

### 0. Garantias
- Salvar `git status --porcelain` em `audit/git_before.txt`; ao final, comparar com `git_after.txt` (deve ser idêntico).
- Godot: `C:\Users\nickg\Downloads\Godot_v4.7.2-stable_win64_console.exe`, com janela (renderer Compatibility). Saves desviados (`SaveService.path = user://audit_capture.cfg`), `Settings` só em memória, como em `tools/art/pipeline/pose_export.gd:51-53`.

### 1. Ferramenta de captura temporária (`audit/capture/`)
- `capture.tscn` + `capture.gd`, executados por caminho absoluto: `godot --path C:/dev/gd-sw-duel-of-fates <audit>/capture/capture.tscn -- <args>`. Primeiro um teste mínimo.
  - Se a Godot recusar cena fora do projeto: script `-s` que instancia os autoloads lidos de `ProjectSettings`. Se isso também falhar: pedir ao autor o editor aberto e usar o Godot MCP (`game_start`, `runtime_screenshot`). Por último, simulação por cálculo, declarada como substituta.
- Reaproveita o padrão de `pose_export.gd` (`ScriptedController`, `PoseMode`, `_runner.step_once()`, `RenderingServer.frame_post_draw`, imagem do `SubViewport`), **mas mantém a arte desenhada** (sem `identity()`).
- Opções: personagem, traje, arena (Refino `ARENAS[0]` e Plataforma de Treino), luz (`arena` ou `neutra`: `CanvasModulate` branco, glow desligado, luz zero), rival (roteirizado ou IA via `DuelMode.create_ai`).
- Por tick, em JSONL: estado, fase e tick do golpe, quadro desenhado (id, distância da chave, |Δtronco| vivo × chave), visível ou não, ombros, cotovelos, mãos, cabo e lâmina em pixels de tela, ramo do IK do cotovelo, lista de `CanvasItem` visíveis do rig que não são braço, mão, cabo ou `DrawnBody`, imagens residuais ativas.
- Imagens: grade nativa (pixels exatos) + recorte ampliado 4× nearest.

### 2. Experimento de controle (Vespa, Guardião, Sombra, Bastião, Garça, Forja)
- **No motor:** `Sprite2D` com a referência reduzida em cores reais (sem shader de material), na mesma grade, ao lado do lutador vivo na guarda; capturar com luz neutra e com a luz da arena.
- **Por cálculo:** fonte → mesmo `detect_block` + `reduce_to_grid` (sem quantizar) → saída do pipeline (`art/processed/<id>/drawn/body_*_color.png`) → material recolorido → captura no jogo. Medir ΔE por região (rosto, manto, botas), cores e pixels perdidos ou duplicados pela escala do rig.
- Prancha por personagem: **fonte | template no jogo | modelo atual no jogo**, além da escala real em 720p e 1080p.
- **Sabre:** perfil transversal (núcleo, cor, halo, contorno) na fonte reduzida × jogo com glow ligado e desligado.

### 3. Estados (os 18 desenhados; tick a tick nos seis do item 2)
Guarda, caminhada, sequência de rápidos (cada fase), forte, defesa contra forte, atingido, esquiva, esquiva segurada, pulo e avanço com corte quando existir. Nos outros 12, ticks-chave. Pranchas por personagem e estado.

### 4. IA × IA (20 s por personagem do item 2, contra a Sombra no Refino)
Porcentagem de quadros com corpo desenhado, recaídas para o manequim, trocas por segundo, |Δtronco| (p50/p95/máx), deslocamento ombro × corpo pintado em px, quadros com peças do manequim sobre o desenho, viradas do cotovelo (troca de ramo do `TwoBoneIk`), distância mão-cabo.

### 5. Origem da duplicação
Para cada "cópia" vista: repetir o mesmo tick desligando **só na execução temporária** um candidato por vez (`ClothStrip` da capa, sprites de ombreira, joelheira e barba, `Afterimages`, `FighterReflection`, `EvadeGlow`) e subtrair as imagens. O que some identifica o nó responsável. Separar o acidental (peças do manequim, capa dupla) do intencional (imagem residual, reflexo).

### 6. Braços e movimento
- Por personagem: espessura do braço × largura do tronco no peito (jogo e fonte); pivô do ombro × ombro pintado em cada quadro de referência (layouts em `art/reference/<id>/poses/*_layout.json`); borda superior do braço × linha do pescoço; sobreposição nas juntas.
- Trajetórias a partir do JSONL: velocidade angular e saltos, viradas do cotovelo, comprimento aparente, mão saindo do cabo, braço atravessando o corpo, troca de camada da mão de trás (`_set_back_arm_depth`), diferença entre braço principal e secundário (Vespa).

### 7. Relatório
`audit/RELATORIO.md` (PT-BR, seções A–K do pedido) com imagens em `audit/img/`, cada afirmação marcada como OBSERVADO, CONFIRMADO NO CÓDIGO ou HIPÓTESE. Inclui as alternativas A–D, o veredito (corrigir, evoluir ou refazer) com o que se aproveita e o que se perde, as dependências para a auditoria de combate (modelo de braço, pontos de empunhadura, camadas), a priorização, as decisões para o autor e as limitações. No chat vai um resumo executivo com os caminhos dos arquivos.

## Verificação
- `git_before.txt` == `git_after.txt`: nenhum arquivo do repositório alterado.
- Cada número do relatório vem de comando reprodutível em `audit/py/` ou `audit/capture/`, registrado num `audit/COMO_REPRODUZIR.md`.
- O que não for reproduzido em execução vai para a seção K, com a evidência que o substituiu.
