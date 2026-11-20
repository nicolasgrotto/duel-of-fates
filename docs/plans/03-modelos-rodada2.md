# Plano 03 — Composição visual, quadros, âncoras, rostos, pipeline e ferramenta de inspeção (Rodada 2)

> **Especificação de implementação, revisão final de 12/11/2026** (branch `1.2`, HEAD `5d5e2bb`). Base para gerar tasks; nada aqui foi implementado. Convenções, conjuntos de validação (P18, P6, PA, PS, Q12, EV, IA20), **contratos C1–C5**, métricas, sequência, arquivos compartilhados, proteções, decisões pendentes D1–D9, escopo excluído e portões ficam no **Programa comum** (PC.1 a PC.10), no fim, idêntico nos três planos. Este plano é dono da especificação dos contratos.
>
> **Origem:** auditoria somente leitura de 12/11/2026 (HEAD `34fec03`), sem alterar o repositório. As capturas, as pranchas e o script de captura (~300 linhas) ficaram numa pasta temporária fora do repositório e **não estão mais disponíveis**: a linha de base visual é refeita na 03-F0.

## 1. Objetivo

Ter, nos 18 personagens desenhados, **uma única representação corporal coerente** em todos os estados, sem peças duplicadas, na escala certa, com âncoras anatômicas por quadro, rostos fiéis às fontes (olhos, boca, pele sem Metal) e cores sem perda de matiz. Também entregar a ferramenta de inspeção que valida tudo isso e o padrão visual para personagens novos. Consistência aqui é qualidade, não uniformidade: cada personagem mantém o rosto, as proporções e as escolhas artísticas que já tem.

## 2. Contexto e problemas

O caminho B (corpo desenhado por pose, braços do rig; `design/ART_DIRECTION.md:26-31`) está integrado nos 18. A Rodada 2 avaliou rosto, padrão, ferramenta e composição, e encontrou defeitos de três naturezas: composição (peças do rig sobre o quadro, escala aplicada duas vezes, olho do Eclipse fora do lugar), pipeline (olhos apagados, Metal no rosto, `denoise` apagando traços) e render (shader sem matiz na sombra, luz lavando o rosto).

**Novo nesta revisão, por relato do autor:** em alguns movimentos, ataques e esquivas aparece uma **segunda representação do personagem atrás da animada, aparentemente na pose neutra**. É tratado separadamente das peças pintadas (seção 3.4, fase 03-F11), porque pode ter outra causa. Corrigir `painted_parts` não fecha esse problema automaticamente.

**Responsabilidade:**

| Este plano é dono de | Não assume (dono) |
|---|---|
| `BodyFrame`, `BodyFrameSet`, `DrawnBody` e a composição do `FighterRig` | anatomia dos braços, mãos, empunhaduras, lâmina e cabo (01) |
| representação corporal única, camadas, visibilidade, partes pintadas (C3) | regras de combate, dados de golpe, equilíbrio (02) |
| escala e espaço de render (C5); âncoras do quadro (C1) | estratégias de pose por arma, reações corporais (02) |
| pipeline dos quadros: rosto, olhos, pele, cabelo, slots, Metal | |
| paleta, materiais, shader e iluminação dos lutadores | |
| ferramenta de inspeção (`tools/inspect/`) e padrão visual de novos personagens | |

## 3. Diagnóstico e evidências

### 3.1 Rosto

| # | Defeito | Quem | Origem | Evidência |
|---|---|---|---|---|
| A1 | **Olho apagado pelo pipeline.** A fonte tem olho; `without_eyes` troca esses pixels pela cor vizinha (pele) | **Seis:** sem olho nenhum Guardião, Forja e Haste; só um traço escuro Garça e Bastião; Vespa com 1 px | Pipeline | [C] `tools/art/pipeline/frames.py:59-79`, chamado em `:150`. Roda quando a cabeça da arte original não tem olho emissivo (`base_has_eyes`); foi criado porque as fontes traziam 0–4 px de olho por quadro e o brilho piscava (ARCHITECTURE, corpo desenhado). Os prompts pediam `eyes #ffb22e` para todos (`art/source/guardian/prompts.md:187`), mas o âmbar é exclusivo do Eclipse (`content/CHARACTERS.md:385`). [O] pranchas de rosto passo a passo |
| A2 | **Olho ausente já na fonte e na identidade aprovada:** a mesma mancha em "7" nos cinco | Corsária, Lince, Ancião, Predestinado, Coldre | Arte (Codex), já no `idle_01` | [O] `idle_01` × `body_guard` |
| A3 | **Pele e cabelo com 2 tons.** O `denoise` apaga traços do mesmo slot (boca, sombra do nariz) | 17 de 18 (só o Guardião tem 3) | Paleta e pipeline | [C] `docs/art-briefs/_palettes.md:7`, `tools/art/pipeline/extract.py:347`. [O] o `denoise` altera 18–68 px no recorte da cabeça; a Vespa perde boca e queixo |
| A4 | **Pixel do slot Metal no rosto**, recolorido em cinza-azulado | 10 de 18 (Ancião em 7 dos 12 quadros) | Pipeline: Metal livre da penalidade de região | [C] `tools/art/pipeline/extract.py:25` (`REGION_FREE`). [O] contagem por quadro |
| A5 | **Rosto muda entre quadros:** olho aparece e some; olho do Eclipse varia de tamanho (Brasa 1–5 px; Ceifador 0–5, some nas esquivas) | Todos, em graus diferentes | Arte, sem normalização | [O] rosto nos 12 quadros |
| A6 | **Círculo dos olhos do Eclipse fora do olho pintado:** 0,1–1,3 px na guarda; 2,3–5,1 px no início do ataque; 4,4–6,4 px ao ser atingido; até 6,2 px na esquiva. Aparece um segundo olho flutuando à frente do rosto | Sombra, Brasa, Ceifador, Soberano | Composição: o círculo segue o osso do rig | [C] `presentation/fighters/fighter_rig.gd:607-612`, `blade_view.gd:120`. [O] captura por estado |
| A7 | **Círculo do Eclipse sobre a máscara pintada:** `shows_eyes` só olha a peça `mask` do rig | Sombra Desperta | Composição | [C] `fighter_rig.gd:611-612`. [O] |
| A8 | **Halo do círculo vira um disco marrom** em volta da fenda | Soberano | Composição | [O] |
| A9 | **Barba do rig desenhada sobre o rosto pintado** em 100% dos tiros; no Ancião, um retângulo branco sobre a boca | Forja, Ancião | Composição | [C] `body_frame_set.gd:8`, `fighter_rig.gd:154`. [O] diff de sobras |
| A10 | **Luz:** o ambiente do Refino corta o rosto à metade (L* 43→22; contraste 46→28). A luz da lâmina tinge o rosto inteiro (12–27 cores viram 66–131) | Todos | Render: o interior do quadro tem normal plana | [O] medição com máscara. [C] `tools/art/pipeline/frames.py:17` |
| A11 | **O shader tira a matiz da sombra** (cor = base × escalar). ΔE: Garça 18,9; Vespa 15,3; Ancião 9,7; Corsária 8,3 | Todos; também fora do rosto (acabamento do Predestinado, ΔE 35,9) | Render | [C] `presentation/fighters/fighter_material.gdshader:37` (`base * data.r * 2.0`), `tools/art/pipeline/palettes.py:33-41` |
| A12 | **Lâmina e halo sobre a cabeça na guarda** | Bastião, Forja | **Decisão artística**, não defeito (`design/ART_DIRECTION.md:162`; D8a) | [O] |
| A13 | **O olho do Eclipse nos quadros desenhados não é emissivo** (achado desta revisão). Pixels do slot Olhos com B = 0: Sombra 48, Brasa 47, Ceifador 50, Soberano 23 (12 quadros). Nas artes originais, os 4–6 px de olho têm B > 0. O brilho do Eclipse no corpo desenhado depende só do círculo do `BladeView`; tirar o círculo sem tornar o glifo emissivo apaga o olho nas arenas escuras | Sombra, Brasa, Ceifador, Soberano | Pipeline | [M] contagem de B > 0 e slot 7 em `assets/characters/*/**/*.png`; [C] o shader só emite onde B > 0, com a cor do slot 7 (`fighter_material.gdshader:37`) |
| A14 | **O slot Olhos é âmbar (`#ffb12e`) em todos os trajes dos 19 personagens**, inclusive os que não são do Eclipse. Preservar o olho no slot 7 sem mudar a cor daria olho âmbar, contra a decisão de olho escuro (H4). Nenhuma arte fora do Eclipse tem pixel emissivo, então o slot 7 hoje só serve aos olhos | todos | Dados | [M] `CostumeData.colors[7]` em `data/characters/*/*.tres`; contagem de B > 0 |

