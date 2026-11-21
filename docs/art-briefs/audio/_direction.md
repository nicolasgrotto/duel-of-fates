# Direção musical 1.2

Proposta de implementação para revisão conjunta do autor (tasks 28–32). Produção exclusivamente original por osciladores, ruído com semente e envelopes em numpy. Sem gravações, amostras externas ou instrumentos acústicos. Data: 07/11/2026.

## Vocabulário comum

Synth sombrio e atmosférico, espaço entre notas e graves controlados. Motivo original em graus cromáticos relativos à tônica: **0, 7, 10, 2**, com durações de 1,5 / 0,5 / 1 / 1 tempos. Aurora apresenta 0, 7, 10, 2 em registro médio, abrindo para a nona; Eclipse responde 0, -2, -5, -10 em registro grave, encerrando suspenso. Nunca há voz articulada. Pads de seno/FM, baixo senoidal saturado, arpejos de pulsos arredondados, coro sintético de parciais filtradas, kick de varredura exponencial e estalos de ruído filtrado.

Cada faixa tem três stems mono, de duração e número de amostras idênticos: base (normal), percussion (vida baixa) e tension (clímax). Todos começam no sample zero. A base conserva o motivo; a percussão traz subdivisões eletrônicas; a tensão acrescenta nona e pulsos mais próximos. As entradas de intensidade não reiniciam os players.

## Fichas

| ID / uso | Clima | BPM / tom | Duração / loop | Base / percussão / tensão | Bus e síntese |
| --- | --- | --- | --- | --- | --- |
| opening / abertura | vastidão, convite contido | 64 / Ré menor suspenso | 8 compassos, 30 s; [0, 30) | drone e motivo lento / pulso espaçado / coro de parciais | Music; seno/FM, ruído filtrado e kick eletrônico |
| menu / menu principal | silêncio habitado, expectativa | 64 / Ré menor suspenso | 8 compassos, 30 s; [0, 30) | pad e baixo / pulsos secos / arpejo com nona | Music; pad de parciais, baixo saturado e pulsos |
| select_aurora / seleção Aurora | clareza frágil, decisão | 80 / Ré dórico | 8 compassos, 24 s; [0, 24) | motivo ascendente / kick leve / coro sintético | Music; FM arredondada, seno e formantes sintéticos |
| select_eclipse / seleção Eclipse | gravidade, ameaça contida | 80 / Ré menor | 8 compassos, 24 s; [0, 24) | resposta descendente / pulso grave / arpejo fechado | Music; FM escura, subgrave e ruído filtrado |
| arena_industrial / Plataforma de Refino e arenas urbanas | atrito, pressão rítmica | 96 / Ré menor | 8 compassos, 20 s; [0, 20) | baixo e motivo / kick e estalos / pulso de nona | Music; saturação suave, ruído e osciladores |
| arena_sacred / Santuário, floresta, cume | espaço frio, concentração | 80 / Ré dórico | 8 compassos, 24 s; [0, 24) | pad de formantes / pulso rarefeito / nona em FM | Music; coro puramente sintético e seno |
| arena_boss / Cidadela, Forja de Magma e chefes | massa, inevitabilidade | 120 / Ré menor | 8 compassos, 16 s; [0, 16) | drone e baixo / kick sincopado / arpejo dobrado | Music; subgrave, FM e percussão eletrônica |
| victory / vitória | resolução sóbria | 96 / Ré dórico | 2 compassos, 5 s; sem loop | motivo resolvido / impacto espaçado / halo | Music; parciais e kick curto, cauda em silêncio |
| defeat / derrota | suspensão, perda contida | 80 / Ré menor | 2 compassos, 6 s; sem loop | motivo descendente / pulso final / ar residual | Music; seno/FM descendente, cauda em silêncio |
| arcade_final / final do Arcade | fechamento amplo, sem euforia | 80 / Ré dórico | 8 compassos, 24 s; [0, 24) | motivo expandido / pulso médio / coro sintético | Music; pad, baixo e arpejo original |

O teste `test_menu` usa exatamente a composição de menu de 30 s; é uma referência de escuta, não bloqueia a produção das faixas seguintes. Vitória/derrota são vinhetas de execução única. As demais faixas repetem o ciclo completo em zero segundos. A transposição por arena já existente permanece como dado de apresentação.

## Integração e revisão

Vida baixa: intensidade 0,75 quando a menor vida chega a 25%; clímax: intensidade 1 ou piso de chefe, preservando a curva contínua existente. Crossfade de 0,8 s em dois players sincronizados por faixa; somente uma faixa permanece após a transição. Prioridade: contatos, poderes, corpo, ambiência, música.

A revisão final deve aprovar clima, motivo, identidade Aurora/Eclipse, três intensidades, vinhetas, loops nativo/Web, hierarquia dos contatos e timbres por lutador. As tasks permanecem sem prefixo DONE_ até essa revisão.

