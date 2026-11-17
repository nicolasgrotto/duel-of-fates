# Prompt-base de estilo

**Todo brief herda este arquivo** e usa como referência a imagem do sprite atual do lutador em `art/reference/<id>/` (gerada pelo pipeline da task 25). Prompts em inglês, sem citar nenhuma franquia, obra, marca ou artista.

## Prompt-base

```text
Crisp pixel art character, original dark science fiction knight-samurai design.
Hard pixel edges, no anti-aliasing, no blur, no gradients, no dithering on the body.
Limited palette of about 14 colors. Tinted outline, one shade darker than the adjacent color, never pure black.
Three-tone cel shading: light, mid, shadow.
[RIM] Thin rim light along the edge facing the blade, in the blade color.
Glowing energy blade with a pure white core and a saturated color edge.
Full body, side view, facing right, feet visible, neutral readable silhouette.
Flat solid magenta background (#FF00FF), no floor, no cast shadow, no glow on the background.
No text, no letters, no logos, no emblems, no insignia, no symbols on clothing, no watermark, no frame.
```

## Regras de uso

- **Uma imagem por vez:** um frame-chave por pedido, nunca uma folha completa.
- **Referências anexadas:** a imagem do sprite atual e, depois da primeira pose aprovada, essa pose, para manter a consistência.
- **`[RIM]`:** só em retratos e fundos. **Removido** em tudo que vira peça do rig, inclusive nos frames-chave de onde as peças saem, porque o shader faz essa luz (D4).
- **Magenta:** não usar `#FF00FF` nem tons próximos no personagem. A lâmina magenta da Sombra é gerada em outra cor e trocada pela paleta.
- **Sem texto ou símbolo:** se aparecer qualquer emblema, logo ou letra, descartar a imagem. Não tentar apagar depois.
- **Trajes de risco (D8):** armaduras e mantos escuros, máscaras e próteses seguem a tabela da proposta: por código ou por formas genéricas.
- **Conferência:** toda imagem aprovada é olhada à mão, à procura de símbolos que lembrem marcas conhecidas.
- **Registro:** salvar em `art/source/<id>/` como `<pose>_<NN>.png`, com o tamanho original, sem reduzir nem limpar, com data e prompt em `prompts.md`, e contar em `_lessons.md`.

## O que o pipeline espera da imagem

A conversão está em `tools/art/pipeline/` (task 25). Ela tolera o que o gerador costuma fazer, mas estas regras evitam retrabalho:

- **Fundo:** magenta chapado. A tolerância padrão é uma distância de 72 em RGB; resíduo mais longe disso, e ainda magenta, é **erro**, com arquivo e coordenada.
- **Grade:** blocos do mesmo tamanho em toda a imagem. O pipeline detecta o tamanho, inclusive fracionário, e pega a cor mais comum do centro de cada bloco. Sem reamostragem bilinear em nenhuma etapa. Imagem sem grade única não passa de forma limpa.
- **Cores:** perto das 16 cores de [_palettes.md](_palettes.md). Até a distância 42 em RGB, a cor vira a da paleta e entra no relatório como limpeza. Mais longe, é **erro**: o script não troca por uma cor que ela não é.
- **Contorno:** o preto puro vira o tom mais escuro do slot vizinho, e a borda do lado da sombra vira o tom mais escuro do próprio slot, por script.
- **Pixel solto:** pixel sem vizinho sai; pixel isolado de outro tom do mesmo slot é corrigido; pixel isolado de outro slot, como um olho, fica e vai para a lista de retoque manual.
- **Recorte de luz:** cor saturada ou próxima da lâmina na borda de uma peça é **erro**, por causa da D4.
- **Peças do rig:** `art/source/<id>/parts.json` diz, peça a peça, o recorte em pixels da grade, o pivô, o quadro e a origem, `ai` ou `code`.
- **Paleta para o Pixelorama:** `python tools/art/pipeline/run.py gpl <id>` grava `art/palettes/<id>.gpl`.
- **Referência:** `python tools/art/pipeline/run.py reference <id>` grava a pose atual em `art/reference/<id>/`.


## Conferência de entrega (task 88)

Depois do `run.py frames <id>`, o personagem passa pelo comando `standard` da ferramenta de inspeção (ART_DIRECTION, "Padrão de personagem novo"): altura e cabeça no quadro `guard` (a regra da cabeça espera a D2), olho de 1–2 px na âncora em todos os quadros com rosto, rosto sem Metal e com boca ou queixo escuro, rampa no traje, e as medidas das capturas (escala, sobras, ΔE, braços, empunhadura e representação). Um item reprovado volta para a fonte ou para o pipeline antes da integração.

Revisar este arquivo a partir das lições do piloto.
