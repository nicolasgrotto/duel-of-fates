# Formato do storyboard das cinemáticas

Cada cinemática tem um storyboard em `docs/art-briefs/cinematics/<sequência>.md`, versionado. Ele é ao mesmo tempo:

- o brief que o Codex segue;
- a entrada do gerador `run.py cinematic <sequência>` (CN-15), como o `tools/saga/make_intro.py` lê as tabelas do `content/SAGA.md`.

Por isso o formato é rígido: as seções e os nomes de coluna abaixo são lidos pelo gerador. Regras de arte no [_base.md](_base.md).

**Toda posição, pivô, orientação e ordem de desenho vive no storyboard**, nunca em coordenadas escritas no código. O código só lê o recurso gerado.

## 1. Unidades

- **Tempo:** ticks de 60 Hz (60 ticks = 1 s).
- **Posição:** pixels da grade cinemática (1280×720), origem no canto de cima à esquerda da área 16:9.
- **Câmera:** deslocamento da camada de fundo de 1408×792 em relação ao centro, em pixels inteiros, positivo para a direita e para baixo.
- **Pivô de um desenho:** o ponto que a trilha posiciona. Nos desenhos de personagem, é a pelve (o pipeline grava o pivô de cada desenho, como no `BodyFrame`). Nos outros, é o centro do desenho, salvo uma âncora indicada na trilha.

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

### `## Trilhas`

Uma trilha é uma linha do tempo independente dentro de um plano: um papel numa camada. Várias trilhas podem dividir a mesma camada (dois personagens na camada `PERSONAGEM`, por exemplo), cada uma com os seus desenhos e tempos.

Colunas: `Trilha | Plano | Camada | Papel | Pivô de | Pivô para | Orientação | Ordem`.

- **Trilha:** id único na sequência (`T1A`, `T2B`, `T3FX`…).
- **Plano:** número da tabela "Planos".
- **Camada:** `FUNDO`, `PERSONAGEM`, `TECIDO`, `OBJETO` ou `FRENTE`.
- **Papel:** `ACTOR_A`, `ACTOR_B`, `KILLER` ou `VICTIM` nas trilhas de personagem (e no tecido ou objeto que pertence a um personagem); `—` nas outras.
- **Pivô de / para:** `x,y` onde o pivô dos desenhos da trilha fica no início e no fim do plano, com interpolação linear e posição arredondada ao pixel. Na camada `FUNDO`, `—`: o fundo segue a câmera do plano.
- **Orientação:** `direita` (o padrão; o personagem virado para a direita, como em toda fonte) ou `esquerda` (a trilha espelhada dentro da sequência, por exemplo o adversário numa intro de confronto). O espelhamento do lado direito da tela é aplicado depois, à sequência inteira.
- **Ordem:** inteiro; dentro do plano, a trilha de ordem maior é desenhada por cima. Duas trilhas do mesmo plano nunca têm a mesma ordem.

### `## Desenhos`

Colunas: `Id | Trilha | Ticks | Âncoras | Nota para o Codex`.

- **Id:** único na sequência; nome do arquivo da fonte.
- **Trilha:** id da tabela "Trilhas", ou `ponte_entrada` / `ponte_saida` (pontes, ver abaixo).
- **Ticks:** quanto tempo o desenho fica na tela, na ordem em que aparece na tabela dentro da trilha. Na mesma trilha, a soma tem que dar a duração do plano. Não há teto de desenhos: uma ação que pede intermediários a cada 1 ou 2 ticks os ganha (ajuste do autor no G-C1); o limite é a duração da sequência.
- **Âncoras:** as que o desenho precisa ter, entre `lâmina`, `lâmina2`, `cano`, `olhos` e `impacto`, ou `—`.
- **Nota para o Codex:** pose, expressão, o que muda em relação ao desenho anterior.

**Pontes (exceção declarada):**
- os desenhos das trilhas `ponte_entrada` e `ponte_saida` têm **0 tick**;
- ficam **fora** das somas dos planos e da regra de tempo mínimo;
- **não têm posição no storyboard:** no jogo, a ponte é posta sobre o rig, pela pelve dele, no instante da transição;
- uma ponte por papel em cada transição.

