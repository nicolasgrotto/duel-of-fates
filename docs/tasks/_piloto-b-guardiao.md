# Piloto do caminho B — Guardião (integração e validação)

08/11/2026. Corpo desenhado por pose (12 quadros em seis categorias) e braços desenhados presos ao rig, a partir das imagens do Codex em `art/source/guardian/pilot_b/` (revisão do Codex em `_revisao.md`, local). O Guardião aponta para `assets/characters/guardian_drawn/art.tres`; o Coldre e a protagonista continuam na arte original. A chave `FighterArt.drawn_body` (ligada por padrão no recurso derivado) volta ao rig se desligada; a arte original continua em `assets/characters/guardian/art.tres`, e trocar uma linha de `data/characters/guardian/guardian.tres` desfaz o piloto.

**Aprovado pelo autor em 08/11/2026** ("não ficou exatamente igual e detalhado na imagem, mas ficou bem parecido"), com três pedidos atendidos no mesmo dia: braço mais grosso, fim das piscadas e pés no chão. As tasks 34 a 45 estão liberadas.

## O que mudou na integração

1. **`run.py frames guardian`** rodado de novo, com zero erros e IoU de 0,890 a 0,986 contra o manequim.
2. **Paleta do Guardião** (`docs/art-briefs/_palettes.md`), medida nos corpos desenhados:
   - Pele e Cabelo ganharam um tom de luz. A fonte tem um degrau de luz no rosto e no cabelo que dois tons achatavam.
   - Couro ganhou um tom de sombra e um de luz. As botas desenhadas têm sombreado, e um tom só jogava as luzes delas em Cabelo e Acabamento.
   - Manto ganhou um quarto tom, mais escuro, para o contorno do capuz, das lapelas e das dobras fundas.

   A base de cada slot, que os trajes recolorem, não mudou. A regra da base passou a ser "segundo tom até três; penúltimo com quatro" (`palettes.base_color`), e nenhuma paleta existente é afetada. São 21 cores no total.
3. **Mapa de material por região** (`extract.region_map` e `quantize_by_region`). Esta é a correção mais importante. A classificação antiga, pela cor mais próxima, punha o casaco da guarda em Acabamento (e, com o tom novo de pele, em Pele), as botas em Cabelo e Acabamento e o cabelo em Corpo e Couro. No traje original isso não aparece, porque as cores são as nativas. Em qualquer outro traje aparecia: cabelo azul e listras no casaco. Agora o quadro é quantizado depois de alinhado ao manequim, e o slot do pixel do manequim mais próximo vira a região. Trocar para outro slot custa uma penalidade fixa (`REGION_PENALTY`). Olhos e metal ficam livres, e uma cor inequívoca (pele clara sobre a gola, cabelo além do manequim) ainda vence. Os membros de trás do manequim são desescurecidos (`BACK_SHADE`) antes da leitura.
4. **Normal dos quadros com bisel mais suave** (`FRAME_BEVEL_STRENGTH = 0,3`, antes 0,6). Com 0,6, a borda do corpo inteiro pegava bem mais luz da lâmina que as peças do rig, e o topo da cabeça "acendia" com a lâmina erguida.

## Os seis critérios

As imagens de referência são as de baixo. O material completo (39 recortes por variante, 720p inteiros e a tira de velocidade) está em `build/v12_pilot_b/`. A captura usa o duelo real (`duel_screen`) contra a Sombra no Refino, sempre com a mesma arena e a mesma câmera, e só a arte muda.

| Critério | Resultado | Situação |
| --- | --- | --- |
| **Riqueza** | Capuz, lapelas, cinto com fivela, dobras do casaco, rosto em três tons e brilho no cabelo, contra o casaco liso do original. | Melhor que o original. |
| **Anatomia entre categorias** | Os 12 quadros batem com o manequim da pose a ±1 px, acima e abaixo da pelve. A mesma pessoa aparece em todos, e a cor do casaco ficou igual entre os quadros depois do mapa por região. Na defesa roteirizada (segurar guarda contra o forte), o quadro escolhido é `walk_2`, não `defense`: a pose exportada como defesa é outra do repertório. Na luta da IA, `defense` aparece em 5% dos quadros. | Bom. Rever a pose de defesa exportada. |
| **Emenda corpo-braço** | Braço de 24×5, antebraço de 20×5 e mão de 5×5 presos aos ombros do rig. Na escala do jogo a emenda não aparece em nenhuma das 13 poses. A manga é mais fina que o ombro desenhado. | Aceitável. A manga fina é o ponto a olhar. |
| **Mãos no cabo** | O IK do rig põe a mão no cabo por construção, e isso se confirmou nas 13 poses × 3 trajes. | Ok. |
| **Velocidade normal** | Duelo IA × IA de 20 s a 60 FPS: desenho visível em **99,3%** dos quadros, **5,8 trocas/s**, **24 trocas com duração de até 2 quadros** (cerca de 1,2 por segundo, piscada possível). Pés em relação ao chão: mediana de 1,9 a 3,7 px conforme o quadro; p95 de até 5,5 px em `attack_2` e `defense`, contra 3 px na guarda. Os pés afundam ou flutuam de 1 a 3 px em alguns momentos, porque o quadro é ancorado na pelve. | Funciona. Piscadas e pés são as duas limitações reais. |
| **Escala real** | Corpos de 80 a 92 px de altura, iguais ao manequim. Lado a lado em 720p (2 px por pixel), o tamanho é o mesmo do original. | Ok. |

