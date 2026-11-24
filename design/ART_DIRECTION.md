# ART DIRECTION

Identidade visual do jogo. Segue [DESIGN.md](../DESIGN.md). Efeitos em [VFX.md](VFX.md); interface em [UI_UX.md](UI_UX.md).

## Identidade

O jogo deve transmitir: duelo cinematográfico, velocidade elegante, peso nos golpes, tensão, atmosfera sci-fi, contraste forte e combate de alto nível. A cena é escura; a luz e a cor saturada pertencem às lâminas.

Referências de **sensação** (nunca de assets): duelos de lâmina cinematográficos de ficção científica (coreografia veloz, acrobacia, cenários industriais e templos enormes, a lâmina iluminando rostos), duelos de samurai do cinema (tensão antes do golpe), Sekiro e For Honor (defesa no tempo certo), Nidhogg e Limbo (silhuetas fortes em cenários escuros), concept art sci-fi industrial e fotografia com neon em ambiente escuro.

## Técnica de apresentação

- O **duelo acontece num plano 2D lateral**. A câmera do duelo é lateral; profundidade é cenário. Infiltração e naves têm a exceção top-down autorizada em DESIGN, "Além do duelo".
- **Técnica decidida: pixel art sci-fi com esqueleto** (decisão da migração para pixel art; a versão em alta definição está na tag `phase-5-hd`). O mundo inteiro (arena, lutadores, lâminas, poderes e efeitos) é desenhado **nativamente numa grade de pixels baixa** e ampliado sem suavização. Não é um filtro sobre a arte em alta definição: cada peça é pintada direto na grade, com tons e contornos definidos.
- **Grade**: 1 pixel do mundo = **1,5 u**. Um lutador tem ~100 px de altura; no enquadramento neutro a grade tem **640×360** e cada pixel ocupa 2 px em 720p, 3 px em 1080p e 4 px em 1440p. Em vigor desde a task 24. Operações e naves ficam em 2 u nesta rodada. O zoom da câmera muda o tamanho de **todos** os pixels por igual (entre ~2,5 e ~4,5 px de tela), nunca reamostra uma peça isolada. A câmera anda em pixels inteiros da grade; o deslize suave vem do deslocamento da imagem final, que no duelo cai sempre em pixel inteiro de tela, para a borda dos pixels não borrar. Fora do neutro, o zoom é contínuo, por decisão do autor depois do relatório [`_camera-640x360.md`](../docs/tasks/_camera-640x360.md): o tremido fino fica, e em troca não há salto de enquadramento e o punch-in continua. As peças atuais medem de 92 a 109 px em pé, e o autor aceitou essa medida. As peças novas miram 100 px.
- **Peças**: o mesmo esqueleto (`Skeleton2D`, IK, tecidos com física, pose calculada da simulação por família de movimento). As peças são pintadas na grade sem antialias: borda dura, **até 3 tons por cor** (*4 até a task 27 trocar as peças*), **contorno seletivo** de 1 px (escuro no lado da sombra; no lado da luz, que vem da frente e de cima, a borda sobe um tom), para membros finos de 4–5 px não virarem só contorno, **luz de forma** pintada em cada peça (frente clara, costas escuras) e detalhe interno só onde ele lê em 1–2 px (olho, sobrancelha, nariz, brilho do cabelo, dobras de cotovelo e joelho, punho, biqueira e sola da bota, lapela da túnica, bolsa no cinto). A cabeça tem 14–16 px de altura, do topo do cabelo à âncora `neck` no quadro `guard`; o Colosso chega a 19 (D2, 19/11/2026; proporção heroica, ~1/6 do corpo) e pescoço curto, para o rosto ler na grade. As peças de trás (perna, braço, capa) ficam acima do cenário na ordem de desenho, sempre visíveis. Os trajes trocam a paleta (8 slots), como num jogo de pixel art clássico. O mapa de normal é pintado na mesma grade: a luz das lâminas ilumina o corpo em degraus de pixel.
- **Rotação**: peças giram com o osso e são rasterizadas na grade (sem subpixel); por isso as peças são pequenas e com formas simples, que continuam limpas em qualquer ângulo.
- **Interface**: continua em alta resolução, com a Oxanium; só o mundo é pixel art.
- Descartados: filtro de pixelização sobre a arte em alta definição (proibido), sprites quadro a quadro (volume de arte enorme com 15 lutadores, 4 armas e variantes, e perderia a sincronia automática com a simulação) e 2.5D com modelos 3D. **Exceção (versão 1.3):** a representação cinemática é quadro a quadro, porque é roteirizada, curta e não precisa sincronizar com a simulação; o combate continua sem sprites quadro a quadro. Ver "Representação cinemática (versão 1.3)".
- O pipeline anterior (alta definição, 4 px/u, fase 3) fica registrado em ARCHITECTURE.md; o formato das peças (mapa de material + mapa de normal) é o mesmo.

## Upgrade visual da versão 1.2 (decisões do autor)

Vale para o duelo, os lutadores, as arenas e os menus. As tasks estão em [docs/tasks/](../docs/tasks/README.md).

- **Corpo desenhado, braços do rig (caminho B, decisão do autor depois da task 27).** O piloto da task 27 mostrou que recortar uma pose gerada em peças rígidas quebra os membros e muda o corpo (relatório em [`_piloto-guardiao.md`](../docs/tasks/_piloto-guardiao.md); auditoria em [`_auditoria-arte-personagens.md`](../docs/tasks/_auditoria-arte-personagens.md)). Por isso:
  - **Corpo** (cabeça, cabelo, tronco, casaco ou aba e pernas) é **uma figura inteira desenhada por pose**, sem braços, com os ombros terminando em mangas fechadas. Cada desenho nasce do **manequim do próprio rig** naquela pose, exportado pela ferramenta, então tem as proporções, as juntas e a posição dos pés do rig.
  - **Braços** (braço, antebraço, mão fechada, mão aberta) e **cabo** continuam peças do rig, porque a guarda acompanha a ameaça em ângulo contínuo e as mãos seguem o cabo pelo IK. Mas são **desenhados à mão no mesmo nível do corpo**: dobras, costura, material, sombra e luz coerentes com o casaco. Nada de retângulo liso. Ombro e cotovelo têm forma de junta (manga arredondada, dobra no cotovelo) para a emenda não aparecer ao girar.
  - O rig continua calculando a pose, as hitboxes não mudam, e o desenho é escolhido pela pose mais próxima. Onde ainda não há desenho, o corpo do rig aparece, como hoje.
  - Uma chave nos dados do lutador alterna entre o desenho e o rig, para comparar no próprio jogo.
  - Piloto: só o Guardião, em seis categorias (guarda, ataque, defesa, hit, caminhada, esquiva). O elenco (tasks 34 a 45) espera a aprovação do autor jogando.
- **Conversão não é filtro.** Continua proibido pixelar a arte em alta resolução no jogo. Permitido: converter uma imagem-fonte para a grade **uma vez**, no pipeline, quantizar para a paleta fixa e limpar. O resultado entra no jogo como peça pintada na grade.
- **Limpeza por script ao máximo:** quantização, pixels soltos e contorno. Retoque manual em Pixelorama, com LibreSprite como alternativa. Tempo automático e manual são registrados à parte.
- **Paleta:** 16 cores por lutador, em [`_palettes.md`](../docs/art-briefs/_palettes.md). **3 tons** nos slots grandes, e menos nos pequenos. **Nos desenhos do caminho B, até 4 tons por rampa** quando a luz pedir mais volume, sem ruído nem tons que só existam em um pixel (autorizado pelo autor em 07/11/2026). Contorno colorido, sem preto puro.
- **Luz de recorte:** pintada só em retratos e fundos. Nas peças, vem do shader e dos mapas de normal, porque cada lutador tem três cores de lâmina.
- **Zoom mantido.** 640×360 é o enquadramento neutro. Zoom contínuo e punch-in continuam, sob o teste de shimmer e de largura dos pixels da task 24.
- **Texto em Oxanium**, em alta resolução. Imagens de interface ficam na grade, com pixel de 3 px na base 1080p.
- **Imagem gerada:** sem texto, logo, emblema, insígnia ou símbolo, conferida à mão. Prompts nunca citam franquia, obra ou artista.
- **Trajes de risco:** Caído, Duelo, Legado e Ocaso do Predestinado, além de Soberano, Sombra, Espelho e Eco, só por código ou formas genéricas. Podem ser reabertos um a um depois do piloto.
- **Imagem de carregamento:** referência de riqueza, não de técnica, porque não tem grade única.

**Checklist anti-mixel**, para toda imagem que entra no jogo:

1. Nenhuma cor fora da paleta declarada.
2. Nenhum meio-tom criado por redimensionamento.
3. Sem escala ou rotação com filtro. Peças do rig giram com nearest e snap, e por isso continuam simples.
4. Imagem de interface em múltiplo inteiro do pixel de interface.
5. Sem transparência parcial no sprite, exceto em efeitos aditivos.
6. Sem texto, logo, insígnia ou emblema.

## Representação cinemática (versão 1.3)

Decisão do autor de 04/12/2026 ([plano 06](../docs/plans/06-cinematicas-de-intro-e-finalizacao.md)). As intros antes do round 1 e as finalizações do K.O. decisivo podem trocar os lutadores do rig por uma **cinemática** desenhada quadro a quadro. Nada aqui muda o combate.

- **Por que é exceção à regra de 1 grade e ao descarte do quadro a quadro.** O descarte valia porque o combate precisa seguir a simulação tick a tick, com 15 lutadores, 4 armas e variantes. A cinemática é roteirizada e curta, e a simulação espera ou segue escondida, então não há sincronia a perder. A grade própria nunca se mistura com a do duelo na mesma imagem, salvo nas pontes, em razão exata de 2.
- **Grade.** 1280×720 (2× a do duelo): 1 pixel = 1 px de tela em 720p, 1,5 em 1080p, 2 em 1440p, ampliado pelo mesmo `pixel_upscale.gdshader`. Camadas de fundo em 1408×792 (margem de 10%, como nas pranchas da Saga). A câmera só translada em pixel inteiro; zoom é sempre desenhado, nunca reamostrado.
- **Área útil.** O letterbox fica fechado durante toda a cinemática; o essencial cabe em 1280×562.
- **Escalas.**
  - Ponte: exatamente 2× o rig, para a transição sobre o sprite.
  - Médio: 360–480 px, corpo inteiro.
  - Busto: 600–900 px, cortado.
  - Close: rosto, mãos ou cabo.
