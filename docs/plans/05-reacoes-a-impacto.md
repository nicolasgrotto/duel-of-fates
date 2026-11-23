# Plano 05 — Reações a impacto por tipo de impacto e por personagem

> Pedido do autor em 20/11/2026: reformular e diversificar as reações a impacto. Cada tipo de impacto precisa de uma reação coerente com a sua natureza (o raio, por exemplo, hoje usa o tranco de golpe de lâmina, com o corpo jogado para trás), e a reação pode variar por personagem, de acordo com identidade, visual e estilo de combate. A arquitetura tem de ser limpa, modular e desacoplada, e crescer por dados. Proposta para aprovação; nada aqui foi implementado. As tasks nascem pela regra "Tasks acrescentadas" do `build/emergency_tasks/00_README.md` (109 a 119), uma por vez, com aprovação onde houver portão.

## 1. Objetivo

1. Cada **tipo de impacto** (lâmina, disparo, choque elétrico, força, contusão, frio, preso, mente, dreno, choque de lâminas, empurrão de ombro, desequilíbrio, quebra de guarda) tem uma reação própria, legível sem som e sem efeito, em silhueta.
2. A reação **varia por família e por personagem** só onde isso diz quem ele é (o Colosso não recua, a Dançarina gira para fora do golpe, a Sombra Desperta quase não cede), sem duplicar o resto.
3. **Nenhuma regra de jogo muda.** A simulação continua dona de estado, duração, dano e posição; a reação só lê eventos e estado e desenha o corpo. Matriz e ouros idênticos do começo ao fim.
4. Uma reação nova, uma variação de personagem ou uma categoria nova de impacto entram **por dados** (um `.tres`), sem tocar em combate nem no solver.

## 2. Diagnóstico (medido no código em 20/11/2026)

### 2.1 Como o impacto chega ao corpo hoje

- **Simulação** (dona da regra): doze caminhos levam o lutador a um estado de reação. `HIT`: golpe de lâmina (`HitResolver`, `move.hitstun`), disparo (`BoltResolver`, tranco curto), lâmina arremessada e onda do Corte Projetado (`ProjectileSystem`), choque de lâminas e fim de disputa (`ClashResolver`, `BladeLockResolver`), poder com `hold` (`PowerHit`: Raio, raios da Tempestade, Congelar). `STAGGERED`: empurrão de ombro, parry perfeito sofrido, postura de resposta, poder com `stagger` (Repulsão, pedras, Fratura). `STUNNED`: quebra de guarda. `HELD`: Estrangular, Extração e Singularidade.
- **Eventos**: `HIT`, `BOLT_HIT`, `POWER_HIT`, `GUARD_BREAK`, `CLASH`, `TECHNIQUE_CLASH`, `BLADE_LOCK_ENDED`, `BLADE_PRESS_ENDED`, `DISENGAGE`, `SHOVE`, `PERFECT_PARRY`. Juntos, o tipo do evento, o `move` e o `power` bastam para saber o tipo de impacto: **nenhum dado novo precisa sair da simulação**.
- **Apresentação**: o `FighterView.on_event` só passa força, golpe e lado ao solver no `HIT`, no `BOLT_HIT` e no `DISENGAGE` (`PoseSolver.take_hit`, task 86). No `POWER_HIT`, só a Repulsão e a Repulsão Suprema fazem algo (`start_tumble`); os outros poderes não avisam o solver.
- **Pose**: `PoseSolver` (1.460 linhas) escolhe a pose pelo estado. `HIT` usa um tranco único (`_hit`: `HIT_LEAN` −26°, cabeça para trás, passo atrás, decaimento `HIT_DECAY` reiniciado a cada entrada no estado), escalado pelo `ReactionProfile` da família (força, linha do corte, costas). `STAGGERED`, `STUNNED` e `HELD` têm uma pose fixa cada.

### 2.2 Por que o raio parece um golpe de lâmina

