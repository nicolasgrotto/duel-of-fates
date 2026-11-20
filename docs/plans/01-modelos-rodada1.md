# Plano 01 — Anatomia, braços, empunhaduras e lâminas (Rodada 1)

> **Especificação de implementação, revisão final de 12/11/2026** (branch `1.2`, HEAD `5d5e2bb`). Base para gerar tasks; nada aqui foi implementado. Convenções, conjuntos de validação (P18, P6, PA, PT, PS, Q12, EV, IA20), **contratos C1–C5**, métricas, sequência, arquivos compartilhados, proteções, decisões pendentes D1–D9, escopo excluído e portões ficam no **Programa comum** (PC.1 a PC.10), no fim, idêntico nos três planos.

## 1. Objetivo

Braços, mãos, empunhaduras e lâminas coerentes com o corpo desenhado e com a constituição de cada personagem: sem braço grosso demais, sem ombro deslocado, sem junta artificial e sem mão fora do cabo, validados em movimento, em todos os tipos físicos e configurações de arma. **Antes**, executar de verdade a auditoria da Rodada 1. A arquitetura anatômica só é considerada validada depois dessa auditoria e das evidências de movimento.

## 2. Contexto e problemas

O caminho B (corpo desenhado por pose; braços, mãos e cabo como peças do rig com IK; `design/ART_DIRECTION.md:26-31`) está integrado nos 18. O autor relatou braços desproporcionais e grossos (Vespa), braços nascendo acima do ombro, movimento artificial, juntas ruins e uma lâmina diferente das referências. A Rodada 1 foi só planejada; os achados abaixo vêm do código e de medições fora do jogo. A Rodada 2 (plano 03) confirmou itens de composição, mas não avaliou braços, mãos, empunhaduras nem finalizações.

**A "cópia" do corpo atrás do personagem** é responsabilidade do plano 03 (diagnóstico na 03-F11a, correção na 03-F11b e na 03-F2). Este plano consome o resultado e não duplica a investigação.

| Este plano é dono de | Não assume (dono) |
|---|---|
| anatomia dos braços: espessura do braço e do antebraço, comprimento dos membros | composição dos quadros, representação única, escala global, camadas e partes pintadas (03) |
| ombros (consumo das âncoras), cotovelos, punhos, mãos | produção das âncoras do quadro (03) |
| empunhaduras: contrato C2, perfil de pose da arma, ajuste individual | pipeline do corpo e do rosto, paleta, shader, iluminação (03) |
| movimento procedural dos braços e IK | arquitetura de gameplay, estratégias de pose por arma no `PoseSolver`, finalizações como regra (02) |
| integração corpo × braços × lâmina; aparência da lâmina e do cabo | equilíbrio e dados de combate (02) |
| perfil anatômico (`FighterAnatomy`) e perfil de pose da arma (`WeaponPoseProfile`) | |

## 3. Diagnóstico e evidências

Nada marcado só com [C] ou [M] é defeito reproduzido em movimento: a confirmação é a 01-F0.

| # | Achado | Origem | Falta | Fase |
|---|---|---|---|---|
| R1-1 | **Braço desenhado com 10–11 px de espessura contra ~5 px do membro no manequim (≈2,2×).** `frames.fitted_part` (`tools/art/pipeline/frames.py:91-106`) redimensiona o recorte do braço para a **textura inteira** da peça original (26×11, 24×10), mas no manequim o membro ocupa só 5 px (3 px de margem transparente em cima e embaixo). Resultado: braço de 11 px e antebraço de 10 px nos 18 (Bastião e Forja 13/12). A redimensão não preserva a proporção da fonte: a espessura cresce 1,4× a 2,4× em relação ao comprimento (Vespa 1,95×; Lince 2,40×; Garça 2,13×). Origem: o pedido "braço mais grosso" do piloto (`docs/tasks/_piloto-b-guardiao.md:48`), aplicado como "medidas da textura" | [C] + [M] (máscaras alfa) | [O] em movimento; espessura da fonte por personagem | 01-F2b |
| R1-2 | **Braço nasce no pescoço.** O pivô do ombro é constante global, `ArmGeometry.FRONT_SHOULDER (2,4)` / `BACK_SHOULDER (-3,4)` (`presentation/fighters/arm_geometry.gd:3-4`), relativo ao topo do tronco e igual para todos; `shoulder_half` e `arm_width` só existem no pintor offline. Com o braço de 11 px centrado no pivô, a borda superior sobe 5,5 px; na guarda da Vespa ela cai na linha do pescoço (linhas 15–17 do quadro `guard`). Os segmentos passam ~5 px além do cotovelo e do punho (manequim: ~2 px), empilhando blocos na junta | [C] + [M] | [O] | 01-F2a, 01-F2b |
| R1-3 | **Corpo desenhado não acompanha o tronco vivo.** `DrawnBody.update_pose` só posiciona o quadro na pelve, sem rotação (`presentation/fighters/drawn_body.gd:36-37`); os ombros saem do ângulo vivo do tronco. Toda diferença entre o tronco vivo e a chave do quadro (limite `match_limit` = 1,2 rad ponderado) desloca o braço em relação ao corpo pintado | [C]; magnitude [H] | \|Δtronco\| e deslocamento ombro × corpo pintado | 01-F2a (consumo de C1); a seleção do quadro é da 03-F11b |
| R1-4 | Peças do manequim visíveis sobre o corpo pintado (capa, ombreira, joelheira, barba, faixa, cachecol) | [C]; [O] na Rodada 2 para barba, ombreira, joelheira e capa | — | 03-F2 |
| R1-5 | Imagens residuais (`Afterimages`, silhueta tingida, 3 cópias, 0,22 s) em esquiva, esquiva segurada e avanço com corte, incluindo o quadro desenhado; reflexo no chão em 6 arenas. **São intencionais** | [C] | separar de duplicação | preservar (C3) |
| R1-6 | Cadeia de render (grade 1,5 u/px, `SubViewport` nearest com snap, 640×360 no neutro, ampliação inteira 2×/3×, import sem perdas e sem mipmaps). **Escala não inteira do rig** nos PS; achatamento horizontal nos giros (`_turn_factor`) | [C]; [O] na Rodada 2 (escala aplicada duas vezes) | — | 03-F1 (C5); braços no tamanho renderizado na 01-F2b |
| R1-7 | **Pipeline.** Corpo reduzido pela cor mais comum no bloco detectado (16,6–18,8 px da fonte, não inteiro); geometria preservada (Vespa `guard`: 1224 → 1224 px), mas a cor cai de 644 para 12 tons, com slot por região; botas da Vespa no slot Cabelo; olhos removidos em 13 de 18 (`frames.without_eyes`). **Braços:** redução por média de caixa + quantização, sem contorno (braço da Vespa = bloco de 3 tons escuros) | [C] + [M] | — | corpo, slots e olhos: 03-F5; braços: 01-F2b |
| R1-8 | **Lâmina e cabo não vêm da referência:** `BladeView` desenha 4–5 camadas aditivas por código, mais o glow; o cabo é do `HiltPainter` em todos os desenhados | [C] | perfil transversal fonte × jogo | 01-F5 |
| R1-9 | **Núcleo da lâmina fora da regra de pixel ímpar.** Todas as camadas passam por `BladeView.layer_pixels` (inteiro e ímpar), menos o núcleo: `blade_view.gd:156` usa `blade_core_width * thickness / grid` direto. Núcleo: 1,5 px na Vespa (`blade_width` 0,75), 2 px no padrão (1,0), 2,7 px em Bastião e Sombra Desperta (1,35), 3,6 px na Forja (1,8). ART_DIRECTION ("A lâmina") exige número ímpar de pixels por camada | [C] | captura do perfil | 01-F5a |