**Três trajes × três cores de lâmina:** Guardião (marrom, lâmina ciano), Viajante (azul, lâmina azul) e Sentinela (cinza-esverdeado, lâmina verde-água), todos recoloridos certo depois da correção do mapa de material.

![Original × novo, traje Guardião, todas as categorias](img/piloto_b_sheet_c0_b0.png)

![Original × novo, Viajante e Sentinela de perto](img/piloto_b_zoom_trajes.png)

![Escala real, 720p](img/piloto_b_escala_real_c0_b0_guard.png)

![Escala real, 720p, ataque com o Viajante](img/piloto_b_escala_real_c1_b1_attack_active.png)

![Tira a cada 2 ticks de um rápido, original em cima](img/piloto_b_velocidade_tira.png)

Folhas dos outros trajes: [Viajante](img/piloto_b_sheet_c1_b1.png), [Sentinela](img/piloto_b_sheet_c2_b2.png).

## Ajustes depois da aprovação

- **Braço:** as peças de braço passam a ser reduzidas direto para as medidas e o pivô das peças originais: braço 26×11, antebraço 24×10, mão 8×7 e mão aberta 10×9 (antes 24×5, 20×5, 5×5 e 7×6). As fontes do Codex já chegavam finas (proporção 4,6:1).
- **Piscadas:** tempo mínimo de 0,05 s por quadro. Em 20 s de IA × IA, as trocas de até 2 quadros caíram de 24 para 2, com o desenho ainda em 99,3% dos quadros.
- **Pés:** o quadro acompanha os tornozelos vivos, com limite de 2 px. A distância entre a sola e o tornozelo ficou constante em cada quadro (p5 = p95), em vez de variar até 3 px.
- **Sabre arremessado:** a luz acompanha o sabre em voo, e o desenho em voo usa as mesmas camadas da lâmina na mão.

![Sabre arremessado com a luz acompanhando](img/sabre_arremessado.png)

## Limitações e propostas (antes dos ajustes)

- **Piscadas na troca de quadro.** Cerca de 20% das trocas duram 1 ou 2 quadros de tela. Proposta: tempo mínimo de permanência de 3 ticks no `DrawnBody` (só apresentação), medido de novo depois. A histerese maior não foi conclusiva: a taxa de quadros desta máquina variou muito entre as medições, por carga de outro processo.
- **Pés ancorados na pelve.** Quando a pose viva difere da pose do quadro, os pés saem de 1 a 3 px do chão. Proposta: pivô no pé de apoio quando os dois pés estão no chão. É uma mudança só de apresentação, com risco de abrir a emenda do ombro; testar antes de decidir.
- **Defesa:** a pose exportada como `defense` não é a guarda segurada contra o forte. Para o elenco, exportar as duas.
- **Olhos âmbar** de 1 a 2 px, da paleta do Guardião, que no corpo desenhado ficam mais visíveis que no original. Conferir se a leitura agrada.
- **Não verificado:** controle físico, desempenho com o editor fechado e sensação jogando. Execuções com corte de membro voltam às peças do rig por regra (`blocked`), e isso não foi capturado nesta rodada.

## Testes

- Pipeline: 30 testes, zero falhas (`python -m unittest discover -s tests`, em `tools/art/pipeline`). Os testes novos cobrem a região mantendo cores ambíguas no slot do manequim, uma cor inequívoca vencendo, a região alcançando pixels fora do manequim e a base mantida com quatro tons.
- Suíte completa do jogo com o Guardião na arte desenhada: **1006 testes, zero falhas** (`build/v12_pilot_b/tests_full.log`).
- Matriz Difícil, 12 duelos por par: **idêntica à base** (hit 50801, clash 2350, lock 105, press 1; `build/v12_pilot_b/matrix.log`). Nada de simulação mudou.
- Web `dof-5d9f14ec`, exportada por `tools/web/export_web.sh` e aberta no Chrome com GPU em 1280×720 e 1920×1080 pela rota menu → Duelar → 1 Jogador → Guardião: corpo desenhado em combate, sem erros no console.

![Web, 720p e 1080p](img/piloto_b_web.png)

Na primeira tentativa, a captura da Web saiu com a arte antiga. A porta 8000 desta máquina estava servindo a build de outro agente. A conferência foi refeita numa porta própria. Ao conferir a Web aqui, confira o id `dof-<sha>` que a página carrega.
