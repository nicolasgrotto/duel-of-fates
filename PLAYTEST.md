# PLAYTEST — Roteiro de validação

Roteiro para o autor validar, jogando, o que entrou na fase 7.5 (revisão de combate e animação) e no começo da fase 8. Cada item diz **como testar**, **o que deve acontecer** e **onde ajustar** se não estiver bom. Anote o número do item e o que sentiu; o agente seguinte corrige a partir disso.

Legenda: ✅ ficou bom · ⚠️ funciona mas a sensação ou o número precisa de ajuste · ❌ não funciona.

## 27. Blasters (1.1.1)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 27.0 | Andar com o mouse parado, em qualquer personagem | A mira continua apontando para o mesmo ponto da tela, sem girar |
| 27.0b | Encostar em soldado, Pesado e Guarda de campo | Eles golpeiam com arco à vista; guarda e parry funcionam |
| 27.0c | Esmagador e Duelista | Esmagador pede distância; Duelista defende disparos de frente, empurra com Repulsão e cede a ataques laterais e parry |
| 27.1 | Segurar o disparo com a pistola da loja | Superaquece no 8º tiro, não mais no 5º. O calor ainda importa? |
| 27.2 | Corsária com a própria pistola, depois com a da loja | A própria é claramente melhor: 16 contra 11 de dano, mais cadência, menos calor |
| 27.3 | Corsária em todas as Incursões, atirando | Vence sem ficar fácil demais? O piloto de testes vence as sete |
| 27.4 | Lince com o Emissor | Melhor que a pistola da loja (13 contra 11 de dano, menos calor) e abaixo da Corsária (16) |
| 27.5 | Rifle e Rifle de precisão sem treino, com Guardião | Dá para vencer? O piloto de testes perde quatro das sete com o Rifle, mas ele atira mal e quase não se defende |

## 26. Interface da 1.1, ordens e tutoriais

**Como jogar:** a mesma build local da seção 25. Nada é publicado.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 26.1 | Console de Operações, 1280×720 e 1920×1080 | Grupos Treinamento, Infiltração e Incursão; barra ciano na seleção; prévia inteira, sem cone cortado; nada corta nem cria rolagem; rodapé com teclas |
| 26.2 | Setas, Enter, Esc e mouse no Console | Navega só pelas linhas, pula títulos; Enter inicia; passar o mouse seleciona; clique confirma |
| 26.3 | Painéis Personagem e Arma | Mesma composição; ← → trocam traje; a tecla de lâmina funciona |
| 26.4 | Mapa de setor | Rota ciano sobre o que foi concluído e tracejada à frente; colchetes âmbar na seleção; círculo tracejado ao passar o mouse; primeiro clique seleciona, segundo inicia; nome legível sobre as linhas |
| 26.5 | Painel da missão no mapa | Objetivo, briefing, tipos de inimigo, ameaça, melhor nota, situação e recompensa, sem cortar nas seis missões |
| 26.6 | Hangar e Oficina juntos | ↑ ↓ na coluna, ← → troca entre naves e melhorias; Enter usa a nave ou compra; a nave em foco recebe a melhoria; barra ciano mostra o ganho |
| 26.7 | Comprar melhorias em duas naves | Cada nave tem as suas; comprar em uma não muda os pontos da outra; `MÁX` e `Resta 1 nível` corretos; Refazer só afeta a nave em foco |
| 26.8 | Save antigo com a Oficina comprada | As melhorias continuam em todas as quatro naves. Nada se perde |
| 26.9 | HUD de missão nas Incursões | Um cartão com etapa, objetivo em frase, barra e direção; `Etapa concluída` ao terminar; seta ciano para fora da tela e marca no alvo. Dá para saber o que fazer sem parar de jogar? |
| 26.10 | HUD na Infiltração | Rótulo mostra a segurança; alarme troca a borda para perigo; alvo e distância corretos |
| 26.11 | HUD nas naves | Mesmo cartão, onda, fase, casco aliado e alvo; impulso e míssil em etiquetas com tecla |
| 26.12 | Comandos no rodapé | Aparecem 12 s no início, somem aos poucos, voltam ao reiniciar e estão na pausa; nunca cobrem os poderes |
| 26.13 | Terminal de suprimentos | Todas as ofertas visíveis; marcas de nível, `MÁX`, `×N`, custo; indisponível apagada com o motivo; Agora → Depois com os números reais; `Resta 1 compra` |
| 26.14 | Comprar cura com vida cheia | Recusada, com o motivo. **Regra nova:** antes gastava o saldo sem efeito |
| 26.15 | `G` com aliados: Seguir, Segurar aqui, Proteger | Etiqueta muda e fica âmbar fora de Seguir; anel âmbar no ponto; aliados ficam lá e continuam lutando; a guarda de lâmina avança a partir do ponto |
| 26.16 | `G` em Corredor dos aliados e Nó de defesa | Proteger aparece e cerca o protegido ou o terminal; sem alvo, o ciclo pula Proteger |
| 26.17 | Extração aberta com ordem dada | Todos seguem para a saída sozinhos |
| 26.18 | Teclas personalizadas antigas | Continuam iguais; `G` só entra se estiver livre |
| 26.19 | Controle físico: segurar Back abre o menu, direcional escolhe; toque em Back troca de arma; direcional e stick movem | Testado no Chrome com controle simulado; ainda não testado com controle real |
| 26.20 | Treino de Infiltração | Passos em ordem, com as teclas atuais, sem nota nem recompensa. Dá para entender sozinho? Dura de 2 a 4 minutos? |
| 26.21 | Treino de Incursão com vários personagens | Todos os 14 passos; o rifle é só do treino; sem poder, o passo de poder é pulado |
| 26.22 | Treino de voo | Oito passos; acessível pelo mapa de setor |
| 26.23 | Tentar travar um treino: gastar barreiras antes, libertar antes da hora, sair da área | Nenhum passo fica impossível; só conclui sozinho quando a ação já foi feita ou o alvo sumiu, e o `F3` mostra o passo e o motivo |
| 26.24 | Terminar treinos e voltar ao menu | Recordes e pontos da Oficina inalterados |

## 25. Atualização 1.1 das Operações

**Como jogar:** `godot --headless --path . --export-release "Web" build/web/index.html`, depois `python -m http.server 8000 --directory build/web` e abra `http://localhost:8000`. Build local: nada é publicado. No editor a janela agora abre em 1280×720 e encolhe para caber na tela.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 25.1 | HUD no navegador em 1280×720 e 1920×1080 | Barras, rodapé e os três quadros de poder inteiros, sem corte |
| 25.2 | Personagem com blaster: segurar o disparo até travar | Barra de Calor sobe, fica âmbar acima de 70%, vermelha e pulsando em Superaquecido · Resfriando, com um traço onde a arma volta |
| 25.3 | `Shift` e `C` | Um toque liga, outro desliga, ligar um desliga o outro; a linha de status diz Correndo ou Furtivo; a sensação ficou melhor que segurar? |
| 25.4 | `1` `2` `3` e `R` com Sombra, Guardião e Ceifador | Poderes do conjunto de cada um, recargas independentes, tecla e segundos no quadro. Avaliar a sensação de Raio, Estrangular, Congelar, Cura, Ira e Arremesso no plano superior |
| 25.5 | `F` e `V` | Corte com qualquer personagem; `V` dispara sem o mouse |
| 25.6 | Linha Arma no menu e no painel de personagem | Lista com a arma própria e as cinco do Arsenal, treino do personagem, uso e números |
| 25.7 | Guardião com Pistola | Híbrido: lâmina acesa na outra mão, `X` não faz nada |
| 25.8 | Haste com Rifle e Garça com Rifle | `X` troca entre disparo e lâmina; a Haste troca e atira melhor que a Garça. `F` em modo de disparo troca e corta sozinho; a guarda troca e defende |
| 25.9 | Vespa, Brasa, Haste e Ceifador com Pistola | Exigem troca, porque as duas mãos estão na lâmina |
| 25.10 | Atirar e cortar em cima de aliados e prisioneiros, e devolver disparos neles | Nunca sofrem dano. Disparos inimigos e explosões ferem; a falha por aliado perdido continua |
| 25.11 | Todos os inimigos novos | Guarda de campo com círculo tracejado, sapador armando com círculo vermelho, reparador recuando, Passo de Ferro lento com linha de mira e explosão. Cada um pede uma resposta diferente? O desenho do Passo de Ferro convence? |
| 25.12 | Setas vermelhas na borda da tela | Apontam para inimigos alertados fora da câmera; ajudam ou poluem? |
| 25.13 | Libertar aliados: fuzileiro, artilheiro, atirador, socorrista, guarda de lâmina | Agem sozinhos, cada um do seu jeito; os sprites se distinguem |
| 25.14 | `E` com cargas, longe de objetos | Barreira de campo; com carga de muralha, três tiles. Fogo aliado atravessa, inimigo bate; inimigos sem alvo atacam a barreira; quebrar reabre o caminho |
| 25.15 | Terminal de suprimentos em Linha de ruptura, Nó de defesa, Corredor dos aliados e Núcleo de cerco | `E` abre a lista e congela a ação; comprar gasta saldo; sem saldo a linha fica apagada; reiniciar zera tudo. O saldo parece justo? |
| 25.16 | **Duração**: jogar cada Incursão com calma, cronometrando | Comuns entre 5 e 8 minutos, Núcleo de cerco entre 8 e 10. O piloto de testes leva de 2 min 25 s a 3 min 35 s e 5 min 10 s, sem hesitar. **Este é o ajuste que mais depende do autor** |
| 25.17 | Dificuldade de cada Incursão | Exigente sem parecer injusta. Ajustes por missão em `tools/blaster_ops/make_missions.py` |
| 25.18 | Save antigo com Incursões concluídas | Nota, bônus e recompensas mantidos; o menu pede um novo tempo |
| 25.19 | Infiltração com arma e poderes | Tudo funciona e a furtividade não mudou; recargas continuam triplas |
| 25.20 | Controle físico | Poder 2 no ombro esquerdo, poder 3 no stick direito pressionado, troca em Back/Select; guarda só no gatilho. Ainda não testado com controle real |

## 24. Coreografia da Vespa e da Brasa, e forte em sequência

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 24.1 | Vespa: sequência completa de rápidos em quem bloqueia | Cinco golpes diferentes: de cima, reverso com a lâmina de trás, estocada, horizontal com a de trás, tesoura com as duas |
| 24.2 | Vespa: forte e forte de avanço | Corte de cima para baixo com as duas lâminas e dois rastros |
| 24.3 | Vespa: bloquear sequência de rápidos e depois um forte | Lâmina de trás nos golpes baixos, lâminas alternando, X contra o forte, sem salto de pose |
| 24.4 | Brasa: parada e caminhada, comparando com o Eco | Lâmina longa invertida e curta erguida à frente; as duas não podem parecer uma lâmina dupla; Eco sem mudança |
| 24.5 | Brasa: rápidos, forte e Brasa Viva | Curta dá o segundo tempo no 1º rápido, acompanha a estocada e desce enquanto a longa sobe no forte |
| 24.6 | Brasa: bloquear rápidos e forte | Apara com a curta e mantém a longa baixa; X contra o forte |
| 24.7 | Brasa: execuções, principalmente a Tesoura, no último round | Lâmina curta não atrapalha nenhuma; contra a Vespa, nenhuma execução de pegar a segunda lâmina do rival |
| 24.8 | Vespa e Haste: forte, acertar ou ser bloqueado, forte de novo | Segundo forte sai bem mais rápido, com menos dano, e só uma vez |
| 24.9 | Tentar o mesmo depois de errar ou ser aparado | Não encadeia; a recovery continua punível |
| 24.10 | Levar o primeiro forte e reagir na hora | Dá para segurar a guarda, aparar ou esquivar o segundo; deve parecer pressão, não combo garantido. Números em `heavy_chain` de `wasp.tres` e `lance.tres`, e em `CombatConfig.heavy_chain_gap` |
| 24.11 | Lista de golpes de Vespa, Haste e outro personagem, PT e EN | Linha Forte em sequência só em Vespa e Haste |

**Validação automatizada:** 771 testes passando, zero falhas. Matriz idêntica nos commits só de apresentação; depois do forte em sequência, só os confrontos de Vespa e Haste mudam. A sensação dos golpes e o tempo do segundo forte só jogando.

## 23. Incursões, rival e chefe (task 18)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 23.1 | Jogar › Modos especiais › Operações, PT/EN, 720p/1080p | Seis Infiltrações e sete Incursões com imagem/briefing; rolagem alcança Personagem e Voltar. Trocar personagem e voltar conserva foco. |
| 23.2 | Pátio cercado e Linha de ruptura com Guardião sem blaster | Ondas, torres e última guarda cedem a lâmina/guarda/esquiva/poder; extração só abre após objetivos e última onda. |
| 23.3 | Nó de defesa: E mirando espaço livre durante preparação | Implanta até duas barreiras por tentativa, com vida e colisão para ambos os lados; local ocupado, estreito ou durante combate não consome carga. Terminal tem integridade própria; destruí-lo falha a missão. |
| 23.4 | Janela de extração: derrotar cedo a primeira onda | Extração permanece bloqueada até 45 s e derrota da onda final; timer, última onda e abertura são legíveis. |
| 23.5 | Corredor dos aliados: afastar-se, acompanhar e deixar aliado morrer | Protegido só avança com jogador próximo, contorna caixas e ajuda a atirar; extração exige sua chegada e fim das ondas; morte causa falha. |
| 23.6 | Resgatar prisioneiro secundário nas demais Incursões | E recruta antes de qualquer implantação; aliado segue e dispara por conta própria, sem fogo amigo nem aumentar a precisão do jogador. |
| 23.7 | Vetor de recuo e Núcleo de cerco, atravessar 65% e 30% de vida | Mira travada → leque preparado → avanço; fases não voltam, não curam e interrompem preparação antiga. Rival recua lateralmente; chefe mantém silhueta própria. |
| 23.8 | Vitória/derrota, tentar novamente, próxima missão e lista | Banner fecha para resultado com tempo/dano/precisão/bônus e nota C/B/A/S; derrota sem nota. Reiniciar limpa ondas, barreiras, fases e estatísticas; lista conserva foco. |
| 23.9 | Primeira vitória e completar as sete; repetir e reabrir | Cor Arcade do Guardião na primeira, traje Viajante nas sete; sem créditos standalone. Recorde conserva menor tempo, melhor nota e bônus acumulados; save antigo abre sem perda. |
| 23.10 | Integrador: iniciar com personagem e conjunto explícitos | `BlasterOpsMode(..., true, ...)` emite resultado uma vez, sem banner automático, save ou navegação; saída da pausa é delegada ao dono. |

**Validação automatizada:** 752 testes passando, zero falhas (738 anteriores + 14), incluindo conclusão das sete missões só com lâmina e regressão das seis Infiltrações. 23 scripts válidos pelo MCP; 17 verificações do fluxo roteado. 138 capturas nativas 720p/1080p em `build/task18_final_renders/`, com 16 folhas inspecionadas, 152 verificações do percurso e quatro verificações adicionais de barreira; quatro capturas nativas 1600×900 no editor em `build/task18_editor_renders/`. Matriz de 936 duelos idêntica: 25.266 acertos, 1.163 choques, 57 disputas, zero pressões (`build/task18_matrix_comparison.log`). Gerador reproduz arte/dados byte a byte; save isolado e 37 arquivos prévios preservados. Avisos ambientais de certificado/encerramento iguais ao baseline. Controle físico, sensação, áudio ouvido, build Web e desempenho sustentado ainda dependem de validação.

## 22. Operações unificadas (task 17)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 22.1 | Jogar › Modos especiais › Operações, PT/EN e 720p/1080p | Uma lista; cada missão mostra Infiltração, imagem, briefing e recorde antigo; Personagem permanece disponível. |
| 22.2 | WASD, Shift, C/Ctrl, Espaço, E, F, R e mouse | Corrida, furtivo, esquiva, interação, corte/abate, poder e ataque usam o mesmo layout no treino e nas missões; Q/botão direito guarda. |
| 22.3 | Corsária com pistola: mover, mirar, disparar, guardar e cortar | Blaster numa mão e lâmina acesa na outra; guarda não troca as armas. F corta quando não há abate possível. |
| 22.4 | Guardião sem blaster nas seis missões | Mouse esquerdo e F cortam; guarda, esquiva e poderes permitem concluir sem arma temporária. Caixas destrutíveis cedem ao corte. |
| 22.5 | Conjunto explícito com rifle no treino técnico | Rifle recebe mão de apoio e lâmina apagada no cinto; guarda/corte recolhe rifle e mostra lâmina. Rajadas respeitam a arma da História e param ao soltar/defender. |
| 22.6 | Esquivar e lançar poder perto de patrulha | Esquiva faz ruído; poder emitido faz ruído e alerta testemunhas, sem enxergar através de parede. Infiltração usa recarga tripla, visível na HUD. |
| 22.7 | Poder perto de prisioneiro; tiro na fila | Poder não fere/desloca escolta; disparos continuam perigosos. Matar inimigo com poder remove Sem abates. Painéis ainda destravam celas e mínimos de resgate continuam valendo. |
| 22.8 | Personagem → voltar, pausa → reiniciar/voltar, vitória/derrota → resultado | Foco da missão é mantido; reinício zera calor/recargas/objetivos e mantém câmera; banner continua e registros usam os mesmos IDs. |
| 22.9 | Controles e Teclas e botões › Operações, teclado e gamepad | Todos os verbos aparecem; rolagem chega a Voltar; remapeamento vale para ambos os objetivos e não altera duelo. C funciona na Web sem Ctrl+W. |

**Validação automatizada:** 738 testes passando, zero falhas (721 anteriores + 17); as seis missões foram concluídas pelo piloto de intenção no núcleo novo. 19 verificações do fluxo roteado, 180 verificações gráficas (90 por resolução) e 28 scripts válidos pelo MCP. 114 capturas nativas 720p/1080p em `build/task17_renders/`, oito folhas `sheet_*` inspecionadas; três capturas do banner/resultado em `build/task17_flow_renders/` e cinco capturas nativas 1600×900 iniciadas pelo editor em `build/task17_editor_renders/`. Matriz de 936 duelos idêntica antes/depois: 25.266 acertos, 1.163 choques, 57 disputas, zero pressões (`build/task17_matrix_comparison.log`). Saves de teste isolados; 37 arquivos locais prévios preservados byte a byte. Avisos ambientais de certificado e recursos no encerramento da suíte permanecem iguais ao baseline. Controle físico, áudio ouvido, build Web e desempenho sustentado não foram validados nesta tarefa.

## 21. Execuções sorteadas, Arsenal e tranco dos disparos

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 21.1 | Extras › Galeria de poderes e execuções › Execuções: passar por todas | Nove marcantes do elenco, depois as das famílias, com nome. Pode ajustar em `tools/art/make_finishers.py`. A sensação de cada uma só jogando dá para julgar |
| 21.1b | Na mesma lista: Giro baixo, Corte na descida, Corte duplo em X, Tiro e corte, Dois tiros e estocada, Rajada à queima-roupa | Giro com arco de lâmina legível; descida sobe a lâmina e corta para baixo sem girar; Tiro e corte faz um swing normal; Dois tiros e estocada enfia reto; X corta em quatro pedaços; a Corsária ergue o blaster na mão antes de cada tiro |
| 21.2 | Vencer várias lutas com o forte no último golpe | A execução varia, com a marcante da família entre as opções. Em rounds anteriores segue o corte de membro |
| 21.3 | Duelo contra Corsária ou Lince: atirar em quem inicia o avanço com corte | O avanço é cancelado no startup com um tranco. Com o golpe já no ativo, ou com armadura, ele segue |
| 21.4 | Atirar em rajada no mesmo rival | Só o primeiro tiro trava; os seguintes ferem durante a imunidade de 0,6 s. Ajuste em `CombatConfig.bolt_flinch_immunity` e em `flinch` de cada disparo |
| 21.5 | História › Arsenal: comprar e equipar uma arma com um estilo sem blaster, depois abrir Habilidades › Blaster | Créditos sobem só na primeira vitória de cada encontro; a Pistola custa 150 fora do Coldre; a arma aparece no corpo; Saque duplo entra em Frente |
| 21.5b | Na aba Blaster, comprar e desligar nós; guardar a arma no Arsenal; olhar a aba Lâmina | Nenhuma técnica de blaster na Lâmina; desligar ou guardar devolve o sabre ao espaço; sem arma a aba fica travada com aviso |
| 21.5c | Criar personagem Coldre | Começa com Pistola e Saque duplo equipados; Lâmina traz técnicas de sabre. Avaliar se compensa os 10% a menos de dano |
| 21.7 | Duelar com a Corsária e contra ela | Corpo a corpo pesa mais; ainda deve parecer pressão de duas armas, não um Guardião de blaster. Números em `data/characters/corsair/corsair.tres` |
| 21.6 | Usar Pistola, Revólver, Carabina, Rifle e Rifle de precisão nos estilos Técnica, Fúria e Voo | Cada arma dispara o seu padrão. O Rifle solta três; o de precisão um tiro maior, lento de sacar. Preços em `data/blasters/` |

## 20. Núcleo de Operações de blaster (task 16)

Abra `screens/blaster_ops/blaster_ops_training.tscn` e execute com F6. A entrada em Jogar › Modos especiais e as missões são das tasks 17 e 18. O treino não grava progresso. Números em `data/balance/blaster_ops_config.tres`, conjuntos/inimigos em `data/blaster_ops/` e regras em `content/BLASTER_OPS.md`.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 20.1 | Andar com WASD, mirar para o lado contrário com mouse e disparar com botão esquerdo/Espaço | Movimento independente da mira; diagonal normalizada; no controle, stick esquerdo move e direito mira, mantendo direção ao soltar |
| 20.2 | Segurar disparo da pistola até aquecer; soltar e apertar de novo | Quinto tiro enche calor; arma trava por pelo menos 1 s e até esfriar a 40; HUD avisa e a fumaça é discreta |
| 20.3 | Esquivar com Shift cedo, na chegada do tiro e tarde | Dash colide com paredes; preparação/cauda vulneráveis; precisão mostra pulso e zera recarga uma vez, sem devolver o projétil |
| 20.4 | Mirar contra o tiro e tocar botão direito/Q; repetir com guarda antecipada e de costas | Parry devolve pela mira, perfeito acelera; guarda tardia desfaz e gasta Vigor; costas recebem dano |
| 20.5 | Observar os quatro inimigos | Soldado avisa antes do tiro; Atirador mostra linha travada; cada tiro da rajada do Pesado tem preparação e sua frente reduz dano; Investidor fecha distância e ataca em arco evitável |
| 20.6 | Atirar nas caixas marcadas, nas comuns e na parede; atravessar a caixa quebrada | Dano em três estados; com zero vira destroço passável; tiro que quebra termina nela, o próximo atravessa; inimigos usam a abertura |
| 20.7 | E usa Repulsão; na pausa, trocar por Puxão e Barreira | Só um equipado; preparação clara, recarga desde a ativação; Repulsão empurra cone, Puxão aproxima o mais próximo, Barreira absorve tiros por tempo/vida limitados; parede bloqueia poderes direcionais |
| 20.8 | Trocar personagem/poder pela pausa; reiniciar, perder, sair e reabrir | Troca reinicia tentativa; Corsária/Lince/Coldre com primária normal, Guardião com temporária mais fraca; caixas, tiros, vida e recargas restaurados; câmera permanece ativa |
| 20.9 | Pausar segurando tiro/poder e retomar; remapear em Teclas e botões › Operações de blaster; voltar ao duelo | Pausa congela ticks e áudio; comandos pendentes descartados; dicas seguem remapeamento próprio; bindings do duelo preservados |
| 20.10 | PT/EN, 720p/1080p, efeitos reduzidos e F3; ouvir avisos e jogar com gamepad | HUD/controles sem corte; preparações, projéteis, precisão e Barreira legíveis; F3 mostra mira, calor, recargas, colisões, alvos/estados e vida das caixas |