**Contagem de olhos.** `without_eyes` roda em 13 dos 18 (todos cuja arte original não tem olho emissivo): **6** têm olho na fonte e o perdem (A1); **5** não têm olho já na fonte (A2); **2** são mascarados (Eco, Espelho). Os 5 do Eclipse (Sombra, Sombra Desperta, Brasa, Ceifador, Soberano) passam por outro caminho; a Sombra Desperta não tem pixel de olho (máscara).

**Sistêmico ou pontual.** A1, A3, A4, A10, A11 e A13 são sistêmicos; A6–A9 são de composição em personagens específicos; só A2 e parte de A5 são de arte. Por isso **não se regeneram rostos em lote**, e a ordem é: composição e escala → olhos no pipeline → Metal → `denoise` → consistência → olho e halo do Eclipse → matiz → luz → retoque dos cinco rostos.

### 3.2 Identidade facial

| Personagem | Fonte | No jogo | Leitura |
|---|---|---|---|
| Guardião | olho, sobrancelha, nariz, boca | sem olho nem boca; o rosto antigo do rig (v1.1) lia melhor | perdeu expressão |
| Vespa | olho, boca | olho de 1 px, sem boca; cabelo de 2 tons sem mechas | média |
| Garça | olho e sobrancelha | traço de 2 px; coque forte | boa |
| Bastião | olho, rugas, mandíbula | traço sem íris; 12% maior; ombreiras e joelheiras do rig por cima | fraca |
| Forja | olho, sobrancelha, barba | sem olho; barba do rig por cima; lâmina sobre a cabeça (intencional) | fraca |
| Haste | olho | mancha de órbita; Metal em 3 quadros | fraca |
| Corsária, Lince, Predestinado, Coldre | mancha em "7", sem olho | igual à fonte | **mesmo molde de rosto**, só muda o cabelo |
| Ancião | mancha em "7" | barba do rig vira um bloco branco na boca; Metal em 7 dos 12 quadros | a mais fraca |
| Eco, Espelho | máscara e capuz | fiéis | boa (a identidade é a máscara) |
| Sombra, Brasa, Ceifador | olho do Eclipse 2×2 | lê bem na guarda; segundo olho flutua no ataque e ao ser atingido | boa, com defeito de composição |
| Soberano | vazio do capuz e fenda âmbar | fenda com disco de halo | boa |
| Sombra Desperta | máscara com fenda (fonte e identidade iguais) | brilho sobre a máscara; ombreiras do rig | conflito de identidade |

**Menos refinados:** Ancião, Corsária, Lince, Predestinado, Coldre; depois Guardião, Forja, Haste e Bastião.

### 3.3 Composição e escala

| # | Defeito | Quem | Evidência |
|---|---|---|---|
| K1 | **Peças pintadas não declaradas** aparecem em dobro: barba, ombreira, joelheira, capa, faixa, cachecol | barba: Forja, Ancião; ombreira e joelheira: Bastião, Sombra Desperta; capa: Sombra, Sombra Desperta, Espelho, Soberano; faixa: Brasa, Ceifador; cachecol: Garça | [C] `BodyFrameSet.parts` padrão sem essas peças (`body_frame_set.gd:8`); só tecidos listados em `parts` saem (`fighter_rig.gd:157`). [O] diff de sobras em 100% dos tiros para barba, ombreira, joelheira e capa. **Não confirmado** visualmente que cada capa está pintada nos quadros |
| K2 | **Acessórios de trajes alternativos** (gola, lenço, ombreira, capuz, capa) desenhados pelo rig sobre o quadro: legítimos (o quadro não os mostra) ou duplicados (já pintados) | quase todos os trajes alternativos | [C]; [H] caso a caso |
| K3 | **Escala aplicada duas vezes.** O manequim é exportado já na escala s, e o `DrawnBody`, filho do rig escalado, aplica s de novo | PS | [C] `fighter_rig.gd:78` (`scale = s`), `drawn_body.gd:19`, `tools/art/pipeline/rig_layout.gd:29`; o `FighterView` regrava `rig.scale.x` a cada quadro com s × giro (`fighter_view.gd:481`). [O] desenho ÷ rig na mesma pose: Bastião 1,12; Sombra Desperta 1,056; Forja 1,043 |
| K4 | **Reamostragem nearest:** a textura de H linhas aparece com round(H·s) linhas; linhas do rosto somem ou duplicam | PS | [O] alturas no jogo batem com ±1 px. [H] por simulação, o rosto muda em 28–100% das combinações; a validação linha a linha não fechou |
| K5 | **Ordem de desenho literal:** o `DrawnBody` fica em z 0 relativo; cabelo, barba, capuz e máscara em 7–11, por cima | todos | [C] `fighter_rig.gd:92-140` |
| K6 | **Ombro como constante global** | todos | [C] `presentation/fighters/arm_geometry.gd:3-4`. Correção na 01-F2a, com C1 |
| K7 | **Qualquer corte de membro esconde o corpo desenhado** até `restore`, inclusive corte de braço (os braços são peças do rig). No "Desarme e execução", a vítima volta ao manequim no meio da finalização | P18 | [C] `fighter_rig.gd:537` (`_drawn.blocked = true` em `sever`); efeito visual [H] |
| K8 | **A cópia do rig nas finalizações** (`FinisherPlayer._new_piece`, `finisher_player.gd:150-153`) é um `FighterRig` montado de novo: herda as regras de visibilidade, mas não o estado de corte nem o quadro do rig principal. As metades podem mostrar representações diferentes | finalizações com corte cinematográfico | [C]; [H] |

### 3.4 Segunda representação corporal (relato do autor, ainda não reproduzido)

**Sintoma relatado:** em alguns movimentos, ataques e esquivas, uma segunda figura do personagem aparece atrás da animada, aparentemente na pose neutra. Nenhuma captura da Rodada 2 isolou esse caso: a auditoria não rodou IA × IA nem cobriu fortes, técnicas, aéreos e disputas. Causas candidatas, cada uma com evidência e forma de confirmar (03-F11a):

| # | Candidata | Evidência | Como confirmar |
|---|---|---|---|
| B1 | **Quadro fora da pose.** `BodyFrameSet.nearest` procura primeiro na categoria do estado e, se nenhum quadro dela estiver dentro de `match_limit` (1,2 rad ponderado), procura em **todos** os 12 (`body_frame_set.gd:50-56`). Estados sem categoria (pulo, disputa, lançar poder, canalizar, preso, morto) procuram sempre em todos (`category_for`, `:36-48`). Os quadros de ataque vêm só da sequência de rápidos (`tools/art/pipeline/pose_export.gd:71`), então forte, forte de avanço, técnicas e aéreos usam quadros de rápido ou de guarda. Efeito possível: o corpo pintado fica numa pose quase neutra (`guard`) enquanto braços, lâmina, tecidos e acessórios seguem a pose viva | [C] caminho de código; [H] que seja o relato | registrar por tick o quadro, a categoria do estado, a categoria do quadro e a distância à chave |
| B2 | **Acessórios vivos sobre corpo pintado em outra pose.** Capa, ombreira, joelheira, faixa e cachecol do rig seguem a pose viva (K1); com o quadro em outra pose, formam uma segunda silhueta parcial | [C] | render separado de quadro × peças do rig |
| B3 | **Alternância quadro ↔ manequim.** Quando a distância cruza o limite, o corpo alterna entre o pintado (pose do quadro) e o manequim (pose viva); o tempo mínimo é 0,05 s (`min_hold_seconds`, 3 quadros) | [C]; [H] trocas rápidas lidas como fantasma | trocas por segundo e duração em IA20 |
| B4 | **Imagens residuais.** `Afterimages` guarda `sprite_snapshots()` (inclui o quadro desenhado) a cada 0,05 s em esquiva, esquiva segurada e avanço com corte, e desenha com o shader de silhueta, alfa 0,35, por 0,22 s (`presentation/fighters/afterimages.gd`; `fighter_view.gd:494-495`). A primeira captura da esquiva sai perto da guarda: é intencional, mas pode ler como corpo neutro | [C]; [H] leitura na tela | captura em 720p e 1080p com e sem o nó; conferir tinta e alfa |
| B5 | **Cópias de finalização** (K8) | [C] | modo `finisher` |
| B6 | **Outra instância de `FighterRig` visível no duelo** (`FighterPreview` e `StandingFighter` não deveriam estar na tela do duelo) | [H] | listar as instâncias na árvore por tick |
| B7 | **Reflexo no chão** (intencional, abaixo da linha do chão) | [C] | separar na captura |
| B8 | **Ordem de desenho ou camada.** O `DrawnBody` fica em z 0 dentro do rig; tecidos de trás em −20, membros de trás entre −12 e −8, e o antebraço e a mão de trás trocam de camada em execução (`FighterRig._set_back_arm_depth`); o reflexo guarda a lista de camadas em cache (`_layers`). Uma peça antiga pode ficar visível ou na frente na hora errada | [C] ordem literal (`fighter_rig.gd:92-140`); [H] que produza a figura extra | `z_index` e visibilidade de cada nó por tick; trocas de camada |

