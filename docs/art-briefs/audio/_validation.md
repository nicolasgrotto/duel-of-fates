# Validação final do áudio 1.2

Data: 08/11/2026. Worktree: `C:/dev/dof-audio`, branch `audio/1.2`, a partir de `1.2`; commits de arte posteriores de `1.2` foram incorporados sem alterar seus arquivos. Godot 4.7.2, execução no worktree. `APPDATA` isolado por `cygpath -w /c/dev/dof-audio/build/v11_audit/userdata`; capturas usam `user://capture_progress.cfg`. Editor original preservado.

## Entrega por task

| Task | Entrega | Estado |
| --- | --- | --- |
| 28 | Dez fichas de direção, paleta synth, BPM/tom, motivo original e resposta Aurora/Eclipse, três intensidades | Pronta para revisão do autor |
| 29 | Pipeline offline, composições em dados, teste de menu de 30 s em WAV/OGG, hashes e orçamento | Pronta para revisão do autor |
| 30 | Abertura, menu, duas seleções, três temas de arena, vitória, derrota e Arcade final; trinta stems e recursos MusicData | Pronta para revisão do autor |
| 31 | 84 efeitos, incluindo 21 poderes/auxiliares, lâminas, contatos, UI, disparos e naves; timbre por arma | Pronta para revisão do autor |
| 32 | Crossfade de 0,8 s, rotas em dados, política de intensidade/resultados, pausa, mixagem e limitador | Pronta para revisão do autor |

O áudio apenas lê estado/eventos. Nenhum arquivo da simulação, telas, UI, lutadores, câmera, efeitos visuais ou ferramentas de arte foi alterado pelo áudio. As aprovações intermediárias foram reunidas no fim, conforme instrução do autor. Nenhum arquivo de task foi renomeado para DONE_. Nenhum push ou tag.

## Resultados

| Verificação | Comando/evidência | Resultado |
| --- | --- | --- |
| Música offline | `python tools/audio/music/render.py --verify` | 31 OGG (teste + 30 stems); PCM/OGG idênticos por SHA-256 em duas gerações |
| Teste de menu | `python tools/audio/music/render.py --track test_menu --verify` | 30 s, 1.323.000 amostras, WAV 44,1 kHz/16 bits; pico −6,28 dBFS |
| Efeitos offline | `python tools/audio/synth_audio.py --sfx --verify` | 84 WAV idênticos por SHA-256; todos abaixo de −1 dBFS; choque acima dos demais contatos em pico/RMS |
| Lógica de áudio | `godot --headless --path . res://tools/audio/test_audio.tscn` | 64 verificações, zero falhas |
| Suíte completa | `godot --headless --path . --script res://tools/run_tests.gd` | 987 testes da base combinada, zero falhas; código de saída 0; antes da atualização de Operações: 976/0 |
| Matriz, depois da suíte | `godot --headless --path . --script res://tools/simulate.gd -- --matrix all --duels 12 --difficulty hard` | **Contacts total: hit 50801, clash 2350, lock 105, press 1**, idêntico ao exigido |
| Nativo 1280×720 | `build/audio_native_720_final.log`, `audio_native_1280.json` | Zero falhas; uma fronteira do loop atravessada; 2316800 frames capturados; pico 0.365806 linear |
| Nativo 1920×1080 | `build/audio_native_1080.log`, `audio_native_1920.json` | Zero falhas; uma fronteira do loop atravessada; 2378240 frames capturados; pico 0.345644 linear |
| Trocas consecutivas de duelo | `build/audio_rematch.log` | Três entradas consecutivas com música ativa; nenhum player anterior preso |
| Export Web pós-commit | `bash tools/web/export_web.sh "$G" build/web` | `dof-c9e8c387.pck`: 12,853,028 bytes, 12,26 MiB; abaixo do orçamento |
| Chrome 1280×720 | `audio_web_1280.json`, `audio_web_console_1280.log` | Zero erros no console; reprodução em contexto de áudio ativo; pico 0.208405 linear |
| Chrome 1920×1080 | `audio_web_1920.json`, `audio_web_console_1920.log` | Zero erros no console; reprodução em contexto de áudio ativo; pico 0.210175 linear |

