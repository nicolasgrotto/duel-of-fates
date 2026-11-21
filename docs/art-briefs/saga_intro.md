# Brief: pranchas da intro da Saga

Herda [_style-base.md](_style-base.md) e [design/ART_DIRECTION.md](../../design/ART_DIRECTION.md). Roteiro aprovado no G-5: `content/SAGA.md`, "Intros por caminho" (AT-73). Sistema de cenas: AT-76 (`CutsceneData`, `CutscenePanel`, tela `cutscene`). Imagens: AT-77 (Codex), depois da aprovação deste brief.

> Antes de levar ao gerador, reescreva em inglês e descreva tudo como ficção científica sombria original. Nenhum nome do jogo no prompt.

## Formato

- Grade final de **640 × 360**, com margem para a câmera: cada camada é entregue em **704 × 396** (32 px de folga em x e 18 em y de cada lado), desenhada em **2816 × 1584** (4 px de fonte por pixel final) e reduzida pelo pipeline.
- Três camadas por prancha, cada uma num arquivo com fundo magenta #FF00FF puro (a camada de fundo é opaca, sem magenta):
  - **fundo** (céu, horizonte, estruturas distantes; paralaxe 0,2);
  - **meio** (arquitetura, multidão em silhueta; paralaxe 0,6);
  - **frente** (personagens e chão próximo; paralaxe 1,0).
- Pixel art limpa, sem antisserrilhado, contorno tingido, sombreamento em três tons, paleta limitada por prancha (cerca de 16 cores).
- Arquivos: `art/source/saga_intro/<caminho>_<n>_<camada>.png` (`aurora_1_far.png`, `aurora_1_middle.png`, `aurora_1_front.png`…). Descartes e prompts em `art/source/saga_intro/prompts.md` e `_revisao.md`.

## Regras

- **Protagonista sem rosto definido:** sempre de costas, em contraluz ou com o rosto fora do quadro. O traje é neutro (manto escuro genérico), porque a aparência é escolhida na criação; a lâmina aparece na cor-padrão do caminho e a apresentação a tinge pela escolha do jogador.
- **Aurora e Eclipse com paletas próprias, sem moral:** Aurora em azuis frios, verdes da floresta e luz clara; Eclipse em vinhos, âmbar e cinzas de pedra. Vermelho não é vilão e azul não é herói; nenhuma prancha sugere que um caminho é o certo.
- **Nada mais claro que uma lâmina:** o ponto mais luminoso de cada prancha é uma lâmina, o Anel ou um sinal de rota; céu e luzes de cidade ficam abaixo dessa luminância.
- **Sem texto, letras, emblemas, insígnias, logos ou símbolos** em bandeiras, armaduras, naves ou paredes. Imagem com símbolo é descartada, nunca retocada.
- **Personagens do elenco** pelos retratos e corpos aprovados (Ancião, Guardião, Soberano, Sombra Desperta, Ceifador), em escala de cena: silhuetas legíveis, sem close de rosto.
- Nada da franquia: nenhuma nave, capacete, arquitetura ou composição reconhecível.

## Caminho Aurora