### 3.5 Limitações da Rodada 2

- A Rodada 1 nunca foi executada (é a 01-F0).
- Só o Refino, o traje padrão e a primeira cor de lâmina; nada na Cidadela.
- Captura nativa, sem glow de tela e sem a ampliação final; sem conferência em 720p, 1080p ou Web.
- O primeiro passe "neutro" ficou com o ambiente do Refino, porque o `PowerView` o reaplica a cada quadro (`presentation/effects/power_view.gd:256`); a luz neutra foi refeita, e esse passe virou "ambiente sem luz da lâmina".
- A posição das linhas que somem no rosto é simulação; em execução, só a altura total foi validada.
- Sem IA × IA, sem fortes, técnicas, aéreos ou disputas.
- Braços, mãos, protagonista, finalizações e reflexo não avaliados a fundo.
- Algumas esquivas da Garça e do Ceifador ficaram descentradas nos recortes.
- Não houve confirmação visual de que as capas estão pintadas nos quadros.

### 3.6 Reprodução até a ferramenta existir

Cena com script por caminho absoluto: `APPDATA=<pasta temporária> godot --path <repositório> <pasta temporária>/cap.tscn -- ids=... out=...`. Para a luz neutra, além do `CanvasModulate`, definir `screen._powers.base_ambient` como branco.

## 4. Escopo aprovado

Situação conforme a avaliação do autor de 12/11/2026 (PC.0). "Obrigatório" quer dizer correção com evidência, que não é melhoria cosmética opcional.

| Item | Situação | Prioridade |
|---|---|---|
| Ferramenta de inspeção e testes automatizados | aprovado pelo autor | obrigatório; primeira entrega |
| Escala dupla: regra única C5, com compensação no `DrawnBody`; nada reexportado nem regenerado; demais peças sob s auditadas | aprovado pelo autor | obrigatório, prioritário |
| Duplicação do corpo em movimento (03-F11), defeito próprio, tratado à parte das peças pintadas | aprovado pelo autor | obrigatório, prioritário |
| Peças pintadas com regra única de visibilidade (barba, ombreiras, joelheiras e demais), inclusive nas cópias de finalização | aprovado pelo autor | obrigatório, prioritário; tecidos dinâmicos por acessório (D8) |
| Âncoras por quadro: pescoço, olho, ombros (C1) | aprovado pelo autor | obrigatório, prioritário |
| Composição do olho do Eclipse (03-F4, 03-F5d) | aprovado pelo autor | obrigatório; halo do Soberano e máscara conforme D8 |
| Rodada 1 executada como 01-F0, com a ferramenta da 03-F0 | aprovado pelo autor | obrigatório, antes de qualquer correção do plano 01 |
| Olho escuro, não emissivo, fora do Eclipse; âmbar só no Eclipse; sem piscada; sem olho forçado em mascarados | aprovado (H4) | — |
| Correção dos olhos apagados pelo pipeline, de Metal na pele e do `denoise`, sem regenerar fontes | aprovado | depois da composição |
| Pele com 3 tons e rampa por slot no shader | **só o protótipo está autorizado**; nenhuma alteração em massa antes do portão D6 | risco médio a alto |
| Luz da lâmina no rosto | **pendente até a comparação em execução** (D7) | — |
| Cinco rostos sem olho | **pendente** (D1); recomendação, também do autor: retoque manual, um por vez | — |
| Regra da cabeça | **D2 respondida em 19/11/2026:** 14–16 px, Colosso até 19 (medição da task 88) | — |
| Capa, cachecol, faixa; halo do Soberano; efeito do Eclipse com máscara; guarda alta | **pendente** por item (D8); guarda alta mantida | — |
| Cobertura de quadros, se a 03-F11b reduzir a % de corpo desenhado coerente | **condicional** (D9) | — |

## 5. Arquitetura e contratos

### 5.1 Contratos

C1 (âncoras), C2 (empunhadura), C3 (composição, partes pintadas e representação única), C4 (quem guarda cada dado) e C5 (escala única) estão especificados em PC.3. Este plano implementa C1, C3 e C5; o plano 01 implementa C2; C4 vale para todos.

### 5.2 Mudanças de composição, sem refatoração grande

**Preservado:**
- caminho B; `SubViewport` nearest com snap e ampliação inteira;
- import sem perdas e sem mipmaps; G = slot/7 e B = emissão;
- `BodyFrameSet.fits`; escolha do quadro por categoria (`category_for`), histerese e `min_hold_seconds`, revistas só na 03-F11b se a causa B1 ou B3 se confirmar;
- imagens residuais e reflexo, que já leem os nós visíveis (`fighter_rig.gd:615-652`).

**Mudanças:**

1. **Escala única** (03-F1): o `DrawnBody` compensa s, e `_foot_shift` compara no mesmo espaço.
2. **Representação única** (03-F11): regra explícita de seleção de quadro e de troca com o manequim, conforme a causa confirmada.
3. **`BodyFrameSet.painted_parts`** (03-F2), gravado pelo pipeline, substitui `parts` + `baked_parts`, com regra única de visibilidade em todos os caminhos de C3.
4. **Âncoras no `BodyFrame`** (03-F3).
5. **Eclipse** (03-F4 e 03-F5d): círculo ancorado ao olho do quadro; depois, glifo fixo e emissivo e só o halo.
6. **Cortes e cópias** (03-F2d e 03-F3):
   - corte de braço deixa de bloquear o quadro;
   - corte de cabeça usa o plano de corte no pescoço (o mesmo `clip2` do corte da protagonista, `DrawnBody._cut_at_neck`) na âncora `neck`, em vez de bloquear [H];
   - corte de perna continua voltando ao manequim;
   - cópias recebem o estado do rig principal.

**Perfil anatômico:** é do plano 01 (`FighterAnatomy`), sem campo de estilo de olho (C4). O dicionário `dims` (16 chaves, 9 lidas em execução) continua com os comprimentos, sem migração.

### 5.3 Ferramenta de inspeção (`tools/inspect/`)

Primeira entrega do programa. Evolui o protótipo perdido da Rodada 2 (cena fora do jogo, duelo roteirizado, captura nativa) seguindo a organização de `tools/art/pipeline/` e `tools/web/`. Testes estruturais, capturas em execução, comparação de pixels e métricas ficam separados:

| Parte | Pasta | Roda em | Faz |
|---|---|---|---|
| Captura em execução | `tools/inspect/capture/` (cena e scripts GDScript) | Godot com janela, renderer Compatibility, por linha de comando | duelo roteirizado ou IA × IA; luzes; grade nativa e tela final (720p e 1080p, glow e ampliação) |
| Comparação de pixels | `tools/inspect/compare/` (Python, numpy e Pillow, como o pipeline) | offline | antes/depois, diff de sobras, ΔE por região, contagem de linhas, perfil transversal da lâmina |
| Métricas e relatórios | `tools/inspect/report/` (Python) | offline | JSON por execução, folhas PNG, resumo em Markdown |
| Testes estruturais | `tests/presentation/` (suíte Godot, headless) e `tools/inspect/tests/` (Python unittest) | headless | contratos de composição e de quadros, sem renderizar |

**Modos da captura:**