Validação automática: **672 testes, zero falhas**, 35 novos; **936 duelos** idênticos ao baseline; **25 scripts válidos pelo MCP**. Piloto real na cena: **95 verificações sem falha por resolução**, 88 PNGs e oito folhas inspecionadas em `build/task16_renders/`; 1080p nativo em SubViewport próprio. Editor: 12 PNGs nativos de 1600×900 e folha inspecionada, InputMap/pausa e 18 verificações de precisão/cobertura sem falha (`build/task16_mcp_flow_checks.json`). EN/efeitos reduzidos: 10 PNGs em `build/task16_extra_renders/`, nove verificações sem falha por resolução. Logs: `build/task16_tests_full.log`, `build/task16_matrix_comparison.log`, `build/task16_capture720.log`, `build/task16_capture1080.log` e `build/task16_compile_checks.json`. Capturas começam com `capture_progress.cfg`, processos diretos usam APPDATA em `build/task16_userdata`. Arte regenerada idêntica por SHA-256; 37 arquivos preexistentes do autor preservados byte a byte. Avaliação humana de sensação, gamepad físico, áudio e desempenho sustentado continua pendente.

## 19. Estilo Coldre da História (task 15)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 19.1 | Nova campanha, estilo Coldre, Aurora e Eclipse, PT/EN, 720p/1080p | Quarta opção, arma visível no quadril, duas mãos na lâmina e aparência escolhida |
| 19.2 | Habilidade + frente no primeiro encontro | Saque legível, dois tiros e retorno ao coldre; arma não fica na mão em repouso |
| 19.3 | Comprar Trás, Ar e Habilidade na aba Lâmina | Saque de recuo (um tiro), Investida descendente (lâmina) e Fogo de cobertura (três tiros); custos antigos da árvore |
| 19.4 | Guarda ou esquiva de precisão logo após o primeiro tiro | Restante da rajada cancelado, arma recolhida; na guarda, a mão retorna ao cabo e o bloqueio custa mais Vigor por esse intervalo |
| 19.5 | Rival bloqueia, apara e faz esquiva de precisão contra tiros | Guarda desfaz, parry devolve, esquiva confirma sucesso; tiro não interrompe preparação/ativo de golpes |
| 19.6 | Fechar/reabrir História; comprar/equipar/retirar Corte Projetado | Estilo, arma e compras preservados; substituir um espaço e restaurá-lo funciona |
| 19.7 | Conferir sequência de rifle em `build/task15_renders/sheet_*_back_rifle.png` | Mão alcança o ombro, rifle sai das costas, mira usa duas mãos com lâmina baixa, retorno mais lento; variante é dado, sem seletor novo nesta entrega |
| 19.8 | F3; esquiva, disputa e finalização | Id da arma, ticks e rajada legíveis; arma sempre no suporte nesses estados |

Validação automática: **637 testes, zero falhas**, incluindo 22 novos; matriz de **936 duelos** idêntica ao baseline. Nove verificações de captura por resolução. Evidências em `build/task15_tests_final.log`, `build/task15_matrix_comparison.log` e `build/task15_renders/`. Avaliação humana de ritmo, dificuldade e áudio permanece a fazer.

## Caçada a chefes — task 09

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 09.1 | Jogar → Caçada a chefes; percorra os três itens em PT e EN, a 720p e 1080p; confirme e pule a fala | cartão com condição, três fases/poder principal, kit, recompensa e recorde; Voltar não encosta no rodapé; diálogo inicia o duelo | `screens/hunts/`, tema `Hunt*Label`, `strings.csv` |
| 09.2 | A última lição: aparar três fortes perfeitamente e vencer; repetir matando com só dois parries; use Repulsão no Instinto | sucesso só no primeiro caso; Viajante liberado uma vez; fases em 65% e 30%, sem retroceder nem curar; poderes encerram o Instinto | `last_lesson.tres`, `HuntTracker`, perfis das fases |
| 09.3 | O olho da tempestade: observe Raio, marcas da Tempestade e encerramento; vença antes e depois de 90 s | guarda não protege a Tempestade; corrida, esquiva e Barreira dão respostas; tempo inclui tick letal, exclui pausa/intro/K.O./replay; cor do Guardião só no sucesso | `storm_eye.tres`, `HuntCondition.seconds` |
| 09.4 | O peso do vazio: deixe uma Singularidade lançar e terminar a massa com os dois vivos, depois vença; repita matando durante o campo | primeiro caso libera a cor da Sombra; segundo mostra condição não cumprida; estado da condição visível; troca de fase espera campo/massa terminar | `weight_of_void.tres`, `HuntTracker._singularity_pending` |
| 09.5 | Reinicie pela pausa; perca; tente de novo; vença com replay ligado; Continue; reveja o epílogo na lista; reabra o jogo | tentativa nova sem progresso anterior; derrota sem recompensa; replay reproduz fases sem duplicar prêmio; epílogo retorna ao mesmo item; conclusão e melhor tempo persistem | `HuntMode`, `TickRunner.objective`, `SaveService.hunt_best` |
| 09.6 | Compare anúncios com efeitos completos/reduzidos e F3; confira intro/K.O./replay de um duelo comum | fase e condição no F3; pulso de letterbox visível só com efeitos completos; barras existentes agora ocupam a largura da tela, sem mudar combate | `DuelScreen`, `ScreenEffects`, `ModesConfig.boss_*` |

Validação automatizada da task 09: 401 testes sem falhas, incluindo seis duelos coreografados com vitória e condição cumprida/perdida; limiares, recargas, sobrevivência, replay, recompensas idempotentes e migração/persistência. `build/task09_flow_smoke.log` registra 17 verificações do fluxo completo com replay e recarga do save. `build/task09_transition_check.log` mede largura/altura real das barras e a ausência do pulso com efeitos reduzidos; capturas `transition_normal_1280.png` e `transition_reduced_1280.png`. Folhas `phases_1280_sheet.png`, `phases_1920_sheet.png`, `ui_*_sheet.png` e `results_*_sheet.png` em `build/task09_renders/` foram inspecionadas. 1080p renderizado diretamente em SubViewport de 1920×1080, pois a janela física é limitada pelo desktop; sem ampliar imagens de 720p. Capturas usam `capture_progress.cfg`, todos os processos de validação usam APPDATA isolado em `build/task09_userdata`. Ponte MCP sem editor autenticado; cenas executadas diretamente na Godot 4.7.2 com renderização. Controle físico, dificuldade e sensação com jogador humano ainda precisam da avaliação do autor.

## Treino de infiltração — task 10

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 10.1 | Aprender → Treino de infiltração, em PT e EN; 720p e 1080p | mapa superior, boneco e emissor legíveis; objetivo, vida/Vigor e dicas em duas linhas; Voltar do menu não sobrepõe rodapé | `screens/infiltration/`, tema `InfiltrationLabel`, `strings.csv` |
| 10.2 | Ande em todas as direções; corra; use furtivo; deslize pelas caixas e pelos cantos; aproxime-se do boneco | diagonal sem bônus de velocidade, aceleração suave, furtivo vence corrida, corpos e grade sólidos, câmera acompanha respeitando bordas | `InfiltrationConfig`, `InfiltrationGeometry`, `training_map.tres` |
| 10.3 | Aproxime-se do boneco, mire nele e golpeie; tente pelos lados, fora do alcance e através da caixa; gire a mira durante o corte | preparação/ativo/recuperação claros; acerto somente quando a fatia do arco passa pelo alvo, uma vez por golpe; direção travada; parede bloqueia; boneco reaparece após 3 s | `_resolve_swing`, `swing_*`, `InfiltrationView` |
| 10.4 | Fique na faixa de tiro e segure guarda antes do disparo; depois mire de costas; repita com Vigor vazio | frente desfaz sem dano e drena Vigor, sem blockstun; costas recebem dano; guarda vazia continua funcionando; tranco não cancela preparação/ativo de golpe | `guard_degrees`, `BoltData`, `_resolve_player_bolt` |
| 10.5 | Toque guarda na chegada, primeiro com antecipação de ~0,1 s, depois no último instante; use a mira diagonal perto do emissor | comum devolve pela linha; perfeito mira o centro do emissor a 125% da velocidade e mostra anel curto; devolver uma rajada não fecha a janela; novo parry respeita recarga | `CombatConfig.parry_*`, `standard_bolt.tres` |
| 10.6 | Use teclado remapeado, mouse e controle; stick esquerdo anda, direito mira; pressione F3 | ações específicas do treino refletem o J1, mouse também golpeia/guarda, mira independente; F3 mostra posição/velocidade, colisão, mira/arco, guarda/parry e FPS | `InfiltrationBindings`, `InfiltrationPlayerController` |
| 10.7 | Pause durante um tiro; segure ataque na pausa e continue; reinicie; deixe a vida zerar; volte a Aprender e abra Duelar | pausa sem avançar o estado; ataque pendente não dispara ao voltar; reinício limpa tiros/vida/alvos; morto só pode reiniciar/sair; teclas do duelo intactas; nenhum progresso é gravado | pausa local, descarte de comandos, `capture`/`restore`, remoção de aliases |
| 10.8 | Repita a devolução com efeitos reduzidos; ouça tiro, defesa e passos andando/correndo/furtivo | projétil e guarda sempre legíveis; menos faíscas, anel do perfeito mantido; passos discretos em furtivo; zumbido pausa e termina ao sair | pool de `InfiltrationView`, banco original e `InfiltrationConfig` |

Task 10 validada com **426 testes sem falhas**, 25 novos (determinismo/hash/eventos, snapshots, colisão varrida/cantos/corpos, arco por fatia, guarda frente/costas, parry comum/perfeito/rajada/recarga, dano, pools, morte/reaparecimento e controles). Fluxo real via roteador/InputMap: **16 verificações sem falhas** em `build/task10_flow_smoke.log`. **36 capturas** de mapa, movimento, corte, desvio, devolução, F3, pausa, morte, reinício, EN e efeitos reduzidos em `build/task10_renders/`; quatro folhas `core_1280_sheet.png`, `core_1920_sheet.png`, `ui_1280_sheet.png`, `ui_1920_sheet.png` inspecionadas. 1080p usa SubViewport nativo, sem ampliar capturas de 720p. Atlas/sprites regenerados e comparados por SHA-256, idênticos. Medição curta na GT 730 a 1280×720: 59,8 FPS em 300 quadros após aquecimento, pior quadro 18,1 ms, oito draw calls; núcleo ~40,2 µs por tick em 10.000 passos (`build/task10_profile.log`). Isso é uma amostra do treino, não validação de todos os mapas futuros. Processos usam APPDATA em `build/task10_userdata`, capturas começam em `capture_progress.cfg`; ponte MCP sem editor autenticado, cenas rodadas diretamente na Godot 4.7.2 com renderização. Controle físico, conforto da mira e áudio ouvido precisam da avaliação do autor. Patrulhas/visão/ruído/alarmes são a task 11; missões e poderes continuam para a 12.

## Patrulhas e alarmes — task 11

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 11.1 | Aprender → Treino de infiltração; explore o setor sul e a sala à direita, em PT/EN e 720p/1080p | patrulha segue os pontos, sentinela gira sem sair da base, pesado anda mais devagar e tem silhueta mais larga; título/dicas legíveis | `patrol_map.tres`, `enemies/*.tres`, gerador de sprites |
| 11.2 | Aproxime-se fora dos cones; cruze um cone; esconda-se atrás de parede/caixa; compare corrida e furtivo | visão bloqueada pela grade; suspeita sobe até `?`, depois `!`; busca usa último ponto, não acompanha jogador escondido; após perder memória retoma rota | `InfiltrationPerception`, `vision_*`, `suspicion_*`, `alert_memory` |
| 11.3 | Corra perto de inimigo de costas; repita andando/furtivo; golpeie e devolva um disparo contra a parede | alcance de ruído maior na corrida e no combate; som sozinho gera suspeita e investigação, não alerta instantâneo; guarda com Corrida não recebe ruído de corrida | `walk_noise`, `run_noise`, `sneak_noise`, `combat_noise`, `reflected_wall_noise` |
| 11.4 | Aproxime-se de costas de inimigo despercebido e use Abate silencioso (forte/K padrão); repita pela frente, fora do alcance e com alvo suspeito | dica só quando válido; morte instantânea sem ruído e sem reaparecimento; solicitações inválidas recusadas; corte comum continua causando dano/ruído | `takedown_*`, `takedown_target`, `InfiltrationBindings` |
| 11.5 | Provoque alerta; observe corrida ao painel e canalização; inutilize-o com Interagir (Poder/U padrão) antes e durante alarme | só inimigo alertado ativa; sirene/luz/música mudam; inutilizar previne ou interrompe; chamada pendente cancela ao desligar todos; não apaga memória dos guardas | `panel_*`, `interaction_range`, `_step_panels` |
| 11.6 | Deixe o alarme chamar reforços; ocupe um acesso marcado; depois libere-o; enfrente os disparos do pesado com guarda/parry | uma onda em posições fixas, entrada adiada por ocupação inclusive diagonal; sem teleporte junto ao jogador; rajada de três pode ser devolvida e derruba inimigo; sobrevivente lembra o ponto do parry | slots de reserva do mapa, `_spawn_clear`, `BoltData`, `InfiltrationBolt.origin` |
| 11.7 | Pause durante canalização/chamada/tiro; continue, reinicie, saia e reabra três vezes; ligue F3 | estado congelado, áudio suspenso, reinício restaura painéis e reservas; reaberturas mantêm câmera e enquadramento; debug mostra cones/rotas/suspeita/decisão/último ponto; sem escrita de progresso | `InfiltrationScreen`, World2D do viewport, snapshot, `_set_paused` |
| 11.8 | Use efeitos reduzidos, remapeamento e gamepad; ouça passos, aviso, alarme e mudança de música; meça FPS com editor fechado | cones e `?`/`!` continuam legíveis, luz local fica estática, dicas seguem bindings, ações do duelo intactas ao voltar; avaliar conforto e desempenho | `InfiltrationView`, controle do modo, áudio local, configurações de ruído/visão |

Validação da task 11: **457 testes sem falhas**, 31 novos; **24 scripts compilados sem erro pelo MCP**, nove verificações nativas de estado e três reaberturas com câmera ativa. InputMap também acionado pelo MCP. Fluxo roteado via MCP: 17 verificações sem falhas (`build/task11_mcp_flow_checks.json`); fluxo final incluindo câmera: 18 (`build/task11_flow_smoke.log`). Capturas roteirizadas têm **18 verificações sem falhas em cada resolução**, com **32 PNGs 720p/1080p** e seis folhas inspecionadas em `build/task11_renders/`. Sete PNGs nativos de 1600×900 e folha inspecionada em `build/task11_mcp_renders/`; estados em `build/task11_mcp_final_checks.json`. Os percursos usam um checkpoint do mesmo mapa no início da aproximação traseira; o fluxo de menu valida a entrada normal. O MCP revelou dados compactados perdidos em recursos regravados e câmera interna desativada em reaberturas; os dados foram recuperados, a tabela de marcos da História ficou explícita com valores preservados e o viewport do treino recebeu World2D exclusivo. Geradores idempotentes por hash. Matriz do duelo: 936 antes e 936 depois, 13 taxas e contatos idênticos. Amostra de desempenho com editor aberto na GT 730: **55,7 FPS**, pior quadro 33,1 ms; núcleo com IA ~999 µs/tick em 10.000 passos vivos. **60 FPS ainda precisam de validação**, junto da pendência da fase 8. Processos diretos usam APPDATA isolado; todos os scripts de captura, inclusive MCP, definem `capture_progress.cfg` antes de agir. Controle físico, conforto e áudio ouvido ficam para o autor. Distração arremessável/sombras especiais não entraram; missões, extração, menu definitivo e resultados ficam para a task 12.

## 0. Preparação

1. Feche o editor e rode, na pasta do projeto:
   ```
   godot --headless --path . --import
   godot --headless --path . --script res://tools/run_tests.gd
   ```
   **Esperado**: suíte sem falhas (457 testes após a task 11).
2. Abra o jogo pelo editor (F5). Na tela de abertura, digite o segredo **O Equilíbrio** (← ← → → ↑ ↓ ↑ ↓) para liberar os secretos e a variante Eclipse do Predestinado. Isso grava o save real; se não quiser, use um perfil de usuário de teste ou faça backup de `user://progress.cfg`.
3. Teclas padrão do J1: `A`/`D` andar, `W`/`Espaço` pular, `J` rápido, `K` forte, `L` guarda (tocar apara), `Shift` esquiva, `S` esquiva de precisão, `I` habilidade (frente ou trás + `I` = técnicas), `U` poder, `U`+`I` quarto poder, `F3` debug. No Treino: `F5` comportamento do boneco, `F6` gravar, `F7` reproduzir.
4. Deixe o **F3** ligado nos testes de regra: ele mostra estado, fase do golpe, `contacts` (contador da Pressão), `cinematic`, `reserve` (reserva de Defesa) e `disengage ready`.

## 1. Correções

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 1.0a | Tutorial, passo da disputa: fique perto e aperte forte; depois pressione rápido. Repita o Treino guiado da disputa até o fim | o boneco espelha um tick depois; os fortes comprometidos iniciam disputa sem dano; Tutorial avança para Habilidade; treino completa três disputas, uma pressão e um desengajamento | `CombatConfig.clash_window`, `BladeLockConfig` |
| 1.0b | Em 2 Jogadores, fortes próximos separados por 1–4 quadros; depois separados por mais de 4; teste rápidos e técnicas | dentro da janela há choque/disputa; fora dela o mais rápido ainda acerta; duas preparações sem ativo não chocam; nenhum ativo atrasado acerta após o choque | `ClashResolver`, 0,067 s arredondados a quatro ticks |
| 1.0c | Segure guarda contra a sequência do Guardião e os cinco rápidos da Vespa; alterne rápidos e forte | mãos viajam sem voltar à pose inicial entre contatos; antecipação, recuo e faísca próximos do cruzamento | `GuardTracker`, `MotionFamily.block_*`, `release_start`, `contact_swing` |
| 1.0d | Guarda contra Bastião forte, Haste/Investida, Ceifador e forte no salto; repetir à esquerda e à direita | braços alcançáveis, duas mãos no cabo, defesa com o centro do bastão, acompanhamento da altura | `PoseSolver._forecast_guard`, `ArmGeometry`, segmentos do `FighterView` |
| 1.0e | Compare oito famílias paradas/andando em guarda; Treino F5 em guarda; Tutorial bloqueio e parry; ligue F3 | postura defensiva distinta, respiração e transferência de peso; interceptação/velocidade/tempo de contato no debug; nenhuma regra direcional | famílias de movimento e `FighterView.on_event` |

Validação desta rodada: duelos reais capturados a cada três ticks em `build/guard_story_review/guard_*`, com folhas `guard_*_sheet.png` e `guard_families_sheet.png`. Há antecipação e recuo e as mãos permanecem alcançáveis. O teste de contato começa em 12 px e usa limite final de 14 px da grade (28 unidades): a IK e a inclinação no forte aéreo do Ancião deixam uma pequena separação residual no tick inicial; manter esse caso na avaliação da sensação, sem deslocar eventos ou regras para maquiar o desenho. A captura automatizada do Treino seleciona o mesmo comportamento de guarda; o acionamento físico do F5 e a sensação com controle ficam para a rodada do autor.

### 1b. Árvore de poderes da História

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 1b.1 | Hub → Poderes; campanha Aurora nova, Eclipse após capítulo 4, campanha concluída | sete nós em ordem real; inicial na criação; capítulo/título do encontro nos outros; estados por texto e moldura, também em cinza | `StoryPowerTree`, `story_powers`, tema central |
| 1b.2 | Setas/D-pad, confirmar em aprendido, escolher espaço, voltar; hover/clique nos nós e espaços | mesmo cursor; escolha só dos espaços abertos; voltar devolve o foco; repetir poder em outro espaço é recusado; nenhum espaço aberto é esvaziado | `StoryCampaign.equip_power`, navegação da tela |
| 1b.3 | Ganhe os capítulos com marco; abra a árvore; teste uma exigência maior de Fluxo em recurso de teste | espaços vêm dos marcos; próximo nó acompanha o próximo encontro; custo/recarga usam Fluxo da campanha; exigência insuficiente impede equipar | `EncounterData.milestone`, `PowerCatalog.is_allowed` |
| 1b.4 | Confira 720p, 1080p e ultrawide; volte ao hub e reabra a campanha | grafo/detalhes/rodapé legíveis; mesmos ícones no hub; equipamento persiste no formato anterior | âncoras/containers, `PowerData.icon`, `strings.csv` |

Validação automatizada: `tree_render.gd` em `build/guard_story_review/` instancia as três etapas nas três resoluções, verifica sete nós, enquadramento, foco inicial, escolha/retorno, quatro ações de navegação, hover/clique e equipamento persistido em perfil isolado. `tree_*.png`, `hub_middle_*.png`, `tree_states_grayscale.png` e `power_icons_sheet.png` são as evidências. Regeneração dos vinte PNGs comparada por SHA-256; ícones, dados e modelo cobertos pelos testes. Conferência física do controle e preferência de legibilidade dos ícones pequenos do hub ficam para o autor.

### 1a. Introdução dos lutadores

Em Opções, deixe **Introdução dos lutadores · Ligada**. No Duelar, veja cada entrada como jogador e como adversário, sem apertar ataques. Os dois devem caber no enquadramento; o título só aparece depois do assentamento na guarda. Use Revanche para repetir. Ajustes de poses e tempos ficam em `data/intros/<id>.tres`; duração total e título em `CombatConfig`, acessórios e ignição em `EffectsConfig`.

| Personagem | O que conferir na entrada |
| --- | --- |
| Guardião | ignição vertical diante do rosto, descida econômica até a guarda de duas mãos |
| Sombra | espera inclinada, ignição baixa tardia, abertura predatória |
| Bastião | levantamento pesado, teste descendente, recolhimento sobre o ombro |
| Vespa | duas ignições, mãos separadas e giros opostos, guardas distintas |
| Espelho | vertical diante da máscara, parada curta e retorno à vertical |
| Haste | duas mãos sobre a haste durante o levantamento, giro e descida até apontar ao rival |
| Brasa | lâmina invertida junto ao quadril e base baixa, sem giro amplo |
| Forja | peso sustentado com duas mãos e guarda alta sobre o ombro |
| Garça | arco ascendente, volta leve do corpo e lâmina alta atrás do ombro |
| Ceifador | início parado com capa/capuz; mão alcança e baixa o capuz devagar; olhar para o rival; capa temporária se solta e some em degraus; giro começa antes da ignição; primeira ponta acende antes da segunda; final em guarda baixa e larga |
| Eco | falsa guarda alta e giro do punho para a guarda baixa |
| Sombra Desperta | levantamento lento e pesado até a guarda alta atrás da cabeça (primeira luta de chefe no Arcade/Sobrevivência) |
| Soberano | braço avança devagar, ignição tardia com a ponta já no rival |
| Ancião | mãos reunidas junto ao peito, vertical calma e guarda alta |
| Predestinado | giro curto e guarda firme; repetir nas variantes Aurora e Eclipse, com cor e guarda próprias |

