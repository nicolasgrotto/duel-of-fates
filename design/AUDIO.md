# AUDIO — Som e música

Segue [DESIGN.md](../DESIGN.md). Som e música são parte da sensação do duelo: o choque precisa ser **ouvido** tanto quanto visto.

> Implementado na fase 3: sons sintetizados (sem amostras) por `tools/audio/synth_audio.py`, barramentos, zumbido por personagem, disputa, abafar no parry perfeito e no K.O., música em três camadas (base, percussão, tensão) que abrem com a vida mais baixa, batida de vida baixa e ambiência da Plataforma de Refino. Fase 8: ambiência própria das dez arenas (`assets/audio/ambience/<arena>.wav`, 10 s em laço, 22 kHz), tema sagrado (Santuário, Floresta, Cume) e tema de chefe (Cidadela e os personagens com `CharacterData.theme`: Sombra Desperta, Soberano, Ancião e as duas variantes do Predestinado; o tema do adversário vence o da arena). A variação por arena vem de `MusicData.pitch` (transposição de até três semitons, que também muda levemente o andamento) sobre os três temas. No despertar do chefe, a música passa a tocar com pelo menos `ModesConfig.boss_music_floor` de intensidade (percussão e tensão abertas).

## Direção da versão 1.2 (decisão do autor)

> Substituída pela Direção 1.2b (abaixo) para as faixas novas, por decisão do autor de 26/11/2026.

**Só synth sombrio e atmosférico:** pads, baixos graves, drones, arpejos, coro sintético, percussão e impactos eletrônicos. **Sem camadas orquestrais e sem serviços pagos de música.** Produção por síntese em numpy e, se precisar, MIDI com sons de synth. Material de terceiros só com licença livre (CC0 ou permissiva), com licença e atribuição registradas em `ASSETS.md`; faixa sem licença confirmada não entra. Uma faixa de teste do menu, de cerca de 30 s, passa pelo autor antes das demais. Detalhes por faixa em `docs/art-briefs/audio/_direction.md`.

## Direção 1.2b — híbrida cinematográfica (decisão do autor, 26/11/2026)

**Substitui a "Direção da versão 1.2"** (só synth, sem camadas orquestrais) para toda faixa nova. O autor achou que as trilhas das fases não combinam com a atmosfera das lutas e escolheu, em 26/11/2026, a direção **híbrida cinematográfica**: synth sombrio mais orquestra virtual (cordas graves, metais contidos, coro sem sílabas e percussão grave), renderizada offline a partir de MIDI, com **um tema próprio por arena e por modo**. As faixas 1.2 que o autor aprovou continuam no jogo (abertura, menu, seleções, vitória, derrota, final do Arcade) até serem substituídas por faixas novas listadas no mapa. Registrada na AT-71 e aprovada pelo autor em 27/11/2026 (G-4a), com o leitor SFZ em numpy e o stem base em estéreo; a produção começa na AT-72.

**Continua valendo:**
- Tudo original. Nada da franquia, nem melodia, timbre ou progressão reconhecível. Nenhuma citação de obra existente.
- Mixagem e níveis da task 32 (Music −8 dB nominal, limitador no Master, prioridade golpes > poderes > corpo > ambiência > música), crossfade de 0,8 s e intensidade por vida.
- Stems sincronizados base / percussão / tensão, com o mesmo número de amostras e início no sample zero. Onde o modo pedir, um quarto stem de clímax ou de seção de chefe.
- Abafar no parry perfeito e no K.O.; recuo da música na disputa.
- Vinhetas de vitória e derrota sem loop.

**Muda:**
- **Transposição por velocidade deixa de ser variação.** `MusicData.pitch` volta a 1,0 em toda faixa nova; cada arena e cada modo tem composição própria. As faixas 1.2 transpostas saem quando a faixa própria da arena entrar (AT-95, AT-97).
- **Instrumentação:** além da síntese em numpy, amostras de orquestra de licença livre, tocadas por um renderizador offline a partir de MIDI.

