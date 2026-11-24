# Brief: fontes de prova do Guardião (CN-03)

Herda o [_base.md](_base.md). As fontes servem à **prova do pipeline** na grade 1280×720 (CN-04): conversão, mapa de material, troca de traje, luz da lâmina, custo e memória. Não são a arte final do Guardião. A folha de modelo definitiva e os quadros reais são da CN-17 e da CN-18. Mesmo assim, são feitas com o rigor de produção, porque a prova mede exatamente isso.

> Antes de levar ao gerador, reescreva em inglês e descreva como ficção científica sombria original. Nenhum nome do jogo, de franquia, de obra ou de artista, nem Z Legends.

## Personagem

**Guardião**, "o mestre dos fundamentos" ([content/CHARACTERS.md](../../../content/CHARACTERS.md)):

- túnica até os joelhos em tom terroso, corpo escuro;
- capuz abaixado; cabelo curto castanho;
- cinto largo de couro com fivela, braçadeiras de couro, botas escuras até a metade da canela;
- postura ereta e controlada; guarda compacta de duas mãos, com a de trás no pomo;
- cabo com anel no emissor.

**Paleta:** a do Guardião em [_palettes.md](../_palettes.md):

- manto `#372c25` `#493b31` `#6b5a48` `#8b785e`;
- corpo `#1f1b19` `#2e2925` `#3c3630`;
- acabamento `#413024` `#5a4632`;
- pele `#855d49` `#b08a6e` `#c79c7c`;
- cabelo `#352118` `#4a3222` `#5c3e2a`;
- metal `#697782` `#9aa3ad`;
- couro `#2a2019` `#3a2c22` `#58412f`.

Até 5 tons por slot, todos dentro dessas rampas.

## Referências (fora do git)

Em `art/source/cinematics/proof_guardian/ref/`:

| Arquivo | Uso |
| --- | --- |
| `guard_full_x2.png` (90×204) | Manequim do rig em guarda, ampliado exatamente 2× com nearest: **a silhueta da ponte segue esta imagem** |
| `guard_body_x2.png` (90×204) | O mesmo sem os braços, para ler tronco e pernas |
| `guard_full_x6.png` | O manequim em 6×, para ver a pose com mais clareza |
| `body_guard.png`, `idle_01.png`, `attack_09.png`, `hit_01.png` | Fontes de jogo aprovadas (piloto B e task 26): identidade de rosto, cabelo, roupa e equipamento |

## Pedidos

Um desenho por pedido, fundo magenta `#FF00FF` puro, personagem virado para a direita, luz neutra de frente e de cima, lâmina como faixa de cor-chave `#00FF00` sem brilho.

| Arquivo | Escala final | Fonte mínima | O que desenhar |
| --- | --- | --- | --- |
| `model_sheet.png` | Médio (~420 px por vista) | 2× o final | Folha preliminar: perfil para a direita, três quartos e frente; expressões neutra e foco; mão fechada no cabo; o cabo com anel no emissor e a lâmina em cor-chave |
| `bridge_in.png` | Ponte (90×204) | ≥ 180×408 | Em guarda, cabo apagado na mão (sem lâmina), **exatamente na silhueta do `guard_full_x2.png`**: mesmos pés, mesmo tronco, mesma cabeça. O detalhe vem do desenho, nunca de mudar a pose |
| `medium.png` | Médio (~420 px) | ≥ 2× | Frontal e simétrico: as duas mãos erguem o cabo apagado na vertical diante do rosto, olhos fechados, túnica assentando |
| `close.png` | Close (rosto e cabo, ~1280×560 de área útil) | ≥ 2× | Rosto atrás do cabo vertical, no instante da ignição: lâmina em cor-chave do emissor até a metade do quadro; olhos abrindo; nenhuma luz colorida no rosto |

## Conferência (vai para `verification.json`)

- Resíduo de magenta fora do fundo: 0.
- Cor-chave só na faixa da lâmina.
- Ponte: IoU de silhueta contra o `guard_full_x2.png` ≥ 0,85 na fonte (≥ 0,92 é a meta depois da conversão, medida na CN-04).
- Nenhum texto, emblema, símbolo ou elemento reconhecível; identidade igual à das fontes de jogo aprovadas.
- Tentativas por desenho: até 5. Se nenhuma servir, entregar a melhor com a diferença anotada em `_revisao.md`.
- Custo na seção "CN-03" do [_lessons.md](../_lessons.md).
