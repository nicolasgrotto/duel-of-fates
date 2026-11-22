# Mockups no Claude Design

Task 33. Este documento diz o que cada mockup precisa mostrar **antes** de qualquer tela ser implementada (tasks 48 a 51). O autor gera os mockups no Claude Design a partir daqui, compara com os critérios de aprovação de cada tela e aprova ou pede ajuste. Nenhum código muda nesta task.

**Aprovado pelo autor em 08/11/2026.** A task 48 (fundos, Codex) pode começar, e as tasks 49 a 51 implementam a partir das pranchas.

## Regras para todos os mockups

- **Mesma família.** As telas novas estendem o tema tático aprovado na 1.1 (design/UI_UX.md, "Componentes táticos"). Nada de tema novo, cor fora do `UiPalette` ou segunda fonte.
- **Fonte:** Oxanium para todo texto, em alta resolução. As setas das dicas vêm de `DuelArrows`.
- **Cores:** só tokens do `UiPalette`: `background` #05070d, `text` #e8ecf5, `secondary` #8a94ab, `accent` #9fb4d9, `danger` #e5484d, `aurora` #5aa2ff, `eclipse` #ff4458, `potential` #d9b45a, `tactical_ground` #060b16, `tactical_panel` #0b1424, `tactical_raised` #12203a, `tactical_line` #223555, `tactical_line_strong` #3a5078, `tactical_muted` #a3aec6, `tactical_dim` #7f8aa3, `menu_blade_a` #7fe4ff, `menu_blade_b` #ffb34a.
- **Tamanho:** desenhar em 1920×1080 e conferir uma cópia em 1280×720. Texto de leitura com no mínimo 27 px em 1080p (18 px em 720p); rótulos com no mínimo 21 px em 1080p (14 px em 720p).
- **Imagens de interface na grade:** molduras, ícones e fundos em pixel art, com pixel de 3 px em 1080p (2 px em 720p), ampliados sem suavização (decisão D3). Texto fica fora da grade.
- **Sem moral nas cores:** Aurora e Eclipse são tema de interface por Caminho, nunca "bom" e "mau". Vermelho não é cor de vilão.
- **Sem franquia:** nenhuma marca, logo, emblema, insígnia, símbolo ou termo de franquia. O título é **DUEL OF FATES** (decisão do autor registrada em docs/tasks/_revisao-marca.md).
- **Dois idiomas:** cada mockup mostra a versão em português e, ao lado ou numa segunda prancha, a versão em inglês com os textos mais longos. Nenhuma linha pode cortar ou quebrar fora do lugar em inglês.
- **Três entradas:** teclado, controle e mouse. O mockup mostra o rodapé de dicas no formato `Tecla  ação · Tecla  ação`, gerado pelos atalhos atuais (exemplo de teclado abaixo de cada tela; o de controle usa os ícones de botão).
- **Estados obrigatórios** em toda lista: normal (`secondary`), em foco (`text` com o traço curto de destaque à esquerda), selecionado/confirmado, bloqueado (texto `tactical_dim`, com motivo escrito, nunca só cor) e, quando houver, desabilitado.
- **Efeitos reduzidos:** para cada tela com movimento, uma nota de como fica com `reduced_effects` (partículas e parallax reduzidos, sem piscar rápido).
- **Componentes existentes primeiro** (`ui/widgets/`): `MenuList` (listas, traço de foco, volta ao topo), `ControlHints` e `KeyFooter`/`Keycap` (rodapé), `TacticalHeader`, `TacticalList`, `InfoChip`/`HudChip`, `StatBar`, `LevelPips`, `StatusGlyph`, `AttributeBars`, `ObjectiveCard`. Um widget novo só entra se o mockup mostrar que nenhum destes serve.

## Dados reais para usar nos mockups

Use estes valores, não texto de exemplo:

