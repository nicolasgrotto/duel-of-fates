# Auditoria visual dos personagens — Rodada 2: rostos, padrão visual, ferramenta de validação e composição

> Etapa **somente de auditoria** (12/11/2026, branch `1.2`, HEAD `34fec03`). Nada do repositório foi alterado durante a auditoria: `git status` idêntico antes e depois, nenhum arquivo novo em `tools/`, `assets/` ou `art/processed/`. Rodar a Godot só atualizou o cache `.godot/` (ignorado pelo git).

**Legenda de evidência:** **[O]** observado (imagem, execução ou medição reproduzível) · **[C]** confirmado no código · **[H]** hipótese, com como validar.

**A Rodada 1 nunca foi executada.** Só existe o plano em `docs/plans/01-modelos-rodada1.md`, e o bloco "[COLAR AQUI]" do pedido veio vazio. Por isso, as premissas desta rodada são provisórias: os 8 achados desse plano e o caminho B registrado em `design/ART_DIRECTION.md:26-31`. Esta rodada confirmou em execução três desses achados (peças do rig sobre o desenho, escala não inteira, olhos removidos). Também encontrou um agravante novo: a escala do rig é aplicada duas vezes.

---

## A. Diagnóstico facial

| # | Defeito | Quem | Origem | Evidência |
|---|---|---|---|---|
| 1 | **Olho apagado pelo pipeline.** A fonte tem olho âmbar; `without_eyes` troca esses pixels pela cor vizinha (pele) | Sem olho nenhum: Guardião, Forja, Haste. Só sobra um traço escuro: Garça, Bastião | Pipeline, a partir de um prompt errado | [C] `tools/art/pipeline/frames.py:59-79`, chamado em `:150`. [C] Os prompts pedem `eyes #ffb22e` para todos (`art/source/guardian/prompts.md:187`), mas o âmbar é exclusivo do Eclipse (`content/CHARACTERS.md:385`). [O] Pranchas de rosto passo a passo |
| 2 | **Olho ausente já na fonte e na identidade aprovada:** a mesma mancha em "7" nos cinco | Corsária, Lince, Ancião, Predestinado, Coldre | Arte (Codex), já no `idle_01` | [O] Comparação `idle_01` × `body_guard` |
| 3 | **Pele com 2 tons e cabelo com 2 tons.** O `denoise` apaga traços do mesmo slot (boca, sombra do nariz) | 17 de 18 (só o Guardião tem 3) | Paleta e pipeline | [C] `docs/art-briefs/_palettes.md:7`, `tools/art/pipeline/extract.py:347`. [O] O `denoise` altera 18–68 px no recorte da cabeça; a Vespa perde boca e queixo |
| 4 | **Pixel do slot Metal no rosto**, recolorido em cinza-azulado | 10 de 18 (Ancião em 7 dos 12 quadros) | Pipeline: Metal fica livre da penalidade de região | [C] `tools/art/pipeline/extract.py:25` (`REGION_FREE`). [O] Contagem por quadro |
| 5 | **Rosto muda entre quadros:** olho aparece e some; olho do Eclipse varia de tamanho (Brasa 1–5 px; Ceifador 0–5, some nas esquivas) | Todos, em graus diferentes | Arte, sem normalização no pipeline | [O] Rosto nos 12 quadros |
| 6 | **Círculo dos olhos do Eclipse fora do olho pintado:** 0,1–1,3 px na guarda; 2,3–5,1 px no início do ataque; 4,4–6,4 px ao ser atingido; até 6,2 px na esquiva. Aparece um segundo olho flutuando à frente do rosto | Sombra, Brasa, Ceifador, Soberano | Composição: o círculo segue o osso do rig, não o quadro | [C] `presentation/fighters/fighter_rig.gd:607-612`, `presentation/fighters/blade_view.gd:120`. [O] Captura por estado |
| 7 | **Círculo do Eclipse sobre a máscara pintada:** `shows_eyes` só olha a peça `mask` do rig | Sombra Desperta | Composição | [C] `presentation/fighters/fighter_rig.gd:612`. [O] |
| 8 | **Halo do círculo vira um disco marrom** em volta da fenda âmbar | Soberano | Composição | [O] |
| 9 | **Barba do rig desenhada sobre o rosto pintado**, em 100% dos tiros. No Ancião, um retângulo branco sobre a boca | Forja, Ancião | Composição: `beard` não está em `BodyFrameSet.parts` | [C] `presentation/fighters/body_frame_set.gd:8`, `presentation/fighters/fighter_rig.gd:154`. [O] Diff de sobras |
| 10 | **Escala do rig aplicada duas vezes.** O manequim sai já na escala s e o `DrawnBody` aplica s de novo | 6 com escala ≠ 1 | Escala/composição, não o sprite | [C] `tools/art/pipeline/rig_layout.gd:29`. [O] No layout, o vetor do texel mede exatamente s. [O] Desenho ÷ rig na mesma pose: Bastião 1,12; Sombra Desperta 1,056; Forja 1,043 |
| 11 | **Reamostragem nearest:** a textura de H linhas aparece com round(H·s) linhas; linhas do rosto somem ou duplicam | Vespa, Garça, Lince, Forja, Sombra Desperta, Bastião | Escala | [O] Alturas medidas no jogo batem com ±1 px. [H] Por simulação, o rosto muda em 28–100% das combinações quadro × posição; a validação linha a linha não fechou, porque o recorte do rosto pega lâmina e outras peças |
| 12 | **Luz:** o ambiente do Refino corta o rosto à metade (L* 43→22; faixa de contraste 46→28). A luz da lâmina tinge o rosto inteiro (12–27 cores viram 66–131) | Todos | Renderização: o interior do quadro tem normal plana | [O] Medição com máscara. [C] `tools/art/pipeline/frames.py:17` |
| 13 | **O shader tira a matiz da sombra da pele** (cor = base × escalar). ΔE: Garça 18,9; Vespa 15,3; Ancião 9,7; Corsária 8,3 | Todos; também fora do rosto (acabamento do Predestinado, ΔE 35,9) | Renderização | [C] `presentation/fighters/fighter_material.gdshader:37`, `tools/art/pipeline/palettes.py:33-41` |
| 14 | **Lâmina e halo sobre a cabeça na guarda** | Bastião, Forja | Decisão artística (`design/ART_DIRECTION.md:162`) | [O] |

