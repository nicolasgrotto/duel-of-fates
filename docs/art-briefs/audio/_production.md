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

## Refação da AT-96 — 30/11/2026

Os motivos, andamentos, formas e durações foram mantidos. A base volta a ter violoncelos graves, trompas em registro baixo e tímpanos. A melodia desceu uma oitava e os filtros atenuam a faixa de 1 a 4 kHz. Os stems foram conferidos em dois renders com hashes iguais. O lote ocupa 7,79 MiB em OGG.

Na soma em intensidade máxima, as 16 faixas ficaram entre −20,04 e −20,00 LUFS. Pico verdadeiro máximo −7,35 dBTP e salto máximo de emenda 0.0016650. Nas somas verificadas, 120–500 Hz ocupa de 57,72% a 74,85% e 500 Hz–2 kHz de 21,75% a 38,24%.

Cada ensaio reaplica os mesmos eventos e ganhos dos efeitos em até cinco trechos ao longo do master. As duas primeiras medições exibem as versões anterior e refeita no ganho nominal anterior. A terceira usa o ganho fixo de escuta indicado por faixa, com efeitos no mesmo volume e sem recuo por impacto. A menor margem prioritária foi +3,51 dB no ensaio final e −18,02 dB no ganho nominal. O ajuste fixo chegou a 22 dB em uma das faixas. Passos, pouso, motor e interface são mostrados para referência.

**Ouvir primeiro**

1. **Naves** · [mistura](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_space_with_effects.wav) · [nominal](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_space_nominal.wav) · [master](../../../../dof-audio/art/source/audio/at96_rework_final/modes/masters/mode_space_mix.wav)
2. **Passagem da Forja** · [mistura](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_with_effects.wav) · [nominal](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_nominal.wav) · [master](../../../../dof-audio/art/source/audio/at96_rework_final/side/masters/side_forge_passage_climax_mix.wav)
3. **Telhados Suspensos** · [mistura](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_with_effects.wav) · [nominal](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_nominal.wav) · [master](../../../../dof-audio/art/source/audio/at96_rework_final/side/masters/side_suspended_rooftops_climax_mix.wav)

O recuo breve de 4–6 dB previsto para a AT-97 acrescenta margem durante a partida. A escuta deve confirmar também a audibilidade da música no ganho fixo proposto para os modos. As misturas foram verificadas offline. A dinâmica durante uma partida e o PCK completo ficam para a integração.

### Casos que motivaram a refação

| Efeito | Entrega anterior, primeiro trecho | Refação no nominal, mínimo | Refação no ganho de escuta, mínimo |
| --- | ---: | ---: | ---: |
| Naves / escudo | −10,70 dB | −9,97 dB | +3,53 dB |
| Naves / casco | −7,64 dB | −5,98 dB | +7,52 dB |
| Forja / acerto leve | −10,97 dB | −9,52 dB | +11,98 dB |
| Telhados / acerto leve | −10,91 dB | −11,90 dB | +10,10 dB |
| Caçada / acerto forte | −4,98 dB | −6,03 dB | +10,47 dB |
| Incursão / acerto de disparo | −3,17 dB | −2,77 dB | +3,73 dB |

### Cinco bandas de energia por faixa

Valores percentuais em intensidade máxima, da primeira entrega para a refação.

