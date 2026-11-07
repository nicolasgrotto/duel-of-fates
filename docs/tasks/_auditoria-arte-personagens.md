# Arte dos personagens: auditoria, diagnóstico e proposta

Pedido do autor em 07/11/2026, depois do piloto da task 27: elevar a qualidade dos personagens até o nível do idle gerado (`art/source/guardian/idle_01.png`), sem mudar combate, hitboxes, pivôs nem a arquitetura sem necessidade. **Este documento só audita e propõe; nada foi migrado.** Decisão do autor registrada aqui: entre as versões (a), (b) e a original, **fica a original** no jogo até haver uma direção nova.

## Etapa 1: auditoria

| # | Pergunta | O que o projeto tem hoje |
| --- | --- | --- |
| 1 | Resolução nativa | Grade do duelo de 1,5 u por pixel. O lutador mede de 90 a 109 px de altura (o Guardião, 90). |
| 2 | Quadros e spritesheets | **Não há quadros nem spritesheets.** Cada lutador tem 33 peças soltas (`assets/characters/<id>/`): cabeça 21×26, tronco 22×36, braço 26×11, antebraço 24×10, mão 8×7, coxa 39×17, canela 34×14, bota 14×8, aba 16×23, além de variantes de cabelo, barba e acessórios. Cada peça tem um mapa de material e um normal. |
| 3 | Pixels usados | O Guardião no idle ocupa 1.437 px na grade, com 41 cores na tela, já com a luz. O idle gerado ocupa cerca de 1.720 px na mesma altura (86 px), porque o casaco é mais volumoso. |
| 4 | Escala de renderização | `PixelStage`: o mundo é desenhado num `SubViewport` de 640×360 no enquadramento neutro e ampliado 2× em 720p e 3× em 1080p, com zoom contínuo fora do neutro (task 24). |
| 5 | Importação | `CompressedTexture2D` sem perdas (`compress/mode=0`), sem mipmaps. |
| 6 | Filtros | Nearest dentro da grade, transformações presas ao pixel e ampliação final por `pixel_upscale.gdshader` (sharp bilinear). Nenhum filtro borra o sprite. |
| 7 | Organização | Desenho em `tools/art/fighter_specs.py` (174 linhas), `fighter_parts.py` e `paint_fighters.py`; dados em `data/characters/<id>/`; `art.tres` com pivôs e medidas do corpo. |
| 8 | Animação | **Procedural, sem clipes.** O `PoseSolver` (1.553 linhas) calcula a pose a cada quadro a partir do estado da simulação, da fase do golpe e da família de movimento. O `FighterRig` gira peças rígidas num `Skeleton2D`, com IK de braços e pernas e tecidos simulados (aba e capa). |
| 9 | Sabres e efeitos | `BladeView` desenha núcleo, cor e halo por código, com glow e uma luz por lâmina. O cabo vem do `HiltPainter`. A lâmina sai da mão calculada pelo rig, frame a frame. |
| 10 | Limites da arquitetura | O rig sustenta: guarda que acompanha a ameaça em ângulo contínuo (`test_guard_tracking`), mãos sempre no cabo, cortes por membro, finalizações com plano de corte, próteses, ferimentos, tecidos, troca de traje por paleta de 8 slots com até 3 tons cada, e luz da lâmina pelo normal. |

## Etapa 2: diagnóstico

1. **A resolução não é o problema.** O idle gerado tem 86 px de altura, na mesma grade, e é rico. Aumentar a resolução não traria a qualidade dele; só mudaria a escala do mundo inteiro.
2. **A arte é desenhada por código, com formas simples.** As peças são retângulos e elipses com 3 tons e contorno. Rosto, dobras, costuras e mechas não existem porque o pintor não as desenha.
3. **O rig limita o quanto a arte pode ser rica.** As peças são retângulos que giram. Um desenho rico se desfaz ao girar 30°: os pixels serrilham e as dobras deixam de bater na junta. Por isso as peças atuais são lisas: com elas, o giro não aparece.
4. **Uma pose desenhada não se decompõe em peças.** Foi o que o piloto da task 27 mostrou. No idle gerado, braços e pernas dobram em ângulos diferentes dos ossos do rig, os braços cobrem 42% do tronco e o corpo tem outra proporção, com casaco largo e figura mais baixa. Recortar dessa imagem produziu os defeitos que você viu: membros quebrados, junções estranhas e corpo diferente do original.
5. **Paleta.** 16 cores por lutador, até 3 tons por slot, para os trajes funcionarem por troca de paleta. O idle gerado, quantizado para 16 cores, ainda fica bom, então a paleta aperta, mas não é o fator principal.

**Conclusão:** a qualidade da imagem do GPT vem de ela ser **uma figura inteira desenhada em cada pose**. Peças rígidas giradas, mesmo bem desenhadas, não chegam lá. Para os personagens ficarem iguais à imagem em todas as animações, cada pose precisa existir desenhada.

## Etapa 3: proposta

### Mantém-se

- Grade de 1,5 u por pixel, lutador de 90 a 100 px, enquadramento de 640×360, ampliação inteira, import nearest e sem perdas.
- Simulação, hitboxes, pivôs e `PoseSolver`: a pose continua sendo calculada como hoje.
- Troca de traje por paleta e luz da lâmina pelo normal. Os quadros novos saem no mesmo formato de material das peças, pelo mesmo pipeline.
- Lâmina e brilho por código.