**Sistêmico ou pontual.** Os itens 1, 3, 4, 10, 11, 12 e 13 são sistêmicos: pipeline ou renderização, afetando vários personagens. Os itens 6–9 são de composição em personagens específicos. Só o item 2 (cinco rostos) e parte do 5 são de arte.

**Correção.** Não regenerar todos os rostos: as fontes de 13 personagens têm olho, e quem o apaga é o pipeline. A ordem é:
1. Corrigir composição e escala.
2. Corrigir o pipeline (olho âmbar vira olho escuro, Metal fora da pele, `denoise` sem apagar traços do rosto).
3. Decidir a paleta de pele.
4. Retocar à mão só os cinco rostos sem olho.

## B. Identidade facial

| Personagem | Fonte | No jogo | Leitura |
|---|---|---|---|
| Guardião | olho, sobrancelha, nariz, boca | sem olho nem boca; o rosto antigo do rig (v1.1) lia melhor | perdeu expressão |
| Vespa | olho âmbar, boca | olho de 1 px, sem boca; cabelo de 2 tons sem mechas | média |
| Garça | olho e sobrancelha | traço de 2 px; coque forte | boa |
| Bastião | olho, rugas, mandíbula | traço sem íris; 12% maior; ombreiras e joelheiras do rig por cima | fraca |
| Forja | olho, sobrancelha, barba | sem olho; barba do rig por cima; lâmina sobre a cabeça | fraca |
| Haste | olho | mancha de órbita; Metal em 3 quadros | fraca |
| Corsária, Lince, Predestinado, Coldre | mancha em "7", sem olho | igual à fonte | **mesmo molde de rosto**, só muda o cabelo |
| Ancião | mancha em "7" | barba do rig vira um bloco branco na boca; Metal em 7 dos 12 quadros | a mais fraca |
| Eco, Espelho | máscara e capuz | fiéis | boa (a identidade é a máscara) |
| Sombra, Brasa, Ceifador | olho do Eclipse 2×2 | lê bem na guarda; segundo olho flutua no ataque e ao ser atingido | boa, com defeito de composição |
| Soberano | vazio do capuz e fenda âmbar | fenda com disco de halo | boa |
| Sombra Desperta | máscara com fenda (fonte e identidade iguais) | brilho sobre a máscara; ombreiras do rig | conflito de identidade |