1. Observe a passagem do título ao combate em cada personagem: nenhum salto de mãos, arma ou tronco. No Ceifador, repita em Original, Viajante e Sentinela: só as peças temporárias saem; capa/capuz que pertencem ao traje permanecem. Repita espelhado no lado direito e com **Efeitos reduzidos**.
2. Em Revanche, pule uma vez com Confirmar e outra com cada ataque: rápido, forte, habilidade e poder. Teste também os comandos do J2 em 2 Jogadores. Os dois vão juntos à guarda e ao título, sem gastar Vigor, lançar ataque ou começar a luta antes do título. Repetir toques durante o título não deve eliminá-lo.
3. Termine um duelo de dois ou três rounds: só o primeiro mostra as entradas individuais; os demais têm a ignição e o título normais. Veja o replay final inteiro, inclusive depois de ter pulado a entrada.
4. Desligue **Introdução dos lutadores**, saia e abra o jogo novamente. A opção permanece desligada e o primeiro round usa a intro curta. Religue e repita. Confira o texto em português e inglês e navegue até Voltar: a lista rola mantendo seleção e rodapé visíveis.
5. Confira a regra nos inícios de Arcade, História e Sobrevivência. Depois abra Treino, Galeria, Tutorial, todos os Treinos guiados, Desafios e Desafio de parry: não há entrada individual mesmo com a opção ligada.
6. Ligue F3 durante a entrada: `intro`, tempo, duas ignições, `hood` e `cloak` acompanham o que se vê. Ao chegar à luta, acessórios temporários ausentes. O teste automatizado percorre cada tick das mãos e compara a pose assentada com a guarda da própria família.

Validação técnica desta entrega: capturas em GPU a 60 ticks/s, folhas de contato de todos os ticks dos 16 recursos de personagem, trajes do Ceifador, lado direito, pulo e efeitos reduzidos; duelo pelo editor até vitória, replay e resultado. Evidências locais em `build/intro_review/` (fora do git). Os harnesses próprios de `.preview/` são temporários e removidos ao concluir; os arquivos preexistentes dessa pasta são preservados. O playtest usou outro arquivo de progresso, e os testes automatizados usaram uma pasta APPDATA isolada.

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 1.1 | Extras › Galeria de poderes. Com ← → passe por **Dreno, Congelar, Truque Mental, Estrangular, Repulsão, Repulsão Suprema e Puxão**, nos tiers 2 a 4 (↑ ↓) | todos acertam o alvo parado: Dreno puxa o fio, Congelar prende no gelo, Truque Mental mostra os anéis sobre a cabeça, Estrangular ergue o alvo | distância da Galeria: `TrainingConfig.gallery_reach_ratio` (`data/balance/training_config.tres`) |
| 1.2 | Na mesma Galeria, passe pelas técnicas (depois dos poderes) | todas acertam o alvo; a Varredura não aparece mais na lista | — |
| 1.3 | Treino com a **Haste** e com o **Soberano**: `I` sozinho, a ~2 corpos de distância | Investida da Haste: haste recolhida no quadril, passo longo, braço esticado até a ponta; acerta de longe e o Ponto doce aumenta o dano na ponta | `data/characters/lance/lance.tres` e `sovereign.tres` (sub-recurso `*_ability_move`) |
| 1.4 | Contra a Haste no Treino, toque `L` na hora da Investida | é aparada como um forte (parry perfeito desequilibra a Haste) | — |
| 1.5 | Treino com **Brasa** (trás + `I`), **Eco** (trás + `I`) e **Predestinado Eclipse** (frente + `I`, variante com `V` na seleção) | Corte ascendente, Avanço com corte e Avanço com corte, respectivamente; a técnica Giro não existe mais (os nove que a usavam receberam Corte ascendente, Avanço com corte ou Estocada, ver CHARACTERS) | técnicas em cada `data/characters/<id>/<id>.tres` |

## 2. Animação

Use Aprender › Treino com o boneco parado (`F5` alterna o comportamento). Troque de personagem pela seleção.

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 2.1 | Olhe a guarda parada de cada família | Guardião/Ancião/Predestinado: lâmina diagonal à frente do rosto, mão de trás no pomo · Esgrimista: Espelho com lâmina vertical e Soberano com lâmina à frente, ambos com mão livre atrás; Haste com duas mãos no cabo longo · Agressor: Sombra com guarda baixa à frente e Sombra Desperta alta atrás da cabeça · Colosso (Bastião, Forja): lâmina alta sobre o ombro · Dançarina (Garça): lâmina para trás · Golpeador: Brasa com empunhadura invertida · Vespa: uma lâmina alta à frente, a outra baixa e invertida atrás · Ceifador: bastão atravessado | guarda: `guard_angle` e `guard_grip` em cada personagem; mãos: `MotionFamily` em `data/families/*.tres` (`back_hand_spacing`, `free_hand`, `off_guard_hand`, `off_guard_angle`) |
| 2.2 | Teste da silhueta: com o brilho da arena baixo, os personagens continuam distinguíveis pela forma de segurar? | sim | idem |
| 2.3 | Sequência de rápidos (`J` repetido colado no boneco) com cada família | cada passo com um corte diferente (descendente, ascendente, estocada, horizontal com o tronco torcendo, giro como fecho) e o corpo indo na frente do punho | tipo de corte: `cut` de cada golpe; atraso do punho: `MotionFamily.wrist_lag`; volta à guarda: `recover_share` |
| 2.4 | **Vespa**, sequência de 5 rápidos | as duas lâminas alternam: nos passos 2 e 4 a lâmina de trás conduz o corte e a da frente sobe para a guarda; o 5º fecha com giro | `PoseSolver._place_second_blade` (apresentação) |
| 2.5 | Forte (`K`) com Sombra e Garça | Agressor e Dançarina soltam a mão de trás no follow-through (giro com uma mão) | `MotionFamily.one_hand_follow` |
| 2.6 | `F5` até o boneco **atacando**; segure `L` | a guarda muda conforme o golpe: alta (lâmina deitada sobre a cabeça) contra descendente, baixa contra ascendente, inclinada contra estocada; faíscas no ponto onde as lâminas se tocam | `PoseSolver` (`BLOCK_*`); distância máxima para usar o contato: `EffectsConfig.blade_contact_snap` |
| 2.7 | Frente + `I` (Avanço com corte) com Guardião, Sombra e Ceifador, a ~2 corpos do boneco | 1) arrancada baixa com a lâmina recolhida e imagens residuais; 2) corte no fim do avanço (Guardião desce, Sombra sobe, Ceifador gira o bastão na arrancada) e uma pausa curta na pose final | `MotionFamily.dash_cut`, `dash_twirl`; tempos e avanço em `data/techniques/dash_slash.tres` |
| 2.8 | Pule e aperte `I` no alto com Sombra, Garça e Ceifador (Investida descendente) | antecipação encolhida com a lâmina erguida; Sombra e Ceifador descem cortando até o chão, a Garça faz pirueta e estoca; no pouso: faíscas e poeira onde a lâmina toca, joelho dobrado e pausa | `MotionFamily.plunge_cut`, `plunge_pirouette`; faíscas: receita `plunge_impact` em `effects_config.tres`; poeira: `PowerVfxConfig.plunge_dust`, `plunge_chunks` |
| 2.9 | **Vespa**, trás + `I` (Arremesso da lâmina), longe do boneco | as duas lâminas saem com um pequeno intervalo, em arcos espelhados, girando em sentidos opostos, e voltam; as mãos ficam estendidas esperando | `PowerVfxConfig.dual_throw_delay`, `dual_throw_arc` |
| 2.10 | Colado no boneco, pulo duplo para a frente passando por cima dele | cambalhota ao passar e pouso já virado para o boneco | `MotionFamily.vault_time` |
| 2.11 | Leve uma Repulsão (Galeria ou Duelar) com **Vespa, Garça ou Ceifador**, e depois com **Bastião ou Guardião** | as ágeis fazem mortal para trás e pousam em guarda; as outras derrapam com a mão no chão; o tempo de punição é o mesmo | `MotionFamily.acrobatic_recovery`, `tumble_time` |
| 2.12 | Com cada família, ande para os dois lados, faça rápidos, forte, guarda, esquivas e técnicas; observe também atingido e atordoado | mãos acompanham o tronco, cotovelos dobram com folga, cabo fica nas mãos durante as transições; o antebraço de trás aparece sobre a roupa ao segurar o cabo; nenhuma mão solta da arma ao virar | `MotionFamily.arm_reach`, `arm_extension`, `arm_fold_margin`, `front_elbow`, `back_elbow`, `windup_elbow`; `ArmGeometry` |
| 2.13 | Compare as guardas altas de **Bastião, Forja, Garça e Sombra Desperta**, a vertical do **Espelho**, a invertida da **Brasa** e as duas lâminas da **Vespa** | mãos fora do rosto, guardas distintas; Esgrimista e Golpeador equilibram com a mão livre atrás e relaxam essa mão ao andar; a Haste conserva **duas mãos** no cabo longo | `guard_grip`/`guard_angle` dos personagens; `free_hand`, `walk_free_hand`, `off_guard_hand` nas famílias |

## 3. Poderes

Galeria de poderes (↑ ↓ mudam o tier, `T` troca o alvo, `X` troca o lançador, `F` liga a finalização).

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 3.1 | Repulsão nos quatro tiers, lançando dos dois lados | palma recolhe junto ao peito, depois estende com recuo do ombro; um grande arco de ar nasce na palma, cresce em altura, tem borda fina clara, corpo translúcido e ecos fracos; termina no mesmo alcance em todos os tiers | `PoseSolver._repulse`; grupo Repulse and fracture de `PowerVfxConfig` (`repulse_*`) |
| 3.1b | Ligue a Finalização (`F`) e passe por Raio, Repulsão, Repulsão Suprema, Puxão, Corte de Fluxo, Estrangular e pelas técnicas Avanço com corte, Investida descendente, Corte ascendente e Arremesso da lâmina | a linha de detalhes mostra "Finalização · ligada" só nessas entradas; o alvo fica parado e morre na cinemática de cada uma; o round recomeça sozinho e a demonstração repete; nos outros poderes nada muda | `TrainingConfig.gallery_finisher_health`; cinemáticas: grupo Finishers do `EffectsConfig` |
| 3.2 | Puxão | mão estende aberta e puxa em garra; uma bola grande na mão de quem lança encolhe muito rápido; nada atrás do alvo e sem fio | `PowerVfxConfig.pull_orb_radius`, `pull_orb_time`, `pull_orb_core`, `pull_orb_tier_growth` |
| 3.3 | Raio nos tiers 3 e 4 (lançador Sombra) | 2 e 3 feixes abertos em leque, saindo dos dedos, separados no meio do caminho e chegando em alturas diferentes do corpo | grupo Lightning do `PowerVfxConfig` |
| 3.4 | Corte de Fluxo nos tiers 2 e 4 | preparação com a lâmina atrás da cabeça, arco inteiro até a lâmina bater no chão, onde nasce a onda; no tier 4 o segundo corte vem 0,35 s depois, também com o arco completo | `data/powers/flow_cleave.tres` (`apex_repeat_delay`) |
| 3.5 | Telecinese em Massa (Predestinado Aurora, `U`+`I` no Duelar, ou na Galeria no tier 3 ou 4) | câmera sobe (~0,45 s), meteoro é puxado e racha (~0,6 s), câmera desce acompanhando os pedaços (~0,45 s); o duelo fica congelado durante a subida e o meteoro (F3: `cinematic`); nada parece acelerado | congelamento: `data/powers/mass_telekinesis.tres` (`cinematic_freeze`); câmera e meteoro: `PowerVfxConfig.mass_rise`, `mass_hold`, `mass_descend`, `meteor_crack` |
| 3.6 | Repulsão Suprema e depois as duas Repulsões com **efeitos reduzidos** | Suprema solta os arcos `(` e `)` a partir do corpo; com redução, a onda principal continua legível, sem ecos, riscos extras ou flashes e com menos poeira; o alcance e o resultado do golpe não mudam | `repulse_reduced_alpha`, `repulse_reduced_dust`, `repulse_echo_*` em `PowerVfxConfig` |

## 4. Regras novas

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 4.1 | **Esquiva com giro**: colado no boneco, segure para a frente e toque `Shift` | rotação baixa atravessando o boneco, pouso do outro lado já virado; gasta 28 de Vigor; longe do boneco vira o dash comum; contra a parede atrás do boneco vira esquiva comum para a frente | grupo Dodge do `CombatConfig` (`spin_dodge_*`) |
| 4.2 | Faça a esquiva com giro com o boneco atacando (`F5`): no começo e no fim do giro você ainda leva golpes; no meio, não | invulnerável só de 0,04 a 0,14 s; o fim (0,16 s) é punível | idem |
| 4.3 | Aprender › Treinos guiados › **Esquiva em sequência**: o último passo pede duas esquivas com giro | o passo termina depois de duas | `data/lessons/guided_evade.tres` |
| 4.4 | **Pressão de lâminas**: Treinos guiados › **Disputa de lâminas**, 2º passo (boneco que repete o tipo de ataque). Troque rápidos colados; vale também aparar um rápido (toque `L`) | no 3º contato seguido (choque de rápidos ou parry de rápido) em até 0,6 s entre eles abre a pressão: lâminas em X mais baixas, inclinação mudando a cada aperto, corpos andando meio passo; vence quem abrir 3 de vantagem (dura até 1,5 s); quem aparou o 3º entra com 1 de vantagem | grupo Blade press do `BladeLockConfig` |
| 4.5 | Com o F3 ligado, observe `contacts N (ticks)` durante as trocas | o contador sobe a cada choque ou parry de rápido e zera com acerto, forte, técnica, esquiva, empurrão, poder ou 0,6 s sem contato | idem |
| 4.6 | Julgue a frequência: a pressão aparece "de vez em quando" e nunca por sorte? | — | `press_contacts`, `press_contact_window`, `press_entry_gap` |
| 4.7 | **Desengajamento**: provoque uma disputa (forte contra forte do boneco) ou uma pressão e, depois de meio segundo (F3: `disengage ready`), aperte `K` | sem vencedor: a lâmina escapa por baixo e corta por outro ângulo; custa 20 de Vigor; os corpos se afastam pouco; o rival fica preso 0,08 s e pode bloquear, aparar (tocar `L` na hora) ou esquivar | grupo Disengage do `BladeLockConfig`; o golpe: `data/characters/common/disengage.tres` |
| 4.8 | Treinos guiados › Disputa de lâminas, 3º passo | termina com um desengajamento | `data/lessons/guided_lock.tres` |
| 4.9 | **Reserva de Defesa**: Treino com o **Bastião** (Defesa 7), boneco atacando, segure `L` até o Vigor quase acabar | o último bloqueio que faltaria por pouco ainda segura (Vigor vai a zero); o seguinte quebra a guarda. Com a Sombra (Defesa 3) a guarda quebra assim que falta Vigor. F3 mostra `reserve` | `CombatConfig.defense_reserve_per_point` |

## 4b. Finalizações cinematográficas e próteses

Para ver cada uma, jogue Duelar com 1 round (ou o último round) e deixe o adversário quase sem vida. A opção Finalizações precisa estar ligada.

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 4b.1 | Avanço com corte (frente + `I`) que mata | rastro reto, você para atrás do adversário com a lâmina na horizontal; ele fica de pé um instante e a metade de cima desliza pelo corte em brasa e cai | grupo Finishers do `EffectsConfig` |
| 4b.2 | Investida descendente ou Corte ascendente que mata | corte vertical; as metades caem para os lados | idem |
| 4b.3 | Arremesso da lâmina que mata | corte diagonal na parte de cima | idem |
| 4b.4 | Corte de Fluxo que mata | corte na cintura | idem |
| 4b.5 | Raio segurado até matar | esqueleto piscando ~0,6 s, depois corpo carbonizado com fumaça | `xray_time`, `xray_flicker`, `char_time`; cores `xray_*` e `charred_body` do `UiPalette` |
| 4b.6 | Repulsão ou Repulsão Suprema que mata | estouro de brasa, corpo arremessado longe, cai deitado (sem sangue) | `blast_*`, `ember_*` |
| 4b.7 | Puxão com o adversário com 12 de vida ou menos | ele é puxado e cortado ao meio; as metades voam para trás de você | `PowerData.execute_below` (`pull.tres`), `finisher_fling_*` |
| 4b.8 | Estrangular até matar | brasa no pescoço e queda | `neck_embers` |
| 4b.9 | Partida de 2 rounds: vença o 1º com um forte | o adversário volta no 2º round com o braço (ou a perna) metálico | `UiPalette.prosthetic_metal` |
| 4b.10 | Opções › Finalizações desligada | nenhuma cinemática; queda comum | — |
| 4b.11 | Depois do K.O. decisivo, assista ao replay | a cinemática se repete igual | — |
| 4b.12 | **Forte parado** que mata, com Guardião (ou Sombra, Espelho, Brasa, Eco, Garça, Ancião, Predestinado, Soberano, Haste) contra quem usa lâmina simples | **duas lâminas**, etapas bem separadas: dois cortes rápidos (um antebraço cada); o cabo dele cai e quica; você estende a mão aberta, a bola aparece na palma, o cabo treme em anéis claros, sobe e voa girando até a mão, que acende na cor dele; as lâminas se abrem alta e baixa, pausam e fecham em X com dois rastros; a cabeça sai, o corpo fica de pé um instante, cai de joelhos e tomba; no fim a lâmina emprestada apaga e o cabo cai | `data/finishers/twin_blades.tres` (poses e instantes); `ConsequenceConfig.long_cinematic_ko_time`, `long_replay_tail` |
| 4b.12b | O mesmo forte parado contra **Vespa, Ceifador ou Haste** | desarme e execução (não há lâmina simples para pegar) | — |
| 4b.12c | **Forte de avanço** que mata (todos, salvo Vespa e Esgrimista) | **desarme e execução**: os dois antebraços saem, ele cai de joelhos; corte horizontal com rastro no pescoço; a cabeça rola e o corpo tomba para a frente. Ninguém escorrega pelo corpo | `data/finishers/execution.tres`; `ConsequenceConfig.execution_clearance` |
| 4b.13 | Forte da **Vespa** que mata | o mesmo desarme; as duas lâminas abrem para trás e se fecham em X no pescoço, com dois rastros | `data/finishers/scissors.tres` |
| 4b.12d | Forte de avanço da **Garça** que mata | **giro**: corte baixo girando, ela passa por trás dele em piruetas, corta na horizontal de costas, a lâmina sobe, ela fica composta enquanto o corpo cai; nunca parece parar | `data/finishers/whirl.tres` |
| 4b.12e | Duas lâminas com **Soberano, Sombra Desperta, Predestinado, Ancião e Garça** | a mesma coreografia com jeitos diferentes: Soberano lento e ereto; Sombra Desperta rápida e inclinada; Predestinado gira a lâmina pega; Ancião lento e econômico; Garça faz pirueta antes do X | `data/finisher_styles/<personagem>.tres` |
| 4b.12f | Ouça qualquer finalização em etapas | golpes, acertos, puxão, ignição e apagar da lâmina emprestada batem com a animação | deixas `cues` em `data/finishers/<kind>.tres` |
| 4b.13b | Forte parado de **Bastião ou Forja** que mata | **execução por cima**: ele é empurrado e cai de joelhos; você ergue a lâmina acima da cabeça, pausa e desce; o corte vertical abre as metades para os lados | `data/finishers/overhead.tres` |
| 4b.13c | Forte parado do **Ceifador** que mata | **giro duplo**: o primeiro giro do bastão leva os antebraços, o segundo passa pelo pescoço; ele cai de joelhos e tomba | `data/finishers/double_rotation.tres` |
| 4b.14 | Forte de avanço de **Espelho, Haste ou Soberano** que mata | **estocada**: a lâmina atravessa o peito, a ponta sai pelas costas, anel em brasa no peito; você segura, recolhe, e ele cai de joelhos e tomba para a frente | `data/finishers/stab.tres`; `stab_hole_radius` |
| 4b.15 | Último round: mate com o **rápido descendente** (1º da sequência na maioria) no chão | a cabeça sai | `ConsequenceConfig.cut_heights`, `head_line`, `leg_line` |
| 4b.16 | Partida de 2 rounds: vença o 1º com o mesmo rápido descendente | sai o braço, **nunca a cabeça** (ele volta no 2º com a prótese) | idem |
| 4b.17 | Último round: mate com um rápido ascendente o adversário **no ar** | sai a perna (o corte passa baixo nele) | idem |

## 4c. Exibição

Extras › Sequência de exibição (4c.1–4c.5) e Extras › Duelo de exibição (4c.6). Assista sem tocar em nada e depois repita pulando com Confirmar.

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 4c.1 | Duelo **Lâminas** (Guardião × Sombra) | cartão de título durante as entradas; guardas, choque de rápidos, disputa vencida pelo Guardião, esquiva precisa da Sombra com punição, esquiva com giro, parry perfeito com contra-ataque e as duas lâminas no fim | `data/exhibition/exhibition.tres` (ticks dos `cues`) |
| 4c.2 | Duelo **Fluxo** (Ancião × Sombra Desperta) | Raio segurado contra a Barreira, Avanço com corte bloqueado, choque de fortes, Ira, Telecinese em Massa com a câmera no céu e o Puxão que corta ao meio; nenhuma aura fica sobre o corpo depois da morte | idem |
| 4c.3 | Duelo **Dança** (Garça × Vespa) | pulo duplo por cima da Vespa, sequência de cinco da Vespa bloqueada, choque de fortes, esquiva com giro através da Rajada, punição e o giro da Garça no fim | idem |
| 4c.4 | Entre os duelos e no fim | fade do roteador e o próximo cartão; depois do terceiro, volta ao menu | — |
| 4c.5 | Confirmar durante um duelo; Pausa | Confirmar pula para o próximo; Pausa abre o menu de pausa e permite sair | — |
| 4c.7 | Corsária: sequência de três rápidos, forte e forte de avanço (Treino ou Duelo de exibição) | 1º rápido passa a lâmina por cima e para trás e sobe em concha; 2º arma sobre o ombro e corta à frente; 3º estoca; sem vaivém nem giro de 160° num quadro; follow-through visível | `blade_angle_*` em `corsair.tres`; `wrist_lag`, `follow_through` em `data/families/versatile.tres` |
| 4c.8 | Esquiva de precisão bem-sucedida e esquiva automática do Instinto Superior | brilho curto no peito na cor da lâmina, imagens residuais; a pose do Instinto entra rápido, segura e volta suave (~0,4 s); a de precisão segura e volta à guarda sem salto | `EffectsConfig.evade_glow_*`, `PowerVfxConfig.instinct_hold_*`, `PoseSolver.EVADE_*` |
| 4c.6 | Extras › Duelo de exibição: **Reflexo** (Corsária × Espelho) | cartão REFLEXO com rodapé "pular"; pingue-pongue de disparos, Espelho esquivando dos cinco disparos da Rajada com a esquiva de precisão, parries e choques, disputa encerrada pelo desvencilhar, Instinto Superior com três esquivas e contra-ataques, Repulsão, pulo duplo sobre as pedras, giro por trás, esquiva de precisão, Postura de Espera e a execução cruzada; volta aos Extras | `data/exhibition/showcase.tres` (ticks dos `cues`) |