**Não avaliado até aqui:** braços em movimento, trajetórias, viradas de cotovelo, mãos no cabo por classe de arma, braços nas finalizações, diferença entre braço principal e secundário. Tudo isso é a 01-F0.

## 4. Escopo aprovado

Situação conforme a avaliação do autor de 12/11/2026 (PC.0). Tudo o que corrige a anatomia está **aprovado, condicionado ao portão da Rodada 1 (01-F0)**: as correções começam só depois que o autor aprovar o relatório, e um achado não reproduzido sai do escopo.

| Item | Situação |
|---|---|
| Rodada 1 executada de verdade antes de fechar a solução anatômica, incluindo as checagens de corpo duplicado em movimento | aprovado pelo autor; obrigatório e primeiro; portão |
| Caminho B mantido como solução principal para todo o elenco; o sistema atual é corrigido antes de qualquer alternativa | aprovado pelo autor |
| Ordem: auditar → corrigir cálculos e parâmetros → perfis individuais quando justificados → âncoras por quadro → juntas, empunhaduras e poses → validar movimento → só então decidir alternativa pontual | aprovado pelo autor |
| `FighterAnatomy` e dados de pose da arma nos locais definidos (C4); perfil pequeno e tipado, sem campo de estilo de olho | aprovado pelo autor |
| Ombro global trocado pela âncora do quadro (C1), com reserva no perfil | aprovado pelo autor |
| Espessura, comprimento, juntas e empunhaduras por personagem, corrigindo a origem (o ajuste do pipeline dos braços), nunca por redução global; braços reprocessados, não regenerados, no tamanho renderizado | aprovado pelo autor |
| Validação em movimento, em vários estados, tipos físicos e configurações de arma, não em pose parada | aprovado pelo autor |
| Contrato de empunhadura em quatro níveis (C2), sem classe `HEAVY` | aprovado pelo autor |
| Lâmina e cabo procedurais, com camadas inteiras e ímpares; sprite só com ganho demonstrado | aprovado |
| Arquitetura alternativa de braços (sprites articulados, segmentos por código, animação manual) para o elenco | **não aprovada** (PC.9) |
| Solução híbrida ou específica | só no portão 01-F6, para o personagem ou movimento que continuar reprovado depois das correções |
| Guarda alta de Bastião e Forja, lâmina vertical do Espelho e outras escolhas registradas | mantidas (D8) |

## 5. Arquitetura e contratos

### 5.1 Modelo corporal: alternativas e decisão

| Alternativa | O que é | Ganha | Perde ou custa |
|---|---|---|---|
| **A. Corrigir o caminho B atual** | corpo desenhado por pose; braços, mãos e cabo como peças do rig com IK | guarda contínua, sincronia com a simulação e todo o trabalho aprovado (18 corpos); correções localizadas | rotação com nearest continua serrilhando peças em ângulo (aceito em ART_DIRECTION: peças simples) |
| B. Sprites articulados com variantes por ângulo | mais desenhos por segmento (faixas de ângulo) | pixels consistentes em ângulos críticos | multiplica arte; a troca de variante pode piscar |
| C. Segmentos pixelados por código | braço rasterizado em tempo real como cápsula com contorno e tons | espessura inteira em qualquer ângulo | perde dobra, costura e material desenhados à mão: contradiz ART_DIRECTION ("nada de retângulo liso") |
| D. Quadros desenhados por golpe | animação manual dos braços | controle artístico total | descartado em ART_DIRECTION (quadro a quadro); perde a guarda responsiva; volume de arte inviável |

**Decisão (diretriz do autor):** A, para todos. B ou D (sistema híbrido) só para um personagem, arma ou movimento que continuar reprovado no portão 01-F6, com custo e aprovação. C exigiria mudar ART_DIRECTION e não é proposta.

### 5.2 Contratos consumidos e fornecidos

- **Consome:** C1 (âncoras, 03-F3), C3 (composição e representação única, 03-F2 e 03-F11), C5 (escala, 03-F1), em PC.3; `WeaponData.hands` (02-F1a).
- **Fornece:** C2 (empunhadura em quatro níveis, com precedência e comportamento sem configuração em PC.3) e os dados de C4 que são deste plano (`FighterAnatomy`, `WeaponPoseProfile`, grupo de braço e IK da `MotionFamily`).

### 5.3 Perfil anatômico (`FighterAnatomy`)

Recurso pequeno e tipado, referenciado pelo `FighterArt`. **[H] a confirmar na 01-F1a:** se `run.py frames` preserva no `art.tres` derivado um campo que ele não conhece. Se não preservar, a referência vai para o `CharacterData` (grupo Look), sem mexer no pipeline. Comprimentos continuam em `FighterArt.dims`. As âncoras ficam nos quadros (C1). Não há campo de estilo de olho (C4).