**Menos refinados:** Ancião, Corsária, Lince, Predestinado, Coldre, depois Guardião, Forja, Haste e Bastião.

## C. Padrão visual para novos personagens (mensurável)

A régua são as fontes do Codex. Elas têm grade uniforme (bloco de 14,6–18,7 px, IoU ≥ 0,85 contra o manequim), olho legível, nariz e queixo em degraus de um bloco, boca de um bloco escuro e contorno de um bloco.

| Item | Critério | Como medir |
|---|---|---|
| Escala | 1 texel = 1 px da grade no jogo; o tamanho vem do desenho, sem reamostragem | altura renderizada = altura da textura (±0) |
| Altura | em pé, 90–100 px; Colosso até 108 (hoje, na guarda: 85–108) | quadro de guarda |
| Cabeça | 14–16 px com cabelo (medido: 14–18). A regra "~11 px" de `design/ART_DIRECTION.md:16` está desatualizada | do topo ao queixo |
| Olho | 1×1 ou 2×1 px, ΔL* ≥ 25 contra a pele, não emissivo; no Eclipse, glifo fixo de 2×1 | máscara do slot no rosto |
| Consistência do olho | mesma contagem de pixels em todos os quadros; posição ±1 px relativa à âncora da cabeça | teste automático |
| Pele | 3 tons (sombra, base, luz); cabelo com 3 tons quando a massa passa de ~30 px | paleta |
| Rosto limpo | 0 px de Metal ou Olhos no rosto sem declaração; boca ou queixo com ≥ 1 px de tom escuro ou recorte no perfil | pipeline |
| Matiz no jogo | ΔE (tom da paleta × tom renderizado) ≤ 3 | script da paleta |
| Proporção por tipo | magro: `shoulder_half` 10–10,5 u (~14 px), braço de 4–5 px · intermediário: 11–12 u, 5 px · musculoso: 13–14 u, 6 px · robusto: 15–16 u, 7 px | espessura do braço = `arm_width`/1,5 ±1 px |
| Ombro | âncora anatômica por quadro, no BodyFrame; braço nunca acima da borda da manga pintada; ombro vivo × âncora ≤ 1 px | sobreposição na ferramenta (E) |
| Camadas | tudo o que está pintado aparece em `painted_parts`; com o desenho visível, 0 peças do rig fora de braços, mãos, cabo e acessórios declarados | teste das sobras |
| Animação | ≥ 95% de quadros desenhados em IA × IA (métrica atual das tasks) | captura ao vivo |

**Como derivar o ombro do sprite.** As âncoras do `poses.json` vêm do próprio rig (a constante de `presentation/fighters/arm_geometry.gd:3-4`), então **não são anatômicas**. O caminho viável é o pipeline detectar a manga fechada (a borda do tronco na altura do peito, no referencial do tronco), com ajuste manual na ferramenta. Marcadores de cor na fonte do Codex não seriam confiáveis.

## D. Arquitetura de composição recomendada

**Problemas reais, todos demonstrados:**
- Peças pintadas não ficam declaradas: barba, ombreira, joelheira, capa, faixa e cachecol aparecem em dobro (10 personagens, 100% dos tiros).
- O círculo do Eclipse ignora o quadro desenhado.
- A escala é aplicada duas vezes.
- O ombro é uma constante global.
- A ordem de desenho é literal em `presentation/fighters/fighter_rig.gd:92-140`. O `DrawnBody` fica em z 0 relativo; cabelo, barba, capuz e máscara em 7–11, por cima dele.

