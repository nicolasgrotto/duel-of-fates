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
