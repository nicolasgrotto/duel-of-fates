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

Orçamento incremental Web: até 12 MiB para OGG novo e 160 MiB para o PCK completo. Resultado: 3.439.080 bytes de OGG (3,28 MiB), incluindo teste; PCK validado de 12.853.028 bytes (12,26 MiB). Mestres locais não entram no export. O WAV do teste permanece como referência exigida pela task 29.

## Licenças e aprovação

| Material | Origem/licença | Atribuição e verificação |
| --- | --- | --- |
| Composições, WAV e OGG | Síntese e composição originais; mesma licença do projeto | Sem conteúdo de terceiros; uma linha por arquivo em ASSETS e hashes nos manifestos |
| numpy | Ferramenta local já existente, BSD-3-Clause | Não distribuída no jogo; não fornece amostras de áudio |
| ffmpeg/libvorbis | Ferramenta local de codificação | Executável não distribuído; OGG contém apenas áudio próprio |

Por instrução expressa do autor, a aprovação do teste de menu e da direção foi transferida para a revisão final e não bloqueou a produção seguinte. A lista única de escuta é `_revisao_final.md`. Nenhuma task recebe DONE_ antes dessa revisão.

## Verificação

`godot --headless --path . res://tools/audio/test_audio.tscn`: 64 verificações, zero falhas. Cobre intensidade e resultado, alinhamento dos stems, flags de loop, trocas rápidas, pausa, volumes, filtros e limitador. A suíte completa, matriz e execução nativa/Web são registradas em `_validation.md`; logs e capturas permanecem em `C:/dev/dof-audio/build/`.

## Produção híbrida 1.2b — AT-72

O teste da Plataforma de Refino dura 80 s a 96 BPM em Ré menor. A seção A apresenta baixo de motor, violoncelos e um fragmento com os intervalos 0, 7, 10 e 2. A seção B aumenta a pressão com síncopes, mais ataques de tímpano, trompa grave e coro de formantes. A transição de 20 s rarefaz os ataques e prepara a volta para A. Em comparação com os 20 s de synth da faixa atual, a base ganha espaço estéreo e a percussão e a tensão variam com o arranjo.

A composição em `tools/audio/music/compositions.json` descreve BPM, tônica MIDI, instrumentos, compassos, raízes e células por seção. Cada nota da célula tem `[tempo no compasso, intervalo em semitons, duração em tempos, velocidade MIDI]`. O leitor SFZ em numpy lê as regiões das três articulações aprovadas, com ataque, soltura, volume, transposição e alternância dos tímpanos. O renderizador cria um MIDI por stem e o relê para produzir o PCM, misturado com a síntese própria. Base estéreo, percussão e tensão mono, 44,1 kHz. Os arquivos do jogo usam Vorbis qualidade 2. A janela de 20 ms protege a emenda.

### Reprodução

Execute no worktree de áudio. A primeira preparação da biblioteca usa os caminhos exatos do [manifesto](../../../tools/audio/music/vsco2ce_manifest.json). As amostras e os SFZ ficam locais. Em PowerShell:

```powershell
$bank = 'art/source/audio/samples/vsco2ce-1.1.0'
$manifest = Get-Content tools/audio/music/vsco2ce_manifest.json -Raw | ConvertFrom-Json
if ([System.IO.DriveInfo]::new((Get-Location).Drive.Name).AvailableFreeSpace -lt (1GB + 128MB)) {
    throw 'Espaço insuficiente para a biblioteca e a reserva de 1 GB'
}
foreach ($entry in $manifest.files.PSObject.Properties) {
    $file = Join-Path $bank $entry.Name
    New-Item -ItemType Directory -Force -Path (Split-Path -Parent $file) | Out-Null
    $encoded = ($entry.Name.Split('/') | ForEach-Object { [uri]::EscapeDataString($_) }) -join '/'
    curl.exe -fsSL --retry 2 "$($manifest.url)/$encoded" -o $file
    if ($LASTEXITCODE -or (Get-FileHash -LiteralPath $file).Hash -ne $entry.Value) {
        throw "Falha ao obter ou conferir $($entry.Name)"
    }
}
New-Item -ItemType File -Force -Path (Join-Path (Split-Path -Parent $bank) '.gdignore') | Out-Null
python tools/audio/music/render.py --track test_refinery_hybrid --verify
```