## Direção 1.2b — híbrida cinematográfica (AT-71; G-4a aprovado pelo autor em 27/11/2026)

Decisão do autor de 26/11/2026, registrada em `design/AUDIO.md` ("Direção 1.2b"). Para as faixas novas, substitui a regra "sem gravações, amostras externas ou instrumentos acústicos" desta página. As fichas acima continuam valendo para as faixas 1.2 que ficam no jogo.

### Paleta

- **Synth:** pads de seno e FM, baixo senoidal saturado, drones graves, arpejos de pulsos arredondados (os mesmos geradores da 1.2).
- **Cordas graves:** violoncelos e violas em naipe, contrabaixo solo dobrando o baixo synth; ostinatos em colcheias curtas (spiccato) e notas longas em crescendo.
- **Metais contidos:** trompas em uníssono ou quintas, trombone e tuba só nas cadências e no clímax; nunca fanfarra.
- **Coro sem sílabas:** síntese de parciais com formantes (vogal aberta, sem consoantes), como na 1.2.
- **Percussão grave:** tímpanos, bumbo de orquestra e gongo, somados a impactos eletrônicos e ruído filtrado.

### Motivos

- Aurora: **0, 7, 10, 2** (o motivo original da 1.2), com durações 1,5 / 0,5 / 1 / 1 tempo, em registro médio, abrindo para a nona.
- Eclipse: resposta **0, −2, −5, −10**, em registro grave, terminando suspensa.
- Cada arena e cada modo tem material próprio. O motivo aparece citado (fragmento, aumentação, outra voz), nunca como a faixa inteira tocada em outra altura.

### Forma, andamento e stems

- Seções **A / B / transição**, laço de 60 a 120 s que volta ao início sem corte audível. Andamento entre 64 e 120 bpm.
- Stems: **base** (synth e cordas), **percussão** (tímpanos, bumbo, impactos), **tensão** (metais, ostinato agudo, coro). Onde o mapa pede, um quarto stem de **clímax** ou de **seção de chefe**.
- Base em estéreo; percussão, tensão e clímax em mono (orçamento em AUDIO.md).

### Mapa de faixas

Uma linha por faixa. "Continua" é faixa 1.2 aprovada que fica. "Produção" diz qual task do Codex faz a faixa; a AT-97 liga cada uma no jogo.