**Licença de material de terceiros:**
- Só CC0 ou licença permissiva, conferida na página oficial no momento do uso.
- `ASSETS.md` registra URL, versão (tag ou commit), licença e SHA-256 do arquivo baixado.
- Sem serviço pago e sem gerador de música por IA. O renderizador e as amostras ficam na produção; o jogo só recebe os OGG renderizados.

**Escolha de amostras e renderizador (conferida em 27/11/2026):**

| Item | Escolha | Licença conferida | Versão e identificação | Uso |
| --- | --- | --- | --- | --- |
| Orquestra | **VSCO 2 Community Edition** (Versilian Studios), https://github.com/sgossner/VSCO-2-CE | CC0 1.0 Universal (arquivo `LICENSE` e metadados do repositório) | tag `1.1.0` (17/01/2019), commit `28092772094b2d9f1148d84cea97f4545b8c687d`; o SHA-256 de cada arquivo baixado entra no ASSETS na AT-72 | Cordas graves (Cello Section, Viola Section, Solo Contrabass), metais (F Horn, Tenor Trombone, Tuba), tímpanos, bumbo e gongo |
| Coro sem sílabas | Síntese própria (parciais com formantes, como na 1.2) | original | — | A biblioteca não tem coro |
| Renderizador (recomendado) | **Leitor SFZ mínimo em numpy**, dentro de `tools/audio/music/` | original | — | Lê o subconjunto de SFZ da biblioteca (amostra, faixa de notas e de velocidade, nota de referência, envelope de soltura, alternância) e mistura com a síntese atual. Nenhuma dependência nova |
| Renderizador (alternativa) | sfizz 1.2.3, `sfizz_render`, https://github.com/sfztools/sfizz | BSD 2-Clause | release 1.2.3 (14/01/2024); repositório arquivado em 21/06/2026 | Só se o leitor mínimo não der conta das articulações; executável local, nunca no jogo |
| Descartado | FluidSynth 2.6.3 | LGPL-2.1 | — | Lê SF2; a biblioteca escolhida é SFZ, e a conversão acrescentaria um passo sem ganho |

As amostras ficam fora do git e do export, em `art/source/audio/samples/` (local), baixando só as pastas usadas. Antes de baixar, conferir o espaço em disco: a biblioteca inteira tem 2,3 GB.

**Orçamento** (medido sobre os OGG atuais: mono, qualidade 3, cerca de 3,2 a 4,3 KB/s por stem):
- Faixa com laço: 60 a 120 s, média-alvo de 80 s. Stem base estéreo (estimativa 10 KB/s), percussão e tensão mono (4,5 KB/s cada): cerca de 1,5 MiB por faixa.
- 26 faixas com laço e 5 sem laço (ver o mapa): **até 44 MiB de música nova** em OGG. Hoje a música ocupa 3,28 MiB.
- **PCK da Web até 70 MiB.** O autor subiu o teto de 64 para 70 MiB em 03/12/2026, com a regra de retirar assets se o pacote passar disso. O teto anterior a 64 MiB era 160 MiB. A Web baixa o PCK inteiro antes de abrir, por isso o teto é mais baixo que o antigo. O PCK passou por três medições. Antes da limpeza, eram 75,8 MB. Depois da limpeza da AT-97, já com as camadas das onze arenas da AT-51, ficou em 69,7 MiB. Com as faixas de teste da AT-72 (`test_menu`, `test_refinery_hybrid`) fora do export, ficou em 67,0 MiB (`dof-d7021778`, 70.267.548 bytes). Essas faixas continuam no repositório como referência.
- Memória: no máximo duas faixas tocando (crossfade), cada uma com 3 ou 4 stems em streaming; o dado comprimido de uma faixa fica abaixo de 2 MiB.
- A AT-72 mede a faixa de teste e corrige a estimativa. Se o total passar do teto, todos os stems ficam mono, como na 1.2 (cerca de 30 MiB).
- Os WAV antigos `duel_*`, `boss_*` e `sacred_*` (cerca de 7 MiB, sem uso), as faixas transpostas por arena e as de seleção de lado saíram do projeto em 03/12/2026, com o OK do autor (`51e64fc5`).

**Mapa de faixas:** a tabela completa, uma linha por faixa, está em `docs/art-briefs/audio/_direction.md` ("Direção 1.2b"). É a fonte das AT-95, AT-96 e AT-97.