O comando de renderização funciona offline e verifica todos os hashes da biblioteca antes de decodificar as amostras. `--samples` aceita outro caminho local para a mesma biblioteca. O catálogo padrão sem `--track` reproduz o lote synth 1.2. O teste híbrido tem id explícito.

### Entrega para G-4b

- Escuta em intensidade máxima, no worktree: `art/source/audio/test_refinery_hybrid_mix.wav`.
- Comparação de 80 s: `art/source/audio/test_refinery_hybrid_comparison.wav`. Quatro voltas dos stems da faixa atual do Refino, com o mesmo balanço de intensidade máxima e o loudness igualado ao teste.
- Stems de jogo: `assets/audio/music/test_refinery_hybrid_{base,percussion,tension}.ogg`. Recurso: `data/audio/test_refinery_hybrid_music.tres`. A integração de músicas por arena é da AT-97.

Os três stems têm 3.528.000 amostras. A mixagem reconstruída dos OGG em intensidade máxima mediu −20,03 LUFS integrados, −6,15 dBTP e salto de emenda de 0,00018114. A comparação mediu −20,03 LUFS. O renderizador exige −20 ± 2 LUFS e pico verdadeiro abaixo de −1,2 dBTP na mixagem, pico abaixo de −1 dBFS por stem e um salto de no máximo 0,004. São métricas de arquivo, antes do ganho do jogo. O total comprimido do teste é de 1.501.755 bytes (1,43 MiB), dentro da estimativa de 1,5 MiB por faixa da AT-71. A projeção de 26 laços com três stems desse tamanho ocupa cerca de 37,2 MiB. A AT-95 e a AT-96 ainda precisam pesar as faixas reais, os stems extras e as vinhetas para fechar o orçamento de 44 MiB.

O modo `--verify` repetiu MIDI, WAV, Vorbis e as duas versões de escuta byte a byte. Os manifestos synth de `test_menu` e `arena_industrial` também foram reproduzidos em uma pasta temporária e conferidos sem diferenças. A escuta do balanço e da emenda é o G-4b.

Godot 4.7.2 no worktree de áudio, com APPDATA isolado: 68 testes de áudio passaram. A sonda do MusicData confirmou pitch 1,0, duração de 80 s e laço no sample zero nos três OGG. Os logs estão em `build/at72/` no worktree.

## Produção híbrida 1.2b — AT-95

Os 11 temas de arena e 4 de chefe usam a biblioteca CC0 fixada na AT-72. Cada partitura tem quatro seções e pulsos, motivos e timbres próprios. O laço começa na amostra zero e seu comprimento é o valor do mapa aproximado ao compasso inteiro mais próximo. Base estéreo; percussão, tensão e clímax mono a 44,1 kHz. O MusicData usa pitch 1,0 e, quando houver, publica o clímax nos metadados para a integração da AT-97.

Reprodução offline no worktree: `python tools/audio/music/render.py --track at95_a --verify` e `python tools/audio/music/render.py --track at95_b --verify`. Os WAV de escuta ficam locais em `art/source/audio/`; os OGG, MIDI e MusicData são versionados. O manifesto registra as somas dos OGG decodificados com base e percussão em 0 dB e tensão em −3 dB. As porcentagens são energias relativas em janelas Hann de 8192 amostras com sobreposição de 50%, somadas nos dois canais. Para seis temas há uma segunda escuta com clímax.

### Lote A — escuta e medições

[Manifesto do lote A](../../../tools/audio/music/manifest_at95_a.json) com hashes dos stems e dos WAV. OGG dos 6 temas: 7.29 MiB.

#### Lista de escuta

**Plataforma de Refino** (96 BPM, Ré menor). Pulso de motor em síncope, tímpano e estalos metálicos. A resposta dos violoncelos e da trompa concentra pressão nos médios e abre espaço para o zumbido das lâminas. [WAV](../../../art/source/audio/arena_refinery_mix.wav)

**Santuário Alagado** (72 BPM, Sol dórico). O violoncelo sustenta o espaço frio enquanto formantes entram depois do primeiro tempo. A sexta dórica aparece na resposta e o tímpano pontua compassos esparsos. [WAV](../../../art/source/audio/arena_sanctuary_mix.wav)

**Mina de Cristal** (88 BPM, Fá sustenido menor). Intervalos abertos e parciais vítreos dão a impressão de eco entre cristais. Golpes fora do tempo e a entrada da trompa trazem o perigo para perto. [WAV](../../../art/source/audio/arena_crystal_mine_mix.wav)