| Modo | Mostra |
|---|---|
| `sheet` | P18 lado a lado, por tipo físico, em Q12 e nos estados vivos, ×1/×4/×8 |
| `face` | rosto ampliado pela âncora |
| `overlay` | âncoras sobre os ossos vivos: ombros, cotovelos, mãos, cabo, olho, pontos de empunhadura |
| `layers` | `CanvasItem` visíveis com `z_index`; peças fora da lista permitida (C3) |
| `leftovers` | diff de sobras: esconde quadro e braços; o que sobra é peça duplicada. Desligar um nó por vez, só na execução da ferramenta, mostra a origem |
| `ghost` | duplicação corporal, por tick: (1) quadro exibido, categoria do estado, categoria do quadro, distância à chave; (2) peças do corpo do manequim visíveis junto com o quadro; (3) trocas quadro ↔ manequim e duração; (4) instâncias de `FighterRig` visíveis; (5) render separado de só quadro, só rig e só efeitos, para atribuir cada silhueta a um nó; (6) classificação de cada silhueta extra (C3); (7) ordem de desenho: `z_index` de cada nó visível e trocas de camada por tick. Cada tick responde separadamente: o corpo neutro está renderizado? há duas instâncias visuais ativas? quadro e manequim estão desenhados juntos? há problema de ordem ou camada? |
| `compare` | fonte reduzida \| template no jogo \| modelo no jogo; antes/depois pixel a pixel |
| `live` | IA20 em JSONL: quadro e distância, % de corpo desenhado e coerente, trocas por segundo, \|Δtronco\|, ombros, cotovelos (ramo do IK), mãos, cabo, sobras |
| `finisher` | finalizações como vítima e executor, incluindo as cópias do rig |
| `screen` | imagem final em 720p e 1080p; Web pelo `tools/web/web_drive.js` |

**Regras:**
- Saída só em `build/inspect/<execução>/`, fora do git. Nenhuma escrita em `assets/`, `art/processed/`, `data/` ou nos saves do autor: `SaveService.path` desviado e `Settings` só em memória, como em `tools/art/pipeline/pose_export.gd:51-53`.
- Luz neutra conforme PC.2.
- Sem as imagens-fonte (`art/source/**/*.png` só existe nesta máquina), a comparação com a fonte é pulada com aviso.
- **Linha de base:** capturada do commit anterior à 03-F1, com SHA registrado, e reproduzível por `git worktree` desse commit; as imagens não entram no git.
- **Headless não substitui captura.** Os testes headless conferem transformações, nós visíveis, texturas e geometria; a captura em execução é obrigatória no fechamento de toda fase visual.
- **Catraca:** cada verificação nasce com uma tabela de exceções conhecidas (os defeitos atuais) no próprio teste, e a suíte continua verde. A fase que corrige um defeito remove a exceção; defeito novo reprova.

### 5.4 Padrão visual para novos personagens

A régua são as fontes do Codex: grade uniforme (bloco de 14,6–18,7 px, IoU ≥ 0,85 contra o manequim), olho legível, nariz e queixo em degraus de um bloco, boca de um bloco escuro e contorno de um bloco.

| Item | Critério | Como medir | Dono |
|---|---|---|---|
| Escala | 1 texel = 1 px da grade, sem reamostragem | altura renderizada = altura da textura (±0) | 03 (C5) |
| Altura | em pé, 90–100 px; Colosso até 108 (medido na guarda: 85–108) | quadro `guard` | 03 |
| Cabeça | conforme D2 (recomendação: 14–16 px com cabelo) | topo ao queixo | 03 |
| Olho | 1×1 ou 2×1 px, ΔL* ≥ 25 contra a pele, não emissivo; no Eclipse, glifo fixo 2×1 emissivo | máscara do slot no rosto | 03 |
| Consistência do olho | mesma contagem em todos os quadros que mostram o rosto; ±1 px da âncora `eye` | teste automático | 03 |
| Pele e cabelo | conforme D6 (proposta: pele com 3 tons; cabelo com 3 tons acima de ~30 px de massa) | paleta | 03 |
| Rosto limpo | 0 px de Metal ou de Olhos no rosto sem declaração; boca ou queixo com ≥ 1 px escuro ou recorte no perfil | pipeline | 03 |
| Matiz | ΔE (paleta × renderizado) ≤ 3 na luz neutra; cenas com luz artística não usam esse limite | script da paleta | 03 |
| Proporção | espessura do braço pelo perfil anatômico (plano 01) | `overlay` | 01 |
| Ombro | âncora por quadro; braço nunca acima da manga; ombro vivo × âncora ≤ 1 px | `overlay` | 03 (âncora), 01 (braço) |
| Empunhadura | mão-cabo 0 px | ferramenta | 01 |
| Camadas | o que está pintado está em `painted_parts`; 0 sobras | `leftovers` | 03 |
| Representação | 0 ticks com duas representações em EV; % de corpo desenhado coerente ≥ patamar (D9) | `ghost`, `live` | 03 |

**Ombro a partir do sprite:** as âncoras do `poses.json` vêm da constante do `ArmGeometry` e não são anatômicas. O caminho viável é detectar a manga fechada no pipeline, com ajuste manual na ferramenta. Marcadores de cor na fonte do Codex não seriam confiáveis.

## 6. Fases

Cada fase lista objetivo, escopo, origem do requisito, arquivos, dependências (detalhe em PC.5), riscos, critério verificável, testes e evidências. Toda fase visual documenta a decisão antes do código (ART_DIRECTION, `docs/art-briefs/_palettes.md`, `docs/art-briefs/_lessons.md`; AGENTS.md).

### 03-F0 — Ferramenta de inspeção e linha de base

- **Objetivo:** a ferramenta da seção 5.3 e a linha de base "antes" de qualquer correção.
- **Origem:** diretriz do autor (ferramenta como primeira entrega); protótipo da Rodada 2 [O].
- **Entregas** (nesta ordem; cada uma é verificável sozinha):
  - **03-F0a, núcleo de captura:** `tools/inspect/capture/` com cena por linha de comando, saves desviados, luzes de PC.2, grade nativa, saída em `build/inspect/`. **Critério:** captura de um personagem em Q12 nas duas luzes, com hash do save do autor igual antes e depois.
  - **03-F0b, vistas:** `sheet`, `face`, `overlay`, `layers`, `screen`. **Critério:** folha P18 × Q12 e `screen` em 720p e 1080p geradas.
  - **03-F0c, comparação:** `compare`, `leftovers`, ΔE, linhas, perfil da lâmina (Python). **Critério:** `leftovers` acusa barba (Forja, Ancião), ombreira e joelheira (Bastião, Sombra Desperta) e capa; altura ≠ textura nos PS.
  - **03-F0d, métricas vivas:** `live` (IA20) e `finisher`. **Critério:** JSONL de IA20 para P6 e uma finalização por classe de arma capturada.
  - **03-F0e, detecção de duplicação corporal:** modo `ghost` completo (seção 5.3). **Critério:** em P18 × EV, tabela por tick com as seis informações do modo; um caso sintético (quadro e manequim ligados ao mesmo tempo só na execução da ferramenta) é detectado.
  - **03-F0f, testes estruturais com catraca:** peças fora da lista permitida, escala líquida do quadro pela transformação, Metal e olho nas texturas dos quadros, camadas do reflexo e das imagens residuais. **Critério:** suíte verde com as exceções atuais catalogadas.
  - **03-F0g, linha de base:** P18 × Q12 × duas luzes; P6 × EV; IA20 em P6; uma finalização por classe; `ghost` em P18 × EV. SHA registrado.
- **Arquivos:** `tools/inspect/**` (novo), `tests/presentation/test_visual_contract.gd` (novo), `tools/inspect/tests/` (novo), `ARCHITECTURE.md` (seção da ferramenta).
- **Riscos:** a ferramenta crescer além do necessário (entregar na ordem; nada fora da seção 5.3); captura exige janela e GPU; tempo de execução (oferecer subconjuntos por sigla).
- **Critério de conclusão:** a ferramenta reproduz A6, A9, K1, K3 e A4; o modo `ghost` roda em P18 × EV; nenhum arquivo do jogo alterado; saves do autor intactos.

### 03-F11 — Representação corporal única