1. O Raio aplica `hold` a cada pulso (`PowerEffects._lightning_pulse`, a cada `pulse_interval`), e cada pulso põe o alvo de novo em `HIT`: o tranco de −26° **recomeça a cada pulso**, várias vezes por segundo.
2. O `POWER_HIT` não chama `take_hit`: a força, a linha e o lado usados são **os do último golpe de lâmina**. Se o último foi forte, o raio herda o tranco forte (×1,5 no perfil padrão).
3. Não existe pose de choque elétrico: corpo rígido, braços travados, tremor fino e rápido, quase sem inclinação. O mesmo vale para os demais poderes: Congelar só tem o tremor do `FighterView` por cima do tranco; pedras, Fratura e Telecinese em Massa usam o cambaleio genérico; a Tempestade usa o tranco de lâmina.

### 2.3 Arquitetura

- Reação mora no `PoseSolver` em três funções e numa pose por estado; o perfil por família (task 86) só tem escalares de lâmina. Não há onde pôr "choque" sem mais um ramo no solver.
- O tremor do Congelar fica no `FighterView` (`freeze_tremor`), e o rolamento do choque de lâminas em `start_tumble`: três lugares diferentes para o mesmo tipo de coisa.
- O plano 04 (P4-F5) já previa tirar as reações do solver num módulo sem mudar pixel; este plano assume essa extração (seção 7).

### 2.4 Corpo desenhado

- Cada personagem tem **um** quadro desenhado de tranco (`hit`, categoria das três reações). `BodyFrameSet.STATE_CATEGORIES` escolhe a categoria só pelo estado. A task 87 mediu `HIT` com 11% de manequim, e `CASTING`/`CHANNELING` com 100%; a task 99 abre categorias para pulo, poderes e tranco.
- **Consequência:** uma reação nova que se afaste do quadro `hit` mais que o `match_limit` volta ao manequim, o modelo antigo de que o autor reclamou (a Sombra Desperta perde a máscara). As reações novas ou cabem na cobertura de quadros, ou pedem quadros novos aprovados (D9), personagem por personagem.

## 3. Arquitetura proposta

```
Simulação (sem mudança)                 Apresentação
───────────────────────                 ─────────────────────────────────────────────────
CombatEvent (type, move, power,  ──▶  ImpactClassifier ──▶ ImpactReading
             heavy, source, target)        │  (ImpactTable: dados)        kind, força, linha, costas, sustentado
FighterState (state, stun_ticks,           ▼
              freeze_ticks, held…)  ──▶  ReactionPlayer (um por lutador)
                                           │  escolhe o clipe: personagem → família → padrão (ReactionSet)
                                           │  tempo ajustado ao estado da simulação; política de repetição
                                           ▼
                                        ReactionClip ──▶ deslocamentos aditivos na RigPose (PoseSolver)
                                                      └─▶ categoria de quadro desenhado (BodyFrameSet, C3)
                                        Efeitos e som continuam reagindo aos eventos (PowerView, DuelAudio)
```

### 3.1 Peças

