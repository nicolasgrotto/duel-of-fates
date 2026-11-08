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
