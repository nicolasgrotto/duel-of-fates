# VFX — Efeitos

Segue [ART_DIRECTION.md](ART_DIRECTION.md). Poderes em [content/POWERS.md](../content/POWERS.md).

## Princípios

- Efeitos são **curtos e fortes**. Nenhum efeito de combate passa de ~0,5 s, exceto o K.O. e os canais de poder (que duram o canal).
- A **intensidade acompanha a importância**: golpe leve < bloqueio < bloqueio de forte < golpe forte < quebra de guarda < choque < K.O.
- O efeito **nunca esconde** o que o oponente está fazendo.
- **Cor**: faíscas de impacto brancas e amarelo-claras; luz de impacto na cor da lâmina de quem atacou (no choque, as duas cores); efeitos de poder na cor do **tier** de quem lança.
- Efeitos são **apresentação**: reagem aos eventos da simulação e nunca mudam o resultado.

```
Simulação → evento (hit, block, clash, death...)
Efeitos   → escolhe e cria as partículas, luzes e flashes
Câmera    → tremor, punch-in, enquadramento
Áudio     → som do evento
HUD       → barras, avisos
```

## Ferramentas de impacto

- **Hit stop**: a simulação congela por um instante no impacto (valores em GAME_DESIGN, seção 13); efeitos e câmera continuam. O atingido treme 2–3 u na horizontal durante o congelamento.
- **Câmera lenta**: só no **K.O.** (30% por 0,8 s) e no **parry perfeito** (50% por 0,25 s). Nenhum outro momento, para não perder o peso.
- **Punch-in**: zoom curto em direção ao contato, que volta em ~0,25 s: forte 3%, quebra de guarda 4%, parry perfeito 5%, K.O. 6%.
- **Tremor de câmera**: só em impactos fortes, curto (no máximo ~0,3 s).
- **Flash de tela**: camada aditiva que cai a zero, alpha máximo 0,35.
- **Hit flash**: o atingido fica branco por ~0,06 s.
- **Letterbox**: barras na intro do round, no K.O., curtas no parry perfeito, pulsando no despertar do chefe e na invocação da Telecinese em Massa.
- **Vibração do gamepad** acompanha os impactos (choque, golpe forte, pulsos fracos na disputa).

## Assinaturas

- **Fases da Caçada a chefes**: anúncio central e pulso do letterbox reutilizam as durações do despertar em `ModesConfig`. Sem flash, tremor ou câmera lenta novos. Em efeitos reduzidos, só o anúncio. Os poderes conservam suas apresentações existentes; a troca de fase nunca inicia um efeito de poder sem evento ativo.

- **Introduções**: a ignição existente segue os tempos de cada personagem e de cada ponta. A capa temporária do Ceifador cai e desaparece com `EffectsConfig.fade_steps`; o capuz desce em etapas da grade. Sem flashes, rastros extras ou movimentos de câmera adicionais. Vale para as entradas do rig; as cinemáticas da versão 1.3 seguem "Cinemáticas: transições e efeitos".

- **Dessaturação do parry perfeito**: por 0,15 s, arena e corpos perdem a cor e escurecem um pouco; lâminas, rastros e efeitos continuam com cor total. No momento mais importante, só a luz das lâminas tem cor.
- **Anel do parry**: círculo fino, aditivo, na cor da lâmina de quem aparou, crescendo e sumindo em ~0,25 s. Só existe no parry.
- **Lâmina tremulando** no desequilíbrio.
- **Lâmina apagando** no K.O.

## Catálogo

| Efeito | Quando | Elementos | Tremor | Flash |
| --- | --- | --- | --- | --- |
| Rastro da lâmina | active de um golpe | três faixas duras na cor da lâmina, 0,15 s, com a ponta clara e o fim recuando em degraus (ver "A lâmina") | — | — |
| Luz da lâmina | sempre | uma luz por lâmina, com limite por cena: corpo, chão e ambiente | — | — |
| Faísca de acerto | rápido acerta | 6–10 faíscas, luz pequena | — | — |
| Impacto pesado | forte acerta | 12–16 faíscas, luz média | leve | fraco |
| Faísca de bloqueio | bloqueio de rápido | 10–16 faíscas, luz média | muito leve | — |
| Bloqueio de forte | bloqueio de golpe forte | 10–16 faíscas na força do forte (13–21), luz média, vibração curta e fraca | leve | — |
| Quebra de guarda | guarda quebra | 18–24 faíscas, luz forte | médio | fraco |
| Choque | clash | 24–32 faíscas, luz forte nas duas cores | forte | médio |
| Golpe final | K.O. | flash, tremor máximo, punch-in, câmera lenta | máximo | máximo |
| Parry | parry | 10–14 faíscas para cima, anel, lâmina clareia | leve | — |
| Parry perfeito | parry perfeito | 16–22 faíscas, anel maior, lâmina clareia, dessaturação, punch-in | médio | fraco |
| Empurrão | empurrão | 4–6 faíscas baixas, luz pequena, poeira | muito leve | — |
| Imagens residuais | esquiva e dash aéreo | 3 silhuetas transparentes que somem rápido; numa esquiva de precisão bem-sucedida, a pose fica ~0,12 s e volta à guarda em ~0,2 s com suavização (0,32 s ao todo), com silhuetas enquanto a pose estiver acima de 30%, mesmo que o sucesso aconteça no mesmo tick em que a esquiva começou | — | — |
| Brilho de esquiva | esquiva de precisão bem-sucedida (golpe ou disparo) e esquiva automática do Instinto Superior | luz curta no peito na cor da lâmina de quem esquivou, sem anel: três discos aditivos presos à grade (borda, meio e núcleo quase branco) que crescem um pouco e se apagam em degraus em 0,3 s (`EffectsConfig.evade_glow_*`, `EvadeGlow`) | — | — |
| Ação recusada | falta Vigor/Fluxo | só HUD e som | — | — |

