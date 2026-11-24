# UI / UX — Interface

Segue [ART_DIRECTION.md](ART_DIRECTION.md). Regras de jogo em [GAME_DESIGN.md](../GAME_DESIGN.md).

## Princípios

- **Minimalista**: só o que o jogador precisa agora.
- **Cinematográfica**: muito espaço vazio, texto centralizado, letras espaçadas nos títulos, transições suaves (fades curtos, letterbox).
- **Legível**: contraste alto, texto de dica com no mínimo ~18 px em 720p.
- **Pouco intrusiva**: durante o duelo, a UI fica nas bordas e nunca cobre a área de luta. HUD com no máximo ~10% da altura da tela.
- **Uma fonte**: Oxanium. As setas das dicas (← ↑ → ↓), que a Oxanium não tem, vêm de `DuelArrows`, fallback mínimo desenhado no traço e nas medidas dela (não é uma segunda família: só quatro glifos). Cores do tema: fundo `#05070d`, texto `#e8ecf5`, secundário `#8a94ab`, destaque `#9fb4d9`, perigo `#e5484d`, Aurora `#5aa2ff`, Eclipse `#ff4458`.
- **Sem números de dano** na tela. Números ficam no debug (F3).

## Idiomas

Português (padrão) e inglês, escolhidos nas Opções e salvos. Todo texto de tela vem das tabelas de tradução por chave, com marcadores (`{name}`, `{light}`). Frase nova entra nos dois idiomas no mesmo commit; o inglês não pode cortar rodapés, listas ou linhas da HUD. Glossário em [DESIGN.md](../DESIGN.md#identidade).

## Navegação

- Listas verticais e centralizadas. Cima/baixo mudam a opção; a lista dá a volta. Confirmar entra; voltar sai.
- Opção selecionada: cor de texto principal com um traço curto de destaque à esquerda; as outras em cor secundária.
- Teclado, gamepad, mouse e toque navegam igual. Dicas de controle no rodapé no formato `Tecla  ação`, separadas por `·`, sempre geradas a partir dos bindings atuais e do tipo de controle em uso (ícones do gamepad quando for o caso; nome do botão da tela no toque, ver [Toque](#toque-celular-e-tablet-no-navegador)).
- O menu lembra de onde o jogador saiu.

## Telas

### Componentes táticos (versão 1.1)

Menus e HUD de Operações e naves usam a mesma família, com tokens de `UiPalette` e tipos do `main_theme.tres`, sem valores soltos: fundo `tactical_ground` #060b16, painel `tactical_panel` #0b1424, elevado `tactical_raised` #12203a, borda `tactical_line` #223555 e `tactical_line_strong` #3a5078, texto `text`, apoio `tactical_muted` #a3aec6 e `tactical_dim` #7f8aa3, destaque ciano `menu_blade_a`, âmbar `menu_blade_b`, perigo `danger`, céu das naves `tactical_deep` #03060f. Tudo em Oxanium. Corpo de texto com espaçamento normal, só títulos curtos com letras abertas. Mínimo de 27 px na base 1080p (18 px em 720p) para texto de leitura e 21 para rótulos.

Reutilizáveis em `ui/widgets/`: **tecla** (`Keycap`, recuo inferior), **rodapé de teclas** (`KeyFooter`), **ícone de estado** (`StatusGlyph`: concluída, disponível, bloqueada), **etiqueta** (`InfoChip`: rótulo pequeno e valor), **níveis** (`LevelPips`: quadrados cheios até o nível, com `MÁX` no fim), **lista agrupada** (`GroupedMissionList`: mesma API de `MenuList`, com títulos de grupo que não recebem foco) e **cartão de objetivo** (`ObjectiveCard`).

### Console de Operações (direção A aprovada)

Painel esquerdo de 728 px: cabeçalho com barra de destaque e contagem à direita (`5 de 13 concluídas`), grupos **Treinamento**, **Infiltração** e **Incursão**, linhas de uma altura com barra ciano de 5 px e fundo elevado na seleção, ícone de estado, nome, nota ou bônus, melhor tempo. Separador, depois Personagem, Arma e Voltar. Painel direito: prévia inteira da missão, título, grupo, pílula de estado, linha de recorde, briefing com quebra de linha, etiquetas (Objetivo, Duração, Equipamento) e Recompensas separadas. Rodapé com teclas dentro da margem segura: setas, Enter, Esc. Personagens, armas e resultado seguem a mesma composição.

### Mapa de setor das naves (direção A aprovada)

Céu `tactical_deep` com nebulosa e estrelas geradas, anéis de radar e mira âmbar. As seis missões são nós sobre uma rota: ciano sólido nos trechos concluídos, tracejado à frente. Nó é um losango de 56 px com o ícone de estado. Seleção: colchetes âmbar nos quatro cantos e nome em âmbar acima; passar o mouse: círculo tracejado ciano. Painel chanfrado à direita: prévia, título, objetivo em âmbar, briefing, **Tipos inimigos** (sprite e nome), **Ameaça** (cinco marcas), **Melhor nota** (três losangos e tempo), **Situação**, recompensa. Botões Treino de voo, Hangar e Voltar abaixo do mapa. Setas movem entre nós pela ordem da rota; Enter inicia. O campo de ameaça é só de exibição.

### Hangar e Oficina (tela única)

Uma tela, duas colunas de foco. Esquerda: as quatro naves, com nível total em marcas e selo **Em uso**. Centro: sprite grande e barras de atributo, com um trecho ciano que mostra o que as melhorias acrescentam. Direita: as três melhorias da nave em foco, com `LevelPips`, efeito atual e efeito seguinte, custo, pontos livres **desta nave**, e Refazer. A tela deixa explícito que cada nave tem melhorias próprias: título da coluna `Melhorias de <nave>` e saldo `<nave>: X de Y pontos livres`. Esquerda e direita trocam de coluna; cima e baixo movem; Enter usa a nave ou compra o nível; a nave em foco é a que recebe a melhoria, mesmo que não seja a que está em uso. Item comprado até o fim mostra `MÁX`; sem pontos, mostra quanto falta e como ganhar (`Vença uma missão pela primeira vez`).

### Menu de comando no controle

Segurar Back por 0,33 s mostra, acima do aviso de contexto, uma cruz de três etiquetas com as setas do direcional: Seguir, Segurar aqui e Proteger. A ordem atual fica em âmbar; Proteger fica apagada quando não há alvo. Soltar fecha sem mudar nada. Fazer a escolha antes do menu aparecer também vale, para quem já decorou. Sem pausa, e só em missões com aliados.

### Terminal de suprimentos (versão 1.1)

Painel de duas colunas sobre a ação congelada. Cabeçalho: nome do terminal e saldo grande. Esquerda: todas as ofertas, sempre visíveis, cada uma com ícone, nome, `LevelPips` (comprados sobre o limite, `MÁX` ao chegar nele; sem limite, `×N` comprados) e custo. Oferta indisponível fica apagada **com o motivo** na coluna da direita, nunca some: sem saldo, vida cheia, sem aliado, grupo no limite, sem blaster, limite atingido. Direita: nome, descrição, **Agora → Depois** com os números reais (`Barreiras 1 → 2`, `Dano 100% → 90%`), `Resta 1 compra` quando só falta uma, e a situação atual do jogador (vida, cargas, aliados). Ao comprar, a linha pisca, e o saldo e os níveis mudam na hora; um aviso curto confirma. `Esc` fecha.

### HUD de missão (versão 1.1)

Regra: **um só cartão de objetivo** e o resto da tela livre. Substitui as linhas soltas de objetivo, contexto e status.

- **Cartão de objetivo**, no alto ao centro, largura fixa, fundo `tactical_panel` translúcido e barra de destaque à esquerda. Acima, rótulo pequeno (`ETAPA 3 DE 7`, `ONDA 2 DE 4` ou `INFILTRAÇÃO`). No meio, **o objetivo em uma frase grande** (28 px base). Abaixo, barra de progresso quando há medida (tempo a segurar, alvos, inimigos restantes) e linha fina com o número, e a direção e distância do alvo (`↗ 340 u`). Tempo limite, quando há, fica à direita do rótulo. Ao concluir a etapa, o cartão pisca em destaque e mostra `Etapa concluída` por um instante antes da próxima.
- **Seta de objetivo** ciano na borda da área de jogo quando o alvo está fora da câmera; marca do alvo no mundo quando está visível. As setas vermelhas seguem só para ameaças.
- **Canto superior esquerdo:** personagem, Vida, Vigor e Calor com rótulos. A esquiva aparece como uma marca junto das barras, e não como texto, enquanto recarrega.
- **Canto inferior direito:** quadros de poder e, ao lado, a etiqueta de arma com a tecla de troca.
- **Canto inferior esquerdo:** etiquetas só do que existe na missão: **Aliados** (número vivos, ordem atual e tecla), **Barreiras** e **Suprimentos**. Abaixo, Correndo ou Furtivo.
- **Centro inferior:** um só aviso de contexto com tecla desenhada, quando há algo a fazer ali (`E  Terminal`, `E  Libertar`).
- **Comandos:** a lista completa aparece no início da tentativa por 12 s e some aos poucos. Volta na pausa, junto do objetivo. Nada de duas linhas fixas no rodapé durante a ação.
- **Naves:** mesmo cartão e mesma regra; casco e escudo à esquerda; impulso e míssil em quadros à direita; alvos por marcador.
- **Infiltração:** o cartão mostra o objetivo da fase e o rótulo mostra o estado da segurança, em âmbar ou perigo quando há alarme.
- **Tutorial:** o mesmo cartão com o rótulo `TREINO 3 DE 9`, a instrução com as teclas atuais e o progresso (`1 / 2`).

### HUD das Operações (versão 1.1)

*A disposição acima substitui as linhas de texto descritas nesta seção; barra de calor, quadros de poder e setas de ameaça continuam valendo.*

Barra de **Calor** no lugar do número, abaixo de Vida e Vigor, só para quem tem blaster, com o rótulo ao lado. Frio: cor de destaque. Acima de 70%: âmbar (`menu_blade_b`). Superaquecido: perigo, pulsando, rótulo **Superaquecido · Resfriando** e um traço no ponto em que a arma volta a disparar. Com efeitos reduzidos não pulsa; o texto e o traço continuam. Sem número de calor, que fica no F3. A postura atual (**Correndo**, **Furtivo**) aparece em texto junto às recargas, porque agora é uma alternância sem tecla segurada.

**Poderes** ficam no canto inferior direito, fora da área de luta, em até três quadrados de 84 px na base 1080p: ícone do próprio poder (o mesmo das árvores), tecla atual no canto e, em recarga, véu escuro que baixa com os segundos em texto. Pronto: contorno de destaque. Em uso: contorno claro. Em Infiltração a recarga maior aparece igual. A pausa lista tecla e nome de cada poder, e o rodapé deixa de repetir a tecla de poder.

**Arma.** Abaixo do calor, uma linha diz a arma e o modo: `Rifle · Disparo`, `Rifle · Lâmina` ou `Rifle · Trocando`, com a tecla de troca quando há troca. Personagem sem blaster mostra só a lâmina. O rodapé acrescenta `X  Trocar arma` só nesses casos. A linha **Arma** aparece no menu de Operações e no painel de personagem, e abre uma lista com a arma própria e as cinco do Arsenal; o painel à direita mostra treino, uso (híbrido ou troca) e números sem jargão. É a mesma composição de lista e detalhe até o redesenho dos menus.

**Suprimentos.** Com terminais na missão, a linha de status mostra `Suprimentos · 7`. Terminal no mapa: monitor com uma cruz na cor de destaque; perto dele, a dica `E  Terminal`. A lista usa a composição da pausa, com nome e custo por linha, descrição abaixo e o saldo no título. Sem saldo, a linha fica apagada e a compra toca recusa; indisponível não aparece. Rodapé com confirmar e voltar.

**Etapas.** A linha de contexto mostra o objetivo da etapa, o tempo restante quando há marca a segurar e a direção e distância do alvo pelo caminho real. A marca aparece no mapa como círculo tracejado de destaque, com arco de progresso; alvos a destruir ganham um losango de perigo; portas fechadas têm contorno de perigo. O resultado lista as etapas concluídas.

**Ameaças fora da tela.** Inimigo alertado fora da câmera, a até 1.100 u, aparece como uma seta de perigo na borda da área de jogo, apontando para ele. Vale para os dois objetivos, porque atiradores e o Passo de Ferro atiram de longe e o jogador não deve ser atingido sem aviso.

A janela do jogo no desktop abre em 1280×720 e encolhe para caber na área útil da tela: a antiga 1600×900 passava da tela do autor (1440×900) e cortava o rodapé e o lado direito. HUD e menus são validados na build Web, não só na prévia do editor.

### Operações unificadas (task 17)

Task 18: lista rolável de treze missões (seis Infiltrações e sete Incursões), com Personagem e Voltar alcançáveis por teclado, gamepad e mouse. A rolagem acompanha a seleção e preserva o foco no retorno. Incursão mostra objetivo, ondas, tempo de referência, nota/recorde e recompensa no briefing. HUD conserva vida/calor/Vigor/esquiva/poder e acrescenta texto de onda/preparação/extração, vida do protegido e fase do rival/chefe, sem números de dano. Durante montagem da Defesa, dica de E mostra implantações restantes. Resultado mostra nota, tempo, dano recebido, precisão e bônus, com Retry/Próxima/Missões. Fluxo externo não abre resultado automaticamente; entrega o objeto ao dono.

Entrada Jogar › Modos especiais › **Operações**, substituindo Infiltração. Lista única com rótulo Infiltração/Incursão em cada item, imagem de missão, briefing e recorde no painel adjacente, como o Hangar. A linha Personagem permanece com trajes e cores liberados; trocar personagem determina também se há blaster. Todos os retornos (pausa, resultado, personagem e opções) conservam o foco na missão/Operações. Registros antigos são lidos pelos mesmos IDs, com campos novos opcionais por ausência.

HUD de missão mantém objetivos, direção, alarmes e banner de encerramento; acrescenta calor somente com blaster e texto de recarga de esquiva/poder. Dicas e configuração usam a mesma tabela para os dois objetivos, com F corte/abate, E interação, R poder e Espaço esquiva. Página de remapeamento e Controles passa a se chamar Operações. Título, textos e rótulos PT/EN na tabela central; nenhuma entrada pública chamada Operações de blaster. A descrição histórica da task 16 abaixo não define outro layout de teclas.

### Treino de Operações de blaster (task 16)

Somente cena/rota técnica nesta etapa; a entrada pública será Jogar › Modos especiais › Operações na task 17. Mundo na grade superior; HUD fino com Vida, Calor, Vigor, recarga da Esquiva e nome/recarga do único poder, no tema atual. Calor bloqueado mostra **Resfriando / Cooling** além da cor; pronto/segundos distinguem recargas. Título e objetivo curto no alto, dicas de mira, tiro, guarda, esquiva e poder em duas linhas no rodapé. Sem minimapa, munição, tabela de dano ou itens.

Pausa congela ticks e descarta comandos; oferece continuar, reiniciar, personagem e poder para a próxima tentativa e voltar a Modos especiais. Trocar equipamento reinicia o treino. Derrota oferece reiniciar ou voltar. F3 mostra mira, calor/trava, recargas, hitboxes, preparação e alvo/decisão de cada inimigo, além de vida das caixas. Efeitos reduzidos preservam avisos, linhas de mira e rachaduras.

Teclas e botões ganha **Operações de blaster**, página própria para oito ações (quatro direções, tiro, guarda, esquiva e poder), sem mudar os bindings do duelo. Dicas geradas por ControlHints mostram teclado/mouse e botões/eixos; a página Controles pode alternar Duelo/Operações. Textos PT/EN, foco e limites em 720p/1080p.

### Treino de infiltração (task 10)

Entrada temporária **Aprender › Treino de infiltração**. Na etapa 10, Aprender usava o espaçamento compacto de Jogar para caber a sétima linha com Voltar; a task 12 remove essa entrada e restaura o espaçamento padrão de Aprender. Tela própria com mundo pixel art visto de cima, vida e Vigor finos no canto superior esquerdo, título e estado **Treino · alarme inativo** no alto, uma linha de objetivo logo abaixo. Sem minimapa, relógio de missão ou recompensa nesta etapa.

Rodapé em duas linhas geradas por bindings: mover, correr, furtivo, golpear, guarda/parry, mira mouse/stick e pausa. Textos de 28 px no tema central (18,7 px em 720p), PT e EN. Sem informação de implementação no fluxo de jogo. Legenda na pausa: traço claro = lâmina/jogador, círculo segmentado = boneco, emissor mecânico = disparos, placas reforçadas = cobertura sólida. Não se mostram alarmes/saídas que ainda não existem no treino.

Pausa local ao treino congela a amostragem e os ticks; sobreposição escura com Continuar, Reiniciar treino e Voltar a Aprender. Não depende de `DuelMode`. Morte mostra Treino encerrado, reiniciar e voltar. Reinício repõe estado, alvos, tiros e posição sem gravar progresso. F3 acrescenta caixas sólidas, percurso de tiros, mira, arco, estado de guarda, ticks da janela de parry, vida/Vigor e FPS. O menu definitivo, objetivos de missão e resultado vêm na task 12.

Task 11: estado do treino distingue alarme pronto/ativo/desativado em PT e EN. Perto de alvo válido, dica contextual mostra Abate silencioso ou Desativar painel com o binding atual; sem prometer interação através de cobertura. Pausa explica cones, `?`/`!`, abate e painel. F3 mostra cone, rota, última posição conhecida, suspeita numérica, decisão e temporizador de alarme/reforços. Objetivo do treino propõe evitar patrulhas ou enfrentar disparos devolvendo-os; não há resultado de missão.

### Infiltração — missões (task 12)

Entrada definitiva **Jogar › Modos especiais › Infiltração**, sem a entrada temporária em Aprender. Com os submenus, Jogar voltou ao espaçamento padrão. Lista de cinco missões à esquerda, briefing à direita com objetivo, bônus, controles, conclusão e recorde; confirmar abre a missão. O tutorial é a primeira missão e pode ser repetido. Textos em PT/EN, corpo de 28 px no tema existente, quebra de linhas e espaço negativo.

Durante a missão, título e progresso/tempo ocupam o topo; dicas contextuais distinguem painel, copiar terminal e recrutar prisioneiro. Saída marcada por quadrado aberto com seta, terminal por monitor com duas barras, prisioneiro pela figura humana sem arma e marcador losangular. Estados copiado/recrutado/extraído usam marcas e texto, além da cor. Quando não há interação próxima, a dica aponta a direção e distância do próximo objetivo; escolta mostra aguardando/seguindo/extraída e vida. A pausa mostra os controles atuais e permite continuar, reiniciar ou voltar às missões.

Resultado é uma tela própria pelo roteador: nome, sucesso ou motivo de derrota, cada objetivo com estado, bônus da tentativa, tempo e abordagem Furtivo/Direto. Oferece Tentar de novo, Próxima missão só no sucesso e Missões; na última, termina na lista. Histórico de bônus e melhor tempo aparecem no briefing. Sem tabela de dano, moeda ou novo estilo. Capturas usam save isolado.

### Encerramento de missão (Infiltração e naves)

Ao fim de uma tentativa o resultado é selado, mas o mundo segue vivo atrás do texto: tiros terminam o voo, explosões acabam e inimigos seguem agindo, sem afetar o resultado nem ferir o jogador. A cena escurece um pouco e mostra no centro **Missão concluída** ou **Missão falhou**, com uma linha fina que se abre sob o título e uma linha de detalhe (tempo e prisioneiros a salvo, ou o motivo da derrota). Sucesso usa a cor de destaque e derrota a de perigo, e o texto diz o resultado sem depender da cor. Dura cerca de 2,5 s, confirmar ou clicar adianta, e depois abre a tela de resultado. Fluxo externo de naves não mostra o encerramento: quem chamou decide. Widget único `MissionEndBanner`.

### Menus de missão com imagem (Infiltração e naves)

Mesma composição da Caçada: lista à esquerda; à direita, imagem da fase de 480×170 px nativos exibida a ×2 (960×340 na base 1920×1080), sem moldura e com o mesmo filtro de ampliação das miniaturas, seguida de título e corpo nos estilos da Caçada, dentro de área rolável. A imagem também aparece no resultado e some nas linhas sem fase (Voltar, Oficina, Hangar, Personagem). Tudo precisa caber em 720p e 1080p, em PT e EN.

Infiltração ganha a linha **Personagem**: painel próprio no mesmo padrão, com lista de personagens liberados, sprite da vista superior ampliado e troca de traje e cor de lâmina por esquerda/direita. Dicas mostram as teclas do modo. Naves ganham a linha **Hangar**: lista das quatro naves, sprite ampliado, barras de casco, escudo, velocidade, manobra e poder de fogo, e pontos fortes e fracos em texto. O briefing mostra a nave atual.

### Combate de naves (task 13)

Treino de voo em tela própria, aberto pela cena do editor/rota técnica; sem entrada temporária em Jogar ou Aprender. HUD mínima: casco e escudo finos no canto superior esquerdo, título no alto, objetivo de prática e contador de drones abatidos; estado de recarga do impulso em texto. Rodapé de duas linhas com bindings atuais para propulsão/ré, rotação, primária, impulso e pausa. Forte mostra aviso de secundária indisponível no treino, sem prometer míssil utilizável. Usa Oxanium e `InfiltrationLabel` de 28 px do tema existente, legível em 720p/1080p. Cores vêm exclusivamente do UiPalette. Sem números de dano.

Drone tem marca de alvo por forma e pequena barra de casco; preparação do tiro usa linha descontínua e indicador progressivo, desaparecendo ao interromper. Impulso distingue pronto/recarga por texto; invulnerabilidade tem contorno segmentado, além da cor. Morte mostra Treino encerrado com Reiniciar e Voltar a Modos especiais. Pausa congela ticks, áudio e animação, oferece Continuar/Reiniciar/Voltar e explica secundária e janela vulnerável do impulso. F3: círculos físicos, velocidade, posição, orientação, impulso/janela, recargas, casco/escudo, FPS, ocupação dos pools e eventos descartados.

Task 14: seleção de cinco missões com briefing à direita, no padrão da Infiltração; entrada definitiva Jogar › Modos especiais › Combate de naves. Resultado mostrará objetivo, tempo e avaliação. Oficina entre missões terá três linhas (Arma, Escudo, Velocidade), nível, efeito e pontos disponíveis, mais redistribuir e continuar; nenhum custo universal ou estatística de outro modo. Telas navegam apenas pelo roteador.

### Combate de naves — operações e oficina (task 14)

Entrada definitiva Jogar › Modos especiais › Combate de naves, junto da Infiltração. Lista de seis missões à esquerda, briefing à direita com objetivo, ameaça, tempo de referência, avaliação/recorde e conjunto atual; Oficina e Voltar completam a lista. Todas disponíveis desde o início. Oficina mostra Arma/Escudo/Velocidade, nível 0–2, efeito, custo 1 e pontos livres; confirmar compra, Redistribuir devolve pontos e Continuar retorna à seleção. Dicas com bindings atuais, corpo de 28 px do tema e rolagem do detalhe para PT/EN.

Missão mantém as barras existentes, acrescenta onda/objetivo/relógio no topo e indicação de direção/distância até alvo obrigatório no rodapé. Proteção mostra casco da capital aliada; chefe mostra fase e núcleo aberto/fechado. Contornos de núcleo e texto distinguem proteção além da cor. Pausa explica a secundária utilizável e oferece Reiniciar missão e Missões. F3 inclui onda, fase, alvo dos mísseis, vida dos projéteis e estado das seções.

Resultado próprio pelo roteador: sucesso ou motivo, objetivo, tempo, avaliação, casco e ponto de primeira conclusão. Opções Tentar de novo, Oficina, Próxima no sucesso e Missões; a última retorna à lista. Derrota não concede ponto. Tela de missão e resultado aceitam modo externo; o fluxo externo recebe o resultado e decide a navegação. Sem texto de implementação no produto, nova paleta ou fonte.

### Carregamento

Toda troca de cena passa pelo fade do `SceneRouter`. Com a tela já escura, aparece **Carregando** (EN: **Loading**) em `HintLabel`, no canto inferior direito, com três pontos que acendem em sequência; some antes do fade de volta. Ele é desenhado antes do trabalho pesado (montar a cena, a simulação e os lutadores), então fica visível mesmo quando o jogo trava um instante para carregar personagens novos. Recursos que a cena seguinte já sabe que vai usar (personagens da Galeria e da seleção) carregam em segundo plano durante o fade.

### Abertura

Fundo preto; uma lâmina horizontal acende do centro para as pontas (ciano-gelo), com núcleo branco e glow; o título **DUEL OF FATES** e a frase **UM DUELO DE LÂMINAS DE ENERGIA** entram em fade; depois "Pressione Enter" piscando devagar. Confirmar pula a animação. Direcionais não pulam nada: ali se digitam os segredos. Ao revelar um segredo, um brilho grande vermelho-Ápice atrás da lâmina e a frase do segredo por ~3 s.

> Implementada na fase 6 (`screens/opening/`, cena inicial do projeto): a lâmina em pixel art na mesma grade do emblema do menu, título e frase abaixo dela, segredos com janela de 2,5 s entre entradas e cinco cliques na frase para o Guarda-roupa.

### Menu

> Implementado na fase 6 com os dois níveis: raiz Jogar, Aprender, Extras, Opções e Sair; cada grupo lista só o que já existe (hoje Jogar › Duelar, Aprender › Treino, Extras › Galeria de poderes) e termina em Voltar. A Dificuldade foi para as Opções. O menu lembra o grupo e a opção de onde o jogador saiu. Na build Web não existe Sair: fechar o jogo congelaria a página, e a aba do navegador já cumpre esse papel.

**Visual final (decidido na segunda etapa da pixel art, explorado no Claude Design entre três direções: emblema, choque no horizonte e letterbox):** o **emblema das lâminas cruzadas**. Ao fundo, acima do título, duas lâminas em X (ciano-gelo `#7fe4ff` e âmbar `#ffb34a`, cores sem moral, do `UiPalette`) com os cabos nas pontas de baixo, desenhadas em **pixel art na mesma grade do mundo** e ampliadas sem suavização; no cruzamento, uma estrela de faíscas de 4 pontas que pulsa, e faíscas soltas que caem de vez em quando. Ao abrir o menu, as lâminas acendem do cabo à ponta (como a ignição do round) e o cruzamento dá um clarão curto. O glow tremula de leve, como o zumbido. Duas linhas finas de horizonte (a plataforma) cruzam a tela abaixo do emblema, e poeira fina sobe devagar. Título, frase e lista ficam em alta resolução (Oxanium), centralizados sob o cruzamento: título com letras bem espaçadas, frase no destaque, lista com o traço curto de destaque à esquerda da opção selecionada. Nada de painéis, molduras ou botões: o emblema é a única imagem. No menu principal cada linha da lista é centralizada (com um espaço à direita do tamanho do traço, para o traço não empurrar o texto); nas listas das outras telas o texto continua alinhado à esquerda do bloco.

**Menu vivo (task 49, 11/11/2026), conforme o briefing aprovado em `docs/art-briefs/_design-mockups.md`:**

- **Fundo em parallax** atrás do emblema, em três camadas de blocos de cor (céu, nebulosa nos cantos, estrelas próximas), convertidas das fontes da task 48 por `tools/art/make_backdrops.py` para a grade de 360 pixels de altura (3 px por pixel em 1080p, 2 px em 720p) com 6, 3 e 2 tons, sem degradê. As camadas derivam devagar em direções diferentes (3, 10 e 22 pixels de amplitude, um ciclo a cada ~2 min), e cerca de 26 estrelas piscam em três degraus. O fundo fica sempre mais escuro que o texto e as lâminas; o centro, onde estão emblema, título e lista, é o espaço vazio da nebulosa.
- **Pulso no cruzamento:** além da estrela de faíscas, um anel fino na cor média das duas lâminas abre do cruzamento a cada 2,6 s e some em três degraus (0,9 s).
- **Cursor de lâmina:** no menu principal, o traço curto vira uma lâmina pequena (cabo cinza e lâmina ciano-gelo com halo) que acende do cabo à ponta em 0,12 s ao focar a opção. Ocupa o mesmo lugar do traço, com o mesmo espaço à direita, e não empurra o texto centralizado. As outras listas continuam com o traço.
- **Troca de grupo:** a lista e o nome do grupo entram com fade de 0,18 s; o cursor reacende na opção focada.
- **Efeitos reduzidos:** fundo parado, 10 estrelas sem piscar, sem anel no cruzamento, fade pela metade e cursor aceso sem animação.

Título centralizado, maiúsculas espaçadas, frase de apoio em destaque. Dois níveis na mesma tela: **Jogar** (História, Duelar, Batalhas, Modos especiais), com três submenus num terceiro nível na mesma composição: **Duelar** (1 Jogador, 2 Jogadores, CPU vs CPU), **Batalhas** (Arcade, Sobrevivência, Caçada a chefes) e **Modos especiais** (Infiltração e Combate de naves). O nome do submenu substitui o do grupo e Voltar retorna a Jogar com o submenu em foco; telas próprias (Caçada, Infiltração, Combate de naves) voltam ao seu submenu. Modos novos fora do duelo de lâminas entram em Modos especiais, nunca direto em Jogar, **Aprender** (Tutorial, Treinos guiados, Treino, Desafio de parry, Controles), **Extras** (Desafios, Galeria de poderes, Galeria da História, Duelo de exibição, Sequência de exibição, Créditos), **Opções**. O nome do grupo aparece entre a frase e a lista; Voltar ou `Esc` volta à raiz.

### Caçada a chefes

Jogar › Batalhas › Caçada a chefes abre lista à esquerda e cartão de briefing à direita. A lista tem três títulos e Voltar; o cartão mostra miniatura da arena, chefe, condição especial, três limiares/fases, kit fixo do Guardião, recompensa e menor tempo ou Pendente. Confirmar abre as falas anteriores e inicia o duelo. Em missão concluída, esquerda/direita alternam Iniciar e Rever epílogo, com a ação escrita no cartão. Voltar retorna a Batalhas com a caçada em foco. Tema Oxanium e cores exclusivamente do tema/paleta; composição sem moldura, espaço negativo e texto quebrado em linhas, válida a 720p e 1080p.

O cartão usa corpo de 28 px no tema (18,7 px a 720p), inclusive dicas, e lista o poder principal de cada fase. A miniatura inclui o chão. Jogar e os submenus usam o espaçamento padrão da lista.

No duelo, faixa superior com nome da caçada e fase atual; progresso especial e tempo acima do rodapé. Cada fase anuncia seu nome usando o anúncio central existente e um pulso curto de letterbox do despertar, sem câmera lenta adicional. Efeitos reduzidos mantêm a informação e omitem o pulso. F3 inclui fase, contagem e estado da condição. A tela de resultado diferencia Caçada concluída de Condição não cumprida mesmo se houve K.O. do chefe, mostra tempo/recorde e desbloqueios; oferece Continuar (epílogo) no sucesso, Tentar de novo e Caçadas. O replay conserva as trocas de fase e nunca concede recompensas.

### Seleção de personagem

**Painel, retrato e ícones (task 50, 11/11/2026), conforme o briefing aprovado em `docs/art-briefs/_design-mockups.md`:**

- **Painel do Caminho** atrás da coluna central (`PathPanel`): fundo `tactical_panel` translúcido, filete `tactical_line` e cantos em L de 2 px na cor do Caminho (`aurora` ou `eclipse`, só detalhe de interface, mesmo peso nos dois); `accent` no Aleatório e no passo da arena. No editor de poderes, o painel alarga para caber as linhas do editor.
- **Retrato** acima do lutador vivo (`PortraitFrame`): 64×64 pixels a 3 px por pixel (192 px na base de 1080p), moldura com os mesmos cantos na cor do Caminho. Animação discreta: sobe 1 pixel na metade de cada ciclo de 2,4 s (respiração) e uma faixa de luz fraca atravessa o retrato a cada 4,5 s. Some no Aleatório, no passo da arena e no editor. Efeitos reduzidos: parado, sem faixa. Os retratos saem de `tools/art/make_ui_art.py` (fontes da task 46), com o rosto do lutador original; a variante Eclipse do Predestinado tem o seu.
- **Ícones de poder de 16×16** (`PowerData.small_icon`, também de `make_ui_art.py`, fontes da task 47) à esquerda de cada linha de poder, a 2 px por pixel, com contorno escuro de 1 pixel; nunca substituem o nome. Os de 24×24 (`PowerData.icon`) continuam na HUD, nas Operações (`AbilityBar`) e nas árvores da História.
- **Barras de atributo** com brilho: cada segmento cheio ganha halo de 2 px a 20% e um filete claro no topo; potencial dos secretos continua em `potential`.
- As linhas Visual, Lâmina, Variante e Libera ficam fora do painel, sob o lutador vivo.

> Implementada na fase 4 (`screens/select/`): lista com Aleatório e os secretos no fim, coluna central com estilo, caminho na cor do lado, traço, habilidade e as seis barras (potencial em dourado `#d9b45a`), lutador animado à direita com Visual, Lâmina e Variante. ← → trocam a cor da lâmina, `C` troca o visual, `V` a variante. Na fase 5 entraram as linhas de **Poderes** e técnicas, `Conjunto: Base/Personalizado` e o editor de poderes (`P`): três linhas `‹ Poder ›`, Voltar ao conjunto base e Pronto; Voltar ou `P` fecham. A Galeria de poderes segue a descrição abaixo, com o painel no topo e a barra de Fluxo só de quem lança. Bloqueio real (fase 6): os secretos só entram na lista depois de liberados; ← → e `C` percorrem só cores e visuais liberados; a linha "Libera:" mostra o próximo requisito pendente (traje ou cor). Avisos de desbloqueio aparecem no resultado em dourado. Ainda falta a miniatura da arena.

Três colunas:

- **Esquerda**: lista de lutadores, começando com **Aleatório**; rola com setas quando passa do espaço. Secretos liberados no fim.
- **Centro**: uma descrição curta do lutador logo abaixo do nome (uma ou duas linhas, cor de destaque; deixa claro o que não se vê de imediato, como o blaster no cabo do Lince), estilo, caminho (na cor do lado), traço, habilidade, título **Poderes** com uma linha por espaço (`Poder · Repulsão`, `Frente + Poder · Cura`, `Trás + Poder · Barreira`, `Poder + Habilidade · …`), uma linha por técnica, `Conjunto: Base/Personalizado`, e as seis barras de atributo (segmentos cheios em destaque; segmentos de potencial dos secretos em dourado).
- **Direita**: o personagem em guarda com a lâmina acesa, numa pose de apresentação; abaixo, **Variante** (Predestinado), **Visual** e o requisito pendente, **Lâmina** (`Lâmina: Nome (n/3)`) e o próximo desafio bloqueado.
- Esquerda/direita trocam a cor da lâmina; botões dedicados trocam o visual e a variante.
- **Editor de poderes** (Duelar, 2 Jogadores, Treino): substitui a coluna central; uma linha por espaço, esquerda/direita percorrem o catálogo permitido, escolher um poder que já está em outro espaço troca os dois.
- Duelar segue: **ESCOLHA SEU LUTADOR → ESCOLHA O ADVERSÁRIO → ESCOLHA A ARENA** (arena com frase e miniatura). Voltar recua uma etapa. Cada modo lembra a última escolha.
- 2 Jogadores: "JOGADOR 1 · ESCOLHA" e "JOGADOR 2 · ESCOLHA", cada um com seus controles.
- CPU vs CPU: "LUTADOR 1 · ESCOLHA" e "LUTADOR 2 · ESCOLHA", depois a arena; resultado **FIM DO DUELO** com o vencedor na frase.

> 2 Jogadores implementado na fase 6: Jogar › 2 Jogadores, seleção em três passos (J1, J2, arena) navegada pelos controles de menu, HUD `J1 · Nome` e `J2 · Nome`, resultado **JOGADOR N VENCE**.

### HUD do duelo

**Moldura (task 51, 11/11/2026):** cada lado ganha os cantos em L da moldura dos menus (`PathPanel` sem fundo e sem filete), em `tactical_line_strong` a 70%, envolvendo vida, Vigor e Fluxo com 6 px de folga. Nada cresce em altura, os cantos ficam mais escuros que qualquer lâmina e somem junto com as barras na Galeria.

```
NOME ESQUERDA                                          NOME DIREITA
████████████░░░░░░                          ░░░░░░████████████   vida
▬▬▬▬▬▬▬▬▬▬                                          ▬▬▬▬▬▬▬▬▬▬   Vigor
───────                                                ───────   Fluxo
■ □                                                          □ ■ rounds
```

- Barras finas no topo, espelhadas; a parte cheia presa à borda da tela, esvaziando para o centro.
- **Vida**: cor clara neutra; abaixo de 25% vira vermelho de perigo e **pisca devagar** (não depende só da cor). Dano recente fica como barra fantasma que encolhe depois de um atraso.
- **Vigor**: barra mais fina, na cor de destaque `#9fb4d9`. Ação recusada: a barra fica vermelha e pisca ~0,3 s. **Exausto**: a parte cheia fica num vermelho apagado (`#7a2a2e`) com contorno, pulsando devagar.
- Medidas em 1080p: barras com 36% da largura da tela e margem lateral de 56 px; vida com 10 px de altura, Vigor com 5 px; fundo das barras no texto principal a 10% de opacidade, barra fantasma a 35%. Tudo ocupa menos de 10% da altura.
- **Fluxo** (com Poderes): barra ainda mais fina, na cor do lado (Aurora azul, Eclipse vermelho). Poder recusado pisca a barra. **Marcas de custo alto**: traço fino no ponto do custo de cada poder caro equipado, apagado até dar para lançar, aceso na cor própria do poder com um ponto brilhante na ponta de cima e um pulso único ao acender — Tempestade âmbar `#ffd76a`, Repulsão Suprema água `#7ff0e0`, Fratura lima `#a6ff6a`, Telecinese em Massa laranja `#ff9a4a`, Santuário marfim `#f4f1d0`, Ira laranja forte `#ff8c1a`, Instinto Superior prata `#bfe3ff`, Singularidade Devastadora violeta `#c77dff`.
- **Ferimento**: marca curta ao lado do nome ("Braço ferido" / "Perna ferida") em vermelho.
- **Rounds**: quadrados pequenos, cheios para rounds vencidos.
- Centro da tela vazio, exceto mensagens curtas: **ROUND 1 / ROUND 2 / ROUND FINAL**, **K.O.**, "A SOMBRA DESPERTA" (até 1,5 s).
- Faixa do modo no topo quando há (Arcade `ARCADE · LUTA 2 DE 7 · BASTIÃO`, Sobrevivência `SOBREVIVÊNCIA · VITÓRIAS 3 · RECORDE 7`, História `CAPÍTULO N · TÍTULO`, Desafios com o tempo). Implementada na fase 6 para Arcade e Sobrevivência.
- 2 Jogadores: "J1 · Nome" e "J2 · Nome".
- Rodapé discreto com a dica de pausa.

### Pausa

Overlay escuro sobre o duelo congelado. **PAUSADO**: Continuar, Lista de golpes (no 2 Jogadores, uma por jogador), Reiniciar duelo, Sair para o menu.

### Lista de golpes

Tela opaca, título `GOLPES · NOME`. Duas colunas: descrição à direita alinhada e comando à esquerda, com as teclas do jogador daquela lista (no 2 Jogadores, cada um vê as suas). Voltar, Confirmar ou Pausa fecham e voltam à pausa. Inclui a sequência de rápidos (com o tamanho do personagem), forte, forte de avanço, aéreo, aparar, contra-ataque, empurrão, esquiva, esquiva de precisão, disputa, habilidade, traço passivo, cada poder do conjunto (marcando os segurados) e cada técnica.

### Resultado

Por cima do duelo congelado, depois do K.O. e da queda (e do replay). Título **VITÓRIA** / **DERROTA** (ou "JOGADOR 1 VENCE"), frase "<nome> venceu o duelo", duração, tabela comparativa (golpes acertados, dano causado, defesas, parries, parries perfeitos, quebras de guarda, empurrões, maior sequência) com o nome de cada lutador no topo da coluna. Avisos de desbloqueio (cor, traje, personagem) em destaque. Opções conforme o modo: Revanche / Menu principal; Próxima luta / Tentar de novo; Próximo adversário.

### Replay

Tela cheia sem HUD, letterbox fechado, "REPLAY" à esquerda na barra de baixo e a dica de pular à direita.

### História

Task 15: a criação inclui **Coldre / Holster** como quarta linha do estilo, com prévia de duas mãos e arma no suporte. Aba Blaster e lista de golpes mostram Saque duplo, Saque de recuo e Fogo de cobertura por chaves PT/EN; usam os ícones de disparo existentes. Não há novo botão, medidor ou seletor de arma. F3 mostra id da arma, saque, arma fora e retorno de guarda em ticks.

- **Hub** `HISTÓRIA`: menu à esquerda (Continuar · Capítulo N: título, Evoluir atributos / Ver atributos, Poderes, Nova/Recomeçar campanha, Voltar); à direita, nome, caminho, estilo, poderes, atributos e o protagonista em guarda. Linha de status (dificuldade e duelos vencidos, ou "Campanha concluída").
- **Novo duelista**: mesma composição; o subtítulo mostra o passo (`2/6 · Caminho do Fluxo`) e a prévia muda com a opção destacada. Campo de texto para o nome digitado. No passo do caminho, "Caminho da Aurora" aparece no azul da Aurora (`UiPalette.aurora`) e "Caminho do Eclipse" no vermelho do Eclipse (`UiPalette.eclipse`), com o item não destacado mais apagado (`MenuList.set_item_color`), para o jogador ler de cara que um é o lado da luz e o outro o da sombra; o hub repete a cor do caminho. Passos da criação (fase 8): nome, caminho, estilo, traje, cabelo, barba, cor do cabelo (itens tingidos na própria cor), tom de pele, cor da lâmina e dificuldade, com a prévia mudando a cada item destacado. O hub ganhou **Aparência**, que reabre a criação só nos passos de traje a tom de pele e volta ao hub ao confirmar o último.
- **Atributos**: lista centralizada com as seis notas (`Vida · 3`) e Pronto; subtítulo com pontos livres e total (`Pontos livres: 4 · total 22`); aviso fixo "Pontos investidos são definitivos" na cor de perigo. Sem pontos ou com a nota em 7, o som de recusa. Logo depois da criação, a tela abre para distribuir os pontos iniciais.
- **Arsenal**: rota `story_arsenal`, entrada no hub. Lista de blasters à esquerda, com posse e preço; à direita, a arma ampliada, tiros, dano, saque e o que muda, além dos créditos. Confirmar compra ou equipa. Em estilos sem blaster, esquerda/direita escolhe o espaço da técnica (Frente ou Trás) e o painel diz qual técnica sai.
- **Árvores de habilidades**: rota `story_powers`, acessada por Habilidades no hub; abas Poderes, Lâmina e Blaster. Sem blaster equipado, os nós da aba Blaster aparecem travados com o aviso de equipar uma arma no Arsenal. Confirmar um nó comprado liga ou desliga a técnica, sem seletor de espaço. O Arsenal só compra e equipa a arma. As regras atuais de compra, estados, dependências e seletor estão em “História — compra de habilidades” e “História — aba Lâmina” abaixo. Marcos de abertura dos espaços de poder continuam vindo de `EncounterData.milestone`.
    - O hub mantém a entrada Poderes e acrescenta miniaturas discretas aos nomes dos poderes equipados na coluna direita. Não há painel de botões coloridos, animações chamativas ou mudança no formato do save.
- **Diálogo**: arena do encontro ao fundo, escurecida, com os dois duelistas; título do capítulo no alto; faixa escura embaixo com o nome de quem fala (destaque, espaçado) e a fala, com fade a cada linha. Narração sem nome.
- **Final**: barras de letterbox, título do final em destaque e as falas do narrador surgindo uma a uma (1,6 s); confirmar adianta e depois volta ao hub.

### Combate em plataformas (tasks 53–54)

A visão lateral segue o protagonista, com a área à sua frente aberta e uma faixa legível para o piso seguinte. O cenário segue a grade do duelo. O HUD apresenta vida, Vigor e Fluxo no topo e a instrução atual do tutorial abaixo das barras, com as teclas e botões de `ControlHints`. Jogar › Modos especiais › Combate em plataformas abre uma lista com Tutorial primeiro, quatro fases, seleção de personagem e cor. O cartão à direita mostra o objetivo, oponente principal e recorde da fase. Voltar conserva Combate em plataformas em foco. Na pausa, Continuar, Tentar de novo e Fases. O resultado mostra tempo, dano e coleta, com Tentar de novo, Próxima e Fases. O trecho do mini-chefe enquadra a arena, marca as saídas fechadas e deixa seu nome e vida legíveis. F3 desenha caixas de combate, plataformas, raio de alvo e estado dos atores. O desvio de costas usa o rig e o efeito de contato existentes.

### Combate em plataformas: cartão de objetivo (AT-69; G-2 aprovado pelo autor em 27/11/2026)

O modo usa o **cartão de objetivo** do HUD de missão (ver "HUD de missão (versão 1.1)"), com o widget `ObjectiveCard`: no alto ao centro, rótulo `SEÇÃO 2 DE 5`, o objetivo em uma frase (`Acione as válvulas`), progresso quando há medida (`2/3`, tempo a segurar, presos libertados) e direção e distância do alvo quando ele está fora da câmera. Na fuga, o tempo restante fica à direita do rótulo. Ao concluir a seção, `Seção concluída` pisca por um instante. A instrução do tutorial continua abaixo das barras; fora do tutorial, o título da fase só aparece no início. Dispositivos usam a marca de alvo do HUD de missão quando visíveis. Na derrota, o resultado oferece **Do checkpoint** e **Do início**.

### Cenas narrativas (AT-76)

Tela cheia sem HUD: pranchas na grade de 640 × 360, barras de letterbox que entram em meio segundo, legenda em Oxanium (estilo de linha de informação) e falante acima dela, dentro da barra de baixo, fora da grade. Dica no canto superior direito com os atalhos atuais (`ControlHints`): confirmar avança, segurar cancelar pula a cena. Toque avança. Com efeitos reduzidos, a câmera e as camadas ficam paradas e a troca é só um fade curto.

### Cinemáticas (versão 1.3)

Plano 06 §6.5.

- **Durante a cinemática:** HUD e controles de toque escondidos; letterbox fechado o tempo todo.
- **Pular:** o comando que pula é consumido e nunca vaza para o gameplay (D-C6). Dica no canto da barra de baixo, gerada pelo `ControlHints` com os atalhos atuais (a mesma composição da dica do replay). Um toque de Confirmar ou de ataque, de qualquer jogador, ou um toque na tela, pula a cinemática inteira.
- **Título do round:** o "ROUND 1" aparece na INTRO da partida, depois da cinemática, nunca por baixo dela.
- **Na Exibição,** o cartão de título entra depois da cinemática. Durante a cinemática, Confirmar pula **só a cinemática**, nunca o duelo inteiro; depois dela, vale o comportamento de sempre do modo.
- **Efeitos reduzidos:** a animação dos personagens continua inteira; somem tremor, clarão e estrobo, e a luz agressiva diminui (VFX, "Cinemáticas: transições e efeitos").
- **Opções** (D-C3, decisão do autor de 04/12/2026): "Introdução dos lutadores: Cinemática / Simples / Desligada" e "Finalizações: Cinemáticas / Simples / Desligadas", padrão Cinemática. Saves antigos com a opção ligada migram para Cinemática, preservando a preferência do jogador.
- **Galeria de cinemáticas**, em Extras: tela própria, **separada da Galeria de poderes e execuções**. Toca as cinemáticas (intros, finalizações e confrontos), com escolha de traje e de cor de lâmina, sem duelo nem simulação. Cada uma é liberada depois de vista **inteira** pelo menos uma vez em jogo; sequência interrompida não libera (D-C19). A Galeria de poderes e execuções continua com as finalizações do rig e nunca toca cinemática.

### Saga (task 52)

Quando a campanha estiver jogável, **Jogar › História** abre um submenu com **História** e **Saga** na mesma composição de lista. Voltar devolve o foco a História em Jogar. A Saga volta a esse submenu com Saga em foco.

- **Hub:** lista à esquerda, prévia e equipamento do protagonista à direita, com capítulo e próxima batida na linha de status. **Tutorial da Saga** vem primeiro, com **Continuar**, as telas de criação e progressão pertinentes, e **Voltar**. O tutorial usa uma partida de demonstração, com uma ação por passo e os comandos atuais de `ControlHints`.
- **Briefing:** tipo de missão, objetivo obrigatório, equipamento disponível e condição de vitória. Na primeira entrada num modo ainda não experimentado, oferece o tutorial desse modo e a entrada direta na batida. O HUD de cada modo mantém a mesma composição da missão avulsa.
- **Resultado:** objetivo cumprido ou motivo da falha. Ao vencer, **Continuar** avança. Ao falhar, aparecem **Tentar de novo** e **Voltar à Saga**. A retomada no hub identifica a batida que está pendente.
- **Escolhas e epílogo:** opções de diálogo na lista do tema, com consequência imediata antes da confirmação. O epílogo reaproveita a apresentação dos finais da História. Títulos, objetivos, escolhas e estados entram nas tabelas PT/EN. A composição e os textos serão conferidos em 720p e 1080p quando houver o recorte jogável de [Saga](../content/SAGA.md).

### Treino, Tutorial e desafios

- **Treino (fases 1 e 2)**: teclas de ferramenta F5 (comportamento do boneco: parado, em guarda, atacando, atirando com Poderes ligados, reproduzindo), F6 (gravar até 10 s dos comandos do jogador), F7 (reproduzir a gravação no boneco em loop) e F3 (caixas e estado). O rodapé mostra os comandos dos dois, os dados de quadro do último golpe do jogador (`Forte · bloqueado · −0,30 s`), o comportamento do boneco e o estado da gravação.

- **Tutorial / treinos guiados**: uma instrução no topo, abaixo das barras, com as teclas do preset ativo, e o progresso embaixo (`Passo 3 de 12 · 1 / 2`). Sem quadrados de round.
- **Desafio de parry**: tempo restante e pontos no topo.
- **Treino**: linha de rodapé com os comandos do jogador e do boneco, os dados de quadro do último golpe e o estado da gravação.
- **Fim**: título, uma frase e um resumo em uma linha; a primeira opção leva ao próximo passo.

### Listas (Treinos guiados, Desafios, Galeria da História)

Título no alto, lista à esquerda, detalhe à direita (nome e até seis linhas). Desafios mostram o recorde. Itens não vistos da galeria aparecem como `???` com a dica de onde se liberam, sem nomes. A Galeria da História tem duas colunas: encontros (`1 · O Teste`, `5A`, `9E` para os secretos) e finais; ← → troca de coluna e a dica fica sob os finais.

### Exibição

No menu, Extras tem um item **Exibição**, que abre Duelo de exibição e Sequência de exibição.

Cinematográfica e sem HUD: letterbox ligado o tempo todo, as entradas dos lutadores no começo de cada duelo e um cartão de título no centro (nome do duelo em `ScreenTitleLabel`, os dois lutadores em `InfoLabel`), que entra e sai em fade enquanto a entrada acontece. Rodapé discreto em `HintLabel` com `Confirmar  próximo · Pausa  sair`, gerado dos bindings; no último (ou único) duelo, `Confirmar  pular`. Entre um duelo e outro, o fade do `SceneRouter`. O Duelo de exibição usa a mesma composição, com um só cartão.

Versão 1.3: quando uma cinemática toca na Exibição, Confirmar pula **só a cinemática**; depois dela, Confirmar volta a passar ao próximo duelo, como acima.

### Galeria de poderes e execuções

Mostra só as **finalizações do rig**; as cinemáticas da versão 1.3 têm tela própria, a Galeria de cinemáticas ("Cinemáticas (versão 1.3)"). O item de Extras abre um submenu com **Poderes** e **Execuções**. A seção Execuções usa a mesma cena, sem linha de tier, alvo ou ligar a finalização: ← → troca a execução e cada entrada troca o lutador pelo dono do golpe. A linha do lado diz se é execução marcante ou da família.

Cena de duelo sem rounds, sem a introdução do round nem barras de vida: entra direto na demonstração. Só o medidor de Fluxo de quem lança, com a marca de custo do poder exibido (qualquer poder, não só os caros; os comuns em cor de texto). Painel no topo: nome do poder entre `‹ ›` na cor da categoria (Aurora azul, Eclipse vermelho, Comum na cor do texto, técnicas de lâmina, que gastam Vigor, em cinza secundário), descrição curta, linha do lado ("Aurora · lado da luz"), tier, alvo e repetição; tiers como quatro chips sublinhados na cor do tier. Comandos no rodapé. Ao chegar numa técnica que exige blaster, a Galeria reabre com a dona da arma lançando (Corsária ou Lince) no mesmo item; ela continua lançando os próximos até outra troca ser necessária. `F` (gamepad: ombro esquerdo) liga a **Finalização**: nos poderes e técnicas que têm finalização do rig, a linha de detalhes mostra "Finalização · ligada/desligada" e, ligada, o alvo fica parado com a vida baixa e morre na finalização do rig; o round recomeça sozinho e, com a repetição, a demonstração volta.

### Opções

*Histórico (versão 1.2). Na 1.3, "Introdução dos lutadores" e "Finalizações" passam a ter três estados: ver "Cinemáticas (versão 1.3)".* **Introdução dos lutadores · Ligada/Desligada** (EN: **Fighter intros · On/Off**), ligada por padrão e salva. Desligar mantém o título e a ignição normal de cada round. Na entrada individual o centro fica livre até o título; Confirmar ou qualquer ataque adianta ambos os lutadores ao título. O título não pode ser pulado.

Idioma, dificuldade, efeitos, som, música, volumes, teclado (preset e Configurar teclas), Poderes, replay do golpe final, finalizações, segurar para disputar (J1 e J2), vibração, vídeo. Valores salvos.

> Implementada na fase 6 (`screens/options/`): título OPÇÕES, lista centralizada `Opção · valor` (← → ajustam, Confirmar avança, Voltar ou `Esc` voltam ao menu), com Idioma, Dificuldade, Efeitos, Replay do golpe final, Finalizações, Poderes, Segurar para disputar J1 e J2, Volume geral, Música, Efeitos sonoros (passos de 10%), Tela cheia e V-Sync (fora da Web). Tudo aplica na hora e é salvo. Faltam o teclado (Configurar teclas) e a vibração, que entram com o remapeamento.

> Toque (08/11/2026): Controles de toque, Tamanho e Opacidade entram depois de Vibração. Preset de teclas e Configurar teclas ficam escondidos quando o dispositivo é o toque. Cada linha com valor tem as setas `‹ ›` tocáveis.

### Configurar teclas

Lista "Ação: teclas", Restaurar padrão, Voltar. Confirmar escolhe a ação e pede a nova tecla; tecla repetida troca de lugar; teclas reservadas avisam. Qualquer mudança ativa o preset Personalizado.

> Implementada na fase 6 (`screens/controls/key_config_screen.gd`), para o teclado do J1: linhas `Ação · teclas` (a nova tecla vira a principal e as secundárias ficam), `Esc` cancela a espera, Enter, `Esc` e F3/F5/F6/F7 são reservadas (aviso em vermelho de perigo). Presets nas Opções: Padrão, Setas (setas + `Z X C V`, habilidade `A`, poder `S`) e Personalizado (só aparece depois de uma troca). Gamepad e teclado do J2 ficam com o modo 2 Jogadores. Fase 8: a mesma tela (Teclas e botões) aceita também um botão do gamepad enquanto espera; o mapa de botões vale para os gamepads dos dois jogadores (`Settings.custom_buttons`, salvo em `input/custom_buttons`), com a mesma troca de lugar das teclas; Start, Select e Guia são reservados; os eixos (analógico, LT do bloqueio, RT do poder) continuam fixos e aparecem na linha ao lado dos botões. Restaurar padrão volta teclas e botões.

### Controles

Tabela de duas colunas (ação e teclas atuais). Combinações com `+`; ações que usam a mesma tecla de outro jeito (aparar = tocar a guarda) em linha própria.

> Implementada na fase 6 (`screens/controls/controls_screen.gd`, em Aprender › Controles), lida do InputMap atual: ações à direita alinhadas em cor secundária, teclas à esquerda em cor principal, com Aparar (tocar), Empurrão, Técnicas e Outros poderes (frente ou trás +), Quarto poder.

### Créditos (AT-55, 04/12/2026)

Em Extras › Créditos, na mesma composição dos Controles: título centralizado e tabela de duas colunas, com o papel em cor secundária à direita e o nome ou a origem em cor principal à esquerda. Linhas: criação e programação, arte (direção do projeto, fontes por geração de imagem e conversão em pixel art pelas ferramentas do projeto), música e som (composição e síntese do projeto, amostras VSCO 2 Community Edition, CC0), fonte (Oxanium, SIL Open Font License 1.1), motor (Godot Engine, licença MIT, com o aviso de copyright) e, no fim, o aviso de projeto acadêmico sem afiliação, sem nome de franquia. Textos só nas tabelas de tradução. Confirmar ou voltar retornam a Extras com Créditos em foco. Sem animação além do fade do roteador.

### Menus do Combate em plataformas e da Saga (AT-70; G-3 aprovado em 28/11/2026)

As pranchas estão em [docs/art-briefs/_design-mockups.md](../docs/art-briefs/_design-mockups.md), telas 6 a 13. O autor aprovou a estrutura em 28/11/2026. Os ícones de modo do mapa continuam provisórios e são desenhados em pixel art na AT-88. As decisões abaixo são implementadas nas AT-85 e AT-88.

- **Menu de Plataformas:** estende o console tático de Operações (`TacticalList` com estado por fase, cartão de prévia com o traçado das seções sobre a miniatura da arena, objetivos e inimigos da fase).
- **Estado das fases:** escrito em texto ("nova", "concluída", cápsulas `n/total`), nunca só cor.
- **Hub da Saga:** um mapa dos 9 capítulos, uma faixa por capítulo, com as batidas como ícones de modo em três estados (concluída, atual, bloqueada). O cartão da próxima batida mostra modo, objetivo, vitória, equipamento e recompensa.
- **Tema do caminho:** Aurora `#5aa2ff` e Eclipse `#ff4458`, só em moldura, traço de foco e números. O texto fica nos tokens neutros.
- **Opção bloqueada da Saga:** fica visível, em `tactical_dim`, com "Exige: …" escrito.

**Estado final do Combate em plataformas (AT-85, 28/11/2026):**

- **Menu do modo (`screens/side/side_menu.gd`):** console tático.
  - Cabeçalho com fases concluídas e cores liberadas.
  - `TacticalList` com estado, cápsulas `n/total` e melhor tempo de cada fase.
  - Prévia com a miniatura da arena e o traçado das plataformas e seções.
  - Objetivos por seção, chips de inimigo com a placa de armadura e o mini-chefe com retrato de 64 px.
  - Lutador com retrato e ícones de poder.
  - Linha de cor com amostra; a cor bloqueada diz "Libera: …".
  - `KeyFooter`.
- **Pausa e resultado (`side_overlay.gd`):** `TacticalList` centralizada.
  - A pausa mostra a seção e o objetivo atual.
  - O resultado mostra tempo, dano, cápsulas por seção, objetivos (feito ou pendente), a comparação com o melhor tempo e o motivo da falha.
- **Variação comum nova:** `TacticalDangerLabel`.
- **Regras de texto e retrato:** os textos vêm de `SIDE_MENU_*`, e as regras de exibição ficam em `side_menu_model.gd`. O retrato pequeno é uma imagem em escala 1 dentro de `TacticalChip`, porque o `PortraitFrame` é feito para cerca de 200 px.

**Estado final da Saga (AT-88, 28/11/2026):**

- **Hub (`screens/saga/saga_hub.gd`):** console tático.
  - Mapa dos 9 capítulos em faixas, com número no tom do caminho, título, estado escrito e batidas como chips de duas letras (provisórios até os ícones em pixel art).
  - À direita: nome, caminho e equipamento, o protagonista em `FighterPreview` (metade da escala), o cartão da batida e a lista.
  - ← → na linha "Continuar Saga" inspeciona as outras batidas do capítulo atual.
- **Páginas:**
  - Briefing com modo, vitória, equipamento e recompensa; nas escolhas, a opção bloqueada fica esmaecida e mostra o motivo, e a consequência da opção em foco aparece no cartão.
  - Resultado com "Próxima batida" ou o motivo da falha em `TacticalDangerLabel`, "Tentar de novo" e Equipamento.
  - Equipamento (Atributos, Poderes, Arsenal, Hangar) com o resumo de cada um.
  - Epílogo com o final e as escolhas feitas.
  - Tutorial no próprio hub.
- **Criação:** "NOVA SAGA" por parâmetro (`title_key`); a História mantém "NOVA CAMPANHA".
- **Tema:** nenhuma variação nova; a Saga usa as comuns da AT-85.
- **Regras de exibição:** ficam em `saga_hub_model.gd`.

## Acessibilidade

- Não depender só de cor: vida baixa pisca; o desequilíbrio aparece na lâmina e na pose.
- **Efeitos reduzidos** (ver VFX). Nas cinemáticas da 1.3, a animação dos personagens é preservada; tremor, clarão, estrobo e luz agressiva somem ou diminuem.
- **Segurar para disputar** na disputa de lâminas.
- Remapeamento completo de teclado e gamepad (tela Teclas e botões).
- No toque: tamanho e opacidade dos controles, e textos de leitura maiores.
- Legendas sempre ativas nas falas (o jogo é todo em texto; se houver voz, legendas continuam).

## Toque (celular e tablet no navegador)

Decisão do autor (08/11/2026): o jogo roda no celular pela **mesma build Web**, aberta no navegador. Não há app. Todos os modos funcionam no toque. A única exceção é **2 Jogadores**, que continua pedindo teclado ou controles.

### Dispositivo em uso

- O jogo sabe se o jogador está no teclado (com mouse), no controle ou no toque.
- Em celular e tablet, começa no toque. Apertar uma tecla ou um botão do controle troca para aquele dispositivo; tocar na tela volta para o toque.
- **Os controles de toque só aparecem quando o dispositivo é o toque.** No PC nada muda.
- Dicas, rodapés e lições seguem o dispositivo. No toque, mostram o nome do botão da tela (`Rápido  atacar`, "Toque em Rápido"). Telas de remapear teclas e botões não aparecem no toque.
- **Opções › Toque:**
  - **Controles de toque:** Automático (padrão), Ligado ou Desligado
  - **Tamanho:** 100, 120 ou 140%
  - **Opacidade:** 40 a 100%, em passos de 20

### Estilo dos controles

- Círculos com fundo escuro translúcido (`touch_fill`, o painel tático a 55%) e borda fina de destaque (`touch_line`, o destaque a 55%).
- Rótulo curto em Oxanium, maiúsculo, na cor do texto, vindo da tabela de tradução.
- Pressionado: o fundo fica `touch_pressed` (painel elevado a 85%) e a borda fica com o destaque cheio.
- Botão indisponível (sem quarto poder, poder em recarga nas Operações) fica a 35%. Não muda de cor.
- **Sem ícones de desenho, sem cores novas, sem glow, sem animação** além da troca de estado.
- Medidas na base 1080p, multiplicadas pelo Tamanho:
  - botão principal com 128 px de diâmetro (cerca de 10 mm num telefone de 6,5")
  - botões secundários com 104 px
  - stick com base de 150 px de raio e pino de 56 px
  - nada a menos de 40 px da borda da tela
- **Stick flutuante:** nasce onde o dedo encosta dentro da zona do stick (metade esquerda da tela, abaixo da faixa da HUD). Fora de uso, aparece só como um contorno apagado no ponto de descanso. Zona morta de 25% do raio.
- **Multitoque:** cada dedo é seguido sozinho. Stick e botões funcionam ao mesmo tempo, e um dedo que sai de cima de um botão sem soltar continua segurando o botão.
- Os controles de partida somem nas cinemáticas com letterbox (introdução, replay do golpe final, execuções), na pausa e nas telas de resultado.
- **Pausa:** botão pequeno de 72 px no alto, ao centro, sobre a faixa vazia entre as barras. Duas barras verticais desenhadas, sem texto.

### Duelo

Vale também para Arcade, Sobrevivência, Treino, Tutorial, Desafios, lutas da História e Caçada.

```
 [vida]                    (II)                    [vida]


      ( )                                  (HAB) (POD)
     (   )  stick                     (ESQ)  (PULO)
      ( )                         (GUA) (FOR) (RÁPIDO)
```

- **Esquerda:** stick flutuante. Esquerda e direita andam. Puxar para baixo é a **esquiva** (`evade`), igual ao stick do controle; a esquiva de precisão é a mesma esquiva no tempo certo.
- **Direita:** arco centrado perto do canto.
  - **Rápido** é o botão principal, no canto.
  - No primeiro anel: Forte, Guarda e Pulo.
  - No segundo anel: Esquiva (`dodge`), Habilidade e Poder.
- **Poder 4:** só para quem tem o quarto espaço, acima de Habilidade e Poder. Aperta Poder e Habilidade no mesmo tick, que é o acorde do quarto poder.
- Fora da luta (introdução, entre rounds, replay), tocar na área vazia vale Confirmar (pular, continuar).

### Operações, Infiltração e Operação contínua

```
 [vitais]              [cartão de objetivo]


 [aliados·barreiras]                     (P1)(P2)(P3)  [arma]
      ( )                        (GUA)
     (   )  mover          (COR) (ESQ)      ( )  mirar
      ( )                (INT)             (   ) e atirar
```

- **Stick esquerdo:** mover, analógico.
- **Stick direito** (zona do quarto inferior direito, fora dos botões): mira na direção do dedo. Passar de 60% do raio **atira** (segurar mantém o fogo automático). Ao soltar, a mira fica onde estava.
- **Botões:**
  - Guarda: segurar defende, tocar apara
  - Esquiva
  - Corte (`strike`; na Infiltração, `takedown`)
  - Interagir: só aparece enquanto o aviso de contexto está na tela
- **Correr** e **Furtivo** são dois botões menores (100 px) que alternam, acima do stick esquerdo, e ficam com a borda cheia enquanto ligados.
- **Poderes e arma:** os quadros de poder da HUD e a etiqueta de arma **são os botões**.
  - Tocar num quadro lança aquele poder.
  - Tocar na arma troca de arma.
  - Segurar a arma por 0,33 s abre a cruz de ordens (Seguir, Segurar aqui, Proteger) como três botões. Tocar num deles dá a ordem; soltar fora fecha sem mudar nada. É o mesmo menu do controle.
- No toque, as etiquetas Aliados/Barreiras/Suprimentos sobem para cima da zona do stick esquerdo.

### Combate de naves

- **Stick esquerdo:** os lados giram a nave, para cima acelera e para baixo dá ré, tudo analógico.
- **Botões à direita:** Disparo (segurar mantém o fogo), Secundária e Impulso. Pausa no canto superior direito, porque o cartão de objetivo ocupa o alto ao centro (o mesmo vale para as Operações).

### Menus e telas

- Tocar é clicar: toda tela funciona com o mouse e, por isso, com o dedo. Toda lista, seta de opção, chip e página pode ser tocada.
- O chip **Voltar** fica no canto superior esquerdo de toda tela de menu, só no toque, no mesmo estilo de chip tático. Ele some onde Voltar não faz sentido: abertura, diálogo, final, raiz do menu principal, pausa e partida.
- Telas de texto (abertura, diálogo, final) avançam com um toque em qualquer lugar. No diálogo, o chip **Pular** fica no lugar do Voltar.
- Ações de tela que não estão numa lista (traje, variante, poderes e cor na seleção; páginas; galeria; boneco de treino) viram uma fileira de chips tocáveis acima do rodapé, só no toque.
- Opções com valor têm setas `‹ ›` tocáveis dos dois lados do valor.
- Nome do protagonista: o teclado do aparelho abre no campo de texto.

### Celular no navegador

- **Paisagem obrigatória.** Em retrato, uma tela escura pede para girar o aparelho, com texto centralizado. Ela pausa a partida.
- **Tela cheia:** o primeiro toque pede tela cheia e trava a paisagem quando o navegador permite (Android). No iPhone o navegador não permite, e o jogo usa a área visível.
- **Legibilidade:** no toque, os textos de leitura (dicas, rodapés, briefing, diálogo) sobem para o mínimo de 27 px na base 1080p. Títulos e HUD não mudam.
- **Vibração:** com Vibração ligada, golpes fortes, choques e K.O. vibram o aparelho quando o navegador permite (Android). No iPhone não vibra.
- **Debug no toque:** tocar com quatro dedos ao mesmo tempo equivale ao `F3`. O overlay também desenha as zonas dos sticks, a área de toque de cada botão e os dedos ativos. São quatro dedos, e não três, porque nas Operações três dedos é jogo normal (dois sticks e um botão).
- **Tamanhos de leitura no toque** (`data/touch/readability.tres`): HintLabel 20 → 27, CaptionLabel 18 → 24, InfoLabel 22 → 26, TacticalCaptionLabel 21 → 24. Os demais textos de leitura já têm 27 px ou mais.

## Não fazer

- Botões coloridos, gradientes chamativos, ícones cartunescos.
- Barras grossas ou HUD cobrindo a luta.
- Mais de uma fonte.
- Texto escrito no código.

O editor de conjunto da seleção inclui Frente, Trás e Ar para técnicas, com o mesmo ciclo por setas dos poderes e restauração do conjunto base. Corte Projetado pode ocupar qualquer um desses espaços; técnicas exclusivamente aéreas só entram em Ar.


### História — compra de habilidades

O hub mostra o saldo de pontos de habilidade separado dos atributos. Todo resultado, inclusive derrota, informa o ganho em texto localizado. A tela de árvores usa as abas Poderes e Lâmina para o kit do estilo. O ramo básico tem oito nós em duas linhas; o ramo das supremas deriva do sexto nó e fica na terceira linha, com conectores definidos pelos pais dos dados. A compra exige saldo e pré-requisito, mas o tier só impede equipar: um nó comprado mostra “Comprado, exige Fluxo N”. O detalhe mostra custo em pontos, pai, Fluxo/tier e saldo. Confirmar compra um nó disponível e, quando já comprado, abre os espaços; há um botão Comprar visível para mouse. Estados têm legenda e moldura próprias (bloqueado apagado, disponível sublinhado, sem pontos apagado com custo, comprado contornado, equipado com moldura dupla, seleção externa), legíveis sem cor. Navegação pelas ações de menu; as dicas vêm dos bindings.


### História — aba Lâmina

A segunda aba mostra os cinco nós do kit, numa sequência linear, com os mesmos estados e saldo de Poderes. Frente vem comprada; Trás, Ar e Habilidade entram automaticamente no kit ao comprar. O Corte Projetado abre um seletor com Frente, Trás e Ar; escolher substitui apenas aquele espaço. Confirmar na técnica original comprada restaura seu espaço se ele estava ocupado pelo Corte Projetado. A habilidade comprada permanece equipada. A troca de abas usa o botão de variante (binding do menu, V / botão oeste no padrão) ou clique; o rodapé informa o comando. Ícones de lâmina usam destaque neutro e mantêm leitura em cinza.

A navegação de menu tem bindings explícitos de gamepad no InputMap central: botão sul confirma, leste volta e D-pad navega. As teclas existentes permanecem. Isso corrige a ausência de botão no ui_accept observado na Godot 4.7.2 usada na validação.

A Galeria aguarda o término do Instinto e de todas as fases da Singularidade antes de repetir. Na demonstração da finalização da Singularidade, o alvo recebe vida suficiente para atravessar as extrações e morrer somente na massa final; o comando e a legenda de Finalização seguem os existentes.

### Operação contínua (task 19)

Entrada dentro de Operações após Treinamento. Submenu: Treino de Operação contínua primeiro, Nova operação, Retomar quando houver checkpoint, Voltar. Semente numérica editável e equipamento atual visível. Mapa de sete linhas e três colunas, conectores para mesma coluna e vizinhas. Botões mostram etapa, tipo e trecho. Visitados têm confirmação; alcançáveis têm foco e contorno; demais ficam desabilitados. Painel lateral: semente, vida, melhorias e nomes/efeitos dos modificadores. Evento anuncia sua vantagem. Formas e texto distinguem estados sem depender da cor.

Após sala, três melhorias com nome, efeito e nível/teto. Escolher uma volta ao mapa. Salvar e sair só entre salas. Dentro da sala reutiliza tela/HUD de Operações; pausa permite continuar ou abandonar, sem reiniciar nem salvar. Final mostra resultado, tempo acumulado e marcos cosméticos. Tutorial mantém uma instrução ativa no mesmo mapa/oferta e HUD, com ControlHints; sem nota ou prêmio. Widgets e estilos táticos existentes, cores de UiPalette, nenhum asset novo de imagem ou som.


### Operação contínua: interface ampliada (1.2)

- **Ícones:** 24 px, desenhados por `tools/art/make_endless_icons.py` no mesmo estilo dos ícones de poder (preenchimento na cor do tema, borda de fundo, faixa superior clara), em `assets/ui/endless/`. Cor por família: salas comuns e melhorias em `accent`, elite, chefe, modificadores e chefes em `eclipse`, descanso e eventos em `aurora`. Mostrados em 2× (48 px na base 1080p), nearest.
- **Menu da operação:** além de treino, nova operação, retomar e semente, o painel lateral explica cada tipo de sala e os três chefes possíveis, com ícone e uma linha.
- **Mapa:** cada nó tem o ícone do tipo de sala; o último mostra o ícone e o nome do chefe sorteado. Ao focar um nó, a linha de estado diz o que a sala tem e o formato dela.
- **Painel da run:** semente, vida, salas e tempo; chefe final com descrição; modificadores com ícone; **Passivas**, uma linha por melhoria comprada, com ícone e pips de nível; **Reforços da operação**, com aliados e poderes extras.
- **Melhorias:** cada oferta tem ícone, nome, nível e pips; abaixo, ícone e efeito.
- **Evento:** duas ofertas com ícone e o detalhe sorteado (qual aliado, qual poder) e "Seguir sem nada". Não há salvar nessa tela; a escolha vem antes da oferta de melhorias.
- Estados continuam distinguíveis sem cor: texto, ícone e pips.
- **Técnicas de lâmina (ajuste 1.2):** cinco ícones novos no mesmo gerador e cor `accent`: Giro (arco fechado com seta), Resposta (lâmina sobre escudo), Misericórdia (lâmina vertical sobre traço), Sifão (gota com lâmina) e Lâmina longa (lâmina com seta de alcance). No plano superior, o Giro desenha o arco de corte em volta inteira.
- **Salas secretas:** a parede falsa é desenhada com o mesmo ladrilho de parede, sem marca. A porta trancada usa o desenho de porta existente. O interruptor é o ladrilho de parede com uma fenda curta de 2 px em `tactical_dim`, visível de perto e sem brilho; acionado, a fenda passa a `accent`. O esconderijo é um losango pequeno em `potential` com contorno de fundo, que some ao ser pego. O cartão de objetivo pisca "Passagem secreta aberta" e "Esconderijo: melhoria ao concluir a sala"; a oferta seguinte diz qual nível o esconderijo deu. Sem asset novo de imagem ou som: a abertura reaproveita o som de porta, e o prêmio, o de confirmação.