| Campo | Tipo | Uso | Valor de partida (01-F1a) |
|---|---|---|---|
| `body_type` | enum `SLIM`, `MEDIUM`, `MUSCULAR`, `ROBUST` | padrão das espessuras; conjunto PT; agrupamento na ferramenta | classificado pela fonte, revisto pelo autor |
| `upper_arm_px` | int | espessura alvo do braço, em pixels renderizados | atual (11; 13 em Bastião e Forja); o alvo real entra na 01-F2b |
| `forearm_px` | int | espessura alvo do antebraço | atual (10; 12) |
| `hand_px` | `Vector2i` | tamanho da mão fechada | atual |
| `shoulder_front_fallback`, `shoulder_back_fallback` | `Vector2`, espaço do corpo, relativo ao topo do tronco | só quando o manequim aparece | (2, 4) e (−3, 4), as constantes atuais |
| `grip_adjust` | `Vector2` | nível 3 de C2 | (0, 0) |

**Referência por tipo físico**, inicial. A fonte decide; diferença maior que 1 px é registrada com o motivo. Nenhuma redução ou aumento global.

| Tipo | Braço | Largura de ombro (`shoulder_half`, pintor offline) |
|---|---:|---:|
| Magro | 4–5 px | 10–10,5 u (~14 px) |
| Intermediário | 5 px | 11–12 u |
| Musculoso | 6 px | 13–14 u |
| Robusto | 7 px | 15–16 u |

### 5.4 Perfil de pose da arma (`WeaponPoseProfile`)

Nível 1 de C2. Um recurso por combinação de classe e mãos usada no elenco: SINGLE de 1 mão, SINGLE de 2 mãos, DUAL, LANCE e STAFF. Recebe só o que é físico da arma e hoje está espalhado:
- a ancoragem do cabo em `WeaponPose.compute` (`behind` 0,5 / 0,6 / 0,65, `presentation/fighters/weapon_pose.gd`);
- `WeaponPose.DUAL_HILT`;
- os espaçamentos de haste e bastão (`MotionFamily.lance_hand_spacing`, `staff_hand_spacing`).

O que é estilo da família, como a mão de trás no pomo do Guardião (`back_hand_spacing`), continua na família, como posição dentro da faixa da arma (nível 2).

### 5.5 Configurações de arma a validar

Toda fase com mão, braço ou cabo valida o conjunto PA:

| Configuração | Personagem | Pontos específicos |
|---|---|---|
| Lâmina simples, 2 mãos | Guardião | mão de trás no pomo |
| Lâmina simples, 1 mão | Espelho | mão livre recuada; lâmina vertical (escolha artística) |
| 1 mão + blaster | Corsária | mão livre segura o blaster |
| 1 mão + emissor no cabo | Lince | disparo pelo cabo |
| 2 mãos + coldre | Coldre | saque e retorno à empunhadura de duas mãos |
| Lâmina larga / muito larga | Bastião, Forja, Sombra Desperta | guarda alta (Bastião, Forja); mãos atrás da cabeça (Sombra Desperta) |
| Duas lâminas independentes, simétricas | Vespa | lâmina por golpe (`MoveData.blade_hand`), segunda mão perto do quadril |
| Duas lâminas, longa + curta | Brasa | longa invertida, curta alta à frente do peito |
| Lâmina dupla (bastão) | Ceifador | mãos afastadas no centro |
| Haste | Haste | duas mãos na haste; solta uma na finalização "Duas lâminas" |
| Casos especiais | — | cabo emprestado (`hold_borrowed_hilt`), cabo solto (`LooseHilt`), lâmina arremessada (mãos abertas) |

## 6. Fases

Cada fase lista objetivo, origem, escopo, arquivos, dependências (detalhe em PC.5), riscos, critério verificável, testes e evidências. Toda fase visual lê DESIGN.md e ART_DIRECTION e atualiza o documento **antes** do código (AGENTS.md).

### 01-F0 — Auditoria da Rodada 1 em execução

- **Objetivo:** levar R1-1 a R1-9 a [O] ou descartá-los, e gravar a linha de base numérica de braços, juntas, empunhaduras, trajetórias e lâmina.
- **Origem:** R1-1 a R1-9; aprovação do autor (auditoria real antes de fechar a solução; portão de decisão).
- **Escopo:**
  - P18 em Q12; P6 tick a tick em EV; PA em guarda, golpe, defesa e finalização (como vítima e executor); IA20 em P6;
  - perfil transversal da lâmina (núcleo, cor, halo, contorno) na fonte reduzida × jogo, glow ligado e desligado, para cada configuração de PA;
  - **corpo duplicado em movimento:** em todo tick capturado (P6 × EV e IA20), registrar separadamente, pelo modo `ghost`: (1) o corpo neutro continua renderizado? (2) há duas instâncias visuais ativas? (3) o `DrawnBody` e o manequim são desenhados juntos? (4) há problema de ordem de desenho ou camada? A atribuição de causa e a correção são da 03-F11; a Rodada 1 confere esses quatro pontos nos seus próprios estados e cruza o resultado com a 03-F11a.
- **Sistemas:** ferramenta de inspeção (modos `sheet`, `overlay`, `live`, `finisher`, `compare`, `ghost`, `layers`).
- **Arquivos:** nenhum do jogo. Os resultados entram neste plano, numa seção nova "Resultados da Rodada 1"; as imagens ficam em `build/inspect/round1/`.
- **Dependências:** 03-F0 (a linha de base da 03-F0g é o "antes").
- **Riscos:** medir com a escala dupla ativa (por isso as medidas de braço se repetem na 01-F2b, depois da 03-F1).
- **Critério de conclusão:**
  - cada achado R1-1 a R1-9 marcado [O] ou rebaixado, com a evidência;
  - linha de base em JSON por personagem: espessura renderizada por segmento; distância da borda superior do braço à manga pintada; extensão além das juntas; saltos angulares (p50/p95/máx); viradas de cotovelo por minuto; distância mão-cabo por configuração de PA; |Δtronco| (p50/p95/máx); deslocamento ombro × corpo pintado;
  - proposta de limiares para a 01-F4, calibrados nessa linha de base: eventos discretos (viradas, cruzamentos) com meta zero; contínuos com meta ≤ linha de base;
  - as quatro respostas sobre corpo duplicado por personagem e estado;
  - **portão:** o autor aprova o relatório. Achados não reproduzidos saem do escopo das correções; o plano de correção (01-F1 a 01-F5) é confirmado ou ajustado pelas evidências; nenhuma arquitetura alternativa é aprovada aqui.
- **Testes:** nenhum novo na suíte; cada número vem de um comando da ferramenta registrado no relatório.
- **Evidência:** capturas "antes" de todos os itens.

### 01-F1a — Perfil anatômico, sem mudança visual