**Mudanças propostas, sem refatoração grande:**
1. **`BodyFrameSet.painted_parts`**, gerado pelo pipeline, substitui `parts` + `baked_parts`. Uma única regra de visibilidade no `FighterRig`: peças do traje − pintadas − cortadas, recalculada no build, no corte, no `restore` e na troca de quadro.
2. **`BodyFrame.anchors`** (pescoço, olho, ombro da frente, ombro de trás), em texels. Leem dessas âncoras: os olhos do Eclipse, o `ArmGeometry` (quando há desenho), o corte do pescoço da protagonista e a ferramenta de inspeção.
3. **O `DrawnBody` compensa a escala do rig** (texel ÷ s) e o `_foot_shift` passa a comparar no mesmo espaço. Isso corrige a dupla escala e a reamostragem sem tocar em nenhum PNG.
4. **Olho do Eclipse:** só o halo, centrado na âncora do quadro; sem círculo quando o desenho já tem olho pintado ou máscara.
5. Imagens residuais e reflexo já leem os nós visíveis (`presentation/fighters/fighter_rig.gd:615-652`). Com a regra única, ficam corretos sem mudança.

**Perfil visual individual.** Recomendação: um `Resource` pequeno e tipado, referenciado pelo `FighterArt`, com cerca de 8 campos:
- tipo físico;
- espessura do braço e do antebraço;
- tamanho da mão;
- ombro de reserva (frente e trás), substituindo a constante global;
- deslocamento da empunhadura;
- estilo de olho (nenhum, escuro, Eclipse).

As âncoras ficam nos quadros (metadados do sprite), não no perfil. O dicionário `dims` atual (16 chaves, das quais só 9 são lidas em execução) continua com os comprimentos, sem migração geral. Adicionar um personagem robusto vira perfil + quadros, sem mexer no código central.

## E. Ferramenta de validação — escopo mínimo

O núcleo já existe, como protótipo, no script de captura desta auditoria (cerca de 300 linhas, fora do repositório): cena fora do jogo, duelo roteirizado, captura nativa do `SubViewport`.

**MVP:**
1. Personagens lado a lado por tipo, nos 12 estados, com luz neutra, ambiente ou arena, em ×1/×4/×8.
2. Zoom do rosto pela âncora.
3. Sobreposição das âncoras do quadro com os ossos vivos (ombros, mãos, cabo, olho).
4. Lista das camadas visíveis com o z de cada uma.
5. **Diff de sobras:** desenho e braços ocultos; o que restar é duplicação. Esse diff detectou todos os casos deste relatório.
6. **Teste automático headless:**
   - nenhuma peça fora da lista permitida;
   - altura renderizada = textura;
   - círculo × olho pintado ≤ 1 px;
   - olho com contagem igual em todos os quadros;
   - 0 px de Metal no rosto.

Isso reduz o custo de validar um personagem novo. Nos lotes 35–45, a barba, as ombreiras e a capa passaram por seis lotes de folhas de captura sem ser notadas; com o teste, são reprovadas automaticamente.

## F. Plano em fases

Pelo AGENTS.md, cada fase começa documentando a decisão visual (ART_DIRECTION, `_palettes.md`, `_lessons.md`) antes do código.

| Fase | O que entra | Arquivos | Critério de conclusão |
|---|---|---|---|
| 0 | Ferramenta mínima e testes com as capturas desta auditoria como "antes" | `tools/inspect/`, `tests/presentation/` | os testes reprovam os defeitos atuais |
| 1 | Composição: escala compensada, `painted_parts` (barba, ombreira, joelheira), olho do Eclipse ancorado | `drawn_body.gd`, `fighter_rig.gd`, `body_frame*.gd`, `blade_view.gd`, `frames.py` (só `.tres` regenerados) | altura = textura; 0 sobras em 18 personagens × 12 estados; olho ≤ 1 px; matriz idêntica |
| 2 | Pipeline do rosto, sem regenerar fontes: olho âmbar → olho escuro; Metal fora da pele; `denoise` sem apagar a cabeça; glifo fixo do Eclipse | `frames.py`, `extract.py`, testes do pipeline, PNG via `run.py frames` | olho em 12 de 12 quadros nos 13 com olho na fonte; 0 px de Metal; folha antes/depois |
| 3 | Pele com 3 tons; depois, rampa por slot no shader | `_palettes.md`, `CostumeData` de todos os trajes, shader, protagonista (5 tons de pele) | ΔE ≤ 3; trajes conferidos. Risco médio a alto |
| 4 | Arte: retocar os 5 rostos sem olho (uma cabeça de identidade + carimbo por quadro ou retoque nos 12) | `art/source` (cópias), pipeline | aprovação do autor |
| 5 | [H] Luz da lâmina no rosto: degraus no shader ou teto de tinta na pele | shader | validar jogando |
| 6 | Perfil visual + ombros anatômicos, **junto da fase 5 do combate** | `ArmGeometry`, perfil, pipeline | braço nunca acima da manga; ombro ≤ 1 px |

