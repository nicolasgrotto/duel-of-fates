# Combate em plataformas / Platform Combat

Antes chamado Ação lateral (tasks 53–54). No código o modo continua `side_*`.

Combate em plataformas é um modo de fases em visão lateral. Os comandos, golpes, Vigor, Fluxo e ritmo de impacto vêm do duelo. A diferença está no percurso, nas alturas, na câmera e na presença de vários inimigos. A entrada é Jogar › Modos especiais › Combate em plataformas. A primeira opção é Tutorial e todas as fases estão disponíveis desde a primeira visita.

## Percurso e alvo

- O personagem anda, esquiva, pula duas vezes, usa dash aéreo, golpes, técnicas, guarda, parry, empurrão e os poderes equipados. O pulo na parede conserva o traço do personagem. Uma fase comum tem rota para personagens sem esse traço.
- Plataformas sólidas bloqueiam os pés, a cabeça e as laterais. Plataformas de mão única sustentam quem vem de cima. Segurar o comando da esquiva de precisão e apertar pulo sobre uma delas atravessa a plataforma. A travessia é sinalizada pela borda da plataforma. Sem rampas nesta versão.
- A frente acompanha o direcional enquanto o corpo está livre. Em repouso ou ao andar em direção ao rival, um inimigo a até 220 u pode orientar a frente. A guarda conserva a direção da entrada. Golpes e técnicas usam a frente no instante de iniciar. A área do golpe define quem recebe contato. Um mesmo golpe pode tocar vários rivais, uma vez por rival.
- O desvio de costas vale no Combate em plataformas. Guarda iniciada na janela de parry devolve o disparo sem virar o corpo. No tempo normal, a linha se inverte. No perfeito, o disparo mira o emissor. Guarda fora da janela permite o acerto pelas costas. A apresentação leva a lâmina atrás do tronco com o corpo virado sobre o ombro e usa a centelha e o som da devolução. Esquiva de precisão mantém a sequência contra disparos de atacantes diferentes.
- O abismo consome vida e devolve o protagonista ao último ponto seguro marcado. Contato com checkpoint restaura a vida, uma vez por tentativa em cada ponto. Sem moeda. Inimigos simples caem com a morte curta, e finalizações cinematográficas ficam para mini-chefes.

## Campo de teste e tutorial

O Campo de teste percorre uma plataforma sólida, uma de mão única, uma parede, dois lutadores simples, um atirador e um abismo com retorno. A câmera segue o protagonista com antecipação horizontal e mantém o ponto de pouso legível. A grade é 640×360 e todo o ambiente respeita a mesma escala do elenco.

O tutorial usa Garça e a própria simulação do modo. Uma ação por etapa, com os comandos atuais. O jogador pratica deslocamento, pulo duplo, queda pela plataforma, pulo na parede, dash aéreo, ataque, guarda, devolução pelas costas, esquiva de precisão, empurrão contra a guarda de escudo e chegada à saída. As etapas são avaliadas pelos movimentos e eventos realizados. A tentativa de treino oferece recuperação para continuar aprendendo e não grava notas, recordes, desbloqueios ou saves.

## Fases e inimigos

| Fase | Percurso | Encontro | Cosmético |
| --- | --- | --- | --- |
| Condutos do Refino / Refinery Conduits | Saltos curtos sobre dutos, plataformas tracejadas e checkpoint antes do segundo abismo | Lutadores de lâmina | Lâmina cobre frio |
| Minas Cruzadas / Crossfire Mine | Trilhos laterais e patamares que permitem chegar às costas de dois atiradores | Atiradores, guarda de escudo e torre | Lâmina cristal |
| Telhados Suspensos / Suspended Rooftops | Uma subida com desvios junto às paredes e aterrissagem no terraço de duelo | Guarda de escudo, pesado e a Garça como mini-chefe | Lâmina neon |
| Passagem da Forja / Forge Passage | Percurso com plataformas interrompidas, checkpoint e seção final fechada durante o confronto | Patrulha mista e a Forja como mini-chefe | Lâmina brasa |
| Convés em Voo / Skyborne Deck | Rampa de carga, torres, mastro com degraus e ponte de comando com o portão em três travas | Torre, atirador de precisão, acrobata, granadeiro, escudo, adepto e a Lince como mini-chefe | Lâmina ouro pálido |