- **Nome mais longo:** Duelista de Coldre / Holster Duelist. Segundo mais longo: Sombra Desperta / Awakened Shadow.
- **Três poderes com nomes longos:** Singularidade Devastadora / Devastating Singularity, Telecinese em Massa / Mass Telekinesis, Instinto Superior / Higher Instinct.
- **Lutador com conjunto completo:** Sombra Desperta: Poder · Raio, Frente + Poder · Puxão, Trás + Poder · Estrangular, e três técnicas (Frente, Trás e No ar + Habilidade).
- **Descrição de poder mais longa** (para caixas de detalhe): "Esquiva de lâminas corpo a corpo e abre uma resposta curta. Poderes e áreas passam; dano de poder encerra." / "Evades aimed melee blade attacks and opens a brief counter. Powers and areas get through; power damage ends it."
- **Secreto bloqueado:** linha "Libera: <requisito>" / "Unlocks: <requirement>" com o requisito real do Predestinado.
- **Arena:** nome e frase de uma arena real (`ARENA_*`), com a miniatura atual (`ArenaThumbnail`).

---

## 1. Menu principal

**Propósito.** Primeira tela depois da abertura: escolher o que jogar sem ler instruções. Base da task 49.

**Conteúdo obrigatório (hoje em `screens/menu/main_menu.gd`):**

- Emblema das lâminas cruzadas (`MenuEmblem`: ciano-gelo e âmbar, faíscas no cruzamento, ignição ao abrir, horizonte e poeira).
- Título `DUEL OF FATES` e frase `UM DUELO DE LÂMINAS DE ENERGIA` / `A DUEL OF ENERGY BLADES`.
- Nome do grupo atual entre a frase e a lista (maiúsculas), vazio na raiz.
- Lista centralizada. Raiz: Jogar, Aprender, Extras, Opções, Sair (Sair não existe na Web).
- Grupos e submenus, todos terminando em Voltar:
  - **Jogar:** História, Duelar, Batalhas, Modos especiais.
  - **Duelar:** 1 Jogador, 2 Jogadores, CPU vs CPU.
  - **Batalhas:** Arcade, Sobrevivência, Caçada a chefes.
  - **Modos especiais:** Operações, Combate de naves.
  - **Aprender:** Tutorial, Treinos guiados, Treino, Desafio de parry, Controles. **Treinos guiados:** Esquiva de precisão, Exaustão, Disputa de lâminas.
  - **Extras:** Desafios, Galeria de poderes e execuções, Galeria da História, Exibição. **Desafios:** os quatro desafios atuais. **Galeria:** Poderes, Execuções. **Exibição:** Duelo de exibição, Sequência de exibição.
- Versão do jogo no canto (`application/config/version`).
- Rodapé: `↑ ↓  Mudar · Enter  Confirmar · Esc  Voltar`.

**O que o mockup acrescenta (task 49):** fundo em parallax de estrelas e nebulosa em blocos de cor (sem degradê contínuo), partículas discretas, pulso de luz no cruzamento, cursor em forma de lâmina no lugar do traço, transição entre grupos.

**Estados:** raiz; um grupo (Jogar); um submenu de terceiro nível (Duelar), com o nome do submenu no lugar do grupo; item em foco; Web sem Sair; efeitos reduzidos.

**Textos PT / EN:** Jogar / Play · Aprender / Learn · Extras / Extras · Opções / Options · Sair / Quit · Voltar / Back · Modos especiais / Special modes · Caçada a chefes / Boss hunt · Galeria de poderes e execuções / Powers and finishers gallery (conferir as chaves `MENU_*` em localization/strings.csv para o texto exato).

**Pranchas pedidas:** raiz em 1080p PT; Jogar › Duelar em 1080p EN; raiz em 720p PT; quadro da transição entre grupos; versão com efeitos reduzidos.

**Critérios de aprovação:**

1. O emblema continua sendo a única imagem de destaque; o fundo nunca compete com ele nem com o texto.
2. Toda opção atual aparece no grupo certo, com Voltar no fim, e o caminho até cada modo tem no máximo três níveis.
3. O cursor de lâmina não empurra o texto centralizado.
4. Lista e rodapé legíveis em 720p, nos dois idiomas.
5. Nenhuma luz da cena é mais forte que as lâminas do emblema.

---

## 2. Seleção de lutador

**Propósito.** Escolher lutador, visual, lâmina, variante, poderes e arena, entendendo o que muda na forma de jogar. Base das tasks 46, 47 e 50.

**Conteúdo obrigatório (hoje em `screens/select/character_select.gd`):**