- **Objetivo:** criar o `FighterAnatomy` com valores que reproduzem o estado atual, e tirar a constante global de ombro do `ArmGeometry`.
- **Origem:** R1-2 [C]; seção 5.3.
- **Escopo:**
  - o recurso e os 18 perfis (a protagonista herda o do estilo);
  - `ArmGeometry` lê o ombro de reserva do perfil;
  - classificação de `body_type` de P18, revista pelo autor (portão);
  - conferir a preservação da referência pelo pipeline ([H] seção 5.3);
  - documentar em ART_DIRECTION a espessura por tipo físico e as juntas, antes do código.
- **Arquivos:** novo `presentation/fighters/fighter_anatomy.gd` e os `.tres` dos 18; `presentation/fighters/fighter_art.gd` e a referência em `assets/characters/*_drawn/art.tres` (ou `data/character_data.gd` e `data/characters/*/*.tres`, se o [H] falhar); `arm_geometry.gd`; `design/ART_DIRECTION.md`; `ARCHITECTURE.md`.
- **Dependências:** 01-F0 (portão aprovado). Não lê `WeaponData.hands`.
- **Riscos:** pipeline apagar a referência; mudança acidental de pixel.
- **Critério de conclusão:** capturas pixel a pixel idênticas antes e depois (P18 × Q12 e P6 × EV, modo `compare`); `tests/presentation/test_arm_pose.gd` passando sem alteração; nenhuma constante de ombro fora do perfil (busca); tipos físicos aprovados; PT definido.
- **Testes:** dados (todo personagem de P18 com perfil; tipos válidos); pipeline (a referência sobrevive a `run.py frames`, se ficar no `FighterArt`).

### 01-F1b — Perfil de pose da arma, sem mudança visual

- **Objetivo:** concentrar no `WeaponPoseProfile` os dados físicos de mão e cabo.
- **Origem:** seção 5.4; C2 nível 1.
- **Escopo:**
  - perfis de SINGLE (1 e 2 mãos), DUAL, LANCE e STAFF, com os valores atuais de `WeaponPose` e da família;
  - faixas permitidas por mão;
  - `WeaponPose` e `HiltView` leem o perfil, escolhido por `WeaponData.kind` e `WeaponData.hands`;
  - campos físicos movidos da família.
- **Arquivos:** novo `data/weapon_pose_profile.gd` e `data/weapon_poses/*.tres`; `presentation/fighters/weapon_pose.gd`, `hilt_view.gd`; `data/families/*.tres` (só os campos movidos); `data/motion_family.gd`; `ARCHITECTURE.md`.
- **Dependências:** 01-F1a; **02-F1a**. Verificação de entrada: o campo `WeaponData.hands` existe, o teste de equivalência `hands` × mãos da família da 02-F1a passa, e o ouro do personagem mostra só o campo novo (PC.5). Sem isso, a fase não começa.
- **Riscos:** mudar pixel sem querer; família com valor fora da faixa.
- **Critério de conclusão:** capturas pixel a pixel idênticas em PA × (guarda, golpe, defesa, finalização); `test_arm_pose.gd` e `test_blade_sync.gd` passando sem alteração; nenhuma coordenada física de mão ou cabo fora dos níveis 1 e 3 (busca; os alvos de pose são a exceção documentada); perfil escolhido por `WeaponData.kind` e `WeaponData.hands`, sem ler `MotionFamily.grip`. **A 01-F1 só é concluída quando a 01-F1a e a 01-F1b estiverem concluídas.**
- **Testes:** dados (toda combinação classe × mãos de P18 tem perfil; posição da família dentro da faixa).

### 01-F2a — Ombros pelas âncoras

- **Objetivo:** braço nascendo na manga pintada.
- **Origem:** R1-2, R1-3 [C]; C1.
- **Escopo:** `ArmGeometry.shoulder` usa a âncora C1 do quadro visível, convertida pela função do `DrawnBody` (C5); reserva do perfil quando o manequim aparece. Se a âncora pular mais de 1 px numa troca de quadro, aplicar uma suavização curta [H: medir antes].
- **Arquivos:** `presentation/fighters/arm_geometry.gd`, `drawn_body.gd` (só expor a função de conversão, se a 03-F3 não tiver exposto), `fighter_rig.gd`; `tests/presentation/test_arm_pose.gd`.
- **Dependências:** 01-F1a; 03-F1; 03-F3.
- **Riscos:** o alcance do IK muda (mãos deixam de alcançar o cabo; chaves autoradas das finalizações).
- **Critério de conclusão:**
  - raiz do braço × âncora ≤ 1 px renderizado em P18 × Q12 (headless) e em P6 × EV (captura);
  - borda superior do braço nunca acima da manga pintada (0 px) nos ticks capturados;
  - `test_arm_pose.gd` passando em cada tick de cada fase;
  - % de corpo desenhado coerente ≥ patamar (PC.4).
- **Testes:** apresentação ("ombro = âncora quando o quadro aparece; reserva quando não").

### 01-F2b — Espessura e juntas (pipeline dos braços)

- **Objetivo:** braço proporcional ao personagem, sem blocos empilhados nas juntas.
- **Origem:** R1-1, R1-2, R1-7 [C]+[M].
- **Escopo:**
  - trocar `fitted_part` por um ajuste que preserva a proporção da fonte e põe o membro na faixa de espessura alvo, não na textura inteira;
  - contorno e luz de forma como no corpo (ART_DIRECTION: dobra, costura, material);
  - peça gerada no tamanho renderizado (C5); extensão além da junta até 2 px;
  - reprocessar (não regenerar) em lotes: P6 primeiro, aprovação do autor, depois os outros doze;
  - **proibido:** reduzir a espessura por um fator global ou retocar o PNG à mão sem corrigir o `fitted_part`. A correção é na origem.
- **Arquivos:** `tools/art/pipeline/frames.py` (`fitted_part`, `arm_fits`, `ARM_COVERAGE`) e testes; `assets/characters/*_drawn/` (PNG de braço e mão, `art.tres`); `.tres` dos perfis (alvos medidos).
- **Dependências:** 01-F1a; 03-F1; 03-F3 (pipeline livre; nunca junto com 03-F5).
- **Riscos:** retoques manuais em `art/processed/` perdidos (conferir o relatório e `_time.jsonl` antes); custo de aprovação por lote.
- **Critério de conclusão** (por lote, P18 ao fim):
  - espessura renderizada = alvo do perfil ±1 px e = espessura da fonte reduzida ±1 px, medida no meio de cada segmento em Q12;
  - extensão além do cotovelo e do punho ≤ 2 px;
  - nenhum vão (0 px) na junta em todos os ângulos capturados de EV (P6) e de Q12 (P18);
  - textura a 1 texel = 1 px (C5);
  - o braço continua desenhado à mão: contorno presente, 3 tons por rampa ou 4 onde a luz pedir, aprovado no lote.