- **Objetivo:** durante movimento, ataque, defesa e esquiva, uma única representação corporal coerente por personagem.
- **Origem:** relato do autor [O pelo autor; não reproduzido]; causas candidatas B1–B8 (seção 3.4); aprovado pelo autor como defeito prioritário próprio (PC.0).
- **03-F11a, diagnóstico** (sem mudar o jogo):
  - roda sobre o SHA da linha de base (03-F0g), por `git worktree`, para não medir uma base que a 03-F1 esteja mudando;
  - modo `ghost` em P18 × EV × duas luzes, e IA20 em P18;
  - quatro respostas separadas por personagem e estado, sem juntar numa só: (1) o corpo neutro continua sendo renderizado? (2) há duas instâncias visuais ativas? (3) o `DrawnBody` e o manequim estão sendo desenhados ao mesmo tempo? (4) há outro problema de ordem de desenho ou camada?;
  - cada ocorrência é atribuída a uma causa (B1–B8 ou nova), com captura e o nó responsável (identificado desligando um nó por vez, só na execução da ferramenta);
  - separar o que é intencional (B4, B7) do acidental;
  - comparar ataques, esquivas, defesas, movimentação e finalizações, e registrar em quais estados cada causa aparece;
  - se nenhuma ocorrência for reproduzida, registrar a cobertura e pedir ao autor o caso exato (personagem, traje, arena, golpe) antes de fechar;
  - se o autor apontar um caso que o modo `ghost` não detecta, **ampliar o modo** (nova informação por tick ou novo render separado) antes de fechar a fase.
  - **Critério:** tabela personagem × estado × causa, com contagem de ticks; nenhuma ocorrência sem causa atribuída; todo caso apontado pelo autor detectado pelo modo `ghost`.
- **03-F11b, correção pela causa confirmada:**
  - B1: regra explícita de seleção. Quadro só da categoria do estado; estado sem categoria segue um mapa explícito ou usa o manequim; limite de distância por categoria. Parâmetros definidos com os dados da 03-F11a.
  - B3: histerese e tempo mínimo de troca ajustados.
  - B4: se as imagens residuais lerem como corpo, ajustar tinta e alfa dentro do VFX.md, documentando antes (decisão visual).
  - B6: remover a instância.
  - B2 e B5: correção na 03-F2.
  - A métrica "% corpo desenhado coerente" (PC.4) passa a valer; se cair abaixo da linha de base, decisão D9.
- **Arquivos:** `presentation/fighters/body_frame_set.gd`, `drawn_body.gd`, `fighter_rig.gd`; `afterimages.gd` só se B4; `tests/presentation/test_drawn_body.gd`; `design/VFX.md` se B4; `ARCHITECTURE.md`.
- **Dependências:** 03-F11a (causas atribuídas); 03-F1 (mesmo arquivo); D9 se a cobertura cair.
- **Riscos:** menos quadro desenhado em tela (mais manequim); mudar a escolha de quadro muda capturas aprovadas nos lotes 35–45.
- **Critério de conclusão** (P18 × EV, IA20):
  - zero ticks com peça do corpo do manequim visível junto com o quadro;
  - zero ticks com quadro fora da regra de seleção;
  - trocas por segundo ≤ linha de base;
  - imagens residuais e reflexo presentes e classificados como intencionais;
  - % de corpo desenhado coerente ≥ patamar aprovado (D9 se necessário);
  - matriz idêntica.
  - A correção das peças pintadas (03-F2) não fecha esta fase: barba, ombreiras e peças do traje corrigidas não provam que o corpo neutro sumiu. A ausência total de duplicação (inclusive B2 e B5) é verificada na saída da E1, com as duas fases concluídas.
- **Testes:** headless. Para cada personagem e cada estado vivo roteirizado (`ScriptedController`), o quadro exibido obedece à regra; `DrawnBody` visível implica nenhuma peça substituída visível; nenhuma instância extra de `FighterRig` no duelo.
- **Evidência:** `ghost` antes/depois em P18 × EV; vídeo-folha (sequência de quadros) dos casos atribuídos.

### 03-F1 — Escala única

- **Objetivo:** aplicar C5 ao corpo desenhado e mapear as outras peças sob escala não inteira.
- **Origem:** K3 e K4 [C]+[O].
- **Escopo:**
  - `DrawnBody` com texel = 1 px da grade, compensando s;
  - `_foot_shift` e `foot_drop` no mesmo espaço;
  - corte do pescoço e reflexo coerentes;
  - auditoria das demais peças sob s, com destino por peça (C3, 01-F2b, reprocessar ou aceitar);
  - protagonista sobre corpo de estilo com s ≠ 1 (Garça 0,98 no estilo Voo).
- **Arquivos:** `presentation/fighters/drawn_body.gd`, `fighter_rig.gd`, `tests/presentation/test_drawn_body.gd`, `ARCHITECTURE.md`.
- **Dependências:** 03-F0.
- **Riscos:** pés e emenda do ombro; protagonista; reflexo.
- **Critério de conclusão:**
  - altura e largura renderizadas de cada quadro = textura (±0) em P18 × Q12 (headless, pela transformação global) e por captura nos PS;
  - pés a ±1 px dos tornozelos vivos;
  - os 12 personagens com s = 1 pixel a pixel idênticos;
  - matriz idêntica;
  - lista de peças sob s com destino aprovado.
- **Testes:** `test_drawn_body.gd` (escala líquida; pés).
- **Evidência:** PS antes/depois, rosto ×8, em 720p, 1080p e Web.

### 03-F2 — Partes pintadas, cortes e cópias

- **Objetivo:** C3 em todas as representações do lutador.
- **Origem:** K1, K2, K7, K8 [C]+[O]; diretriz do autor (cópias de finalização, acessórios dinâmicos).
- **03-F2a, mecanismo:** `painted_parts` = `parts` ∪ `baked_parts` de hoje, um para um, com a regra única recalculada em todos os caminhos de C3. **Critério:** pixel a pixel idêntico em P18 × Q12 e nas finalizações da linha de base.
- **03-F2b, peças estáticas:** barba (Forja, Ancião), ombreira e joelheira (Bastião, Sombra Desperta) e acessórios de trajes alternativos (gola, lenço, ombreira, capuz, placa). Declara-se pintado só o que o quadro mostra; acessório legítimo de traje alternativo continua (K2). **Critério:** 0 sobras dessas peças em P18 × Q12 × todos os trajes; acessórios legítimos presentes.
- **03-F2c, tecidos** (D8c, por acessório): capa (Sombra, Sombra Desperta, Espelho, Soberano), faixa (Brasa, Ceifador), cachecol (Garça). Primeiro confirmar se o tecido está pintado nos quadros; depois comparar lado a lado três opções (esconder; ponta dinâmica abaixo da parte pintada; manter); o autor decide por acessório. **Critério:** a opção aprovada aplicada a cada acessório; balanço do tecido visível onde a opção o mantém.
- **03-F2d, cortes e cópias:** corte de braço não bloqueia o quadro; as cópias do `FinisherPlayer` recebem o estado de C3. **Critério:** em uma finalização por classe de arma e nas genéricas (cintura, vertical, diagonal, X), vítima e metades com a mesma representação em todos os quadros; aprovação visual.
- **Arquivos:** `presentation/fighters/body_frame_set.gd`, `fighter_rig.gd`, `drawn_body.gd`, `finisher_player.gd`, `cloth_strip.gd` (só para desenhar a ponta); `tools/art/pipeline/frames.py` e testes; manifestos de origem; `assets/characters/*_drawn/body_frames.tres`; `tests/presentation/test_drawn_body.gd`, `test_finisher_presentation.gd`; `ARCHITECTURE.md`; `design/ART_DIRECTION.md` (regra dos acessórios).
- **Dependências:** 03-F11b; diagnóstico das cópias na 03-F11a; D8 para 03-F2c.
- **Riscos:** perder o balanço de tecido pedido no ART_DIRECTION; trajes alternativos; capa e capuz temporários da introdução; listas de camadas em cache do reflexo (`_layers.clear()`).
- **Critério de conclusão:** 0 sobras em P18 × EV × trajes com composição especial; imagens residuais e reflexo presentes e sem peças escondidas; matriz idêntica. Esta fase não encerra a duplicação do corpo, que é critério da 03-F11b.
- **Testes:** `test_drawn_body.gd` (regra única em cada caminho de C3, `fits`, traje alternativo, corte de braço); `test_finisher_presentation.gd` (estado das cópias); pipeline (`painted_parts` gravado).

### 03-F3 — Âncoras do quadro