- Título do passo: `ESCOLHA SEU LUTADOR` → `ESCOLHA O ADVERSÁRIO` → `ESCOLHA A ARENA`; no Treino `ESCOLHA O BONECO`; em 2 Jogadores `JOGADOR 1 · ESCOLHA` e `JOGADOR 2 · ESCOLHA`; em CPU vs CPU `LUTADOR 1 · ESCOLHA` e `LUTADOR 2 · ESCOLHA`.
- **Esquerda:** lista começando por Aleatório, secretos liberados no fim, rolagem quando passa do espaço.
- **Centro:** nome; descrição curta em destaque (uma ou duas linhas); `Estilo · …`; `Caminho · Aurora/Eclipse` na cor do lado; `Traço · …`; `Habilidade · …`; título **Poderes** com até quatro linhas (`Poder · …`, `Frente + Poder · …`, `Trás + Poder · …`, `Poder + Habilidade · …`); até três técnicas (`Frente + Habilidade · …`, `Trás + Habilidade · …`, `No ar + Habilidade · …`); `Conjunto: Base/Personalizado`; seis barras de atributo (`AttributeBars`, potencial dos secretos em `potential`).
- **Direita:** lutador vivo em guarda com a lâmina acesa (`FighterPreview`, o rig real); `Variante · Aurora/Eclipse` (só o Predestinado, quando liberado); `Visual · Nome (n/N)`; `Lâmina · Nome (n/N)`; `Libera: …` com o próximo requisito.
- **Editor de poderes** (tecla `P`, em Duelar, 2 Jogadores e Treino): substitui a coluna central com uma linha `‹ Poder ›` por espaço, as técnicas, `Voltar ao conjunto base` e `Pronto`.
- **Passo da arena:** lista com Aleatória, nome, frase e miniatura.
- Rodapé: `↑ ↓  Mudar · ← →  Lâmina · C  Visual · V  Variante · P  Poderes · Enter  Confirmar · Esc  Voltar` (no editor: `← →  Trocar poder`).

**O que o mockup acrescenta (task 50):** painel com moldura e tema por Caminho (tokens), retrato animado (base da task 46), ícones de poder de 16×16 ao lado de cada linha de poder (task 47), barras segmentadas com brilho.

**Estados:** lutador comum em foco; secreto bloqueado com "Libera:"; Aleatório em foco (sem retrato, sem barras); editor aberto com um poder trocado (`Conjunto: Personalizado`); 2 Jogadores no passo do J2 (mostrar de quem é a vez); passo da arena; Caminho Aurora e Caminho Eclipse lado a lado.

**Pranchas pedidas:** Duelista de Coldre em 1080p PT; Sombra Desperta em 1080p EN (conjunto completo e nomes longos); Predestinado com variante; editor de poderes; passo da arena; uma em 720p para conferir corte de texto.

**Critérios de aprovação:**

1. Todo dado listado acima aparece, sem perder função (conferir linha a linha com `character_select.gd`).
2. O lutador vivo continua sendo o centro de atenção; moldura e retrato não o escondem.
3. Os ícones de 16×16 são distintos entre si e nunca substituem o nome do poder.
4. Tema Aurora/Eclipse muda só detalhes de interface (borda, traço, título), com o mesmo peso visual nos dois.
5. "Duelista de Coldre", "Holster Duelist" e "Devastating Singularity" cabem sem corte em 720p.
6. Estado bloqueado legível sem cor.

---

## 3. HUD do duelo

**Propósito.** Ler vida, Vigor, Fluxo e rounds sem tirar os olhos da luta. Base da parte de HUD da task 51.

**Conteúdo obrigatório (hoje em `presentation/hud/` e design/UI_UX.md, "HUD do duelo"):**