| Peça | Onde | Papel |
| --- | --- | --- |
| `ImpactKind` | `data/impacts/<id>.tres` (Resource) | Categoria de impacto: id estável, chave de tradução para o overlay, clipe padrão. Categoria nova = arquivo novo. |
| `ImpactTable` | `data/impacts/impact_table.tres` | Regras de leitura por dado: tipo de evento → categoria; `PowerData.Kind` → categoria; `MoveData.TechniqueStyle` e golpes arremessados → categoria; exceções por id de golpe. É a única tabela que liga combate a reação, e fica na apresentação. |
| `ImpactClassifier` | `presentation/fighters/reactions/` (estático) | Lê o `CombatEvent` e devolve um `ImpactReading` (categoria, força, linha do corte, costas, sustentado), sem alocar por tick (estrutura reutilizada). Não conhece pose. |
| `ReactionClip` | `data/reactions/clips/<id>.tres` | A reação em dados: chaves aditivas (`ReactionKey`: inclinação, agachamento, cabeça, deslocamento, passo, empunhadura, ângulo da lâmina, abertura da mão livre, extensão do braço) no tempo normalizado; camada de tremor (amplitude, frequência, irregularidade); rigidez (quanto a pose de guarda é congelada); política de repetição (`RESTART`, `SUSTAIN`, `ACCENT`); camada (`STATE`: toma o corpo enquanto dura o estado de reação; `OVERLAY`: soma pouco por cima de qualquer estado enquanto o lutador está livre, com teto de amplitude); entrada e saída suaves; escala por força; categoria de quadro preferida. |
| `ReactionSet` | `data/reactions/sets/<id>.tres` | Mapa categoria → clipe e multiplicadores por família (absorve o `ReactionProfile` da task 86). Um conjunto padrão; cada família aponta o seu (`MotionFamily.reactions`); o personagem só sobrescreve o que o define. |
| Sobrescrita por personagem | `data/characters/<id>/<id>_reactions.tres` (opcional) | Encontrada pelo caminho (como o `CharacterRoster`), sem campo novo no `CharacterData` nem no `FighterArt`, que o pipeline regenera: ouros e dados de jogo intocados. |
| `ReactionPlayer` | `presentation/fighters/reactions/` (RefCounted, um por `FighterView`) | Recebe leituras, resolve o clipe (personagem → família → padrão, resolvido uma vez no carregamento), toca o clipe e entrega os deslocamentos ao `PoseSolver`. Lê `stun_ticks`, `freeze_ticks`, `held_ticks` e `twisted_ticks` (e o Dreno ativo) para caber exatamente no estado ou no efeito da simulação. Expõe a categoria de quadro preferida e linhas para o overlay `F3`. |

### 3.2 Contratos

1. **Simulação intocada.** Nenhum arquivo de `simulation/`, `core/`, `controllers/` ou dado de jogo (`MoveData`, `PowerData`, `CharacterData`) muda neste plano. Matriz `--duels 12` e ouros (personagens, finalizações, minimatriz) idênticos em toda task.
2. **A reação nunca decide tempo.** O clipe é esticado para a duração do estado na simulação; entra em no máximo 2 ticks e sai em no máximo 6 ticks depois que o estado acaba. Nunca volta à guarda antes de o lutador ter controle, nunca segura a pose depois.
3. **Aditiva e limitada.** O clipe soma deslocamentos à pose de base (guarda, golpe interrompido ou pose congelada) e respeita os limites do rig e o `match_limit` da categoria de quadro. Posição no mundo (`x`, `y`) continua da simulação.
4. **Camada sobreposta limitada.** Efeitos em que o lutador continua livre (Truque Mental, Dreno) usam clipes `OVERLAY`: inclinação e cabeça com teto baixo, sem tocar empunhadura nem ângulo da lâmina, para não esconder o golpe que ele faz.
5. **Repetição explícita.** Impactos que se repetem (pulso do Raio, raios da Tempestade, Dreno) usam `SUSTAIN` ou `ACCENT`: o corpo não reinicia o tranco a cada pulso.
6. **Representação única (C3).** O clipe declara a categoria de quadro preferida; o `BodyFrameSet` escolhe por ela quando o estado é de reação, com a categoria do estado como reserva. Nenhuma reação cria duas representações; o manequim só aparece onde a medida mostrar e o autor aceitar.
7. **Efeitos e som separados.** Arcos no corpo, gelo, poeira e som continuam nos sistemas de efeito e áudio, reagindo aos eventos, com as receitas em `EffectsConfig`/`PowerVfxConfig`. O `ReactionPlayer` só move o corpo.
8. **Efeitos reduzidos.** Tremores fortes e flashes respeitam `reduced_effects` (amplitude escalada no clipe, receita própria).
9. **Determinismo.** A reação depende só de eventos e estado: replays, exibições e capturas dão o mesmo resultado.
10. **Sem alocação por tick.** Leitura, resolução e amostragem do clipe usam estruturas reaproveitadas.
11. **Overlay `F3`.** Categoria, clipe, origem (personagem, família ou padrão), tempo, política e categoria de quadro.

