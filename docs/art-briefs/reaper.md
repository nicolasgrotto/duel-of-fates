# Brief: Ceifador / Reaper

Herda [_style-base.md](_style-base.md). Referência: `art/reference/reaper/`. Task 38 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Eclipse |
| Lâminas | `#ff2a2a`, `#ff7a2e`, `#c43bff` |
| Movimento | Ver `content/CHARACTERS.md`. |

## Visual atual (`content/CHARACTERS.md`)

túnica curta escura (`#1c1517`), corpo `#0f0c0d`, acabamento carmesim (`#7a1f24`); sem capuz, cabeça à mostra com cabelo curto e rente, escuro (`#0c0c0c`–`#111111`, slot Cabelo), e os olhos do Eclipse; faixa vermelha no pescoço; faixa carmesim com pontas e braçadeiras. Ombros estreitos, tronco à frente. **Bastão com uma lâmina em cada ponta**, lâminas mais curtas que as do elenco e cabo longo marcado no centro. Original: sem rosto, chifres, marcas ou traje copiados.

## A definir na task

- **Silhueta distinta:** o que torna este lutador reconhecível pintado de preto.
- **Roupa:** materiais e camadas, sem símbolo nem emblema.
- **Punho da lâmina:** forma única.
- **Poses-chave, nesta ordem:** idle, ataque, hit; depois bloqueio, andar, habilidade, poderes.
- **Retrato (task 46):** busto de 64×64.
- **Prompt final e resultado:** registrar aqui, com o número de tentativas.

## Direção das fontes — caminho B

Túnica curta muito escura, faixa carmesim no pescoço e pontas no cinto, cabeça genérica descoberta sem marcas, cabelo curto e olhos âmbar. Ombros estreitos e tronco adiantado conforme manequins próprios. Bastão longo com empunhadura central lisa e duas lâminas vermelhas curtas, uma em cada ponta. A capa temporária da introdução fica na apresentação por código; não entra nos corpos de combate. Corpos sem braços ou armas, quatro peças da espessura própria, sem luz de borda.

## Resultado das fontes —08/11/2026

20 geradas,17 selecionadas,3 descartadas. Idle,12 corpos e4 peças completos; frames reaper: saída0,zero erros,IoU 0.889–1. Seleção/descartes por item em art/source/reaper/prompts.md. A guarda03 usou só o manequim como referência geométrica e materiais/paleta no prompt; identidade comparada visualmente ao idle. Bastão longo com duas lâminas curtas mantido no idle, sem trocar golpes. Capa temporária de introdução permanece por código, fora destes corpos de combate. Revisão e HTML locais em art/source/reaper/pilot_b/, fora do commit. Integração e aprovação humana pendentes.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/reaper.png`; tentativa `art/source/portraits/reaper_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Cabeça descoberta, cabelo rente e faixa carmesim no pescoço preservados; rim vermelho #ff2a2a. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