**Ganchos de dados (criados na AT-97).** Campo `music: MusicData` nos recursos abaixo. Vazio mantém o comportamento atual.

| Recurso | Quando vazio |
| --- | --- |
| `SideLevelData` | Música da arena da fase |
| Seção do Combate em plataformas (recurso de seção da AT-79) | Música da fase; a seção de chefe usa o stem de chefe da fase |
| `InfiltrationMissionData`, `BlasterOpsMissionData` | Faixa do modo (Infiltração ou Incursão) |
| `SpaceMissionData` | Faixa de Naves |
| `HuntData` | Tema do chefe (`CharacterData.theme`) ou faixa de Caçada |
| `SagaChapter`, `SagaBeat` | Faixa do modo da batida; o hub usa a faixa do hub |
| Cena da Saga (recurso de cena da AT-76) | Silêncio com ambiência da cena |

O Combate em plataformas passa a calcular a intensidade pelo estado da seção (travessia, encontro, pressão, chefe), e não pela vida de dois lutadores; a ambiência da arena continua tocando; a música para ao sair do modo. O menu do modo e o hub da Saga ganham rota de música.

### Produção 1.2b — faixa de teste da AT-72

Refino híbrido em 80 s, três stems a 44,1 kHz, base estéreo. Vorbis qualidade 2, 1,43 MiB no piloto. A soma de escuta em intensidade máxima mira −20 LUFS integrados e pico verdadeiro abaixo de −1,2 dBTP antes do bus de música. Medições do piloto: −20,03 LUFS, −6,15 dBTP e salto de emenda 0,00018114. A composição, os comandos, os hashes e a comparação de escuta estão em [Produção de áudio](../docs/art-briefs/audio/_production.md). G-4b aprovado em 30/11/2026 (Claude, por delegação do autor) por medição, sem escuta humana. A soma é muito grave (76% da energia abaixo de 120 Hz): cada faixa da AT-95 informa a energia por banda, e a primeira faixa de arena é conferida numa mistura com os sons de um duelo real, para os impactos e o zumbido continuarem legíveis. A escuta dos lotes é do autor (G-4c).

### Refação da AT-96 — decisão do autor em 30/11/2026

Os temas dos modos especiais e da Saga mantêm os motivos e retomam o peso de cordas, metais e percussão graves. Cada soma deve ter de 20% a 45% da energia entre 500 Hz e 2 kHz e pelo menos 20% entre 120 e 500 Hz. A melodia e os filtros deixam espaço entre 1 e 4 kHz. O master em intensidade máxima mira −20 LUFS e pico verdadeiro abaixo de −1,2 dBTP.

Nas misturas de conferência, a menor margem medida de golpes, acertos, bloqueios, escudo, casco, disparos e poderes sobre a música deve ser de pelo menos +3 dB. A medição usa os efeitos originais, em volume fixo e sem recuo da música por evento. A escuta e a decisão do G-4c ficam com o autor. Na AT-97, o recuo breve de 4 a 6 dB por impacto acrescenta margem durante o jogo.

### Integração da AT-97 — nível de combate (03/12/2026)

O G-4c da refação foi aprovado pelo autor em 03/12/2026. A redução fixa por faixa dos ensaios (até 22 dB) não foi para o jogo. Os ensaios usavam eventos roteirizados, mais fracos que os do jogo. A calibração usa um duelo real gravado pela Godot (`tools/audio/music/duel_capture.tscn`, Refino, semente 9501, 39 golpes, acertos, bloqueios e choques). `tools/audio/music/combat_level.py` soma cada faixa em intensidade máxima (base e percussão a 0 dB, tensão e clímax a −3 dB), em cinco pontos do laço. A banda medida vai de 500 Hz a 6 kHz. No ganho nominal (−9,94 dB no bus Music), a pior faixa ficou 8,30 dB abaixo da margem de +3 dB: Convés do modo de plataformas, com clímax. As arenas da AT-95 também precisam de 3 a 6 dB a menos. O resultado fica em `tools/audio/music/combat_level.json`.

