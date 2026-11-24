# Formato do storyboard das cinemáticas

Cada cinemática tem um storyboard em `docs/art-briefs/cinematics/<sequência>.md`, versionado. Ele é ao mesmo tempo:

- o brief que o Codex segue;
- a entrada do gerador `run.py cinematic <sequência>` (CN-15), como o `tools/saga/make_intro.py` lê as tabelas do `content/SAGA.md`.

Por isso o formato é rígido: as seções e os nomes de coluna abaixo são lidos pelo gerador. Regras de arte no [_base.md](_base.md).

## 1. Unidades

- **Tempo:** ticks de 60 Hz (60 ticks = 1 s).
- **Posição:** pixels da grade cinemática (1280×720), origem no canto de cima à esquerda da área 16:9.
- **Câmera:** deslocamento da camada de fundo de 1408×792 em relação ao centro, em pixels inteiros, positivo para a direita e para baixo.

## 2. Seções obrigatórias, nesta ordem

### `## Sequência`

Tabela de duas colunas, `Campo | Valor`:

| Campo | Valor |
| --- | --- |
| `id` | Nome da sequência, igual ao nome do arquivo (`guardian_intro`) |
| `tipo` | `INTRO`, `PAIR_INTRO` ou `FINISH` |
| `personagem` | id do personagem (em `PAIR_INTRO`: `a,b`) |
| `duração` | Soma dos planos, em ticks |
| `trajes` | ids dos trajes aceitos, separados por vírgula, ou `padrão` |
| `entrada` | Transição de entrada: `REVEAL`, `IMPACT_FLASH` ou `SILHOUETTE` |
| `saída` | Transição de saída: `CONCEAL`, `STEPS_TO_BLACK` ou `SILHOUETTE` |
| `cobre` | Só em `FINISH`: tipos de `Finisher.Kind` cobertos, separados por vírgula |
| `classe final` | Só em `FINISH`: `HEAD`, `STAB`, `SHOT`, `SPLIT_VERTICAL`, `SPLIT_WAIST`, `SPLIT_DIAGONAL`, `THROWN`, `CHARRED` ou `CHOKED` (lista final da CN-08) |
| `precisa de kit` | Só em `FINISH`: `sim` ou `não` |

### `## Planos`

Colunas: `Nº | Escala | Câmera de | Câmera para | Ticks | Corte`.

- **Escala:** `ponte`, `médio`, `busto` ou `close`.
- **Câmera de / para:** `x,y`, translação entre o início e o fim do plano.
- **Corte:** como entra o plano seguinte, `seco` ou `BLADE_WIPE`; no último plano, `—`.

### `## Desenhos`

Colunas: `Id | Plano | Camada | Papel | Ticks | Âncoras | Nota para o Codex`.

- **Id:** único na sequência; nome do arquivo da fonte.
- **Camada:** `FUNDO`, `PERSONAGEM`, `TECIDO`, `OBJETO` ou `FRENTE`.
- **Papel:** `ACTOR_A`, `ACTOR_B`, `KILLER` ou `VICTIM` nas camadas de personagem; `—` nas outras.
- **Ticks:** quanto tempo o desenho fica na tela. Na mesma camada de um plano, a soma tem que dar a duração do plano. Não há teto de desenhos: uma ação que pede intermediários a cada 1 ou 2 ticks os ganha (ajuste do autor no G-C1); o limite é a duração da sequência.
- **Âncoras:** as que o desenho precisa ter, entre `lâmina`, `lâmina2`, `cano`, `olhos` e `impacto`, ou `—`.
- **Nota para o Codex:** pose, expressão, o que muda em relação ao desenho anterior.

### `## Deixas`

Colunas: `Tick | Tipo | Parâmetros`.

- **Tick:** contado do início da sequência.
- **Tipo e parâmetros:**

| Tipo | Parâmetros |
| --- | --- |
| `SOUND` | `som=<id do banco>; volume=<dB>; tom=<fator>` |
| `FLASH` | `alpha=<≤ 0,35>` |
| `SHAKE` | `amplitude=<u>; duração=<ticks>` |
| `IGNITE` | `lâmina=<1 ou 2>; ticks=<duração da ignição>` |
| `EXTINGUISH` | `lâmina=<1 ou 2>` |
| `MUSIC` | `nível=<nominal ou combate>` |
| `PARTICLES` | `receita=<id>; âncora=<âncora>` |

- **Restauração:** uma deixa marcada com `restaura` no fim dos parâmetros toca mesmo quando a cinemática é pulada.

### `## Pontes`

Colunas: `Ponte | Desenho | Pose do rig`.

- **Ponte:** `entrada` ou `saída`.
- **Desenho:** id da tabela "Desenhos".
- **Pose do rig:** a pose a exportar em 2× por `run.py poses <id> --cinematic`: `intro_inicial` (guarda, lâmina apagada), `guarda_acesa` ou o nome de uma pose de finalização.

### `## Notas`

Texto livre: identidade, gramática da família, o que não pode parecer com outro personagem.

## 3. Validação

O gerador recusa o storyboard, com o erro e a linha, quando:

1. A soma dos ticks dos planos difere de `duração`.
2. Numa camada de um plano, a soma dos ticks dos desenhos difere da duração do plano.
3. A duração passa do limite do tipo (plano 06 §5.4: `INTRO` ≤ 210 ticks; `PAIR_INTRO` ≤ 360; `FINISH` ≤ 300), sem contar as transições.
4. Um desenho segura menos de 1 tick ou mais de 60, salvo os marcados com `pausa` na nota.
5. Um id se repete, um plano citado não existe, ou uma âncora exigida por uma deixa (por exemplo, `IGNITE lâmina=1`) falta no desenho que está na tela naquele tick.
6. Em `FINISH`, falta `cobre`, `classe final` ou `precisa de kit`.

## 4. Exemplo completo: `guardian_intro` (validado à mão)

O conceito "Fundamentos" do plano 06 §9.2, ainda sem aprovação do autor. O storyboard real é da CN-16.

### Sequência

| Campo | Valor |
| --- | --- |
| `id` | `guardian_intro` |
| `tipo` | `INTRO` |
| `personagem` | `guardian` |
| `duração` | 138 |
| `trajes` | `padrão, traveler, sentinel` |
| `entrada` | `REVEAL` |
| `saída` | `CONCEAL` |

### Planos

| Nº | Escala | Câmera de | Câmera para | Ticks | Corte |
| --- | --- | --- | --- | --- | --- |
| 1 | médio | 0,0 | 0,-8 | 48 | seco |
| 2 | close | 0,0 | 0,0 | 48 | seco |
| 3 | busto | 0,0 | 16,0 | 42 | — |

### Desenhos

| Id | Plano | Camada | Papel | Ticks | Âncoras | Nota para o Codex |
| --- | --- | --- | --- | --- | --- | --- |
| G00 | — | PERSONAGEM | ACTOR_A | 0 | — | Ponte de entrada: em pé, em guarda, cabo apagado na mão, sobre o manequim `intro_inicial` 2× |
| BG1 | 1 | FUNDO | — | 48 | — | Escuro, faixas de luz fria verticais, poeira baixa |
| G01 | 1 | PERSONAGEM | ACTOR_A | 12 | — | Frontal, simétrico: as duas mãos erguem o cabo apagado na vertical diante do rosto |
| G02 | 1 | PERSONAGEM | ACTOR_A | 24 | — | O mesmo, olhos fechados, túnica assentando, cabelo parado |
| G03 | 1 | PERSONAGEM | ACTOR_A | 12 | — | Respiração: ombros descem um pixel, cabo imóvel |
| BG2 | 2 | FUNDO | — | 48 | — | Fundo quase preto, sem detalhe |
| G04 | 2 | PERSONAGEM | ACTOR_A | 16 | — | Close do rosto atrás do cabo, olhos fechados, polegar no acionador |
| G05 | 2 | PERSONAGEM | ACTOR_A | 16 | lâmina | O mesmo; a lâmina (cor-chave) sai do emissor até a metade da tela |
| G06 | 2 | PERSONAGEM | ACTOR_A | 16 | lâmina | Olhos abertos, foco; lâmina inteira |
| BG3 | 3 | FUNDO | — | 42 | — | O fundo do plano 1, mais perto |
| G07 | 3 | PERSONAGEM | ACTOR_A | 10 | lâmina | Desce a lâmina para a frente, duas mãos no cabo |
| G08 | 3 | PERSONAGEM | ACTOR_A | 12 | lâmina | Meio passo econômico, quadril firme |
| G09 | 3 | PERSONAGEM | ACTOR_A | 20 | lâmina | Guarda compacta de duas mãos, lâmina diagonal à frente do rosto (pausa) |
| G10 | — | PERSONAGEM | ACTOR_A | 0 | lâmina | Ponte de saída: guarda acesa sobre o manequim `guarda_acesa` 2× |

As pontes (G00, G10) têm 0 tick nos planos: elas aparecem nas transições de entrada e de saída, fora da duração.

### Deixas

| Tick | Tipo | Parâmetros |
| --- | --- | --- |
| 0 | MUSIC | `nível=nominal` |
| 64 | IGNITE | `lâmina=1; ticks=14` |
| 64 | SOUND | `som=ignition; volume=-2; tom=1.0` |
| 80 | FLASH | `alpha=0.2` |
| 138 | MUSIC | `nível=combate; restaura` |

### Pontes

| Ponte | Desenho | Pose do rig |
| --- | --- | --- |
| entrada | G00 | `intro_inicial` |
| saída | G10 | `guarda_acesa` |

### Notas

Família Guardião: simétrico, frontal, aproximação lenta, sem tremor. A luz da ignição sobe de baixo para cima e revela o rosto. Nenhum giro de lâmina (o Guardião não gira a lâmina; ART_DIRECTION, família Guardião).

### Conferência do exemplo

- **Planos:** 48 + 48 + 42 = 138 = `duração`; 138 ≤ 210.
- **Personagem:**
  - plano 1: 12 + 24 + 12 = 48;
  - plano 2: 16 + 16 + 16 = 48;
  - plano 3: 10 + 12 + 20 = 42.
- **Fundo:** 48, 48, 42.
- **`IGNITE` no tick 64:** cai no plano 2, tick 16 do plano, quando entra G05, que tem a âncora `lâmina`.
- **`FLASH`:** alpha 0,2 ≤ 0,35.