## 5. IA

Duelar contra a IA no **Difícil** (Opções › Dificuldade).

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 5.1 | Encurrale a IA na parede e solte fortes colado | às vezes ela gira para o outro lado (esquiva com giro); no Fácil quase nunca | `AiDifficultyData.spin_dodge_chance`, `spin_dodge_corner`, `spin_dodge_open_ratio` (`data/balance/ai/difficulty_*.tres`) |
| 5.2 | Ganhe a contagem numa disputa contra a IA | no Difícil ela costuma desengajar quando está perdendo; no Fácil quase nunca | `disengage_chance` |
| 5.3 | Contra o Predestinado (Aurora ou Eclipse) no Difícil | ele segura o medidor e usa o quarto poder em vez de gastar em poderes menores | `save_for_fourth` |
| 5.4 | Monte um conjunto Personalizado com o Truque Mental para a IA (seleção, `P`) e jogue andando muito | ela lança o Truque Mental quando você está andando ou recuando com pouco Vigor, não quando você está parado | `controllers/ai/ai_powers.gd` (`_commits_to_a_direction`) |
| 5.5 | Sensação geral: a IA do Difícil está justa? Ela apara rápidos por reação (não deveria)? | — | `data/balance/ai/difficulty_*.tres` |

## 6. Áudio

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 6.1 | Duelar em cada uma das dez arenas | ambiência própria: vapor e ecos (Refino), água e gotas (Santuário), gotejar e cristal (Mina), chuva e cidade (Telhado), quase silêncio e zumbido (Anel), insetos e folhas (Floresta), vento quente e areia (Salinas), vento forte e motores (Convés), nevasca e sinos (Cume), salão vazio com eco (Cidadela). Volume no nível da antiga ambiência, sem estalo no laço | `tools/audio/synth_audio.py` (`arena_ambiences`) e regenerar; volume no barramento Ambience |
| 6.2 | Música em cada arena | três temas: duelo (Refino, Mina, Telhado, Anel, Salinas, Convés), sagrado (Santuário, Floresta, Cume) e chefe (Cidadela), cada arena com um tom diferente | tom: `pitch` em `data/audio/arena_music/*.tres`; temas: `themes()` no sintetizador |
| 6.3 | Duelar contra Soberano, Ancião ou Predestinado; Arcade até a Sombra Desperta | toca o tema de chefe; no despertar da Sombra (abaixo de metade da vida) a percussão e a tensão abrem | `CharacterData.theme`; `ModesConfig.boss_music_floor` |
| 6.4 | Disputa, pressão e desengajamento | o atrito da disputa começa na pressão e para no desengajamento | `presentation/audio/duel_audio.gd` |

## 6b. História: aparência e trajes

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 6b.1 | História › Nova campanha, no passo do caminho | Aurora em azul, Eclipse em vermelho | `UiPalette.aurora`, `eclipse` |
| 6b.2 | Passos traje, cabelo, barba, cor do cabelo e tom de pele com cada estilo (Técnica, Fúria, Voo) | a prévia muda a cada item; as combinações leem bem na grade (ex.: médio ondulado + barba cheia + armadura de placas clara) | arte: `tools/art/fighter_parts.py` (`hair_part`, `beard_part`, `plate`) e `python tools/art/paint_fighters.py guardian shadow heron`; cores: `data/story/campaign_data.gd`; trajes: `data/story/outfits/` |
| 6b.3 | Hub › Aparência | reabre só os passos de aparência e salva ao confirmar o tom de pele | `screens/story/story_new.gd` |
| 6b.4 | Campanha antiga (criada antes desta versão) | carrega com cabelo curto e sem barba | `CampaignData.default_hair` |
| 6b.5 | Predestinado, trajes Caído e Duelo (seleção, `C`) | antebraço da lâmina metálico; Duelo com túnica escura de gola alta | `data/characters/foretold/foretold.tres` (`prosthetic_arm`) |

## 7. Controles e textos

| # | Como testar | Esperado | Onde ajustar |
| --- | --- | --- | --- |
| 7.1 | Opções › **Teclas e botões** com um gamepad conectado: escolha uma ação e aperte um botão | o botão passa para a ação (o que estava nele troca de lugar); Start, Select e Guia são recusados; Restaurar padrão volta teclas e botões; vale para os dois gamepads | `core/input_bindings.gd` |
| 7.2 | Troque o idioma para English e passe pela História (diálogos) | inglês natural, sem trechos em português | falas: `content/STORY.md` e `python tools/story/make_story.py` |

## 8. Build Web

```
godot --headless --path . --export-release "Web" build/web/index.html
python -m http.server 8000 --directory build/web
```

Abra `http://localhost:8000` (Chrome e Firefox). **Esperado**: carrega, áudio sem chiado forte, gamepad funciona, a opção Sair não aparece, progresso fica salvo depois de recarregar a página. O pacote cresceu para ~4,7 MB por causa do áudio novo.

## 9. Pontos conhecidos para julgar

- **Equilíbrio**: na matriz IA × IA do Difícil, Ceifador (77%) e Garça (76%) dominam e Forja (21%) e Haste (27%) sofrem; o Guardião vence a Sombra quase sempre. Isso vem da IA contra IA. Vale jogar com Forja e Haste contra a IA e dizer se o problema aparece para um humano. Detalhes no ROADMAP (Pendências).
- **Pressão de lâminas** quase não acontece entre duas IAs; o que importa é se aparece para quem joga.
- A **Varredura** foi removida; se algum save, desafio ou texto ainda a citar, é bug.

## Como devolver

Para cada item ⚠️ ou ❌, escreva: número, personagem, arena, o que fez, o que esperava e o que aconteceu. Um vídeo curto ou print ajuda muito nos itens de animação.

## Tasks 01–03 — Progressão e Corte Projetado

| Caso | Ação | Resultado esperado | Validação automatizada/local |
| --- | --- | --- | --- |
| 01.1 | Seleção: editar Frente, Trás ou Ar até Corte Projetado, nos dois caminhos | Uma onda, 24 de Vigor, sem custo de Fluxo; lâmina permanece na mão | Testes de simulação e catálogo; 32 capturas em `build/task01_renders/` |
| 01.2 | Bloquear, devolver com parry perfeito e matar no K.O. decisivo | Guarda gasta Vigor; onda troca dono/cor; corte na cintura; Arsenal intercepta | Testes e contact sheet inspecionada |
| 01.3 | Carregar campanha antiga com `flow_cleave` | Id removido é descartado sem erro; espaço preenchido com poder conhecido | Teste de migração |
| 02.1 | Vencer, perder e repetir um duelo da História | +3 na vitória, +1 na derrota, +1 adicional no marco vencido; atributos separados | Testes de campanha e de StoryMode; captura `loss_1280.png` |
| 02.2 | Comprar nós dos dois ramos e tentar equipar suprema abaixo do tier | Compra cobra o saldo e exige o pai; equipamento exige Fluxo 4/7, conforme o recurso | Testes do modelo; três campanhas renderizadas em 720p e 1080p |
| 02.3 | Carregar save com poderes antigos | Poderes conhecidos permanecem comprados, saldo inicial zero, sem reembolso | Teste de migração |
| 02.4 | Jogar encontros 6–8 nos dois caminhos com supremas | Poderes equipados obedecem ao tier; conferir desafio do 7E | Sonda IA × IA, 36 duelos; campanha humana ainda pendente |
| 03.1 | Criar os três estilos e usar Frente, Trás, Ar e Habilidade antes/depois de comprar | Só Frente começa disponível; cada compra libera o próprio comando; espaço vazio não usa a habilidade | 7 testes da árvore de Lâmina; 72 duelos iniciais, 65 vitórias, zero inconclusos |
| 03.2 | Comprar Corte Projetado e escolher cada espaço; restaurar a técnica do estilo | A onda substitui um único espaço, respeita o limite de ataque no ar e salva a escolha | Testes nos dois caminhos e três espaços; capturas do seletor e duelo real em `build/task03_renders/` |
| 03.3 | Carregar save anterior às árvores | Quatro nós do kit continuam disponíveis sem custo; Corte Projetado segue por comprar | Teste de migração nos três estilos |
| 03.4 | Trocar abas, navegar e comprar por teclado, mouse e gamepad | Foco, legendas, saldo e kit corretos nas duas abas; botões de menu preservam teclas | Cena gráfica com eventos sintéticos; teste de bindings idempotentes; dispositivo físico ainda pendente |
| 03.5 | Conferir ícones e estados em 720p/1080p e em cinza | Sem corte de legenda, seleção/equipamento/tier distinguíveis sem cor; onda na cor da lâmina | 22 PNGs e overview/contact sheet inspecionados; glifos em `icons.png` |

## Task 04 — Instinto Superior

| Caso | Ação | Resultado esperado | Validação local |
| --- | --- | --- | --- |
| 04.1 | Ancião ativa contra rápidos, forte, estocada e ascendente da Sombra | Quatro movimentos distintos, sem teleporte; rápido abre contra-ataque por 0,35 s | 9 testes novos; duelo real, 40 PNGs e `build/task04_renders/contact_sheet.png` inspecionados |
| 04.2 | Usar área, empurrão, pedras, agarrão ou poder contra o status | Exceções passam; dano efetivo de poder apaga aura e janela; Santuário que absorve tudo preserva | Testes e Repulsão de Fluxo equivalente na captura |
| 04.3 | Atacar com as duas lâminas, salvar/restaurar e deixar expirar | Choques/disputas preservados, replay idêntico, timers zeram | Suíte completa: 339 passando, zero falhas |
| 04.4 | Equipar na História/Galeria abaixo e acima do Fluxo 7 | Aurora nó 12 custa 4, exige o nó 11; compra possível antes do tier, equipamento só em Fluxo 7+ | Testes de catálogo e árvore; gerador atualizado |
| 04.5 | Jogar com efeitos reduzidos e enfrentar IA | Aura discreta permanece; IA usa poderes ou espera e não insiste em lâminas | Capturas reduzidas e teste de 180 ticks; avaliação humana da sensação pendente |

## Task 05 — Singularidade Devastadora

| Caso | Ação | Resultado esperado | Validação local |
| --- | --- | --- | --- |
| 05.1 | Soberano invoca contra Guardião parado | Criação, subida, aviso de 0,65 s, placas, atração aérea, formação e arremesso; piso visível | 100 PNGs em `build/task05_renders/`, a cada 0,25 s; quatro contact sheets inspecionadas |
| 05.2 | Correr entre avisos e esquivar cruzando a trajetória final | Marca fixa fica para trás; esquiva invulnerável e sair da trajetória evitam; não pular | Capturas 1_* e 3_*: Guardião termina com 108/108 de vida, efeitos completos/reduzidos; teste de simulação de corrida, trajetória e esquiva |
| 05.3 | Defender com guarda, Barreira, Absorção, Arsenal, Santuário ou Instinto | Massa atravessa as primeiras quatro; Santuário absorve vida; Instinto não evita | Testes específicos das seis interações |
| 05.4 | Acertar durante criação, matar o lançador, salvar/restaurar durante marcas | Criação interrompida; morte cancela campo/marcas; replay idêntico | Testes, incluindo cópia independente das recargas no snapshot |
| 05.5 | Pedir ataque e outro poder durante campo; mover e defender | Ataques recusados; deslocamento/defesa/esquiva possíveis; lançador vulnerável | Teste do bloqueio de ações e interrupção |
| 05.6 | Galeria: tier abaixo de III, status, Singularidade com Finalização ligada | Gate Fluxo 7, espera pelas fases; alvo sobrevive às extrações e morre em BLAST na massa final | Oito capturas em `build/task05_gallery/`, testes dinâmicos de todas as finalizações; nó 12 Eclipse custa 4 e depende do 11 |
| 05.7 | IA no Difícil com as duas supremas equipadas | Reserva medidor, lança a média distância, sai das marcas, esquiva da massa sem salto/guarda | 14 testes novos; 72 duelos adicionais, 36 lançamentos, nenhum inconcluso |
| 05.8 | Experimentar saídas perto das bordas, evitando correr junto da massa | Sempre escolher passagem antes de a placa subir; invulnerabilidade exige momento correto | Sonda de 32 sementes/distâncias: parado atingido em 32/32; controlador heurístico de corrida/esquiva sem dano em 19/32. As 13 falhas reforçam a necessidade de validar legibilidade e tolerância com jogador humano; não é garantia de fuga automática |

Suíte final das tasks 04–05: **353 testes passando, zero falhas** (`build/task05_tests_final.log`). Matriz padrão de 660 duelos mantém exatamente vitórias e contatos anteriores. Renderização executada na Godot 4.7.2; continuam pendentes avaliação humana de sensação, áudio e controle físico.

## Task 06 — Disparos e desvio

| Caso | Ação | Resultado esperado | Validação local |
| --- | --- | --- | --- |
| 06.1 | Treino com Poderes, F5 até "atirando"; fique parado | Disparo curto e claro sai da mão do boneco a cada 1,2 s; acerta com 4 de dano e um tranco curto, sem empurrão | `build/batch10/renders/bolts/hit_*` |
| 06.2 | Segure a guarda de frente | O disparo se desfaz na lâmina com faíscas claras; 4 de Vigor; a lâmina vai na linha do disparo | `guard_*` |
| 06.3 | Toque a guarda um pouco antes (parry) | Volta pela mesma linha, na cor da sua lâmina, e acerta o boneco | `parry_*`; teste `test_parry_sends_the_bolt_back_along_its_line` |
| 06.4 | Toque no último instante (parry perfeito) | Anel pequeno; o disparo volta mais rápido, mirado no peito do boneco | `perfect_*`; teste do parry perfeito |
| 06.5 | Comece um forte quando o disparo estiver chegando | Leva o dano e o forte continua | teste `test_bolt_never_interrupts_an_attack` |
| 06.6 | Com uma gravação feita (F6), passe por todos os comportamentos com F5 | Ciclo parado → em guarda → atacando → atirando → reproduzindo, sem erro | correção do ciclo |
| 06.7 | Julgar velocidade (900 u/s) e dano (4) | Dá para reagir de meia distância; disparo incomoda sem decidir a luta | ajuste em `data/bolts/standard_bolt.tres` |

## Tasks 07 e 08 — Família Versáteis (Corsária e Lince)

| Caso | Ação | Resultado esperado | Validação local |
| --- | --- | --- | --- |
| 07.1 | Duelar com a Corsária: três rápidos de perto | O segundo corte também dispara; o blaster sobe e volta ao quadril | `build/batch10/renders/versatile/corsair_kit_*`; teste do passo 2 |
| 07.2 | Frente + Habilidade de longe; Trás + Habilidade com o rival encostado | Dois disparos seguidos; recuo de ~110 u atirando para a frente | testes de Disparo duplo e Recuo com disparo |
| 07.3 | Corsária: Frente + Habilidade | Cinco disparos (gastam Vigor, não Fluxo) e um avanço com corte que sai sozinho; finalização atravessando no K.O. decisivo | teste da Rajada |
| 08.1 | Lince: segurar a guarda e apertar Frente + Habilidade | O tiro sai da guarda, o emissor do cabo brilha | `lynx_kit_*`; teste do tiro de guarda |
| 08.2 | Seleção: editor de técnicas com o Guardião e com a Corsária | Técnicas de disparo só aparecem para a Corsária | teste do editor |
| 08.3 | Comparar os dois em duelos | A Corsária atira muito; o Lince quase só de perto | teste de disparos por duelo; matriz 55,6% / 54,2% |
| 08.4 | Julgar silhuetas, introduções e o blaster pequeno | Silhuetas distintas (casaco curto e rabo de cavalo × sobretudo longo); blaster legível no tiro | `corsair_intro_*`, `lynx_intro_*` |

## Ajustes depois das tasks 07/08

| Caso | Ação | Resultado esperado |
| --- | --- | --- |
| A.1 | Forte da Corsária no K.O. decisivo | Execução Cruzada: antebraços, joelhos, disparo no peito, queda para trás, giro e lâmina apagada |
| A.2 | Forte do Lince no K.O. decisivo | Sentença Precisa: corte diagonal, passa para trás, vítima se vira, disparo do cabo, queda para a frente, lâmina apagada |
| A.3 | Disputa contra (ou com) o Soberano | Ele segura a lâmina do rival com a palma e anéis de Fluxo; vencendo, empurra com uma onda |
| A.4 | Galeria: ir até a Rajada Desestabilizadora | "Carregando" no fade; a Corsária assume e lança |
| A.5 | Seleção: editor de técnicas do Guardião | Técnicas de disparo não aparecem |

## Ajuste — Esquiva de precisão contra disparos e novo Congelar

| Caso | Ação | Resultado esperado | Validação local |
| --- | --- | --- | --- |
| E.1 | Treino contra o boneco atirador (ou Corsária/Lince): baixo no instante em que o disparo chega | Esquiva bem-sucedida, livre na hora, disparo segue reto sem acertar | `test_precision_evade_slips_a_bolt_and_frees_the_defender` |
| E.2 | Contra uma rajada, esquivar cada disparo | Sequência sobe a cada sucesso; cada esquiva seguinte inclina diferente da primeira; errar o tempo leva o disparo | testes de rajada e de esquiva atrasada; capturas `build/freeze_evade/evade_*.png` |
| E.3 | Lançar Congelar (Galeria ou Ancião) e quebrar com um golpe | Sem casca ou círculo em volta do alvo; ondulação da palma ao alvo, corpo travado tremendo, fios de ar, partículas paradas, faíscas nas mãos/cabeça; partículas se espalham na quebra | capturas `build/freeze_evade/freeze_*.png` |
| E.4 | Repetir E.3 com efeitos reduzidos | Só tremor e fios | — |
| E.5 | Esquivar um disparo no último instante, colado no contato | Dano anulado **e** inclinação + imagens residuais visíveis | `test_evade_on_the_contact_tick_*`, `test_evade_success_holds_*`; capturas `build/freeze_evade/late_evade_*.png` |

## Ajuste — Tempestade Tier III e menu Duelar

Validado pelo autor em 2026-11-01: D.1–D.4 ✅.

| Caso | Ação | Resultado esperado | Validação local |
| --- | --- | --- | --- |
| D.1 | Galeria ou História com Fluxo 7–9: lançar a Tempestade | Cada raio abre fissuras para os dois lados; pular evita; força parece justa para o Tier III | teste `test_storm_bolts_open_fissures_from_tier_three` |
| D.2 | Jogar › Duelar; percorrer 1 Jogador, 2 Jogadores, CPU vs CPU e Voltar | Submenu com nome DUELAR; Voltar retorna a Jogar com Duelar em foco; seleção volta ao submenu | smoke gráfico 720p |
| D.4 | Jogar › Batalhas e Jogar › Modos especiais; entrar e sair da Caçada e da Infiltração | Jogar só com quatro entradas e espaçamento padrão; voltar das telas próprias cai no submenu certo com o modo em foco | smoke gráfico 720p |
| D.3 | CPU vs CPU: escolher dois lutadores e arena, assistir, pausar, Revanche | IA luta dos dois lados; pausa sem lista de golpes; FIM DO DUELO com vencedor; nada desbloqueia | smoke até o resultado; avaliar ritmo assistindo |

## Task 12 — Missões de Infiltração

| Caso | Ação | Resultado esperado | Validação local |
| --- | --- | --- | --- |
| 12.1 | Jogar › Infiltração; percorrer quatro briefings com teclado/gamepad/mouse | Tutorial, sabotagem, arquivo e resgate; objetivos, controles atuais, recordes e bônus legíveis em PT/EN; não há entrada temporária em Aprender | rotas pelo MCP e capturas 720p/1080p; avaliar controle físico |
| 12.2 | Primeiro acesso: interagir com painel e voltar à saída | Objetivo marca 1/1; saída só conclui depois da interação | duas rotas automatizadas; resultado Furtivo mesmo após combate sem alarme |
| 12.3 | Rede silenciosa: desligar os dois painéis, evitando ou enfrentando guardas | Ambos são obrigatórios; alarme chama reforços e não derrota sozinho | rotas furtiva/agressiva; abordagem Direto conserva histórico após sirene parar |
| 12.4 | Arquivo frio: tentar sair antes de copiar; copiar e extrair | Sair cedo não encerra; terminal exige alcance e linha livre; painel opcional | testes de objetivo e parede; duas rotas completas |
| 12.5 | Caminho de volta: recrutar, correr, voltar e aguardar escolta | Prisioneiro navega sem teleporte, para perto do jogador e precisa chegar vivo à saída; HUD mostra estado e vida | duas rotas; limites de deslocamento, paredes e snapshot; avaliar sensação humana |
| 12.6 | Receber disparo letal ou deixar prisioneiro ser atingido; tentar de novo | Motivo correto de derrota; nenhuma gravação; retry restaura toda a tentativa | testes de dano, derrota simultânea à extração e capturas dos dois resultados |
| 12.7 | Vencer sem alarme/abates/no tempo, repetir mais devagar com outro bônus e reabrir | Menor tempo preservado; bônus acumulados; sem moeda, grind ou atributos | testes de save novo/antigo, resultado selado e recarga gráfica |
| 12.8 | Pausar, voltar, reiniciar, usar Próxima e sair da última missão | Relógio e mundo congelam na pausa; controle pendente é descartado; retorno conserva seleção; última volta à lista | 47 verificações por resolução, InputMap pelo MCP; julgar áudio ouvido |

Evidências em `build/task12_renders/` (82 capturas e dez folhas), `build/task12_mcp_renders/`, `task12_tests_final.log`, `task12_mcp_compile_checks.json` e `task12_assets_check.log`. Capturas usam `capture_progress.cfg`; os testes diretos isolam APPDATA em `build/task12_userdata`. A aprovação humana de controle/áudio e a meta de 60 FPS estáveis permanecem pendentes.

## Task 13 — Treino de voo