O lutador de lâmina encurta a distância. O atirador aponta o primeiro disparo antes de liberar a rajada. A torre acopla a arma ao posto e dispara sem perseguir. O guarda de escudo mantém a guarda de frente. Use empurrão ou passe por cima para abrir a defesa. O pesado arma um forte lento. Poses e avisos de preparação vêm do golpe real. Os cinco inimigos têm bases distintas do elenco e placas de armadura originais de perfil, na grade do jogo.

Mini-chefes usam um lutador do elenco com IA do duelo. A seção fecha ao iniciar o confronto e a câmera enquadra o trecho. Valem ferimentos, choque, disputa, pressão e finalizações do duelo. A vitória abre a seção e o jogador segue até a saída. As fases de travessia têm uma rota de saltos comuns para qualquer lutador. O pulo na parede melhora o percurso de quem tem o traço.

Escolha qualquer lutador jogável do elenco. Poderes vêm ligados com o conjunto do próprio lutador. O resultado informa tempo de simulação, dano acumulado e coleta na tentativa. Cada trecho tem uma cápsula escondida. Concluir a fase com ela desbloqueia uma cor de lâmina selecionável no modo. O menor tempo e as cores coletadas ficam no save do Combate em plataformas, com registros vazios quando ele ainda não existe. A versão embutida recebe personagem e conjunto explícitos e devolve o resultado à campanha que a chamou.

## Fases longas (AT-69; G-2 aprovado pelo autor em 27/11/2026)

As fases atuais acabam cedo demais. Esta seção define como elas ganham duração com objetivos, seções e encontros diferentes, sem inflar vida de inimigo nem repetir ondas (DESIGN.md, Atualização 1.1). O autor aprovou a proposta inteira em 27/11/2026 (G-2). O motor muda na AT-79, os inimigos na AT-80 e as fases nas AT-82 a AT-84.

### Medida das fases atuais (27/11/2026)

Piloto por intenções (`SideRoutePilot`, o mesmo do teste de travessia), mini-chefe com a IA do duelo, 60 ticks por segundo. O piloto anda sem parar e ataca sem hesitar. Uma primeira jogada cuidadosa de uma pessoa deve levar de 3 a 4 vezes o tempo dele (estimativa a conferir no playtest da AT-82).

| Fase | Largura | Inimigos | Garça (piloto) | Guardião | Bastião | Observação |
| --- | --- | --- | --- | --- | --- | --- |
| Campo de teste | 3.600 u | 3 | 15,5 s | 15,6 s | parado na parede | sem rota sem pulo na parede |
| Condutos do Refino | 3.280 u | 2 | 12,7 s | 13,9 s | 7 quedas, derrota | dois encontros em 13 s |
| Minas Cruzadas | 3.200 u | 4 | 31,4 s | 32,1 s | derrota | a fase mais disputada |
| Telhados Suspensos | 3.500 u | 2 + Garça | 40,7 s | preso na subida | preso na subida | chefe aos 32 s; 18 de 108 de vida no fim |
| Passagem da Forja | 3.600 u | 3 + Forja | 18,9 s | derrota no chefe | 7 quedas, derrota | chefe aos 12 s |

Conclusões:
- Uma primeira jogada humana fica entre 1 e 2,5 minutos por fase. O alvo é de 4 a 7.
- Só Garça e Ancião têm pulo na parede. Nos Telhados o piloto não sobe sem o traço, e no Campo de teste o Bastião para na parede. A regra "uma rota de saltos comuns para qualquer lutador" precisa de verificação por personagem em cada ficha nova.
- Os encontros acontecem em sequência curta, sem objetivo além da saída. A duração tem de vir de seções com tarefas diferentes, não de mais inimigos.

### Orçamento de atores (medido em 27/11/2026)

Bancada descartável (`build/leva2cap/side_bench.tscn`): a tela real do modo na Passagem da Forja com N inimigos ativos perto do protagonista, sem vsync, GT 730, 1280×720.