### 3.3 Catálogo inicial de categorias (para a decisão R1)

| Categoria | Origem (evento → leitura) | Natureza do movimento proposta |
| --- | --- | --- |
| `blade` | `HIT` de lâmina (força, linha e costas da task 86) | O tranco de hoje, mais contido: rápido sacode tronco e cabeça; forte faz o passo atrás; linha do corte decide o eixo. |
| `bolt` | `BOLT_HIT` | Golpe pontual: torção do ombro atingido, a mão livre vai ao ponto, sem jogar o corpo. |
| `shock` | `POWER_HIT` do Raio e dos raios da Tempestade | Corpo rígido e ereto, braços travados e abertos, dedos esticados, tremor fino e rápido (alta frequência, pouca amplitude), joelhos cedendo aos poucos enquanto dura; `SUSTAIN` por pulso; ao soltar, um afrouxar curto. |
| `force` | `POWER_HIT` da Repulsão, da Repulsão Suprema e do Puxão | Corpo levado inteiro na direção do empurrão, pés arrastando, braços para trás (ou para a frente no Puxão); o rolamento de hoje vira o fim do clipe. |
| `blunt` | `POWER_HIT` do Arremesso, da Telecinese em Massa, da Fratura e do Arsenal | Contusão: dobra no ponto de impacto (tronco ou pernas, na Fratura por baixo), perda de equilíbrio e recuperação pesada. |
| `cold` | Congelar (`HIT` com `freeze_ticks`) | Travado no meio do movimento, tremor de esforço (o de hoje, que sai do `FighterView` para o clipe), sem tranco. |
| `held` | `HELD` (Estrangular, Extração, Singularidade) | As poses de hoje viram clipes: mãos no pescoço e pés pendurados; na Extração, corpo suspenso e encolhido. |
| `mind` | `POWER_HIT` do Truque Mental, depois `twisted_ticks` | Impacto: mão na cabeça; depois, camada `OVERLAY` (o alvo está livre): cabeça balançando devagar, ombros desalinhados. |
| `drain` | Dreno ativo sobre o alvo | Camada `OVERLAY` (o alvo está livre): ombros caindo aos poucos, guarda um pouco mais baixa, `SUSTAIN`. |
| `clash` | `CLASH`, `TECHNIQUE_CLASH`, fim de disputa | O rebote e o rolamento de hoje, como clipe. |
| `shove` | `SHOVE` sofrido | Cambaleio para trás com os braços abertos (o de hoje). |
| `parry_recoil` | parry perfeito e resposta sofridos | Desequilíbrio para trás com a lâmina jogada para fora, pronto para a punição. |
| `guard_break` | `GUARD_BREAK` | O atordoamento de hoje, com o acento da quebra. |

Bloqueados (`BLOCK`, `POWER_BLOCKED`, `BOLT_BLOCKED`) ficam fora da primeira leva e usam o recuo de guarda atual; o mesmo mecanismo cobre a guarda depois (R5).

### 3.4 Variação por família e por personagem (para a decisão R2)

- **Família** (`MotionFamily.reactions` → `ReactionSet`): o jeito do corpo. Colosso firma os pés e encolhe (choque: trava agachado; força: arrasta sem cair); Dançarina e Vespa giram para fora (força vira meia-volta; contusão vira rolamento curto); Agressor cede para a frente, de dentes cerrados; Esgrimista mantém a linha da lâmina; Ceifador apoia no bastão; Guardião é o padrão.
- **Personagem** (`<id>_reactions.tres`, só onde define identidade): Sombra Desperta quase não cede (escala 0,5 e tremor contido; mantém a máscara); Bastião e Forja (Colosso) com o tremor do choque mais grave; Ancião com a recuperação mais lenta; Garça com a meia-volta mais longa. A lista final sai da decisão R2.
- **Ordem de resolução** (no carregamento, nunca por tick): personagem → família → conjunto padrão → clipe padrão da categoria.