- **Cor.**
  - O mapa de material do jogo (tom, slot, emissão, cobertura), para traje e rampa recolorirem sem textura nova.
  - Até 5 tons por slot (limite aprovado pelo autor em 04/12/2026; confirmação definitiva na prova da CN-04, D-C11). Contorno colorido, sem preto puro. Luz de forma pintada.
  - Nenhuma cor fora da paleta e da rampa do traje.
- **Luz da lâmina.** Nunca pintada em cor, porque cada lutador tem três cores de lâmina: vem em tempo real, tingida pela lâmina escolhida, por máscara de luz pintada (preferência do autor; decisão definitiva na prova da CN-04, pela fidelidade das cores, pelos contornos e pela estética pixel art, D-C12).
- **Lâminas, disparos e Fluxo por código.** Na cor escolhida pelo jogador (lâmina), em `UiPalette.bolt` (disparo) e na cor do tier (Fluxo).
- **Espelhamento.** Toda sequência é desenhada com o personagem virado para a direita; do lado direito, a tela é espelhada, como o rig. Nada pode depender do lado.
- **Efeitos reduzidos.** As animações dos personagens continuam inteiras; somem ou diminuem tremor, clarão, estrobo e luz agressiva (detalhe em VFX, "Cinemáticas: transições e efeitos").
- **Checklist anti-mixel.** Vale inteiro na grade cinemática. Nenhum texto, logo, emblema ou símbolo.
- **Animação corporal de verdade.** A cinemática é animação de personagem, não imagem detalhada parada com câmera, partículas e lâminas por código em volta. Toda ação tem antecipação, ação, impacto e recuperação desenhados, com o corpo, o tecido e o rosto se movendo.
  - O tempo de cada desenho é **referência flexível, não restrição**: de 2 a 6 ticks como ponto de partida; quadros de impacto de 3 a 6 ticks; pausas onde a encenação pedir.
  - Quando uma ação pede mais desenhos intermediários ou cadência maior (desenho a cada 1 ou 2 ticks), ela ganha. O limite real é a duração da sequência (D-C15) e o orçamento medido (D-C20), nunca um número fixo de desenhos.
  - Câmera, lâmina, luz e partículas andam a 60 por segundo e completam a animação, nunca a substituem.
- **Kits de vítima.** As finalizações mostram a vítima pelo kit dela (de 4 a 6 poses, reaproveitado por todos os matadores; variação extra só quando uma finalização específica realmente pedir; D-C8, decisão do autor de 04/12/2026). A cabeça cortada nunca mostra o rosto; sem sangue, corte cauterizado, como nas finalizações do rig.

### Cinemáticas: linguagem por família

Cada família tem uma gramática de câmera, ritmo e luz; cada personagem tem o seu gesto, tirado da introdução em [content/CHARACTERS.md](../content/CHARACTERS.md). Personagens da mesma família compartilham a gramática, nunca os planos. A tabela é **referência artística, não regra de arquitetura**: nenhum sistema depende da família, e cada personagem tem liberdade de composição pela classe de arma, pela personalidade e pelo estilo próprio. Duas cinemáticas da mesma família podem divergir da tabela quando a identidade do personagem pedir.

| Família | Câmera e ritmo | Luz |
| --- | --- | --- |
| Guardião (Guardião; Ancião e Predestinado com ritmo próprio) | Simétrica, frontal, aproximação lenta, cortes calmos, sem tremor | De baixo para cima na ignição, revelando o rosto |
| Agressor (Sombra, Sombra Desperta) | Contra-plongée, aproximação rápida, cortes secos | Recorte pelas costas, olhos do Eclipse |
| Colosso (Bastião, Forja) | Pausas pesadas, pouso com tremor curto | Dura, de cima |
| Vespa | Cortes rápidos, tela dividida para as duas lâminas | Duas fontes de luz, uma de cada lado, na mesma cor |
| Esgrimista (Espelho, Haste, Soberano) | Perfil, linhas retas, enquadramento preciso | Lateral, fria |
| Golpeador (Brasa, Eco) | Falso início: o plano engana e corta para outro ângulo | Baixa, quente |
| Dançarina (Garça) | Câmera circulando (paralaxe), movimento contínuo | Suave, contornos |
| Ceifador | Giros, desenhos de movimento, cortes no ritmo do giro | Vermelha das duas pontas, em degraus (estrobo ≤ 3 Hz) |
| Versáteis (Corsária, Lince) | Montagem cruzada de lâmina e disparo | Clarão curto do disparo |

Ritmo próprio dos secretos e do chefe:
- Soberano: lento e ereto.
- Ancião: econômico.
- Predestinado: sem esforço.
- Sombra Desperta: curvada e pesada.

## Escala e enquadramento

### Infiltração — vista superior (task 10)

Vista ortográfica de cima, sem perspectiva/isometria: chão em grade, paredes com borda de metal e tampa vista de cima. Mantém **1 px = 2 u**, mundo nativo em SubViewport ampliado pelo `PixelStage`, câmera com centro preso à grade e interface em alta resolução. Câmera segue o jogador e respeita as bordas do mapa; cerca de 960×540 u visíveis a 1080p. Zoom uniforme, sem girar a câmera.

Tiles de 32×32 px: chão de placas escuras com juntas, rebites discretos e quatro tons; parede mais clara que o chão, topo e contorno seletivo; caixas com cantos reforçados; faixa de serviço discreta. Paleta de Infiltração no `UiPalette`, sem cores soltas nos scripts. Ferramenta original `tools/art/make_infiltration_tiles.py` gera atlas e sprites, sem imagens externas. Arte é pintada nessa grade, não reduzida a partir de imagens maiores.

Novo ponto de vista do pipeline: sprite simples e utilizável do Guardião visto de cima, 24×28 px, cabeça, ombros, túnica, cinto, mãos e botas legíveis, quatro tons dessaturados e contorno seletivo. Corpo orienta-se para a mira; passada curta alterna pés e torso sem deformar a silhueta; furtivo recolhe o corpo. Um boneco de treino e um emissor mecânico têm sprites próprios no mesmo atlas. A lâmina fica à frente da mão, ciano-gelo do tema, desenhada na grade com núcleo claro e halo curto; é a principal fonte de brilho. Não reutilizar o rig lateral visto de cima nem introduzir uma nova família estética. A arte inicial pode ser enriquecida depois sem alterar hitboxes.

Disparos usam branco quente do `UiPalette.bolt`, traço curto com núcleo claro, faíscas de desvio na lâmina e devolução na cor dela. Preparação e arco do golpe são legíveis; guarda mostra a lâmina transversal à mira. Na task 11, cones de visão são malha de baixa opacidade com borda tracejada, nunca preenchimento opaco; ícones/forma distinguem suspeita de alerta além da cor. Colisão/mira/setor de guarda só aparecem no F3, sem cones de detecção fictícios na task 10.

Na task 11, o atlas superior ganha soldado de ombros estreitos e arma lateral, sentinela mecânica com base angular e pesado de ombreiras largas. O painel é um terminal pequeno com indicador partido; portas de reforço têm marca de acesso no piso. Cones usam malha discreta e contorno tracejado, recortados nas paredes/caixas. Suspeita usa arco e `?`, alerta usa `!`; as formas persistem com efeitos reduzidos. Indicador de painel usa destaque quando disponível, perigo quando ativo e secundário cortado quando inutilizado, sem clarão global.

Task 12: os mapas de missão reutilizam o atlas industrial e a ferramenta de tiles. Terminal de informação é um monitor angular com duas barras; saída é contorno quadrado aberto e seta no piso; prisioneiro usa sprite superior sem arma de 24×28 px, gerado pela ferramenta existente com túnica clara da paleta e losango acima da cabeça, sem imitar personagem de outra obra. Geometria na mesma grade e cores do UiPalette; sem novos efeitos luminosos. Estados concluídos usam marca de confirmação além da cor. A apresentação só lê o estado da missão.

### Inimigos da Infiltração

Task 18 reutiliza sprites, atlas e paleta industriais. Torres usam a sentinela mecânica; rival usa o atirador com contorno de destaque e chefe o andador original, com arco de fase e título na HUD. Terminal protegido é monitor angular com placa clara, quatro cantos e barra de integridade; aliado/prisioneiro conserva túnica clara e losango, com marca de arma ao atirar. Barreira implantada é placa curta na grade, contorno segmentado na cor de destaque e núcleo escuro; dano rompe segmentos, sem bolha ou parede luminosa que esconda disparos. Imagens das sete missões mostram recortes reais dos layouts, gerados com a ferramenta de mapas existente; nenhuma imagem externa.

Task 17 substitui a linha fraca de lâmina baixa da task 16: blaster de uma mão mantém a lâmina acesa na mão oposta, com cabo, pele, núcleo e halo completos, usando as âncoras de InfiltrationBlade e as cores/traje de InfiltrationLook. Guardar não troca as armas; F anima o mesmo arco da Infiltração. Em arma de duas mãos, lâmina apagada presa ao cinto; guarda/corte recolhe o blaster e saca a lâmina. Mão de apoio do rifle fica no corpo da arma. Emissor do Lince continua integrado ao cabo, com lâmina acesa. Sem blaster, conserva empunhadura e tipo de lâmina do personagem. Nenhum sprite, fonte ou estilo novo.

Task 16: Operações de blaster reutiliza esses sprites, o atlas industrial, os trajes e a grade superior. Investidor original de 24×28 px: ombros estreitos, duas botas, capacete baixo e bastão curto à frente, sem escudo. Caixas destrutíveis usam atlas de 32×32 px com quatro quadros (íntegra, duas etapas de dano, destroço baixo), mesmas placas e contorno; rachaduras são metal escuro, sem brilho. O personagem orienta o tronco à mira e anda em qualquer direção. Blaster aponta à frente da mão; o emissor integra o cabo e a lâmina fica baixa junto ao corpo fora da guarda. A guarda cruza a lâmina à frente, com arma recolhida. Sem copiar o rig lateral, sem sombras que escondam tiros. Ferramenta própria usa os construtores e a paleta da Infiltração.

Mesma grade de 24×28 px e paleta do atlas: atirador esguio com cano longo e visor vermelho; drone hexagonal com sensor central; escudeiro com placa curva à frente, que precisa ler de longe. O andador blindado é original, em 48×56 px: carapaça hexagonal com pernas laterais e canhão duplo, sem silhueta de veículo de franquia. Atirador alertado mostra linha de mira fina, para o tiro forte ser legível.