- **Testes:** pipeline (espessura, extensão e contorno por peça).
- **Evidência:** antes/depois por personagem, ao lado da fonte, em 720p e 1080p.

### 01-F2c — Comprimento dos membros

- **Objetivo:** comprimento aparente coerente com a fonte.
- **Escopo:** ajustar `dims` (`upper_arm`, `forearm`) só onde a medição da 01-F0 mostrar diferença em relação à fonte.
- **Arquivos:** `assets/characters/*_drawn/art.tres` (`dims`); pipeline, se o comprimento vier dele.
- **Dependências:** 01-F2b.
- **Critério de conclusão:** comprimento renderizado = fonte reduzida ±1 px nos ajustados; `test_arm_pose.gd` e `test_blade_sync.gd` passando; lista de ajustados registrada.

### 01-F3 — Empunhaduras

- **Objetivo:** mão fechada no cabo, sem separação, em todas as configurações de PA, com mão de trás e segunda lâmina coerentes.
- **Origem:** C2; seção 5.5.
- **Escopo:**
  - âncora de empunhadura na textura da mão, lida por `HiltView` e `WeaponPose`;
  - precedência dos quatro níveis (PC.3);
  - mão de trás no cabo nas empunhaduras de duas mãos e troca de camada (`FighterRig._set_back_arm_depth`) sem estalo;
  - casos de 5.5, inclusive os especiais;
  - chaves de pose das finalizações (`PoseKey.grip`, `off_hand`) conferidas com o ombro novo.
- **Arquivos:** `presentation/fighters/hilt_view.gd`, `weapon_pose.gd`, `fighter_rig.gd`, `loose_hilt.gd` (se o cabo solto precisar da âncora); `data/weapon_poses/*.tres`; perfis anatômicos (`grip_adjust`); pipeline das mãos, se a âncora vier dele.
- **Dependências:** 01-F1b, 01-F2a, 01-F2b.
- **Riscos:** guarda responsiva (`GuardTracker`) e finalizações com chaves autoradas; sincronia lâmina × hitbox (só apresentação, conferida por teste).
- **Critério de conclusão** (PA × EV e uma finalização por classe):
  - distância mão-cabo = 0 px (o eixo do cabo passa pelo texel de empunhadura, ±1 px) em todos os ticks capturados;
  - mão de trás sobre o cabo ±1 px nas empunhaduras ligadas;
  - nenhuma troca de camada fora do esperado durando mais de 1 quadro;
  - `test_blade_sync.gd` passando.
- **Testes:** apresentação (eixo do cabo × âncora da mão, por configuração de PA; precedência dos níveis; perfil ausente reprova).

### 01-F4 — Movimento nos estados

- **Objetivo:** braços naturais em movimento.
- **Origem:** relato do autor (movimento artificial); medidas da 01-F0.
- **Escopo:**
  - viradas de ramo do cotovelo (`TwoBoneIk`, preferências de cotovelo);
  - braço atravessando o corpo; braço subindo demais;
  - diferenças entre braço principal e secundário; trocas bruscas, incluindo o pulo da âncora na troca de quadro;
  - validação em guarda, caminhada, rápidos, fortes, sequências, defesas, parries, esquivas, recuperações e finalizações.
  - Ajustes só no grupo de braço do perfil de animação (`arm_reach`, `arm_extension`, `arm_fold_margin`, preferências de cotovelo) e no IK. A reorganização do `PoseSolver` é da 02-F6.
- **Arquivos:** `presentation/fighters/pose_solver.gd` (só preferências e parâmetros), `arm_geometry.gd`, `two_bone_ik.gd`, `data/families/*.tres` (grupo de braço).
- **Dependências:** 01-F3; 02-F2b (a suavização de pose não é editada em paralelo).
- **Riscos:** mudar silhuetas aprovadas (ART_DIRECTION: "as silhuetas aprovadas de cada personagem permanecem a referência").
- **Critério de conclusão** (P6 × EV, PT, PA; limiares aprovados no início da fase a partir da 01-F0):
  - zero viradas de cotovelo na guarda e na caminhada; nos golpes, só as previstas pela preparação;
  - p95 da velocidade angular do antebraço ≤ linha de base;
  - zero quadros com antebraço cruzando o tronco pintado fora das poses que pedem isso (estocadas, palma da Repulsão);
  - teste da silhueta em preto aprovado pelo autor em P6.
- **Testes:** `test_arm_pose.gd` estendido com as métricas determinísticas (viradas de ramo por tick); o resto pela ferramenta.

### 01-F5a — Camadas da lâmina

- **Objetivo:** perfil da lâmina fiel às fontes e em pixels inteiros.
- **Origem:** R1-8, R1-9 [C].
- **Escopo:**
  - núcleo pelo mesmo `layer_pixels` (inteiro e ímpar);
  - perfil por camada comparado à fonte reduzida, com glow ligado e desligado;
  - larguras por arma (Vespa fina; Bastião e Sombra Desperta grossas; Forja muito larga);
  - preservados: ignição, apagar, tremulação, flare, rastro, luz e reflexo da lâmina.
- **Arquivos:** `presentation/fighters/blade_view.gd`, `data/balance/effects_config.tres`, `design/VFX.md` (se a regra mudar).
- **Dependências:** 01-F0 (portão aprovado); nunca junto com 03-F4 ou 03-F5d (`blade_view.gd`).
- **Riscos:** a lâmina fina da Vespa perder leitura; 60 FPS na Web.
- **Critério de conclusão:**
  - toda camada com largura inteira e ímpar em pixels, em PA e em todos os ângulos capturados;
  - diferença por camada ≤ 1 px em relação à fonte reduzida em P6;
  - "núcleo, cor e primeiro degrau do halo somam pelo menos 5 pixels" (ART_DIRECTION) mantido;
  - 60 FPS no duelo mais pesado e na Web.
- **Testes:** unitário (`layer_pixels` em todas as camadas).

### 01-F5b — Cabo e conexão com a mão