## 4. Regras de qualidade (o que "não pode parecer apressado, bugado ou estranho")

Medidas pela ferramenta de inspeção (roteiros novos de impacto no EV, `ghost` e `live`) e por testes:

| Regra | Medida | Meta |
| --- | --- | --- |
| Coerência | cada categoria distinguível em silhueta, sem som nem efeito | aprovação do autor por folha de silhuetas (P6) |
| Encaixe no estado | ticks entre o fim do estado na simulação e o fim do clipe | 0 antes; ≤ 6 depois |
| Entrada | ticks até o clipe chegar à primeira chave | ≤ 2 (impacto) ou ≤ 4 (`SUSTAIN`) |
| Sem estalo | maior troca de inclinação, de ângulo da lâmina e de mão entre ticks | ≤ 8°, ≤ 45° e ≤ 12 px fora do impacto |
| Repetição | reinícios do tranco por segundo num impacto sustentado | 0 |
| Corpo único | duas representações; % de corpo desenhado por categoria | 0; ≥ patamar de hoje, meta ≥ 80% com quadros |
| Identidade | máscara, capuz e peças de cobertura presentes | 100% dos ticks |
| Sem regressão | matriz, ouros, suíte, exibições, Tutorial | idênticos / verdes |
| Desempenho | alocações por tick; tempo de quadro no duelo pesado da Web | 0; dentro do orçamento atual |

## 5. Fases

### 05-F1 — Catálogo de reações: proposta e escolha (task 109)

- Seção nova "Reações a impacto" no ART_DIRECTION (natureza de cada categoria, tempos de referência, variação por família) e no VFX (efeito no corpo por categoria: arcos do choque, gelo, poeira; o que já existe e o que falta), com a folha de silhuetas por categoria e família (P6, poses-chave desenhadas pelo solver de protótipo, fora do jogo).
- **Portão:** decisões R1–R5 do autor. Nada de jogo muda.

### 05-F2 — Leitura do impacto (task 110)

- `ImpactKind`, `ImpactTable`, `ImpactClassifier` e o overlay `F3`, sem mudar pixel. Teste de inventário: todo caminho da simulação para `HIT`, `STAGGERED`, `STUNNED` e `HELD` (seção 2.1) produz uma leitura, e nenhum evento cai em "desconhecido".

### 05-F3 — Reprodutor de reação, sem mudar pixel (task 111)

- `ReactionClip`, `ReactionKey`, `ReactionSet`, `ReactionPlayer`; o tranco de lâmina, o cambaleio, o atordoamento, o preso, o rolamento e o tremor do Congelar migram para clipes que reproduzem a pose atual. O `ReactionProfile` vira multiplicadores do `ReactionSet` (com migração dos três perfis da task 86). É a parte "reações" da P4-F5 do plano 04.
- **Critério:** P18 × EV, `ghost` e finalizações pixel a pixel iguais; `PoseSolver` sem as funções de reação.

### 05-F4 — Reações novas por categoria (tasks 112 a 115)

- 112 **choque** (Raio e Tempestade; o exemplo do autor, primeiro); 113 **força e contusão**; 114 **controle** (frio, preso, mente, dreno); 115 **disparo e projéteis** (disparo, lâmina arremessada, onda do Corte Projetado).
- Cada uma: clipe padrão aprovado na folha, roteiro novo de captura, antes e depois, medidas da seção 4, aprovação do autor.

### 05-F5 — Variação por família e por personagem (task 116)

- Conjuntos por família e sobrescritas por personagem da decisão R2, com teste de resolução e folha por família.