- Nomes nas pontas (ou `J1 · Nome` / `P1 · Name` em 2 Jogadores).
- Vida espelhada, presa à borda, esvaziando para o centro; abaixo de 25% em `danger` e piscando devagar; barra fantasma do dano recente.
- Vigor mais fino em `accent`; recusa (vermelho por ~0,3 s); exausto em `exhausted` com contorno pulsando.
- Fluxo (com Poderes) na cor do Caminho; marcas de custo alto com a cor própria de cada poder caro (Tempestade, Repulsão Suprema, Fratura, Telecinese em Massa, Santuário, Ira, Instinto Superior, Singularidade Devastadora).
- Marca de ferimento ao lado do nome: `Braço ferido` / `Wounded arm`, `Perna ferida` / `Wounded leg`.
- Rounds em quadrados pequenos.
- Mensagens centrais curtas: `ROUND 1`, `ROUND FINAL` / `FINAL ROUND`, `K.O.`, `A SOMBRA DESPERTA` / `THE SHADOW AWAKENS`.
- Faixa do modo no topo, quando houver: `ARCADE · LUTA 2 DE 7 · BASTIÃO`, `SOBREVIVÊNCIA · VITÓRIAS 3 · RECORDE 7`, capítulo da História, tempo dos desafios, fase da Caçada.
- Rodapé discreto com a dica de pausa.
- Medidas atuais em 1080p: barras com 36% da largura e margem de 56 px; vida 10 px, Vigor 5 px; tudo abaixo de 10% da altura.

**O que o mockup acrescenta (task 51):** a moldura dos menus aplicada às barras e aos nomes, sem crescer a altura.

**Estados:** começo do round (cheio); meio da luta com dano fantasma; vida baixa piscando; exausto; Fluxo com uma marca acesa e outra apagada; ferimento; 2 Jogadores; faixa de Arcade; mensagem `K.O.`.

**Pranchas pedidas:** duelo real capturado em 1080p (Guardião × Sombra Desperta) com o HUD por cima, PT; o mesmo em EN; 720p; um quadro com a faixa do Arcade e ferimento.

**Critérios de aprovação:**

1. HUD inteiro abaixo de 10% da altura, e o centro da tela livre.
2. Vida e Vigor legíveis em 720p; vida baixa e exaustão reconhecíveis sem cor.
3. A moldura não fica mais clara que as lâminas nem chama mais atenção que a luta.
4. Sem números de dano.

---

## 4. Pausa

**Propósito.** Parar, consultar golpes e sair sem perder o lugar.

**Conteúdo obrigatório (hoje em `screens/pause/pause_screen.gd`):** overlay escuro sobre o duelo congelado; título `PAUSADO` / `PAUSED`; Continuar / Continue; Lista de golpes / Move list (em 2 Jogadores, uma por jogador: `Lista de golpes · J1` / `Move list · P1`); Reiniciar duelo / Restart duel; Sair para o menu / Quit to menu. Rodapé com Confirmar e Voltar. A Lista de golpes abre a tela `GOLPES · NOME` em duas colunas (comando e descrição), com as teclas do jogador daquela lista.

**Estados:** pausa de 1 jogador; pausa de 2 Jogadores (duas listas); item em foco; lista de golpes aberta com a Sombra Desperta (poderes segurados marcados).

**Pranchas pedidas:** pausa 1080p PT sobre um duelo; pausa 2 Jogadores EN; lista de golpes 1080p PT; 720p da lista de golpes.

**Critérios de aprovação:**

1. A luta congelada continua visível atrás, escurecida, e o título é o elemento mais claro.
2. A lista de golpes cabe sem rolagem cortada em 720p nos dois idiomas.
3. Mesma lista, traço e rodapé do menu.

---

## 5. Opções

**Propósito.** Ajustar idioma, jogo, som, vídeo e controles com a mudança aplicada na hora.

**Conteúdo obrigatório (hoje em `screens/options/options_screen.gd`):** título `OPÇÕES` / `OPTIONS`; lista `Opção · valor` com: Idioma, Dificuldade, Efeitos (Normais/Reduzidos), Replay do golpe final, Introdução dos lutadores, Finalizações, Poderes, Segurar para disputar J1, Segurar para disputar J2, Volume geral, Música, Efeitos sonoros (passos de 10%), Tela cheia e V-Sync (fora da Web), Teclado (preset Padrão/Setas/Personalizado), Teclas e botões, Vibração, Voltar. Rodapé: `↑ ↓  Mudar · ← →  Ajustar · Enter  Confirmar · Esc  Voltar`.

**Estados:** item em foco com valor; valor ligado e desligado; volume no meio da escala; versão Web (sem Tela cheia e V-Sync); idioma recém-trocado (todo texto já no novo idioma).