| Faixa | <120 Hz | 120–500 Hz | 500 Hz–2 kHz | 2–6 kHz | ≥6 kHz | LUFS |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| `mode_infiltration` | 0,291 → 17,572 | 5,760 → 60,205 | 88,376 → 22,222 | 5,568 → 0,000 | 0,005 → 0,000 | −20,02 |
| `mode_incursion` | 0,002 → 3,272 | 4,414 → 68,844 | 90,280 → 27,884 | 5,300 → 0,001 | 0,004 → 0,000 | −20,01 |
| `mode_space` | 0,005 → 16,245 | 14,638 → 60,366 | 80,953 → 23,389 | 4,388 → 0,000 | 0,016 → 0,000 | −20,02 |
| `mode_hunt` | 0,004 → 3,405 | 11,147 → 71,792 | 77,198 → 24,802 | 11,632 → 0,001 | 0,018 → 0,000 | −20,01 |
| `side_refinery_conduits` | 0,059 → 5,083 | 3,330 → 57,723 | 92,363 → 37,193 | 4,243 → 0,000 | 0,005 → 0,000 | −20,00 |
| `side_crossfire_mine` | 0,005 → 3,872 | 15,306 → 71,369 | 72,639 → 24,758 | 12,030 → 0,002 | 0,020 → 0,000 | −20,01 |
| `side_suspended_rooftops` | 0,004 → 2,626 | 11,042 → 73,408 | 82,646 → 23,965 | 6,299 → 0,001 | 0,009 → 0,000 | −20,00 |
| `side_forge_passage` | 0,002 → 0,281 | 4,356 → 61,807 | 92,826 → 37,910 | 2,813 → 0,001 | 0,003 → 0,000 | −20,00 |
| `side_skyborne_deck` | 0,005 → 5,046 | 12,608 → 70,183 | 59,178 → 24,753 | 28,074 → 0,018 | 0,134 → 0,000 | −20,01 |
| `side_boss_sting` | 0,011 → 0,079 | 8,941 → 74,852 | 88,052 → 25,068 | 2,995 → 0,000 | 0,001 → 0,000 | −20,03 |
| `saga_hub` | 0,004 → 4,932 | 11,877 → 70,475 | 59,514 → 24,590 | 28,592 → 0,004 | 0,012 → 0,000 | −20,02 |
| `saga_intro_aurora` | 0,001 → 7,543 | 7,343 → 67,792 | 82,605 → 24,663 | 10,041 → 0,002 | 0,010 → 0,000 | −20,02 |
| `saga_intro_eclipse` | 0,012 → 5,121 | 4,308 → 68,482 | 93,440 → 26,397 | 2,238 → 0,001 | 0,001 → 0,000 | −20,00 |
| `saga_choice` | 0,037 → 9,625 | 6,538 → 66,262 | 86,102 → 24,112 | 7,313 → 0,001 | 0,010 → 0,000 | −20,04 |
| `saga_epilogue_aurora` | 0,000 → 7,248 | 3,720 → 70,986 | 64,009 → 21,754 | 32,236 → 0,013 | 0,035 → 0,000 | −20,03 |
| `saga_epilogue_eclipse` | 0,051 → 10,495 | 6,445 → 64,607 | 88,033 → 24,898 | 5,467 → 0,001 | 0,004 → 0,000 | −20,03 |

### Margens mínimas por efeito e faixa

Valores em dB. O ajuste indicado em cada faixa é constante no tempo e aplicado somente à música do WAV de escuta. Os três valores de cada efeito usam as mesmas posições da música. Os arquivos e os ganhos dos efeitos estão no manifesto.

