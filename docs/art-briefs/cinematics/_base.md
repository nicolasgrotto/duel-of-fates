# Brief-base: cinemáticas da versão 1.3

Vale para toda imagem das cinemáticas: folhas de modelo, desenhos de intro, de finalização e de confronto, kits de vítima. Herda [_style-base.md](../_style-base.md), [_palettes.md](../_palettes.md) e [design/ART_DIRECTION.md](../../../design/ART_DIRECTION.md), seção "Representação cinemática (versão 1.3)". O plano completo está em [docs/plans/06-cinematicas-de-intro-e-finalizacao.md](../../plans/06-cinematicas-de-intro-e-finalizacao.md).

> Antes de levar ao gerador, reescreva o pedido em inglês e descreva tudo como ficção científica sombria original. Nenhum nome do jogo, de franquia, de obra ou de artista no prompt, nem Z Legends.

Decisões do autor de 04/12/2026 no `build/1.3/cinematic_tasks/DECISOES.md`: kits de vítima compartilhados (D-C8) e fundos abstratos tingidos pela arena (D-C10). Ainda condicionados à prova da CN-04: o limite de 5 tons por slot (D-C11, aprovado como limite) e a máscara de luz pintada (D-C12, preferência do autor).

## 1. Formato

- **Grade final:** 1280×720 (2× a do duelo). As fontes chegam com **pelo menos 2× o tamanho final** no eixo maior; o pipeline (`run.py cinematic`) reduz uma vez, quantiza e limpa. Converter uma vez no pipeline não é filtro (`ART_DIRECTION.md`, "Conversão não é filtro").
- **Fundo:** camadas de fundo em 1408×792 na grade final (margem de 64 px em x e 36 px em y de cada lado, para a câmera).
- **Escalas na grade final:**

| Escala | Altura do personagem | Uso |
| --- | --- | --- |
| Ponte | Exatamente 2× o manequim do rig (a ponte do Guardião em guarda tem 90×204) | Revelação e ocultação sobre o sprite do jogo |
| Médio | 360–480 px, corpo inteiro | Ações de corpo inteiro, kits de vítima, folha de modelo (~420 px) |
| Busto | 600–900 px, cortado | Gestos, ignição, olhar |
| Close | Rosto, mãos ou cabo, cortado | Momentos-assinatura |

- **Área útil:** o letterbox fica fechado durante toda a cinemática; o essencial cabe em 1280×562 no centro da tela. Nada importante nas faixas de cima e de baixo (79 px cada na grade final).

## 2. Camadas e fundo

- **Fundo magenta** `#FF00FF` puro em toda camada que não é o fundo (o pipeline recorta pelo magenta). A camada de fundo é opaca.
- **Corpo:** o personagem inteiro é **um desenho** por quadro: nada de recortar corpo em peças.
- **Arquivos separados**, só quando o storyboard pedir:
  - tecido que voa sozinho (capa solta);
  - objeto que cai (cabo, peça);
  - fundo;
  - frente.
- **Lado:** o personagem fica sempre **virado para a direita** (o lado direito da tela é espelhado pelo jogo).

## 3. Lâminas, disparos e efeitos: nunca pintados

- **Lâmina** acesa ou acendendo: desenhada como uma faixa reta de **cor-chave `#00FF00` pura**, do emissor à ponta. Sem brilho, halo, rastro nem luz colorida no corpo. O pipeline extrai daí as âncoras de emissor e de ponta e apaga a faixa; o jogo desenha a lâmina na cor que o jogador escolheu.
- **Armas com duas lâminas** (Vespa, Brasa, Ceifador): uma faixa por lâmina.
- **Lâmina apagada:** só o cabo.
- **Blaster:** o cano recebe um ponto de cor-chave próprio (definido no storyboard do personagem). O disparo nunca é desenhado.
- **Fora do quadro** (o jogo desenha, por código): faíscas, brasas, fumaça, anéis do Fluxo, raios e clarões.

## 4. Luz e cor

- **Luz neutra:** de frente e de cima, como nas peças do jogo. Nenhuma luz colorida das lâminas no desenho: a luz da lâmina entra em tempo real, tingida pela cor escolhida.
- **Paleta:** a do personagem em [_palettes.md](../_palettes.md), com **até 5 tons por slot** (limite aprovado; confirmação na CN-04, D-C11), da sombra à luz. Os slots são os do jogo: manto, corpo, acabamento, pele, cabelo, metal, couro, olhos.
- **Olhos:** o olho emissivo (Eclipse) fica no tom de olho da paleta; os outros, escuros e pequenos.
- **Contorno e luz de forma:** contorno colorido de 1 pixel, sem preto puro; luz de forma pintada, frente e cima mais claras.
- **Limpeza:** sem antisserrilhado, sem gradiente suave, sem ruído; nenhum tom que só exista em 1 pixel.
- **Luminância:** nada mais claro que o núcleo de uma lâmina.

## 5. O que nunca entra

- Texto, letras, números, logos, emblemas, insígnias ou símbolos. **Imagem com símbolo é descartada, nunca retocada.**
- Nada da franquia que inspira o jogo e nada de Z Legends: rosto, capacete, traje, nave, arquitetura, pose ou composição reconhecível.
- Sangue, órgãos, gore. Cabeça cortada **nunca mostra o rosto** (capuz, máscara, cabelo ou nuca).

## 6. Referências anexadas em todo pedido