### 05-F6 — Corpo desenhado nas reações (tasks 117 a 119)

- 117: categoria de quadro escolhida pelo clipe (C3) e medida por categoria e personagem; lista do que fica no manequim → decisão R3 (D9).
- 118 (`_codex`): quadros novos aprovados, em lotes por personagem, só se a 117 e a R3 pedirem.
- 119: integração dos quadros e fechamento (medidas finais, capturas renderizadas, playtest).

## 6. Ordem e dependências

1. 109 (catálogo) pode começar já: não toca o jogo.
2. 110 e 111 depois da 109 aprovada; 111 depois das tasks que editam `pose_solver.gd` (100 a 105) e da task 99 (categorias de quadro), nunca em paralelo com elas (PC.6).
3. 112 a 115, uma por vez, cada uma com aprovação (PC.10).
4. 116 depois de 112 a 115.
5. 117 depois da 116; 118 só com a R3; 119 por último.

As tasks 92–96 (simulação) não se cruzam com esta fila em arquivo. Com o plano 04: a 111 cumpre a parte "reações" da P4-F5; a P4-F2 (corpo desenhado no K.O.) e a 117 usam o mesmo mecanismo de categoria da task 99.

## 7. Conflitos com sistemas existentes

| Sistema | Conflito | Como fica |
| --- | --- | --- |
| Task 86 (`ReactionProfile`) | Os escalares por família viram multiplicadores do `ReactionSet` | Migração na 111, pixel igual; `test_reactions.gd` adaptado, não removido |
| Task 99 (categorias de quadro) | Ambas mexem em `BodyFrameSet.STATE_CATEGORIES` | A 99 vem antes; a 117 só acrescenta "categoria pelo clipe" com reserva no estado |
| Plano 04, P4-F5 | Também extrai as reações do solver | A 111 faz essa parte; a P4-F5 fica com poderes, técnicas e acrobacias |
| Tasks 100–105 | Editam `pose_solver.gd` | Sequenciais (PC.6); a 111 vem depois |
| `FighterView` | Tremor do Congelar, `start_tumble`, chamadas ao solver | Passam a alimentar o `ReactionPlayer`; o `FighterView` fica menor |
| C3 / `match_limit` | Poses novas podem sair da cobertura do quadro `hit` | Clipe declara a categoria; medida por categoria; quadros novos só pela R3 |
| VFX e áudio | Efeitos por categoria (arcos do choque no corpo) | Ficam no `PowerView`/`DuelAudio`, reagindo a eventos; asset novo só com linha no ASSETS |
| Efeitos reduzidos | Tremor do choque é forte | Amplitude escalada por receita própria |
| Ouros e matriz | Nenhum (só apresentação) | Conferidos em toda task; qualquer diferença é regressão |
| Operações (Infiltração, Incursão, Naves) | Não usam `FighterView` nem `PoseSolver` | Testes iguais, conferidos na suíte |

## 8. Decisões do autor

| # | Pergunta | Recomendação |
| --- | --- | --- |
| R1 | O catálogo de categorias da seção 3.3 (13 categorias; bloqueios fora da primeira leva)? | Sim; o choque primeiro, por ser o caso relatado. |
| R2 | Variação por família para todas as categorias e por personagem só nas identidades listadas na 3.4? | Sim; personagem só onde muda a leitura de quem ele é. |
| R3 | Quadros novos de reação (D9, por personagem) onde a medida da 117 ficar abaixo de 80%? | Decidir com a medida na mão; primeiro ajustar o clipe ao quadro existente. |
| R4 | Arcos elétricos percorrendo o corpo no choque (efeito novo no `PowerView`, sem asset)? | Sim: completa a leitura do choque sem depender da pose. |
| R5 | Reações na guarda por categoria (bloquear um raio ≠ bloquear uma lâmina) numa leva seguinte? | Sim, depois da 119, com o mesmo mecanismo. |