| Faixa | Efeito | Antes nominal | Depois nominal | Depois no ganho de escuta |
| --- | --- | ---: | ---: | ---: |
| [mode_infiltration](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_infiltration_with_effects.wav) (−30,94 dB) | `step` | −25,60 | −23,03 | −16,03 |
| [mode_infiltration](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_infiltration_with_effects.wav) (−30,94 dB) | `suspicion` | +9,09 | +10,33 | +17,33 |
| [mode_infiltration](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_infiltration_with_effects.wav) (−30,94 dB) | `bolt_shot` | +10,24 | +12,63 | +19,63 |
| [mode_infiltration](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_infiltration_with_effects.wav) (−30,94 dB) | `bolt_deflect` | +6,02 | +11,78 | +18,78 |
| [mode_infiltration](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_infiltration_with_effects.wav) (−30,94 dB) | `alarm` | +4,18 | +5,42 | +12,42 |
| [mode_infiltration](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_infiltration_with_effects.wav) (−30,94 dB) | `bolt_hit` | −4,19 | −3,47 | +3,53 |
| [mode_infiltration](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_infiltration_with_effects.wav) (−30,94 dB) | `hit_light` | −6,98 | +0,79 | +7,79 |
| [mode_infiltration](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_infiltration_with_effects.wav) (−30,94 dB) | `power_repulse` | +4,66 | +6,82 | +13,82 |
| [mode_incursion](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_incursion_with_effects.wav) (−30,44 dB) | `suspicion` | +7,50 | +8,37 | +14,87 |
| [mode_incursion](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_incursion_with_effects.wav) (−30,44 dB) | `bolt_shot` | +10,61 | +11,86 | +18,36 |
| [mode_incursion](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_incursion_with_effects.wav) (−30,44 dB) | `bolt_hit` | −3,49 | −2,77 | +3,73 |
| [mode_incursion](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_incursion_with_effects.wav) (−30,44 dB) | `bolt_deflect` | +5,27 | +6,59 | +13,09 |
| [mode_incursion](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_incursion_with_effects.wav) (−30,44 dB) | `hit_heavy` | +1,79 | +2,80 | +9,30 |
| [mode_incursion](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_incursion_with_effects.wav) (−30,44 dB) | `bolt_reflect` | +14,72 | +15,78 | +22,28 |
| [mode_incursion](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_incursion_with_effects.wav) (−30,44 dB) | `power_repulse` | +3,23 | +5,71 | +12,21 |
| [mode_space](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_space_with_effects.wav) (−23,44 dB) | `space/engine` | −19,62 | −28,15 | −14,65 |
| [mode_space](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_space_with_effects.wav) (−23,44 dB) | `space/shot` | −1,46 | −0,31 | +13,19 |
| [mode_space](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_space_with_effects.wav) (−23,44 dB) | `space/charge` | +5,74 | +5,58 | +19,08 |
| [mode_space](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_space_with_effects.wav) (−23,44 dB) | `space/shield` | −10,70 | −9,97 | +3,53 |
| [mode_space](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_space_with_effects.wav) (−23,44 dB) | `space/hull` | −8,57 | −5,98 | +7,52 |
| [mode_space](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_space_with_effects.wav) (−23,44 dB) | `space/boost` | −3,37 | −1,37 | +12,13 |
| [mode_space](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_space_with_effects.wav) (−23,44 dB) | `space/explosion` | −9,67 | −7,50 | +6,00 |
| [mode_space](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_space_with_effects.wav) (−23,44 dB) | `space/missile` | −2,97 | −1,48 | +12,02 |
| [mode_hunt](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_hunt_with_effects.wav) (−26,44 dB) | `blade_hum` | +44,74 | +31,39 | +47,89 |
| [mode_hunt](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_hunt_with_effects.wav) (−26,44 dB) | `swing_heavy` | +4,08 | +3,66 | +20,16 |
| [mode_hunt](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_hunt_with_effects.wav) (−26,44 dB) | `block` | +3,30 | +3,29 | +19,79 |
| [mode_hunt](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_hunt_with_effects.wav) (−26,44 dB) | `power_thunder` | −4,29 | +0,73 | +17,23 |
| [mode_hunt](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_hunt_with_effects.wav) (−26,44 dB) | `hit_heavy` | −6,57 | −6,03 | +10,47 |
| [mode_hunt](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_hunt_with_effects.wav) (−26,44 dB) | `hit_light` | −13,04 | −12,76 | +3,74 |
| [mode_hunt](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_hunt_with_effects.wav) (−26,44 dB) | `block_heavy` | +5,45 | +6,23 | +22,73 |
| [mode_hunt](../../../../dof-audio/art/source/audio/at96_rework_final/review/mode_hunt_with_effects.wav) (−26,44 dB) | `power_pull` | +1,01 | +3,17 | +19,67 |
| [side_refinery_conduits](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_refinery_conduits_with_effects.wav) (−29,94 dB) | `jump` | +6,71 | +6,56 | +26,56 |
| [side_refinery_conduits](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_refinery_conduits_with_effects.wav) (−29,94 dB) | `land` | −14,53 | −13,39 | +6,61 |
| [side_refinery_conduits](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_refinery_conduits_with_effects.wav) (−29,94 dB) | `bolt_shot` | −2,67 | −1,56 | +18,44 |
| [side_refinery_conduits](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_refinery_conduits_with_effects.wav) (−29,94 dB) | `block` | +2,99 | +2,74 | +22,74 |
| [side_refinery_conduits](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_refinery_conduits_with_effects.wav) (−29,94 dB) | `swing_light` | +2,94 | +2,20 | +22,20 |
| [side_refinery_conduits](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_refinery_conduits_with_effects.wav) (−29,94 dB) | `hit_light` | −12,75 | −13,24 | +6,76 |
| [side_refinery_conduits](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_refinery_conduits_with_effects.wav) (−29,94 dB) | `power_repulse` | −7,59 | −8,01 | +11,99 |
| [side_refinery_conduits](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_refinery_conduits_with_effects.wav) (−29,94 dB) | `bolt_deflect` | −8,87 | −4,75 | +15,25 |
| [side_refinery_conduits](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_refinery_conduits_with_effects.wav) (−29,94 dB) | `bolt_hit` | −16,54 | −16,42 | +3,58 |
| [side_refinery_conduits](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_refinery_conduits_with_effects.wav) (−29,94 dB) | `hit_heavy` | −5,38 | −4,55 | +15,45 |
| [side_refinery_conduits](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_refinery_conduits_with_effects.wav) (−29,94 dB) | `block_heavy` | +5,38 | +5,51 | +25,51 |
| [side_crossfire_mine](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_crossfire_mine_with_effects.wav) (−30,44 dB) | `jump` | +6,28 | +5,21 | +25,71 |
| [side_crossfire_mine](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_crossfire_mine_with_effects.wav) (−30,44 dB) | `land` | −11,69 | −10,96 | +9,54 |
| [side_crossfire_mine](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_crossfire_mine_with_effects.wav) (−30,44 dB) | `bolt_shot` | +0,67 | +3,57 | +24,07 |
| [side_crossfire_mine](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_crossfire_mine_with_effects.wav) (−30,44 dB) | `block` | +3,07 | +6,34 | +26,84 |
| [side_crossfire_mine](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_crossfire_mine_with_effects.wav) (−30,44 dB) | `swing_light` | +5,06 | +5,56 | +26,06 |
| [side_crossfire_mine](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_crossfire_mine_with_effects.wav) (−30,44 dB) | `hit_light` | −12,36 | −13,30 | +7,20 |
| [side_crossfire_mine](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_crossfire_mine_with_effects.wav) (−30,44 dB) | `power_repulse` | −5,70 | −5,59 | +14,91 |
| [side_crossfire_mine](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_crossfire_mine_with_effects.wav) (−30,44 dB) | `bolt_deflect` | −8,01 | −2,98 | +17,52 |
| [side_crossfire_mine](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_crossfire_mine_with_effects.wav) (−30,44 dB) | `bolt_hit` | −17,77 | −16,72 | +3,78 |
| [side_crossfire_mine](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_crossfire_mine_with_effects.wav) (−30,44 dB) | `hit_heavy` | −5,81 | −1,50 | +19,00 |
| [side_crossfire_mine](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_crossfire_mine_with_effects.wav) (−30,44 dB) | `block_heavy` | +6,61 | +7,04 | +27,54 |
| [side_suspended_rooftops](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_with_effects.wav) (−31,94 dB) | `jump` | +6,38 | +4,46 | +26,46 |
| [side_suspended_rooftops](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_with_effects.wav) (−31,94 dB) | `land` | −13,07 | −13,16 | +8,84 |
| [side_suspended_rooftops](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_with_effects.wav) (−31,94 dB) | `bolt_shot` | −4,64 | +2,06 | +24,06 |
| [side_suspended_rooftops](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_with_effects.wav) (−31,94 dB) | `block` | +3,51 | +4,69 | +26,69 |
| [side_suspended_rooftops](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_with_effects.wav) (−31,94 dB) | `swing_light` | +3,61 | +1,80 | +23,80 |
| [side_suspended_rooftops](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_with_effects.wav) (−31,94 dB) | `hit_light` | −13,95 | −11,90 | +10,10 |
| [side_suspended_rooftops](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_with_effects.wav) (−31,94 dB) | `power_repulse` | −8,20 | −8,65 | +13,35 |
| [side_suspended_rooftops](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_with_effects.wav) (−31,94 dB) | `bolt_deflect` | −11,15 | −5,11 | +16,89 |
| [side_suspended_rooftops](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_with_effects.wav) (−31,94 dB) | `bolt_hit` | −17,62 | −18,02 | +3,98 |
| [side_suspended_rooftops](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_with_effects.wav) (−31,94 dB) | `hit_heavy` | −5,92 | −5,18 | +16,82 |
| [side_suspended_rooftops](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_suspended_rooftops_with_effects.wav) (−31,94 dB) | `block_heavy` | +4,23 | +6,61 | +28,61 |
| [side_forge_passage](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_with_effects.wav) (−31,44 dB) | `jump` | +7,92 | +7,54 | +29,04 |
| [side_forge_passage](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_with_effects.wav) (−31,44 dB) | `land` | −13,36 | −14,07 | +7,43 |
| [side_forge_passage](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_with_effects.wav) (−31,44 dB) | `bolt_shot` | −2,52 | −3,14 | +18,36 |
| [side_forge_passage](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_with_effects.wav) (−31,44 dB) | `block` | +3,01 | +4,45 | +25,95 |
| [side_forge_passage](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_with_effects.wav) (−31,44 dB) | `swing_light` | +3,74 | +3,75 | +25,25 |
| [side_forge_passage](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_with_effects.wav) (−31,44 dB) | `hit_light` | −12,89 | −9,52 | +11,98 |
| [side_forge_passage](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_with_effects.wav) (−31,44 dB) | `power_repulse` | −7,45 | −7,90 | +13,60 |
| [side_forge_passage](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_with_effects.wav) (−31,44 dB) | `bolt_deflect` | −8,44 | −6,85 | +14,65 |
| [side_forge_passage](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_with_effects.wav) (−31,44 dB) | `bolt_hit` | −17,15 | −17,99 | +3,51 |
| [side_forge_passage](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_with_effects.wav) (−31,44 dB) | `hit_heavy` | −5,89 | −7,25 | +14,25 |
| [side_forge_passage](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_forge_passage_with_effects.wav) (−31,44 dB) | `block_heavy` | +4,61 | +3,86 | +25,36 |
| [side_skyborne_deck](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_skyborne_deck_with_effects.wav) (−29,44 dB) | `jump` | +4,99 | +5,90 | +25,40 |
| [side_skyborne_deck](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_skyborne_deck_with_effects.wav) (−29,44 dB) | `land` | −11,51 | −9,16 | +10,34 |
| [side_skyborne_deck](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_skyborne_deck_with_effects.wav) (−29,44 dB) | `bolt_shot` | +0,86 | +5,70 | +25,20 |
| [side_skyborne_deck](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_skyborne_deck_with_effects.wav) (−29,44 dB) | `block` | +0,91 | +2,26 | +21,76 |
| [side_skyborne_deck](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_skyborne_deck_with_effects.wav) (−29,44 dB) | `swing_light` | +1,43 | +2,64 | +22,14 |
| [side_skyborne_deck](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_skyborne_deck_with_effects.wav) (−29,44 dB) | `hit_light` | −11,03 | −8,27 | +11,23 |
| [side_skyborne_deck](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_skyborne_deck_with_effects.wav) (−29,44 dB) | `power_repulse` | −7,86 | −4,91 | +14,59 |
| [side_skyborne_deck](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_skyborne_deck_with_effects.wav) (−29,44 dB) | `bolt_deflect` | −10,26 | −9,10 | +10,40 |
| [side_skyborne_deck](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_skyborne_deck_with_effects.wav) (−29,44 dB) | `bolt_hit` | −18,40 | −15,56 | +3,94 |
| [side_skyborne_deck](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_skyborne_deck_with_effects.wav) (−29,44 dB) | `hit_heavy` | −5,28 | −3,42 | +16,08 |
| [side_skyborne_deck](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_skyborne_deck_with_effects.wav) (−29,44 dB) | `block_heavy` | +8,36 | +12,28 | +31,78 |
| [side_boss_sting](../../../../dof-audio/art/source/audio/at96_rework_final/review/side_boss_sting_with_effects.wav) (−10,94 dB) | `hit_heavy` | −2,47 | +2,52 | +3,52 |
| [saga_hub](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_hub_with_effects.wav) (−9,94 dB) | `ui_move` | −27,13 | −24,86 | −24,86 |
| [saga_hub](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_hub_with_effects.wav) (−9,94 dB) | `ui_confirm` | −7,19 | −6,20 | −6,20 |
| [saga_hub](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_hub_with_effects.wav) (−9,94 dB) | `ui_back` | −9,62 | −4,52 | −4,52 |
| [saga_intro_aurora](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_intro_aurora_with_effects.wav) (−9,94 dB) | `ui_confirm` | −8,04 | −7,65 | −7,65 |
| [saga_intro_aurora](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_intro_aurora_with_effects.wav) (−9,94 dB) | `ui_back` | −13,01 | −11,62 | −11,62 |
| [saga_intro_eclipse](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_intro_eclipse_with_effects.wav) (−9,94 dB) | `ui_confirm` | −4,59 | −5,11 | −5,11 |
| [saga_intro_eclipse](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_intro_eclipse_with_effects.wav) (−9,94 dB) | `ui_back` | −8,51 | −9,16 | −9,16 |
| [saga_choice](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_choice_with_effects.wav) (−9,94 dB) | `ui_move` | −26,70 | −27,86 | −27,86 |
| [saga_choice](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_choice_with_effects.wav) (−9,94 dB) | `ui_confirm` | −6,22 | −7,09 | −7,09 |
| [saga_choice](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_choice_with_effects.wav) (−9,94 dB) | `ui_back` | −7,46 | −1,87 | −1,87 |
| [saga_epilogue_aurora](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_epilogue_aurora_with_effects.wav) (−9,94 dB) | `ui_confirm` | −5,38 | −3,39 | −3,39 |
| [saga_epilogue_aurora](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_epilogue_aurora_with_effects.wav) (−9,94 dB) | `ui_back` | −7,15 | −1,73 | −1,73 |
| [saga_epilogue_eclipse](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_epilogue_eclipse_with_effects.wav) (−9,94 dB) | `ui_confirm` | −5,42 | −5,34 | −5,34 |
| [saga_epilogue_eclipse](../../../../dof-audio/art/source/audio/at96_rework_final/review/saga_epilogue_eclipse_with_effects.wav) (−9,94 dB) | `ui_back` | −10,43 | −11,09 | −11,09 |

### Reprodução

No worktree de áudio, rode `python tools/audio/music/render.py --track at96_<lote> --verify --output <pasta-nova>/<lote>` para `modes`, `side` e `saga`. Depois rode `python tools/audio/music/mode_mix.py --renders <pasta-nova> --output <pasta-nova>/review --before-masters art/source/audio` para conferir as margens contra os WAV da primeira entrega.

### Verificação na Godot

Com APPDATA isolado, passaram 68 verificações na cena de áudio, 2 testes automatizados do filtro de áudio e a carga de 40 streams. A carga validou o pitch, os laços e a duração. A escuta humana fica para o G-4c.