Matriz e suíte nunca rodaram juntas. As duas rodadas completas iniciais detectaram a declaração do packed array exportado; a correção final remove o inicializador, conforme a regra existente. Cinco testes de integridade passaram isoladamente antes da suíte de 976/0. Durante a matriz, `1.2` recebeu a expansão de Operações; esses commits foram incorporados e a suíte completa da base combinada foi executada depois de a matriz encerrar. O código do duelo usado pela matriz é idêntico nas duas bases. A Web foi exportada e auditada novamente com os commits incorporados.

## Reprodução e capturas

O servidor em `http://127.0.0.1:8000` serve `C:/dev/dof-audio/build/web`. Uma instância anterior da mesma porta respondia pela build antiga `dof-3fa889d4`; ela foi identificada e encerrada, preservando o servidor do worktree. A auditoria final conferiu o ID `dof-c9e8c387` no HTML antes de testar. Resultados obtidos da build antiga foram descartados.

Cada rodada final do Chrome permaneceu mais de 64 s no menu, cobrindo duas voltas completas de 30 s, e depois navegou entre seleções Aurora/Eclipse, incluindo trocas rápidas. Capturas de áudio reais em `build/audio_web_capture_1280_0.webm` e `audio_web_capture_1920_0.webm` (cerca de 79 s cada). A decodificação auxiliar por ffmpeg produziu um aviso de cabeçalho Opus no contêiner capturado; a captura e a reprodução no navegador não registraram erro. Essa gravação é evidência auxiliar, não um asset do jogo.

Folhas inspecionadas: `build/audio_native_sheet.png` e `build/audio_web_sheet.png`. As oito imagens Web têm exatamente 1280×720 ou 1920×1080. O nativo verificou abertura/menu, duas seleções, duelo, pausa/retomada e Operações. A música global desaparece ao entrar nas Operações, que mantêm seus players locais com os novos stems. Loop, volume zero, abafamento de Music/Effects/Ambience e preservação de Blades também são cobertos nos testes de áudio.

## Diagnósticos e limites

A suíte da base combinada termina com 987/0 e saída 0, mas a Godot emite diagnósticos de limpeza ao encerrar. Na rodada de áudio de 976 testes, havia 135 texturas do renderer Dummy, 6 Canvas, 3 CanvasItem, 838 ObjectDB e 302 recursos ainda em uso. O log anterior `C:/dev/gd-sw-duel-of-fates/build/v12/tests_t27.log` já registra os mesmos tipos de diagnóstico (135/6/3, 835 ObjectDB, 299 recursos). Os números da base combinada estão no log `audio_tests_combined.log`. Não foi feita uma refatoração da infraestrutura de encerramento dos testes. Os percursos nativos registram 12–17 RefCounted não liberados ao encerrar o recorder; esses avisos também ficam preservados nos logs. O teste específico de áudio de 64 verificações encerra sem esse aviso.

Não houve escuta humana pelo autor nesta execução. A medição de fronteira dos 31 OGG passa no limite de 0,004, e as capturas comprovam reprodução contínua, mas isso não certifica a ausência perceptiva de emenda. Clima, originalidade musical percebida, equilíbrio, timbres, conforto e continuidade auditiva de cada loop continuam na revisão final. Não foi medida estabilidade prolongada de FPS de todos os modos.

A lista única do autor está em [_revisao_final.md](_revisao_final.md), com 115 arquivos, localização no jogo, caminho de acesso e critério de escuta. Os próximos passos do áudio são essa revisão e eventuais ajustes solicitados; renomear as tasks e criar a tag somente após aprovação do autor.