**Faíscas**: saem do contato na direção do golpe, num leque inclinado para cima; caem com gravidade e atrito; riscos curtos na direção do movimento, aditivos. As contagens do catálogo valem para a força 1; ver "Força do contato" em "A lâmina".

## Disputa de lâminas

Sem câmera lenta, sem dessaturação, sem tela sobreposta. A tensão vem da pose, do tremor, das faíscas e do som.

- **Entrada**: 16–22 faíscas em leque aberto, luz nas duas cores, tremor, flash fraco, hit stop curto, punch-in leve. Mais fraco que o choque, porque a disputa ainda vai se resolver.
- **Durante**: 1–2 faíscas contínuas no cruzamento; cada pressão solta 3–5 faíscas para o lado de quem foi empurrado e uma luz pequena **na cor da lâmina de quem apertou** (quem aperta mais acende mais a própria cor). O ponto de contato desliza na direção de quem está perdendo.
- **Vitória**: 12–16 faíscas na direção do perdedor, luz na cor do vencedor, tremor, flash fraco, hit flash no perdedor.
- **Empate**: 10–14 faíscas para os dois lados, luz nas duas cores, tremor leve.


**Disputa do Soberano pelo Fluxo** (decisão do autor; só apresentação, a regra da disputa é a mesma): o Soberano não cruza a lâmina. Ele a recolhe baixa e para trás, recua um pouco o corpo e estende a mão aberta; a lâmina do rival para no ar a alguns palmos da mão (as duas nunca se cruzam, para a animação ler), presa por anéis concêntricos e um fio trêmulo de Fluxo na cor do tier dele, com partículas correndo da lâmina para a mão (no lugar das faíscas de lâmina contra lâmina). Cada pressão pulsa os anéis. Se o Soberano vence, a palma empurra e sai uma onda como a da Repulsão; se perde, a mão cede e o recuo é o comum. No **choque** de lâminas, a mão livre do Soberano empurra aberta à frente por um instante com um anel pequeno. Original: nenhuma pose ou efeito copiado de outro jogo. Efeitos reduzidos mantêm a mão, um anel estático e o fio.
## Consequências

- **Exaustão**: sem efeito de tela; o corpo mostra (respiração funda, guarda pendendo).
- **Ferimento**: impacto pesado mais faíscas baixas extras na direção do golpe; sombra sobre o membro ferido.
- **Finalização**: 10–14 faíscas na cor da lâmina de quem cortou, saindo do corte, brilho curto, brasa no coto e na peça. Usa a câmera lenta do K.O. A brasa é laranja `#ff7a2a` e esfria até a cor do corpo em ~1,2 s.
- Cores de faísca: branco `#ffffff` e amarelo-claro `#fff1b8`, alternadas. Na disputa, metade das faíscas de cada pressão vem na cor da lâmina de quem apertou.
- **Cura que fecha ferimento**: luz suave na cor do tier sobre o corpo; o talho e a sombra do membro somem.
- Detalhe do corte, da brasa, da fumaça e do talho em ART_DIRECTION ("Finalizações"); desenho em `CutMarks` (coto e talho, no rig) e `SeveredPiece` (peça).

## Poderes

Sempre na cor do tier de quem lança. Tiers mais altos mudam a **forma** (mais feixes, ondas maiores, mais pedras), nunca o alcance real.

- **Preparação de qualquer poder**: brilho na mão da frente que cresce até o instante ativo. É o aviso para o oponente.
- **Revisão aprovada dos poderes** (próxima etapa, ROADMAP fase 7.5):
  - **Repulsão (revisão aprovada da fase 8)**: palma aberta empurrando com o corpo (passo atrás, braço estendido de uma vez, recuo do ombro). Os três chevrons são substituídos por uma grande onda de choque de ar em arco `)`, convexa para o alvo e espelhada com o lutador. Nasce na palma desenhada e termina no limite real do poder, medido a partir da borda do corpo como na simulação. Cresce de meio corpo até pouco mais que a altura do lutador, afinando nas pontas. Borda frontal clara e fina, corpo translúcido em três faixas, um ou dois ecos fracos atrás, riscos de ar junto ao chão e a poeira existente. Cor do tier; tiers maiores aumentam altura, espessura e ecos, nunca o alcance. Repulsão Suprema usa a mesma onda para os dois lados, a partir do corpo, sem anel sólido. Na grade do duelo, sem antialias; fade em degraus de `EffectsConfig.fade_steps`. Efeitos reduzidos mantêm a onda principal legível e removem ecos e riscos adicionais. Parâmetros em `PowerVfxConfig`.
  - **Puxão** (substitui a revisão anterior do fio, a pedido do autor na fase 8): a mão estende aberta e puxa em garra; no instante ativo, uma **bola grande na mão de quem lança encolhe muito rápido** (~0,2 s, preenchimento fraco, borda e núcleo claro em degraus), dando a sensação do puxão. Sem fio e sem nada atrás do alvo (`PowerView` `PULL_ORB`, `PowerVfxConfig.pull_orb_*`).
  - **Raio, tiers 3 e 4**: os feixes estão juntos demais e parecem um feixe grosso. Abrir em leque, com origem nos dedos (desvio de alguns pixels), ângulos distintos (mínimo ~6 px de separação no meio do caminho), fases de tremor diferentes e chegada em pontos diferentes do corpo. Implementado em `PowerView._draw_lightning_fan` com os números do grupo Lightning do `PowerVfxConfig` (intervalo entre dedos, entre pontos de chegada, curvatura do leque no meio e defasagem do tremor).
  - **Telecinese em Massa**: a cinemática passa rápido demais, parece acelerada. Alvo de ~1,5 s (subida ~0,45 s, meteoro rachando ~0,6 s, descida ~0,45 s). Para caber sem mudar o resultado, o poder ganha um congelamento determinístico da simulação no evento ativo (como um hitstop longo, em dado do poder), e a cinemática roda dentro dele. Implementado: `PowerData.cinematic_freeze` (1,05 s = subida + meteor rachando) congela a simulação inteira (`MatchSimulation.cinematic_ticks`: lutadores, marcas, projéteis e entradas); a descida da câmera (0,45 s) acontece já com as marcas contando, antes do primeiro impacto (0,5 s), e os pedaços caem ao longo do atraso de cada marca. Números da câmera e do meteoro em `PowerVfxConfig` (`mass_rise`, `mass_hold`, `mass_descend`, `meteor_crack`).
  - **Corte Projetado**: preparação com a lâmina atrás e acima da cabeça, arco descendente inteiro até o chão e a onda na cor da lâmina. No segundo corte, a lâmina gira de volta do chão ao alto (uma volta inteira para trás) e desce de novo. A pose lê as fases do MoveData.