1. A **folha de modelo cinemática** aprovada do personagem (a partir da CN-17; na prova, as fontes de jogo aprovadas).
2. O **manequim da pose em 2×**, exportado pela ferramenta (`run.py poses <id> --cinematic`), em toda ponte e em toda pose de corpo inteiro. A silhueta do desenho segue a do manequim.
3. O **desenho anterior do mesmo plano**, para manter a consistência entre quadros.

**Consistência entre quadros** é mais que silhueta e paleta. Entre um desenho e o seguinte do mesmo personagem, nada pode mudar sem o movimento pedir:

- o rosto (traços, olhos, sobrancelha, boca, cabelo);
- a anatomia e as proporções (cabeça, tronco, comprimento de braços e pernas, tamanho das mãos);
- as mãos (número de dedos, empunhadura);
- a roupa (dobras que seguem o movimento, costuras, cinto, fivela, barras);
- os acessórios (capuz, máscara, ombreiras, braçadeiras, faixas);
- a geometria da arma (comprimento e forma do cabo, anel do emissor, posição do emissor na mão).

A conferência de cada desenho olha esses itens, um a um, contra a folha de modelo e o desenho anterior. As medidas por script (silhueta, cores) ajudam, mas não substituem essa conferência visual.

Um desenho por pedido. Se o gerador mudar a identidade, descarte; não tente corrigir pedindo "mais parecido" sem as referências.

## 7. Folha de modelo cinemática

É uma por personagem, aprovada pelo autor, e serve de referência fixa para todo desenho dele. Conteúdo:

- perfil virado para a direita, três quartos e frente, em escala média (~420 px na grade final);
- quatro expressões: neutra, foco, esforço, resolução;
- mãos: fechada no cabo, aberta, apontando;
- o cabo em detalhe, com a lâmina em cor-chave;
- as rampas usadas por slot (amostras de cor ao lado, sem texto);
- ao lado, o sprite do jogo ampliado 2× com nearest, para conferir identidade e silhueta.

## 8. Kits de vítima

Decisão do autor (D-C8): um kit por personagem vítima, compartilhado por todas as finalizações; variação extra só quando uma finalização específica realmente pedir.

- **Poses:** `struck` (recebe o impacto), `disarmed` (a pose de quem acabou de perder os antebraços, de joelhos; ver abaixo), `kneel` (de joelhos, sem corte), `fall_forward`, `fall_back` e `thrown` (arremessado), mais a **peça da cabeça**, solta, sem rosto visível.
- **Escala e traje:** escala média, silhueta do traje padrão.
- **Desenhado sem corte, com a anatomia inteira.** O corte e a borda em brasa entram no jogo, por plano de corte no shader, como nas finalizações do rig. Por isso todo desenho do kit traz o corpo **completo**: na `disarmed`, os antebraços e as mãos estão desenhados inteiros, na posição em que estariam no instante do corte (braços abertos ou recolhidos para a frente do tronco, cotovelos visíveis, nada escondido atrás do corpo).
  - O jogo corta no cotovelo e desenha a parte cortada como uma segunda cópia do mesmo desenho, recortada do outro lado do plano, que sai girando.
  - Antebraço ou mão encobertos não podem ser cortados nem soltos: o desenho precisa mostrá-los.
  - O mesmo vale para a cabeça (pescoço visível acima da gola) e para as poses de corte no tronco.
- **O cabo da vítima** nunca vai no desenho do kit; o jogo o desenha caindo.

## 9. Fundos

Decisão do autor (D-C10): fundos abstratos; nenhuma placa ou cenário exclusivo por arena nesta versão, salvo necessidade aprovada depois.

- **Abstratos:** escuro, faixas de luz, poeira ou partículas no chão. O jogo tinge com a cor ambiente da arena da partida.
- **Paleta:** até 32 cores por plano, sempre abaixo da luminância da lâmina.
- **Sem texto,** símbolo ou arquitetura reconhecível.

## 10. Arquivos de cada sequência

Em `art/source/cinematics/<sequência>/` (os PNG ficam fora do git):

| Arquivo | Conteúdo |
| --- | --- |
| `<id_do_desenho>.png` | O desenho escolhido, com o id da tabela "Desenhos" do storyboard |
| `prompts.md` | Todo pedido feito, inclusive os descartados, com o motivo do descarte |
| `selection.json` | Para cada desenho, a tentativa escolhida e as descartadas |
| `verification.json` | Medidas da prévia (`run.py cinematic <seq> --preview`): resíduo de magenta, cor-chave fora da lâmina, cores por slot, IoU da ponte contra o manequim |
| `_revisao.md` | Revisão do agente: o que conferiu, o que ficou para o autor |

O custo (geradas, aceitas, descartadas, tempo, limite do plano) vai para a seção da task em [_lessons.md](../_lessons.md).

## 11. Conferência antes de entregar

- [ ] Fonte com pelo menos 2× o tamanho final.
- [ ] Magenta limpo; cor-chave só nas lâminas.
- [ ] Virado para a direita; silhueta da ponte sobre o manequim 2× (IoU ≥ 0,85 na fonte, ≥ 0,92 depois da conversão).
- [ ] Paleta do personagem; nenhuma luz colorida; nada mais claro que uma lâmina.
- [ ] Consistência com a folha de modelo e com o desenho anterior: rosto, anatomia, proporções, mãos, roupa, acessórios e geometria da arma.
- [ ] Nos kits de vítima, anatomia inteira (antebraços, mãos, pescoço) para o corte do shader.
- [ ] Nenhum texto, símbolo ou elemento reconhecível; nenhum rosto na cabeça cortada.
- [ ] Arquivos e custo registrados.