- **Nível único de combate:** a música fica 8,5 dB abaixo do nominal enquanto houver luta. A regra vale para duelo, Caçada, Saga e Combate em plataformas, sempre que o `DuelAudio` está na cena. Com isso, todas as faixas medidas ficam acima de +3 dB, mesmo com o clímax aberto. O nível sobe e desce em 0,8 s. Vinhetas de resultado, menus, hub e cenas da Saga ficam no nominal.
- **Recuo por impacto:** 5 dB, com subida em 20 ms, 120 ms de espera e 350 ms de soltura. Vale para acerto, bloqueio, aparo, choque, quebra de guarda, início de disputa, poder que acerta e disparos que acertam, são bloqueados ou refletidos. Um impacto novo não reinicia o recuo do zero, e o nível segue contínuo.
- **Clímax:** o quarto stem das faixas de chefe, da Forja de Magma, da Cidadela, da Caçada e das fases longas toca a −3 dB. No duelo, abre com o piso de chefe (despertar ou anúncio do objetivo). No Combate em plataformas, abre só na seção de chefe. Uma faixa nova começa com o clímax fechado.
- **Combate em plataformas:**
  - piso de intensidade por seção: travessia 0, encontro 0,625, pressão 0,9 e chefe 1;
  - acima do piso, a intensidade segue a vida do protagonista e a do chefe, quando ele é o alvo. Inimigos fracos não abrem a música;
  - a vinheta `side_boss_sting` toca uma vez ao entrar na seção de chefe;
  - a ambiência da arena continua durante a fase;
  - vitória e derrota tocam com a árvore pausada pelo overlay;
  - a música para ao sair.
- Os valores ficam em `data/audio/music_mix.tres` (`MusicMixData`).

Os níveis nominais continuam os da task 32: Music −8, Ambience −20 e limitador em −1,2 dBFS.

## Regras

- **Tudo original**: efeitos gravados, desenhados ou sintetizados para o jogo, ou bibliotecas com licença compatível registrada em [ASSETS.md](../ASSETS.md). Nenhum som ou música da franquia, nem imitação reconhecível deles (o zumbido, a ignição e os temas clássicos não podem ser copiados nem "quase copiados").
- A música é **composição original**. O nome do jogo não autoriza citar nenhuma melodia existente.
- O áudio reage aos **eventos** da simulação, como os efeitos visuais.
- Posição estéreo segue o lutador na tela.
- Hit stop e câmera lenta afetam o som de forma coerente (o K.O. escurece e alonga o som; o parry perfeito abafa o mundo e deixa só a lâmina).

## Lâminas

- Na introdução individual, o som de ignição existente acompanha o início visível de cada lâmina; as duas pontas do Ceifador e as duas armas da Vespa soam nos respectivos tempos. O zumbido acompanha o comprimento aceso. Nenhum novo asset sonoro.

- **Zumbido** contínuo de cada lâmina: grave, levemente desafinado, com timbre próprio por personagem (a Forja mais grave, a Vespa mais aguda e dupla, o Ceifador com batimento de duas lâminas). Mais forte e mais agudo durante o golpe, com efeito de passagem (doppler) no arco.
- **Ignição** no começo do round e **desligar** no K.O. do derrotado (tom caindo).
- **Golpe**: "whoosh" elétrico; o forte é mais grave e longo.
- **Acerto**: estalo elétrico curto com um baque grave.
- **Bloqueio**: metálico e elétrico. **Bloqueio de forte** (`block_heavy`): o mesmo metal mais grave e mais longo, com um baque por baixo; fica entre o bloqueio e o acerto forte, abaixo do choque. **Choque**: o mais forte dos contatos. **Choque entre técnicas**: ainda mais grave e alto.
- **Parry**: tom metálico claro. **Parry perfeito**: tom claro com o mundo abafado por um instante.
- **Quebra de guarda**: estalo forte e descendente.
- **Golpe final**: baque grave, silêncio curto e a lâmina do derrotado apagando.
- **Lâmina arremessada**: zumbido girando que vai e volta.