- **Repulsão**: grande arco de ar comprimido `)` saindo da palma até o alcance real; cresce durante a viagem, com borda fina clara, corpo translúcido em faixas e pontas afinadas, ecos fracos, riscos baixos e poeira. Forma e redução de efeitos conforme a revisão aprovada acima.
- **Repulsão Suprema**: a mesma onda de ar para os dois lados, `(` e `)`, saindo do corpo, com poeira; como fuga, um estouro curto e claro. Os tiers não alteram o alcance.
- **Puxão**: bola grande que encolhe rápido na mão de quem lança (ver a revisão acima).
- **Arremesso**: pedras sobem do chão com poeira na preparação e são lançadas girando; contorno fino na cor do tier; fragmentos escuros no impacto. 1 a 4 pedras pelo tier.
- **Truque Mental**: anéis elípticos ondulando sobre a cabeça do alvo. Sem filtro de tela (não atrapalha a tela compartilhada).
- **Fratura**: golpe no chão com poeira; uma linha de fissuras luminosas corre à frente e cada trecho explode em sequência (luz, faíscas para cima, pedrinhas). O trecho rachado ainda não explodido tem de ser legível para o pulo.
- **Barreira**: domo grande que pulsa e clareia ao absorver; cresce com o tier.
- **Santuário**: casca justa ao corpo, menor que a Barreira; racha em etapas conforme absorve e estilhaça ao quebrar.
- **Absorção**: brilho na mão com luzes girando e entrando nela; cada poder absorvido fecha um anel e é puxado em partículas para a mão.
- **Cura**: brilho que sobe do quadril ao peito.
- **Foco**: aura calma — contorno contínuo atrás do corpo respirando devagar e dois pontos de luz orbitando o peito.
- **Ira**: aura agressiva — contorno atrás do corpo que treme irregularmente e brasas subindo dos ombros. Cada carga de armadura gasta acende um anel no centro do corpo.
- **Raio**: feixes trêmulos da mão até o alvo (1, 1 com ramo, 2, 3 pelo tier), redesenhados em intervalos curtos; flash no atingido a cada pulso.
- **Estrangular**: brilho pulsando no pescoço da vítima, que sobe aos poucos e treme no ar; quem estrangula fica firme, transmitindo controle; na soltura, a vítima cai com poeira.
- **Congelar** (revisto a pedido do autor: a casca em volta do corpo lia como barreira): **sem casca, anel ou contorno fechado** em volta do alvo. Na ativação, uma ondulação translúcida de três fios verticais ondulados viaja da palma de quem lança até o alvo (~0,18 s). Preso, o alvo fica travado no meio do movimento e **treme de esforço** em passos de 2 u, rápidos e irregulares, como quem força contra uma mão invisível. O ar em volta ondula em fios verticais finos e translúcidos na cor do tier, que sobem devagar; poeira e fagulhas ficam **suspensas, paradas no ar** em volta do corpo, vibrando só um pouco; faíscas curtas e contidas estalam nas mãos e na cabeça. Quando o golpe quebra o gelo, ou o tempo acaba, as partículas suspensas se espalham para fora (~0,25 s). Efeitos reduzidos: só o tremor e os fios, sem partículas, faíscas ou dispersão. Valores no grupo Freeze do `PowerVfxConfig`.
- **Tempestade**: na invocação, arcos pelo corpo e raios subindo da mão ao céu (1, 2, 3 pelo tier); depois que o poder sai, a arena escurece (lâminas e efeitos com cor total) e **o céu do fundo se eletriza**: faixas de nuvem com borda irregular descem sobre o cenário (atrás das colunas, à frente do vazio), relâmpagos distantes caem das nuvens a cada ~0,3 s e cada um clareia as nuvens na cor do tier e a arena por um instante; escudo em volta do corpo (fase 8): casca elíptica com contorno em três degraus de opacidade piscando em passos, cinco arcos curtos e quebrados correndo pela casca em sentidos alternados, preenchimento fraco, faíscas onde a casca toca o chão e um pulso mais claro quando cai um raio (grupo Storm shield do `PowerVfxConfig`); marcas no chão que fecham até o impacto, com uma coluna fraca subindo; cada raio cai do céu com faíscas, luz, tremor pequeno e clarão curto. A partir do Tier III, fissuras correm pelo chão a partir de cada raio.
- **Dreno**: fio de partículas do alvo até a mão (sentido inverso do Raio), que afina e esmaece perto do alcance máximo, para o alvo ler que pode romper.
- **Telecinese em Massa**: na preparação, só a mão erguida com o brilho de aviso. **Quando o poder sai** (evento ativo, nunca na preparação interrompível), a mini-cinemática: letterbox, a câmera recua e **sobe ao céu** (~0,2 s), o meteoro chega puxado na diagonal com contorno e brilho do tier, racha com fissuras brancas e se parte num clarão (~0,28 s), e **a câmera desce** (~0,22 s) acompanhando os pedaços, que caem acelerando cada um sobre a sua marca, com rastro; cada impacto solta anel, poeira e fragmentos. O tempo das marcas não muda: a cinemática cabe antes do primeiro impacto. **Chuva espaçada (11/11/2026):** depois da cinemática, os pedaços seguem caindo um a um ao longo da chuva, cada um do alto sobre a marca nova, e o meteoro continua no céu até o último. Os pedaços crescem com o tier (`PowerVfxConfig.rain_rock_sizes`: I e II pequenos, III e IV bem maiores, sempre menores que a marca, para não esconder o alcance real), e os fragmentos do impacto acompanham o tamanho.
- **Corte Projetado**: **arco vertical** de energia na cor da lâmina que nasce do chão (cresce nos primeiros ~70 u), grosso embaixo e fino em cima, levemente curvado para a frente, com núcleo branco, um eco mais fraco atrás e faíscas correndo rente ao chão; altura e largura crescem com o tier de quem lança, na mesma proporção da área de acerto; devolvida pelo parry perfeito, troca para a cor da lâmina de quem devolveu.
- **Arsenal Telecinético**: lâminas curtas de energia orbitando o corpo numa elipse (a da frente maior e opaca, a de trás menor e transparente); lançadas girando; ao segurar um projétil, partem-se em faíscas.
- **Resistido**: anel curto na cor do tier do **alvo**, como se o poder batesse numa parede.
- **Bloqueado / absorvido**: partículas e anel na cor da Barreira.