- **Objetivo:** cabo proporcional e preso à mão.
- **Escopo:** proporção do `HiltPainter` × fonte; conexão cabo-mão; cabo pintado (`HiltView.use_painted`) × por código, decidido por personagem e trocado só com ganho demonstrado.
- **Arquivos:** `presentation/fighters/hilt_painter.gd`, `hilt_view.gd`, `data/hilts/hilt_catalog.tres`.
- **Dependências:** 01-F3.
- **Critério de conclusão:** comprimento e largura do cabo = fonte reduzida ±1 px em PA; sem vão entre cabo e mão em PA × EV; decisão por personagem registrada.

### 01-F6 — Portão do modelo corporal

- **Objetivo:** decidir, com evidência, se o caminho B corrigido basta.
- **Escopo:** reunir as métricas de 01-F2 a 01-F5 para P18, PT e PA. Reprovado = falha em algum critério depois de duas iterações. Para cada reprovação, propor a menor alternativa só para aquele caso (seção 5.1), com custo.
- **Dependências:** 01-F4, 01-F5a, 01-F5b; saída da E1 (representação única e zero sobras aprovadas).
- **Critério de conclusão:** relatório aprovado pelo autor, com lista de reprovações vazia ou plano pontual aprovado. Só então 02-F6, 02-F7 e 02-F8c podem começar.

## 7. Dependências

A ordem e o paralelismo valem como em PC.5, e os arquivos compartilhados como em PC.6. Resumo deste plano:

**03-F0 → 01-F0 (portão) → 01-F1a → 01-F1b (exige 02-F1a) ; (03-F1, 03-F3) → 01-F2a e 01-F2b → 01-F2c → 01-F3 → 01-F4 e 01-F5b → 01-F6 (portão). A 01-F5a corre depois do portão da 01-F0, fora da janela da 03-F4 e da 03-F5d.**

A 01-F1a pode começar antes do `WeaponData.hands` porque não o consome; a 01-F1b confere o campo antes de começar (PC.5, "Dependências entre planos e como verificar"); e a 01-F1 só fecha com as duas.

## 8. Arquivos e sistemas

| Sistema | Arquivos | Fases |
|---|---|---|
| Geometria dos braços | `presentation/fighters/arm_geometry.gd`, `two_bone_ik.gd` | 01-F1a, 01-F2a, 01-F4 |
| Perfis | `presentation/fighters/fighter_anatomy.gd` (novo), `data/weapon_pose_profile.gd` (novo), `data/weapon_poses/*.tres` (novo) | 01-F1a, 01-F1b |
| Rig e corpo desenhado | `presentation/fighters/fighter_rig.gd`, `drawn_body.gd`, `fighter_art.gd` | 01-F1a, 01-F2a, 01-F3 |
| Arma | `presentation/fighters/weapon_pose.gd`, `hilt_view.gd`, `hilt_painter.gd`, `loose_hilt.gd`, `data/hilts/hilt_catalog.tres` | 01-F1b, 01-F3, 01-F5b |
| Lâmina | `presentation/fighters/blade_view.gd`, `data/balance/effects_config.tres` | 01-F5a |
| Pose | `presentation/fighters/pose_solver.gd`, `data/families/*.tres`, `data/motion_family.gd` | 01-F1b, 01-F4 |
| Pipeline dos braços | `tools/art/pipeline/frames.py` e testes; `assets/characters/*_drawn/` | 01-F2b, 01-F2c |
| Testes | `tests/presentation/test_arm_pose.gd`, `test_blade_sync.gd`, `test_drawn_body.gd` | todas |
| Documentos | `design/ART_DIRECTION.md`, `design/VFX.md`, `ARCHITECTURE.md` | antes de cada fase visual |

## 9. Critérios de conclusão (resumo)

| Critério | Medida | Conjuntos | Onde |
|---|---|---|---|
| Ombro | raiz do braço × âncora ≤ 1 px; borda nunca acima da manga | P18 × Q12, P6 × EV | `overlay`, teste |
| Espessura | alvo ±1 px e fonte reduzida ±1 px | P18 × Q12 | ferramenta, pipeline |
| Juntas | extensão ≤ 2 px; vão 0 px | P18 × Q12, P6 × EV | ferramenta, pipeline |
| Empunhadura | mão-cabo 0 px (±1 px no eixo); mão de trás ±1 px | PA × EV | ferramenta, teste |
| Movimento | limiares da 01-F0 | P6 × EV, PT, PA | `live` |
| Lâmina | camadas inteiras e ímpares; ≤ 1 px da fonte por camada | PA | teste, ferramenta |
| Inalterado | `test_arm_pose.gd`, `test_blade_sync.gd`, suíte; matriz idêntica (nada aqui toca a simulação); 01-F1a e 01-F1b pixel a pixel | — | suíte |

## 10. Testes e validação

- **Suíte headless:** `test_arm_pose.gd` (todos os ticks de todas as fases, estendido com viradas de ramo na 01-F4); `test_blade_sync.gd`; dados dos perfis (01-F1a, 01-F1b); ombro × âncora (01-F2a); eixo do cabo × âncora da mão por configuração (01-F3); `layer_pixels` em todas as camadas (01-F5a).
- **Pipeline:** espessura, extensão e contorno por peça (01-F2b).
- **Captura:** antes/depois em condições equivalentes (mesmo SHA de referência, mesmas luzes, semente e telas); P6 × EV tick a tick; PA nos estados de C2; IA20 para as métricas de movimento.
- **Regressão:** suíte completa e matriz idêntica em todas as fases.
- **Telas:** 720p e 1080p em toda fase visual; Web na 01-F5a.
- **Cobertura progressiva:** P6 em todos os estados; os outros doze em Q12 e numa finalização. O que ficar de fora é registrado com o motivo.

## 11. Riscos e compatibilidade

| Risco | Fase | Mitigação |
|---|---|---|
| IK deixa de alcançar o cabo com o ombro novo | 01-F2a, 01-F3 | `test_arm_pose.gd` em todos os ticks; finalizações por classe capturadas |
| Retoque manual perdido no reprocessamento | 01-F2b | conferir relatório e `_time.jsonl`; lotes |
| Silhueta aprovada muda | 01-F4 | teste da silhueta; aprovação |
| Lâmina fina perde leitura | 01-F5a | comparação com a fonte; aprovação |
| Perfil anatômico duplicando dados de outro recurso | 01-F1 | C4 e busca no fechamento |

**Compatibilidade:** PC.7, em especial ids de personagens e trajes, valores de `WeaponData`, nearest, import sem perdas, imagens residuais e reflexos. Toda migração de dado de empunhadura é pixel a pixel idêntica no passo em que acontece (01-F1a, 01-F1b) e reversível por commit.