- **Variações de impacto** (task 29): `hit_light`, `hit_heavy`, `block`, `block_heavy` e `clash` têm três arquivos cada (o original e `_2`, `_3`), com o mesmo nível de pico e timbre levemente deslocado (parciais e baque de ±3 a 6%, estalos de outra semente). `SoundBank.variants` lista os arquivos; `AudioDirector.play` sorteia um com o RNG global da Godot, só na apresentação, nunca com o da simulação. A variação de altura de ±5% continua por cima.

## Disputa de lâminas

Atrito elétrico contínuo que cresce em volume e brilho com o tempo da disputa; batida metálica curta com baque grave a cada pressão; no desfecho, a lâmina que escapa (vitória) ou um raspão curto e agudo (empate). Para no desfecho, na pausa e ao sair do duelo.

## Corpo e movimento

### Operações de blaster (task 16)

Task 18 reutiliza confirmação de UI para onda/fase, impacto metálico para barreiras/torres, tiros existentes para aliados e camadas industriais durante combate. Sem novas amostras ou música. Pausa/sair continuam suspendendo e liberando players locais; volume ouvido não interfere em percepção ou objetivos.

Reutiliza exclusivamente o banco original: tiro/desvio/devolução/acerto `bolt_*`, esquiva e confirmação de precisão existentes, sons de Repulsão/Puxão/Barreira e impacto metálico para cobertura. Preparação inimiga usa o aviso curto existente da Infiltração; supera passos em volume, sem novo áudio ou imitação de franquia. Superaquecimento usa a recusa seca uma vez na entrada, nunca a cada tick segurado. Música e ambiência industriais existentes; pausa suspende áudio local e sair encerra seus players. Áudio consome eventos e não altera percepção, calor ou preparação.

### Infiltração (tasks 10–12)

Passos metálicos por eventos de distância percorrida, com ritmo maior ao correr e volume menor em furtivo; nunca ruído sonoro que altera a simulação. Golpe, impacto, zumbido e disparos reutilizam os sons originais do banco (`swing_light`, `hit_light`, `blade_hum`, `bolt_shot`, `bolt_deflect`, `bolt_reflect`, `bolt_hit`), sem amostras novas na task 10. Som de deflexão claro, devolução com tom ascendente. Prioridade: disparo próximo/defesa > passos > ambiência. Pan segue a posição no quadro, sem mudar regras.

Na task 11, a detecção recebe eventos de ruído da simulação, e não o volume ouvido. Suspeita usa um aviso curto e alerta um padrão pulsado original; alarmes contínuos pertencem à task 11 e serão sintetizados/registrados quando implementados. No treino o alarme fica inativo, sem sirene ou música nova. Pausa silencia o zumbido; sair libera o player do modo.

Task 11: passos dos inimigos reutilizam o metal existente. Aviso de suspeita curto e sirene pulsada de 1 s são sintetizados por `infiltration_sounds` em `synth_audio.py`, sem amostras; sirene local do modo repete somente com alarme ativo. Música usa as três camadas do tema original de duelo: baixa intensidade em furtividade, maior com inimigos alertados, máxima no alarme. Pausa suspende música/sirene/zumbido e sair encerra os players locais. A música não altera o duelo nem a simulação.

Task 12: briefings e resultados reutilizam os sons de navegação; copiar informação e recrutar reutilizam `ui_confirm`. Não há música ou amostra nova. As camadas locais cessam ao abrir o resultado. A sirene segue o estado atual; a classificação Furtivo/Direto usa o histórico determinístico, sem depender do áudio.

### Duelo

Passos por superfície (metal, água, pedra, neve, sal, musgo), tecidos e capas, pulo e aterrissagem, esquiva (whoosh curto e agudo), esquiva de precisão (sopro curto subindo e toque agudo suave), empurrão (impacto surdo), exaustão (sopro grave descendente, baixo), ferimento (impacto forte com camada grave), ação recusada (som seco curto).

## Combate de naves (task 13)