| Inimigos ativos | FPS médio | Quadro pior | Simulação por tick (headless) |
| --- | --- | --- | --- |
| 3 | 80,0 | 20,9 ms | 0,49 ms |
| 6 | 56,6 | 36,3 ms | 1,04 ms |
| 8 | 52,4 | 27,5 ms | 1,36 ms |
| 11 | 42,4 | 33,2 ms | 1,75 ms |

A simulação custa cerca de 0,16 ms por ator por tick. O peso está na apresentação, cerca de 1,5 ms por ator por quadro (rig, corpo desenhado, luz da lâmina). Proposta:
- **No máximo 5 inimigos ativos ao mesmo tempo por seção**, 4 quando houver atirador de precisão ou granadeiro (projéteis e marcas a mais). Mini-chefe conta como 2.
- O total da fase pode passar disso, porque cada seção ativa só os seus inimigos (motor, AT-79). Inimigo fora da seção ativa não simula nem desenha.
- A Web roda numa thread só. Antes de subir o limite, a AT-79 mede a mesma bancada na build Web. A medida desta task é nativa porque a bancada não entra no pacote exportado.

### Catálogo de objetivos

Os objetivos mudam o que fazer, nunca as teclas. Todo dispositivo é acionado com um golpe da lâmina (qualquer ataque que toque a caixa do dispositivo), com o mesmo contato e som de impacto do duelo. Disparos devolvidos e poderes também valem onde fizer sentido.

| Objetivo | Regra | Termina | Falha |
| --- | --- | --- | --- |
| Alcançar | Chegar à área marcada | Ao tocar a área | — |
| Limpar | A seção fecha nas duas pontas até cair o último inimigo dela | Último inimigo vencido | — |
| Acionar | Alavancas e terminais abrem portas e pontes; contador no cartão | Todos acionados | — |
| Destruir | Geradores, emissores de escudo e torres têm vida própria e preparação visível quando reagem | Todos destruídos | — |
| Resgatar | Um golpe na trava abre a cela; o preso sai sozinho para a saída mais próxima e não pode ser ferido | Todas as celas abertas | — |
| Segurar | Ficar na zona ou no console enquanto entram encontros fixos, cada um com composição diferente; sair da zona pausa o tempo | Tempo cumprido | — |
| Fuga | Alarme com contagem regressiva até a saída da seção | Saída alcançada | Tempo esgotado |
| Mini-chefe | Duelo com a IA do duelo; a seção fecha e a câmera enquadra | Vitória | — |

Escolta fica fora desta versão: o preso resgatado não morre, para que a falha venha só da vida do protagonista e do tempo da fuga.

### Seções, checkpoints e cápsulas

- De 3 a 5 seções por fase, com 60 a 100 s de alvo cada numa primeira jogada cuidadosa.
- Checkpoint no início de cada seção. Ele restaura a vida uma vez por tentativa, como hoje.
- Uma cápsula escondida por seção. A cor da lâmina da fase sai ao concluir a fase com todas as cápsulas coletadas, em uma ou mais tentativas. A coleta parcial fica salva por cápsula quando a fase é concluída (implementado na AT-85: máscara por fase no save do modo).
- Pelo menos um objetivo além de alcançar e um momento-assinatura por fase.
- Até 2 seções de mini-chefe por fase.

### Inimigos novos

Base do elenco com placas originais de perfil, como os cinco atuais, sem traço de personagem reconhecível. Toda preparação vem do golpe ou do poder real.