> Na grade de pixels: transparências que somem (faíscas, anéis, rastros, flashes) caem em 3 degraus de opacidade (`EffectsConfig.fade_steps`), sem degradê contínuo; o golpe forte acende uma estrela de 4 pontas na ponta da lâmina durante a preparação (aviso de golpe perigoso); a disputa de lâminas solta faíscas contínuas nas duas cores e um pulso em anel alternando as cores no ponto de contato.

> Implementado em `PowerView` (brilhos, na camada aditiva), `DebrisLayer` (o que é sólido: poeira, pedras do Arremesso subindo na preparação e voando, meteoro, pedaços da chuva, fragmentos de impacto; na camada normal do mundo, escurecida pela arena) e `StormSky` (céu da Tempestade). Números em `data/balance/power_vfx_config.tres`. Regra: **cinemáticas e efeitos de invocação só começam no evento ativo do poder**; na preparação, que ainda pode ser interrompida, só existe o aviso (brilho na mão e pose). Exceção legível: as pedras do Arremesso sobem na preparação (é o aviso) e caem de volta, com fragmentos, se o lançamento for interrompido. Poeira também no empurrão, na Repulsão, na Fratura e nos raios da Tempestade. Cores dos tiers: `#9cc4ff`, `#5d8dff`, `#b26bff`, `#ff2b45` (`UiPalette.flow_tiers`).

## Técnicas de lâmina

Usam o rastro, o som e o impacto dos golpes fortes. O **choque entre técnicas** é o maior choque do jogo: clarão, tremor forte, anel e faíscas nas duas cores, os dois recuando visivelmente.

## Corte em X

O Corte duplo em X do Ceifador divide o corpo em quatro pedaços: o de cima tomba, os laterais abrem para os lados e o de baixo cede. Cada pedaço leva as duas bordas quentes do corte.

## Disparos

Task 18: leques usam o traço comum, com todos os tiros saindo depois do aviso da arma. Troca de fase usa arco curto no chefe e texto persistente, sem câmera lenta; efeitos reduzidos preservam o título e o contorno estático. Barreira quebrada reutiliza faíscas de impacto metálico, sem clarão global. Ondas e objetivos nunca dependem de temporizador visual.

No duelo, o traço cresce com `BoltData.size`: largura e comprimento escalam em relação ao disparo padrão (`PowerVfxConfig.bolt_reference_size`). O Revólver pesado fica um pouco maior e o Rifle de precisão, o dobro.

Task 16: cada tiro inimigo tem preparação visível e ponto quente na boca da arma antes do disparo; Atirador acrescenta linha fina vermelha travada, recortada pela parede. Investidor anuncia arco curto. Primária usa `UiPalette.bolt`; devolução usa a cor da lâmina; tiro inimigo tem ponta partida para distinguir direção sem depender de cor. Esquiva deixa dois ecos discretos, e precisão acende contorno curto no peito, sem câmera lenta. Repulsão é cone de ar com borda de tier I; Puxão converge ao jogador; Barreira é contorno local segmentado, nunca casca opaca. Caixa danificada solta faísca pequena, caixa quebrada deixa destroço; sem explosão que cubra a mira. Calor extremo solta dois traços curtos acima da arma. Efeitos reduzidos mantêm avisos/tiros/rachaduras, reduzem ecos e faíscas. Toda animação lê fase ou evento, sem decidir a regra.