- **Objetivo:** C1 nos 216 quadros, com o corte do pescoço apoiado nele.
- **Origem:** K6 [C]; seção 5.4.
- **Escopo:** campos no `BodyFrame`; detecção no pipeline; arquivo de correções manuais; edição na ferramenta; consumo no corte do pescoço (protagonista e corte de cabeça nas finalizações, que deixa de bloquear o quadro). O formato de C1 é aprovado no primeiro passo.
- **Arquivos:** `presentation/fighters/body_frame.gd`, `drawn_body.gd`, `fighter_rig.gd` (`sever` da cabeça); `tools/art/pipeline/frames.py` (ou módulo próprio de âncoras) e testes; `art/source/<id>/pilot_b/anchors.json`; `assets/characters/*_drawn/body_frames.tres`; `tools/inspect/`; `ARCHITECTURE.md`.
- **Dependências:** 03-F2 (mesmos arquivos); 03-F1 (C5).
- **Riscos:** detecção da manga pouco confiável em mangas largas e capas [H]; olho ausente na saída (por isso a detecção usa a fonte); correção manual perdida (por isso o arquivo versionado).
- **Critério de conclusão:**
  - os quatro pontos em P18 × Q12, com `eye_visible` coerente;
  - validação automática sem exceção;
  - revisão visual dos 216 na ferramenta, com correções salvas;
  - corte do pescoço da protagonista na âncora sem diferença visível (capturas nos quatro estilos);
  - corte de cabeça nas finalizações mantém o corpo desenhado [H, confirmar por captura].
- **Testes:** dados (âncoras presentes e válidas); pipeline (correções manuais aplicadas e preservadas); apresentação (conversão âncora → rig).

### 03-F4 — Círculo do Eclipse ancorado e máscaras

- **Objetivo:** acabar com o segundo olho flutuante e com o efeito sobre a máscara.
- **Origem:** A6, A7, A8 [C]+[O]; D8b e D8d.
- **Escopo:**
  - com o quadro visível, o círculo (núcleo e halo) fica centrado na âncora `eye` do quadro;
  - sem efeito quando o quadro está mascarado (`eye_visible` falso ou máscara pintada; Sombra Desperta);
  - Soberano conforme D8b;
  - com o manequim, comportamento atual; o Predestinado Eclipse (sem quadros) também continua como está.
  - O halo sozinho, sem o núcleo, só entra na 03-F5d, quando o glifo pintado for emissivo (A13).
- **Arquivos:** `presentation/fighters/fighter_rig.gd` (`eye_position`, `shows_eyes`), `blade_view.gd`, `fighter_view.gd`; `design/VFX.md` se a regra mudar.
- **Dependências:** 03-F3; D8b e D8d.
- **Critério de conclusão:**
  - centro do círculo = âncora convertida (headless, ±0,5 px);
  - em captura, centro × olho pintado ≤ 1 px em todos os ticks de Sombra, Brasa, Ceifador e Soberano em EV;
  - nenhum efeito sobre a máscara da Sombra Desperta;
  - Soberano conforme D8b, aprovado.

### 03-F5 — Pipeline do rosto

- **Objetivo:** recuperar os olhos das fontes e limpar o rosto, sem regenerar fontes.
- **Origem:** A1, A3, A4, A5, A13, A14 [C]+[O]/[M]; H4 aprovado.
- **03-F5a, olhos preservados** (os seis de A1):
  - parar de apagar os olhos; guardar como olho escuro e não emissivo;
  - codificação recomendada: slot Olhos com B = 0 e a cor do slot 7 escura nos trajes de quem não é do Eclipse. Seguro porque fora do Eclipse nenhuma arte usa B > 0 (A14). Alternativa: tom mais escuro do slot de pele ou de cabelo, sem mexer nos trajes, mas o contraste cai em pele escura;
  - antes de mudar a cor do slot 7, conferir o uso dele nos sprites da vista superior (`presentation/infiltration/infiltration_look.gd` via `PaletteBake`), no Arsenal (`screens/story/story_arsenal.gd`) e na protagonista [H];
  - documentar em `_palettes.md` antes do código.
- **03-F5b, classificação de região:** Metal fora da pele (`REGION_FREE`), salvo declaração (máscara metálica, prótese); erro de slot conhecido (botas da Vespa no Cabelo).
- **03-F5c, `denoise`:** não apagar boca, nariz e queixo (proteger tons escuros do slot de pele na cabeça).
- **03-F5d, consistência e Eclipse:**
  - mesma contagem de pixels de olho entre quadros, ±1 px da âncora;
  - glifo fixo 2×1 **emissivo** (B > 0) no Eclipse;
  - o `BladeView` passa a desenhar só o halo onde o quadro tem o glifo pintado.
- **03-F5e, reprocessamento:** `run.py frames` nos 18, em lotes (P6 primeiro), com aprovação por lote.
- **Arquivos:** `tools/art/pipeline/frames.py` (`without_eyes`, `base_has_eyes`), `extract.py` (`REGION_FREE`, `denoise`, `quantize_by_region`) e testes; `docs/art-briefs/_palettes.md`, `_lessons.md`; trajes em `data/characters/*/*.tres` (cor do slot 7); `presentation/fighters/blade_view.gd` (03-F5d); `assets/characters/*_drawn/`.
- **Dependências:** 03-F2b (barba fora do rosto para medir); 03-F3 (âncora do olho); 03-F4 (círculo ancorado); pipeline livre.
- **Riscos:** retoques manuais em `art/processed/` perdidos ao reprocessar (conferir o relatório do pipeline e `_time.jsonl` antes); contraste em pele escura; slot 7 usado fora do duelo.
- **Critério de conclusão:**
  - nos seis de A1: olho em todos os quadros que mostram o rosto, mesma contagem entre quadros, ±1 px da âncora, ΔL* ≥ 25 contra a pele, não emissivo;
  - nos quatro do Eclipse com olho: glifo 2×1 emissivo em todos os quadros com rosto, halo × glifo ≤ 1 px em EV, olho legível na Cidadela;
  - 0 px de Metal na pele em P18 sem declaração;
  - boca ou queixo com ≥ 1 px escuro onde a fonte reduzida tem;
  - fora da cabeça, 0 px alterados em relação à saída anterior (diff com máscara);
  - Eco, Espelho, Sombra Desperta e os cinco de A2 sem olho novo;
  - folha antes/depois aprovada por lote.
- **Testes:** pipeline (olho preservado e escuro; Metal fora da pele; `denoise` preserva traços; contagem estável; glifo do Eclipse emissivo).

### 03-F6 e 03-F7 — Paleta e rampa: protótipo, portão e expansão

- **Objetivo:** devolver a matiz das sombras e dar volume à pele e ao cabelo, sem quebrar trajes, Operações nem Arsenal.
- **Origem:** A3 e A11 [C]+[O]; D6 pendente.
- **Autorização:** só o protótipo (03-F6a, 03-F7a). Nenhuma alteração em massa de trajes ou do shader antes do portão D6.
- **Subconjunto do protótipo:** Garça (ΔE 18,9), Vespa (15,3), Ancião (9,7; barba e cabelo claros), Predestinado (acabamento 35,9; 5 trajes), Sombra (Eclipse e capa) e a protagonista (5 tons de pele), mais os sprites de vista superior desses personagens e a tela do Arsenal.
- **03-F6a, protótipo de paleta:** `_palettes.md` com a proposta de 17–18 cores (pele de 3 tons; cabelo de 3 tons acima de ~30 px de massa), aplicada só ao subconjunto, em ramo descartável dos dados.
- **03-F7a, protótipo de rampa:** o shader lê uma rampa por slot (sombra, base, luz) em vez de base × escalar, só no subconjunto. O `PaletteBake` acompanha a mesma regra. Formato compatível: campo novo no traje com fallback, de modo que traje sem rampa renderiza exatamente como hoje; o uniform `palette[8]` cresce sem mudar o canal G. Junto, os protótipos (b) e (c) da D7.
- **Portão D6:**
  - comparação antes/depois em luz neutra, Refino e Cidadela;
  - ΔE ≤ 3 na luz neutra, onde aplicável (não substitui a inspeção visual);
  - G = slot/7 inalterado (teste);
  - `PaletteBake` × shader na mesma cor;
  - Operações e Arsenal sem diferença não aprovada;
  - todos os trajes do subconjunto conferidos;
  - aprovação visual.
  - **Se o protótipo não convencer, a expansão para e a alternativa é revista.**