**Telhado Neon** (104 BPM, Mi menor). Pulso elétrico mais rápido, notas pinçadas em contratempo e ataques curtos de percussão. A linha alta corta o ritmo do motor como pingos sobre metal. [WAV](../../../art/source/audio/arena_neon_rooftop_mix.wav)

**Anel Orbital** (76 BPM, Lá menor). Oscilador grave filtrado, formantes espaçados e uma nona aguda sustentam a sensação de vazio. Os ataques chegam tarde no compasso, com a trompa respondendo de longe. [WAV](../../../art/source/audio/arena_orbital_ring_mix.wav)

**Floresta Lumínica** (80 BPM, Ré dórico). Sinos curtos destacam a sexta dórica sobre o violoncelo, com pulsações deslocadas da percussão. A ponte mais vazia deixa o motivo respirar. [WAV](../../../art/source/audio/arena_luminous_forest_mix.wav)

#### Medições da escuta

| Faixa | s | LUFS-I | dBTP | <120 | 120–500 | 500–2k | 2–6k | ≥6k | OGG MiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Plataforma de Refino | 80.00 | -20.00 | -7.46 | 0.30% | 76.51% | 22.99% | 0.17% | 0.04% | 1.17 |
| Santuário Alagado | 96.67 | -20.03 | -6.98 | 0.01% | 52.29% | 45.69% | 1.96% | 0.04% | 1.34 |
| Mina de Cristal | 79.09 | -20.01 | -4.75 | 0.18% | 70.84% | 27.65% | 1.26% | 0.07% | 1.15 |
| Telhado Neon | 71.54 | -20.00 | -10.20 | 0.06% | 86.68% | 13.11% | 0.13% | 0.02% | 1.01 |
| Anel Orbital | 94.74 | -20.00 | -9.84 | 0.05% | 79.41% | 18.36% | 2.15% | 0.03% | 1.24 |
| Floresta Lumínica | 96.00 | -20.02 | -5.77 | 0.09% | 78.36% | 20.54% | 0.94% | 0.07% | 1.37 |

#### Refino com um duelo real

[Duelo com a faixa](../../../art/source/audio/refinery_duel_mix.wav) · [Duelo com efeitos isolados da música](../../../art/source/audio/refinery_duel_sfx.wav) · [Medições](../../../tools/audio/music/manifest_refinery_duel.json)

A Godot Movie Maker gravou offline 34,03 s do modo espectador no Refino com Guardião e Sombra (semente 9501). A captura manteve os buses de efeitos e silenciou a música; a soma offline acrescentou a faixa no ganho padrão medido de −9,94 dB no bus Music, com as três camadas no balanço máximo. Isso representa um teste conservador de mascaramento. O pico da soma ficou abaixo do teto de −1,2 dBTP do jogo.

O primeiro arranjo deixava a harmônica do zumbido de 140–175 Hz abaixo da música em algumas janelas. Antes de produzir as outras faixas, a voz de motor, as cordas e o metal foram atenuados nessa região, preservando energia nos médios de 500 Hz a 2 kHz. A soma do Refino passou a ter 0,30% abaixo de 120 Hz e 22,99% em 500 Hz a 2 kHz.

Após o ajuste, as janelas de 500 Hz a 6 kHz tiveram margens mínimas de +3,41 dB em 24 golpes de lâmina, +13,05 dB em 3 bloqueios e +5,99 dB em 13 acertos. O zumbido principal de 70–90 Hz teve margem mínima de +31,99 dB nas 28 janelas sem eventos de combate. Sua harmônica de 140–175 Hz teve mediana de +6,33 dB e mínimo de −2,87 dB. Pelas medições os impactos e a frequência principal do zumbido permanecem legíveis. A conferência perceptiva continua no G-4c.

Para repetir a captura, crie `.preview/at95_final/` no worktree e use APPDATA isolado. Execute a Godot com `--resolution 640x360 --fixed-fps 30 --write-movie .preview/at95_final/duel.avi --quit-after 1040 res://tools/audio/music/duel_capture.tscn`, gravando stdout em `.preview/at95_final/capture.log`. Em seguida rode `python tools/audio/music/duel_mix.py .preview/at95_final art/source/audio/arena_refinery_mix.wav art/source/audio`.