Na Infiltração (task 10), o mesmo traço quente percorre o plano superior. Desvio na guarda emite uma faísca curta no ponto de contato; parry devolve na cor da lâmina e perfeito acrescenta anel breve. A pose e o rastro do arco leem fase/direção da simulação. Sem câmera lenta, flash global ou tremor novos; efeitos reduzidos diminuem faíscas e preservam o disparo e a leitura da guarda.

Task 11: cone recortado na grade, malha de baixa opacidade com borda tracejada; arco de suspeita e símbolos distinguem estados sem depender só de cor. Alarme acrescenta halo local curto no terminal; efeitos reduzidos deixam indicador estático, preservando cones e suspeita. Abate silencioso: animação curta só de apresentação (pedido do autor, 11/11/2026; ver "Abate furtivo" abaixo), sem sangue. Nenhuma dessas imagens altera percepção.

**Abate furtivo (Operações, 11/11/2026).** Antes o inimigo sumia com uma faísca. Agora, no evento `TAKEDOWN_LANDED`, cerca de 0,6 s, lido só do evento:

1. **Estocada** (~0,16 s): a lâmina do jogador avança reta até o alvo, por trás, com a mão projetada à frente.
2. **Corte cauterizado**: um traço curto em brasa atravessa o alvo e duas brasas saltam; nada de sangue.
3. **Queda**: o alvo fica onde estava, tomba para a frente (gira e encolhe um pouco) e some em três degraus de opacidade, como os outros fades da grade.

Efeitos reduzidos tiram as brasas e mantêm estocada e queda. Os números ficam em `InfiltrationConfig` (grupo Presentation). A simulação não muda: o alvo já está fora de jogo no mesmo tick, a animação só desenha o que ficou.

O disparo precisa ler como **"não é lâmina"**. As lâminas ocupam quase todos os matizes saturados, então o disparo se separa pela **forma** e pela **saturação**: um traço curto e duro de 18 × 4 px, preso à grade, com núcleo branco e borda na cor `UiPalette.bolt` (`#ffe2b0`, branco quente de baixa saturação), sem halo largo nem rastro longo. Um ponto de luz na saída (2 quadros) marca o tiro.

- **Desfeito na guarda**: 4 a 6 faíscas curtas na cor do disparo, espalhadas para trás, sem anel.
- **Devolvido (parry)**: faíscas na cor da lâmina de quem devolveu, e o disparo passa a usar essa cor na borda. **Parry perfeito**: as mesmas faíscas e um anel pequeno de 0,12 s.
- **Acerto**: um clarão pequeno no ponto de contato, sem hitstop longo.
- Efeitos reduzidos mantêm o traço e o contato, sem faíscas extras nem anel.
- A guarda mira a lâmina na linha do disparo que chega, como faz com uma lâmina.

## Arena

Poeira no knockback (Salinas), cristais e fungos que pegam a cor da lâmina, vapor nas lâminas sob a chuva, ondulações na água, vento nas capas: tudo como apresentação, sem mudar a simulação.

## A lâmina (task 23)

A lâmina é a coisa mais impressionante da tela. Três camadas definidas, desenhadas em `BladeView`, num único nó com material `blend_add`. Larguras em unidades do mundo (`EffectsConfig`, grupo Blade layers), convertidas para um número ímpar de pixels da grade, para continuarem certas quando a grade mudar:

| Camada | Largura | Alfa | Papel |
| --- | --- | --- | --- |
| **Núcleo** | 3 u | branco opaco | sempre o ponto mais claro; nunca tremula |
| **Cor** | 6 u | opaca (0,95) | cor saturada da lâmina |
| **Halo aditivo** | degraus de 10 u, 14 u e 22 u | 0,42, 0,2 e 0,08 | aura em faixas duras, sem degradê |