- **03-F6b, expansão da paleta:** todos os trajes de P18 e do Predestinado Eclipse.
- **03-F7b, expansão da rampa:** todos os trajes; prótese, carvão, raio-X, flash e planos de corte idênticos.
- **Arquivos:** `docs/art-briefs/_palettes.md`, `tools/art/pipeline/palettes.py`, `extract.py`; `data/costume_data.gd` (campo da rampa); trajes em `data/characters/*/*.tres`; `presentation/fighters/fighter_material.gdshader`, `fighter_rig.gd` (`_body_material`), `palette_bake.gd`; `assets/characters/*_drawn/`; `design/ART_DIRECTION.md` (Paleta).
- **Dependências:** 03-F5; D6 entre "a" e "b".
- **Riscos:** médio a alto; desempenho na Web; divergência entre shader e `PaletteBake`; efeitos que dependem do shader.
- **Critério de conclusão (b):**
  - ΔE ≤ 3 na luz neutra em todos os slots de todos os trajes (hoje: Garça 18,9, Vespa 15,3, Ancião 9,7, Corsária 8,3, acabamento do Predestinado 35,9);
  - efeitos do shader idênticos em captura;
  - 60 FPS no duelo mais pesado e na Web;
  - folha de trajes aprovada.
  - **Rollback:** remover o campo da rampa volta ao render atual.
- **Testes:** `PaletteBake` × shader (unitário, amostrando a rampa); dados (todo traje com rampa válida ou vazia); G inalterado.

### 03-F8 — Cinco rostos sem olho (arte)

- **Objetivo:** olho legível em Corsária, Lince, Ancião, Predestinado e Coldre, sem molde único.
- **Origem:** A2 [O]; D1 pendente.
- **Escopo:** pelo método aprovado em D1 (recomendação: retoque manual); um rosto por entrega; fontes originais nunca sobrescritas (trabalhar em cópias); identidade de cada um preservada.
- **Arquivos:** `art/source/<id>/` (cópias), pipeline, `assets/characters/*_drawn/`, `ASSETS.md` se houver imagem nova.
- **Dependências:** 03-F5; D1; 03-F6b concluída ou D6 recusada (retocar antes de mudar a paleta da pele obrigaria a retocar de novo).
- **Critério de conclusão:** aprovação do autor por rosto; os critérios de olho da 03-F5 passam; os cinco continuam distinguíveis entre si no `face` (lado a lado).

### 03-F9 — Luz no rosto

- **Objetivo:** manter "a lâmina iluminando rostos" sem apagar o rosto.
- **Origem:** A10 [O]; D7 pendente.
- **Escopo:** a alternativa aprovada em D7; o ambiente da arena é validado à parte (Refino e Cidadela).
- **Arquivos:** `presentation/fighters/fighter_material.gdshader`, luz em `data/balance/effects_config.tres`, `tools/art/pipeline/frames.py` (só se D7d), `design/ART_DIRECTION.md` (Luz).
- **Dependências:** D7; 03-F7b concluída ou D6 recusada.
- **Critério de conclusão:** com uma lâmina perto, olho e boca distinguíveis (ΔL* olho × pele ≥ 25 na luz da arena) [H nos limiares]; número de cores do rosto abaixo de um teto acordado; aprovação jogando nas duas arenas.

### 03-F10 — Padrão visual para novos personagens

- **Objetivo:** tornar a seção 5.4 a regra de entrada de personagem novo.
- **Escopo:** atualizar ART_DIRECTION, `_palettes.md` e `_style-base.md`; a ferramenta vira portão de entrega; regra da cabeça conforme D2.
- **Medição de confirmação da D2** (primeiro passo da fase): altura do topo do cabelo à âncora `neck` (03-F3), no quadro `guard`, nos rostos descobertos de P18 (sem capuz nem máscara). Se todos ficarem em 14–16 px ±1 px, a direção do autor (14–16 px) entra no ART_DIRECTION; se não, o resultado volta ao autor com a faixa medida como alternativa, e a regra não muda antes da resposta.
- **Arquivos:** `design/ART_DIRECTION.md`, `docs/art-briefs/_palettes.md`, `docs/art-briefs/_style-base.md`, `tools/inspect/`.
- **Dependências:** 03-F3 (âncora `neck` para a medição), 03-F5, 03-F9, 01-F6; D2 respondida depois da medição.
- **Critério de conclusão:** medição da D2 registrada e respondida pelo autor; um personagem existente passa em todos os itens da seção 5.4 pela ferramenta, com relatório; documentos atualizados.

## 7. Dependências

A ordem e o paralelismo valem como em PC.5, e os arquivos compartilhados como em PC.6. Resumo deste plano:

**03-F0 → 03-F11a e 03-F1 (em paralelo; a 03-F11a roda sobre o SHA da linha de base) → 03-F11b → 03-F2 → 03-F3 → 03-F4 → 03-F5 → 03-F6a → 03-F7a → portão D6 → 03-F6b → 03-F7b → 03-F9; 03-F8 depois de 03-F5 e D6; 03-F10 por último.**

Recebe do plano 01 a origem das cópias e as medidas de braço (01-F0) e o portão 01-F6 (para a 03-F10). Entrega ao plano 01 C1 (03-F3) e C5 (03-F1), e ao plano 02 C3 (03-F2d, para a 02-F3) e a composição estável (para 02-F6 e 02-F7).

## 8. Arquivos e sistemas

| Sistema | Arquivos | Fases |
|---|---|---|
| Ferramenta | `tools/inspect/**`, `tests/presentation/test_visual_contract.gd`, `tools/inspect/tests/` | 03-F0, 03-F3, 03-F11a |
| Corpo desenhado | `presentation/fighters/drawn_body.gd`, `body_frame_set.gd`, `body_frame.gd` | 03-F1, 03-F11b, 03-F2, 03-F3 |
| Rig | `presentation/fighters/fighter_rig.gd`, `cloth_strip.gd` | 03-F1, 03-F11b, 03-F2, 03-F3, 03-F4 |
| Finalizações | `presentation/fighters/finisher_player.gd` | 03-F2d |
| Efeitos | `presentation/fighters/afterimages.gd`, `blade_view.gd` | 03-F11b (se B4), 03-F4, 03-F5d |
| Pipeline | `tools/art/pipeline/frames.py`, `extract.py`, `palettes.py`, testes; `art/source/<id>/pilot_b/anchors.json` | 03-F2, 03-F3, 03-F5, 03-F6, 03-F8 |
| Arte gerada | `assets/characters/*_drawn/` | 03-F2, 03-F3, 03-F5, 03-F6, 03-F8 |
| Dados de traje | `data/costume_data.gd`, trajes em `data/characters/*/*.tres` | 03-F5a, 03-F6, 03-F7 |
| Render | `presentation/fighters/fighter_material.gdshader`, `palette_bake.gd` | 03-F7, 03-F9 |
| Documentos | `design/ART_DIRECTION.md`, `design/VFX.md`, `docs/art-briefs/_palettes.md`, `_lessons.md`, `_style-base.md`, `ARCHITECTURE.md` | antes de cada fase visual |

## 9. Critérios de conclusão (resumo)

| Fase | Critério principal | Inalterado |
|---|---|---|
| 03-F0 | reproduz A4, A6, A9, K1, K3; `ghost` em P18 × EV | nenhum arquivo do jogo; saves |
| 03-F11 | causas atribuídas; zero quadro e manequim juntos; seleção pela regra; trocas ≤ base | matriz; efeitos intencionais |
| 03-F1 | altura = textura (±0) em P18 × Q12; pés ±1 px | s = 1 pixel a pixel; matriz |
| 03-F2 | 0 sobras; vítima e cópias na mesma representação | imagens residuais, reflexo; matriz |
| 03-F3 | 4 âncoras em 216 quadros, validadas e revistas | corte da protagonista |
| 03-F4 | círculo ±0,5 px da âncora; ≤ 1 px do olho pintado; sem efeito em máscara | manequim e Predestinado Eclipse |
| 03-F5 | olhos nos seis; glifo do Eclipse emissivo; 0 Metal; boca e queixo; fora da cabeça 0 px | mascarados e os cinco de A2 |
| 03-F6/F7 | protótipo aprovado (D6); ΔE ≤ 3; G inalterado; `PaletteBake` igual | Operações, Arsenal, efeitos do shader |
| 03-F8 | aprovação por rosto | identidade |
| 03-F9 | leitura do rosto com lâmina perto; aprovação | brilho da lâmina |
| 03-F10 | personagem passa no padrão pela ferramenta | — |