| Caso | Ação | Resultado esperado | Validação local |
| --- | --- | --- | --- |
| 13.1 | Abrir `screens/space/space_training.tscn` e F6; testar teclado e gamepad | Nave em vista superior, controles remapeados do J1, sem nova entrada de menu | 28 verificações gráficas de fluxo e InputMap pelo MCP; controle físico pendente |
| 13.2 | Propulsionar, soltar, girar e dar ré | Inércia decresce, giro muda a direção de empuxo, ré mais fraca; sem atravessar corpos/bordas e sem dano de contato | testes de matemática, limites e colisões; capturas em duas resoluções |
| 13.3 | Segurar primária e destruir um drone | Três acertos, uma explosão curta e reaparecimento após 3 s, adiado com ponto ocupado | testes de dano, cadência, pool, alcance e percurso relativo; capturas/MCP |
| 13.4 | Cruzar tiros com impulso, observar início e fim | Janela de 0,05 a 0,20 s invulnerável; preparação/cauda vulneráveis, sem atirar/girar e com recarga | testes dos limites inclusivos, dano e bloqueio de ações; imagens completas/reduzidas |
| 13.5 | Esperar um disparo e o escudo recuperar | Drone avisa; escudo absorve antes do casco, excedente atravessa; regeneração após 2 s sem acerto | testes e capturas de aviso, escudo e casco; julgar áudio ouvido |
| 13.6 | Tocar secundária, pausar com arma segurada, reiniciar e sair | Aviso de indisponível; pausa congela tudo e exige soltar; retry limpa estado; volta a Modos especiais sem alterar outros bindings | três reaberturas com câmera ativa; saves preservados |
| 13.7 | F3 e efeitos reduzidos; conferir PT/EN a 720p/1080p | Velocidade e círculos físicos visíveis; janela/aviso permanecem claros sem ecos; HUD e pausa sem corte | 38 capturas e duas folhas em `build/task13_renders/`, cinco capturas nativas MCP |
| 13.8 | Pilotar continuamente na máquina de referência | Voo e áudio confortáveis, nave, tiros e aviso legíveis; sem travamento | amostra GT 730 com editor aberto: 59,9 FPS, pior quadro 18,1 ms, 19 draw calls; validação humana e 60 FPS sustentados pendentes |

### Task 14 — missões de naves, capitais, chefe e oficina

Automação concluída; avaliação humana de controle, dificuldade e áudio pendente. Entrar por Jogar › Modos especiais › Combate de naves. Os controles são os bindings atuais do J1; K é a secundária no padrão.

| ID | Ação | Resultado esperado | Evidência automática |
| --- | --- | --- | --- |
| 14.1 | Abrir seleção, ler os cinco briefings e voltar | Cinco missões disponíveis, retorno a Modos especiais com Combate de naves em foco | fluxo roteado 720p, capturas nas duas resoluções |
| 14.2 | Jogar Corredor aberto | Cunha de três caças, depois dois interceptadores; intenção e entrada determinísticas | piloto base vence, formação ocupada adia slot, captura do esquadrão |
| 14.3 | Jogar Rastro de cinza e cruzar destroços | Leque legível, míssil sólido guiado, primária pode interceptar; impulso evita dano só na janela interna; detrito bloqueia corpo e tiro | colisões varridas, guia limitada, alvo fixo e esquiva testados; capturas de míssil inimigo/detrito |
| 14.4 | Defender a capital em Última escolta | Casco aliado pode receber tiros; chegar a zero encerra a tentativa | vitória normal e derrota por aliado, prioridades e congelamento testados |
| 14.5 | Atacar Cortar a rede | Gerador retira escudo/recarga; motor reduz giro; torres independentes continuam até serem destruídas | seções independentes e vitória por comandos; captura após gerador |
| 14.6 | Jogar Ferro de maré inteiro | Superior → inferior → centro; proteção cruzada e abertura segmentada; três padrões com preparação | três fases uma vez, limites inclusivos/exclusivos e tiros antigos preservados; vitória também no MCP |
| 14.7 | Comprar Arma, Escudo e Propulsão, repetir vitória e redistribuir | Um ponto por primeira vitória, custo/limites claros; repetição não duplica ponto; redistribuição gratuita | stats isolados, saldo, limites, persistência e migração testados; oficina PT/EN |
| 14.8 | Pausar segurando tiro, reiniciar e sair | Tick/tempo congelados, soltar antes de novo tiro, nova tentativa limpa; aliases removidos ao sair | entrada pelo MCP, pausa no tick 22 e retomada/reinício nas capturas |
| 14.9 | Ler HUD, resultado, oficina e F3 em PT/EN, 720p/1080p | Objetivos, tempo, avaliação, casco aliado e recarga de míssil sem corte; núcleo e preparação legíveis | folhas em `build/task14_renders/`; 38 scripts válidos pelo MCP |
| 14.10 | Rodar por vários minutos na máquina de referência e ouvir os avisos | Controle confortável, sons distinguíveis, 60 FPS sustentados | amostra com editor aberto: 59,9 FPS, pior quadro 18,18 ms, 24 draw calls; simulação 466,76 µs/tick; ainda requer avaliação humana e medição sustentada |

Suíte: 536 testes, zero falhas; 42 novos, incluindo reutilização dos mesmos objetos de nave/evento/projétil/intenção e contagem de objetos estável por 3.000 ticks após aquecimento. Evidências em `build/task13_tests_final.log`, `task13_bindings_final.log`, `task13_mcp_compile_checks.json`, `task13_assets_check.log`, `task13_flow_smoke.log` e `task13_profile.log`. Nenhuma gravação no save do autor; capturas usam `capture_progress.cfg` e processos diretos isolam APPDATA em `build/task13_userdata`.

## 18. Encerramento vivo e fim das lições

- 18.1 Destruir a última nave: a explosão e os tiros seguem atrás de Missão concluída, sem congelar.
- 18.2 Concluir e perder na Infiltração: guardas seguem andando atrás do texto, e nada fere o personagem nesse momento.
- 18.3 Tutorial: na última parte, a Contraguarda é explicada, o boneco passa a atacar e é preciso desviar e responder duas vezes. Conferir se o tempo do golpe é justo e se o texto cabe na faixa.
- 18.4 Tutorial e treinos guiados: ao cumprir o último objetivo, dá para ver o efeito, Concluído aparece por uns 3 s e só então vem o resultado.

## 17. Inimigos, dano e mínimo de prisioneiros

- 17.1 Levar tiros sem guarda e com guarda: vida e Vigor devem cair bem mais rápido que antes. Se ficar pesado ou leve demais, os valores estão em `tools/infiltration/make_missions.py`.
- 17.2 Atirador: a linha de mira avisa antes do tiro forte, e dá para sair dela ou devolver o disparo.
- 17.3 Drone: rápido e fraco. Parar com a guarda custa Vigor, o parry devolve dano e um golpe e meio o derruba.
- 17.4 Escudeiro: de frente o golpe não faz nada; contornar correndo ou abater por trás resolve.
- 17.5 Andador blindado: gira devagar, resiste de frente, recusa abate silencioso e leva dano cheio por trás. Conferir se ele não prende em portas e caixas.
- 17.6 Prisioneiros: acompanham melhor sem alcançar o jogador. Inimigos alertados atiram neles; proteger a fila deve ser parte do jogo.
- 17.7 Mínimo: perder prisioneiros acima do mínimo não encerra a missão; abaixo dele, a missão falha. Sair com todos dá o bônus Todos resgatados.

## 16. Resgate e encerramento

- 16.1 Segurar `Ctrl` (ou `C`) em missão: o personagem fica furtivo, e movimento e golpes continuam respondendo.
- 16.2 Rede silenciosa: tentar soltar o prisioneiro antes dos painéis. O marcador fica com X e a dica pede os painéis; depois de desativar os três, a cela abre.
- 16.3 Bloco de celas: libertar os quatro e conferir a fila atrás do jogador, nos corredores e nas passagens estreitas. A dica mostra quantos estão a salvo e a menor vida.
- 16.4 Jogar as seis missões: o resgate deve parecer o motivo de cada fase, e a dificuldade da escolta deve ser justa.
- 16.5 Concluir e perder nos dois modos: Missão concluída ou Missão falhou aparece sobre a cena congelada por cerca de 2,5 s, Enter ou clique adianta, e depois vem o resultado.

## 15. Revisão de Infiltração e Combate de naves

Infiltração:

- 15.1 Abrir qualquer missão: o mapa aparece, WASD move e o personagem não fica preso.
- 15.2 Com a mão direita no mouse, usar E (interagir), F (abate), C (furtivo), Shift (correr), Q (guarda) e Espaço (golpe) sem tirar a mão esquerda do lugar.
- 15.3 Segurar a guarda e girar o mouse: o cabo fica na mão direita, a lâmina cruza à frente do corpo e nada gira pelo centro. A transição é rápida, sem salto.
- 15.4 Em Personagem, trocar personagem, traje (← →) e cor da lâmina (V), confirmar e conferir em missão. Vespa com duas lâminas, Ceifador com lâmina dupla, Haste com cabo longo.
- 15.5 Jogar as cinco missões: a primeira deve ser curta e as demais levar de 3 a 6 minutos. A dica de objetivo deve levar pelo caminho certo, não através de paredes.
- 15.6 Conferir se dá para concluir sem alarme e sem abates: o teste automático só comprova a conclusão sem alarme em duas missões, e abatendo guardas que o notam.

Naves:

- 15.7 Encostar em caças, na capital aliada e em seções: o escudo cai, o casco não, e o impulso na janela certa evita o custo. Encostar em detritos não custa nada.
- 15.8 Perder o escudo jogando normalmente deve ser comum, e perder a missão, possível. Se ficar difícil ou fácil demais, ajustar valores em `tools/space/make_missions.py`.
- 15.9 No Hangar, voar com Trama, Agulha, Bigorna e Lança: cada uma deve ter sensação própria, e os pontos fracos devem pesar.
- 15.10 Na Última escolta, parar de ajudar deve fazer a capital aliada cair.
- 15.11 Jogar as seis missões: 3 a 5 minutos cada, e o chefe deve morrer sem esperar mais escoltas.

Menus:

- 15.12 Em 720p e 1080p, em PT e EN: imagem e texto sem sobrepor, nos menus e nos resultados dos dois modos.
- 15.13 Duelo e História: abrir Guardião, Sombra, Garça, Vespa, Ancião e Sombra Desperta com trajes e cores, que tinham sido afetados pela perda de dados.


## 28. Operação contínua — task 19

Abrir o projeto no worktree `C:/dev/dof-roguelite`, branch `roguelite/1.2`. Entrar em Jogar › Modos especiais › Operações › Operação contínua. Não requer concluir missões. O treino próprio é a primeira opção.

| ID | Ação | Resultado esperado | Evidência automática |
| --- | --- | --- | --- |
| 28.1 | Fazer o treino inteiro | Uma instrução por vez, ação real, escolha de rota e melhoria, descanso, evento, elites, marca sob duas ondas e chefe; sem nota ou save | Teste atravessa sete salas/seis ofertas sem pulos; 171,92 s de simulação; capturas PT/EN |
| 28.2 | Informar semente 197 e repetir escolhas | Mesmos 21 nós, trechos, modificadores e ofertas | 25 sementes comparadas; reexecução de 600 ticks com estado idêntico |
| 28.3 | Jogar com Guardião só de lâmina | Todas as ofertas úteis; cadência reduz recuperação, capacidade aumenta Vigor e ventilação melhora regeneração | Alternativas e limites testados; piloto conclui rota e chefe |
| 28.4 | Escolher uma das três melhorias e tentar superar três níveis | Só uma escolha por sala; teto impede nova oferta do item cheio | Testes de oferta única, recusa e empilhamento a partir da base |
| 28.5 | Salvar na oferta, sair e retomar; entrar na próxima sala | Mesma vida, equipamento, rota, oferta e níveis; checkpoint consumido ao entrar | Arquivo isolado e fluxo nativo pelo roteador |
| 28.6 | Pausar dentro de sala e abandonar | Pausa congela ticks; só continuar/abandonar, sem reiniciar ou salvar em sala | InputMap/pausa/abandono pelo runtime nativo |
| 28.7 | Deixar checkpoint normal e abrir/abandonar tutorial | Checkpoint e recompensas normais intactos | Comparação do arquivo e desbloqueios antes/depois |
| 28.8 | Vencer elite e chefe | Marcos cosméticos únicos, sem moeda ou atributos permanentes | Testes de marcos e fluxo completo com SaveService de captura |
| 28.9 | Conferir mapa, ofertas, salas e três fases do chefe em PT/EN | Textos sem corte em 720p/1080p; evento anunciado com foco, concluídas marcadas por texto | Capturas nativas em `build/task19/captures_720_pt_BR_release/` e `captures_1080_en_release/` |
| 28.10 | Jogar com controle físico e ouvir avisos na máquina de referência | Navegação, combate e áudio confortáveis, 60 FPS sustentados | Ainda exige validação humana; não foi medida estabilidade prolongada nem testada a build Web |

Run medida pelo roteador, com piloto por intenções e relógio real: **90,595 s**, incluindo transições e um salvar/retomar; 85,250 s de ticks das salas. Semente 197, Guardião sem blaster, primeira oferta em cada sala, colunas esquerda → centro → direita → direita → direita → centro → esquerda. Piloto headless, sem tempo das telas/transições: **85,267 s**. A duração humana depende de combate e tempo de decisão; não foi medida. Tutorial automatizado: **171,917 s** de simulação (2 min 51,92 s).

## 29. Sabres — task 23

| # | Teste | Esperado | Se falhar |
| --- | --- | --- | --- |
| 29.1 | Duelo em qualquer arena | A lâmina é o que mais chama a atenção, larga e clara, sem esconder o corpo | `EffectsConfig`, grupo Blade layers |
| 29.2 | Parado em guarda | O halo respira de leve, sem pular de largura | `blade_flicker_*` |
| 29.3 | Opções › Efeitos reduzidos | Sem flicker, halo e glow mais fracos | `reduced_glow_scale` |
| 29.4 | Golpe forte no ar | Rastro em três faixas que termina em degraus, com fio claro na ponta | `trail_*` |
| 29.5 | Vespa ou Ceifador num duelo | Cada lâmina acende o corpo com a própria luz | `blade_light_limit` |
| 29.6 | Choque leve e choque forte | O forte solta mais faíscas, mais rápidas e mais grossas; as duas cores aparecem | `spark_force_*` |
| 29.7 | Olhar os cabos na Seleção e no duelo | Cada personagem tem um cabo próprio | `data/hilts/hilt_catalog.tres` |
| 29.8 | Medição do glow (`F3`, `F4`) | Números em `docs/tasks/_glow-web.md` | — |


## 30. Grade 640×360 — task 24

| # | Teste | Esperado | Se falhar |
| --- | --- | --- | --- |
| 30.1 | Duelo em 1280×720 e em 1920×1080, lutadores perto | Pixels do mundo todos do mesmo tamanho (2 e 3 px de tela), bordas nítidas mesmo andando | `PixelStage.snap_to_screen`, `neutral_grid_height` |
| 30.2 | Lutadores se afastam e voltam | Zoom contínuo e suave, sem salto de enquadramento; tremido fino nas bordas é esperado | `EffectsConfig.zoom_mode` |
| 30.3 | Golpe forte, parry perfeito e K.O. | A câmera aproxima de leve e volta | `punch_in` nas receitas de impacto |
| 30.4 | Percorrer as arenas | Cenário com a mesma leitura de antes, em pixels menores | `tools/art/make_arenas.py` |
| 30.5 | Seleção de personagem | Cada lutador e cada cabo na grade nova, sem peça borrada | `tools/art/paint_fighters.py`, `FighterPreview` |
| 30.6 | Infiltração, Incursão e naves | Iguais à versão anterior | Esses modos ficam em 2 u (D6) |

## 31. Piloto do Guardião — task 27

| # | Teste | Esperado | Se falhar |
| --- | --- | --- | --- |
| 31.1 | Duelo com o Guardião, parado e em guarda | Rosto, cabelo, túnica e capuz baixo da imagem gerada; braços e pernas limpos | `assets/characters/guardian_hybrid/` |
| 31.2 | Golpes leve, forte e hit | Peças sem buraco nem pixel solto ao girar; mãos no cabo | `run.py parts`, `PART_SLOTS` |
| 31.3 | Trajes Original, Viajante e Sentinela | Cada traje recolore as peças geradas; gola, lenço e ombreira por cima | slots no material das peças |
| 31.4 | Três cores de lâmina | A luz da lâmina aparece no corpo, sem recorte pintado | normal das peças |
| 31.5 | Execuções e cortes no Guardião | Peças cortadas e metades funcionam como antes | `FighterRig.sever`, `FinisherPlayer` |
| 31.6 | Coldre e protagonista | Arte atual, sem mudança; sprite da Operação igual | `FighterArt.identity()` |
| 31.7 | Trocar para (a) em `guardian.tres` e repetir 31.1 a 31.5 | Comparar as duas versões jogando | `docs/tasks/_piloto-guardiao.md` |

## 32. Operação contínua ampliada

| # | Teste | Esperado | Se falhar |
| --- | --- | --- | --- |
| 32.1 | Menu da operação | Legenda de salas e dos três chefes, com ícones | `endless_ops_screen.gd` |
| 32.2 | Mapa | Ícone por sala; o último nó mostra o chefe sorteado; o foco descreve sala e formato | `endless_ops_route.gd` |
| 32.3 | Sala de combate e de elite | 2 e 3 ondas, vindas de lados diferentes; a próxima chega ao limpar ou depois de 16 s | `rooms/combat.tres`, `elite.tres`, `wave_plan` |
| 32.4 | Várias salas | Pilares, cruz, L e anel aparecem; nenhuma sala fica bloqueada | `shape_walls`, `_apply_shape` |
| 32.5 | Chefe de cada semente | Colosso investe depois de parar; Operador foge e chama robôs; Andarilho avança e empurra | `roguelite/bosses/`, `BlasterOpsMissionController` |
| 32.6 | Evento | Duas ofertas e "Seguir sem nada"; aliado acompanha nas salas seguintes; poder extra aparece no HUD | `roguelite/events/`, `choose_event` |
| 32.7 | Personagem com Cura | Cura bem menor que nas outras Operações; descanso de 25 | `heal_effect_scale`, `rooms/rest.tres` |
| 32.8 | Salvar com aliado e poder extra, sair e retomar | Aliado e poder voltam | checkpoint versão 2 |


## Áudio 1.2 — tasks 28–32 (08/11/2026)

- **Task 28, pronta para a revisão do autor:** Dez fichas em `_direction.md`: paleta synth original, motivo e resposta Aurora/Eclipse, BPM, tom, duração, loop, camadas e bus.
- **Task 29, pronta para a revisão do autor:** Pipeline offline em numpy/ffmpeg, teste de menu de 30 s, mestres WAV 44,1 kHz/16 bits e OGG com hashes idênticos em duas gerações; licenças e orçamento documentados.
- **Task 30, pronta para a revisão do autor:** Dez faixas com trinta stems sincronizados; 31 OGG com o teste, 3,28 MiB, picos abaixo de −1 dBFS e emenda decodificada ≤ 0,004; dados das arenas e chefes atualizados.
- **Task 31, pronta para a revisão do autor:** 84 efeitos revisados, incluindo os 21 poderes e seus auxiliares; mesmos IDs, geração determinística, choque acima dos contatos em pico/RMS e hum_pitch/hum_detune mantidos.
- **Task 32, pronta para a revisão do autor:** Crossfade de 0,8 s, no máximo dois players durante a transição e um depois; música por tela em dados, seleção Aurora/Eclipse, resultados, intensidade, pausa e mixagem. 987 testes completos da base combinada + 64 de áudio, zero falhas; matriz idêntica (hit 50801, clash 2350, lock 105, press 1); Chrome 720p/1080p sem erros e áudio capturado. Nenhuma alteração do áudio na simulação, telas, rig, câmera ou ferramentas de arte.

Logs completos em `C:/dev/dof-audio/build/`: `audio_tests_release.log` (976/0 antes da atualização de Operações), `audio_tests_combined.log` (base final), `audio_matrix_release.log`, `audio_logic_release.log`, `audio_native_720_final.log`, `audio_native_1080.log`, `audio_web_console_1280.log` e `audio_web_console_1920.log`. O nativo confirmou uma volta de loop, rotas, pausa, retomada e exclusão da trilha global em Operações nas duas resoluções; três trocas consecutivas de duelo também passaram. Chrome gravou mais de 64 s do menu e seleção em cada resolução, com console sem erros. Escuta humana dos loops e de todos os arquivos continua pendente; ver `_revisao_final.md`. Sem DONE_ ou tag antes da aprovação.

## Ajuste da ambiência após escuta (08/11/2026)

O autor gostou das músicas e relatou ambiência áspera e alta nos duelos. Ambience passa de −10 para −20 dB; faixas e nível de Music são mantidos. A seleção anterior deixa de poder substituir o tema da cena atual, e a ambiência da nova arena é reaplicada na troca de duelo. Validação: **66 verificações de áudio, zero falhas** (`build/v12_audio/mix_tests.log`); no nativo, menu → seleção → Refino → Santuário → Cidadela → menu, com os três temas de arena e as três ambiências corretos, nenhuma voz de música anterior após o crossfade e Ambience a −20 dB (`mix_routes_after.log`). Escuta do equilíbrio ajustado fica para o autor.

Web atualizada após o commit: `dof-24f7832c`, servida em `127.0.0.1:8000` pelo worktree de áudio. Chrome em **1280×720 e 1920×1080**, percurso menu → seleção → duelo real, sem erros no console e com áudio capturado; picos de saída observados 0,374 e 0,399 lineares, abaixo de −1 dBFS. Evidências em `C:/dev/dof-audio/build/audio_mix_web_{1280,1920}.json`, `audio_mix_duel_*.png` e `audio_mix_web_*_0.webm`. A alteração não toca na simulação nem recompõe as faixas.

## 33. Suporte mobile (toque no navegador)

Abrir o link da build Web no celular (Chrome no Android; Safari no iPhone), em paisagem.

| # | Teste | Esperado | Se falhar |
| --- | --- | --- | --- |
| 33.1 | Abrir em retrato | Tela escura pede para girar; em paisagem some | `RotateNotice` |
| 33.2 | Primeiro toque (Android) | Tela cheia e paisagem travada; no iPhone o jogo usa a área visível | `InputDevice._input`, `head_include` |
| 33.3 | Abertura, menus, Opções | Toque avança e escolhe; chip Voltar no alto à esquerda; setas `‹ ›` nas Opções; textos de leitura legíveis | `TouchActionBar`, `MenuList`, `readability.tres` |
| 33.4 | Seleção de lutador | Chips de lâmina, visual, variante e poderes funcionam | `character_select.gd` |
| 33.5 | Duelo: stick e botões | Andar, esquiva pelo stick para baixo, Rápido, Forte, Guarda (tocar apara), Esquiva, Pulo, Habilidade, Poder; dois dedos ao mesmo tempo | `data/touch/duel.tres`, `TouchLayer` |
| 33.6 | Tamanho e alcance dos botões | O polegar alcança tudo sem cobrir a luta; se apertado, testar Tamanho 120/140% | `duel.tres` (posições), Opções › Tamanho |
| 33.7 | Poder 4 (personagem com quarto poder) | Botão aparece só para ele e lança o quarto poder | `fourth_power`, `_touch_condition` |
| 33.8 | Tutorial | Textos dizem "RÁPIDO", "GUARDA", "stick ↓" em vez de teclas | `ControlHints.touch_label` |
| 33.9 | Treino e Galeria | Chips de boneco, gravar, reproduzir, caixas; galeria troca poder e tier | `training_panel.gd`, `gallery_panel.gd` |
| 33.10 | Incursão | Stick esquerdo move, direito mira e atira; nenhum tiro ao tocar só o esquerdo; quadros de poder e arma tocáveis | `operations.tres`, `set_mouse_enabled` |
| 33.11 | Ordens aos aliados | Segurar a arma abre Seguir/Ficar/Proteger; tocar dá a ordem | `_open_touch_orders`, `*_order_*` |
| 33.12 | Infiltração | Correr e Furtivo acendem enquanto ligados; Usar aparece perto de terminal/porta | `lit_when`, `visible_when` |
| 33.13 | Combate de naves | Stick gira e acelera; Disparo, Secundária e Impulso | `space.tres` |
| 33.14 | História: nome | Teclado do aparelho abre no campo de nome | `experimental_virtual_keyboard` |
| 33.15 | Desempenho | Duelo pesado e Incursão fluidos; se travar, anotar o aparelho e o FPS do `F3` (quatro dedos) | `EffectsConfig.mobile_*` |
| 33.16 | Vibração (Android) | Golpe forte, choque e K.O. vibram; desligar em Opções para | `DuelRumble` |
| 33.17 | Teclado ou controle no celular/tablet | Os controles de toque somem ao usar tecla ou controle e voltam ao tocar | `InputDevice` |

