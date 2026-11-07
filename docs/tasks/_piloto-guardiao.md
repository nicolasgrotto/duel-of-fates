# Piloto do Guardião: peças a partir da imagem gerada (task 27)

**Estado: nenhuma das duas aprovada.** O autor achou as duas versões diferentes da imagem gerada, com detalhes quebrados e corpo de outro formato, e preferiu a arte original, que voltou ao jogo. A ferramenta fica para o próximo piloto. Direção nova em [`_auditoria-arte-personagens.md`](_auditoria-arte-personagens.md).

## O que foi feito

As duas abordagens partem do idle aprovado na task 26 (`art/source/guardian/idle_01.png`). O ataque e o hit serviram de referência visual, não de fonte de pixels (ver "Problemas de consistência").

- **(a) Tudo por IA** (`assets/characters/guardian_ai/`): cabeça, cabelo, tronco, braço, antebraço, mão, coxa, canela, bota, aba da túnica e cabo, todos da imagem. Texels encobertos na imagem vêm do texel mais próximo da mesma peça.
- **(b) Híbrido** (`assets/characters/guardian_hybrid/`): da imagem saem a cabeça, o cabelo, o tronco, a aba da túnica e o cabo; o resto continua pintado por código. O Guardião não tem capa no traje base, então a "capa" da task é a aba da túnica (`skirt`), o tecido que dá identidade a ele. Na (b), texels encobertos do tronco e da cabeça vêm da peça pintada atual, que já usa os mesmos slots.

Peças que ficam por código nas duas versões, porque não aparecem no idle: mão aberta, capuz levantado, máscara, ombreira, gola, lenço, peitoral e as variantes de cabelo e barba da personalização. No traje Viajante e no Sentinela, gola, lenço e ombreira aparecem por cima do tronco gerado.

**Como funciona:**

1. `rig_export.tscn` salva a geometria do rig na pose da referência.
2. `extract.py` faz a correspondência texel a texel, sem reamostrar a imagem.
3. As peças saem no formato do jogo: material, slot e normal.
4. O punho vira peça com textura pelo `HiltView`.

Detalhes em ARCHITECTURE, "Pipeline de imagens".

## Números

| | (a) Tudo por IA | (b) Híbrido |
| --- | --- | --- |
| Imagens consumidas | idle: 1 gerada, 1 aprovada, 0 descartada. Ataque (9 / 1 / 8) e hit (1 / 1 / 0) só como referência | igual a (a) |
| Peças da imagem | 11 | 5 |
| Pixels vindos da imagem | 1.436 | 863 |
| Pixels encobertos, preenchidos pelo vizinho | 625 (30%) | 39 (3%) |
| Pixels encobertos, preenchidos pela peça pintada | 0 | 330 (27%) |
| Tempo automático (`run.py parts`, medido) | 4,3 s | 4,4 s |
| Tempo manual (retoque no Pixelorama) | **a medir pelo autor** | **a medir pelo autor** |
| Tempo de integração (Claude Code, medido do início da task à entrega) | 31 min de relógio para as duas juntas (ferramenta, versões, capturas, documentos e testes) | (mesmo período) |
| Erros do pipeline nos arquivos finais | 0 | 0 |
| Pixels para revisão manual (`isolated_detail`) | 4 | 9 |
| Limite do plano | não atingido; nenhuma imagem nova foi gerada | idem |

Comparação lado a lado (Guardião atual, (a), (b); em pé, guarda, ataque, hit, três trajes, três cores de lâmina e silhueta, no duelo em 720p): [`img/piloto_guardiao_comparacao.png`](img/piloto_guardiao_comparacao.png). Folha completa, com os três trajes em todas as poses: `build/v12/t27/sheet_27_comparacao.png`.

## Problemas de consistência

- **Braços e pernas não seguem os ossos.** No idle gerado, braços e pernas dobram em ângulos um pouco diferentes dos do rig. Como cada peça é um retângulo que gira, os pixels de um osso vizinho entram na peça, e os texels do outro lado ficam vazios. O braço e o antebraço da (a) saem fragmentados, e na coxa da (a) metade dos pixels é preenchimento (142 de 275). Em movimento, isso aparece como borda serrilhada e manchas.
- **O tronco quase não aparece.** No idle, os dois braços cruzam o peito: 42% do tronco não está na imagem. Na (a), o preenchimento pelo vizinho borra o peito; na (b), a peça pintada completa a forma, e a costura entre as duas partes é visível de perto.
- **Escala.** A figura gerada tem 86 px de altura, contra 90 px do rig. Reamostrar duplicaria pixels, então o alinhamento corrige cada osso com translações de até 4 px. A cabeça desceu 4 px e o antebraço, 4 px na diagonal.
- **Ruído do gerador.** Dentro da roupa, a imagem tem variações de tom de 1 px que viram ruído depois da quantização. O filtro de moda entre tons do mesmo slot reduz o ruído, mas não elimina.
- **Olho.** O olho gerado é da cor do slot Olhos, mais vivo que o olho pintado atual. Fica para o autor decidir no retoque.
- **Ataque e hit.** Não viram fonte de pixels porque o rig não tem uma pose que corresponda a eles. Usar essas poses exigiria o rig nas mesmas poses, e a diferença de ângulo dos membros seria ainda maior que no idle.