## 12. Itens excluídos e adiados

Valem PC.9. Especificamente: nada de substituir os braços do elenco por sprites articulados ou animação manual; nada de classe `HEAVY`; nada de campo de estilo de olho no perfil; nada de espessura uniforme para todos.

## 13. Decisões pendentes

Detalhe em PC.8. Afetam este plano: **D8** (escolhas artísticas que nenhuma fase deste plano altera: guarda alta de Bastião e Forja, lâmina vertical do Espelho) e **D9** (cobertura de quadros, que define o patamar da % de corpo desenhado coerente usada nos critérios). O relatório da Rodada 1 (01-F0), os tipos físicos da 01-F1a, os lotes de braços da 01-F2b e o 01-F6 são portões (PC.10), não decisões em aberto. Nenhuma arquitetura alternativa de braços está decidida.

## 14. Relação com os outros planos

| Plano | Recebe deste | Entrega a este |
|---|---|---|
| 03 | medidas de braço e trajetórias (01-F0); braços no tamanho renderizado (01-F2b); portão 01-F6 para a 03-F10 | ferramenta (03-F0); escala (03-F1); representação única e diagnóstico das cópias (03-F11); partes pintadas (03-F2); âncoras (03-F3) |
| 02 | C2 e `WeaponPoseProfile` (01-F1b, 01-F3) para 02-F4 e 02-F6; modelo de braço aprovado (01-F6) para 02-F6, 02-F7 e 02-F8c | `WeaponData.hands` (02-F1a); suavização de pose estável (02-F2b) antes da 01-F4 |

## 15. Resultados da Rodada 1

Auditoria 01-F0 (tasks 13 e 14), **aprovada pelo autor em 14/11/2026**. Código de jogo do SHA `7d81e47`, luz neutra, semente 7, escala dupla dos PS ativa. Cada número vem de um comando registrado em `build/inspect/round1/README.md`; JSON por personagem em `build/inspect/round1/arms/<id>.json`, resumo em `round1/arms/arms_neutral.md`, IA20 do P6 em `round1_live/`. Validação: Espelho e Guardião medidos duas vezes, iguais byte a byte; colunas do IA20 iguais à linha de base nos 6.

| # | Status | Evidência |
|---|---|---|
| R1-1 | **[O]** | espessura renderizada: braço 11 px e antebraço 7–10 px nos 12 de escala 1; Bastião 13,78/9,54 e Forja 13,52/10,4 (PS) |
| R1-2 | **[O]** | ponto mais alto do braço 3,5–7,6 px acima do ombro pintado (p50, os 18); braço 5,0–6,8 px além do cotovelo, antebraço ~5 px além do punho (Eco 1,5) |
| R1-3 | **[O]** | \|Δtronco\| p95 9,3–16,9° (máx. 35,4°); ombro vivo × ombro pintado p95 4,7–8,6 px (máx. 18) |
| R1-4 | **[O]** | B2 da 03-F11a: 22 323 ticks em P18 × EV |
| R1-5 | **[O], intencional** | B4 (1874 ticks) e B7 (Cidadela) separados na 03-F11a; preservar (C3) |
| R1-6 | **[O] nos PS** | ombro × pintado em guarda p50 1,9–3,8 px nos PS contra 0,4–1,0 px nos de escala 1; espessura fracionária nos 6 PS. `_turn_factor` não medido: segue para a 03-F1 |
| R1-7 | **parcial** | cor e linhas observadas na task 06 (ΔE por região, linhas dobradas); braço sem contorno não medido, permanece [C]+[M] na 01-F2b sem mudança |
| R1-8 | **[O]** | perfil da lâmina jogo × fonte reduzida diverge (núcleo do Guardião 1,79 × 3,89 px; Forja 3,19 × 6,11); `06_p18/measures` |
| R1-9 | **[O]** | núcleo medido ≈ 2 px (par) em boa parte do elenco (Ancião 2,25, Predestinado 2,23, Garça 2,08, Ceifador 2,01); Bastião 2,95, Forja 3,19 |

**Corpo duplicado nos estados da Rodada 1 (P6), cruzado com a 03-F11a:** (2), (3) e (4) zero; (1) é B1, de 53 (Vespa) a 292 (Forja) ticks em EV.

**Limiares aprovados para a 01-F4** (calibrados nesta linha de base):
- eventos discretos, meta zero: viradas do cotovelo (hoje 16–53 por minuto em EV na frente, 45–183 em IA20) e saltos angulares acima de 45° num tick (hoje 40–188 por personagem em EV);
- contínuos, meta ≤ linha de base do personagem: p95 do salto angular (braço e antebraço), \|Δtronco\| p95 e ombro × pintado p95.

**Plano de correção:** 01-F1 a 01-F5 confirmados; nenhum achado não reproduzido, nenhuma task retirada. Ajustes: na 01-F3, a distância mão-cabo pelo osso dá ~0 por construção (a mão da frente é posta no ponto de empunhadura), então o critério das empunhaduras passa a ser em pixels (mão pintada sobre o cabo); `_turn_factor` fica com a 03-F1. Nenhuma arquitetura alternativa aprovada aqui.

**Limites:** a mão de trás é medida contra o cabo principal (sem sentido em duas lâminas, blaster e mão livre); glow de tela não aparece em captura; cruzamentos de braços não medidos; o Predestinado Eclipse não entra.

**Perfil anatômico (01-F1a, task 30, 15/11/2026):** `FighterAnatomy` em `data/anatomy/<id>.tres` (18 perfis; Predestinado Eclipse aponta o do Predestinado; a protagonista herda pelo `duplicate()`), referenciado pelo `CharacterData.anatomy`, porque `run.py frames` regrava o `art.tres` derivado a partir do texto da arte base (`variant.write_variant`) e perde campo posto só no derivado. Tipo físico pela fonte (`shoulder_half` do pintor, tabela do §5.3): **magro** Ancião, Soberano, Garça, Vespa, Ceifador e Lince (10–10,5); **intermediário** Guardião, Predestinado, Coldre, Sombra, Espelho, Haste, Eco, Brasa e Corsária (11–12); **musculoso** Sombra Desperta (14); **robusto** Bastião (15,5) e Forja (15). **PT:** Garça, Guardião, Sombra Desperta e Bastião (o único musculoso; Guardião e Garça e Bastião também estão no P6). Revisão dos tipos pelo autor: seguir autorizado em 15/11/2026 sem pausa; a classificação fica aberta a ajuste.

