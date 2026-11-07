# Produ??o de ?udio 1.2

Data: 07/11/2026. Ambiente offline: Python 3.13, numpy 2.4.5, ffmpeg 8.0 (codificador libvorbis). N?o h? downloads ou servi?os no pipeline nem no jogo. numpy ? ferramenta de desenvolvimento j? usada pelo projeto; ffmpeg ? execut?vel local, n?o ? incorporado ? distribui??o.

Comando na raiz: `python tools/audio/music/render.py --track test_menu --verify`. A mesma entrada produz WAV e OGG com SHA-256 id?nticos em duas renderiza??es independentes. O manifesto versionado registra hashes, amostras, pico decodificado, emenda e tamanho. `--track all --verify` regenera todo o cat?logo. Stems mono alinhados, mestre PCM WAV de 44.100 Hz e 16 bits; jogo OGG Vorbis qualidade 3. Mestre do teste fica ao lado do OGG; mestres das faixas ficam em `art/source/audio/`, fora do export e regener?veis.

O teste dura exatamente 30 s e repete [0, 30). Composi??o e sementes em `compositions.json`. As caudas de notas e ecos somam circularmente; uma janela de 20 ms controla a descontinuidade na fronteira. Limite medido depois de decodificar Vorbis: |primeira ? ?ltima amostra| ? 0,004 (?48 dBFS). Cada stem tem exatamente a mesma contagem; pico individual e soma PCM abaixo de ?1 dBFS (alvo da soma ? ?3,74 dBFS). A emenda musical e a qualidade perceptiva dependem da escuta final nativa/Chrome.

Or?amento incremental Web: at? 12 MiB para novos OGG; at? 160 MiB para o PCK completo, considerando o tamanho da arte existente. Os mestres de produ??o ficam fora do export; o WAV do teste (2,65 MB) entra como refer?ncia exigida pela task 29. Medir o PCK real ap?s exportar; n?o confundir tamanho do reposit?rio com pacote Web.

| Material | Origem e licen?a | Atribui??o e verifica??o |
| --- | --- | --- |
| Composi??es, WAV e OGG novos | S?ntese e composi??o originais do projeto, mesma licen?a do projeto | Nenhum material externo; SHA-256 nos manifestos; data 07/11/2026 |
| numpy | Ferramenta local existente, BSD-3-Clause | N?o distribu?da no jogo; nenhuma amostra proveniente da ferramenta |
| ffmpeg/libvorbis | Ferramenta local de codifica??o | Execut?vel n?o distribu?do; OGG cont?m apenas ?udio pr?prio |

A aprova??o da faixa de teste e da dire??o ? item da revis?o final, por instru??o expressa do autor. N?o bloqueia a produ??o seguinte.

Serial OGG derivado do SHA-256 do mestre, com CRC de cada p?gina recalculado: o cont?iner tamb?m ? determin?stico. Verifica??o com duas renderiza??es completas: 1 OGG de 181.598 bytes, 1.323.000 amostras, 30 s. Pico e emenda decodificados no manifesto.

Cat?logo da task 30: dez composi??es, trinta stems OGG mais teste; total de 3.439.080 bytes OGG (3,28 MiB), abaixo dos 12 MiB reservados. Duas renderiza??es independentes conferem hashes PCM e OGG de todos os 31 arquivos. Recursos legados de duelo, chefe e arenas apontam para os novos stems mantendo as transposi??es existentes.

Ajuste final de mixagem: os ganhos de pad previstos na composi??o agora s?o aplicados por nota (0,13 / 0,055 / 0,025), preservando baixo, motivo e percuss?o. Teste de menu atualizado: pico ?6,28 dBFS e salto de emenda 0,000872 ap?s Vorbis. Manifestos do teste e cat?logo foram regenerados e comparados novamente.

Valida??o da integra??o: `godot --headless --path . res://tools/audio/test_audio.tscn` ? 64 verifica??es, zero falhas (pol?tica de intensidade/resultados, alinhamento de stems, loops, transi??es r?pidas, pausa, volumes e filtros). Relat?rio completo de integra??o ser? acrescentado ap?s su?te, matriz e Web.