## 10. Testes e validação

- **Headless (suíte):** contrato visual com catraca (03-F0f); regra única e caminhos de C3 (03-F2); regra de seleção de quadro e ausência de duas representações (03-F11b); escala líquida e pés (03-F1); âncoras (03-F3); posição do círculo do Eclipse (03-F4); `PaletteBake` × shader e canal G (03-F7).
- **Pipeline (Python):** `python -m unittest discover -s tools/art/pipeline/tests` e `tools/inspect/tests`: `painted_parts`, âncoras e correções manuais, olhos, Metal, `denoise`, glifo, rampas.
- **Captura (ferramenta):** antes/depois em condições equivalentes (mesmo SHA de referência, mesmas luzes, mesma semente, mesmas telas); P18 × Q12 em toda fase visual; EV e IA20 onde a fase pede; finalizações por classe na 03-F2d.
- **Diferenciar defeito de intenção:** a classificação de silhuetas de C3 é obrigatória em todo relatório que acusar duplicação.
- **Regressão:** suíte completa e matriz idêntica em todas as fases deste plano (nenhuma toca `simulation/`).
- **Telas:** 720p e 1080p em toda fase visual; Web conforme PC.2.

## 11. Riscos e compatibilidade

| Risco | Fase | Mitigação |
|---|---|---|
| Menos corpo desenhado em tela depois da regra de seleção | 03-F11b | métrica coerente; D9 |
| Capturas aprovadas nos lotes 35–45 mudam | 03-F1, 03-F11b, 03-F2 | antes/depois por lote; aprovação |
| Tecidos perdem o balanço | 03-F2c | três opções lado a lado; D8c |
| Detecção de âncora falha | 03-F3 | correção manual versionada |
| Reprocessar apaga retoque manual | 03-F2, 03-F3, 03-F5, 03-F6 | conferir relatório e `_time.jsonl` antes; reprocessar por lote |
| Slot 7 usado fora do duelo | 03-F5a | conferir `PaletteBake`, Operações, Arsenal e protagonista antes |
| Rampa diverge entre shader e `PaletteBake`; desempenho Web | 03-F7 | teste unitário; medição na Web; campo com fallback (rollback) |
| Paleta muda todos os trajes | 03-F6 | protótipo e portão D6 |

**Compatibilidade:** valem as proteções de PC.7, em especial import sem perdas e sem mipmaps, nearest, G = slot/7 e B = emissão, imagens residuais e reflexos, ids e ordem dos trajes, e a regra de migração (adaptador `parts`/`baked_parts` até a 02-F10; campo de rampa com fallback).

## 12. Itens excluídos e adiados

Valem PC.9 e, especificamente para este plano: nada de regeneração em lote de rostos ou corpos (só D1 e D9, pontuais e aprovadas); nada de recriar o pipeline; nada de remover tecidos, imagens residuais ou reflexos sem decisão por item; nada de piscada.

## 13. Decisões pendentes

Detalhe, recomendação e impacto em PC.8. Afetam este plano:
- **D1** (cinco rostos): bloqueia 03-F8. Recomendação, também do autor: retoque manual, um personagem por vez; nada de regenerar cabeças automaticamente.
- **D2** (cabeça): direção do autor de 14–16 px, condicionada à medição de confirmação no início da 03-F10.
- **D6** (paleta e rampa): só o protótipo está autorizado; portão entre 03-F6a/03-F7a e 03-F6b/03-F7b.
- **D7** (luz no rosto): pendente até a comparação em execução das alternativas (b) e (c); bloqueia 03-F9.
- **D8** (elementos artísticos): bloqueia 03-F2c e 03-F4.
- **D9** (cobertura de quadros, condicional): pode bloquear o fechamento da 03-F11b.

## 14. Relação com os outros planos

| Plano | Recebe deste | Entrega a este |
|---|---|---|
| 01 | C1 (03-F3), C5 (03-F1), C3 (03-F2), ferramenta (03-F0), diagnóstico das cópias (03-F11a) | medidas de braço e trajetórias (01-F0); braços no tamanho renderizado (01-F2b); portão 01-F6 |
| 02 | C3 nas cópias de finalização (03-F2d) para a 02-F3; composição estável e regra de seleção de quadro (03-F11b, 03-F2) para 02-F2b, 02-F6 e 02-F7; ferramenta para as capturas da 02-F6a | nada de dados visuais; o plano 02 não altera pipeline, quadros nem shader |


## 15. Resultados da 03-F11a

Diagnóstico das tasks 11 e 12 (11/11/2026), aprovado pelo autor. Código de jogo do SHA `7d81e47`, semente 7. Tabelas em `build/inspect/03-F11a/` (`README.md`, `ghost_by_state.csv`, `ghost_by_scenario.csv`, `causes_by_state.csv`, `summary.json`), geradas por `make_tables.py` e `make_causes.py`.

**Cobertura:** `ghost` em P18 × EV (27 roteiros, 2350 a 2530 ticks por personagem) nas luzes neutra e Refino, com contagens idênticas nos 465 pares personagem × roteiro; Ceifador também na Cidadela, a única das três com reflexo (`fighter_reflection` 0,2); IA20 dos 18.

**Quatro respostas, por luz:** (1) corpo neutro **3923** ticks; (2) duas instâncias **0**; (3) quadro e manequim juntos **0**; (4) ordem ou camada **0**.

| Causa | Ticks (P18 × EV) | Estados | Nó responsável | Natureza |
|---|---|---|---|---|
| **B1** quadro fora da pose | 3923 | ver as três linhas abaixo | `DrawnBody` (`BodyFrameSet.nearest`) | acidental: **causa do relato do autor** |
| B1a estado sem categoria (busca nos 12) | 3407 | DEAD 3059, CASTING 265, JUMPING 82, CHANNELING 1 | idem | |
| B1b nenhum quadro da categoria dentro de `match_limit` (busca nos 12) | 516 | HIT 287, STAGGERED 173 (quadro `hit` além do limite), HEAVY_ATTACK 28, DODGING 14, ATTACKING 12, BLOCKING 2 | idem | |
| **B2** acessório vivo sobre o quadro | 22323 | todos | `cloth`, `shoulder_*`, `head`, `shin_*` | acidental (K1), corrige na 03-F2 |
| **B5** cópia de finalização | 2758 | DEAD (vítima) | `f0:half` | corrige na 03-F2 |
| **B4** imagens residuais | 1874 | esquivas, avanço com corte e os 0,22 s seguintes | `Afterimages` | intencional |
| **B7** reflexo | 2530 (Ceifador, Cidadela) | todos; nenhuma resposta muda | `FighterReflection` | intencional |
| **N1** brilho da evasão (nova) | 324 | evasão | `EvadeGlow` | intencional (efeito, não corpo) |
| B3 alternância quadro ↔ manequim | 308 trocas | nenhum tick com os dois desenhados | `DrawnBody` | não produz a figura extra |
| B6 outra instância / B8 ordem ou camada | 0 / 0 | — | — | não ocorrem |

- **Evidência de B1:** renders separados do `ghost` nos ticks marcados (só o `DrawnBody`, o rig sem ele, efeitos), folhas `renders_<luz>_<personagem>_x2.png` em `build/inspect/baseline/7d81e47/ghost/ghost/` e `build/inspect/11_ghost_refinery/ghost/`: corpo pintado em guarda com braços e lâmina na pose viva (no golpe recebido, os braços saem do quadro).
- **Linha de base para a 03-F11b (IA20, 1200 ticks):** trocas de quadro de 3,7 a 8,45 por segundo; quadro fora da categoria do estado de 37 a 162 ticks; quadro de guarda fora de IDLE/BLOCKING de 38 a 239 ticks.
- **Repetição:** Ceifador três vezes no mesmo código; as quatro respostas iguais. Só a classe "acessório duplicado" do `blade_lock` variou na execução sob carga (229 contra 225), sem tocar as respostas.
- **Limite do método:** os nós foram separados pelos renders em três partes e pelo nó registrado por tick; acessórios não foram desligados um a um (B2 já tem folhas próprias nas tasks 04 e 05).
- O autor não apontou caso fora desta tabela; o `ghost` não precisou ser ampliado.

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