**Decisão do autor (20/11/2026):** R1 a R5 aprovadas conforme a recomendação.

**Task 109 (22/11/2026):** catálogo registrado em design/ART_DIRECTION.md ("Reações a impacto": 13 categorias, tempos de referência, famílias e identidades por personagem) e design/VFX.md ("Reações a impacto: efeito no corpo", com os arcos do choque da R4 e a receita de efeitos reduzidos). Folha de silhuetas `build/inspect/109_reaction_sheet.png` (P6 × guarda e 13 categorias), poses-chave de protótipo fora do jogo. Na família, Golpeador (Brasa, Eco) e Versáteis (Corsária, Lince), que a §3.4 não citava, entram como "encolhe e devolve o peso para baixo" e "padrão até a 116".

**Decisão do autor (26/11/2026), R3, com a medida da task 117 (`build/t117_drawn.txt`):** quadros novos só onde nenhuma categoria de quadro existente cabe: (1) um quadro de corpo levado pela força para a Repulsão e o Puxão, nos personagens abaixo de 80% (Repulsão: Guardião, Ancião, Predestinado, Coldre, Espelho, Soberano, Haste, Eco, Brasa, Garça, Vespa, Ceifador, Corsária, Lince; Puxão: Bastião, Forja, Espelho, Sombra); (2) Garça presa (Estrangular) e no cambaleio; (3) quebra de guarda de Haste e Espelho. Ficam como estão, aceitos: golpe de lâmina (62–78%), pedra baixa (52–74%) e cambaleio dos outros (52–76%). Desenho na task 118 (Codex, um lote por personagem), integração na 119.

**Task 119 (30/11/2026), fechamento do plano.** Os 22 quadros da 118 entraram por `run.py reactions <id>` como quadros `pushed`, `pulled`, `held`, `shoved` e `broken`, cada um num grupo de categoria com a categoria anterior como reserva, e os clipes da Repulsão, do Puxão, do Estrangular, do cambaleio e do atordoamento declaram o grupo novo. Medida final (`build/em119_drawn.txt`, P18, 20 roteiros de impacto, `ghost`, `live` e EV antes e depois):

| Categoria | Antes | Depois | Abaixo de 80% depois |
| --- | --- | --- | --- |
| Repulsão | 60% | 100% | — |
| Puxão | 88% | 100% | — |
| Quebra de guarda | 88% | 100% | — |
| Presa | 94% | 99% | — |
| Cambaleio | 84% | 88% | Eco, Brasa, Ceifador, Sombra, Vespa (aceitos na R3) |
| Golpe de lâmina, contusão, pedra baixa, raio, frio, choque | iguais | iguais | lâmina e pedra baixa como aceitos na R3 |

Duas representações: 0. Nenhuma regressão por personagem. Capuz e máscara em todos os ticks dos personagens cobertos. Matriz `--duels 12` e ouros (personagens, finalizações, minimatriz) idênticos; nenhum arquivo de `simulation/`, `core/`, `controllers/` nem dado de jogo alterado. Folhas: `build/inspect/119_frames/sheet.png` (manequim, quadro e guarda dos 22) e `ev_before_after.png` (EV no meio da reação, antes e depois). Falta o playtest do autor nas categorias novas. **Próxima leva proposta: R5, reações na guarda por categoria** (bloquear um raio ≠ bloquear uma lâmina), com o mesmo mecanismo de clipes e categorias de quadro.

## 9. Riscos

- **Manequim nas poses novas:** o maior risco; mitigado pelo clipe declarar a categoria, pela medida por categoria e por ajustar o clipe ao quadro antes de pedir quadro novo.
- **Expressão perdida para caber no quadro:** cada categoria tem aprovação por captura renderizada, não só por tira.
- **Extração grande no solver (111):** um commit por bloco migrado, sempre com captura pixel a pixel.
- **Leitura errada de impacto:** o teste de inventário trava todo caminho novo da simulação que não tiver categoria.
