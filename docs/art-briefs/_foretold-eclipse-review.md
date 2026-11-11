# Predestinado Eclipse — revisão da task 60

15/11/2026. **Seleção técnica; aprovação do autor pendente.**

20 geradas / 16 selecionadas / 4 descartadas: 12 corpos e 4 peças. Nenhum idle adicional. Uma imagem por chamada, fontes originais intactas, 16 cópias canônicas conferidas byte a byte. Fontes PNG e folhas ficam locais conforme .gitignore.

Folhas locais: `art/source/foretold_eclipse/pilot_b/contact_sheet.html` e `contact_sheet.png`. Prompts completos e cada descarte em `art/source/foretold_eclipse/prompts.md`.

| Corpo | Tentativa selecionada | IoU |
| --- | --- | --- |
| guard | body_guard01.png | 0.903 |
| attack_1 | body_attack_101.png | 0.963 |
| attack_2 | body_attack_201.png | 0.904 |
| attack_3 | body_attack_303.png | 0.972 |
| defense | body_defense01.png | 0.871 |
| hit | body_hit01.png | 0.903 |
| walk_1 | body_walk_101.png | 0.986 |
| walk_2 | body_walk_201.png | 0.918 |
| walk_3 | body_walk_302.png | 0.968 |
| walk_4 | body_walk_402.png | 0.962 |
| dodge_1 | body_dodge_101.png | 0.963 |
| dodge_2 | body_dodge_201.png | 0.96 |

Checagem independente, sem escrita em assets: funções existentes `frames.body_frame` e `extract.check_part`, paleta e manequim próprios, sem mudar tolerâncias. **IoU 0,871–0,986, zero erros de peça nos 12 corpos.** JSON local com hashes: `pilot_b/verification.json`. Script de reprodução local: `python build/review_task60.py`. Isto não equivale à execução completa de `run.py frames foretold_eclipse`.

Descartadas preservadas: attack_301 (IoU 0,780), attack_302 (manchas claras lembram algarismos, apesar de IoU 0,943), walk_301 (grade detectada incorretamente, IoU 0,418), walk_401 (IoU 0,742).

Inspeção individual e folha PNG: sem texto, logo, emblema ou insígnia nas selecionadas; acabamento vinho, olho âmbar presente em todas, manga superior escura no slot Corpo. attack_303, walk_302 e walk_402 usam manequim como referência única e materiais no prompt: dobras mais simples, a conferir lado a lado com as demais. Brilho e formato do olho, identidade em movimento e sombreamento precisam da revisão humana. Sem retoque de fonte.

Não verificados: conversão completa/relatório de frames, peças convertidas e juntas/IK, persistência da emissão do olho após conversão, todos os trajes, enquadramento 720p/1080p, transições em movimento, desempenho e sensação jogando. Não executados Godot nem testes de simulação: somente fontes, sem integração ou regra de jogo alterada. O autor reservou a integração ao Claude Code. Nenhum arquivo em assets/characters/, data/, presentation/, simulation/, screens/ ou tools/ modificado por esta task.

Sem limite do plano sinalizado até o fim desta task. Próximo: task 56 (Sombra primeiro); integração do Eclipse pelo Claude Code após revisão. Nenhum DONE_.