### Muda: o corpo passa a ser desenhado por pose

O rig continua calculando a pose, mas deixa de ser o que aparece na tela. Para cada pose desenhada, guarda-se a posição das mãos, e a lâmina sai dali.

Há três caminhos, e a escolha é sua:

| Caminho | Como fica | Quadros por lutador | Teto de qualidade | Custo e riscos |
| --- | --- | --- | --- | --- |
| **A. Quadro a quadro completo** | Corpo inteiro desenhado em cada pose; o rig fica invisível e serve só de guia | 100 a 150 (estados, golpes, poderes, entradas, execuções) | Igual à imagem do GPT | Muitos quadros. A IA perde a identidade entre poses (na task 26, 8 de 9 ataques foram descartados). A guarda contínua vira 5 a 7 ângulos fixos. Cortes e execuções precisam de quadros próprios ou ficam no rig atual. Reverte a decisão D1. |
| **B. Corpo desenhado e braços do rig** (recomendado) | Tronco, cabeça, casaco e pernas desenhados por pose; braços, mãos e cabo continuam peças do rig, redesenhadas no estilo novo | 25 a 35 de corpo (base, caminhada, avanço, recuo, hit, esquiva, salto, queda) | Muito perto da imagem; os braços são a parte mais simples | Guarda contínua, mãos no cabo e corte de braço continuam funcionando. Corte de perna e execuções usam variações ou o rig atual. Muda parte da D1. |
| **C. Rig com peças redesenhadas** | Peças desenhadas inteiras numa folha de modelo (não recortadas de uma pose), proporções novas e rotação de pixel art de qualidade (RotSprite) pré-calculada | 0 quadros; cerca de 12 peças | Melhor que o atual, abaixo da imagem | Mantém a arquitetura toda. As juntas e o giro ainda aparecem. |

**Recomendação: B.** É o meio-termo que chega mais perto da imagem com um número de quadros que dá para produzir. Os braços, que precisam de ângulo contínuo para a guarda e o IK, continuam no rig, e o corpo ganha a riqueza de um desenho inteiro.

### O que resolve o problema do "corpo diferente": a pose vem do nosso rig

Na task 26, o gerador desenhou uma pose parecida, mas não igual à do rig. Na proposta, cada pedido de imagem leva junto o **manequim do próprio rig naquela pose**, exportado pela ferramenta da task 27 (`rig_export`). O desenho nasce com o mesmo corpo, as mesmas proporções e as mãos no mesmo lugar, e o encaixe vira conferência, não recorte.

### Pipeline por quadro

1. A ferramenta exporta o manequim da pose (silhueta em cores por parte e posição das mãos) na grade real.
2. O Codex gera a pose a partir do manequim, do idle aprovado (identidade) e do prompt-base, com fundo magenta.
3. `run.py image` reduz à grade e quantiza na paleta; um script novo confere se a silhueta cobre o manequim e grava as âncoras das mãos.
4. Retoque no Pixelorama: rosto, mãos e bordas.
5. O quadro sai como mapa de material e normal, então o traje e a luz da lâmina continuam funcionando.

### Paleta

Subir para 4 tons por slot nos quadros novos. O idle gerado usa mais degraus de luz que os 3 atuais. A troca de traje continua, porque o material guarda o tom relativo.

## Etapa 4: piloto proposto (Guardião)

Seis poses, todas a partir do manequim do rig:

| Pose | Quadros |
| --- | --- |
| Idle e guarda | 2 |
| Ataque (preparação, golpe e recuperação) | 3 |
| Defesa | 1 |
| Hit | 1 |
| Caminhada | 4 |
| Esquiva | 2 |

O piloto entra no jogo só para o Guardião, com uma chave de dados que alterna entre o desenho novo e o rig atual. Ele é testado no duelo real em 720p e 1080p, com os três trajes e as três cores de lâmina.

**Critérios de validação:**
- Lado a lado com `idle_01.png` na escala do jogo.
- A mesma pessoa em todos os quadros.
- Mãos no cabo em todas as poses.
- Nenhum teste de combate ou matriz alterado.

Custo, pelos números das tasks 26 e 27:
- Geração: de 2 a 8 minutos de imagem por quadro aprovado.
- Extração: segundos.
- Retoque: a medir no piloto.

## Etapa 5: validação e etapa 6: migração

Só depois de você aprovar o piloto jogando: estimar o elenco com o tempo real de retoque, ajustar o prompt-base e migrar em lotes de três lutadores, como nas tasks 34 a 45. Antes disso, nenhum personagem é substituído.

## Decisões do autor (07/11/2026)

1. **Caminho B.** Os braços também precisam ser desenhados no nível do corpo: o rig controla posição e rotação, mas a aparência acompanha o resto.
2. **4 tons por rampa** autorizados nos desenhos novos, quando necessário, sem ruído.
3. **Tasks 34 a 45 suspensas** até o autor testar e aprovar o piloto do Guardião no jogo, comparando pela chave de alternância.

## Decisões pedidas ao autor (registro)

1. Caminho: A, **B (recomendado)** ou C.
2. Subir para 4 tons por slot nos quadros novos.
3. As tasks 34 a 45 (imagens e peças do elenco) ficam suspensas até o piloto novo ser aprovado.