**Pranchas pedidas:** 1080p PT; 1080p EN; 720p PT; versão Web.

**Critérios de aprovação:**

1. Toda opção atual aparece, com o valor legível ao lado, e nenhuma linha corta em inglês em 720p.
2. Ligado e desligado distinguíveis sem cor (texto do valor).
3. Agrupamento visual (Jogo, Som, Vídeo, Controles) só se não esconder nenhuma opção nem mudar a navegação por setas.

---

## Entrega dos mockups

- O autor gera cada prancha no Claude Design, salva as aprovadas em `docs/art-briefs/mockups/` (fora do pacote do jogo) e registra aqui, em cada tela, a data e a versão aprovada.
- A task 48 (fundos de menu e arenas, Codex) só começa depois de o menu principal ter mockup aprovado; as tasks 49, 50 e 51 implementam a partir das pranchas aprovadas.
- Qualquer ajuste de regra visual que sair dos mockups entra em design/UI_UX.md antes da implementação.

---

# Leva de 26/11/2026: menus do Combate em plataformas e da Saga (AT-70)

Mesmas regras de cima ("Regras para todos os mockups"). As pranchas desta leva saem no Claude como artefato do tipo Design; os links ficam em "Entrega das pranchas da AT-70". Portão **G-3**: **aprovado pelo autor em 28/11/2026**, com os ícones de modo provisórios. As AT-85 (Plataformas) e AT-88 (Saga) implementam a partir das pranchas. Nenhum código muda nesta task.

**Base reaproveitada.**

- O console de Operações (`screens/infiltration/infiltration_menu.gd`: `TacticalHeader`, `TacticalList` com ícone de estado, `MissionPreview`, `InfoChip`, `TacticalPill`, `KeyFooter`).
- O mapa de setores (`screens/space/sector_map.gd`).
- `PathPanel`, `PortraitFrame` e `ObjectiveCard`.
- Os estilos `Hunt*`, `Tactical*` e `PowerNode` do tema central.

Nenhum widget novo, salvo onde a tela disser.

**Dados reais desta leva.**

- **Fases, na ordem do menu:** Tutorial, Condutos do Refino / Refinery Conduits, Minas Cruzadas / Crossfire Mine, Telhados Suspensos / Suspended Rooftops, Passagem da Forja / Forge Passage, Convés em Voo / Skyborne Deck.
- **Objetivo mais longo:** "Solte as três travas do portão" / "Release the three gate locks".
- **Capítulo mais longo:** "CAPÍTULO 8 · Onde corre o Fluxo" / "CHAPTER 8 · Where the Flow Runs".
- **Batida:** "Pelo Telhado Neon" / "Over the Neon Rooftop".
- **Escolha:** "Dividir as rotas com as equipes" / "Share the routes with the teams".

## 6. Combate em plataformas: menu do modo

**Propósito.** Escolher a fase e o lutador e ver o que a fase pede antes de entrar.

**Conteúdo que existe hoje** (`screens/side/side_menu.gd`):

- título `Combate em plataformas` / `Platform Combat`;
- lista de 560 px: Tutorial, as cinco fases, `Lutador · {nome}` e `Cor da lâmina · {nome}` em ciclo (← →), Voltar;
- cartão com retrato de 112 px, título, briefing (`SIDE_*_BRIEF`), `Melhor tempo · {t} s` e `Mini-chefe · {nome}`;
- dica de cor (`SIDE_COLOR_HINT`) e aviso de falha do save (`SIDE_SAVE_FAILED`).

**O que a prancha acrescenta:**

- **Lista** no estilo `TacticalList`, com ícone de estado por fase: nova, concluída e cápsulas `n/total` (uma por seção).
- **Prévia da fase:** miniatura da arena (`ArenaThumbnail`) com o traçado das seções desenhado por cima (linha e marcas de seção, sem texto na imagem).
- **Objetivos da fase:** lista curta, um por seção, com o ícone do tipo (alcançar, limpar, acionar, destruir, resgatar, segurar, fuga, mini-chefe).
- **Inimigos:** as placas de armadura dos tipos presentes e o mini-chefe com retrato.
- **Lutador:** retrato e ícones de poder do conjunto (`PowerNode` pequeno).
- **Cor da lâmina:** amostra da cor ao lado do nome. Bloqueada, mostra "Libera: todas as cápsulas de {fase}".
- **Rodapé** `KeyFooter`: `↑ ↓  Mudar · ← →  Ajustar · Enter  Jogar · Esc  Voltar`.