- O **degrau largo do halo** (22 u) só existe quando não há glow de tela: é ele que mantém o site no nível do nativo sem pós-processamento (`BladeView.wide_halo`, ligado por `DuelScreen`). Com glow de tela ligado, o WorldEnvironment faz esse papel.
- **Largura visível**: núcleo, cor e primeiro degrau do halo somam pelo menos 5 pixels da grade no neutro, em qualquer arena. Lâminas finas (Vespa, Ceifador) continuam com ao menos isso, mais estreitas no resto.
- **Camadas encaixadas** (task 31): todas as camadas, inclusive o núcleo, passam pela mesma conversão para um número inteiro e ímpar de pixels (`BladeView.layer_pixels`), e cada camada fica pelo menos 2 px mais estreita que a de fora (`BladeView.stacked_pixels`), para sempre mostrar 1 px de cada lado. Em pixels da grade, sem flare: padrão (largura 1,0) núcleo 3, cor 5, halo 7, 9 e 15; Espelho e Haste (0,95) iguais ao padrão; Ceifador (0,9) 3, 5, 7, 9 e 13; Vespa (0,75) 1, 3, 5, 7 e 11; Bastião e Sombra Desperta (1,35) 3, 5, 9, 13 e 21; Forja (1,8) 5, 7, 13, 17 e 27. A lâmina arremessada usa as mesmas larguras (espessura 1,0).
- **Fonte reduzida não é alvo de largura** (task 31): a lâmina das imagens-fonte reduzidas mede 1,3 a 6 px acesa no P6, com núcleo de 0 a 4 px (medida da task 06), abaixo dos 5 pixels visíveis desta seção. Esta regra vale mais que a comparação com a fonte; a fonte serve só para a ordem das larguras (Vespa fina, Bastião e Sombra Desperta grossas, Forja muito larga), que as camadas mantêm.
- **Flicker contínuo**: o halo respira de ±10% por duas senoides sobrepostas, e a luz da lâmina de ±5%. O núcleo e a cor não mudam, e nada pula de largura. `Settings.reduced_effects` desliga o flicker e multiplica o halo e o glow de tela por 0,6. O desequilíbrio continua tremulando mais forte, como antes; em efeitos reduzidos ele fica estático em 65%.
- **Rastro**: três faixas de idade (mais novo 0,62, meio 0,36, antigo 0,16), 0,15 s no total. Cada faixa mais velha recua da base para a ponta (0,3 a 0,55 do comprimento), então o fim do rastro acaba em degraus, não em degradê. O arco das pontas recebe um fio claro na faixa mais nova, que mostra por onde o corte passou. Só aparece no active, como antes (`EffectsConfig.trail_*`, `BladeTrail`).
- **Luz por lâmina**: cada lâmina acesa pode ter a própria `PointLight2D`, na cor dela. Limite por cena em `blade_light_limit` e `web_blade_light_limit`, 4 nos dois, com o mesmo alcance, para o site ficar igual ao nativo: na GT 730, passar de 2 para 4 luzes não mudou a mediana de quadro na Web (10,8 ms). Quem fica de fora é sempre a segunda lâmina: a primeira de cada lutador tem prioridade. O limite vive em `FighterView.assign_lights`.
- **Força do contato**: as faíscas respondem aos eventos existentes, sem evento novo. Golpe, bloqueio e choque leves usam força 0,8; fortes, 1,3; choque entre técnicas, 1,6. A força multiplica a contagem, a velocidade e a espessura das faíscas (`EffectsConfig.spark_force_*`). No choque, um terço das faíscas sai na cor de cada lâmina, para o contato mostrar as duas.
- **Glow de tela**: `presentation/duel_environment.tres`, com limiar alto, para pegar lâmina, faísca e efeito, e não o cenário. Ligado também na Web (`EffectsConfig.web_glow`), por decisão tomada com a medida do autor na GT 730: 60 FPS típicos com e sem glow, em [`docs/tasks/_glow-web.md`](../docs/tasks/_glow-web.md).
- **Medição**: no F3 do duelo, o cabeçalho mostra FPS típico, mínimo, 1% pior e quadros acima de 25 ms na janela desde o último reinício, além da GPU, da resolução e do estado do glow. `F4` liga e desliga o glow na hora e reinicia a janela. Ferramenta de medição, sem efeito no jogo normal.

Nada disso muda comprimento, hitbox ou pose: tudo vem dos dados e a simulação não é tocada.

## Olho do Eclipse (task 52)

O círculo do olho do Eclipse (núcleo e halo, desenhados pela `BladeView`) fica centrado na âncora `eye` do quadro desenhado exibido (C1), convertida pelo `DrawnBody`; com o manequim, no ponto do rig, como antes. Sem efeito quando o quadro exibido não mostra o olho (`eye_visible` falso, como a máscara da Sombra Desperta) ou com a peça `mask` (proposta da D8 (d): nenhum efeito sobre máscara). O Soberano mostra só a fenda, sem o disco do halo (proposta da D8 (b), `FighterArt.eye_halo = false`). As duas propostas aguardam a aprovação do autor sobre as capturas.

## Receitas e implementação provisória

As contagens de faíscas, tremor, flash e punch-in deste catálogo estão em `data/balance/effects_config.tres`, uma receita por evento. O bloqueio tem duas: `block` (rápido) e `block_heavy`, escolhida por `CombatEvent.heavy` (task 29, achado G-F1). `block_heavy` fica entre o bloqueio e o forte que acerta: tremor 3 por 0,12 s e vibração 0,15/0,3 por 0,12 s, sem flash nem punch-in, que continuam só no forte que acerta e acima. O parry de forte **não** ganhou receita própria: o anel, a lâmina clareando e o tom claro já o separam do bloqueio, e o parry perfeito continua sendo o degrau acima (reavaliar no portão do autor se ainda soar igual). Nenhum efeito novo no rápido. O glow de tela do `WorldEnvironment` é sutil (ver ARCHITECTURE, verificação do renderer). Letterbox e câmera lenta já funcionam; a dessaturação do parry perfeito entra na fase 3.

## Finalizações do rig

Antes chamadas "finalizações cinematográficas" (o código continua `cinematic_finisher` e `cinematic_ko`). Não confundir com a **finalização cinemática** da versão 1.3 ("Cinemáticas: transições e efeitos").

Execuções encenadas podem dividir o corpo na cintura ou na diagonal, cortar perna ou abrir mais de um furo, sempre com os efeitos já descritos aqui.

Descrição em ART_DIRECTION ("Finalizações"). Números no grupo Finishers do `EffectsConfig` (pausa antes de as metades se moverem, deslize, queda, arremesso, rastro do Avanço, pose de quem corta, raio-X, carbonização, explosão de brasa). O rastro do Avanço com corte é aditivo, na cor da lâmina, e não aparece com efeitos reduzidos; as brasas e a fumaça caem em degraus de opacidade. Execução e tesoura usam o mesmo rastro (curto, na altura do pescoço; dois cruzados na tesoura) e a mesma explosão de brasa do corte, menor, no pescoço; a estocada desenha um anel em brasa no peito com o mesmo esfriamento da borda do corte. As coreografias das finalizações em etapas são dados (`FinisherMotion` em `data/finishers/`): poses-chave de quem corta e os instantes de cada corte na vítima. Nas duas lâminas, o cabo solto tem física própria da apresentação (cai, quica, para); o puxão usa a bola do Puxão na palma e anéis em degraus na cor clara do Fluxo (`UiPalette.flow_tiers[0]`) em volta do cabo; a lâmina emprestada acende como a ignição normal, na cor da vítima.


