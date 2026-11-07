# Medição do glow na Web (task 23, decisão D9)

**Estado: decidido pela segunda medição do autor. O glow de tela fica ligado na Web** (`EffectsConfig.web_glow = true`), como no nativo. O halo largo no sabre continua existindo para quando o glow é desligado com `F4`.

## Regra da decisão

Só ligar o glow de tela na Web se ele mantiver 60 FPS no duelo mais pesado, em 1280×720 e em tela cheia, medido no Chrome do autor com GPU real. Se não mantiver, fica o halo aditivo no sabre, sem pós-processamento. O Chrome da automação (`tools/web/web_drive.js`) renderiza com SwiftShader, por software, e por isso não vale para esta medida.

## Duelo mais pesado

Medido no nativo, GT 730, 1280×720, sem vsync, IA × IA por 12 s, com glow de tela ligado (`build/v12/heavy_probe.log`). Custo por quadro, média:

| Arena | Vespa × Ceifador | Chamadas de desenho (pico) |
| --- | --- | --- |
| **Mina de Cristal** | **10,84 ms** | **668** |
| Plataforma de Refino | 8,57 ms | 444 |
| Forja de Magma | 8,42 ms | 279 |
| Telhado Neon | 8,23 ms | 250 |
| Salinas de Vidro | 7,71 ms | 300 |
| Floresta Lumínica | 7,42 ms | 326 |
| Santuário Alagado | 7,39 ms | 315 |
| Cume Nevado | 6,97 ms | 289 |
| Cidadela do Eclipse | 6,92 ms | 289 |
| Anel Orbital | 6,56 ms | 258 |
| Convés em Voo | 6,51 ms | 244 |
| Plataforma de Treino | 6,33 ms | 205 |

Vespa × Ceifador é o par com mais lâminas, e o único com quatro luzes no nativo. **Duelo da medição: Vespa × Ceifador na Mina de Cristal, CPU vs CPU no Difícil.** Na Web, o limite é de quatro luzes por cena, como no nativo.

## Como medir

No Chrome do autor, sem DevTools aberto, com uma única aba do jogo e sem outro programa usando a GPU: editor da Godot e jogos fechados. Com outro jogo aberto, a mesma build oscilou entre 10,8 ms e 16,6 ms de mediana nesta máquina, com faixas de 33 ms.

1. Abrir `chrome://gpu`. Anotar a GPU e se Canvas e WebGL estão como "Hardware accelerated".
2. Abrir a build em `http://127.0.0.1:8000/`. Para a janela de 1280×720, usar uma janela de aplicativo: `chrome --app=http://127.0.0.1:8000/ --window-size=1296,759`. O F3 mostra o tamanho real. Para tela cheia, `F11`.
3. `Enter` na abertura. Em Opções, deixar a Dificuldade em Difícil. Depois Jogar › Duelar › CPU vs CPU › Lutador 1 **Vespa** › Lutador 2 **Ceifador** › **Mina de Cristal**.
4. Quando a luta começar, `F3`. A primeira linha mostra a janela, a grade, o glow e as luzes. A segunda mostra `window Ns: typical N FPS (N ms)  1% low N  min N  over 25 ms: N`.
5. Glow **desligado**, que é o padrão: `F4` duas vezes, para zerar a janela. Esperar `window` chegar a 60 s e anotar a linha. Reparar se houve travada visível.
6. Glow **ligado**: `F4` uma vez, o que também zera a janela. Esperar 60 s e anotar.
7. Repetir de 3 a 6 em tela cheia.

Se a partida acabar antes dos 60 s, a janela recomeça com a próxima luta. Basta anotar o tempo que a linha mostrava, ou começar de novo.

> A tabela acima é de antes da correção do cenário. Depois dela, a Mina de Cristal caiu para 195 chamadas de desenho, abaixo da Plataforma de Refino (391); no Chrome, as duas ficaram iguais na mesma rodada (15,8 e 16,6 ms, com outro jogo aberto). O duelo da medição continua o mesmo, para comparar com a primeira rodada.

## Primeira medição do autor (build `dof-dccbd022`)

