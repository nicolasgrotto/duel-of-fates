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

### Lote B — escuta e medições

[Manifesto do lote B](../../../tools/audio/music/manifest_at95_b.json) com hashes dos stems e dos WAV. OGG dos 9 temas: 9.28 MiB.

#### Lista de escuta

**Salinas de Vidro** (92 BPM, Si menor). Parciais de vidro no registro agudo e frases separadas por pausas abrem o horizonte. O violoncelo sustenta a linha enquanto os ataques secos se acumulam no fim do compasso. [WAV](../../../art/source/audio/arena_glass_salt_flats_mix.wav)

**Convés em Voo** (112 BPM, Dó menor). Motor adiantado e resposta ascendente no synth sugerem deslocamento constante. A percussão fecha a frase enquanto a trompa sustenta o vento por baixo. [WAV](../../../art/source/audio/arena_skyborne_deck_mix.wav)

**Cume Nevado** (70 BPM, Mi dórico). Sinos tardios, respostas descendentes e violoncelo em destaque. As pausas longas deixam o começo do compasso quase vazio. [WAV](../../../art/source/audio/arena_snowbound_peak_mix.wav)

**Cidadela do Eclipse** (84 BPM, Ré menor). A resposta descendente do Eclipse ocupa o registro médio. Trompa e violoncelo ampliam o salão, e o clímax dobra a resposta com metal e uma nota de sino. [WAV](../../../art/source/audio/arena_eclipse_citadel_mix.wav) · [WAV com clímax](../../../art/source/audio/arena_eclipse_citadel_climax_mix.wav)

**Forja de Magma** (116 BPM, Lá menor). Marteladas em subdivisões irregulares, ostinato de motor e motivo pinçado. O clímax soma trompa e sino às batidas da forja. [WAV](../../../art/source/audio/arena_magma_forge_mix.wav) · [WAV com clímax](../../../art/source/audio/arena_magma_forge_climax_mix.wav)

**Sombra Desperta** (120 BPM, Ré menor). O semitom interrompe o motivo curto e antecipa o ataque seguinte. O tímpano e o clímax de trompa tornam a ameaça mais próxima nos compassos cheios. [WAV](../../../art/source/audio/boss_awakened_shadow_mix.wav) · [WAV com clímax](../../../art/source/audio/boss_awakened_shadow_climax_mix.wav)

**Soberano** (92 BPM, Dó menor). Frase pontuada em arco, com trompa em destaque e cordas sustentando a cadência. A percussão marca passos largos e o clímax acrescenta outra chamada de metal. [WAV](../../../art/source/audio/boss_sovereign_mix.wav) · [WAV com clímax](../../../art/source/audio/boss_sovereign_climax_mix.wav)

**Ancião** (76 BPM, Sol dórico). O violoncelo conduz um tema descendente com a sexta dórica e sinos espaçados. Tímpano espaçado e trompa severa aumentam o peso da volta. [WAV](../../../art/source/audio/boss_elder_mix.wav) · [WAV com clímax](../../../art/source/audio/boss_elder_climax_mix.wav)

**Predestinado** (108 BPM, Ré menor/dórico). A chamada ascendente da Aurora alterna com a resposta descendente do Eclipse. A mesma faixa serve as duas variantes; o clímax combina metal e sino. [WAV](../../../art/source/audio/boss_foretold_mix.wav) · [WAV com clímax](../../../art/source/audio/boss_foretold_climax_mix.wav)

#### Medições da escuta