Versão 1.1.1: **Esmagador** de ombros muito largos e maça curta, na paleta industrial. **Duelista** esguio de capuz, com lâmina desenhada pelo jogo em `danger` e núcleo em `text`: lê como oponente à altura, sem ser um dos personagens do elenco. O golpe de perto dos atiradores mostra o mesmo arco de preparação dos inimigos corpo a corpo.

### Personagens e imagens de fase nos modos especiais

Na Infiltração, cada personagem do elenco tem um sprite próprio de vista superior em 24×28 px, com silhueta dada por ombros, capuz ou cabelo e capa. O sprite usa a mesma codificação de paleta dos lutadores (luz, slot e brilho), e as cores vêm do traje escolhido. Lâmina na cor escolhida, cabo no metal do traje e mão na pele, sempre presa ao cabo: na guarda a lâmina sai da mão direita e cruza à frente do corpo, nunca girando pelo centro com o cabo para fora.

Imagens de fase são pixel art gerada pelos mesmos scripts das missões, em 480×170 px nativos e sem filtro de redução. Infiltração mostra um recorte real do mapa com guardas e objetivo; naves mostram nebulosa e a composição real da missão.

As naves do jogador variam em tamanho e silhueta (Agulha estreita, Bigorna larga e blocada, Lança longa com lançadores), sem silhuetas de franquia, na mesma paleta e grade.

### Combate de naves — vista superior (task 13)

Mesma grade de 1 px = 2 u e filtro nearest, mundo no PixelStage e UI em alta resolução. Trama: sprite nativo de 40×40 px, casco hexagonal curto, proa chanfrada, espinha transversal e duas caixas de motor iguais, alinhadas na mesma altura (decisão do autor em 15/11/2026); cockpit pequeno, sem asas em X/H, esfera central ou silhuetas de franquias. Drone-alvo: 32×32 px, corpo octogonal achatado e emissor lateral curto, sem aparência de lutador. `tools/art/make_ships.py` gera ambos com quatro tons, contorno seletivo, rebites e placas; slots metálicos de prosthetic_metal/infiltration_wall, bordas de accent, cockpit de menu_blade_a, propulsão de menu_blade_b, tudo do UiPalette.

Espaço escuro: fundo background, estrelas em três planos discretos com paralaxe pela câmera, nebulosa em manchas conectadas de pixels de storm_cloud com opacidade baixa. A ferramenta de naves gera uma textura original periódica de 256×128 px, com quatro degraus de opacidade e contorno irregular; nenhum retângulo isolado parece painel atrás da luta. Sem imagens externas, ruído por frame ou brilho que concorra com tiros. Estrelas são geometria e manchas são textura procedural determinística de apresentação, sem colisão. Borda da área de treino marcada por traços e cantos discretos, sem parede futurista nova. Câmera segue a nave sem girar; mesma escala e centro preso à grade da Infiltração.

Tiro do jogador é um traço curto quente (`bolt`); drone usa ponta partida e borda de danger para separar por forma e cor. Futuro míssil terá corpo sólido e rastro descontínuo legível, diferente dos tiros. Impulso comprime a nave transversalmente e deixa dois ecos curtos, sem imitar avião real nem adicionar rolagem 3D. Escudo é contorno local em degraus, sem bolha permanente que esconda o casco.

Task 14 amplia a mesma ferramenta de naves: caça de proa curta e placas em cunha; interceptador comprido com motor deslocado; canhoneira larga com três bocas; lançador com dois compartimentos; torre angular em pedestal; gerador com bobina quadrada e motor com grelhas. Capital é espinha industrial de placas com seções separadas; chefe Ferro de maré tem casco largo irregular e três recessos de núcleo, sem asas ou composição de outra obra. Sprites de núcleo/gerador/motor continuam reconhecíveis apagados. Detritos são polígonos irregulares de quatro tons de rock/rock_light, gerados com semente local, sem fotografias. Míssil é cápsula sólida com chama e rastro curto descontínuo; distinto do traço da primária por forma. Núcleo fechado tem barras cruzadas; aberto tem contorno partido e marca central. Tamanhos e colisões vêm dos dados e continuam na grade de 2 u.

Nas missões, a câmera mantém o zoom uniforme de 1,8 e acompanha a nave com antecipação de 35% do deslocamento até o objetivo ativo, limitada a 240 u, a ±150 u na vertical e às bordas. Isso enquadra os núcleos e avisos da capital durante a aproximação sem reduzir a escala dos pixels e preserva espaço sob o HUD. É leitura de apresentação; não muda alvo, giro ou disparo do jogador.

### Duelo

- Em enquadramento neutro, um lutador ocupa cerca de 25–30% da altura da tela; a arena é grande diante deles.
- A câmera acompanha o ponto médio dos lutadores, com zoom suave conforme a distância e margem para as lâminas. O chão é a âncora vertical.
- Punch-in curto no impacto forte, no parry perfeito e no K.O. (ver VFX).

## Silhuetas

- **Teste da silhueta**: pintado de preto, cada personagem continua reconhecível. Resolvem isso: capuz (levantado, pontudo, fundo, ausente), comprimento da roupa (capa até o chão, túnica curta), largura dos ombros, ombreiras, cachecol, postura e, principalmente, a **forma de segurar a lâmina** (guarda alta, baixa, invertida, haste longa, duas lâminas, bastão duplo).
- O detalhe interno nunca compete com a silhueta: costuras, fivelas e faixas ficam discretas; o que muda a silhueta tem prioridade.

### Acessórios pintados no corpo desenhado (task 32 e task 33, plano 03 §6 03-F2)

O quadro desenhado mostra o lutador com o traje padrão. Uma peça do rig que o quadro já mostra é **pintada**: some enquanto o quadro aparece e volta com o manequim (regra única do contrato C3). Assim nada aparece em dobro.

- **Pintadas:** tronco, cabeça, cabelo, coxa, canela, bota e saia; o capuz e a máscara quando a arte original os mostra por padrão; e, declarados por personagem no pipeline, os acessórios estáticos do traje padrão que o quadro traz: a barba do Ancião e da Forja, as ombreiras e as joelheiras do Bastião, as ombreiras da Sombra Desperta.
- **Coberturas do rosto também no manequim:** o capuz ou a máscara que o quadro pinta ficam nas peças padrão da arte, para o rosto não mudar de identidade quando o corpo cai no manequim (task 99: a máscara da Sombra Desperta faltava no manequim).
- **Continuam do rig:** os acessórios que só um traje alternativo acrescenta (gola, lenço, ombreira, capuz, placa), porque o quadro não os mostra. Eles aparecem por cima do quadro, como parte do traje.
- Só se declara pintado o que o quadro realmente mostra. Uma peça que o traje padrão não tem nunca entra na lista, nem para esconder uma sobra.
- Tecidos com física (capa, faixa, cachecol) ficam fora desta regra: a escolha por acessório é a decisão D8 (c), **respondida em 16/11/2026: ponta dinâmica em todos**. Enquanto o quadro desenhado aparece, some o trecho de cima que ele já pinta e só a ponta balança: 3/4 do comprimento nas capas (Sombra, Sombra Desperta, Espelho, Soberano), metade nas faixas (Brasa, Ceifador) e no cachecol (Garça). No manequim o tecido aparece inteiro. A fração mora no `painted_cloth` do conjunto de quadros (task 43).

### Tipo físico e espessura dos braços (task 30, plano 01 §5.3)

Cada lutador tem um perfil anatômico (`FighterAnatomy`, `data/anatomy/<id>.tres`) com um **tipo físico**, classificado pela fonte (a largura de ombro `shoulder_half` do pintor), que dá a referência das espessuras. Em pixels renderizados, na escala do duelo:

| Tipo | Braço | Largura de ombro (`shoulder_half`) | Elenco |
|---|---:|---:|---|
| Magro | 4–5 px | 10–10,5 u (~14 px) | Ancião, Soberano, Garça, Vespa, Ceifador, Lince |
| Intermediário | 5 px | 11–12 u | Guardião, Predestinado (e Eclipse), Coldre, Sombra, Espelho, Haste, Eco, Brasa, Corsária |
| Musculoso | 6 px | 13–14 u | Sombra Desperta |
| Robusto | 7 px | 15–16 u | Bastião, Forja |

- A fonte decide: diferença maior que 1 px da tabela é registrada com o motivo. Nenhuma redução ou aumento global.
- O antebraço é ~1 px mais fino que o braço; a mão fechada acompanha o antebraço.
- **Juntas**: o ombro nasce dentro da manga do corpo desenhado, nunca no pescoço; o cotovelo e o punho são juntas arredondadas, com a dobra coberta pela manga, para a emenda não aparecer ao girar. A posição do ombro vem da âncora do quadro desenhado (contrato C1, plano 01) e, só onde o manequim aparece, do ombro de reserva do perfil.
- Os valores de hoje (braço 11 px e antebraço 10 px; Bastião e Forja 13 e 12) estão no perfil como estado atual, sem mudança visual; o alvo da tabela entra na correção dos braços (plano 01, 01-F2b).
- Descrição de cada personagem em [content/CHARACTERS.md](../content/CHARACTERS.md).

### Padrão de personagem novo (task 88, plano 03 §5.4)

Todo personagem novo entra no duelo só depois de passar nestes itens pela ferramenta (`python tools/inspect/run.py standard id=<id> leftovers=<execução> arms=<execução> ghost=<execução> live=<execução>`, relatório em `build/inspect/standard/<id>.md`). A régua são as fontes do Codex: grade uniforme (bloco de 14,6–18,7 px, IoU ≥ 0,85 contra o manequim), olho legível, nariz e queixo em degraus de um bloco, boca de um bloco escuro e contorno de um bloco.

| Item | Critério |
| --- | --- |
| Escala | 1 texel = 1 px da grade, sem reamostragem |
| Altura | quadro `guard` de 85 a 108 px (em pé, 90–100; o Colosso chega a 108) |
| Cabeça | 14–16 px ±1 do topo do cabelo à âncora `neck` no quadro `guard`; Colosso até 19 (D2, 19/11/2026; medição da task 88: 13,5–18,5 px nos rostos descobertos do P18) |
| Olho | 1×1 ou 2×1 px, ΔL* ≥ 25 contra a pele, não emissivo; no Eclipse, glifo fixo 2×1 emissivo |
| Consistência do olho | mesma contagem em todos os quadros que mostram o rosto; ±1 px da âncora `eye` |
| Pele e cabelo | rampa de três tons por slot no traje (D6) |
| Rosto limpo | 0 px de Metal no rosto sem máscara declarada; boca ou queixo com ≥ 1 px escuro |
| Matiz | ΔE (paleta × renderizado) ≤ 3 na luz neutra, sem o quadro `hit` |
| Proporção | espessura do braço pelo perfil anatômico |
| Ombro | ombro vivo × âncora ≤ 1 px; braço nunca acima da manga |
| Empunhadura | mão-cabo 0 px (±1) |
| Camadas | o que está pintado está em `painted_parts`; 0 sobras |
| Representação | 0 ticks com duas representações no EV; % de corpo desenhado coerente ≥ 69,1% (D9) |

