# Trajes sem capuz — revisão da task 56

15/11/2026. Seleção técnica; aprovação do autor pendente, sem DONE_. Fontes e folhas de contato locais conforme .gitignore. Uma imagem por pedido; fontes sem retoque. Integração reservada ao Claude Code (task 57).

## shadow

13 geradas / 12 selecionadas / 1 descartadas; IoU 0.913–0.998. Folha local: `art/source/shadow/pilot_b_c1/contact_sheet.html` (também PNG); hashes em verification.json. Tentativas e motivos completos em `art/source/shadow/prompts.md`.

| Pose | Tentativa | IoU |
| --- | --- | --- |
| guard | body_guard01.png | 0.926 |
| attack_1 | body_attack_101.png | 0.965 |
| attack_2 | body_attack_202.png | 0.985 |
| attack_3 | body_attack_301.png | 0.996 |
| defense | body_defense01.png | 0.913 |
| hit | body_hit01.png | 0.968 |
| walk_1 | body_walk_101.png | 0.963 |
| walk_2 | body_walk_201.png | 0.983 |
| walk_3 | body_walk_301.png | 0.998 |
| walk_4 | body_walk_401.png | 0.997 |
| dodge_1 | body_dodge_101.png | 0.988 |
| dodge_2 | body_dodge_201.png | 0.991 |
## mirror

23 geradas / 12 selecionadas / 11 descartadas; IoU 0.856–0.945. Folha local: `art/source/mirror/pilot_b_c1/contact_sheet.html` (também PNG); hashes em verification.json. Tentativas e motivos completos em `art/source/mirror/prompts.md`.

| Pose | Tentativa | IoU |
| --- | --- | --- |
| guard | body_guard02.png | 0.876 |
| attack_1 | body_attack_101.png | 0.907 |
| attack_2 | body_attack_202.png | 0.856 |
| attack_3 | body_attack_301.png | 0.876 |
| defense | body_defense03.png | 0.883 |
| hit | body_hit02.png | 0.865 |
| walk_1 | body_walk_103.png | 0.864 |
| walk_2 | body_walk_201.png | 0.894 |
| walk_3 | body_walk_301.png | 0.918 |
| walk_4 | body_walk_403.png | 0.93 |
| dodge_1 | body_dodge_103.png | 0.945 |
| dodge_2 | body_dodge_201.png | 0.86 |
## ember

15 geradas / 12 selecionadas / 3 descartadas; IoU 0.854–0.953. Folha local: `art/source/ember/pilot_b_c1/contact_sheet.html` (também PNG); hashes em verification.json. Tentativas e motivos completos em `art/source/ember/prompts.md`.

| Pose | Tentativa | IoU |
| --- | --- | --- |
| guard | body_guard01.png | 0.904 |
| attack_1 | body_attack_101.png | 0.854 |
| attack_2 | body_attack_201.png | 0.939 |
| attack_3 | body_attack_302.png | 0.953 |
| defense | body_defense01.png | 0.885 |
| hit | body_hit01.png | 0.895 |
| walk_1 | body_walk_101.png | 0.93 |
| walk_2 | body_walk_203.png | 0.952 |
| walk_3 | body_walk_301.png | 0.93 |
| walk_4 | body_walk_401.png | 0.871 |
| dodge_1 | body_dodge_101.png | 0.952 |
| dodge_2 | body_dodge_201.png | 0.861 |
## echo

17 geradas / 12 selecionadas / 5 descartadas; IoU 0.874–0.997. Folha local: `art/source/echo/pilot_b_c1/contact_sheet.html` (também PNG); hashes em verification.json. Tentativas e motivos completos em `art/source/echo/prompts.md`.

| Pose | Tentativa | IoU |
| --- | --- | --- |
| guard | body_guard02.png | 0.968 |
| attack_1 | body_attack_102.png | 0.971 |
| attack_2 | body_attack_202.png | 0.995 |
| attack_3 | body_attack_302.png | 0.963 |
| defense | body_defense02.png | 0.983 |
| hit | body_hit03.png | 0.879 |
| walk_1 | body_walk_102.png | 0.997 |
| walk_2 | body_walk_202.png | 0.961 |
| walk_3 | body_walk_302.png | 0.895 |
| walk_4 | body_walk_402.png | 0.948 |
| dodge_1 | body_dodge_102.png | 0.874 |
| dodge_2 | body_dodge_202.png | 0.996 |
## sovereign

12 geradas / 12 selecionadas / 0 descartadas; IoU 0.898–0.986. Folha local: `art/source/sovereign/pilot_b_c1/contact_sheet.html` (também PNG); hashes em verification.json. Tentativas e motivos completos em `art/source/sovereign/prompts.md`.

| Pose | Tentativa | IoU |
| --- | --- | --- |
| guard | body_guard01.png | 0.944 |
| attack_1 | body_attack_101.png | 0.969 |
| attack_2 | body_attack_201.png | 0.986 |
| attack_3 | body_attack_301.png | 0.959 |
| defense | body_defense01.png | 0.958 |
| hit | body_hit01.png | 0.978 |
| walk_1 | body_walk_101.png | 0.951 |
| walk_2 | body_walk_201.png | 0.898 |
| walk_3 | body_walk_301.png | 0.898 |
| walk_4 | body_walk_401.png | 0.909 |
| dodge_1 | body_dodge_101.png | 0.977 |
| dodge_2 | body_dodge_201.png | 0.952 |

## Verificação e limites

Total: 80 geradas / 60 selecionadas / 20 descartadas. Sessenta cópias canônicas byte a byte verificadas. Checagem individual pelas funções existentes frames.body_frame e extract.check_part, manequins poses_c1 próprios, sem mudar tolerâncias: IoU ≥ 0,85 e zero erros de peça nas selecionadas. Isto não equivale à execução completa de frames.

Inspeção individual e folhas comparativas: sem capuz nas selecionadas; Espelho e Eco sem máscara, cabeças genéricas calvas e olhos comuns; Sombra e Brasa com cabelo curto e olho âmbar. Nenhum texto ou símbolo identificado nas selecionadas. As quatro primeiras fontes de Eco tiveram fundo branco por erro de prompt e foram descartadas sem retoque; demais tentativas usam magenta. Espelho attack_201/hit01 foram descartadas por simplificar demais a roupa, apesar de IoU suficiente.

Não verificados: conversão completa, emissão/slot do olho após conversão, encaixe das peças de capa/máscara/gola do rig, braços/IK, transições em movimento, outros trajes, 720p/1080p e desempenho. Dobras e rostos precisam de aprovação humana. Nenhum Godot ou teste de simulação executado: fontes sem integração nem alteração de regras. Nenhuma escrita em assets/characters/, data/, presentation/, simulation/, screens/ ou tools/. Sem limite de imagens sinalizado. Próxima geração: task 58, Lince e Ancião confirmados.