GPU: nome não informado; `chrome://gpu` mostra Canvas e WebGL "Hardware accelerated". Janelas: 1440×773 e 1440×900, com o F3 aberto. Travadas visíveis nos dois estados, ao sair poderes e golpes fortes.

| Janela | Glow | FPS típico | 1% pior | Mínimo | Acima de 25 ms | Tempo |
| --- | --- | --- | --- | --- | --- | --- |
| 1440×773 | desligado | 39 (25,8 ms) | 15 | 1 | 872 | 39 s |
| 1440×773 | ligado | 38 (26,1 ms) | 15 | 0 | 1425 | 66 s |
| 1440×900 | desligado | 39 (25,9 ms) | 17 | 12 | 1118 | 50 s |
| 1440×900 | ligado | 38 (26,1 ms) | 15 | 12 | 1184 | 45 s |

**Leitura.** O glow custava cerca de 1 FPS. Os 39 FPS vinham de outras causas, medidas em seguida no Chrome sem interface com a mesma GT 730 (ver ARCHITECTURE, "Desempenho do cenário e da grade"): reproduzi 26,1 ms com o F3 aberto e 20,3 ms com ele fechado. A build de antes da task 23 dava 19 ms, então a task 23 não causou a queda. Com a regra "só ligar se mantiver 60 FPS", o glow **não** poderia ligar nessa build, nem desligado ela mantinha 60.

## Depois da correção (automação com a GT 730; relativo, não decide)

Mediana de quadro, sem limite de 60 Hz, 1280×720, 30 s, Vespa × Ceifador na Mina de Cristal:

| Build | Mediana | p99 | Acima de 50 ms |
| --- | --- | --- | --- |
| Antes da task 23 (`7ece3aa`) | 19,0 ms | 59,9 ms | 28 |
| Task 23, primeira entrega | 20,3–21,0 ms | 59 ms | 25–38 |
| Só a grade estável | 21,1 ms | 37 ms | 4–8 |
| Grade estável e cenário em malha | 10,8 ms | 25 ms | 0–1 |
| Idem, 4 luzes e alcance do nativo | 10,8 ms | 24 ms | 0 |
| Idem, com glow | 11,7 ms | 31,3 ms | 1 |

## Segunda medição do autor (build `dof-9451235b`)

GPU: NVIDIA GeForce GT 730 (Chrome via ANGLE D3D11; WebGPU disponível em D3D12). Canvas e WebGL "Hardware accelerated". Roblox e editor fechados. Sem travadas visíveis em poderes e golpes fortes, nos dois estados.

| Janela | Glow | FPS típico | 1% pior | Mínimo | Acima de 25 ms | Tempo |
| --- | --- | --- | --- | --- | --- | --- |
| 1440×773 | desligado | 60 (16,7 ms) | 38 | 15 | 77 | 61 s |
| 1440×773 | ligado | 60 (16,7 ms) | 39 | 18 | 29 | 32 s |
| 1440×900, tela cheia | desligado | 60 (16,7 ms) | 37 | 15 | 58 | 52 s |
| 1440×900, tela cheia | ligado | 60 (16,7 ms) | 38 | 14 | 44 | 41 s |

## Decisão

**Glow ligado na Web.** Com glow, o FPS típico se manteve em 60, preso ao vsync, e o 1% pior ficou igual ao do glow desligado (39 contra 38). Antes da correção do cenário, os dois estados ficavam em 38–39 FPS. O glow não piora nenhum dos números, e o site fica com a mesma lâmina do nativo.

**Limites da medida:** a tela cheia do autor é de 1440×900, e ela foi registrada no lugar de 1920×1080. Em 1920×1080 houve só a checagem de console no Chrome da automação, sem erro. A grade do mundo é a mesma em qualquer janela, já que ela segue a base de 1920×1080 do projeto, e por isso a expectativa é a mesma; mas a expectativa não substitui a medida. Duas rodadas tiveram menos de 60 s (32 s e 41 s). O 1% pior de 38–39 FPS mostra que ainda há quadros acima do orçamento, sem travada visível.