**Estados:**

- fase nova;
- fase concluída, com 3/5 cápsulas e melhor tempo;
- fase com todas as cápsulas (cor liberada);
- Tutorial em foco (sem cápsulas nem chefe);
- lutador trocado;
- cor bloqueada com motivo;
- efeitos reduzidos (prévia sem animação).

**Critérios de aprovação:**

1. Tudo que existe hoje continua visível, incluindo melhor tempo, mini-chefe, lutador e cor.
2. O estado de cada fase se lê sem depender da cor (texto ou contagem).
3. Lista, cartão e rodapé cabem em 720p nos dois idiomas, com o nome mais longo (Duelista de Coldre).
4. A prévia nunca é mais clara que uma lâmina.

## 7. Combate em plataformas: pausa e resultado

**Conteúdo que existe hoje** (`screens/side/side_overlay.gd`):

- **Pausa:** Continuar, Reiniciar fase, Fases. Dentro da Saga, só Continuar e Voltar.
- **Resultado:** `Tempo · {t} s    Dano · {d}    {cápsula}`, Reiniciar fase, Próxima, Fases.
- **Título:** `Fase concluída` ou `Tentativa encerrada`.

**O que a prancha acrescenta:**

- **Na pausa:** o cartão do objetivo atual e o progresso das seções (`n de 5`).
- **No resultado:**
  - cápsulas por seção (ícones cheios e vazios);
  - objetivos cumpridos;
  - melhor tempo, com marca de recorde;
  - motivo da falha, quando houver ("O tempo da fuga acabou" / "The escape timer ran out");
  - "Próxima" em destaque, quando existir.

**Estados:**

- pausa no meio da seção 3;
- resultado vitorioso com recorde;
- resultado vitorioso sem todas as cápsulas;
- falha na fuga;
- versão dentro da Saga (só Continuar e Voltar).

**Critérios de aprovação:**

1. A luta congelada continua visível e escurecida.
2. O motivo da falha é escrito em texto.
3. Nenhum botão some em 720p EN.

## 8. Combate em plataformas: cartão de objetivo no HUD

O cartão já existe (`ObjectiveCard`, AT-79): `SEÇÃO n DE m` e a frase do objetivo, com barra de progresso para segurar, fuga e dispositivos.

A prancha mostra:

- os oito tipos de objetivo;
- o contador de dispositivos ("2 de 3");
- a contagem regressiva da fuga;
- a troca de seção: o cartão sobe e o novo entra (com efeitos reduzidos, a troca é sem deslize).

**Critério:** o cartão nunca cobre vida, Vigor ou Fluxo e se lê em 720p a um metro.

## 9. Saga: hub com mapa dos capítulos

**Conteúdo que existe hoje** (`screens/saga/saga_hub.gd`):

- coluna centralizada com uma lista de 530 px: Continuar Saga, Nova Saga, Tutorial da Saga, Voltar;
- cartão de 680 × 300 px: retrato de 110 px do personagem-base do estilo, título, corpo e dica;
- textos `CAPÍTULO n · título`, `Próxima batida · {batida}` e `Caminho e equipamento · {caminho} · {arma}`;
- aviso de save (`SAGA_SAVE_ERROR`).

Cada página recarrega a cena com fade.

**O que a prancha acrescenta:**

- **Mapa dos 9 capítulos**, com os dados de `SagaProgress.map()`:
  - uma faixa por capítulo, com número e título;
  - as batidas como ícones do modo (duelo, plataformas, operações, naves, caçada, escolha, cena), cada uma marcada como concluída, atual ou bloqueada;
  - marcos nos capítulos 3 e 6.
- **Próxima batida** em destaque, com o cartão da tela 10 ao lado.
- **Tema do caminho** (Aurora ou Eclipse) só na moldura e nos detalhes, sem moral.
- **Retrato do protagonista** (tela 12) no lugar do retrato do personagem-base.