## Paleta

### Ambiente

Preto profundo, azul escuro, cinza, metais frios. Saturação baixa. Cada arena tem sua paleta-base (ver [content/ARENAS.md](../content/ARENAS.md)).

Na grade de pixels, céus e fossos são **faixas** de cor (sem degradê contínuo), feixes de luz são fatias com opacidade em degraus, detalhes (costuras, rebites, janelas, parafusos, luzes de aviso âmbar) têm 1–4 px e todo desenho de cenário usa medidas múltiplas do pixel da grade (`PixelGrid.units`, 1,5 u no duelo).

### Personagens

Roupas em tons dessaturados (terrosos, cinzas, oliva, vinho, ardósia) para a lâmina manter o contraste. Só o Espelho é claro. Cores por personagem em CHARACTERS.

**Tons e rampa (D6, aprovada pelo autor em 17/11/2026; tasks 73 e 74).** Cada slot tem 1 a 3 tons tirados da fonte (`docs/art-briefs/_palettes.md`). Pele e cabelo ganham um terceiro tom **só onde a fonte tem massa tonal correspondente** (≥ 3% dos pixels do slot, com a matiz do tom-base; cabelo com mais de ~30 px por quadro); nunca se inventa um tom. O terceiro tom entra no fim da lista do slot, e o tom-base continua o 2º, então a cor-base dos trajes não muda. No jogo, cada slot é pintado por uma **rampa** (sombra, base, luz) que guarda a matiz de cada tom da fonte em vez de escurecer a cor-base por um número só: a sombra de uma pele quente continua quente, e o acabamento azul do Predestinado continua azul. A rampa é relativa (razões por canal contra o tom-base), então serve a todos os trajes do personagem e aos tons de pele da protagonista; traje sem rampa renderiza como antes. Critério de cor: ΔE médio ≤ 5 contra a fonte na luz neutra (5–6 tolerável com justificativa de luz, relevo ou quadro e aprovação visual; acima de 6, investigar). A prioridade é a fidelidade visual à fonte.

### Lâminas

Uma cor por personagem, espaçada no círculo cromático. **Sem moral**: nenhuma cor significa herói ou vilão.

### Energia do Fluxo

A cor vem do tier de quem lança: Tênue `#9cc4ff`, Firme `#5d8dff`, Profundo `#b26bff`, Ápice `#ff2b45`. Nunca da lâmina. O lado de um poder (na interface) usa Aurora `#5aa2ff` e Eclipse `#ff4458`.

### Armas de disparo (família Versáteis)

Desenhadas pelo jogo, como os cabos, na cor de metal e de couro do traje. **Blaster da Corsária** (revisto a pedido do autor, para ler como arma): cabo de couro inclinado com guarda-mato, corpo de 15 × 5,5 u com faixa escura embaixo, trilho claro em cima, cano mais escuro e boca clara; uma célula de energia na lateral, na cor do disparo (`UiPalette.bolt`). Em repouso aponta para o chão à frente; no tiro fica na horizontal. **Cabo do Lince**: um bloco preso de lado no cabo, perpendicular a ele e virado para a frente, com cano curto e lente na ponta, e um anel de gatilho perto da mão: o cabo parece uma empunhadura de pistola. A lente fica acesa fraca e brilha na cor do disparo a cada tiro. Nenhuma forma copia armas da franquia: sem cano longo com mira telescópica, sem anéis de refrigeração no cano.

### Disparos

Task 15, estilo Coldre: base de duas mãos do Guardião. Armas e suportes são peças pintadas pelo mesmo `fighter_parts.py` (mapa de material + normal, 0,5 px/u), recoloridas com METAL e LEATHER do traje. Pistola compacta de perfil angular no quadril externo, coldre aberto; rifle original reto com coronha curta e célula lateral, preso em diagonal nas costas por suporte, sem mira telescópica ou anéis no cano. Ambos ficam visíveis no corpo fora do tiro, inclusive na prévia. Camada do suporte atrás da arma e à frente da roupa; rifle abaixo do braço de trás, empunhadura visível junto ao ombro.

Saque segue a posição carregada: mão sai do cabo, alcança quadril/coxa/costas/lombar conforme dados, puxa a arma e alinha na horizontal. Retorno faz o caminho inverso e termina na empunhadura de duas mãos. Pistola usa mão auxiliar; rifle (classe LONG) recebe apoio da mão principal no corpo da arma, com lâmina baixa quase vertical. O cabo da lâmina continua na mão principal; não some. O ativo conserva mira, com recuo curto por tiro; sem novos swings. Cancelar para guarda recolhe a arma e recupera a mão auxiliar durante a janela de penalidade. Repouso, esquiva, disputa e finalização mostram a arma no suporte.