**Dependências com o combate** (`docs/plans/02-combate.md:737-741`): as estratégias de pose por arma e as finalizações (`PoseKey.grip`) leem o pivô do ombro, que a fase 6 muda; os pontos de empunhadura entram no perfil; e poses novas que caírem longe dos quadros desenhados voltam para o manequim. A fase 1 não conflita com o combate.

## G. Priorização

| Item | Gravidade | Impacto | Complexidade | Risco | Depende de |
|---|---|---|---|---|---|
| Barba, ombreira, joelheira duplicadas | alta | 4 personagens, 100% do tempo | baixa | baixo | — |
| Escala dupla | alta | 6 personagens | baixa | baixo (pés, protagonista) | — |
| Olho do Eclipse | média–alta | 5 personagens | baixa | baixo | âncoras |
| Olho apagado | alta | 6 personagens visíveis | baixa | baixo | decisão H4 |
| Metal no rosto | média | 10 personagens | baixa | baixo | — |
| 5 rostos sem olho | alta | 5 personagens | média (manual) | baixo | H8 |
| Pele com 3 tons / rampa no shader | média | todos | alta | médio–alto | H5, H6 |
| Capa e cachecol duplicados | média | 6 personagens | média | médio | H3 |
| Luz no rosto | média | todos | média | médio | H7 |

## H. Decisões do autor

1. Aceitar as premissas provisórias da Rodada 1 ou executá-la antes.
2. **Escala:** compensar no `DrawnBody` (recomendado) ou reexportar os manequins em escala 1 e regenerar as fontes.
3. **Capa, cachecol e faixa:** esconder a do rig (perde o balanço que o ART_DIRECTION pede) ou manter só a ponta solta do rig abaixo da barra pintada.
4. **Olho dos personagens que não são do Eclipse:** escuro de 1 px (recomendado), nenhum, ou âmbar (contradiz o CHARACTERS).
5. Pele com 3 tons: a paleta passa de 16 para 17–18 cores.
6. Rampa por slot no shader, para devolver a matiz das sombras.
7. Luz da lâmina no rosto: aceitar como "lâmina iluminando rostos" ou limitar.
8. Cinco rostos: retoque manual ou regenerar só as cabeças.
9. Guarda alta do Colosso sobre a cabeça: manter ou ajustar.
10. Halo do Soberano: manter o disco ou só a fenda.
11. Atualizar a regra da cabeça de "~11 px" para 14–16 px.

## I. Limitações

- A Rodada 1 não existe como relatório; as premissas são do plano.
- Só a Plataforma de Refino, o traje padrão e a primeira cor de lâmina; nada na Cidadela (ambiente 0,30).
- A captura é nativa, sem o glow de tela e sem a ampliação final; não houve conferência na tela em 720p/1080p nem na Web.
- O primeiro passe "neutro" ficou com o ambiente do Refino, porque o `PowerView` o reaplica a cada quadro (`presentation/effects/power_view.gd:256`). A luz neutra foi refeita, e esse passe foi aproveitado como "ambiente sem luz da lâmina".
- A posição exata das linhas que somem no rosto é simulação; em execução, só a altura total foi validada.
- Não houve IA × IA nesta rodada.
- Braços e mãos (escopo da Rodada 1), protagonista, finalizações e reflexo não foram avaliados a fundo.
- Nos recortes, algumas esquivas da Garça e do Ceifador ficaram descentradas.
- Não houve confirmação visual de que as capas estão pintadas nos quadros: isso vem do plano da Rodada 1. A observação é só que a capa do rig aparece em 100% dos tiros.

## Evidências

As capturas, pranchas e scripts desta auditoria ficaram fora do repositório, numa pasta temporária local (não versionada). Para reproduzir as capturas no jogo sem tocar no repositório nem nos saves do autor: uma cena com script por caminho absoluto, executada com `APPDATA=<pasta temporária> godot --path <repositório> <pasta temporária>/cap.tscn -- ids=... out=...`. Para a luz neutra, além do `CanvasModulate`, é preciso definir `screen._powers.base_ambient` como branco.