Sete sons originais por `synth_audio.py::space_sounds`, com semente local e sem amostras: motor em laço discreto de 1 s (grave estável com ar filtrado), tiro seco de 0,10 s, preparação ascendente de 0,30 s, impulso de 0,28 s, escudo vítreo curto de 0,18 s, impacto metálico de 0,16 s e explosão grave de 0,42 s. Sem sons reconhecíveis de naves de outra obra. Volume: dano/aviso acima do motor, tiros abaixo das lâminas do duelo. Banco local com vozes pré-alocadas, barramentos Effects/Ambience já existentes; posição estéreo segue o quadro. Motor sobe apenas com propulsão/impulso. Pausa suspende motor e encerra efeitos pendentes; sair libera tudo. Sem música nova nesta etapa. Som e VFX só consomem estados/eventos, nunca controlam o voo.

Task 14 reutiliza o banco de voo e acrescenta apenas `space/missile.wav`, sopro grave curto de 0,24 s com semente local e envelope, sintetizado sem amostras. Tiros de leque mantêm o timbre existente; interceptação reutiliza impacto de casco. A preparação avisa antes de míssil ou leque. Sem trilha nova ou imitação de som de franquia. Resultado/sair encerra vozes locais; pausa silencia motor e efeitos, e opções globais de volume continuam valendo.

## Poderes

Cada poder tem uma identidade sonora reconhecível e curta:

- **Repulsão**: estouro de ar comprimido. **Repulsão Suprema**: estrondo grave.
- **Puxão**: sucção que se fecha. **Arremesso**: rocha arrancando, voo, impacto. **Fratura**: ronco de rocha correndo e explosões curtas (só o acerto tem som próprio, para não virar ruído).
- **Truque Mental**: dois tons quase iguais descendo (batimento) sobre um grave curto.
- **Barreira**: zumbido de campo; clareia ao absorver. **Santuário**: acorde subindo; quebra como vidro.
- **Absorção**: inspiração descendente. **Cura**: tom quente subindo. **Foco**: tom limpo e calmo.
- **Raio**: crepitar elétrico contínuo com estalos por pulso. **Estrangular**: pressão grave e sufocada. **Congelar**: cristalização e estalo ao quebrar.
- **Tempestade**: crepitar subindo na invocação, trovão longo, estalo curto em cada marca, estalo seco com estrondo em cada raio.
- **Telecinese em Massa**: ronco subindo, rocha rachando, assobio descendo a cada marca, estrondo no impacto.
- **Ira**: tom grave crescente; cada armadura gasta, baque grave rasgado.
- **Dreno**: sucção grave. **Arsenal**: ronco subindo, lançamento cortante, bloqueio metálico.
- **Corte Projetado**: corte com zumbido subindo; devolução com tom metálico claro.
- **Resistido**: impacto abafado numa "parede".

> Implementado na fase 5: todos os sons acima sintetizados em `assets/audio/powers/` (Fratura, Tempestade e Telecinese têm som na invocação, nas marcas e nos impactos; a Barreira, o Raio e o Dreno são loops enquanto o canal dura). Prioridade de mixagem: poderes 3 dB abaixo dos golpes.

## Interface

Tique curto ao navegar, tom curto ao confirmar, tom de voltar, som de ação recusada. Segredos da abertura: acorde grave (O Equilíbrio) e arpejo claro subindo (O Guarda-roupa).

## Música

- Trilha original, épica e tensa: percussão, cordas graves, metais contidos e, se a produção permitir, coro. Cada arena com um tema ou variação própria, e a música do menu e da História com identidade.
- **Música dinâmica** em camadas: quanto menor a vida do lutador mais ferido, mais a música abre (mais camadas, filtro mais claro, percussão mais presente) e mais aparece uma camada de tensão. Volta ao normal ao sair do duelo.
- **Batida com vida baixa**: com o jogador abaixo de 25% de vida, um "tum-tum" grave a cada ~0,9 s (em 2 jogadores, segue quem tiver menos vida).
- **K.O.**: a música abaixa (silêncio curto) e volta depois.
- **Disputa de lâminas**: a música recua para dar espaço ao atrito.
- **Chefe**: tema próprio para a Sombra Desperta, o Soberano, o Ancião e o Predestinado; o despertar do chefe muda a camada.

## Ambiência por arena

