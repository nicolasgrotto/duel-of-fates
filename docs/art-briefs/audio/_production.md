# Produção de áudio 1.2

Produção em 07/11/2026; validação final em 08/11/2026. Ambiente offline: Python 3.13, numpy 2.4.5, ffmpeg 8.0 com libvorbis. Não há downloads ou serviços no pipeline nem no jogo. numpy é ferramenta de desenvolvimento já usada no projeto; ffmpeg é um executável local e não é incorporado à distribuição.

## Reprodução

Na raiz do projeto:

```
python tools/audio/music/render.py --track test_menu --verify
python tools/audio/music/render.py --verify
python tools/audio/synth_audio.py --sfx --verify
```

O primeiro comando regenera a referência do menu de 30 s. O segundo regenera o catálogo inteiro, incluindo o teste. O terceiro regenera os 84 efeitos. Cada verificação faz duas gerações independentes e exige igualdade dos hashes. As composições, sementes, andamentos, compassos, raízes, motivos e flags de loop ficam em `tools/audio/music/compositions.json`. Não há aleatoriedade da simulação envolvida.

Stems mono alinhados, mestre PCM WAV de 44.100 Hz e 16 bits; jogo OGG Vorbis qualidade 3. O mestre do teste fica em `assets/audio/music/test_menu.wav`; os demais mestres em `art/source/audio/`, locais e fora do export, regeneráveis pelos comandos. Cada faixa tem três stems com a mesma contagem de amostras. Vitória e derrota não repetem; os demais OGG têm loop importado de zero até o fim. Os recursos `MusicData` e as transposições legadas continuam compatíveis.

O serial OGG deriva do SHA-256 do mestre e o CRC de cada página é recalculado. Isso elimina a variação aleatória do contêiner sem modificar os pacotes Vorbis. Os manifestos versionados registram SHA-256 de PCM e OGG, taxa, amostras, pico decodificado, salto na fronteira e bytes. Repetibilidade garantida no ambiente de ferramentas documentado e verificada em duas renderizações.

## Níveis, emenda e orçamento

As caudas e os ecos somam circularmente; uma janela de 20 ms controla a fronteira. Limite depois de decodificar Vorbis: diferença absoluta entre primeira e última amostra ≤ 0,004 (−48 dBFS). Maior salto final entre os 31 OGG: 0,001077. Todos os picos ficam abaixo de −1 dBFS; o maior pico de arquivo musical é −6,28 dBFS. O teste dura exatamente 1.323.000 amostras (30 s), pico −6,28 dBFS e fronteira 0,000872. A continuidade perceptiva do loop depende da escuta final.

Os ganhos de pad 0,13 / 0,055 / 0,025 são aplicados por nota, deixando baixo, motivo e percussão legíveis. A soma PCM das três camadas tem alvo de no máximo 0,65 linear; o jogo acrescenta ganho nominal de bus e limitador de proteção no Master. Os efeitos mantêm hierarquia por pico e RMS; o choque tem ambos acima dos demais contatos. Os 84 WAV também são idênticos por hash em duas gerações.

Orçamento incremental Web: até 12 MiB para OGG novo e 160 MiB para o PCK completo. Resultado: 3.439.080 bytes de OGG (3,28 MiB), incluindo teste; PCK validado de 12.770.220 bytes (12,18 MiB). Mestres locais não entram no export. O WAV do teste permanece como referência exigida pela task 29.

## Licenças e aprovação

| Material | Origem/licença | Atribuição e verificação |
| --- | --- | --- |
| Composições, WAV e OGG | Síntese e composição originais; mesma licença do projeto | Sem conteúdo de terceiros; uma linha por arquivo em ASSETS e hashes nos manifestos |
| numpy | Ferramenta local já existente, BSD-3-Clause | Não distribuída no jogo; não fornece amostras de áudio |
| ffmpeg/libvorbis | Ferramenta local de codificação | Executável não distribuído; OGG contém apenas áudio próprio |

Por instrução expressa do autor, a aprovação do teste de menu e da direção foi transferida para a revisão final e não bloqueou a produção seguinte. A lista única de escuta é `_revisao_final.md`. Nenhuma task recebe DONE_ antes dessa revisão.

## Verificação

`godot --headless --path . res://tools/audio/test_audio.tscn`: 64 verificações, zero falhas. Cobre intensidade e resultado, alinhamento dos stems, flags de loop, trocas rápidas, pausa, volumes, filtros e limitador. A suíte completa, matriz e execução nativa/Web são registradas em `_validation.md`; logs e capturas permanecem em `C:/dev/dof-audio/build/`.