| # | Composição | Quem aparece | Ambiente e arena de referência | Paleta | Camadas |
| --- | --- | --- | --- | --- | --- |
| 1 | O Anel Orbital visto de longe, as rotas acesas como fios de luz que saem dele | Ninguém | Espaço e órbita; arena Anel Orbital | Azul-noite, ciano das rotas | fundo: estrelas e planeta; meio: o Anel; frente: fios de rota |
| 2 | Plataforma com postos imperiais e uma fila de presos entre guardas | Guardas do império e presos da Aurora em silhueta | Plataforma industrial; arena Plataforma de Refino | Cinza-aço, laranja de alerta | fundo: chaminés e névoa; meio: posto e fila; frente: grade e guardas |
| 3 | Clareira da Floresta Lumínica, cavaleiros reunidos em roda | Ancião ao centro, cavaleiros em silhueta | Floresta noturna luminosa; arena Floresta Lumínica | Verdes frios, branco-azulado | fundo: copas; meio: roda de cavaleiros; frente: raízes e o Ancião |
| 4 | O protagonista de costas diante do Ancião, recebendo a lâmina acesa | Ancião, protagonista sem rosto | Mesma clareira, mais perto | Verdes, luz da lâmina | fundo: clareira; meio: Ancião; frente: protagonista de costas |
| 5 | Plataforma de Refino ao entardecer; o Guardião espera em guarda | Guardião ao fundo, protagonista de costas em primeiro plano | Arena Plataforma de Refino | Âmbar do pôr do sol, aço | fundo: céu; meio: Guardião; frente: protagonista e piso |
| 6 | O Anel escurecido, espaço vazio para o letreiro | Ninguém | Órbita | Azul profundo | fundo: Anel apagado; meio e frente: vazios (só magenta) |

## Caminho Eclipse

| # | Composição | Quem aparece | Ambiente e arena de referência | Paleta | Camadas |
| --- | --- | --- | --- | --- | --- |
| 1 | O Anel Orbital de longe, rotas acesas cortadas por sombras de naves | Ninguém | Órbita; arena Anel Orbital | Âmbar das rotas, vinho do espaço | fundo: estrelas; meio: o Anel; frente: sombras de naves |
| 2 | Salão da Cidadela do Eclipse; o Soberano de pé ao fundo | Soberano, Sombra Desperta ajoelhada | Arena Cidadela do Eclipse | Vinho, pedra fria, dourado contido | fundo: salão; meio: Soberano; frente: Sombra Desperta |
| 3 | Fila de aprendizes; a Sombra Desperta para diante de um deles | Sombra Desperta, aprendizes em silhueta, protagonista sem rosto | Pátio da Cidadela | Cinza-pedra, vinho | fundo: arcos; meio: fila; frente: Sombra Desperta e protagonista de costas |
| 4 | Celas da Aurora sob luz fria, na fronteira da floresta | Agentes do Eclipse presos, em silhueta | Borda da Floresta Lumínica | Verde frio, sombras vinho | fundo: árvores; meio: celas; frente: grades |
| 5 | Salinas de Vidro ao meio-dia; o Ceifador gira o bastão | Ceifador ao fundo, protagonista de costas em primeiro plano | Arena Salinas de Vidro | Branco-sal, âmbar | fundo: horizonte; meio: Ceifador; frente: protagonista e sal rachado |
| 6 | O Anel escurecido, espaço vazio para o letreiro | Ninguém | Órbita | Vinho profundo | fundo: Anel apagado; meio e frente: vazios |

As legendas, as durações (31 s por intro) e a música (`saga_intro_aurora`, `saga_intro_eclipse`) estão no roteiro e nos dados; nenhuma imagem leva texto.

## Opcional: pranchas dos quatro finais (o autor decide)

Uma prancha por final, nas mesmas regras e camadas, para a tela de final da Saga (que hoje mostra só texto, como a da História).

| Final | Composição |
| --- | --- |
| O Anel em Guarda | Cavaleiros da Aurora em vigília num mirante do Anel; o protagonista de costas no primeiro posto |
| O Anel Aberto | Cais do Anel aberto, equipes de manutenção e resgatados descarregando juntos; nenhum comando à vista |
| O Selo do Eclipse | A Sombra Desperta diante do santuário selado; naves de refugiados partindo ao longe |
| A Clareira Livre | Clareira com equipes trabalhando na linha civil; o protagonista de costas, lâmina apagada |

## Cena de teste

`data/cutscenes/cutscene_test.tres` usa três pranchas provisórias geradas por código (`tools/art/make_cutscene_test.py`) com as mesmas camadas e margens deste formato. Capturas em `build/inspect/76/`.