| Faixa | s | LUFS-I | dBTP | <120 | 120–500 | 500–2k | 2–6k | ≥6k | OGG MiB |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Salinas de Vidro | 80.87 | -20.00 | -7.45 | 0.18% | 66.82% | 30.94% | 1.96% | 0.10% | 1.19 |
| Convés em Voo | 72.86 | -20.00 | -8.79 | 0.96% | 67.48% | 31.00% | 0.52% | 0.03% | 1.07 |
| Cume Nevado | 102.86 | -20.04 | -6.55 | 0.15% | 62.36% | 35.89% | 1.53% | 0.08% | 1.07 |
| Cidadela do Eclipse | 88.57 | -20.02 | -7.14 | 0.84% | 74.94% | 23.90% | 0.26% | 0.06% | 1.11 |
| Cidadela do Eclipse + clímax | 88.57 | -19.34 | -6.71 | 0.72% | 72.23% | 26.78% | 0.23% | 0.05% | 1.11 |
| Forja de Magma | 72.41 | -19.99 | -9.70 | 0.09% | 89.52% | 10.22% | 0.14% | 0.03% | 0.91 |
| Forja de Magma + clímax | 72.41 | -19.92 | -9.66 | 0.09% | 88.89% | 10.84% | 0.15% | 0.04% | 0.91 |
| Sombra Desperta | 64.00 | -20.01 | -7.69 | 0.86% | 84.52% | 14.42% | 0.16% | 0.04% | 0.84 |
| Sombra Desperta + clímax | 64.00 | -20.04 | -7.94 | 0.86% | 83.47% | 15.42% | 0.21% | 0.04% | 0.84 |
| Soberano | 80.87 | -20.02 | -6.86 | 0.05% | 75.77% | 23.77% | 0.35% | 0.06% | 1.02 |
| Soberano + clímax | 80.87 | -19.36 | -6.47 | 0.04% | 70.92% | 28.63% | 0.35% | 0.05% | 1.02 |
| Ancião | 88.42 | -20.03 | -6.58 | 0.19% | 66.79% | 32.12% | 0.82% | 0.09% | 1.13 |
| Ancião + clímax | 88.42 | -19.77 | -6.65 | 0.18% | 64.24% | 34.65% | 0.85% | 0.09% | 1.13 |
| Predestinado | 71.11 | -20.02 | -7.37 | 0.85% | 62.30% | 35.90% | 0.89% | 0.07% | 0.94 |
| Predestinado + clímax | 71.11 | -19.52 | -6.88 | 0.75% | 61.05% | 37.32% | 0.81% | 0.06% | 0.94 |

As 15 faixas da AT-95 ocupam 16.57 MiB em OGG. O orçamento global de 44 MiB ainda inclui as faixas da AT-96; a compilação PCK com as referências finais fica para a AT-97.


## Produção híbrida 1.2b — AT-96 (30/11/2026)

16 temas, 40 stems e 10,05 MiB em OGG. A soma com a intensidade máxima foi de −20,11 a −20,03 LUFS. Pico verdadeiro máximo de −6,88 dBTP e maior salto na emenda de 0.0017811. Os médios de 500 Hz a 2 kHz representam 58,36% a 93,44% da energia nas somas verificadas.

O worktree `../dof-audio` guarda os WAV de escuta em `art/source/audio/` e as misturas de conferência com efeitos em `art/source/audio/review_at96/`. Os manifestos versionados ficam em `tools/audio/music/`.

Para reproduzir, execute `python tools/audio/music/render.py --track <lote> --verify` para `at96_modes`, `at96_side` e `at96_saga`. Gere a conferência com `python tools/audio/music/mode_mix.py --output <pasta-nova>`. As duas renderizações de cada faixa comparam hashes de MIDI, WAV e OGG.

Os ensaios com efeitos usam os WAV do jogo e eventos roteirizados a ganho nominal, sem panorâmica de câmera ou efeitos dinâmicos do barramento. `manifest_at96_effects.json` guarda os eventos, as janelas em frequência e as margens mínimas, P10 e medianas. Nas cenas narrativas, os sons de interface servem para conferir a legibilidade ao navegar.

Ouça primeiro a mistura de Naves. O disparo ficou em +0,03 dB, mas o escudo e o casco chegaram a −10,70 dB e −7,64 dB na banda de combate. Depois ouça Passagem da Forja e Telhados Suspensos, com acertos chegando a −10,97 dB e −10,91 dB, respectivamente. Na Infiltração, o alarme ficou pelo menos +4,18 dB acima da música. Compare a leitura dos efeitos com os WAV isolados.

Em seguida, compare as duas intros completas. As entradas seguem os tempos das pranchas em 0 / 6 / 11 / 16 / 22 / 27 s para Aurora e 0 / 6 / 11 / 17 / 22 / 27 s para Eclipse. Cada master de intro termina em 31,00 s.