**Execução Cruzada e Sentença Precisa** (Versáteis): os cortes usam os rastros das outras execuções. O disparo final é um traço curto e grosso do blaster ou do emissor até o peito, na cor do disparo (`UiPalette.bolt`), 0,12 s; no mesmo instante abre o furo em brasa da estocada no peito da vítima. A lâmina de quem finaliza apaga no fim com o som de desligar. Na Sentença Precisa, a vítima se vira para o Lince (o corpo espelha) antes do disparo. Efeitos reduzidos mantêm o traço e o furo.
## Cinemáticas: transições e efeitos (versão 1.3)

Plano 06 §8. A passagem entre o jogo e a cinemática nunca é um corte que troca uma imagem por outra. As transições:

- conservam pose, posição e escala;
- usam a luz da lâmina como fio condutor: o mundo escurece e só lâminas e olhos do Eclipse ficam com cor, como no parry perfeito;
- trocam o detalhe em degraus de pixel (dither Bayer 4×4 binário, sem transparência parcial).

| Transição | Uso | Como |
| --- | --- | --- |
| Revelação | Entrada da intro | A câmera se aproxima até o zoom neutro e o mundo escurece em 3 degraus. O desenho fino da mesma pose (ponte, escala 2,00) aparece sobre o rig em 4 degraus de dither, e o rig se esconde (≤ 0,55 s) |
| Ocultação | Saída da intro | O inverso, com o rig já em guarda e aceso por baixo; o mundo clareia em 3 degraus e a câmera volta |
| Silhueta | Alternativa; saída das finalizações | Rig e desenho em silhueta (cor de sombra, aro na cor da lâmina se aprovado), corte entre silhuetas, preenchimento em 3 degraus |
| Clarão no impacto | Entrada das finalizações | De 2 a 4 ticks do impacto no jogo; clarão ≤ 0,35; corte no pico |
| Corte por lâmina | Entre planos | Máscara no arco da lâmina, de 4 a 6 ticks |
| Degraus para o preto | Saída das finalizações; efeitos reduzidos | Escurece em 3 degraus, o mundo volta em silhueta já assentado e é preenchido |

- **Dentro das cinemáticas,** câmera, clarão e tremor são permitidos, dentro dos limites deste documento: clarão com alpha ≤ 0,35, tremor ≤ ~12 u e ≤ 0,3 s, e estrobo de no máximo 3 piscadas por segundo.
- **Efeitos reduzidos:** a animação dos personagens é preservada inteira, desenho por desenho; muda só o que agride a vista:
  - sem tremor de câmera;
  - sem clarão: o clarão de entrada vira degraus para o preto;
  - sem estrobo; luz de lâmina e brilhos intensos limitados;
  - câmera parada nas pontes (sem a aproximação);
  - partículas reduzidas;
  - os degraus de dither continuam, porque não piscam.
- **Durações máximas** (D-C15, decisão do autor de 04/12/2026; são limites, não durações obrigatórias): transição ≤ 0,6 s; intro individual ≤ 3,5 s; confronto ≤ 6 s; finalização ≤ 5 s.

## Combate de naves (task 13)

Propulsão: chama curta em 3 degraus na cor de menu_blade_b e rastro de pontos da mesma grade, mantido em pool; comprimento acompanha propulsão e velocidade, sem decidir aceleração. Primária: brilho mínimo na saída e traço varrido; drone avisa com linha descontínua e anel progressivo por 0,45 s, sem revelar informação oculta. Escudo atingido: arco local de 0,18 s, casco: faíscas breves. Destruição: clarão local e fragmentos originais por até 0,45 s, sem flash de tela, tremor ou câmera lenta. Impulso: silhueta comprimida, dois ecos e contorno segmentado apenas na janela invulnerável; animação lê o tick. Efeitos reduzidos removem ecos, reduzem rastro e fragmentos, preservam aviso de tiro, nave e janela do impulso. Nada altera colisões, dano ou pools da simulação.

Task 14: leque de linhas tracejadas acompanha os dados da arma durante a preparação; míssil mantém corpo, rastro e alvo no F3. Interceptação usa faísca curta do casco. Gerador/torre/motor destruído usa a explosão existente; a espinha do casco permanece enquanto outras seções vivem. Troca de fase anuncia texto e muda o contorno do núcleo, sem câmera lenta, tremor ou flash global. Efeitos reduzidos preservam avisos, míssil e estado aberto/fechado. HUD e VFX leem regras, nunca abrem o ponto fraco.

## Reações a impacto: efeito no corpo (plano 05, task 109)

O corpo reage pelo clipe da categoria (design/ART_DIRECTION.md, "Reações a impacto"); os efeitos continuam no `PowerView`, no `DebrisLayer` e no áudio, reagindo aos eventos, nunca ao clipe. Nenhum efeito novo precisa de asset: tudo em formas e partículas, com receita no `PowerVfxConfig`/`EffectsConfig`.

