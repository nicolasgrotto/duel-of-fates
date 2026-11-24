# Prova do pacote Web sob demanda (CN-05, plano 06)

Data: 04/12/2026. Task: `build/1.3/cinematic_tasks/DONE_05_prova_do_pacote_web_claude.md`. Decisão do autor que motivou a prova: R-3 (cinemáticas num pacote separado, baixado sob demanda).

A prova foi feita fora do jogo, num projeto mínimo em `build/cn05/project/` (fora do git, com `.gdignore` para o projeto principal não varrer a pasta). Usa Godot 4.7.2 e o mesmo preset Web do jogo (sem threads, sem GDExtension), com uma única troca: o filtro de exclusão passa a ser `packdata/*`.

- **Pacotes:** três de teste, com uma textura de ruído (que não comprime) e um `.tres` cada: 2, 5 e 10 MiB.
- **Casos de erro:** um arquivo corrompido (300 kB aleatórios) e um caminho inexistente (404).
- **Onde rodou:** Chrome sem janela pelo `tools/web/web_drive.js`, com e sem GPU, servido em `http://127.0.0.1:8815/` (porta própria), e no executável da Godot no Windows.
- **Logs:** em `build/cn05/logs/`.

## Resposta às perguntas

| # | Pergunta | Resposta | Evidência |
| --- | --- | --- | --- |
| 1 | `ProjectSettings.load_resource_pack` funciona na Web sem threads? E no desktop? | **Sim, nos dois.** Os três pacotes montam, e a textura e o `.tres` de dentro deles carregam (`texture` 724², 1144², 1619²; `info` certo). Antes da montagem, o recurso não existe (`before_exists: false`) | `logs/run1_first/`, `logs/gpu_*`, saída do desktop em "Desktop" abaixo |
| 2 | Dá para montar direto do buffer baixado? | **Não.** A API só aceita caminho (`load_resource_pack(caminho, replace_files, offset)`). É preciso gravar em `user://` antes. **O `HTTPRequest.download_file` não grava na Web**: o download dá 200, mas o arquivo não aparece (tamanho −1, montagem falha). Gravando os bytes da resposta com `FileAccess` (`store_buffer`), funciona | Primeira execução (`download_file`) × segunda (`FileAccess`) |
| 3 | `user://` persiste entre recargas? | **Sim.** Na segunda visita, com o mesmo perfil do navegador, os três pacotes vêm do `user://` (IndexedDB), sem download, e montam de novo (`cached: true`). Cota não medida (30 MiB gravados sem erro) | `logs/run1/` (segunda visita) |
| 4 | Falhas: 404, sem rede, arquivo corrompido? | **404:** tratado (`code: 404`), sem erro na tela e nada gravado. **Corrompido:** `load_resource_pack` devolve `false`, sem travar; **mas o arquivo ruim fica no cache** e falha de novo na próxima visita. **Sem rede:** não testado separadamente; cai no mesmo caminho do erro de requisição (`result` ≠ 0), que a prova trata | Resultados `missing` e `corrupt` |
| 5 | Tempo de download e de montagem para 2, 5 e 10 MiB? | **Montagem:** 0–4 ms em todos os casos. **Carga da textura** depois de montar: 23–201 ms. **Download local com GPU:** 208 / 483 / 920 ms com o bloco padrão do `HTTPRequest` (64 KiB); **192 / 154 / 173 ms com `download_chunk_size` de 4 MiB**. Na Web sem threads, o bloco é lido uma vez por quadro, então o tamanho do bloco manda. Sem GPU (SwiftShader), o mesmo download leva 1,6 / 3,5 / 11,9 s. Pela internet, a banda real é que vai mandar: não medido aqui | `logs/gpu_default/`, `logs/gpu_chunk/`, `logs/run1_first/` |
| 6 | Como exportar pacotes por personagem? | **`--export-pack "<preset>" <arquivo>.pck`** com um preset `export_filter="resources"` e `export_files` listando os recursos do pacote. As dependências importadas (`.ctex`, `.import`, `.remap`) entram sozinhas. **Problema:** o pacote leva também `res://project.binary`, `.godot/uid_cache.bin` e `.godot/global_script_class_cache.cfg` do projeto | `logs/export_*.log`, lista de arquivos do `pack_small.pck` |
| 7 | Pages: tipo, origem, cache, limite? | O servidor serve `.pck` como `application/octet-stream`, que é o que o Pages faz com extensão desconhecida. É a mesma origem do jogo, então sem CORS. Com o hash no nome, o cache nunca prende versão velha. **Não medido:** o limite de tamanho do site no Pages e o tempo real de download pela internet. Conferir na primeira publicação com pacotes (CN-09) | `curl -I` no servidor local |
| 8 | Desktop: pacotes dentro do PCK principal ou ao lado? | Os dois funcionam. O mesmo `main.pck` exportado do preset Web roda no executável do Windows (`--main-pack`) e monta os mesmos pacotes pelo mesmo código (HTTP ou arquivo local). Os pacotes exportados com o preset Web servem no desktop, porque as texturas são Lossless | Saída do desktop abaixo |