| Inimigo | Base | Preparação | Ataque | Resposta do jogador | Contra-jogada do inimigo |
| --- | --- | --- | --- | --- | --- |
| Atirador de precisão | Coldre (rifle às costas) | Linha de mira fina e fixa por 1,2 s, que deixa de seguir o alvo nos últimos 0,3 s | Um disparo rápido que atravessa a tela | Parry devolve o disparo; esquiva de precisão no fim da carga; sair da linha | Troca de patamar depois de cada disparo; recua quando o jogador chega a 220 u |
| Granadeiro | Brasa | Braço armado atrás da cabeça por 0,7 s e marca de queda no chão | Projétil em arco que explode na marca, área pequena | Sair da marca. A guarda não devolve o projétil, mas um golpe no ar o rebate de volta | Lança no ponto onde o jogador vai pousar, nunca em quem está no ar |
| Acrobata | Vespa | Agacha antes do salto, com o destino marcado na fase (pontos de salto visíveis) | Golpe aéreo ao cair | Guarda ou esquiva no pouso; acertá-lo no ar o derruba | Alterna pontos de salto; nunca ataca duas vezes no mesmo salto |
| Adepto do Fluxo | Eco | Mão aberta com o brilho do poder, o mesmo da apresentação do duelo | Um poder de tier baixo do conjunto: Repulsão, Puxão ou Congelar | As defesas do duelo para o poder; interromper a preparação com um golpe | Mantém distância; usa o poder só com o jogador no alcance |

Inimigos atuais: o atirador passa a reposicionar e a recuar quando o jogador se aproxima. A torre continua fixa e é a única que não se move. Todo inimigo tem uma patrulha com limites e retorno ao ponto de origem; nenhum fica parado esperando fora do alcance de visão.

### Fichas das fases

Alvos de tempo para uma primeira jogada cuidadosa. "Rota sem traço" é a rota para quem não tem pulo na parede. Ela deve ser verificada com os seis estilos da História e com o piloto em cada personagem jogável.

#### Condutos do Refino / Refinery Conduits

Arena Plataforma de Refino. Saga, capítulo 5: "alcançar a saída do hangar".

| Seção | Objetivo | Encontros (ativos) | Cápsula | Alvo |
| --- | --- | --- | --- | --- |
| 1. Boca dos dutos | Alcançar | 2 de lâmina | Atrás de um duto tracejado, por baixo | 50 s |
| 2. Sala das válvulas | Acionar 3 válvulas que abrem a ponte de vapor | Lâmina, atirador | Em cima da válvula mais alta | 70 s |
| 3. Vão duplo | Alcançar | Granadeiro no outro lado, 2 de lâmina | No duto de baixo, depois da ponte que cede | 60 s |
| 4. Hangar | Limpar (a seção fecha) | Escudo e pesado; depois 2 de lâmina e adepto (dois encontros fixos) | Na passarela do hangar | 70 s |
| 5. Comporta | Fuga, 45 s | Atirador de precisão no alto da comporta | No nicho antes da saída | 45 s |

Momento-assinatura: a ponte de duto cede depois que o jogador passa (seção 3) e a comporta desce durante a fuga. Total: cerca de 5 min. Rota sem traço: degraus de mão única ao lado de cada parede. Mini-chefe: nenhum (fase de entrada).

**Implementada na AT-82** (`tools/side/make_long_levels.py`): 5 seções, 17 inimigos em 8 atores, válvulas que formam a ponte de vapor, hangar fechado com dois encontros (ondas), fuga de 45 s. Encontros acrescentados à ficha para chegar à duração: um atirador no patamar da seção 1, um escudo na sala das válvulas e uma dupla de lâmina na comporta. A ponte que cede ficou só na ficha: o motor não tem plataforma que some (registrado para a AT-84). Os vãos têm 110 u para a rota sem traço.

#### Minas Cruzadas / Crossfire Mine

Arena Mina de Cristal.

| Seção | Objetivo | Encontros (ativos) | Cápsula | Alvo |
| --- | --- | --- | --- | --- |
| 1. Trilhos | Alcançar | 2 atiradores em patamares, escudo | Em cima do vagão parado | 60 s |
| 2. Galeria dos geradores | Destruir 2 geradores que alimentam a torre | Torre, atirador | Na fenda acima do segundo gerador | 80 s |
| 3. Poço | Alcançar, descendo por plataformas de mão única | Granadeiro, 2 de lâmina | No patamar escondido do meio | 60 s |
| 4. Celas dos mineiros | Resgatar 3 presos | Atirador de precisão, escudo, lâmina | Dentro da última cela | 70 s |
| 5. Câmara do cristal | Mini-chefe: Corsária | — | — | 90 s |