| Faixa | Segundos | LUFS máximo | 500 Hz–2 kHz | WAV da faixa | WAV com efeitos |
| --- | ---: | ---: | ---: | --- | --- |
| Infiltração: furtividade, alerta e alarme | 95,45 | −20,07 | 88,38% | [WAV](../../../art/source/audio/mode_infiltration_mix.wav) | [Mistura](../../../art/source/audio/review_at96/mode_infiltration_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/mode_infiltration_effects_only.wav) |
| Incursão e Operação contínua: avanço em bloco | 80,00 | −20,06 | 90,28% | [WAV](../../../art/source/audio/mode_incursion_mix.wav) | [Mistura](../../../art/source/audio/review_at96/mode_incursion_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/mode_incursion_effects_only.wav) |
| Naves: pulso de travessia e pressão | 79,29 | −20,08 | 80,95% | [WAV](../../../art/source/audio/mode_space_mix.wav) | [Mistura](../../../art/source/audio/review_at96/mode_space_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/mode_space_effects_only.wav) |
| Caçadas sem tema de chefe: perseguição e clímax | 72,00 | −20,10 | 77,20% | [WAV](../../../art/source/audio/mode_hunt_climax_mix.wav) / [pré-clímax](../../../art/source/audio/mode_hunt_mix.wav) | [Mistura](../../../art/source/audio/review_at96/mode_hunt_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/mode_hunt_effects_only.wav) |
| Condutos do Refino: motor em síncope | 79,20 | −20,07 | 92,36% | [WAV](../../../art/source/audio/side_refinery_conduits_mix.wav) | [Mistura](../../../art/source/audio/review_at96/side_refinery_conduits_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/side_refinery_conduits_effects_only.wav) |
| Minas Cruzadas: intervalos ressonantes | 80,87 | −20,09 | 72,64% | [WAV](../../../art/source/audio/side_crossfire_mine_climax_mix.wav) / [pré-clímax](../../../art/source/audio/side_crossfire_mine_mix.wav) | [Mistura](../../../art/source/audio/review_at96/side_crossfire_mine_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/side_crossfire_mine_effects_only.wav) |
| Telhados Suspensos: contratempo pinçado | 71,54 | −20,08 | 82,65% | [WAV](../../../art/source/audio/side_suspended_rooftops_climax_mix.wav) / [pré-clímax](../../../art/source/audio/side_suspended_rooftops_mix.wav) | [Mistura](../../../art/source/audio/review_at96/side_suspended_rooftops_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/side_suspended_rooftops_effects_only.wav) |
| Passagem da Forja: chamadas em médios entre os impactos | 72,86 | −20,05 | 92,83% | [WAV](../../../art/source/audio/side_forge_passage_climax_mix.wav) / [pré-clímax](../../../art/source/audio/side_forge_passage_mix.wav) | [Mistura](../../../art/source/audio/review_at96/side_forge_passage_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/side_forge_passage_effects_only.wav) |
| Convés: figuras ascendentes e coro de parciais | 72,41 | −20,09 | 59,18% | [WAV](../../../art/source/audio/side_skyborne_deck_climax_mix.wav) / [pré-clímax](../../../art/source/audio/side_skyborne_deck_mix.wav) | [Mistura](../../../art/source/audio/review_at96/side_skyborne_deck_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/side_skyborne_deck_effects_only.wav) |
| Seção de chefe: ataque curto de metais e tímpano | 3,00 | −20,05 | 88,05% | [WAV](../../../art/source/audio/side_boss_sting_mix.wav) | [Mistura](../../../art/source/audio/review_at96/side_boss_sting_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/side_boss_sting_effects_only.wav) |
| Hub da Saga: preparação e pulso dos capítulos 7–9 | 96,67 | −20,11 | 59,51% | [WAV](../../../art/source/audio/saga_hub_mix.wav) | [Mistura](../../../art/source/audio/review_at96/saga_hub_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/saga_hub_effects_only.wav) |
| Intro Aurora: chamado em ré dórico | 31,00 | −20,08 | 82,60% | [WAV](../../../art/source/audio/saga_intro_aurora_mix.wav) | [Mistura](../../../art/source/audio/review_at96/saga_intro_aurora_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/saga_intro_aurora_effects_only.wav) |
| Intro Eclipse: resposta suspensa em ré menor | 31,00 | −20,03 | 93,44% | [WAV](../../../art/source/audio/saga_intro_eclipse_mix.wav) | [Mistura](../../../art/source/audio/review_at96/saga_intro_eclipse_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/saga_intro_eclipse_effects_only.wav) |
| Escolha da Saga: quinta e nona suspensas | 60,00 | −20,07 | 86,10% | [WAV](../../../art/source/audio/saga_choice_mix.wav) | [Mistura](../../../art/source/audio/review_at96/saga_choice_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/saga_choice_effects_only.wav) |
| Epílogo Aurora: resolução e perda | 74,12 | −20,09 | 64,01% | [WAV](../../../art/source/audio/saga_epilogue_aurora_mix.wav) | [Mistura](../../../art/source/audio/review_at96/saga_epilogue_aurora_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/saga_epilogue_aurora_effects_only.wav) |
| Epílogo Eclipse: resolução contida | 74,12 | −20,08 | 88,03% | [WAV](../../../art/source/audio/saga_epilogue_eclipse_mix.wav) | [Mistura](../../../art/source/audio/review_at96/saga_epilogue_eclipse_with_effects.wav) / [efeitos](../../../art/source/audio/review_at96/saga_epilogue_eclipse_effects_only.wav) |

A Godot com APPDATA isolado passou 68 verificações de áudio e carregou 40 streams de 16 recursos com duração, pitch e laço conforme os manifestos. A avaliação da sonoridade e a decisão do G-4c ficam com o autor. A integração e o PCK completo são verificados na AT-97.