### `## Deixas`

Colunas: `Tick | Tipo | Parâmetros`.

- **Tick:** contado do início da sequência.
- **Tipo e parâmetros:**

| Tipo | Parâmetros |
| --- | --- |
| `SOUND` | `som=<id do banco>; volume=<dB>; tom=<fator>` (e `papel=<papel>` para a posição estéreo seguir um personagem) |
| `FLASH` | `alpha=<≤ 0,35>` |
| `SHAKE` | `amplitude=<u>; duração=<ticks>` |
| `IGNITE` | `papel=<papel>; lâmina=<1 ou 2>; ticks=<duração da ignição>` |
| `EXTINGUISH` | `papel=<papel>; lâmina=<1 ou 2>` |
| `MUSIC` | `nível=<nominal ou combate>` |
| `PARTICLES` | `receita=<id>; papel=<papel>; âncora=<âncora>` |

- **Dono da âncora:** toda deixa que usa uma âncora (`IGNITE`, `EXTINGUISH`, `PARTICLES`) diz o `papel` dono. A âncora é procurada no desenho que está na tela, naquele tick, na trilha de personagem desse papel. Com um só papel na sequência, o `papel` pode ser omitido.
- **Restauração:** uma deixa marcada com `restaura` no fim dos parâmetros toca mesmo quando a cinemática é pulada.

### `## Pontes`

Colunas: `Ponte | Papel | Desenho | Pose do rig`.

- **Ponte:** `entrada` ou `saída`.
- **Papel:** o personagem a que a ponte pertence.
- **Desenho:** id da tabela "Desenhos" (com a trilha `ponte_entrada` ou `ponte_saida`).
- **Pose do rig:** a pose a exportar em 2× por `run.py poses <id> --cinematic`: `intro_inicial` (guarda, lâmina apagada), `guarda_acesa` ou o nome de uma pose de finalização.

### `## Notas`

Texto livre: identidade, gramática da família (referência, não regra), o que não pode parecer com outro personagem.

## 3. Validação

O gerador recusa o storyboard, com o erro e a linha, quando:

1. A soma dos ticks dos planos difere de `duração`.
2. Numa trilha, a soma dos ticks dos seus desenhos difere da duração do plano da trilha. Cada trilha é conferida sozinha: várias trilhas na mesma camada são independentes.
3. A duração passa do limite do tipo (plano 06 §5.4: `INTRO` ≤ 210 ticks; `PAIR_INTRO` ≤ 360; `FINISH` ≤ 300), sem contar as transições.
4. Um desenho segura menos de 1 tick ou mais de 60, salvo os marcados com `pausa` na nota e as pontes (0 tick, sempre nas trilhas `ponte_entrada` e `ponte_saida`).
5. Um id se repete, um plano ou trilha citado não existe, ou uma trilha que não é de `FUNDO` não tem `Pivô de` e `Pivô para`.
6. Duas trilhas do mesmo plano têm a mesma `Ordem`.
7. Uma deixa com âncora não diz o `papel`, havendo mais de um papel na sequência; ou a âncora pedida falta no desenho que está na tela, naquele tick, na trilha de personagem do papel.
8. Uma transição não tem ponte para cada papel que aparece nela.
9. Em `FINISH`, falta `cobre`, `classe final` ou `precisa de kit`.

## 4. Exemplo completo: `guardian_intro` (validado à mão)

O conceito "Fundamentos" do plano 06 §9.2. O storyboard real é da CN-16.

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

### Trilhas

| Trilha | Plano | Camada | Papel | Pivô de | Pivô para | Orientação | Ordem |
| --- | --- | --- | --- | --- | --- | --- | --- |
| T1F | 1 | FUNDO | — | — | — | direita | 0 |
| T1A | 1 | PERSONAGEM | ACTOR_A | 640,520 | 640,516 | direita | 1 |
| T2F | 2 | FUNDO | — | — | — | direita | 0 |
| T2A | 2 | PERSONAGEM | ACTOR_A | 640,900 | 640,900 | direita | 1 |
| T3F | 3 | FUNDO | — | — | — | direita | 0 |
| T3A | 3 | PERSONAGEM | ACTOR_A | 600,700 | 616,700 | direita | 1 |