Momento-assinatura: a descida do poço sob as granadas. Total: cerca de 6 min. Rota sem traço: escadas de mão única nos patamares dos atiradores.

**Implementada na AT-82**: 5 seções, 12 inimigos em 10 atores, geradores com vida, três celas, câmara da Corsária. A seção 1 separa o escudo dos dois atiradores de patamar (mais lentos e sem recuo, para não cair do patamar): juntos, eles derrubavam o protagonista em 6 s. O poço é horizontal, com patamares; a descida vertical fica para a revisão da fase.

#### Telhados Suspensos / Suspended Rooftops

Arena Telhado Neon. Saga, capítulo 3: "alcançar o posto pelo Telhado Neon".

| Seção | Objetivo | Encontros (ativos) | Cápsula | Alvo |
| --- | --- | --- | --- | --- |
| 1. Subida | Alcançar | Escudo, pesado | No letreiro da segunda parede | 60 s |
| 2. Antenas | Destruir 3 emissores de interferência | Acrobata, atirador | Atrás da antena do meio | 70 s |
| 3. Ponte de cabos | Segurar o console de sinal por 30 s | Três encontros fixos: acrobata; atirador e lâmina; escudo e adepto | Embaixo da ponte, pela plataforma tracejada | 70 s |
| 4. Terraço | Mini-chefe: Garça | — | — | 80 s |

Momento-assinatura: o letreiro apaga por setores enquanto o console segura o sinal (seção 3). Total: cerca de 4,5 min. Rota sem traço: obrigatória nesta ficha, porque hoje o piloto sem pulo na parede não sobe; cada parede da subida ganha degraus de mão única.

**Implementada na AT-83** (`tools/side/make_long_levels.py`): 4 seções, 11 inimigos. A subida tem um degrau de mão única ao pé de cada parede e a cápsula no letreiro acima da segunda. Três emissores com vida nas antenas. Na ponte de cabos, o console aceita o tempo só com o protagonista na zona (30 s), com três ondas fixas aos 0, 9 e 18 s; a cápsula fica embaixo da ponte tracejada. Garça no terraço, com a IA do duelo na dificuldade normal. Acréscimo à ficha: uma lâmina nas antenas. O letreiro que apaga por setores fica para a apresentação (sem peça própria nesta task).

#### Passagem da Forja / Forge Passage

Arena Forja de Magma.

| Seção | Objetivo | Encontros (ativos) | Cápsula | Alvo |
| --- | --- | --- | --- | --- |
| 1. Plataformas partidas | Alcançar | Lâmina, atirador | Sob a primeira plataforma partida | 60 s |
| 2. Fundição | Acionar 2 alavancas que resfriam o canal e formam a ponte | Pesado, granadeiro | No alto da segunda alavanca | 70 s |
| 3. Linha das prensas | Alcançar | Acrobata, 2 de lâmina | Entre duas prensas | 60 s |
| 4. Pátio | Limpar | Escudo, pesado, adepto | No canto do pátio | 70 s |
| 5. Câmara da Forja | Mini-chefe: Forja | — | — | 80 s |

Momento-assinatura: o canal de magma esfria e a ponte se forma enquanto o pesado protege as alavancas. O magma conta como abismo (dano e retorno ao ponto seguro, nunca morte direta). As prensas são cenário, sem dano. Total: cerca de 5,5 min. Rota sem traço: as duas paredes da linha das prensas ganham apoio de mão única.

**Implementada na AT-83**: 5 seções, 15 inimigos. Três vãos de magma nas plataformas partidas; a segunda alavanca forma a ponte sobre o canal de 150 u. Duas prensas de 90 u com apoio de mão única. Pátio fechado com uma segunda onda (2 de lâmina e atirador), acrescentada para a duração. Forja na câmara, com a dificuldade difícil de antes. Correção de motor registrada: inimigos de uma seção com arena fechada ficam presos a ela (o adepto recuava para fora do pátio e travava o objetivo).

#### Convés / Skyborne Deck (fase nova)

Arena Convés em Voo. Saga, capítulo 7: "atravessar o convés e alcançar o controle do portão".