| # | Id | Uso | Clima | bpm / centro | Laço | Stems | Produção |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | `arena_refinery` | Plataforma de Refino | Vapor e metal, pressão rítmica de fábrica | 96 / Ré menor | 80 s | base, percussão, tensão | AT-95 |
| 2 | `arena_sanctuary` | Santuário Alagado | Água parada, concentração fria | 72 / Sol dórico | 96 s | base, percussão, tensão | AT-95 |
| 3 | `arena_crystal_mine` | Mina de Cristal | Ressonância, eco, perigo escondido | 88 / Fá♯ menor | 80 s | base, percussão, tensão | AT-95 |
| 4 | `arena_neon_rooftop` | Telhado Neon | Chuva e cidade, pulso urbano | 104 / Mi menor | 72 s | base, percussão, tensão | AT-95 |
| 5 | `arena_orbital_ring` | Anel Orbital | Vazio, estrutura que zumbe | 76 / Lá menor | 96 s | base, percussão, tensão | AT-95 |
| 6 | `arena_luminous_forest` | Floresta Lumínica | Vida noturna, calma tensa | 80 / Ré dórico | 96 s | base, percussão, tensão | AT-95 |
| 7 | `arena_glass_salt_flats` | Salinas de Vidro | Calor, horizonte aberto | 92 / Si menor | 80 s | base, percussão, tensão | AT-95 |
| 8 | `arena_skyborne_deck` | Convés em Voo | Vento, motores, movimento constante | 112 / Dó menor | 72 s | base, percussão, tensão | AT-95 |
| 9 | `arena_snowbound_peak` | Cume Nevado | Nevasca, sinos distantes, isolamento | 70 / Mi dórico | 104 s | base, percussão, tensão | AT-95 |
| 10 | `arena_eclipse_citadel` | Cidadela do Eclipse | Salão vazio, poder frio | 84 / Ré menor (resposta Eclipse) | 88 s | base, percussão, tensão, clímax | AT-95 |
| 11 | `arena_magma_forge` | Forja de Magma | Calor, massa, marteladas | 116 / Lá menor | 72 s | base, percussão, tensão, clímax | AT-95 |
| 12 | `boss_awakened_shadow` | Chefe Sombra Desperta | Ameaça que acorda | 120 / Ré menor | 64 s | base, percussão, tensão, clímax | AT-95 |
| 13 | `boss_sovereign` | Chefe Soberano | Autoridade, inevitável | 92 / Dó menor | 80 s | base, percussão, tensão, clímax | AT-95 |
| 14 | `boss_elder` | Chefe Ancião | Sabedoria severa, peso antigo | 76 / Sol dórico | 88 s | base, percussão, tensão, clímax | AT-95 |
| 15 | `boss_foretold` | Chefe Predestinado (as duas variantes) | Destino, Aurora e Eclipse no mesmo tema | 108 / Ré, entre dórico e menor | 72 s | base, percussão, tensão, clímax | AT-95 |
| 16 | `mode_infiltration` | Infiltração: furtivo → alerta → alarme | Respiração contida que vira perseguição | 88 / Si menor | 96 s | base = furtivo, percussão = alerta, tensão = alarme | AT-96 |
| 17 | `mode_incursion` | Incursão | Ofensiva, avanço em bloco | 108 / Mi menor | 80 s | base, percussão, tensão | AT-96 |
| 18 | `mode_space` | Missões de Naves, com intensidade | Velocidade, vastidão | 112 / Lá menor | 80 s | base, percussão, tensão | AT-96 |
| 19 | `mode_hunt` | Caçadas sem tema de chefe | Perseguição de presa grande | 100 / Fá menor | 72 s | base, percussão, tensão, clímax | AT-96 |
| 20 | `side_refinery_conduits` | Combate em plataformas: Condutos do Refino | Travessia industrial | 100 / Ré menor | 80 s | base = travessia, percussão = encontro, tensão = pressão | AT-96 |
| 21 | `side_crossfire_mine` | Combate em plataformas: Minas Cruzadas | Descida, fogo cruzado | 92 / Fá♯ menor | 80 s | base, percussão, tensão, chefe | AT-96 |
| 22 | `side_suspended_rooftops` | Combate em plataformas: Telhados Suspensos | Subida na chuva | 104 / Mi menor | 72 s | base, percussão, tensão, chefe | AT-96 |
| 23 | `side_forge_passage` | Combate em plataformas: Passagem da Forja | Calor e prensas | 112 / Lá menor | 72 s | base, percussão, tensão, chefe | AT-96 |
| 24 | `side_skyborne_deck` | Combate em plataformas: Convés | Vento e altura | 116 / Dó menor | 72 s | base, percussão, tensão, chefe | AT-96 |
| 25 | `side_boss_sting` | Combate em plataformas: entrada da seção de chefe | Golpe de metais e tímpano | — | sem laço, 3 s | um stem | AT-96 |
| 26 | `saga_hub` | Hub da Saga | Base de operações, preparação | 72 / Ré dórico | 96 s | base, percussão (capítulos 7–9) | AT-96 |
| 27 | `saga_intro_aurora` | Intro da Saga, caminho Aurora | Chamado, esperança contida | 64 / Ré dórico | sem laço, cerca de 75 s | um stem, sincronizado com a cena | AT-96 |
| 28 | `saga_intro_eclipse` | Intro da Saga, caminho Eclipse | Ordem, ameaça | 64 / Ré menor | sem laço, cerca de 75 s | um stem, sincronizado com a cena | AT-96 |
| 29 | `saga_choice` | Telas de escolha da Saga | Suspensão, peso da decisão | 60 / Ré, sem terça | 60 s | um stem | AT-96 |
| 30 | `saga_epilogue_aurora` | Epílogos do caminho Aurora | Resolução, perda | 68 / Ré dórico → Fá maior | sem laço, cerca de 75 s | um stem | AT-96 |
| 31 | `saga_epilogue_eclipse` | Epílogos do caminho Eclipse | Poder vazio | 68 / Ré menor | sem laço, cerca de 75 s | um stem | AT-96 |
| — | `opening`, `menu` | Abertura e menu principal; também os menus dos modos especiais | — | — | — | — | Continua (1.2) |
| — | `select_aurora`, `select_eclipse` | Seleção de lado da História e da Saga | — | — | — | — | Continua (1.2); a AT-97 decide se entram na Saga |
| — | `victory`, `defeat`, `arcade_final` | Vinhetas e final do Arcade, também ao fim de fase e missão | — | — | — | — | Continua (1.2) |

Dois epílogos (um por caminho) atendem os quatro finais da Saga: a cena muda, a faixa se repete. Se o roteiro da AT-73 pedir, os epílogos ganham uma variação por final na AT-96, dentro do orçamento.

### Ordem de produção

1. AT-72: pipeline MIDI + amostras e a faixa de teste `arena_refinery` (30 s), para o G-4b.
2. AT-95: arenas e chefes (1–15).
3. AT-96: modos, plataformas e Saga (16–31).
4. AT-97: ganchos de dados e integração por modo e fase.