**Estados:**

- primeiro acesso, com só o capítulo 1 aberto;
- meio do capítulo 5;
- capítulo concluído;
- Saga concluída;
- os dois caminhos;
- save com erro.

**Critérios de aprovação:**

1. Os 9 capítulos aparecem sem rolagem em 1080p.
2. Em 720p, só o mapa rola, e o capítulo atual fica sempre à vista.
3. Capítulo bloqueado mostra o motivo por escrito ("Conclua o capítulo 4").

## 10. Saga: cartão da próxima batida e briefing

**Conteúdo de hoje:** título e briefing da batida; Jogar tutorial do modo (quando houver); Iniciar batida; Voltar ao hub; resposta da opção em foco nas escolhas.

**O que a prancha acrescenta:**

- modo da batida (ícone e nome);
- objetivo;
- condição de vitória (por exemplo, "Vença em até 100 s");
- equipamento disponível (lâmina ou blaster, poderes);
- recompensa (pontos de atributo e de habilidade).

**Estados:**

- batida de plataformas;
- caçada com condição;
- batida de naves;
- escolha com duas opções, uma delas bloqueada com o motivo ("Exige: rotas divididas e vigília conjunta").

## 11. Saga: resultado, escolha e equipamento

- **Resultado:** `Batida concluída` ou `Tentativa encerrada`, motivo da falha, recompensa recebida, "Próxima batida" em destaque e Voltar ao hub.
- **Escolha:** cada opção com a consequência imediata em uma linha; a opção bloqueada mostra o motivo.
- **Painel de equipamento:** quatro entradas (Atributos, Poderes, Arsenal, Hangar), cada uma com um resumo (pontos livres, poderes equipados, arma, nave). Elas abrem as telas da História no contexto da Saga.

**Critério:** dentro da Saga, nenhuma tela da História aparece com texto de História. A criação diz "NOVA SAGA", não "NOVA CAMPANHA".

## 12. Saga: retrato em camadas e prévia viva

- **Retrato do protagonista** (`ProtagonistPortraitView`, AT-74): aparece no hub, no equipamento e na criação, com a moldura `PortraitFrame`.
- **Prévia viva** (`FighterPreview`): aparece só na criação e no Arsenal.

A prancha mostra o retrato com dois cabelos, barba e traje diferentes, nos dois caminhos.

**Critérios de aprovação:**

1. O retrato se lê bem em 64 e em 110 px.
2. Nenhuma luz do retrato passa a de uma lâmina.

## 13. Saga: criação, epílogo e cena

- **Criação em contexto Saga:**
  - título "NOVA SAGA" / "NEW SAGA";
  - escolha do caminho com a prévia da intro (o primeiro quadro da cena da AT-76);
  - estilo, aparência e dificuldade;
  - confirmação de substituição quando já existe uma Saga em andamento.
- **Epílogo:** a tela de final, com o texto do final e a linha de testemunha. Sem pranchas dos finais (decisão do autor de 28/11/2026).
- **Quadro de cena** (AT-76):
  - letterbox;
  - legenda centralizada embaixo, com a fala;
  - dica de pular no canto (`Esc  Pular` / `Esc  Skip`);
  - barra de avanço discreta.

**Critérios de aprovação:**

1. A legenda cabe em duas linhas em 720p EN.
2. A dica de pular não compete com a legenda.

## Entrega das pranchas da AT-70

Cada tela tem quatro variantes: 1080p PT, 1080p EN com os textos mais longos, 720p e a nota de efeitos reduzidos. Pranchas (28/11/2026, artefato privado do autor, tipo Design): <https://claude.ai/artifact/P7WVydaScMLbdJwfAsVf3o>. Telas 6, 7 e 8 em `Main` e `SideResult`; 9 em `SagaHub`; 10 e 11 em `SagaBeat`; 12 e 13 em `SagaCreate`; 720p em `Side720` e `Hub720` (a mesma tela em 2/3, em inglês). Idioma, caminho e variante ficam nos ajustes (Tweaks) de cada quadro, e as notas de efeitos reduzidos ficam no canvas. Os ícones de modo no mapa são abreviações provisórias; os definitivos são pixel art na grade (D3), na AT-88.