| Seção | Objetivo | Encontros (ativos) | Cápsula | Alvo |
| --- | --- | --- | --- | --- |
| 1. Rampa de carga | Alcançar | 2 de lâmina, atirador | Atrás de um contêiner | 50 s |
| 2. Torres do convés | Destruir 2 torres | Torre, atirador de precisão | No guarda-corpo, pela plataforma tracejada | 70 s |
| 3. Mastro | Alcançar, subindo | Acrobata, granadeiro | No topo do mastro | 60 s |
| 4. Ponte de comando | Acionar 3 travas do portão | Escudo, adepto, lâmina | Atrás do painel da ponte | 70 s |
| 5. Controle do portão | Mini-chefe: Lince | — | — | 80 s |

Momento-assinatura: o portão abre por etapas a cada trava e revela a Lince no controle. Total: cerca de 5,5 min. Rota sem traço: o mastro tem degraus de mão única dos dois lados.

**Implementada na AT-84** (`data/side/levels/skyborne_deck.tres`, id `side_deck`): 5 seções, 12 inimigos, superfície de metal de casco no atlas. As torres do convés são dispositivos com vida, guardados pela torre armada num patamar e por um atirador de precisão. O mastro tem 200 u, com três degraus de mão única de cada lado. Na ponte de comando, três terminais abrem cada um um segmento do portão (três portas empilhadas). A Lince fica no controle, na dificuldade difícil. Cor de lâmina: ouro pálido. Acréscimo à ficha: uma lâmina nas torres. O vento continua só na apresentação.

#### Tutorial e Campo de teste

O tutorial continua com 2 a 4 min e ganha um passo: acionar uma alavanca com um golpe. O Campo de teste segue fora do menu, como bancada.

### Saga

- Telhados no capítulo 3, Condutos no capítulo 5 e Convés no capítulo 7. A Saga chama a fase inteira, e a batida termina na saída da última seção.
- Toda travessia obrigatória da Saga tem rota para os seis estilos da História.
- O capítulo 5 continua idêntico até a AT-82 refazer o piloto (C-15).

### Mudanças de motor para a AT-79

| Mudança | Limite que resolve |
| --- | --- |
| Seções em dados (área, checkpoint, objetivo, encontros, cápsula) e ativação por seção | Todos os inimigos criados no tick 0; 11 no máximo por fase |
| Objetivos pelo gancho `DuelObjective` e o cartão `ObjectiveCard` | Objetivos fixos no código (`side_simulation.gd:350-371`); o HUD mostra só o título |
| Dispositivos (alavanca, terminal, gerador, emissor, cela, zona) com caixa e vida próprias | Abismo como único elemento interativo |
| Lista de mini-chefes por seção | Chefe fixo no índice 1 e uma seção de chefe |
| Índice espacial simples do terreno (grade por coluna) | Varredura linear dos retângulos |
| Aviso (no F3 e no log de teste) ao atingir o limite de eventos e projéteis | Descarte silencioso em 128/48 |
| Lista de fases em dados (um recurso com a ordem do menu) | Lista constante em `SideMode.LEVELS` e teste que exige 4 |
| Retomada do checkpoint também fora da Saga | Retomada só no fluxo externo (`side_mode.gd:57`) |
| Inimigo fora da seção ativa sem simulação nem desenho | Custo da apresentação por ator (orçamento acima) |

A plataforma móvel (elevador) fica fora, salvo aprovação do autor. A descida do poço e o mastro usam plataformas de mão única.

### Pistas de música por seção (para a AT-71 consolidar no AUDIO.md)

| Estado | Intensidade | Quando |
| --- | --- | --- |
| Travessia | baixa | Seções de alcançar sem inimigo ativo |
| Encontro | média | Inimigo ativo; acionar, destruir, resgatar |
| Pressão | alta | Segurar, fuga e seção fechada de limpar |
| Mini-chefe | tema do chefe | Seção de mini-chefe |
| Saída | resolução curta | Fim da última seção |

Cada fase tem faixa própria (mapa da AT-71 em `docs/art-briefs/audio/_direction.md`), que cita o material do tema da sua arena e nunca é outro tema transposto.