## 34. Corpo desenhado: Sombra, Bastião e Vespa (task 35, 11/11/2026)

Folha de revisão: `build/v12_batch/folha_lote1.png` (local). Para desfazer um lutador, troque `<id>_drawn/art.tres` por `<id>/art.tres` em `data/characters/<id>/<id>.tres`.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 34.1 | Duelar › 1 Jogador com Sombra, Bastião e Vespa, um de cada vez, nos três trajes (`C` na seleção) e nas três cores (`←`/`→`) | Corpo desenhado em todos os trajes, cores do traje certas no manto, cabelo e botas; a luz da lâmina pega no corpo |
| 34.2 | Lutar alguns rounds com cada um | Sem piscadas na troca de pose; pés no chão; braços presos aos ombros sem emenda aparente |
| 34.3 | Terminar uma luta com forte e com rápido, como vencedor e como perdedor | Execuções e peças cortadas funcionam; quem é cortado volta às peças do rig sem buraco |
| 34.4 | Vespa: sequência de rápidos, forte, forte em sequência e defesa | Coreografia igual à de antes (nenhum golpe mudou); as duas lâminas nas mãos |
| 34.5 | Olhar os três lado a lado com o Guardião | Cada um se reconhece pela silhueta: capuz e manto longo da Sombra, massa e ombreira do Bastião, Vespa compacta e baixa |

## 35. Vespa com 4 rápidos, Telecinese em Massa espaçada e abate furtivo animado (11/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 35.1 | Vespa: apertar rápido várias vezes | 4 golpes: de cima, reverso subindo, estocada e a tesoura com as duas lâminas fechando a sequência |
| 35.2 | Predestinado (Aurora) com Fluxo 7+ e depois 10: soltar a Telecinese em Massa | Depois da cinemática, as pedras caem ao longo de uns 3 s, às vezes 2 ou 3 próximas e depois uma pausa; cada marca aparece onde o alvo está |
| 35.3 | Mesmo poder, olhando o tamanho | No tier III e IV as pedras ficam do tamanho do tronco do lutador, sempre dentro da marca no chão |
| 35.4 | Galeria de poderes › Telecinese em Massa | A demonstração espera a chuva inteira antes de reiniciar |
| 35.5 | Operações (Infiltração), abater um guarda pelas costas com `F` | A lâmina estoca o guarda, um corte em brasa aparece, o guarda tomba e some em uns 0,6 s; com efeitos reduzidos, sem as brasas soltas |

## 36. Corpo desenhado: Espelho, Haste e Brasa (task 37, 11/11/2026)

Folha de revisão: `build/v12_batch2/folha_lote2.png` (local).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 36.1 | Espelho, Haste e Brasa nos três trajes e nas três cores | Corpo desenhado nos trajes 1 e 3, cores certas; o Espelho branco continua legível contra o fundo |
| 36.2 | Segundo traje (sem capuz) de Sombra, Espelho e Brasa | Cabeça descoberta, como antes: esse traje usa as peças originais |
| 36.3 | Haste: guarda, golpes e defesa com a lâmina em haste | As duas mãos na haste, sem emenda no ombro |
| 36.4 | Brasa: lâmina curta na outra mão em guarda, rápidos e defesa contra forte | A curta continua na mão de trás e cruza contra fortes |
| 36.5 | Terminar lutas como vencedor e perdedor com os três | Execuções e peças cortadas funcionando |

## 37. Corpo desenhado: Forja, Garça e Ceifador (task 39, 11/11/2026)

Folha de revisão: `build/v12_batch3/folha_lote3.png` (local).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 37.1 | Forja, Garça e Ceifador nos três trajes e nas três cores | Corpo desenhado em todos, cores do traje certas (avental e barba da Forja, coque da Garça) |
| 37.2 | Segundo traje do Ceifador | Capuz e capa do traje por cima do corpo desenhado, sem buraco |
| 37.3 | Garça: pulos, esquiva com giro e cachecol | Cachecol continua no rig e acompanha; corpo volta ao rig nas acrobacias sem piscar |
| 37.4 | Ceifador: bastão de duas lâminas em guarda e golpes | Mãos no bastão, sem emenda no ombro |
| 37.5 | Terminar lutas como vencedor e perdedor com os três | Execuções e peças cortadas funcionando |

## 38. Corpo desenhado: Eco, Corsária e Lince (task 41, 11/11/2026)

Folha de revisão: `build/v12_batch4/folha_lote4.png` (local).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 38.1 | Eco, Corsária e Lince nos três trajes e nas três cores | Corpo desenhado nos trajes, cores certas; o segundo traje do Eco (sem capuz e máscara) usa a arte original |
| 38.2 | Lince: casaco longo nos três trajes | Dizer se as faixas diagonais do tecido agradam ou se devem ser refeitas |
| 38.3 | Corsária: disparos, troca de mão e execuções com o blaster | Blaster na mão e corpo desenhado juntos, sem emenda |
| 38.4 | Lince: disparo pelo emissor do cabo | Emissor no cabo funcionando como antes |
| 38.5 | Terminar lutas como vencedor e perdedor com os três | Execuções e peças cortadas funcionando |

## 39. Garça sem troca de modelo (11/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 39.1 | Seleção de lutador, parar na Garça por 10 s | O desenho fica parado na guarda, sem trocar de modelo |
| 39.2 | Lutar com a Garça e com o Guardião | Troca de quadro só quando muda a ação (andar, golpear, defender); sem ponto âmbar piscando no rosto |

## 40. Corpo desenhado: Soberano, Ancião e Predestinado (task 43, 11/11/2026)

Folha de revisão: `build/v12_batch5/folha_lote5.png` (local).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 40.1 | Soberano e Ancião nos dois trajes; Predestinado nos cinco | Corpo desenhado; o segundo traje do Soberano (sem capuz) usa a arte original |
| 40.2 | Predestinado Eclipse (`V` na seleção) | Continua com a arte original, com o olho brilhante |
| 40.3 | Ancião em luta | Dizer se as faixas diagonais do manto incomodam (pedido 58, opcional) |
| 40.4 | Disputa do Soberano e execuções dos três | Funcionando como antes, com peças cortadas |

## 41. Sombra Desperta, Coldre e protagonista no corpo desenhado (task 45, 11/11/2026)

Folhas: `build/v12_batch6/folha_lote6.png` e `build/v12_batch6/protagonista.png` (local).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 41.1 | Sombra Desperta (chefe e Caçada) e Coldre nos três trajes | Corpo desenhado, coldre e pistola no quadril do Coldre |
| 41.2 | História: criar a protagonista com cabelos e barbas diferentes em cada estilo | Cabelo e barba escolhidos aparecem sobre o corpo desenhado, sem o rosto do lutador original por baixo |
| 41.3 | História: trocar de traje (com e sem capuz, com capa) | O traje do jogador aparece; o corpo desenhado continua por baixo |
| 41.4 | Ver o pescoço de perto na seleção e no duelo | Sem buraco nem degrau entre a cabeça e o corpo |

## 42. Menu principal vivo (task 49, 11/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 42.1 | Abrir o jogo e ficar no menu 30 s | Nebulosa e estrelas derivando devagar atrás do emblema, estrelas piscando, anel saindo do cruzamento; nada chama mais atenção que as lâminas e o título |
| 42.2 | Navegar com setas, mouse e controle | Cursor de lâmina acende na opção focada sem mexer o texto; mesmos grupos e opções de antes |
| 42.3 | Entrar e sair de grupos (Jogar › Duelar, Voltar) | A lista entra com um fade curto; Esc volta ao grupo anterior com a opção certa focada |
| 42.4 | Opções › Efeitos reduzidos e voltar ao menu | Fundo parado, sem anel e sem piscar; cursor aceso sem animação |

## 43. Seleção de lutador (task 50, 11/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 43.1 | Percorrer o elenco | Retrato de cada lutador acima do lutador vivo, moldura e cantos na cor do Caminho (Aurora azul, Eclipse vermelho) |
| 43.2 | Linhas de poder | Ícone pequeno e legível ao lado de cada poder, com o nome sempre escrito |
| 43.3 | `P` (editor), `V` (variante do Predestinado), `C`, `←`/`→` | Tudo como antes; no editor o painel alarga e o retrato some |
| 43.4 | Aleatório e passo da arena | Sem retrato; na arena, sem painel, com a miniatura |
| 43.5 | Inglês em 720p | "Holster Duelist" e "Devastating Singularity" sem corte |

## 44. Arena-piloto do Refino e moldura da HUD (task 51, 11/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 44.1 | Duelar na Plataforma de Refino, andar de um lado a outro e pular | Pilares, passarelas e estruturas industriais ao fundo, em camadas que se movem em velocidades diferentes; sem emenda feia na repetição |
| 44.2 | Ler os lutadores e as lâminas | Fundo sempre mais escuro que os lutadores; nenhuma luz de cena mais forte que as lâminas |
| 44.3 | Névoa baixa atrás da plataforma | Faixas suaves em degraus, sem cobrir os lutadores; paradas com efeitos reduzidos |
| 44.4 | HUD | Cantos discretos em volta das barras, mesma altura de antes, legível em 720p |
| 44.5 | Aprovar ou pedir ajuste do piloto | Só depois disso as outras onze arenas mudam |

## 45. Tesoura da Vespa com trilha própria (task 83, 18/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 45.1 | Jogar com a Vespa e fechar a sequência de rápidos (quarto golpe) | As duas lâminas abrem em V na preparação (a principal no alto, a segunda embaixo) e fecham cruzando em X na frente do peito no ativo; a principal vem de cima e a segunda de baixo |
| 45.2 | Recuperação da tesoura | O X segura um instante e as lâminas voltam à guarda sem salto; o giro de enfeite do último rápido saiu deste golpe |
| 45.3 | Os outros golpes da Vespa e de todo o elenco | Iguais aos de antes |
| 45.4 | Aprovar, pedir ajuste ou recusar a trilha | Recusa: a trilha sai do golpe (uma linha em `wasp.tres`) e o mecanismo fica sem uso |

## 46. Giro da Garça com trilha própria (task 84, 18/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 46.1 | Jogar com a Garça e usar o forte de avanço | Na preparação ela recolhe a lâmina, faz a lâmina dar uma volta inteira no alto (o corpo não gira: a pirueta trocava o corpo desenhado pelo manequim), ergue e desce o corte na frente; o corpo desenhado fica em todos os ticks |
| 46.2 | O mesmo golpe com a protagonista no estilo da Garça (História) | Mesma trilha |
| 46.3 | Recuperação | Segura o fim do corte baixo e volta à guarda sem salto |
| 46.4 | Confirmar se o caso entra e aprovar, pedir ajuste ou recusar | Recusa: a task fica `retirada` e a trilha sai do golpe (uma linha em `heron.tres`) |

## 47. Desengajamento com trilha própria (task 85, 19/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 47.1 | Entrar numa disputa de lâminas e apertar o forte depois de meio segundo | Quem desengaja recua meio passo baixando a lâmina e sobe num corte ascendente que termina alto; o rival leva o golpe |
| 47.2 | Repetir com uma mão, duas mãos, duas lâminas, bastão e lança (Espelho, Guardião, Vespa, Ceifador, Haste) | Mesmo movimento em todas as armas; a segunda lâmina e a mão livre seguem a regra de cada arma |
| 47.3 | Confirmar se o caso entra e aprovar, pedir ajuste ou recusar | Recusa: a task fica `retirada` e a trilha sai de `common/disengage.tres` |

## 48. Reações por força e direção (task 86, 19/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 48.1 | Levar um rápido e um forte, sem som | O forte joga o corpo mais longe e mais demorado que o rápido; dá para distinguir só olhando |
| 48.2 | Levar um corte de cima, um de baixo e uma estocada | De cima afunda o corpo, de baixo joga o tronco para trás, a estocada empurra o corpo para trás |
| 48.3 | Levar um golpe pelas costas (avanço que atravessa, golpe por trás) | O corpo dobra para a frente em vez de para trás |
| 48.4 | Cambalear e ficar atordoado (quebra de guarda) com Bastião ou Forja, com a Vespa ou a Garça e com o Guardião | O Colosso balança menos e firme; Vespa e Garça balançam mais; a quebra de guarda tem um tranco a mais no começo |
| 48.5 | Corpo desenhado nas reações | Sem troca para o manequim nas reações |
| 48.6 | Aprovar, pedir ajuste ou recusar | Recusa: tirar `reactions` das famílias volta à reação de antes |

## 49. Forte de avanço da Haste como estocada (protótipo da task 90, 19/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 49.1 | Jogar com a Haste e usar o forte de avanço | A lança recolhe baixa e estende reta na linha do rival, em vez de subir por cima da cabeça e descer |
| 49.2 | Aprovar o protótipo e escolher quais fortes ganham pose própria | Cada escolhido vira uma task no fim da fila; recusa: a trilha sai de `lance.tres` |

## 50. Corpo desenhado no pulo e nos poderes (task 99, 21/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 50.1 | Pular e dar pulo duplo com Guardião, Garça, Vespa e Bastião | O corpo continua desenhado no ar, sem trocar para o modelo antigo; no alto do pulo aparece o quadro de esquiva (pernas recolhidas), na subida e na descida um quadro de ataque |
| 50.2 | Lançar e segurar um poder (Raio, Estrangular, Puxar) com a Sombra, o Soberano e o Eco | O corpo fica desenhado na postura de guarda enquanto o braço lança |
| 50.3 | Jogar com a Sombra Desperta: pular, lançar poder, levar um forte | A máscara aparece em todos os momentos, também quando o corpo cai no manequim |
| 50.4 | Esquiva aérea (cambalhota no ar) | Continua no manequim: nenhum quadro existente cabe; quadro novo só por D9 |
| 50.5 | Levar um forte da Sombra | Nos primeiros instantes do tranco o corpo ainda pode cair no manequim (ajuste do clipe na task 117) |
| 50.6 | Aprovar, pedir ajuste ou recusar | Recusa: tirar `JUMPING`, `CASTING` e `CHANNELING` de `BodyFrameSet.STATE_CATEGORIES` volta ao manequim nesses estados |

## 51. Execução por cima com lança e bastão (task 100, 21/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 51.1 | Vencer a luta decisiva com o forte da Haste algumas vezes (Treino ou Duelo) | Às vezes sai a Execução por cima: a vítima se ajoelha, a Haste ergue a lança com as duas mãos e a ponta desce sobre ela, partindo-a ao meio |
| 51.2 | O mesmo com o Ceifador | O bastão sobe na horizontal acima da cabeça, com as duas lâminas acima do corpo, e desce na diagonal sobre a vítima |
| 51.3 | O mesmo com Espelho e Soberano | Nunca sai a Execução por cima (o sorteio deles não muda) |
| 51.4 | Aprovar, pedir ajuste ou recusar | Recusa: tirar `offered_weapons` e `LANCE`/`STAFF` da entrada `overhead` do catálogo e apagar `overhead_staff.tres` |

## 52. Varredura da lança (task 101, 21/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 52.1 | Vencer a luta decisiva com o forte e o forte de avanço da Haste várias vezes (sementes diferentes) | Às vezes sai a Varredura: a haste varre baixo as pernas, a vítima cai de costas um pouco mais perto, a Haste ergue a lança e crava a ponta nela no chão |
| 52.2 | A mesma coisa com Espelho e Soberano | A Varredura nunca sai |
| 52.3 | Galeria, seção de execuções | A Varredura da lança aparece com o nome nos dois idiomas, tocada pela Haste |
| 52.4 | Aprovar, pedir ajuste ou recusar | Recusa: tirar `LANCE_SWEEP` do gerador, do pool e do catálogo (o valor do enum fica reservado) |

## 53. Giro com o bastão (task 102, 21/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 53.1 | Vencer a luta decisiva com o forte de avanço do Ceifador várias vezes | Às vezes sai o Giro: o Ceifador gira o bastão na mão, as duas lâminas passam, ele cruza por trás da vítima e corta |
| 53.2 | Vencer com o forte parado do Ceifador | O Giro nunca sai (só no forte de avanço) |
| 53.3 | Aprovar, pedir ajuste ou recusar | Recusa: tirar `STAFF` e `offered_weapons` da entrada `whirl` do catálogo |

## 54. Forte de avanço do Colosso (task 103, 21/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 54.1 | Jogar com Bastião e Forja e usar o forte de avanço | A lâmina carrega sobre o ombro logo no começo e desce em diagonal com o corpo inteiro acompanhando, sem giro |
| 54.2 | Acertar e ser bloqueado com esse golpe | O contato acontece na descida; o corpo continua desenhado o golpe inteiro |
| 54.3 | Aprovar, pedir ajuste ou recusar | Recusa: tirar a linha `pose_track` do forte de avanço em `bastion.tres` e `forge.tres` |

## 55. Bancada de Ação lateral (task 53)

Nota (AT-67, 27/11/2026): o modo passou a se chamar **Combate em plataformas / Platform Combat**. Os registros 55–57 mantêm o nome antigo.

Execute `screens/side/side_screen.tscn` para abrir diretamente o Campo de teste com dois lutadores e uma atiradora. O tutorial fica em Jogar › Modos especiais › Ação lateral.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 55.1 | Pule duas vezes, atravesse a plataforma tracejada por baixo e depois desça pelo comando indicado | A altura da plataforma determina o pouso. A descida não consome o dash aéreo |
| 55.2 | Pule encostado à parede com Garça e atravesse o abismo | O pulo lança na direção oposta à parede. A câmera deixa espaço para ver a próxima borda |
| 55.3 | Avance contra os dois lutadores e depois recue segurando a direção | A trava suave orienta o ataque perto deles. Recuar conserva a direção pedida e cada rival recebe só um contato pelo mesmo golpe |
| 55.4 | Passe por cima da atiradora, mantenha a frente e apare seu disparo pelas costas | A lâmina alcança as costas. O desvio comum inverte a linha e o perfeito mira a atiradora. Guarda fora da janela recebe o disparo |
| 55.5 | Caia depois de marcar o checkpoint | Volta ao checkpoint e perde vida. Passe por todos os passos do tutorial para habilitar a saída |
| 55.6 | Repita as instruções com controle e teclado remapeado e ative F3 | As dicas mostram os bindings atuais. F3 indica plataformas, raio, estados e alvos |

## 56. Fases de Ação lateral (task 54)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 56.1 | Abrir Ação lateral pelo menu e voltar | Tutorial vem primeiro. Todas as quatro fases podem ser selecionadas e Voltar conserva Ação lateral em foco |
| 56.2 | Alternar o lutador e iniciar Condutos do Refino | O kit do lutador escolhido fica equipado. A cápsula está fora da saída e libera somente uma cor ao concluir |
| 56.3 | Jogar Minas Cruzadas e o empurrão no tutorial | Atirador prepara o disparo. A torre fica no posto. O escudo guarda de frente e abre com empurrão ou flanco |
| 56.4 | Enfrentar Garça e Forja nas duas últimas fases | A câmera enquadra a seção. As bordas fecham durante o confronto. Choque, disputa, pressão e finalização seguem as regras de duelo |
| 56.5 | Usar pausa, Tentar de novo, Próxima e Fases | A nova tentativa reinicia a fase. O resultado mostra tempo, dano e coleta. Um triunfo mais lento conserva o recorde |

## 57. A janela de saída (Saga)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 57.1 | Abrir Jogar › História e visitar as duas opções | História abre seu próprio percurso e Saga abre o capítulo A janela de saída |
| 57.2 | Jogar o tutorial do hub | Um passo por vez. O briefing abre o equipamento de demonstração. A prática retoma no duelo com a dica do golpe leve |
| 57.3 | Criar protagonista, entrar em uma Operação com a lâmina e equipar a pistola no Arsenal | O briefing e o HUD refletem o equipamento. Os objetivos de resgate e defesa continuam disponíveis com ambos os conjuntos |
| 57.4 | Jogar uma batida pela primeira vez, abrir seu tutorial e voltar | O tutorial retorna ao mesmo briefing. A batida e os ganhos da campanha aguardam a própria conclusão |
| 57.5 | Perder, repetir, fechar o jogo e voltar | A Saga retoma a batida pendente. Ação lateral permite retentar do checkpoint durante a mesma tentativa. Os progressos da História e dos modos avulsos têm seus próprios saves |
| 57.6 | Vencer o último bloqueio e confirmar cada opção nos dois caminhos | A Aurora enfrenta a Sombra Desperta e o Eclipse enfrenta o Bastião. A decisão sobre os nomes aparece no resultado e permanece ao reabrir a Saga |
| 57.7 | Voltar ao Hangar após a missão espacial | Os pontos e os componentes são do Hangar da Saga |

Os pilotos de validação passaram pelas oito batidas em Aurora com lâmina e em Eclipse com blaster. As folhas de contato documentam os dois percursos em 1280×720 e 1920×1080. A travessia de Ação lateral foi exercitada com os quatro estilos iniciais da História.

## 58. Forte de avanço do Agressor (task 104, 21/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 58.1 | Jogar com a Sombra e a Sombra Desperta e usar o forte de avanço | A lâmina baixa pela frente até a guarda baixa, sobe em diagonal no avanço e termina alta |
| 58.2 | Levar esse golpe | A vítima ainda reage como a um corte de cima (o golpe continua marcado como descendente na simulação, que lê o tipo de corte na esquiva por instinto; mantido por decisão do autor de 22/11/2026) |
| 58.3 | Aprovar, pedir ajuste ou recusar | Recusa: tirar a linha `pose_track` do forte de avanço em `shadow.tres` e `awakened_shadow.tres` |

## 59. Forte de avanço do Ceifador (task 105, 21/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 59.1 | Jogar com o Ceifador e usar o forte de avanço | O bastão gira na mão antes de avançar e dá mais uma volta no golpe; as duas lâminas passam pela frente; o corpo não gira |
| 59.2 | Acertar e ser bloqueado | O contato acontece durante a volta; o corpo continua desenhado |
| 59.3 | Aprovar, pedir ajuste ou recusar | Recusa: tirar a linha `pose_track` do forte de avanço em `reaper.tres` |