**Portão do modelo corporal (01-F6, task 69, relatório de 15/11/2026; aprovado pelo autor em 18/11/2026 com as três recomendações abaixo).** Métricas de 01-F2 a 01-F5 no P18 (PT e PA contidos), luz neutra, semente 7. Base: Rodada 1 aprovada (`build/inspect/round1`, SHA `7d81e47`). Depois: EV dos braços no SHA `2526b55` (`62_after_b1`–`b4` para P6 ∪ PT ∪ PA, `69_arms_b1` para Ancião, Predestinado, Soberano e Eco; os rostos reprocessados nas tasks 67–68 não mexem em braço). Comandos: `python tools/inspect/run.py capture ids=<bloco> out=<execução> set=arms light=neutral seed=7` (em blocos, `build/capture_blocks.sh`) e `python build/t62_report.py round1 <execuções>` (tabela completa em `build/inspect/69_vs_round1.md`, JSON em `69_vs_round1.json`). O EV ganhou cenários depois da Rodada 1 (forte em sequência, investida), então contagens absolutas por personagem comparam roteiros um pouco diferentes.

| Fase | Critério | Resultado | Evidência |
|---|---|---|---|
| 01-F2a ombros (task 54) | raiz × âncora ≤ 1 px; manga nunca abaixo do braço; corpo coerente ≥ patamar | **passa**: teste headless no P18; ombro × pintado p95 cai de 4,7–8,6 px para 0,95–5,9 px nos 18; coerência 69,82 % ≥ 69,1 % | `test_visual_contract.gd`; `51_ghost_*` |
| 01-F2b espessura (tasks 55–57) | espessura = alvo ±1 px | **passa em 16 de 18**; **reprovados Ancião (antebraço 8 px) e Espelho (10 px)**, pela manga larga da fonte | `55_sample`, `57_arms_sheet.png` |
| 01-F2c comprimento (task 58) | = fonte ±1 px nos ajustados | **passa** (nenhum ajuste necessário) | `test_limb_lengths.py` |
| 01-F3 empunhaduras (tasks 59–60) | mão-cabo 0 px; mão de trás ±1 px; troca de camada ≤ 1 quadro | **passa**: mão × eixo ≤ 0,011 px no EV do PA; mão de trás ±1 px nos sete de duas mãos; zero trocas fora do previsto | `59_live`, `60_ghost`, `61_after_b*` |
| 01-F4 movimento (task 62, 2 iterações) | zero viradas na guarda e caminhada; nos golpes só as da preparação | **passa na guarda e caminhada** (zero); viradas por minuto caem em todos (frente 16–53 → 1,4–37); **sobram viradas fora de golpe na Sombra Desperta (13/15) e na Garça (6/4)** e na esquiva com giro (medida espelhada) | `62_report.md`, `69_vs_round1.md` |
| 01-F4 | zero saltos > 45° num tick | **reprovado nos 18** (30–207 por personagem; os golpes giram o braço mais que 45° por tick, e o ombro pintado salta na troca de quadro) | idem |
| 01-F4 | p95 do salto angular ≤ base | **reprovado no braço em 18 de 18** (+0,7 a +4,7°) e no antebraço em 16 de 18 (+0,2 a +2,6°; Garça e Soberano abaixo); causas: o ombro passou a seguir a âncora pintada, que salta na troca de quadro (task 54, sem suavização por decisão registrada), e a troca prevista da preparação ficou mais tarde (task 62) | idem |
| 01-F4 | Δtronco p95 e ombro × pintado p95 ≤ base | **passa nos 18** (Δtronco 9,3–16,9° → 5,9–12,2°) | idem |
| 01-F4 | zero antebraço cruzando o tronco | **passa** (zero antes e depois, medida pelas pontas do antebraço além das duas bordas do tronco) | idem |
| 01-F4 | silhueta em preto aprovada no P6 | **pendente** (portão da task 62; muda só a preparação de Guardião, Bastião, Forja e Garça) | `62_silhouette_sheet.png` |
| 01-F5a lâmina (task 31) | camadas inteiras e ímpares; ≤ 1 px da fonte | **passa** nas camadas; "≤ 1 px da fonte" substituído pelo mínimo de 5 px do ART_DIRECTION (registrado no VFX.md) | `31_*` |
| 01-F5b cabo (task 61) | comprimento e largura = fonte ±1 px; sem vão | **passa** | `61_sheet.png`, `test_hilt_proportions.gd` |

**Reprovações e menor alternativa por caso (§5.1; nenhuma arquitetura nova para o elenco, PC.9 item 2):**

1. **Antebraço largo do Ancião e do Espelho (01-F2b).** Menor alternativa: **B só no antebraço desses dois**, duas variantes por faixa de ângulo (manga caída e manga erguida), ou retoque pontual da fonte do antebraço (D1/D9 já preveem retoque em cópia). Custo: 4 desenhos novos (2 personagens × 2 faixas), escolha de variante no rig por ângulo do antebraço (1 task de código + teste), risco de piscar na troca de faixa. **Recomendação:** aceitar como característica do figurino (a manga do manto é larga na fonte aprovada) e não fazer nada; se o autor quiser corrigir, retoque da fonte do antebraço é mais barato que B.
2. **Saltos > 45° e p95 do braço (01-F4, os 18).** Não há alternativa pontual: a causa é a velocidade dos golpes procedurais e o salto do corpo desenhado inteiro na troca de quadro, e B ou D para todos está fora do escopo (PC.9 item 2). Alternativas dentro do caminho A, a decidir: (a) aceitar e rever o critério para "saltos > 45° fora dos golpes e das trocas de quadro" e "p95 ≤ base + 3°"; (b) uma task nova de suavização curta da âncora do ombro só nas trocas de quadro (contraria a decisão da task 54, que mediu o corpo inteiro saltando); (c) mais uma iteração do IK fora do limite de duas. **Recomendação: (a).**
3. **Viradas restantes da Sombra Desperta e da Garça fora de golpe (01-F4).** Menor alternativa: ajuste das dicas de cotovelo das famílias dessas duas (grupo de braço, sem B/D), numa task nova. Custo: 1 task, capturas EV dos dois. **Recomendação:** fazer junto com a revisão da silhueta (portão da 62).

**Verificação PC.5 "01-F6 → 02-F6, 02-F7, 02-F8c, 03-F10":** registrada; essas fases só começam depois da aprovação deste relatório (com a lista de reprovações aceita ou com o plano pontual aprovado).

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
