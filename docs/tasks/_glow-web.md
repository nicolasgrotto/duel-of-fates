# Medição do glow na Web (task 23, decisão D9)

**Estado: aguardando a medição do autor.** Nada aqui foi decidido ainda. `EffectsConfig.web_glow` continua `false`, e o site usa o halo aditivo em camadas no próprio sabre.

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

Vespa × Ceifador é o par com mais lâminas, e o único com quatro luzes no nativo. **Duelo da medição: Vespa × Ceifador na Mina de Cristal, CPU vs CPU no Difícil.** Na Web, o limite atual é de duas luzes por cena.

## Números do autor

GPU em `chrome://gpu`: *a preencher*. Canvas e WebGL acelerados por hardware: *a preencher*.

| Resolução | Glow | FPS típico | 1% pior | Mínimo | Quadros acima de 25 ms | Tempo | Travada visível |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1280×720 | desligado | | | | | | |
| 1280×720 | ligado | | | | | | |
| Tela cheia | desligado | | | | | | |
| Tela cheia | ligado | | | | | | |

## Decisão

*Pendente dos números acima.*