## 60. Estilo Par na História (task 106, 21/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 60.1 | Nova campanha: passar pelos estilos | Par aparece como quinto estilo, com a prévia em duas lâminas; os quatro antigos continuam na mesma ordem |
| 60.2 | Jogar o primeiro encontro com o Par | Duas lâminas; a outra lâmina apara o rápido; a sequência de rápidos fecha na tesoura; o corpo desenhado da Vespa com a cabeça da protagonista |
| 60.3 | Árvore de Lâmina | Rajada (frente), Lâmina arremessada (trás), Investida descendente (ar), habilidade da Vespa e Corte Projetado |
| 60.4 | Abrir um save antigo | Abre com o mesmo estilo de antes |
| 60.5 | Aprovar, pedir ajuste ou recusar | Recusa: tirar `pair.tres` da lista em `campaign_data.gd` (um save que já o use cai no último estilo da lista) |

## 61. Estilo Colosso na História (task 107, 21/11/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 61.1 | Nova campanha: passar pelos estilos | Colosso aparece como sexto estilo, depois do Par, com a lâmina larga de duas mãos na prévia |
| 61.2 | Jogar um encontro com o Colosso | Golpes lentos e pesados; o golpe da habilidade aguenta dois acertos sem parar; quebrar a guarda do rival o deixa atordoado mais tempo; corpo desenhado do Bastião com a cabeça da protagonista |
| 61.3 | Árvore de Lâmina | Corte ascendente (frente), Avanço com corte (trás), Investida descendente (ar), habilidade do Bastião e Corte Projetado |
| 61.4 | Aprovar, pedir ajuste ou recusar | Recusa: tirar `colossus.tres` da lista em `campaign_data.gd` |

## 62. Equilíbrio do elenco (task 108, 23/11/2026)

Duelo contra a IA no Difícil e no Normal. Os números são da medida IA×IA (GAME_DESIGN §12, "Equilíbrio do elenco"); o que conta aqui é a sensação.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 62.1 | Jogar com o Lince (Lâmina 5) contra Guardião e Bastião | Continua precisa e rápida, mas sem atravessar o rival em poucos acertos |
| 62.2 | Enfrentar o Guardião (Vida 4) e o Lince na IA | Usam mais fortes; dá para aparar e punir com mais frequência |
| 62.3 | Enfrentar Brasa, Forja, Eco e Haste na IA | Usam o Raio de longe, não colados; lutam mais com a lâmina |
| 62.4 | Jogar com a Brasa (Vida 4) e a Forja (Vida 7) | Aguentam a troca de golpes um pouco mais do que antes |
| 62.5 | Enfrentar a Sombra no Difícil e no Normal | Mais fraca no Difícil e mais forte no Normal (exceção aceita; distância tratada na task 120) |
| 62.6 | Garça, Ceifador, Espelho e Vespa na IA | Garça, Ceifador e Espelho alternam mais fortes; a Vespa pressiona um pouco menos |

## 63. Choque elétrico (task 112, 23/11/2026)

Folha: `build/inspect/112_shock_sheet.png` (antes e depois, Raio tier IV e Tempestade, P6).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 63.1 | Levar o Raio da Sombra parado (Duelar, Sombra como rival) | O corpo fica ereto e rígido, a lâmina não cai, tremor fino; não é jogado para trás a cada pulso |
| 63.2 | Segurar o Raio por todo o tempo | Os joelhos cedem aos poucos; ao soltar, um afrouxar curto e volta à guarda |
| 63.3 | Olhar o corpo durante o Raio | Arcos curtos percorrem o corpo (2 no tier I, até 4 no tier IV), na cor do tier, e somem logo depois do último pulso |
| 63.4 | Levar um raio da Tempestade | A mesma reação de choque, curta |
| 63.5 | Ligar Efeitos reduzidos e repetir | Tremor bem menor, um arco fixo, sem flash |
| 63.6 | Golpes de lâmina depois do choque | O tranco de lâmina de sempre |
| 63.7 | Aprovar, pedir ajuste ou recusar | Observação: com o corpo desenhado, os braços aparecem na guarda; braços abertos só com quadro novo (R3) |

## 64. Força e contusão (task 113, 24/11/2026)

Folha: `build/inspect/113_force_blunt_sheet.png` (antes e depois, Repulsão, Puxão, Arremesso e Fratura).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 64.1 | Levar uma Repulsão (Guardião ou Bastião como rival) | O corpo é levado para trás com braços e lâmina ficando para trás; o rolamento vem depois do empurrão |
| 64.2 | Levar um Puxão (Sombra como rival) | O corpo vai para a frente, braços estendidos para quem puxa |
| 64.3 | Levar pedras do Arremesso | O tronco dobra para a frente e recupera pesado |
| 64.4 | Levar uma Fratura | Os joelhos cedem por baixo |
| 64.5 | Golpes de lâmina e choque | Iguais aos de antes |
| 64.6 | Aprovar, pedir ajuste ou recusar | Observação: o corpo desenhado usa os quadros de ataque, os mais próximos dessas poses |

## 65. Controle: frio, preso, mente e dreno (task 114, 24/11/2026)

Folha: `build/inspect/114_control_sheet.png` (antes e depois, Truque Mental, Dreno, Congelar, Estrangular).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 65.1 | Ser congelado (Brasa como rival) | Igual a antes: pose travada e tremor de esforço; com efeitos reduzidos, tremor menor |
| 65.2 | Ser estrangulado (Sombra como rival) | Igual a antes |
| 65.3 | Levar o Truque Mental | Cabeça e tronco balançam devagar enquanto durar; mão na cabeça no começo, se estiver livre; a lâmina segue onde estava |
| 65.4 | Ser drenado | Os ombros caem aos poucos enquanto o rival canaliza e voltam depois |
| 65.5 | Extração da Singularidade (Soberano) | O corpo fica suspenso e encolhido, não congelado; o efeito e o som de gelo ainda aparecem (pendência registrada) |
| 65.6 | Aprovar, pedir ajuste ou recusar | |

## 66. Disparo e projéteis (task 115, 24/11/2026)

Folha: `build/inspect/115_bolt_sheet.png` (antes e depois, disparo do Lince e lâmina arremessada do Guardião).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 66.1 | Levar o Tiro de guarda do Lince ou um disparo da Corsária | O ombro atingido torce, a mão livre vai ao ponto, o corpo não é jogado para trás e a lâmina fica na guarda |
| 66.2 | Levar a lâmina arremessada do Guardião | O tranco de lâmina de sempre |
| 66.3 | Aprovar, pedir ajuste ou recusar | |

## 67. Reação por família e por personagem (task 116, 25/11/2026)

Folha: `build/inspect/116_family_sheet.png` (antes e depois; um personagem por família e as três identidades; golpe forte, Tempestade, Repulsão e pedra do Arremesso).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 67.1 | Bastião ou Forja levando Raio ou Tempestade | Trava agachado; o tremor é mais lento e mais largo que o do Guardião |
| 67.2 | Bastião ou Forja levando Repulsão e pedras | Inclina metade, base larga; na pedra encolhe em vez de dobrar inteiro |
| 67.3 | Garça e Vespa levando Repulsão | O corpo gira de lado (meia-volta) enquanto é levado; a da Garça vai mais longe |
| 67.4 | Sombra levando Repulsão | Inclina menos que o Guardião, de cabeça baixa; no golpe de lâmina, igual a antes |
| 67.5 | Sombra Desperta levando golpe, Raio e Repulsão | Mesmo jeito da Sombra, com metade do movimento e do tremor; máscara sempre visível |
| 67.6 | Espelho, Haste ou Soberano levando Repulsão | O corpo vai para trás, a lâmina fica na linha da guarda |
| 67.7 | Brasa ou Eco levando Repulsão e pedras | Encolhe e baixa o peso |
| 67.8 | Ceifador levando Repulsão e pedras | O bastão aponta para o chão, como apoio |
| 67.9 | Ancião levando golpe forte | Volta à guarda mais devagar que o Guardião, sem passar do fim do atordoamento |
| 67.10 | Guardião, Corsária e Lince | Iguais a antes |
| 67.11 | Aprovar, pedir ajuste ou recusar | |

## 68. Corpo desenhado nas reações (task 117, 25/11/2026)

Folhas: `build/inspect/117_reaction_sheet.png` (frio, Estrangular, cambaleio e atordoamento, antes e depois, 13 personagens) e `build/inspect/117_choke_sheet.png` (Estrangular com quadros de ataque × de esquiva). Medida: `build/t117_drawn.txt`.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 68.1 | Qualquer personagem levando Congelar | O corpo fica desenhado (traje com sombra e textura) do começo ao fim, sem trocar para o boneco liso |
| 68.2 | Qualquer personagem levando Estrangular | Sobe com o corpo desenhado e as pernas recolhidas; a Garça ainda aparece no boneco liso |
| 68.3 | Quebra de guarda (atordoado) | Corpo desenhado; Haste e Espelho ainda no boneco liso |
| 68.4 | Cambaleio depois de um empurrão | Corpo desenhado na maioria; Garça e Sombra trocam entre os dois |
| 68.5 | Sombra Desperta e Sombra nos quatro casos | Máscara e capuz sempre visíveis |
| 68.6 | Nenhum caso com o corpo desenhado e o boneco ao mesmo tempo | Nunca os dois juntos |
| 68.7 | Decidir a R3 (quadros novos onde o corpo desenhado fica abaixo de 80%) | Ver a recomendação da task 117 |

## 69. Combate em plataformas sem erro com vários inimigos (AT-61, 26/11/2026)

Folhas: `build/inspect/61/sheet_720.png` e `build/inspect/61/sheet_1080.png` (as 6 fases no quadro 600, pilotadas por intenções).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 69.1 | Jogar › Modos especiais › Combate em plataformas › Tutorial | A fase abre e segue jogável; disparos, perigos e explosões aparecem |
| 69.2 | Campo de teste e as quatro fases (Condutos, Telhados, Minas, Forja) | Nenhuma trava nem efeito sumindo com 3 ou 4 inimigos na tela |
| 69.3 | Raio ou Tempestade num inimigo que não seja o primeiro | Arcos elétricos no corpo do inimigo atingido |
| 69.4 | Inimigos com lâmina perto e longe | Zumbido e passos de cada inimigo (antes só o primeiro soava); anotar se a mistura ficar alta (AT-81) |
| 69.5 | Um duelo comum com Raio e Tempestade | Igual ao de antes |
| 69.6 | Batida de plataforma do capítulo 5 da Saga | Abre sem erro (conferir depois da AT-62) |

## 70. Saga do começo, sem cair na História (AT-62, 26/11/2026)

**Antes de jogar:** a campanha da História foi sobrescrita em 26/11/2026 às 15:19 pelo defeito da Saga (o `progress.cfg` ficou com uma campanha nova, sem encontros vencidos) e não há cópia na pasta do jogo. Se você tiver um backup próprio do `progress.cfg`, restaure antes de jogar. A partir desta versão, criar uma campanha nova da História guarda a anterior na chave `campaign_previous` do `progress.cfg`.

Folhas: `build/inspect/62/sheet_blade.png` (Aurora, lâmina) e `build/inspect/62/sheet_armed.png` (Eclipse, pistola).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 70.1 | Jogar › História › Saga › Nova Saga › criar o protagonista | Abre os atributos da Saga; ao sair, volta ao hub da Saga (não ao hub da História) |
| 70.2 | Hub › Poderes, Arsenal, Hangar e Oficina, e voltar de cada um | Sempre volta ao hub da Saga; créditos e compras ficam na Saga |
| 70.3 | Continuar Saga › diálogo de abertura | Ao terminar, vai para a próxima batida da Saga (não abre um duelo da História) |
| 70.4 | Resgate, defesa, voo, plataforma, portão e caçada | Cada resultado volta ao hub da Saga com "Batida concluída" (ou "Tentar de novo" na derrota) |
| 70.5 | Escolha final do capítulo | "Capítulo concluído" no hub da Saga |
| 70.6 | Sair da Saga pelo hub e abrir a História | A campanha da História não mudou |
| 70.7 | Sair da Saga e voltar | Continua do ponto em que parou (`saga.cfg`) |

## 71. Corpo colorido depois do corte da cabeça (AT-63, 26/11/2026)

Folha: `build/inspect/63/sheet_63.png` (replay Vespa × Vespa e galeria, antes e depois).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 71.1 | Opções › replay do golpe final ligado; Vespa contra Vespa, vencer com o forte (tesoura, decapita) | No replay a Vespa derrotada aparece com o traje colorido, não preta |
| 71.2 | Galeria › Execuções › Duas lâminas (ou outra que corta a cabeça), com repetição ligada | Depois de cada execução a Sombra volta em guarda com as cores normais |
| 71.3 | Após o corte, o golpe que acende (flash) e o carvão nas finalizações de fogo | Continuam aparecendo no corpo decapitado |

## 72. Mão livre no choque (AT-64, 26/11/2026; portão G-8)

Folha: `build/inspect/64_shock_sheet.png` (18 personagens no Raio forte, antes e depois). Medida tick a tick: `build/t64/analysis_v4.txt`.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 72.1 | Raio (nível 1 e 4) em qualquer lutador | A mão livre fica junto ao quadril, tensa, com os dedos esticados; nunca jogada para trás na horizontal |
| 72.2 | Tempestade na Vespa | A segunda lâmina acompanha a mão e fica ao lado do corpo |
| 72.3 | Raio no Bastião ou na Forja | Choque agachado, tremor lento, mão junto ao quadril |
| 72.4 | Raio na Sombra Desperta | O gesto reduzido continua legível |

## 73. Ceifador com cabelo curto em todos os estados (AT-65, 26/11/2026; portão G-9)

Folhas: `build/inspect/65_reaper_sheet.png` (rig antes e depois nos estados em que ele aparece) e `build/inspect/65_sentinela_frames.png` (os 12 quadros no traje Sentinela, antes e depois).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 73.1 | Duelo contra o Ceifador até o K.O. | Morto no chão, ele mantém o cabelo curto e escuro (não fica careca) |
| 73.2 | Estrangular no Ceifador | Preso no ar, com o cabelo curto |
| 73.3 | Golpe que corta a perna do Ceifador | Com a perna cortada, a cabeça continua com o cabelo |
| 73.4 | Traje Sentinela, andar, atacar e defender | O cabelo tem a mesma cor em todos os movimentos |
| 73.5 | Repulsão e empurrão no Ceifador | Nenhuma troca entre careca e cabelo durante a reação |

## 74. Árvore completa da Saga (AT-78, 27/11/2026)

Capturas: `build/inspect/78/720/` e `build/inspect/78/1080/` (`saga_aurora`, `saga_eclipse`; `story_*` idênticas às de `build/inspect/78_before/`).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 74.1 | Saga Aurora › Habilidades › Poderes | 13 nós, com Fratura entre Santuário e Telecinese em Massa; nenhum nó ou linha sobreposto |
| 74.2 | Saga Eclipse › Habilidades › Poderes | 14 nós, com Arremesso depois do Dreno e Repulsão Suprema depois da Fratura |
| 74.3 | Comprar Arremesso no Eclipse sem o Dreno | Recusado; depois do Dreno, compra e equipa |
| 74.4 | Rótulos de marco na Saga | "Capítulo 3" e "Capítulo 6" |
| 74.5 | História › Habilidades nos dois caminhos | 12 nós, a mesma tela de antes |

## 75. Efeitos e som no Combate em plataformas (AT-81, 27/11/2026)

Gravação: `build/inspect/81/full_720/`, `full_1080/` e `reduced_720/` (quadros da Passagem da Forja com 4 inimigos, piloto por intenções; `frames.log` com tremor, zoom e clarão por quadro). Folha `build/inspect/81/81_sheet.png`.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 75.1 | Andar e pousar perto dos inimigos | Poeira e pegadas no chão, como no duelo |
| 75.2 | Receber ou bloquear um golpe forte | A câmera treme e aproxima um pouco; volta sozinha |
| 75.3 | Parry perfeito | Clarão curto na tela; com Efeitos reduzidos, sem clarão e com tremor menor |
| 75.4 | Controle conectado, golpe forte | Vibração (se a opção estiver ligada) |
| 75.5 | Seção com muitos inimigos | Zumbido e passos só dos mais próximos; o som não satura |

## 76. Motor das fases longas (AT-79, 27/11/2026)

As fases do menu ainda têm uma seção cada (as fases longas entram nas AT-82 a AT-84). Capturas: `build/inspect/79/`.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 76.1 | Abrir qualquer fase do menu | Cartão de objetivo no alto ao centro com o nome da fase e "Alcance a saída"; vida, Vigor e Fluxo continuam no canto |
| 76.2 | Jogar Condutos, Minas, Telhados e Forja | Mesma rota, inimigos e chefes de antes |
| 76.3 | Chegar ao mini-chefe | O cartão passa a "Vença {nome}" e a barra do chefe aparece |
| 76.4 | F3 | Linha extra com seção, objetivo, dispositivos e eventos descartados; marcas de início de seção no cenário |

## 77. Inimigos novos do Combate em plataformas (AT-80, 27/11/2026)

Folhas: `build/inspect/80/720/` e `1080/` (preparação, ataque e reação de cada um). Os inimigos novos entram nas fases nas AT-82 a AT-84.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 77.1 | Atirador de precisão | Linha de mira vermelha antes do disparo, mais forte no fim da carga; parry no tempo devolve o disparo |
| 77.2 | Granadeiro | Marca no chão antes da queda; ficar na marca fere, pular por cima escapa |
| 77.3 | Acrobata | Pula entre os pontos marcados e golpeia do alto; guarda ou esquiva no pouso |
| 77.4 | Adepto | Preparação do poder antes do efeito; um golpe na preparação interrompe |
| 77.5 | Fases do menu | Guardas andam pela área e voltam; atirador recua quando o jogador chega perto; torre fica parada |

## 78. Condutos do Refino e Minas Cruzadas longas (AT-82, 27/11/2026)

Capturas por seção: `build/inspect/82/`. Duração estimada de uma primeira jogada: 3,5 a 4,5 min por fase (piloto de 36 a 117 s × 3,5–4,5).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 78.1 | Condutos, seção 2 | Cartão "Gire as três válvulas da ponte" com progresso; a terceira válvula forma a ponte de vapor; não dá para seguir antes |
| 78.2 | Condutos, hangar | A seção fecha; depois do escudo e do pesado entram dois de lâmina e o adepto |
| 78.3 | Condutos, comporta | Cartão em vermelho com contagem de 45 s; o atirador de precisão no alto; sair a tempo vence |
| 78.4 | Minas, geradores | Os dois geradores aguentam vários golpes; a torre segue fixa |
| 78.5 | Minas, celas e Corsária | Um golpe abre cada cela; depois a câmara fecha com a Corsária (disputa de lâminas vale) |
| 78.6 | Cápsulas | Uma por seção; a cor da lâmina sai com todas |
| 78.7 | Saga, capítulo 5 | A batida do hangar é a fase longa dos Condutos nos dois caminhos |

## 79. Cenas narrativas (AT-76, 27/11/2026)

Cena de teste: `data/cutscenes/cutscene_test.tres` (rota `cutscene`). Capturas `build/inspect/76/{full_720,full_1080,reduced_720}/`.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 79.1 | Abrir a cena de teste | Barras de letterbox entram; três pranchas com legenda embaixo e dica no alto |
| 79.2 | Confirmar e tocar | Avança uma prancha por vez; na última, a cena termina |
| 79.3 | Segurar cancelar | Pula a cena inteira uma vez só |
| 79.4 | Efeitos reduzidos | Nada desliza; só fade entre pranchas |

## 80. Caçadas da Saga: Brasa e Garça (AT-87, 27/11/2026)

Capturas das fases: `build/inspect/87/<caçada>_<720|1080>/`. As caçadas entram no capítulo 7 pela AT-91.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 80.1 | A última defesa (Brasa, Anel Orbital) | Fases a 60% e 30% com faixa de fase; Puxão, Congelar e Raio com a preparação dos poderes; vencer em até 100 s |
| 80.2 | A última dança (Garça, Floresta Lumínica) | Fases a 60% e 30%; Repulsão e Arremesso; vencer em até 120 s |
| 80.3 | Menu Caçada a chefes | As duas não aparecem no menu avulso |

## 81. Telhados Suspensos e Passagem da Forja longos (AT-83, 28/11/2026)

Capturas por seção: `build/inspect/83/`. Duração estimada de uma primeira jogada: Telhados de 5 a 7 min, Forja de 3,6 a 4,9 min (piloto × 3,5–4,5).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 81.1 | Telhados, subida, com um lutador sem pulo na parede (Guardião) | Cada parede tem um degrau tracejado ao pé; dá para subir sem o traço |
| 81.2 | Telhados, antenas | Cartão "Destrua os três emissores"; cada emissor aguenta vários golpes |
| 81.3 | Telhados, ponte de cabos | Cartão "Segure o console de sinal" com barra; o tempo só corre dentro da zona; entram três grupos aos 0, 9 e 18 s |
| 81.4 | Telhados, cápsula da ponte | Descer pela ponte tracejada leva à cápsula embaixo; dá para voltar pulando |
| 81.5 | Telhados, terraço | A Garça luta com a IA do duelo; a seção fecha e a câmera enquadra |
| 81.6 | Forja, plataformas partidas | Cair no magma tira vida e devolve ao checkpoint, sem morte direta |
| 81.7 | Forja, fundição | A segunda alavanca forma a ponte sobre o canal |
| 81.8 | Forja, pátio | A seção fecha; nenhum inimigo sai do pátio; depois do primeiro grupo entram dois de lâmina e um atirador |
| 81.9 | Forja, câmara | A Forja luta com a IA do duelo; vencer abre a saída |

## 82. Convés em Voo (AT-84, 28/11/2026)

Capturas por seção: `build/inspect/84/`. Duração estimada: de 3 a 5,4 min (piloto de 51 a 72 s × 3,5–4,5), abaixo do alvo de 5,5 min da ficha; avaliar no G-11.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 82.1 | Menu do modo | Convés em Voo aparece depois da Passagem da Forja e abre |
| 82.2 | Rampa de carga | Contêineres pulam com um salto; a cápsula fica atrás do primeiro |
| 82.3 | Torres do convés | Duas torres com vida; a torre armada fica num patamar e o atirador de precisão mira do alto |
| 82.4 | Mastro | Degraus tracejados dos dois lados; a cápsula fica no topo |
| 82.5 | Ponte de comando | Cada terminal abre um segmento do portão, de baixo para cima; o escudo guarda o portão |
| 82.6 | Controle do portão | A Lince luta com a IA do duelo; vencer abre a saída |
| 82.7 | Save antigo | Um `side_action.cfg` de antes abre com as outras fases como estavam e o Convés novo |

## 83. Menus do Combate em plataformas (AT-85, 28/11/2026)