## Recomendação

**(b) Híbrido.** O que a imagem gerada traz de melhor (rosto, cabelo, túnica com dobras grandes, o capuz baixo atrás do pescoço) fica nas peças de identidade, que quase não giram. Braços e pernas giram o tempo todo, e neles a pintura por código continua limpa e coerente com o movimento. A (a) tem mais textura parada, mas se desfaz em movimento, e cada membro pediria retoque grande.

**Para o elenco:**

- **Pose de montagem:** pedir ao gerador, além de idle, ataque e hit, uma imagem com os braços afastados do tronco. O tronco sairia inteiro da imagem, sem completar com a peça pintada.
- **Escala:** pedir 90 px de altura, o mesmo do rig, para não depender do ajuste por osso.
- **Peças de identidade:** manter cabeça, cabelo, tronco, aba ou capa e cabo da imagem; membros por código.

Estimativa por lutador, com a ferramenta pronta:

| Etapa | Tempo |
| --- | --- |
| Geração no Codex | de 2 a 8 minutos de imagem, pela task 26 |
| Extração | 5 s |
| Revisão das capturas e integração | ~15 min |
| Retoque manual | a medir no Guardião |

Para 18 personagens, a parte automática e a integração somam cerca de 5 horas, mais o retoque.

## Verificação

- **Testes:** 976 da Godot, zero falhas, 5 deles novos (`test_painted_parts.gd`); 26 do pipeline, 6 novos (`test_extract.py`).
- **Matriz:** idêntica à base (hit 50801, clash 2350, lock 105, press 1).
- **Web (`dof-3fa889d4`):** sem erro no console em 1280×720 e 1920×1080. No duelo pesado (Mina de Cristal, GT 730, Chrome sem vsync por automação), mediana de 11,6 ms em 720p e 13,1 ms em 1080p, com p90 de 16,6 ms em 1080p. Os 60 FPS reais dependem da sua medição no Chrome, como na task 23.
- **Mãos no cabo:** `test_guard_tracking` e as sequências de golpes passam, porque as peças mantêm pivô e espaço de textura.
- **Execuções e peças cortadas:** os testes de finalização e de corte passam.
- **Emblema, logo e texto:** conferi à mão as peças e as três imagens, e não há nenhum.

## Retoque no Pixelorama 1.2.4

Conferi no binário instalado (`%APPDATA%\Orama Interactive\Pixelorama`) que a versão é a 1.2.4 e que os menus usados abaixo existem. Os atalhos são os padrões do programa. Não abri a interface, que precisa de mouse.

1. **Abrir:** `File > Open` e escolha a peça em `art/processed/guardian/hybrid/` (ou `ai/`), por exemplo `torso_color.png`. Em "Import as", escolha `New project`.
2. **Paleta:** `File > Open`, abra `art/palettes/guardian.gpl` e, em "Import as", escolha `New palette`. Selecione essa paleta no painel de paletas.
3. **Ver os pixels:** roda do mouse para o zoom e `View > Show Grid`.
4. **Corrigir, nesta ordem:** rosto, mãos e bordas. Use o lápis (`P`) em tamanho 1, a borracha (`E`) e o conta-gotas (`O`), só com cores da paleta. `Ctrl+Z` desfaz. **Não mude o tamanho da imagem**: a peça precisa caber no mesmo pivô.
5. **Exportar:** `File > Export` em PNG, no tamanho 100%, por cima do mesmo arquivo.
6. **Aplicar e anotar o tempo:** `python tools/art/pipeline/run.py repack guardian --variant hybrid --manual-minutes <minutos>`. O comando confere a paleta, a transparência e o tamanho, e informa arquivo e coordenada de cada erro. Se estiver tudo certo, regrava a peça no jogo. O tempo vai para `art/processed/guardian/hybrid/_time.jsonl`; passe o número para `_lessons.md`.

Não instalei o MCP do Pixelorama. Só vale avaliar se o retoque passar de 20 a 30 minutos por lutador.

## Como alternar para comparar jogando

A arte do Guardião está numa linha de `data/characters/guardian/guardian.tres`:

- **(b):** `res://assets/characters/guardian_hybrid/art.tres` (atual).
- **(a):** `res://assets/characters/guardian_ai/art.tres`.
- **Original:** `res://assets/characters/guardian/art.tres`.

Depois da decisão, a versão escolhida fica e a pasta da outra sai do jogo, restando as capturas acima.