Branco quente de baixa saturação `#ffe2b0` (`UiPalette.bolt`) com núcleo branco, em traço curto e duro. Fica fora do círculo saturado das lâminas e das cores do Fluxo, para o disparo ler como "não é lâmina" pela forma e pela saturação. Ver [VFX.md](VFX.md#disparos).

### Revisão de animação aprovada (próxima etapa)

Decisões do autor para a revisão de combate e animação (ver ROADMAP, fase 7.5). Só apresentação, salvo onde GAME_DESIGN indica regra nova. Referência de sensação: duelos técnicos, velozes e acrobáticos, com coreografia de esgrima e artes marciais; cada família com o seu corpo e temperamento.

**Postura e empunhadura por família** (a forma de segurar decide a silhueta):

| Família | Guarda | Empunhadura | Swing |
| --- | --- | --- | --- |
| Guardião (defensivo) | compacta e firme, lâmina diagonal à frente do rosto, cotovelos perto do corpo | duas mãos, a de trás no pomo | curto e econômico, volta rápida à guarda, bloqueios sucessivos |
| Esgrimista (técnico) | perfil estreito, braço da frente estendido, ponta para o rival | uma mão; a livre recuada atrás do corpo, na altura do ombro | estocadas e paradas curtas, punho mais que ombro |
| Agressor (ofensivo) | tronco à frente, lâmina baixa e para trás ou alta atrás da cabeça | duas mãos ao carregar, uma mão nos giros | arcos longos com quadril e passo grande, follow-through largo |
| Colosso (pesado) | base larga, lâmina alta sobre o ombro | duas mãos sempre | descendentes pesados, peso caindo na perna da frente |
| Dançarina (acrobático) | base alta e leve, lâmina para trás | troca de mão nos giros | arcos com o corpo inteiro, giros e piruetas |
| Vespa (duas lâminas) | uma lâmina alta à frente, a outra baixa e invertida atrás | uma lâmina em cada mão, com posição própria | cada golpe diz qual lâmina corta (`MoveData.blade_hand`): 1º rápido a da frente, 2º a de trás subindo, 3º estocada com a da frente e a outra recolhida, 4º horizontal com a de trás, 5º as duas fecham em tesoura; o forte desce com as duas juntas, a de trás um pouco atrasada |
| Brasa (lâmina e lâmina curta) | lâmina longa invertida, baixa e para trás; lâmina curta alta, à frente do peito, apontada ao rival | uma em cada mão: longa para punir, curta para aparar | a longa acerta; a curta dá o segundo tempo curto depois do 1º rápido, acompanha a estocada, desce enquanto a longa sobe no forte |
| Versáteis (lâmina e disparo) | perfil de esgrimista, lâmina média à frente na altura do peito; mão livre baixa junto ao quadril | uma mão; a outra segura o blaster (Corsária) ou fica livre (Lince) | cortes curtos de punho com a lâmina atrasada em relação à mão e soltura em chicote (`wrist_lag` 1,6), follow-through maior; no tiro, o braço livre (ou o cabo, no Lince) estica na altura do peito com coice curto. Sequência da Corsária sem vaivém: o 1º rápido leva a lâmina por cima e para trás e sobe em concha, o 2º aproveita o fim alto para armar sobre o ombro e cortar à frente, o 3º recolhe e estoca |

- Mão de trás presa ao cabo por IK nas empunhaduras de duas mãos; nas de uma mão, a mão livre tem pose própria (equilíbrio, palma aberta nos poderes).
- **Revisão geral de braços e guardas (fase 8)**: as posições autoradas das mãos acompanham a rotação do tronco, no mesmo referencial anatômico dos ombros. O ângulo da lâmina continua no espaço do duelo para preservar a linha do corte e da defesa. Antes do IK, a empunhadura inteira cabe no alcance dos dois braços com folga; a mão de trás fica sobre o cabo, inclusive depois da mistura entre poses. Cotovelos têm preferência própria por braço, recolhidos na guarda e recuados na preparação. Só estocadas e a palma da Repulsão aproximam o braço da extensão completa. Guardas altas deixam espaço entre mão e rosto; guardas baixas conservam a dobra do cotovelo. As silhuetas aprovadas de cada personagem permanecem a referência.
  - Guardião, Ancião e Predestinado adiantam a empunhadura compacta à altura do peito; Bastião e Forja elevam as mãos à frente da têmpora, com a lâmina passando acima da cabeça rumo ao ombro; Sombra Desperta recolhe as mãos atrás da cabeça. Garça eleva a empunhadura para a lâmina passar acima do cabelo. Esgrimista estende o braço sem travar: Espelho vertical, Haste e Soberano apontados ao rival. Brasa conserva a lâmina longa invertida e leva a curta alta, à frente do peito; Eco e Sombra conservam guardas baixas. Vespa separa as mãos à frente e atrás; Ceifador adianta o bastão e abre a distância entre as mãos. A mão livre de Esgrimista e Golpeador recua para equilibrar o corpo e relaxa na caminhada. Mão livre e segunda lâmina da Vespa ficam abaixo do ombro, perto do quadril e um pouco atrás, com o braço quase estendido e o cotovelo apontando para trás: nunca na altura do ombro, nem dobradas contra o peito.
  - O antebraço e a mão de trás passam à frente da roupa quando seguram o cabo ou alcançam a frente do corpo; o ombro continua na camada traseira. Isso evita que a túnica esconda a empunhadura. Na derrapada, quadril baixo e tronco recuado aproximam o ombro do chão antes de apoiar a palma.
  - A preferência do cotovelo da preparação retorna progressivamente durante o ativo, evitando trocar de direção no primeiro quadro do corte. Esquivas em ambos os sentidos, pulo duplo, transposição, recuperação e pressão de lâminas também passam pela mesma geometria de alcance e empunhadura.
- Implementado (fase 7.5): dados por família em `MotionFamily` (`back_hand_spacing`, `free_hand`, `off_guard_hand`/`off_guard_angle`, `wrist_lag`, `recover_share`, `one_hand_follow`) e guarda por personagem em `CharacterData`. Decisões de silhueta: a Sombra mantém a guarda baixa à frente e a Sombra Desperta usa a alta atrás da cabeça (as duas guardas do Agressor; a baixa e para trás confundiria com a empunhadura invertida da Brasa); Bastião e Forja passam a guardar a lâmina alta sobre o ombro; o Espelho mantém a lâmina vertical à frente do rosto (assinatura do personagem), com o braço estendido e a mão livre atrás, como o resto do Esgrimista; a Haste segura a haste com as duas mãos. Na Vespa, a lâmina que corta vem de `MoveData.blade_hand` em cada golpe (ver a tabela de poses).
- **Cadeia ombro → cotovelo → punho**: o swing começa no ombro e no quadril, o cotovelo segue e o punho chega por último, girando a lâmina; a lâmina percorre o arco inteiro, sem pular de pose a pose.
- **Tipos de corte**: cada passo da sequência de rápidos de cada família recebe um tipo (horizontal no tronco, descendente, ascendente diagonal, estocada, giro como fecho), sem repetir dentro da sequência. O forte é sempre o mais comprometido (descendente ou giro largo). A tesoura (`MoveData.Cut.SCISSOR`) é o fecho da Vespa: as duas lâminas saem abertas e fecham em X à frente do corpo, sem giro. Exceção registrada: o forte do Golpeador (Brasa) continua ascendente com o corpo subindo junto, que é o golpe comprometido da família. Implementado como `MoveData.cut` (dado de cada golpe): o horizontal e o giro torcem o corpo (`RigPose.turn`), então a lâmina passa por trás em escorço e volta à frente no impacto. Sequências: Guardião, Ancião e Predestinado descendente → ascendente (→ estocada no Ancião); Agressor descendente → ascendente → estocada; Colosso descendente → ascendente; Vespa descendente → ascendente → estocada → horizontal → tesoura; Espelho descendente → ascendente; Haste e Soberano estocada → ascendente; Golpeador ascendente → descendente (→ estocada na Brasa); Garça descendente → horizontal → giro; Ceifador descendente → ascendente → estocada.
- **Escalas de tempo** (referência a 60 FPS): golpe rápido 6–12 quadros, combo ou contra-ataque 12–24, acrobacia ou disputa 24–48. Sempre antecipação, impacto (hitstop) e recuperação, com silhueta clara em cada fase.
- **Guarda direcional (só visual, revisão responsiva)**: a regra continua uma guarda só. A mão busca um ponto de interceptação na frente do corpo: durante a preparação lê a geometria prevista do golpe (tipo de corte, ângulo, empunhadura da família e altura do atacante) e passa progressivamente ao segmento realmente desenhado quando o contato se aproxima. Escolhe uma inclinação transversal à lâmina que chega, dentro do alcance dos braços e da dobra mínima, em vez de trocar entre quatro poses fixas. Sem segmento utilizável, a classificação alto/baixo/estocada continua como fallback, com posições e ângulos nos dados da família.
  - Empunhadura e ângulo seguem uma mola de segunda ordem amortecida, com velocidade preservada ao trocar o alvo. Pequeno recolhimento antecipa o golpe; bloqueio, parry e parry perfeito dão um impulso de recuo na direção da lâmina, maior no forte e mais contido no parry, com tronco e brilho existentes. O blockstun conserva a linha de contato até retomar o acompanhamento. A suavização externa não atrasa de novo a mão já acompanhada pela mola. Tudo só lê estado, segmentos e eventos.
  - Sem ameaça, a defesa tem postura própria da família, respiração, balanço discreto e deriva lenta para a altura da arma rival. Na caminhada em guarda, pés e peso acompanham a velocidade. Guardião, Ancião e Predestinado são compactos; Colosso, baixo e pesado; Esgrimista, ereto e econômico; Dançarina, amplo e fluido; Agressor, adiantado; Golpeador conserva a empunhadura invertida. Contra fortes, Vespa e Brasa cruzam as duas lâminas em X no ponto do impacto. Contra rápidos, a Vespa defende com a lâmina de trás nos golpes baixos e alterna as lâminas a cada golpe da sequência; a Brasa apara com a lâmina curta e mantém a longa baixa, pronta para responder. Ao receber o impacto, as duas recuam juntas; Ceifador encontra o golpe com a parte central do bastão; Haste mantém a empunhadura longa de duas mãos.
    - Parâmetros em `MotionFamily`: postura, envelope de mãos, frequência/amortecimento, antecipação e recuo. O mesmo IK prende as duas mãos ao cabo quando necessário. F3 mostra interceptação no espaço do corpo, velocidade do acompanhamento e tempo previsto de contato. Grade, paleta, faíscas e sons continuam os do duelo.
    - Sincronização do ataque: os testes de contato revelaram que a pose antiga ainda estava inteiramente recolhida no primeiro tick ativo, quando o bloqueio já acontece. A soltura visual começa nos últimos 40% da preparação e chega a 75% do arco no primeiro tick ativo; o restante termina durante o active. Essa remarcação contínua é só da apresentação, parametrizada por família, sem antecipar hitbox, dano, rastro ou evento. Arremessos conservam sua própria marcação.
- **Salto de transposição**: ao passar por cima do oponente no pulo, cambalhota para a frente e aterrissagem já virado para ele.
- **Recuperação acrobática (só visual)**: nas separações longas (perder a disputa, choque grande, Repulsão), as famílias ágeis (Dançarina, Vespa, Ceifador) caem com mortal para trás e pousam em guarda; as outras derrapam com a mão no chão. O tempo de punição não muda. Implementado: perder a disputa, o choque entre técnicas e ser atingido pela Repulsão ou pela Repulsão Suprema disparam a recuperação (`MotionFamily.acrobatic_recovery`, `tumble_time`); o salto de transposição começa quando o lutador no pulo passa por cima do oponente (`vault_time`) e o desenho vira de lado no meio da cambalhota, antes de a simulação virar no pouso.
- **Esquiva com giro**: rotação baixa e curta atravessando o oponente (o corpo achata como no fecho girado das sequências), a lâmina recolhida junto ao corpo; pouso virado.
- **Pressão de lâminas**: como a disputa, mas mais baixa e móvel: as lâminas encostadas mudam de inclinação a cada pressão e os corpos andam meio passo. **Desengajamento**: rotação do punho que solta a lâmina por baixo e corta por outro ângulo, com rastro curto. Implementado como corte ascendente (`cut` ascendente no golpe `disengage`) que sai da pose da disputa: o ângulo da preparação passa por baixo do cruzamento.
- **Arremesso da lâmina com duas lâminas (Vespa)**: as duas saem com 0,06 s de intervalo, em arcos espelhados (uma um pouco acima, outra abaixo), cada uma girando no próprio sentido, e voltam cada uma para a sua mão; os braços acompanham as duas idas e voltas. Implementado só na apresentação (a simulação continua com um projétil): a segunda lâmina segue a primeira com o atraso em dado (`PowerVfxConfig.dual_throw_delay`, `dual_throw_arc`); enquanto as lâminas estão fora, as mãos ficam estendidas e abertas para a volta (em qualquer arma).

## Interface

Fundo `#05070d`, texto `#e8ecf5`, texto secundário `#8a94ab`, destaque `#9fb4d9`, perigo `#e5484d`. Cor saturada só para informação crítica.

### Ícones de poder

Os vinte e um poderes recebem glifos originais de 24×24 pixels, em `assets/ui/powers/<id>.png`, gerados deterministicamente por `tools/art/make_power_icons.py`. Silhuetas distintas representam a função: onda de empurrão, garra que puxa, arco de escudo, raio, cristal de gelo, aperto no pescoço e assim por diante. Tons planos e borda escura de um pixel, reutilizando o cálculo de borda do pintor; sem gradiente ou desenho cartunesco. A fonte de cores é `UiPalette`: Aurora `#5aa2ff`, Eclipse `#ff4458`, comuns no destaque `#9fb4d9`, borda no fundo e luz no texto. A tela mostra ×3 em 1080p (×2 em 720p), com filtro nearest; o detalhe pode ampliar para ×6. Estado bloqueado usa modulação secundária e moldura/legenda, sem cor nova. O ícone pertence ao próprio `PowerData`, para futura reutilização na Galeria e no HUD, sem catálogo paralelo.

## A lâmina

A lâmina é a protagonista visual e a principal fonte de luz.

- **Camadas** (task 23, detalhe em [VFX.md](VFX.md#a-lâmina-task-23)): núcleo branco, cor saturada e halo aditivo em degraus. Cada camada é um único polígono com a ponta afinada, sem antialias, em número ímpar de pixels da grade; um bloco branco de 2×2 px marca o emissor. Núcleo, cor e primeiro degrau do halo somam pelo menos 5 pixels no neutro.
- **Rastro** (trail) durante o active dos golpes, na cor da lâmina, curto (0,15 s), que mostra o arco exato do corte, em três faixas duras: o fim recua em degraus, sem gradiente contínuo.
- **Luz**: ilumina o próprio corpo (borda do lado da lâmina), o oponente quando perto, o chão (mancha de luz abaixo), as partículas e o ambiente (cristais, fungos, água, metal). Em impactos, o ambiente ganha por um instante o tom da lâmina.
- **Zumbido visual**: em guarda, a lâmina balança levemente com a respiração; o glow pulsa de leve.
- **Ignição**: no começo de cada round, acende da base à ponta. **Apagar**: no K.O., a lâmina do derrotado se apaga da ponta à base.
- **Desequilíbrio**: em `STAGGERED`, o glow tremula (o núcleo continua aceso). O jogador lê que o oponente está aberto sem texto.
- **Parry**: a lâmina de quem aparou clareia (flare branco curto).
- **Carga (Forja)**: o flare cresce a cada nível de carga.
- **Cabos** (task 23): um desenho único por personagem, por código, em metal com empunhadura escura. Todos têm emissor mais largo e claro, um fio de brilho lateral e um botão de 1 px na cor da lâmina. O desenho combina quatro peças (`HiltDesign`, catálogo em `data/hilts/hilt_catalog.tres`): emissor (anel, abertura, coroa, capuz, taça, agulha, bloco, forquilha), empunhadura (lisa, enrolada, nervuras, luva, faixas), pomo (plano, gancho, ponta, bola, tampa pesada, anel) e guarda (sem, cruzada, aleta, duas aletas, arco de mão):

| Personagem | Emissor | Empunhadura | Pomo | Guarda |
| --- | --- | --- | --- | --- |
| Guardião | anel | nervuras | plano | — |
| Coldre | anel | luva | tampa pesada | — |
| Ancião | taça | luva | bola | — |
| Predestinado Aurora | abertura | nervuras | plano | — |
| Predestinado Eclipse | abertura | nervuras | gancho | aleta |
| Soberano | coroa | lisa | ponta | — |
| Sombra | capuz | enrolada | gancho | — |
| Sombra Desperta | capuz | nervuras | gancho | duas aletas |
| Bastião | bloco | luva | tampa pesada | duas aletas |
| Forja | bloco | faixas | tampa pesada | cruzada |
| Vespa | agulha | enrolada | ponta | — |
| Brasa | abertura | luva | bola | aleta |
| Garça | agulha | enrolada | anel | — |
| Eco | taça | enrolada | gancho | — |
| Corsária | abertura | enrolada | plano | arco de mão |
| Lince | bloco | faixas | plano | — |
| Espelho | agulha | lisa | plano | — |
| Haste | anel | faixas | — | duas aletas |
| Ceifador | forquilha nas duas pontas | faixas | — | marca no centro |

- Lâminas especiais: mais grossa (Bastião, Sombra Desperta), muito larga (Forja), finas e curtas (Vespa), longa e curta em mãos separadas (Brasa), em haste (Haste), dupla de cabo único (Ceifador).

## Luz

- O cenário tem luz-base fraca; as lâminas iluminam os corpos de verdade (mapas de normal ou luz 3D, conforme a técnica).
- **Luz no rosto (D7 (c), aprovada pelo autor em 17/11/2026; task 80):** a intensidade da luz que chega à pele e aos olhos tem um teto; a luz da lâmina continua perceptível no rosto, mas sem lavar as cores nem apagar olho e boca. Traje, cabelo e o resto do corpo recebem a luz como antes.
- Luzes do cenário (lua, sol, neon, faróis) são fracas, frias e nunca mais fortes que uma lâmina.
- **Arenas de sombra**: o eclipse da Cidadela e a escuridão da Tempestade escurecem arena e corpos; lâminas, a luz delas e os efeitos continuam com cor total.
- Reflexos: água do Santuário, laje do Telhado, sal das Salinas e metal da Plataforma refletem lâminas (e, na água, os lutadores).

## Animação

### Introduções dos lutadores

Entradas originais descritas em CHARACTERS.md, sem reproduzir enquadramentos, gestos ou silhuetas reconhecíveis de filmes. O corpo e a arma usam o mesmo rig, IK e grade de 2 u do combate. Preparação curta, gesto legível, ignição e assentamento na guarda da família antes do título; `blend_time` elimina o salto na liberação do combate. As duas armas da Vespa têm poses próprias durante o giro; o bastão do Ceifador acende as pontas em sequência. A câmera mantém ambos inteiros, sem aproximações adicionais, inclusive com efeitos reduzidos.

O Ceifador inicia imóvel, com capa e capuz temporários nas cores do traje. Leva a mão ao capuz e o baixa devagar em etapas na grade, encara o adversário, solta a capa, gira o cabo e acende uma ponta após a outra; termina na base baixa e larga da família. A capa solta usa o tecido existente e some em degraus antes do título; peças que pertencem ao traje escolhido permanecem. Pular remove somente os acessórios temporários. Sem novas texturas ou cores.

As entradas do rig continuam como reserva e como opção "Simples" quando a versão 1.3 trouxer as intros cinemáticas (ver "Representação cinemática (versão 1.3)").

As Opções mantêm a lista centralizada dentro de uma área rolável entre título e rodapé; a linha destacada permanece visível ao navegar por teclado ou gamepad. A paleta grava explicitamente as quatro cores de tier no recurso para evitar que a carga antecipada do editor encontre um array nulo; são as mesmas cores aprovadas acima.

### Princípios

- Toda ação tem 4 fases: **preparação** (o corpo e a lâmina anunciam o golpe) → **movimento** (arco rápido com rastro) → **impacto** (hit stop, efeitos) → **recuperação** (volta à guarda, momento vulnerável).
- A animação **obedece à simulação**: startup, active e recovery vêm dos dados do golpe; a animação é sincronizada a eles, nunca o contrário. A lâmina tem de passar pela hitbox real no active.
- **Velocidade com leitura**: a preparação é sempre legível, mesmo nos rápidos. O ativo é rápido e quase linear; a preparação desacelera no fim (antecipação); a recuperação volta com easing suave e follow-through curto.
- Nada de transições instantâneas ou poses que saltam: mistura curta entre ações e continuidade do arco nas sequências.
- **Sequências nunca repetem o arco**: cada golpe da cadeia tem trajetória própria e sai de onde o anterior terminou.
- Movimento secundário: capas, túnicas, cachecóis, cabelo, barbas e faixas reagem ao movimento, ao vento das arenas e aos impactos.

### Idle, caminhada e pulo

- **Idle**: respiração lenta, a lâmina balança levemente. Nunca totalmente parado. Exausto: respiração mais funda e guarda pendendo.
- **Caminhada**: passos curtos de base de luta (os pés não se cruzam), corpo sobe e desce, roupa arrasta para trás. Andar para trás é mais cauteloso.
- **Pulo**: impulso, pernas recolhidas, giros e cambalhotas conforme o personagem; aterrissagem com peso. **Pulo duplo**: todos dão uma cambalhota completa encolhidos, com a lâmina esticada à frente desenhando uma roda. Por família (`MotionFamily`: `double_jump_turns`, `double_jump_time`, `double_jump_corkscrew`, `air_twirl`): a Dançarina (Garça) dá duas voltas em parafuso, a Vespa uma volta em parafuso, o Ceifador gira o bastão na mão durante o salto, o Colosso gira mais devagar e o Golpeador mais rápido.

### Famílias de movimento

Personagens com o mesmo jeito de lutar compartilham a base de animação.

| Família | Personagens | Intenção | Como aparece |
| --- | --- | --- | --- |
| Guardião | Guardião, Ancião, Predestinado, protagonista Técnica | econômico, preciso, guarda firme | base baixa, preparação curta, corte direto, quase sem follow-through, sem giro de lâmina |
| Vespa | Vespa | duas lâminas, giros curtos | base leve e inquieta, cada golpe com sua lâmina, follow-through solto, tesoura e giro de lâmina no fim da sequência, forte com as duas |
| Agressor | Sombra, Sombra Desperta, protagonista Fúria | amplo, pressiona | tronco à frente, preparação alta atrás da cabeça, arcos longos com passo grande e quadril |
| Colosso | Bastião, Forja | pesado, inevitável | base larga e baixa, golpes curtos e secos, martelada sobre a cabeça, agacha no impacto, empurrão de ombro |
| Esgrimista | Espelho, Haste, Soberano | ereto, de ponta | tronco reto, preparação contida, estocadas com braço estendido, corte diagonal limpo |
| Dançarina | Garça, protagonista Voo | leve, acrobático | base alta, arcos largos com o corpo, pirueta na recuperação do forte |
| Golpeador | Brasa, Eco | enrolado, explosivo | base baixa, rápido subindo de baixo, forte ascendente com o corpo subindo junto; na Brasa, a lâmina curta entra como segundo tempo e como aparada |
| Ceifador | Ceifador | bastão duplo | bastão atravessado à frente, meias e voltas inteiras da arma, as pontas trocando de lugar |

### Poses de combate

| Estado | Pose |
| --- | --- |
| Rápido | lâmina recua curta, corte rápido com o tronco avançando, volta à guarda |
| Forte | preparação maior (lâmina bem atrás da cabeça, peso no pé de trás), corte longo com passo e quadril |
| Guarda | lâmina quase vertical à frente do corpo, mãos adiantadas, base baixa |
| Esquiva | corpo baixo e inclinado na direção da esquiva; rolamentos e saltos curtos conforme o personagem |
| Esquiva de precisão | inclinação breve para trás, joelhos baixos, recuo mínimo; varia a cada sucesso seguido. Entra em 3 ticks, recolhe a lâmina para perto do corpo e a ergue, segura no sucesso e volta à guarda suavemente |
| Atingido | tronco joga para trás, lâmina cai (só golpe de lâmina; os outros impactos têm reação própria, ver "Reações a impacto") |
| Desequilibrado | tronco aberto, lâmina tremulando, base desfeita |
| Atordoado | corpo curvado, lâmina apontando para o chão, balanço lento |
| Morto | cai para trás e a lâmina apaga |
| Lançar poder | lâmina para trás, mão livre à frente, corpo inclinado |
| Canalizar | mão livre estendida, tremor leve |
| Invocar | lâmina baixa ao lado, mão livre erguida ao céu |
| Estrangular | quem segura: mão estendida e firme; vítima: erguida, mãos no pescoço, pernas pendendo, lâmina caída |
| Congelado | parado na pose do instante, dentro da casca de gelo de energia |

### Reações a impacto (plano 05, task 109)

Cada tipo de impacto move o corpo de um jeito próprio, legível em silhueta, sem som e sem efeito. A linha "Atingido" da tabela acima passa a ser só a categoria `blade`. As reações são dados (clipes aditivos sobre a pose do momento, plano 05 §3), nunca regra: a simulação decide estado, duração e posição, e o clipe estica para caber nesse tempo. Decisões R1–R5 aprovadas pelo autor em 20/11/2026.

**Tempos de referência (todas as categorias):** entrada até 2 ticks no impacto (até 4 nos sustentados); sustentação esticada para a duração do estado na simulação; saída até 6 ticks depois que o estado acaba, nunca antes. Impactos repetidos (pulsos do Raio, raios da Tempestade, Dreno) não recomeçam o tranco: o corpo segura a pose e o pulso vira um acento pequeno.

| Categoria | Origem | Natureza do movimento | Silhueta-chave |
| --- | --- | --- | --- |
| `blade` | golpe de lâmina | tranco mais contido que o de hoje: o rápido sacode tronco e cabeça; o forte dá o passo atrás; a linha do corte decide o eixo (de cima afunda, de baixo ergue o queixo, estocada empurra o quadril) | tronco para trás, lâmina baixa à frente |
| `bolt` | disparo | golpe pontual: o ombro atingido torce para trás, a mão livre vai ao ponto, o corpo quase não sai do lugar | mão aberta no ombro, tronco torcido |
| `shock` | Raio, raios da Tempestade | corpo rígido e ereto, braço da lâmina travado, a mão livre contida junto ao quadril com os dedos esticados (tensa, nunca jogada para trás), tremor fino e rápido de pouca amplitude, joelhos cedendo aos poucos; ao soltar, um afrouxar curto | ereto, mão livre junto ao quadril, joelhos dobrando |
| `force` | Repulsão, Repulsão Suprema, Puxão | corpo levado inteiro na direção do empurrão, pés arrastando, braços para trás (para a frente no Puxão); o rolamento de hoje é o fim do clipe | inclinado para trás, lâmina arrastada atrás |
| `blunt` | Arremesso, Telecinese em Massa, Fratura, Arsenal | contusão: dobra no ponto do impacto (tronco; pernas na Fratura), perde o equilíbrio e se recupera pesado | dobrado para a frente, lâmina baixa |
| `cold` | Congelar | travado no meio do movimento, tremor de esforço, sem tranco | pose do instante (lâmina erguida, passo no meio) |
| `held` | Estrangular, Extração, Singularidade | erguido, mãos no pescoço, pés pendurados; na Extração, suspenso e encolhido | vertical, mãos no pescoço, pés fora do chão |
| `mind` | Truque Mental | no impacto, mão na cabeça; depois, por cima do que ele fizer (está livre), cabeça balançando devagar e ombros desalinhados | mão na cabeça, cabeça caída de lado |
| `drain` | Dreno ativo | por cima do que ele fizer (está livre): ombros caindo aos poucos, guarda um pouco mais baixa | ombros e guarda baixos |
| `clash` | choque de lâminas, fim de disputa | rebote: lâmina jogada para cima e para trás, meio passo atrás | lâmina alta atrás da cabeça |
| `shove` | empurrão de ombro sofrido | cambaleio para trás com os braços abertos (o de hoje) | base desfeita, braços abertos |
| `parry_recoil` | parry perfeito e resposta sofridos | desequilíbrio para trás com a lâmina jogada para fora, aberto para a punição | lâmina para trás na horizontal, peito aberto |
| `guard_break` | quebra de guarda | o atordoamento de hoje com o acento da quebra | curvado, lâmina para o chão |

Bloqueios (`BLOCK`, `POWER_BLOCKED`, `BOLT_BLOCKED`) ficam com o recuo de guarda atual na primeira leva; reação na guarda por categoria vem depois da task 119 (R5).

**Por família** (o jeito do corpo, em todas as categorias):

- **Guardião**: o padrão.
- **Colosso** (Bastião, Forja): firma os pés e encolhe; metade da inclinação e do recuo, base mais larga e mais baixa; no choque trava agachado; na força arrasta sem cair.
- **Dançarina** (Garça) e **Vespa**: giram para fora do golpe; a força vira meia-volta e a contusão um rolamento curto.
- **Agressor** (Sombra, Sombra Desperta): cede para a frente, de dentes cerrados, em vez de ser jogado para trás.
- **Esgrimista** (Espelho, Haste, Soberano): mantém a linha da lâmina; o corpo reage, a lâmina quase não sai do lugar.
- **Golpeador** (Brasa, Eco): encolhe e devolve o peso para baixo, pronto para subir no contra.
- **Ceifador**: apoia no bastão.
- **Versáteis** (Corsária, Lince): o padrão até a task 116 decidir se pedem jeito próprio.

**Por personagem** (só onde muda a leitura de quem ele é, R2): Sombra Desperta quase não cede (metade da escala, tremor contido, máscara sempre presente); Bastião e Forja com o tremor do choque mais grave (lento e largo); Ancião com a recuperação mais lenta; Garça com a meia-volta mais longa.

**Regras de qualidade** (plano 05 §4): nada de estalo entre ticks (até 8° de inclinação, 45° de lâmina e 12 px de mão fora do impacto); máscara, capuz e peças de cobertura presentes em 100% dos ticks; corpo desenhado com a categoria de quadro que o clipe declara, sem duas representações.

**Choque implementado (task 112):** o corpo desenhado usa o quadro de **guarda** durante o choque (o clipe declara a categoria, C3), porque a pose ereta e rígida fica perto dele e longe do quadro `hit`; por isso, com quadro desenhado, os braços aparecem na posição de guarda e não abertos como no protótipo. A leitura vem do corpo ereto e parado, do tremor fino e dos arcos elétricos. Braços travados e abertos dependem de quadro novo por personagem (R3, tasks 117 e 118).

**Mão livre no choque (AT-64, 26/11/2026):** a mão de trás fica junto ao quadril, abaixo do ombro e no máximo 14 u atrás dele em todo o clipe (medido pelos pontos do rig nos 18 personagens); antes ela ia quase na horizontal para trás. Clipe padrão `off_hand` (−3, −28), Colosso (−10, −26). Na Vespa a segunda lâmina acompanha a mão e fica ao lado do corpo.

**Força e contusão implementadas (task 113):** a Repulsão leva o corpo para trás com braços e lâmina ficando para trás, o Puxão o leva para a frente com os braços estendidos para quem puxa, as pedras dobram o tronco e a Fratura dobra os joelhos. O corpo desenhado usa os quadros de **ataque**, os mais próximos dessas poses (o quadro `hit` é o do tranco para trás); o rolamento da Repulsão vem depois do empurrão.

**Controle implementado (task 114):** frio e Estrangular como antes; a Extração suspende e encolhe o corpo em vez de congelar a pose; Truque Mental e Dreno são camadas leves por cima do que o lutador estiver fazendo (cabeça e ombros), sem mexer na lâmina, porque ele continua livre.

**Disparo implementado (task 115):** o disparo de blaster torce o ombro atingido e leva a mão livre ao ponto, sem jogar o corpo; a lâmina fica na guarda. Lâmina arremessada e onda do Corte Projetado reagem como golpe de lâmina.

**Família e personagem implementados (task 116):** cada família leva o seu jeito só nas categorias que o mostram. Colosso: choque agachado com tremor lento e largo (é a identidade de Bastião e Forja, os dois únicos da família, então fica na família), força com metade da inclinação e base larga, contusão encolhida. Dançarina e Vespa: a força vira meia-volta (o corpo afina de lado) e a contusão gira e encolhe. Agressor: na força, inclina menos e baixa a cabeça; no golpe de lâmina continua o tranco padrão por enquanto, porque ceder para a frente se afasta do quadro `hit` desenhado e o corpo cairia no manequim (fica para os quadros novos da R3). Esgrimista: na força o corpo vai para trás e a lâmina fica na linha. Golpeador: força e contusão encolhidas e baixas. Ceifador: força e contusão com o bastão apontado para o chão, apoiando. Guardião e **Versáteis ficam no padrão** (decisão da 116: Corsária e Lince não têm um jeito de corpo que os separe do padrão). Personagem: Sombra Desperta cede metade e treme metade; Ancião volta mais devagar do tranco e das poses; Garça faz a meia-volta mais longa.

**Folha de silhuetas:** `build/inspect/109_reaction_sheet.png` (P6: Guardião, Sombra, Bastião, Forja, Vespa e Garça × guarda e as 13 categorias), com poses-chave de um protótipo fora do jogo (`build/t109_poses.gd`, `build/t109_sheet.py`), sem som nem efeito. Valores finais de cada clipe saem das tasks 112 a 116, com folha e captura por categoria.

### Técnicas

- **Avanço com corte** (revisão aprovada): **duas etapas**, como nos duelos de espadachim. 1) Arrancada: o corpo dispara rente e inclinado, a lâmina recolhida atrás do quadril, quase sem rastro, com imagens residuais. 2) Corte: no fim do avanço, um corte rápido e largo (diagonal de baixo para cima; o Guardião de cima para baixo; o Ceifador gira o bastão), com o rastro inteiro e uma pausa curta na pose final antes de voltar à guarda. Implementado: a família escolhe o corte (`MotionFamily.dash_cut`; o Guardião desce) e o Ceifador gira o bastão na arrancada (`dash_twirl`); a pausa ocupa o primeiro terço da recovery.
- **Corte Projetado**: preparação alta atrás da cabeça, corte amplo até o chão e uma onda na cor da lâmina, sem repetição por tier.
- **Arremesso da lâmina**: lâmina recua atrás do corpo, soltura com passo e braço estendido; a mão vazia acompanha a volta.
- **Estocada**: lâmina recolhida no peito, braço todo estendido, passo longo.
- **Corte ascendente**: corpo abaixa com a lâmina atrás do quadril e sobe com ela até acima da cabeça.
- **Rajada**: quatro idas e voltas rápidas alternando a altura.
- **Investida da Haste** (substitui a Varredura): haste recolhida na altura do quadril, passo longo e braço da frente esticado até a ponta; a mão de trás empurra o cabo.
- **Investida descendente** (revisão aprovada): no alto do pulo, o corpo se encolhe e vira para baixo com a lâmina erguida (antecipação curta); depois desce numa **estocada para baixo** (ponta à frente do corpo, duas mãos no cabo) ou num **corte descendente** que termina batendo a lâmina no chão (ou no oponente, se ele estiver embaixo). No pouso: faíscas e poeira no ponto em que a lâmina toca o chão, joelho dobrado e pausa curta antes da recovery. Por família: Agressor e Ceifador com o corte descendente; Dançarina com a estocada após uma pirueta. Implementado (`MotionFamily.plunge_cut`, `plunge_pirouette`): a lâmina desce nos primeiros quadros do ativo, porque a hitbox já existe desde o início do mergulho; as outras famílias (na Galeria) usam a estocada. Faíscas pela receita `plunge_impact` e poeira/pedrinhas (`PowerVfxConfig.plunge_dust`, `plunge_chunks`) na ponta da lâmina, no evento de pouso.
- **Contraguarda (Guardião)**: desvio para cima com faíscas, meio passo atrás, estocada curta.
- Na grade, giros do corpo (fecho girado das sequências, esquiva com giro) são feitos achatando o corpo na horizontal (frente → perfil fino → costas → frente) enquanto a lâmina encurta em escorço ao passar por trás; a técnica Giro foi removida na fase 8. A mão livre abre a palma em poderes, empurrão e estrangulamento (peça `hand_open`).

### Disputa de lâminas

- Os dois se inclinam um contra o outro, base baixa, mãos recolhidas e erguidas; as lâminas cruzam num **X entre os rostos**, iluminando os dois.
- Quem está ganhando avança o tronco e o ponto de contato; quem perde recua e afunda a base. A leitura vem do corpo, sem barra nem número.
- Mãos e lâminas tremem cada vez mais; cada pressão é um empurrão curto da mão.
- **Vitória**: a lâmina empurra através do cruzamento até um corte baixo e volta à guarda, com o jeito da família (curto e controlado no Guardião, largo com giro na Vespa e na Dançarina, mínimo e preciso no Esgrimista, curto e pesado no Colosso). O perdedor fica desequilibrado.

### Finalizações

- **Braço**: fica o coto do ombro ao cotovelo; o antebraço com a mão sai girando (no braço da lâmina, o cabo já apagado cai junto).
- **Perna**: fica a coxa; canela e pé saem girando.
- **Cabeça**: o corpo cai sem a cabeça, com brasa no pescoço; a cabeça rola com capuz, máscara ou cabelo, sem rosto visível, e para no chão.
- A peça sai para longe de quem cortou, gira, pousa e fica no chão até o round acabar. Pontas cortadas em brasa que esfria em ~1,2 s. **Sem sangue**.
- A peça sai do lado certo: pela frente, o membro da frente; pelas costas, o de trás.
- **Queda pelo corte**: sem cabeça, o corpo cai de joelhos e depois tomba para a frente; sem perna, desaba rápido para trás; sem braço (ou sem finalização), cai para trás.
- **Brasa**: no coto, uma tampa em brasa (núcleo amarelo-quente `#ffd27a`, borda laranja `#ff7a2a`) esfria até cicatriz escura `#3a1a10` em ~1,6 s, pinga faíscas no primeiro 0,7 s e solta fumaça por ~3 s. A peça voa com rastro de brasa, solta fumaça ao pousar, e a cabeça rola pelo chão.
- **Personalização do protagonista** (fase 8): as bases do protagonista (Guardião, Sombra, Garça) têm peças opcionais de cabelo (`hair_short`, `hair_mid_wavy`, `hair_wavy`, `hair_long`, `hair_ponytail`, `hair_bun`), barba (`beard_short`, `beard_full`, `beard_long`, `beard_mustache`) e o peitoral de placas `plate` (no slot de acabamento, claro na Armadura de placas). A cor do cabelo e o tom de pele trocam os slots de paleta. Arquétipos, nunca réplicas.
- **Próteses** (fase 8, decisão do autor): o braço ou a perna perdidos num K.O. que não decide a partida voltam no round seguinte como **prótese robótica** até o fim da partida: o antebraço e a mão (ou a canela e a bota), que são as peças cortadas, trocam a paleta pelo metal (`UiPalette.prosthetic_metal`, material de prótese do rig), com a luz das lâminas por cima. Só apresentação.
- **Finalizações do rig** (antes chamadas "finalizações cinematográficas"; o código continua `cinematic_finisher` e `cinematic_ko`; não confundir com a **finalização cinemática** da versão 1.3, em "Representação cinemática"; K.O. decisivo; regra em GAME_DESIGN, seção 10): o corpo é cortado por um plano no shader do lutador e uma segunda cópia do rig, na mesma pose, mostra a outra metade; as metades se separam com física própria da apresentação e a borda do corte fica em brasa (amarelo-quente → laranja → cicatriz) soltando fumaça. Sem sangue.
  - **Avanço com corte**: rastro reto e claro pelo caminho; quem corta aparece parado atrás da vítima com a lâmina estendida na horizontal (~1,1 s); a vítima fica de pé um instante, a metade de cima desliza devagar pelo corte, tomba e cai; a de baixo desaba.
  - **Corte Projetado**: o mesmo corte na cintura, sem o rastro de quem corta.
  - **Investida descendente e Corte ascendente**: corte vertical; as duas metades caem para os lados.
  - **Arremesso da lâmina**: corte diagonal na parte de cima, que escorrega e cai.
  - **Puxão**: a vítima chega puxada e é cortada ao meio; as metades seguem voando para trás de quem puxou.
  - **Raio**: ~0,6 s de raio-X (corpo escuro piscando e um esqueleto estilizado de traços claros, crânio em círculo), depois o corpo escurece até carbonizado, solta fumaça e cai.
  - **Repulsão e Repulsão Suprema**: estouro de brasa e faíscas; o corpo inteiro é arremessado longe num arco e cai deitado.
  - **Estrangular**: estalo de brasa no pescoço e a queda.
  - **Desarme e execução** (forte): no impacto, os dois antebraços saem girando e a lâmina da vítima apaga; ela cai de joelhos com os cotos em brasa. Quem corta recolhe a lâmina atrás do ombro e passa um corte horizontal na altura do pescoço, marcado por um rastro reto e claro na cor da lâmina; a cabeça sai rolando e o corpo tomba para a frente.
  - **Tesoura** (forte da Vespa): o mesmo desarme; as duas lâminas abrem para trás e se fecham em X na altura do pescoço, com dois rastros cruzados.
  - **Duas lâminas** (forte parado da lâmina simples e da haste): duas etapas bem separadas. (1) Dois cortes rápidos, um em cada antebraço. (2) O cabo apagado da vítima cai, quica e para no chão. (3) Quem corta estende a mão livre aberta; na palma aparece a bola do Puxão, o cabo treme envolto em anéis claros de Fluxo, sobe e voa num arco girando até a mão, que fecha; a lâmina acende na cor da vítima. Precisa parecer domínio do Fluxo, nunca a lâmina surgindo na mão. (4) As duas lâminas se abrem, uma alta e uma baixa, dos dois lados do pescoço, com uma pausa curta. (5) Fecham em X com dois rastros, cada um na cor da sua lâmina. (6) A cabeça sai; o corpo fica de pé um instante, cai de joelhos e tomba para a frente. (7) No fim, a lâmina emprestada apaga e o cabo cai da mão.
  - **Execução por cima** (forte parado do Colosso): o impacto empurra a vítima para trás e ela cai de joelhos; quem corta ergue a lâmina reta acima da cabeça, pausa e desce com força; o corte vertical separa as metades, que caem para os lados.
  - **Giro duplo** (forte parado do Ceifador): o bastão gira inteiro na frente do corpo e leva os dois antebraços; a vítima fica de pé sem as mãos; o segundo giro, mais largo, passa pelo pescoço; ela cai de joelhos e tomba.
  - **Giro** (forte de avanço da Garça): movimento contínuo. Corte baixo girando que desequilibra a vítima; a Garça passa por trás dela (desenhada atrás do corpo) em duas piruetas; de costas, corte horizontal no pescoço; a lâmina sobe num arco fluido; ela termina composta, lâmina baixa, enquanto o corpo cai. Três rastros: baixo, horizontal e subida.
  - **Execuções de família**: quatro exclusivas por família, com a personalidade dela: Guardião limpo e técnico; Agressor brutal e rápido; Colosso pesado e de cima para baixo; Vespa com as duas lâminas; Esgrimista em linha reta e elegante; Golpeador em finta e resposta; Dançarina em giros e saltos; Ceifador com a lâmina dupla em roda; Versáteis misturando lâmina e tiro. Seguem estilizadas, sem sangue.
  - **Estilo por personagem** (`FinisherStyle`): a coreografia é a mesma e muda o jeito. Soberano: deliberado, mais lento e ereto (domínio). Sombra Desperta: rápido, inclinado e com passo largo. Predestinado: confiante, sem esforço; gira a lâmina emprestada ao pegá-la. Ancião: lento e econômico, gestos curtos. Garça: fluida, pirueta e giro da lâmina na passagem para a preparação. Os outros usam a coreografia base.
  - **Estocada** (forte de avanço do Esgrimista): o braço estende e a lâmina atravessa o peito, com a ponta saindo pelas costas; no ponto de entrada abre um anel em brasa que esfria até cicatriz. Quem estoca segura um instante e recolhe; a vítima cai de joelhos e tomba para a frente.
- **Ferimento** (braço/perna) durante o round: talho cauterizado diagonal sobre o membro (borda vermelho-escura `#5a1410`, núcleo em brasa pulsando devagar), brasas subindo de vez em quando e sombra leve no membro, até a Cura terminar ou o round acabar. Braço ferido: guarda mais baixa. Perna ferida: manca (passada curta e o corpo afunda quando o peso cai nela).

## Interface

Minimalista, cinematográfica, legível e pouco intrusiva. Uma única fonte: **Oxanium** (SIL Open Font License). Detalhes em [UI_UX.md](UI_UX.md).

## O que evitar

- Aparência genérica de jogo mobile; brilho em tudo.
- Detalhe que apaga a silhueta.
- Animações robóticas, sem easing ou sem antecipação; velocidade ilegível.
- Gore, sangue, órgãos.
- Qualquer traje, rosto, capacete, marca ou símbolo reconhecível da franquia.


### Ícones de lâmina

Os nós de Lâmina usam a mesma grade de 24×24, contorno de um pixel, tons planos e filtro nearest dos ícones de poder. Glifos originais por estilo de técnica (arco, avanço, arremesso, estocada, ascendente, rajada, investida, mergulho e onda) mostram uma lâmina no destaque neutro do UiPalette. Habilidades usam um glifo por tipo (golpe, postura, avanço, carga, salto). Gerados por `tools/art/make_power_icons.py`, em `assets/ui/blade/<id>.png`; sem cor de caminho ou tier.

### Instinto Superior

Postura de ativação calma, joelhos suaves, lâmina baixa e palma aberta junto ao peito. Nas esquivas: inclinar o tronco contra horizontais/arcos, meio passo atrás contra ascendentes, giro curto em escorço contra estocadas e deslize baixo contra descendentes. Nenhum teleporte, cabelo transformado, silhueta nova ou referência visual de outra obra. A simulação escolhe e guarda a variante; a pose apenas a lê. Aura e olhos usam UiPalette.text com toque da cor de tier. O ícone de 24×24 representa um olho sob quatro marcas abertas de movimento, no azul da Aurora.

### Singularidade Devastadora (task 05)

Silhueta irregular de rocha em torno de um núcleo do fundo quase preto (UiPalette.background), com pequenos planos de UiPalette.rock e rock_light. O centro mistura flow_tiers[tier] com UiPalette.eclipse, mantendo o violeta do tier III e vermelho no Ápice. Arcos finos e faixas descontínuas na grade de pixels substituem distorção suave; nada de buraco negro fotográfico, espiral borrada ou nova paleta. O glifo de 24×24 é um anel quebrado e quatro placas convergentes, no Eclipse.