No plano 2 (close), o pivô da pelve fica abaixo da tela (y 900): só o rosto e o cabo aparecem.

### Desenhos

| Id | Trilha | Ticks | Âncoras | Nota para o Codex |
| --- | --- | --- | --- | --- |
| G00 | ponte_entrada | 0 | — | Ponte de entrada: em pé, em guarda, cabo apagado na mão, sobre o manequim `intro_inicial` 2× |
| BG1 | T1F | 48 | — | Escuro, faixas de luz fria verticais, poeira baixa |
| G01 | T1A | 12 | — | Frontal, simétrico: as duas mãos erguem o cabo apagado na vertical diante do rosto |
| G02 | T1A | 24 | — | O mesmo, olhos fechados, túnica assentando, cabelo parado |
| G03 | T1A | 12 | — | Respiração: ombros descem um pixel, cabo imóvel |
| BG2 | T2F | 48 | — | Fundo quase preto, sem detalhe |
| G04 | T2A | 16 | — | Close do rosto atrás do cabo, olhos fechados, polegar no acionador |
| G05 | T2A | 16 | lâmina | O mesmo; a lâmina (cor-chave) sai do emissor até a metade da tela |
| G06 | T2A | 16 | lâmina | Olhos abertos, foco; lâmina inteira |
| BG3 | T3F | 42 | — | O fundo do plano 1, mais perto |
| G07 | T3A | 10 | lâmina | Desce a lâmina para a frente, duas mãos no cabo |
| G08 | T3A | 12 | lâmina | Meio passo econômico, quadril firme |
| G09 | T3A | 20 | lâmina | Guarda compacta de duas mãos, lâmina diagonal à frente do rosto (pausa) |
| G10 | ponte_saida | 0 | lâmina | Ponte de saída: guarda acesa sobre o manequim `guarda_acesa` 2× |

### Deixas

| Tick | Tipo | Parâmetros |
| --- | --- | --- |
| 0 | MUSIC | `nível=nominal` |
| 64 | IGNITE | `papel=ACTOR_A; lâmina=1; ticks=14` |
| 64 | SOUND | `som=ignition; volume=-2; tom=1.0; papel=ACTOR_A` |
| 80 | FLASH | `alpha=0.2` |
| 138 | MUSIC | `nível=combate; restaura` |

### Pontes

| Ponte | Papel | Desenho | Pose do rig |
| --- | --- | --- | --- |
| entrada | ACTOR_A | G00 | `intro_inicial` |
| saída | ACTOR_A | G10 | `guarda_acesa` |

### Notas

Família Guardião: simétrico, frontal, aproximação lenta, sem tremor; é referência, e o storyboard real pode divergir se a identidade pedir. A luz da ignição sobe de baixo para cima e revela o rosto. Nenhum giro de lâmina (o Guardião não gira a lâmina; ART_DIRECTION, família Guardião). O gesto é calmo e controlado: nada acelerado.

### Conferência do exemplo

- **Planos:** 48 + 48 + 42 = 138 = `duração`; 138 ≤ 210.
- **Trilhas:**
  - T1F: 48; T1A: 12 + 24 + 12 = 48;
  - T2F: 48; T2A: 16 + 16 + 16 = 48;
  - T3F: 42; T3A: 10 + 12 + 20 = 42.
- **Ordens** distintas em cada plano (0 e 1).
- **Pontes** G00 e G10 com 0 tick, nas trilhas de ponte, uma por transição para o único papel.
- **`IGNITE` no tick 64:** cai no plano 2, tick 16 do plano. Na trilha T2A (papel `ACTOR_A`), é quando entra G05, que tem a âncora `lâmina`.
- **`FLASH`:** alpha 0,2 ≤ 0,35.