Vapor e ecos metálicos (Refino), água e gotas (Santuário), gotejar e ressonância de cristal (Mina), chuva e cidade distante (Telhado), silêncio quase total e zumbido de estrutura (Anel), insetos e folhas (Floresta), vento quente e areia (Salinas), vento forte e motores (Convés), nevasca e sinos distantes (Cume), salão vazio e reverberação longa (Cidadela).

## Voz

Fora do escopo inicial: as falas são texto. Se entrar voz no futuro, em PT-BR e EN, com elenco original e registro em ASSETS; sem imitar vozes de atores da franquia.

## Mixagem e opções

Barramentos separados para música, efeitos, interface e ambiência, com volumes nas Opções e opção de desligar som e música. Prioridade de mixagem: golpes e defesas > poderes > corpo > ambiência > música.

## Finalizações em etapas

Cada coreografia de finalização (`FinisherMotion`) traz uma lista de deixas de som (`FinisherCue`: instante, som do banco, volume e tom). Quem corta emite a deixa (`FighterView.finisher_cue`) e o `DuelAudio` toca o som. Só sons já existentes no banco: golpes (`swing_light`, `swing_heavy`), acertos (`hit_light`, `hit_heavy`), o puxão (`power_pull`), a ignição e o apagar da lâmina emprestada (`ignition`, `extinguish`). O estilo do personagem estica as deixas junto com a animação.

## Cinemáticas (versão 1.3)

Plano 06 §5.10.

- **Deixas por tick.** Cada cinemática traz as suas deixas de som (tick, som do banco, volume, tom, barramento), disparadas uma vez. Deixas puladas não tocam; as de restauração (música, abafamento) sempre voltam ao normal.
- **Finalização cinemática:**
  - as deixas da finalização do rig, que segue escondida, ficam mudas;
  - o som do nocaute continua;
  - abafamento e música baixa duram até o fim da cinemática.
- **Ignição uma vez só:** o som da ignição é da cinemática, e o rig aceso depois dela não toca de novo.
- **Música** (D-C18, decisão do autor de 04/12/2026): nível nominal durante a intro, nível de combate quando a luta começa. Vinhetas avaliadas depois, na CN-44.
- **Sons novos** só pelas ferramentas de síntese do projeto, com linha no ASSETS. Nada da franquia.

### Instinto Superior

Ativação: acorde breve e claro em três parciais, com sopro suave; cada esquiva: sopro lateral curto com dois tons discretos, distinguível da esquiva de precisão comum. Sons originais gerados por funções próprias em tools/audio/synth_audio.py, sem amostras. Volume de poder abaixo das lâminas, sem abafar o mundo e sem loop permanente.

### Singularidade Devastadora (task 05)

Quatro amostras originais em synth_audio.py::singularity_sounds, com semente própria: criação grave ascendente (power_singularity), extração curta de pedra e ar (power_singularity_extract), arremesso com queda de frequência (power_singularity_throw), impacto grave seco (power_singularity_impact). A marca reaproveita power_mark_tick; cada onda aciona o aviso, cada extração seu estalo. Sem loop adicional, ruído de franquia ou dependência externa. Volume/canais do DuelAudio existentes; efeitos reduzidos não removem os avisos sonoros.

### Disparos (task 06)

Task 15: armas de coldre reutilizam os sons originais de disparo, impacto e desvio; `BlasterData` referencia os ids existentes e `BoltData.pitch` define afinação. Sem novos arquivos de áudio ou som durante o saque silencioso.

Quatro sons originais em `synth_audio.py::bolt_sounds`, com semente própria: tiro seco e curto com queda rápida de frequência (`bolt_shot`), desvio na lâmina como um chiado curto e metálico (`bolt_deflect`), devolução com o chiado e um tom ascendente (`bolt_reflect`), acerto abafado e curto (`bolt_hit`). Nenhum lembra o som de armas da franquia: sem o "pew" ressonante com mola. Volume abaixo das lâminas.

Família Versáteis (tasks 07 e 08): os personagens usam os mesmos sons, com afinação por disparo (`BoltData.pitch`): a Corsária um pouco mais grave (0,92), o Lince mais agudo e seco (1,12). A Rajada Desestabilizadora reaproveita os sons de disparo e de golpe.

## Produção synth 1.2 — tasks 28–32