Capturas: `build/inspect/85/` (1080p e 720p, efeitos completos e reduzidos, PT e EN).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 83.1 | Jogar › Modos especiais › Combate em plataformas | Cabeçalho com fases concluídas e cores; lista com Tutorial e as cinco fases, cada uma com estado, cápsulas `n/total` e melhor tempo ou "Nova" |
| 83.2 | Percorrer as fases | Prévia da arena com o traçado; objetivos numerados; chips de inimigo; mini-chefe com retrato nas fases que têm um |
| 83.3 | Lutador e Cor da lâmina com ← → (e com toque nas setas) | O lutador troca, com retrato e poderes; a cor mostra a amostra; sem cor liberada, a fase em foco diz "Libera: todas as cápsulas de …" |
| 83.4 | Pausar numa fase longa | "Seção n de m" e o objetivo atual; Continuar, Reiniciar fase, Fases |
| 83.5 | Concluir uma fase | Tempo, dano, cápsulas por seção, objetivos feitos e a comparação com o melhor tempo; "Próxima" quando houver |
| 83.6 | Perder na fuga dos Condutos | Motivo em vermelho: "O tempo da fuga acabou"; objetivos pendentes marcados |
| 83.7 | Pegar parte das cápsulas numa vitória e o resto em outra | A contagem soma; a cor sai quando todas foram pegas |
| 83.8 | Dentro da Saga (capítulo 5, hangar) | A pausa mostra só Continuar e Voltar |

## 84. Menus da Saga e tutorial (AT-88, 28/11/2026)

Capturas: `build/inspect/88/` (1080p, 720p e efeitos reduzidos; PT e EN; os dois caminhos). Roteiro pela interface, de Nova Saga até o fim do capítulo 5.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 84.1 | Jogar › História › Saga | Hub com o mapa dos 9 capítulos, todos bloqueados com o motivo, e o cartão da Saga; Tutorial da Saga é a primeira entrada |
| 84.2 | Tutorial da Saga | O hub do tutorial explica o mapa e o cartão; "Ver a próxima batida" mostra modo, vitória e recompensa; "Equipamento (opcional)" abre o Arsenal e volta ao tutorial |
| 84.3 | Iniciar batida no tutorial e vencer o duelo de treino | Resultado com "Próxima batida"; depois, "Tutorial concluído" e volta ao hub; nenhum save muda; de 2 a 4 minutos |
| 84.4 | Nova Saga | A criação diz "NOVA SAGA"; ao terminar, abre Atributos; Esc volta ao Equipamento |
| 84.5 | No hub, ← e → na linha Continuar Saga | O cartão mostra as outras batidas do capítulo: as feitas como concluídas, as futuras como bloqueadas |
| 84.6 | Continuar Saga em cada batida do capítulo 1 até o fim do capítulo 5 | Cada briefing mostra o modo certo, a vitória e o equipamento; cada batida abre seu modo e volta ao resultado ou ao briefing da Saga |
| 84.7 | Perder uma batida | O resultado mostra o motivo em vermelho, "Tentar de novo" e Equipamento |
| 84.8 | Escolha do capítulo 3 | Cada opção mostra a consequência ao ganhar foco; depois, o capítulo 5 traz a fala que depende dela |
| 84.9 | Equipamento | Atributos, Poderes, Arsenal e Hangar com resumo; cada um volta ao Equipamento |
| 84.10 | Nova Saga com uma Saga em andamento | A linha vira "Confirmar nova Saga" e o cartão avisa que a atual será substituída |
| 84.11 | Caminho Eclipse | Números do mapa e destaque no tom do Eclipse, sem mudar o significado |

## 85. Saga: capítulos 1 e 2 (AT-89, 28/11/2026)

Capturas dos briefings: `build/inspect/89/` (720p, PT e EN, Aurora e Eclipse).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 85.1 | Nova Saga em Aurora, Continuar | Capítulo 1: a cena da intro passa direto (pranchas na AT-93); conversa de ordens |
| 85.2 | Duelo de prova | Guardião na Plataforma de Refino; o briefing oferece o tutorial de duelo na primeira vez; perder mostra o motivo e "Tentar de novo" |
| 85.3 | Vencer o duelo | 3 pontos de habilidade (uma vez por capítulo); conversa do rastro; fim do capítulo com os pontos de atributo |
| 85.4 | Capítulo 2: resgate | Operação com o visual dos aliados da Aurora; dá para vencer só com a lâmina e também com a pistola do Arsenal |
| 85.5 | Escolta da evacuação | Missão de naves; vencer leva à conversa do manifesto |
| 85.6 | Repetir 85.1 a 85.5 em Eclipse | Ceifador nas Salinas de Vidro; agentes do Eclipse no resgate |
| 85.7 | Save da História | O `progress.cfg` da História não muda |

## 86. Saga: capítulos 3 e 4 (AT-90, 28/11/2026)

Capturas dos briefings: `build/inspect/90/` (720p, PT e EN, Aurora e Eclipse).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 86.1 | Capítulo 3, "Pelo Telhado Neon" | Telhados com 3 seções (subida, antenas, ponte de cabos); a fase termina na saída depois do console, sem a Garça |
| 86.2 | "A guarda do manifesto" | Duelo no terraço do Telhado Neon contra a Vespa (Aurora) ou a Garça (Eclipse) |
| 86.3 | "As rotas do manifesto" | Cada opção mostra a consequência ao ganhar foco; ao fim do capítulo, o marco dá pontos de habilidade e abre um espaço de poder |
| 86.4 | Capítulo 4, "Os retransmissores" | Incursão com título e briefing da Saga; o mapa ainda é o da missão base (visual da Mina pendente) |
| 86.5 | "O comboio" | Missão de naves concluída leva à conversa do próximo comboio |
| 86.6 | Capítulo 5, primeira conversa | Com "Dividir as rotas", as equipes já marcaram a saída; com "Lacrar", o Ancião (ou a Sombra Desperta) definiu a ordem |

## 87. Saga: capítulos 6 e 7 (AT-91, 29/11/2026)

Capturas dos briefings: `build/inspect/91/` (720p e 1080p, PT e EN, Aurora e Eclipse).

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 87.1 | Capítulo 6, "A mesma linha" | Com "Dividir as rotas" no capítulo 3, a Eco (ou o Ceifador) diz que as equipes pediram para ficar; com "Lacrar", que o Ancião (ou a Sombra Desperta) quer a linha sob comando |
| 87.2 | "A equipe de manutenção" | Incursão `ally_corridor` com o visual da facção; termina só com a lâmina e também com blaster |
| 87.3 | "A linha civil" | As duas opções mostram a consequência; ao fim do capítulo, o marco dá pontos de habilidade e abre um espaço de poder |
| 87.4 | Capítulo 7, "As defesas do cruzador" | Naves `tide_iron`: os pontos fracos abrem e a missão conclui |
| 87.5 | "O convés", cartão do hub | O briefing termina com "A equipe de manutenção abriu a escotilha de serviço para você." (vigia conjunta) ou "O comando trancou a escotilha de serviço. Use a rampa de carga." (comando) |
| 87.6 | "O convés", fase | É o Convés real (rampa, torres, mastro, ponte de comando, Lince), não a Forja; morrer volta ao último checkpoint |
| 87.7 | "A última defesa" | Caçada da Brasa no Anel Orbital (Aurora) ou da Garça na Floresta Lumínica (Eclipse), com a condição de tempo no cartão |
| 87.8 | "O chamado ao Anel" / "A ordem de seguir" | A fala do meio muda com a lista pública ou sigilosa do capítulo 5 |

## 88. Saga: capítulos 8 e 9, finais e campanha completa (AT-92, 29/11/2026)

Capturas: `build/inspect/92/full_720` e `full_1080` (hub no capítulo 9, briefings dos capítulos 8 e 9, escolha com a opção das equipes bloqueada, os finais e o hub da Saga concluída; PT e EN; Aurora e Eclipse). O piloto percorre a campanha inteira por caminho em cerca de 35 minutos de jogo simulado.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 88.1 | Capítulo 8, "A proposta" / "A interceptação" | Conversa com o Soberano no Anel Orbital (Aurora) ou com o Ancião na Floresta Lumínica (Eclipse) |
| 88.2 | Duelo do capítulo 8 | Soberano no Anel Orbital ou Ancião na Floresta Lumínica, com o tema de chefe atual |
| 88.3 | "O Predestinado …" | A fala do meio muda com a lista pública ou sigilosa (Aurora) |
| 88.4 | Capítulo 9, duelo | Predestinado do Eclipse (Aurora) ou da Aurora (Eclipse) no Santuário Alagado |
| 88.5 | "Quem responde pelo …" | Com rotas divididas e vigia conjunta, a Eco (ou o Ceifador) diz que as equipes podem cuidar disto; senão, diz o que faltou |
| 88.6 | "O destino da vitória" | "Confiar às equipes" só fica disponível com rotas divididas no capítulo 3 e vigia conjunta no 6; bloqueada, mostra o que exige e não avança |
| 88.7 | Epílogo | Toca o final certo (Anel em Guarda, Anel Aberto, Selo do Eclipse ou Clareira Livre), com a linha de testemunho conforme a lista do capítulo 5 |
| 88.8 | Hub depois do final | Cabeçalho "Saga concluída", cartão com o título do final e as quatro escolhas feitas; "Nova Saga" começa outra campanha |
| 88.9 | Campanha completa | Do capítulo 1 ao 9 em cada caminho, sem desvio para a História e sem tocar no save da História |
| 88.10 | Caçada do capítulo 5 no Eclipse | Bastião com Fluxo 8 e condição de aparar três fortes: conferir se a dificuldade está boa para uma pessoa (a IA do duelo vence cerca de 4 em 12 e não cumpre a condição) |

## 89. Reações com quadros novos (EM-119, 30/11/2026)

Folhas: `build/inspect/119_frames/sheet.png` (manequim, quadro novo e guarda dos 22) e `build/inspect/119_frames/ev_before_after.png` (meio da reação, antes e depois). Use o duelo contra a CPU ou a Exibição, com F3 ligado para ver a categoria do quadro.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 89.1 | Repulsão recebida (Guardião, Ancião, Predestinado, Coldre, Soberano, Eco, Brasa, Vespa, Ceifador, Corsária, Lince, Espelho, Haste, Garça) | O corpo desenhado é levado para trás, pés deslizando, sem virar manequim no meio; categoria `pushed` no F3 |
| 89.2 | Puxão recebido (Bastião, Forja, Sombra, Espelho) | Corpo arrastado para a frente, pés resistindo; categoria `pulled` |
| 89.3 | Estrangular na Garça | Erguida do chão, mãos no pescoço, pernas soltas; categoria `held` |
| 89.4 | Cambaleio da Garça | Desequilibrada para trás, um pé fora do chão; categoria `shoved` |
| 89.5 | Quebra de guarda do Espelho e do Haste | Guarda aberta, braços para cima e para fora, joelhos cedendo; categoria `broken` |
| 89.6 | Em todos | Nenhum corpo duplicado; capuz e máscara sempre visíveis; a pose volta à guarda sem estalo quando o lutador recupera o controle |
| 89.7 | Personagens sem quadro novo na mesma reação | Igual a antes (a categoria anterior é a reserva) |

## 90. Dois jogadores no teclado numérico e espaço entre os lutadores (30/11/2026)

Pedidos do autor depois da feira. Medida (IA contra IA, 1.200 ticks, capturas `build/inspect/spacing_live/` contra `build/inspect/119_after_b*/`): tempo com os centros a menos de 70 u caiu de 11–26% para 1–4%, e a menos de 50 u de 3–17% para 0–0,4%.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 90.1 | Duelo de 2 jogadores, J2 | Setas andam, pulam e evadem; `Num 1` rápido, `Num 2` forte, `Num 3` guarda, `Num 4` poder, `Num 5` habilidade, `Num 0` (ou `Shift` direito) esquiva, `Num -` pausa |
| 90.2 | Duelo de 2 jogadores, J1 | WASD, `F G H`, `T`, `R`, `Shift` esquerdo, como antes; nenhuma tecla do J1 mexe no J2 |
| 90.3 | Pausa e lista de golpes durante o duelo de 2 jogadores | As teclas do J2 aparecem como "Num 1", "Num -" etc. |
| 90.4 | Andar contra o adversário | O lutador para a uma pequena distância, sem encostar o corpo; a distância se mantém sem tranco quando os dois andam um contra o outro |
| 90.5 | Golpes de perto (rápido, forte, empurrão) | Todos continuam alcançando o adversário parado na distância mínima |
| 90.6 | Frente + esquiva perto do adversário (giro) | O lutador gira por ele e pousa do outro lado já na distância mínima, sem ser empurrado depois |
| 90.7 | Pulo perto do adversário | No ar os corpos podem chegar mais perto; ao pousar, o afastamento é suave |
| 90.8 | Lição guiada da esquiva, passo do giro | Se o boneco estiver encurralado, ele gira por cima do jogador e sai do canto antes de começar os golpes fortes |

## 91. Traje sem capuz desenhado (AT-57, 30/11/2026)

Folhas: `build/inspect/57_sheet/c1_before_after.png` (guarda, andar, ataque, defesa e esquiva; peças × quadros) e `heads_zoom.png` (gola, lenço e meia-máscara). No `ghost`, o traje 1 dos cinco passou de 0% para 87% de corpo desenhado, sem duplicação.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 91.1 | Seleção: Sombra, Espelho, Brasa, Eco e Soberano no segundo visual | O corpo é o desenhado sem capuz, com dobras de tecido, e não o boneco de peças |
| 91.2 | Duelo com esse visual | Guarda, andar, golpes, defesa, esquiva e pulo desenhados; gola e lenço (ou a meia-máscara do Soberano) no lugar |
| 91.3 | Primeiro e terceiro visuais dos cinco | Iguais a antes |
| 91.4 | Reações recebidas com o segundo visual | Corpo desenhado nas poses de reserva; sem capuz voltando |

## 92. Casacos v2 do Lince e do Ancião (AT-98, 30/11/2026)

Folha: `build/inspect/98_sheet/v1_v2.png` (guarda, andar, ataques, defesa e esquiva; v1 × v2). Rostos: `build/inspect/98_faces.png`. Cobertura no `ghost` igual (86% e 87%), sem duplicação.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 92.1 | Lince em duelo | Casaco com dobras verticais, sem faixas diagonais; olho escuro no rosto em todas as poses |
| 92.2 | Ancião em duelo | Manto sem faixas diagonais; barba e cabelo como antes; olho no rosto |
| 92.3 | Repulsão recebida pelos dois | O quadro `pushed` da EM-119 continua aparecendo |

## 93. Predestinado Eclipse desenhado (AT-99, 30/11/2026)

Folhas: `build/inspect/99_sheet/eclipse.png` (Predestinado, Eclipse antes e depois) e `eyes_zoom.png` (olho brilhante). No `ghost`, a variante foi de 0% para 87% de corpo desenhado.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 93.1 | Seleção ou História com o Predestinado do Eclipse | Corpo desenhado, a mesma pessoa do Predestinado da Aurora, com o acabamento vermelho da variante |
| 93.2 | Duelo | Olho brilhante em todas as poses; guarda, andar, golpes, defesa e esquiva desenhados |
| 93.3 | Capítulo 9 da Saga no caminho Aurora | O Predestinado do Eclipse aparece desenhado no Santuário Alagado |

## 94. Retrato em camadas do protagonista (AT-94, 30/11/2026)

Capturas: `build/inspect/94/full_720` e `full_1080` (hub da Saga com 8 aparências, equipamento e criação nos passos traje, cabelo e barba); recorte dos 8 retratos em `build/inspect/94/hub_portraits_1080.png`.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 94.1 | Hub da Saga | Retrato emoldurado do protagonista ao lado do nome, na cor do caminho, com a aparência criada; nada do retrato do personagem-base do estilo |
| 94.2 | Briefing, resultado e equipamento da Saga | O mesmo retrato |
| 94.3 | Criação (Saga e História), passos de traje, cabelo, barba, cor do cabelo e pele | O retrato muda com a opção em foco, junto com a prévia viva |
| 94.4 | Traje com capuz | O capuz esconde o cabelo; com máscara, a barba some |
| 94.5 | Efeitos reduzidos ligados | O retrato fica parado (sem respiração nem brilho) |

## 95. Intro da Saga por caminho (AT-93, 30/11/2026)

Capturas: `build/inspect/93b/<caminho>_<full|reduced>_<720|1080>/` (início, meio e fim de cada prancha); letreiros em `build/inspect/93b/title_cards.png`.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 95.1 | Nova Saga → criação → atributos → sair | A intro do caminho escolhido começa sozinha |
| 95.2 | Assistir a intro inteira | Seis pranchas com paralaxe e câmera suave, legenda de cada uma; a última é o letreiro "Saga · Caminho da Aurora" (ou do Eclipse), grande no centro; ao fim, abre a primeira conversa do capítulo 1 |
| 95.3 | Confirmar e segurar cancelar durante a intro | Confirmar adianta uma prancha; segurar pula a intro e vai para a conversa, uma vez só |
| 95.4 | Efeitos reduzidos | Pranchas sem movimento de câmera |
| 95.5 | Fechar o jogo no meio da intro e voltar | A intro recomeça do início |

## 96. Música por modo e fase (AT-97, 03/12/2026)

Escuta com fones e volumes padrão (Música 8, Efeitos 10). Calibração em `tools/audio/music/combat_level.json`.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 96.1 | Duelo rápido no Refino, na Mina e no Cume | Cada arena com o próprio tema, sem transposição; golpes, acertos e bloqueios sempre à frente da música; a cada impacto a música recua um instante e volta sem "bombear" |
| 96.2 | Arcade até um chefe (Sombra Desperta, Soberano, Ancião ou Predestinado) | Tema do chefe; ao despertar, entra a camada de clímax sem cobrir os golpes |
| 96.3 | Fim do duelo | Vitória ou derrota no volume normal, mais alto que a música da luta |
| 96.4 | Combate em plataformas: Condutos do Refino, Minas Cruzadas, Telhados Suspensos, Passagem da Forja e Convés | Faixa própria de cada fase; travessia só com a base; encontros e pressão abrem percussão e tensão; inimigos fracos não abrem a música; ambiência da arena contínua |
| 96.5 | Entrar na seção de chefe de uma fase longa | Golpe de metais e tímpano uma vez e camada de chefe; a vida do chefe abre a música |
| 96.6 | Terminar e abandonar uma fase | Vinheta de vitória ou derrota com o resumo aberto; ao sair, a música para e o menu volta à faixa de menu |
| 96.7 | Operações: uma missão de Infiltração e uma de Incursão | Infiltração furtiva → alerta (percussão) → alarme (tensão); Incursão com a faixa própria; o treino com a base da Incursão |
| 96.8 | Naves: uma missão comum e a do chefe | Faixa de Naves; a música abre conforme o casco cai; na missão do chefe começa mais aberta |
| 96.9 | Caçadas: uma sem chefe e uma com chefe | Sem chefe, faixa de Caçada; com chefe, o tema dele |
| 96.10 | Saga: hub nos capítulos 1 e 7, uma escolha, a intro e um final | Tema do hub (com percussão do capítulo 7 em diante); motivo de escolha no briefing da escolha; intro com a música do caminho; epílogo do caminho no final |
| 96.11 | Pausar no meio de qualquer modo | A música pausa e volta do mesmo ponto |

## 97. Camadas desenhadas nas onze arenas (AT-51, segunda etapa, 03/12/2026)

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 97.1 | Duelar em cada arena do rodízio e na Plataforma de Treino, andando de um lado a outro | Estruturas desenhadas emolduram as laterais e o alto (ruínas, cristais, torres, estação, copas, arco de rocha, convés, pagodes, pilares, guindastes); o centro fica livre; o céu, os astros e as cordilheiras continuam com a cor de antes |
| 97.2 | Afastar os lutadores (câmera abre) e pular | Nenhuma estrutura termina numa linha reta no céu; as peças altas continuam para cima |
| 97.3 | Ler lutadores e lâminas | Fundo sempre mais escuro que os lutadores; na Forja de Magma os guindastes ficam recolhidos |
| 97.4 | Névoa baixa | Faixas suaves em degraus atrás dos lutadores, na cor da arena; paradas com efeitos reduzidos |
| 97.5 | Fases do modo de plataformas (Condutos, Minas, Passagem da Forja, Convés, Telhados) | Mesmo fundo desenhado, sem cobrir plataformas nem inimigos |
| 97.6 | Aprovar ou pedir ajuste por arena | Ajuste de brilho por arena é uma linha em `DRAWN_LUMA` (`tools/art/make_backdrops.py`) |

**Resultado (04/12/2026):** aprovado pelo autor, sem ajuste por arena.

## 98. Roteiro do G-11 por modo e pendências sem seção (04/12/2026)

Ordem sugerida, com as seções que já descrevem cada passo:

| Modo | Seções |
| --- | --- |
| Duelo (1 e 2 jogadores, arenas, reações, trajes) | 90 (teclado numérico e distância), 97 (arenas), 89 (reações EM-119), 91, 92 e 93 (folhas da AT-57, 98 e 99) |
| Combate em plataformas | 83 (menus), 78 (Condutos e Minas), 81 (Telhados e Forja), 82 (Convés), 76, 77 e 75 (motor, inimigos, efeitos) |
| Saga | 84 (menus e tutorial), 95 (intro), 94 (retrato), 85, 86, 87 e 88 (capítulos 1 a 9 e finais), 80 (caçadas) |

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 98.1 | Convés em Voo na Web (Chrome, 1280×720 e 1920×1080), seção mais cheia, FPS pelo `F3` | Anotar o FPS. A medição antiga deu 46 contra 95 na Refinaria; abaixo de 60, dizer se incomoda |
| 98.2 | Tempo de uma primeira jogada do Convés | A ficha pede 5,5 min e a estimativa foi de 3 a 5,4 min; dizer se está curto |
| 98.3 | Saga, capítulo 4, Operação "Linha de ruptura" | Hoje usa o visual de Operações sem tileset de mina; dizer se precisa de um tileset próprio, e quem faz |
| 98.4 | Anotar no fim de cada seção | Aprovar ou pedir ajuste; o Claude fecha as tasks com `DONE_` a partir dessas notas |

**Resultado (04/12/2026):** aprovado pelo autor, todas as seções do roteiro (89 a 97). 98.1 e 98.2 aceitos como estão; 98.3: a Linha de ruptura fica sem tileset de mina na 1.2.

## 99. Conferência antes do push da 1.2.0 (AT-55, 04/12/2026)

Build local `dof-4abce5a1` (mesmo jogo do commit da release): `python -m http.server 8804 --directory build/web_leva13` e abrir `http://127.0.0.1:8804`. Capturas em `build/inspect/web_leva13/` (`credits_sheet.png`, `duel_sheet.png`) e `build/inspect/55/sheet.png`.

| Passo | Verificar | Resultado esperado |
| --- | --- | --- |
| 99.1 | Menu principal | "Versão 1.2.0" no canto inferior direito |
| 99.2 | Extras › Créditos, em português e inglês | Criação, arte, música e som, fonte e motor com as licenças; aviso de projeto acadêmico no fim; seu nome escrito como você quer |
| 99.3 | Voltar dos Créditos | Volta a Extras com Créditos em foco |
| 99.4 | `RELEASE_NOTES.md` | Texto da página da release: confere o que a 1.2 traz |
| 99.5 | `README.md` (só no seu disco, sem stage) | Link `?v=1.2.0`, parágrafo da versão, modos novos e teclas do J2; a sua seção do R2-D2 Casemod continua lá |
| 99.6 | OK do push | Libera: `main` avançada até a `1.2`, tag `v1.2.0` e push das duas; o site troca em até 10 min e a release sai com o zip |