| Categoria | Já existe | Falta |
| --- | --- | --- |
| `blade` | faíscas, hit flash, hit stop, tremor | nada |
| `bolt` | faíscas do disparo no ponto | marca curta de calor no ombro atingido (2–3 px, some em degraus) |
| `shock` | feixes do Raio até o corpo; **arcos elétricos percorrendo o corpo** (R4, task 112): 2 a 4 arcos curtos e quebrados do peito até as mãos, a cabeça e o pé (2 no tier I, 4 no tier III e IV), redesenhados a cada pulso, na cor do tier, somem em 3 degraus 0,2 s depois do último pulso; o flash por pulso virou um acento menor (18 u em vez de 34). Valores no grupo Shock do `PowerVfxConfig` | nada |
| `force` | onda da Repulsão, bola do Puxão, poeira | riscos de arrasto no chão sob os pés enquanto o corpo é levado |
| `blunt` | fragmentos e poeira do impacto | uma lufada de poeira na altura do ponto dobrado (tronco ou pernas) |
| `cold` | ondulação, fios verticais, partículas suspensas, tremor (no `FighterView`) | nada; o tremor passa para o clipe (task 114) sem mudar o desenho |
| `held` | brilho no pescoço, poeira na soltura | nada |
| `mind` | anéis elípticos sobre a cabeça | nada |
| `drain` | fio de partículas do alvo à mão | nada |
| `clash` | faíscas nas duas cores, anel de contato | nada |
| `shove` | poeira do empurrão | nada |
| `parry_recoil` | faíscas do parry perfeito, estrela | nada |
| `guard_break` | faíscas e flash da quebra | nada |

**Efeitos reduzidos:** tremor de reação a 25% da amplitude (o do choque e o do frio), arcos do choque sem redesenho por pulso (um arco fixo que some; implementado na task 112), sem flash por pulso (o flash já some com efeitos reduzidos); riscos de arrasto e lufadas de poeira desligados. A silhueta do corpo continua a mesma: a leitura não depende do efeito.

## Efeitos reduzidos

Opção de acessibilidade: tremor e punch-in a 25%, flash e hit flash desligados, menos partículas, sem flicker da lâmina, halo e glow de tela a 60%. Hit stop, câmera lenta e dessaturação continuam (não piscam nem tremem).

## Limites de referência

| Parâmetro | Limite |
| --- | --- |
| Tremor de câmera | amplitude ~12 u, duração ≤ 0,3 s |
| Flash de tela | alpha ≤ 0,35 |
| Hit stop | 0,03 a 0,1 s |
| Punch-in | ≤ 6% |
| Dessaturação | 0,15 s |

Partículas e luzes usam pools e reaproveitamento; o orçamento é medido no profiling (ver ARCHITECTURE.md), não fixado aqui.

### Instinto Superior

Ativação com pulso de letterbox de 0,3 s, sem câmera lenta, dessaturação ou flash de tela. Aura prateada original, que precisa ler de longe sem esconder o rig: (1) brilho interno suave, uma elipse em volta do corpo com dois degraus de opacidade baixa (0,08 a 0,14); (2) contorno contínuo de pixels presos à grade ao redor da silhueta, opacidade 0,6 a 0,8 em degraus, com pequenas pontas que tremulam só na metade de cima; (3) faíscas de 2 × 4 px que sobem pelas laterais do corpo e se apagam em degraus; (4) olhos claros discretos. Cor: texto claro do UiPalette misturado com pouco da cor do tier. Os sucessos usam os movimentos do rig, o brilho de esquiva no peito e as imagens residuais, sem anel de parry. A pose da esquiva automática dura mais que a janela da simulação (0,42 s, `PowerVfxConfig.instinct_hold_*`): entra rápido, segura e volta suave, para a esquiva ser lida; um contra-ataque interrompe a pose na hora. Efeitos reduzidos mantêm o contorno estático e o brilho interno, sem pontas, faíscas ou cintilação. Parâmetros em PowerVfxConfig; nenhum efeito após a morte.

### Singularidade Devastadora (task 05)

Na criação, as duas mãos se aproximam da esfera escura; ela sobe do peito ao ponto médio inicial, 280 u acima do piso, durante a suspensão. DebrisLayer, com mistura normal, desenha núcleo quase preto do UiPalette e placas rochosas irregulares; PowerView sobrepõe núcleo de tier misturado ao Eclipse, arcos quebrados e faixas deslocadas em passos de pixel, sem blur nem leitura da tela. Marcas no chão mostram a largura física exata, dois limites verticais e hachuras progressivas; nenhuma faixa cobre a passagem segura entre marcas. A extração ergue placas do centro marcado por trajetórias curvas ao núcleo, em arrays fixos do pool visual. A massa acumula placas em órbitas, cresce, escurece e vibra por passos no período de formação; uma linha curta indica a direção já fixada. A mão fecha ao arremessar. A massa segue o projétil de simulação, deixa rastros curtos e se desfaz em pedaços no fim. A câmera apenas recua suavemente por toda a duração do campo, mantendo piso e zonas no enquadramento; sem sky shot nem congelamento novo. BLAST reutilizado para a queda cinematográfica final. Efeitos reduzidos preservam núcleo sólido, placas essenciais, mira e marcas completas; removem vibração, distorção, rastro e metade das placas decorativas. Nenhum efeito decide colisão ou atração.

**Lâmina arremessada (técnica):** em voo, o sabre girando usa as mesmas camadas da lâmina na mão (núcleo branco, cor e três halos do `EffectsConfig`, com o halo reduzido nos efeitos reduzidos), e a luz da lâmina do lutador acompanha o projétil em vez de apagar. Antes, a luz zerava ao soltar o sabre e a cena escurecia (relato do autor, 08/11/2026).