Direção detalhada em `docs/art-briefs/audio/_direction.md`: paleta exclusivamente eletrônica de pads seno/FM, baixos saturados, drones, arpejos, coro sintético sem sílabas e percussão de osciladores/ruído. Faixa de 64–120 BPM, centro em Ré menor com abertura dórica em Aurora. Motivo original 0, 7, 10, 2; resposta Eclipse 0, -2, -5, -10. Esta direção substitui a instrumentação antiga da seção Música. Base/percussão/tensão correspondem a normal/vida baixa/clímax e conservam início e duração em amostras.

Por instrução do autor em 07/11/2026, as aprovações de direção, teste do menu e faixas serão feitas juntas no fim das tasks 28–32. O teste de 30 s não bloqueia a task 30. Nenhuma task será renomeada para DONE_ antes da aprovação final.

## Efeitos synth 1.2 — task 31

As identidades de cada poder e seus IDs permanecem no banco. Revisão por síntese: núcleo escuro com saturação suave, ressonância FM por arquivo derivada do hash do caminho, transientes com rampas de 3 ms e caudas controladas. Loops têm valor de fronteira igualado em 20 ms. Toda fonte continua sendo oscilador/ruído original com semente; não há amostra externa.

Picos de arquivo: choque −1,52 dBFS; forte −4,29; rápido −6,56; bloqueio −7,33; parry −6,20; perfeito −5,19; poderes em geral −6,02; UI −13,98; loops −11,06. O choque também tem RMS maior que os demais contatos, medido pelo gerador. Timbres dos lutadores continuam em `WeaponData.hum_pitch` e `hum_detune`; o segundo oscilador de apresentação fica 6 dB abaixo do principal quando há desafinação.

Regenerar e verificar duas execuções: `python tools/audio/synth_audio.py --sfx --verify`. `tools/audio/sfx_manifest.json` registra cada WAV, SHA-256, pico, RMS, duração e fronteira. A tarefa de escuta inclui distinguir cada um dos 21 poderes e seus auxiliares, todas as vozes da UI e o choque acima dos outros contatos no jogo.

## Integração e níveis 1.2 — task 32

Crossfade linear de 0,8 s; stems sincronizados mantêm fase durante mudanças de intensidade de 2,5 s. Menor vida de 100% abre somente base; 25% abre percussão e parte da tensão; 0% ou piso de chefe 1 abre o clímax. Vinhetas de vitória/derrota não repetem; final do Arcade repete. As arenas continuam com transposição de até três semitons.

Níveis nominais, antes do volume escolhido nas Opções: Master 0 dB (limitador em −1,2 dBFS), Music −8, Effects 0, Blades −3, Interface −4, Ambience −20. Music recebe ainda o volume padrão 8/10. Poderes permanecem 3 dB abaixo dos contatos no DuelAudio. A disputa reduz a música em 8 dB; K.O. reduz e abafa; parry perfeito abafa Effects/Ambience/Music e mantém lâminas claras. Pausa conserva o relógio da música; resultado toca enquanto o duelo está suspenso.

Menus e abertura usam tabelas em `data/audio/`. Menu, escolha de personagem, oponente e cenário compartilham a faixa de menu, sem reiniciar o loop. Destaques e etapas da preparação não mudam a composição. A entrada na partida mantém a identidade musical do modo ou arena; resultados conservam suas vinhetas. As faixas de seleção produzidas ficam disponíveis para uma futura distribuição entre modos, sem alternância por personagem. Operações preserva sua direção local por alerta/alarme com os novos stems industriais; não há duas trilhas ao entrar. Não foi alterada a apresentação visual.

### Retorno de escuta do autor (08/11/2026)

As músicas foram bem recebidas pelo autor. Nos duelos, ele relatou ambiência áspera e alta, mascarando a trilha. As composições e o volume de Music são preservados; Ambience recua 10 dB, de −10 para −20 dB nominais, para ficar atrás da música e dos contatos. A aprovação musical não encerra a revisão da mixagem. Eventos de seleção só podem mudar a faixa enquanto a tela de seleção for a cena atual; chamadas atrasadas de uma tela anterior não substituem o tema do duelo.