### Desktop

`godot --headless --main-pack out/desktop/main.pck`, com `APPDATA` temporário e `CN05_BASE=http://127.0.0.1:8815/`:

- os três pacotes montados, com textura e recurso carregados;
- corrompido recusado e 404 tratado;
- download local de 23 a 56 ms; montagem de 2 a 3 ms.

## Arquitetura recomendada para a CN-09

1. **Serviço `core/cinematic_packs.gd`, sem autoload novo.**
   - O serviço cria um nó `HTTPRequest` próprio sob a raiz da árvore no primeiro uso. Assim o download sobrevive à troca de tela (o `SceneRouter` só libera a cena atual) **sem editar o `project.godot`**.
   - Se isso se mostrar frágil na implementação, aí sim um autoload, com o OK do autor.
2. **Download:**
   - `HTTPRequest` com `download_file` vazio e `download_chunk_size = 4 MiB`;
   - grava os bytes com `FileAccess.store_buffer` em `user://cinematics/<id>_<hash>.pck`.
3. **Montagem sempre com `replace_files = false`.** Cada pacote traz o `project.binary`, o `uid_cache.bin` e o cache de classes globais do projeto; com `true`, eles poderiam substituir os do jogo.
   - **Teste obrigatório na CN-09:** depois de montar um pacote real, as classes globais e os uids do jogo continuam os mesmos.
   - Se a exportação permitir tirar esses três arquivos do pacote, melhor; senão, `false` resolve.
4. **Validação:** o nome do arquivo carrega o hash do conteúdo, e o índice dos pacotes (no PCK principal, junto com o catálogo) traz o hash esperado.
   - Depois de baixar, conferir o hash.
   - **Se a montagem falhar ou o hash não bater, apagar o arquivo de `user://`** (a prova mostrou que o corrompido fica no cache).
   - Arquivos de hash antigo são apagados na limpeza.
5. **Estado por personagem:** `AUSENTE` → `BAIXANDO` → `PRONTO` ou `FALHOU`. Pré-busca na seleção de personagem, quando os dois lutadores estiverem escolhidos.
   - O resolvedor só conta como disponível o que estiver `PRONTO` e montado.
   - Sem pacote, vale a reserva (rig), nunca espera.
6. **Exportação:** um preset único `Cinematics` no `export_presets.cfg`, cujo `export_files` a ferramenta `tools/web/export_cinematic_packs.*` reescreve para cada personagem antes de cada `--export-pack`, devolvendo o arquivo como estava no fim. Isso evita 17 presets fixos no arquivo.
   - O preset `Web` ganha `assets/cinematics/*` (e as sequências que forem para os pacotes) no filtro de exclusão.
   - A ferramenta grava o índice com nome, hash e tamanho de cada pacote.
7. **Publicação:** o workflow do Pages roda a ferramenta depois do export e publica os pacotes ao lado do `index.pck`.
8. **Desktop:** o mesmo código. Na build de desktop (se houver), os pacotes podem ir dentro do PCK principal, e o serviço os trata como `PRONTO` de saída.

**Alternativa medida e descartada:** baixar PNG ou WebP soltos e criar texturas em tempo de execução. Não foi preciso, porque a montagem funciona; ela perderia a importação Lossless e os recursos `.tres` do pacote.

## Verificações pedidas no G-C2 (04/12/2026)

O autor aprovou a arquitetura em princípio e pediu inspeção de três pontos antes da aprovação definitiva. A prova foi refeita em `build/cn05/` com um índice de hash, um segundo projeto que exporta um **pacote hostil** e as comparações antes e depois da montagem, no desktop e na Web (Chrome com GPU, porta 8816). Saídas: `logs/desktop2.json`, `logs/web2_run/`. Os resultados foram iguais nas duas plataformas.

### 1. Segurança dos arquivos

O serviço da prova segue a arquitetura recomendada:

- índice `index.json` com nome de arquivo, sha256 e tamanho de cada pacote;
- nome conferido por `^[a-z0-9_]+[.]pck$` antes de qualquer acesso;
- gravação só em `user://cinematics/`;
- conferência do tamanho antes de gravar e do sha256 antes de montar;
- remoção do arquivo quando o hash ou a montagem falham.

| Caso | Resultado |
| --- | --- |
| Pacote certo (2, 5, 10 MiB) | Montado, textura carregada |
| Nome inválido no índice (`../evil.pck`) | **Recusado antes do download** (`unsafe or missing file name`) |
| Arquivo adulterado (bytes trocados, hash do índice de outro pacote) | **Recusado pelo hash e apagado** de `user://` |
| Arquivo corrompido com o hash certo no índice | A montagem falha sem travar; **arquivo apagado** |
| Arquivo inexistente no servidor (404) | Tratado; nada gravado |

O índice vem do mesmo servidor e da mesma origem que o jogo, então a confiança é a mesma do PCK principal. O hash protege contra arquivo truncado, corrompido ou trocado no cache, não contra um servidor comprometido (que já poderia trocar o próprio jogo).

### 2. Repetibilidade das exportações

| Arquivo | 1ª exportação | 2ª exportação |
| --- | --- | --- |
| `pack_small.pck` | `c2dfe79c1bb65264…` | `c2dfe79c1bb65264…` (igual) |
| `pack_mid.pck` | `3764f34b03b3afeb…` | `3764f34b03b3afeb…` (igual) |
| `pack_big.pck` | `70dcbcca1d69eec0…` | `70dcbcca1d69eec0…` (igual) |
| `main.pck` (PCK principal da prova) | `b98e9dfc7b3e3c3b…` | `90d593ad092b56a5…` (difere em 20 bytes) |

- **Pacotes só com texturas e `.tres`:** saem **idênticos byte a byte**, então o hash no índice é estável entre builds.
- **PCK principal da prova:** varia por um identificador de nó gerado na exportação da `main.tscn`, que foi escrita à mão, sem ids gravados. As cenas do jogo são salvas pelo editor.
- **Regra para a CN-09:** pacote de cinemática **não leva cena** (`.tscn`), só texturas e recursos. A ferramenta de exportação confere a repetibilidade exportando duas vezes no CI ou no `--check`.

### 3. Ausência de sobrescrita indevida

O pacote hostil traz `res://shared/value.tres` (que o jogo também tem, com outro conteúdo), uma classe global própria (`ConflictMarker`) e os caches do projeto de origem.

| Medida | Antes | Depois de montar com `replace_files = false` | Depois de montar com `replace_files = true` (só para mostrar o risco) |
| --- | --- | --- | --- |
| `res://shared/value.tres` | `main` | **`main`** (igual) | `pack` (substituído) |
| `global_script_class_cache.cfg` | `8141af38…` | **`8141af38…`** (igual) | `e5c4d4a5…` (substituído) |
| Classes globais | `ProbeMarker` | **`ProbeMarker`** (igual) | `ConflictMarker` (a do jogo some) |
| `uid_cache.bin` | `9016c6fa…` | **`9016c6fa…`** (igual) | `26b9e082…` (substituído) |
| `project.binary` | `2572c879…` | `2572c879…` | `2572c879…` |
| Arquivo novo do pacote (`conflict_marker.gd`) | não existe | existe | existe |

**Conclusões:**

- Com `replace_files = false`, nenhum arquivo do jogo é sobrescrito. O pacote só **acrescenta** caminhos novos.
- Com `true`, um pacote troca recursos, o cache de classes e o cache de uids do jogo. Por isso o `false` é obrigatório, e o teste dessa tabela entra na CN-09 com um pacote real.
- Como um pacote pode acrescentar caminhos, a ferramenta de exportação precisa de uma **lista de permissão**. Só entram:
  - `assets/cinematics/<id>/`;
  - `data/cinematics/sequences/<id>_*`;
  - `data/cinematics/victim_kits/<id>.tres`;
  - os arquivos que o próprio exportador acrescenta e que a montagem com `false` ignora (`project.binary`, caches, `.import`, `.remap`, os `.ctex` e os `.res` exportados).

  Nenhum script `.gd` vai no pacote. Pacote fora da lista falha na exportação.

## O que fica para depois

- Banda real e limite de tamanho do site no GitHub Pages (CN-09, na primeira publicação com pacotes).
- Teste de que o cache de classes e os uids do jogo continuam iguais depois de montar um pacote real (CN-09).
- Comportamento com o celular em rede lenta (CN-45).
