# ASSETS

Todo asset do projeto (arte, fonte, som, música, shader de terceiros) tem uma linha aqui, no mesmo commit em que entra. Sem origem e licença conhecidas e compatíveis, o asset não entra. Nenhum asset oficial de Star Wars ou de outra franquia.

| Arquivo | Tipo | Autor / origem | Licença | Observação |
| --- | --- | --- | --- | --- |
| `assets/boot_splash_clean.png` | tela de carregamento, 1672×941 px | Nicolas Grotto (autor do projeto); emblema e texto retirados da imagem original | mesma licença do projeto | sabre, estrelas e nebulosa; sem logo nem texto da franquia |
| `assets/icon.png` | ícone do jogo e do navegador, 256×256 px | recorte do punho de `assets/boot_splash_clean.png`, por `tools/art/make_icon.py` | mesma licença do projeto | sem logo nem texto |
| `addons/godot_mcp_toolkit/` | addon de editor | NPGameDev, Godot MCP Toolkit 1.1.2 | MIT (código); logo e ícones do addon não licenciados para reuso, por isso `icon.svg` fica fora do repositório | ferramenta de desenvolvimento, fora dos builds |
| `assets/fonts/oxanium/Oxanium-Variable.ttf` | fonte | The Oxanium Project Authors (sevmeyer/oxanium), via Google Fonts | SIL Open Font License 1.1 (`assets/fonts/oxanium/OFL.txt`) | fonte única da interface (UI_UX.md); variável, pesos 200 a 800 |
| `assets/fonts/arrows/DuelArrows.ttf` | fonte (só as setas ← ↑ → ↓) | original do projeto, gerada por `tools/art/make_arrow_font.py` | original (mesma licença do projeto) | fallback da Oxanium no tema, que não tem setas; na Web não há fontes do sistema para emprestar |
| `assets/characters/<id>/*.png`, `art.tres` | arte de personagem em pixel art na grade do mundo (mapas de material e de normal) | original do projeto, pintado por `tools/art/paint_fighters.py` a partir de `tools/art/fighter_specs.py` | original (mesma licença do projeto) | peças do rig 2D; as cores vêm dos trajes em `data/characters/`; Guardião, Sombra e Garça têm ainda as variantes de cabelo (`hair_*`), barba (`beard_*`) e o peitoral `plate` da personalização da História |
| `assets/audio/sfx/*.wav` | efeitos sonoros | original do projeto, sintetizado por `tools/audio/synth_audio.py` (osciladores, ruído e envelopes, sem amostras) | original (mesma licença do projeto) | lâminas, impactos, corpo, interface |
| `assets/audio/powers/*.wav` | efeitos sonoros dos poderes (lançamento, impactos, loops de canalização, quebras) | original do projeto, sintetizado por `tools/audio/synth_audio.py` (osciladores, ruído e envelopes, sem amostras) | original (mesma licença do projeto) | poderes do Fluxo |
| `assets/audio/music/*.wav` | música (camadas base, percussão e tensão) dos temas do duelo, sagrado e de chefe | original do projeto, composta e sintetizada por `tools/audio/synth_audio.py` | original (mesma licença do projeto) | música dinâmica do duelo; variações por arena e tema dos chefes |
| `assets/audio/ambience/*.wav` | ambiência | original do projeto, sintetizada por `tools/audio/synth_audio.py` | original (mesma licença do projeto) | uma por arena (Refino, Santuário, Mina, Telhado, Anel, Floresta, Salinas, Convés, Cume, Cidadela, Forja de Magma) |
| Onda de Repulsão em `presentation/effects/power_view.gd` | VFX procedural na grade de pixels | original do projeto, geometria de arco e faixas de opacidade desenhada em GDScript | original (mesma licença do projeto) | sem textura externa; parâmetros em `data/balance/power_vfx_config.tres`, cores de tier no `UiPalette` |
| `data/intros/*.tres` | animações de introdução por poses do rig | original do projeto, arquétipos descritos em `content/CHARACTERS.md` | original (mesma licença do projeto) | 15 entradas; as duas variantes do Predestinado compartilham a entrada; reutilizam peças, paletas, brilho e áudio existentes |
| `assets/ui/powers/*.png` | vinte e um ícones de poder em pixel art, 24×24 | original do projeto, gerados por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifos determinísticos, borda do pintor e cores do `UiPalette`; um por `PowerData.id`, filtro nearest |
| `assets/ui/blade/ability_charge.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/ability_dash.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/ability_leap.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/ability_stance.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/ability_strike.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/blade_arc.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/blade_dash.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/blade_flurry.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/blade_lunge.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/blade_plunge.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/blade_rising.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/blade_throw.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/blade_thrust.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/blade_wave.png` | ícone de lâmina, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | glifo neutro no destaque do UiPalette, filtro nearest |
| `assets/ui/blade/blade_shot.png` | ícone das técnicas de disparo, 24×24 | original do projeto, gerado por `tools/art/make_power_icons.py` | original (mesma licença do projeto) | blaster genérico e dois traços, no destaque do UiPalette |

| `assets/ui/powers/higher_instinct.png` | ícone do Instinto Superior, 24×24 | original, gerado por `tools/art/make_power_icons.py` | mesma licença do projeto | olho entre arcos partidos; paleta Aurora |
| `assets/audio/powers/instinct.wav` | ativação do Instinto Superior | original, sintetizado por `tools/audio/synth_audio.py::instinct_sounds` | mesma licença do projeto | osciladores e ruído determinístico, sem amostras |
| `assets/audio/bolts/bolt_shot.wav` | tiro de disparo | original, sintetizado por `tools/audio/synth_audio.py::bolt_sounds` | mesma licença do projeto | osciladores e ruído determinístico, sem amostras |
| `assets/audio/bolts/bolt_deflect.wav` | disparo desfeito na guarda | original, sintetizado por `tools/audio/synth_audio.py::bolt_sounds` | mesma licença do projeto | chiado curto e parciais, sem amostras |
| `assets/audio/bolts/bolt_reflect.wav` | disparo devolvido pelo parry | original, sintetizado por `tools/audio/synth_audio.py::bolt_sounds` | mesma licença do projeto | chiado e tom ascendente, sem amostras |
| `assets/audio/bolts/bolt_hit.wav` | disparo acertando o corpo | original, sintetizado por `tools/audio/synth_audio.py::bolt_sounds` | mesma licença do projeto | baque curto, sem amostras |
| `assets/audio/powers/instinct_evade.wav` | esquiva automática do Instinto Superior | original, sintetizado por `tools/audio/synth_audio.py::instinct_sounds` | mesma licença do projeto | sopro curto, sem amostras |

| `assets/ui/powers/singularity.png` | ícone da Singularidade, 24×24 | original, gerado por `tools/art/make_power_icons.py` | mesma licença do projeto | anel partido e placas convergentes na paleta Eclipse |
| `assets/audio/powers/singularity.wav` | criação grave ascendente | original, sintetizado por `tools/audio/synth_audio.py::singularity_sounds` | mesma licença do projeto | osciladores e ruído determinístico, sem amostras |
| `assets/audio/powers/singularity_extract.wav` | extração de placas | original, sintetizado por `tools/audio/synth_audio.py::singularity_sounds` | mesma licença do projeto | osciladores e ruído determinístico, sem amostras |
| `assets/audio/powers/singularity_throw.wav` | arremesso da massa | original, sintetizado por `tools/audio/synth_audio.py::singularity_sounds` | mesma licença do projeto | osciladores e ruído determinístico, sem amostras |
| `assets/audio/powers/singularity_impact.wav` | impacto da massa | original, sintetizado por `tools/audio/synth_audio.py::singularity_sounds` | mesma licença do projeto | osciladores e ruído determinístico, sem amostras |
| Singularidade em `presentation/effects/debris_layer.gd` e `power_view.gd` | núcleo, placas e marcas procedurais | original do projeto, geometria na grade e pool visual existente | mesma licença do projeto | paleta central, sem textura externa ou shader de blur |
| `data/hunts/last_lesson.tres`, `storm_eye.tres`, `weight_of_void.tres` e falas `HUNT_*` | missões, padrões e narrativa da Caçada a chefes | original do projeto, descrito em `content/HUNTS.md` | mesma licença do projeto | reutilizam arte, arenas, efeitos e sons registrados; sem asset audiovisual externo novo |
| `assets/infiltration/training_tiles.png` | atlas de quatro tiles superiores, 32×32 px | original, gerado por `tools/art/make_infiltration_tiles.py` | mesma licença do projeto | paleta central, grade de 2 u, placas/parede/caixa/faixa; sem imagens externas |
| `assets/infiltration/training_sprites.png` | Guardião, boneco e emissor vistos de cima, 24×28 px | original, gerado por `tools/art/make_infiltration_tiles.py` | mesma licença do projeto | quatro tons, contorno seletivo, base funcional da nova vista, sem assets externos |
| `data/infiltration/training_map.tres` | mapa original do treino e emissores | original do projeto | mesma licença do projeto | usa atlas e sons originais já registrados, sem recompensa ou escrita de progresso |
| Lâmina, disparos, faíscas e anel em `presentation/infiltration/infiltration_view.gd` | geometria procedural na grade superior | original do projeto | mesma licença do projeto | paleta central, pool de efeitos e anel de parry perfeito, sem imagens externas |

| `assets/infiltration/enemy_sprites.png` | soldado, sentinela, pesado, atirador, drone e escudeiro superiores, 24×28 px cada | original, gerado por `tools/art/make_infiltration_tiles.py` | Próprio do projeto (CC0 sugerido) | Sem silhuetas de franquia |
| `assets/infiltration/walker.png` | andador blindado superior, 48×56 px | original, gerado por `tools/art/make_infiltration_tiles.py` | Próprio do projeto (CC0 sugerido) | Desenho próprio, sem silhueta de veículo de franquia |
| `assets/audio/infiltration/suspicion.wav` | aviso curto de suspeita | original, sintetizado por `tools/audio/synth_audio.py::infiltration_sounds` | mesma licença do projeto | osciladores e envelope, sem amostras |
| `assets/audio/infiltration/alarm.wav` | padrão pulsado de alarme, 1 s | original, sintetizado por `tools/audio/synth_audio.py::infiltration_sounds` | mesma licença do projeto | osciladores e pulsos, sem amostras |
| `data/infiltration/patrol_map.tres` e `data/infiltration/enemies/*.tres` | extensão original do treino com rotas, painel e acessos de reforço | original do projeto | mesma licença do projeto | reaproveita atlas/sons registrados; sem missão ou recompensa |
| Cones, símbolos de suspeita, painel e marcas de acesso em `InfiltrationView` | geometria superior na grade | original do projeto | mesma licença do projeto | paleta central; cones recortados por paredes, indicadores legíveis com efeitos reduzidos |
| `data/infiltration/missions/*.tres` | seis layouts e objetivos originais | original, gerado por `tools/infiltration/make_missions.py` | Próprio do projeto (CC0 sugerido) | Dados de mapa em grade; sem dados externos |
| `assets/infiltration/previews/*.png` | imagem de cada missão, 480×170 px | original, gerado por `tools/infiltration/make_missions.py` a partir dos tiles e sprites do projeto | Próprio do projeto (CC0 sugerido) | Recorte do mapa real com composição de guardas |
| `assets/infiltration/heroes/*.png` | um personagem do elenco visto de cima, 24×28 px, com paleta codificada | original, gerado por `tools/art/make_infiltration_tiles.py` | Próprio do projeto (CC0 sugerido) | Silhueta lida das partes da arte; cores vêm do traje |
| `assets/infiltration/prisoner.png` | prisioneiro superior sem arma, 24×28 px | original, gerado por `tools/art/make_infiltration_tiles.py` | mesma licença do projeto | mesma silhueta humana, túnica clara da paleta; sem amostras |
| Terminal, extração e marcador de escolta em `InfiltrationView` | geometria na grade superior | original do projeto | mesma licença do projeto | cores centrais e marcas por forma, inclusive com efeitos reduzidos |

| `assets/space/needle.png`, `anvil.png`, `spear.png` | naves do jogador em vista superior | original, gerado por `tools/art/make_ships.py` | Próprio do projeto (CC0 sugerido) | Sem silhuetas de franquia |
| `assets/space/previews/*.png` | imagem de cada missão de naves, 480×170 px | original, gerado por `tools/space/make_missions.py` a partir da nebulosa e das naves do projeto | Próprio do projeto (CC0 sugerido) | Composição com as naves de cada missão |
| `assets/space/training_ship.png` | nave Trama, 40×40 px | original, gerada por `tools/art/make_ships.py::player` | mesma licença do projeto | placas e motores assimétricos, quatro tons da paleta central, sem referência de franquia |
| `assets/space/target_drone.png` | drone-alvo, 32×32 px | original, gerado por `tools/art/make_ships.py::drone` | mesma licença do projeto | corpo octogonal e emissor lateral original |
| `assets/space/nebula.png` | nebulosa periódica, 256×128 px | original, gerada por `tools/art/make_ships.py::nebula` | mesma licença do projeto | campo trigonométrico periódico em quatro opacidades, sem imagem externa |
| `assets/audio/space/engine.wav` | motor em laço de 1 s | original, sintetizado por `tools/audio/synth_audio.py::space_sounds` | mesma licença do projeto | osciladores e ruído filtrado com crossfade, sem amostras |
| `assets/audio/space/shot.wav` | tiro primário de 0,10 s | original, sintetizado por `space_sounds` | mesma licença do projeto | osciladores e envelope, sem amostras |
| `assets/audio/space/charge.wav` | aviso de tiro de 0,30 s | original, sintetizado por `space_sounds` | mesma licença do projeto | tons ascendentes, sem amostras |
| `assets/audio/space/boost.wav` | impulso de 0,28 s | original, sintetizado por `space_sounds` | mesma licença do projeto | ar filtrado e oscilador, sem amostras |
| `assets/audio/space/shield.wav` | escudo de 0,18 s | original, sintetizado por `space_sounds` | mesma licença do projeto | parciais vítreas, sem amostras |
| `assets/audio/space/hull.wav` | impacto no casco de 0,16 s | original, sintetizado por `space_sounds` | mesma licença do projeto | ruído filtrado e grave, sem amostras |
| `assets/audio/space/explosion.wav` | destruição de 0,42 s | original, sintetizado por `space_sounds` | mesma licença do projeto | ruído com semente local e oscilador grave, sem amostras |
| `data/space/training_arena.tres`, naves e armas em `data/space/` | arena, conjunto e alvos do treino de voo | original do projeto | mesma licença do projeto | posicionamento fixo e dados independentes do duelo |
| Estrelas, rastros, escudo e fragmentos em `presentation/space/` | geometria na grade de pixels | original do projeto | mesma licença do projeto | semente própria, pools visuais e cores do UiPalette |
| `assets/space/fighter.png`, `interceptor.png`, `gunship.png`, `launcher.png` | quatro silhuetas de inimigos, 32/48 px | originais, `tools/art/make_ships.py::mission_sprite` | mesma licença do projeto | placas originais e paleta central |
| `assets/space/capital.png`, `turret.png`, `generator.png`, `engine.png`, `weakpoint.png` | capital de 96 px e seções de 32 px | originais, `mission_sprite` | mesma licença do projeto | seções independentes; nenhuma imagem externa |
| `assets/space/debris.png` | destroço poligonal, 48 px | original, `mission_sprite` | mesma licença do projeto | contorno irregular determinístico, paleta central |
| `assets/space/boss.png` | Ferro de maré, casco de 96 px | original, `mission_sprite` | mesma licença do projeto | espinha com placas largas e recessos, paleta central |
| `assets/audio/space/missile.wav` | lançamento guiado, 0,24 s | original, `tools/audio/synth_audio.py::space_sounds` | mesma licença do projeto | ruído filtrado e varredura tonal, sem amostras |
| `data/space/missions/*.tres`, novas naves/armas e `upgrades.tres` | cinco missões, chefe e oficina | originais, `tools/space/make_missions.py` e configuração do projeto | mesma licença do projeto | dados próprios, reaproveitam assets registrados |
| Cápsula de míssil, leques de preparação e marcações de abertura em `SpaceView` | geometria procedural | original do projeto | mesma licença do projeto | formas diferenciadas e paleta central; sem textura externa |
| `assets/blasters/pistol.png` | pistola original angular, mapa de material, 0,5 px/u | original, `tools/art/paint_blasters.py` + `fighter_parts.py::blaster_parts` | mesma licença do projeto | paleta do traje, contorno e tons do pipeline existente |
| `assets/blasters/revolver.png`, `carbine.png`, `sniper.png` e `_n` | blasters do Arsenal, com paleta codificada | original, gerado por `tools/art/paint_blasters.py` | Próprio do projeto (CC0 sugerido) | Sem desenho de arma de franquia |
| `assets/blasters/pistol_n.png` | pistola original angular, mapa normal, 0,5 px/u | original, `tools/art/paint_blasters.py` + `fighter_parts.py::blaster_parts` | mesma licença do projeto | paleta do traje, contorno e tons do pipeline existente |
| `assets/blasters/holster.png` | coldre de quadril, mapa de material, 0,5 px/u | original, `tools/art/paint_blasters.py` + `fighter_parts.py::blaster_parts` | mesma licença do projeto | paleta do traje, contorno e tons do pipeline existente |
| `assets/blasters/holster_n.png` | coldre de quadril, mapa normal, 0,5 px/u | original, `tools/art/paint_blasters.py` + `fighter_parts.py::blaster_parts` | mesma licença do projeto | paleta do traje, contorno e tons do pipeline existente |
| `assets/blasters/rifle.png` | rifle original de coronha curta, mapa de material, 0,5 px/u | original, `tools/art/paint_blasters.py` + `fighter_parts.py::blaster_parts` | mesma licença do projeto | paleta do traje, contorno e tons do pipeline existente |
| `assets/blasters/rifle_n.png` | rifle original de coronha curta, mapa normal, 0,5 px/u | original, `tools/art/paint_blasters.py` + `fighter_parts.py::blaster_parts` | mesma licença do projeto | paleta do traje, contorno e tons do pipeline existente |
| `assets/blasters/sling.png` | suporte de dorso, mapa de material, 0,5 px/u | original, `tools/art/paint_blasters.py` + `fighter_parts.py::blaster_parts` | mesma licença do projeto | paleta do traje, contorno e tons do pipeline existente |
| `assets/blasters/sling_n.png` | suporte de dorso, mapa normal, 0,5 px/u | original, `tools/art/paint_blasters.py` + `fighter_parts.py::blaster_parts` | mesma licença do projeto | paleta do traje, contorno e tons do pipeline existente |
| `data/blasters/*.tres`, `data/characters/holster/*.tres` e `data/techniques/{double_draw,retreat_draw,covering_fire}.tres` | armas, estilo e golpes da História | dados originais do projeto | mesma licença do projeto | reutilizam arte corporal, ícones e áudio já registrados |
| `assets/blaster_ops/covers.png` | atlas original de cobertura destrutível, quatro quadros de 32×32 px | `tools/art/make_blaster_ops.py::cover_atlas`, reutiliza o atlas industrial | mesma licença do projeto | três estados de dano e destroço, cores de UiPalette |
| `assets/blaster_ops/crusher.png` | Esmagador original, 24×28 px | `tools/art/make_blaster_ops.py::crusher` | mesma licença do projeto | ombros largos e maça curta |
| `assets/blaster_ops/duelist.png` | Duelista original, 24×28 px | `tools/art/make_blaster_ops.py::duelist` | mesma licença do projeto | esguio, de capuz; lâmina desenhada pelo jogo |
| `assets/blaster_ops/rusher.png` | Investidor original, 24×28 px | `tools/art/make_blaster_ops.py::rusher` | mesma licença do projeto | ombros, capacete, botas e bastão originais, mesma grade e paleta |
| `assets/blaster_ops/ally_rifleman.png`, `ally_gunner.png`, `ally_sharpshooter.png`, `ally_medic.png`, `ally_blade.png` | Aliados originais, 24×28 px | `tools/art/make_blaster_ops.py::ally` | mesma licença do projeto | mesma figura do prisioneiro, com faixa de cor e arma próprias de cada papel |
| `assets/blaster_ops/warden.png` | Guarda de campo original, 28×32 px | `tools/art/make_blaster_ops.py::warden` | mesma licença do projeto | emissor de campo no peito, mesma grade e paleta |
| `assets/blaster_ops/sapper.png` | Sapador original, 24×28 px | `tools/art/make_blaster_ops.py::sapper` | mesma licença do projeto | colete de cargas vermelhas, silhueta leve |
| `assets/blaster_ops/repairer.png` | Reparador original, 24×28 px | `tools/art/make_blaster_ops.py::repairer` | mesma licença do projeto | mochila com marca clara e antena |
| `assets/blaster_ops/ironstride.png` | Passo de Ferro, andador bípede original, 64×72 px | `tools/art/make_blaster_ops.py::ironstride` | mesma licença do projeto | casco octogonal visto de cima com canhão único deslocado; desenho próprio, sem reproduzir veículo de nenhuma franquia. Pés desenhados pela vista |
| `data/blaster_ops/` | arena, arquétipos, conjuntos de armas reais e adaptações de poderes de Operações | dados originais do projeto | mesma licença do projeto | task 17 remove arma temporária; reutiliza sprites, armas e áudio já registrados; sem amostras externas |
| `assets/blaster_ops/previews/encircled_yard.png` | imagem da Arena, 480×170 px | original, `tools/blaster_ops/make_missions.py`, Layout/atlas de Infiltração | mesma licença do projeto | recorte do mapa real, sem arte externa |
| `assets/blaster_ops/previews/breach_line.png` | imagem do Assalto, 480×170 px | original, `tools/blaster_ops/make_missions.py`, Layout/atlas de Infiltração | mesma licença do projeto | recorte do mapa real, sem arte externa |
| `assets/blaster_ops/previews/defense_node.png` | imagem da Defesa, 480×170 px | original, `tools/blaster_ops/make_missions.py`, Layout/atlas de Infiltração | mesma licença do projeto | recorte do mapa real, sem arte externa |
| `assets/blaster_ops/previews/extraction_window.png` | imagem da Resistência, 480×170 px | original, `tools/blaster_ops/make_missions.py`, Layout/atlas de Infiltração | mesma licença do projeto | recorte do mapa real, sem arte externa |
| `assets/blaster_ops/previews/ally_corridor.png` | imagem da Escolta, 480×170 px | original, `tools/blaster_ops/make_missions.py`, Layout/atlas de Infiltração | mesma licença do projeto | recorte do mapa real, sem arte externa |
| `assets/blaster_ops/previews/retreat_vector.png` | imagem do Rival, 480×170 px | original, `tools/blaster_ops/make_missions.py`, Layout/atlas de Infiltração | mesma licença do projeto | recorte do mapa real, sem arte externa |
| `assets/blaster_ops/previews/training_infiltration.png` | imagem do Treino de Infiltração, 480×170 px | original, `tools/blaster_ops/make_missions.py`, Layout/atlas de Infiltração | mesma licença do projeto | recorte do mapa real, sem arte externa |
| `assets/blaster_ops/previews/training_incursion.png` | imagem do Treino de Incursão, 480×170 px | original, `tools/blaster_ops/make_missions.py`, Layout/atlas de Infiltração | mesma licença do projeto | recorte do mapa real, sem arte externa |
| `assets/blaster_ops/previews/siege_core.png` | imagem do Chefe, 480×170 px | original, `tools/blaster_ops/make_missions.py`, Layout/atlas de Infiltração | mesma licença do projeto | recorte do mapa real, sem arte externa |
| `data/blaster_ops/missions/*.tres`, `data/blaster_ops/enemies/{turret,rival_*,boss_*}.tres` | sete Incursões, ondas, torres, rival e fases do chefe | dados originais, `tools/blaster_ops/make_missions.py` | mesma licença do projeto | reutilizam sprites e áudio existentes; nenhuma dependência nova |

## Dados de Operação contínua (task 19)

| Asset | Origem | Licença |
| --- | --- | --- |
| `data/blaster_ops/roguelite/catalog.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/chunks/approach.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/chunks/core.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/chunks/corridor.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/chunks/gate.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/chunks/relays.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/chunks/yard.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/modifiers/fragile.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/modifiers/haste.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/modifiers/heat.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/rewards/elite.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/rewards/veteran.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/rewards/victory.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/rooms/boss.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/rooms/combat.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/rooms/elite.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/rooms/event.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/roguelite/rooms/rest.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/upgrades/blade.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/upgrades/cadence.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/upgrades/capacity.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/upgrades/cooling.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/upgrades/deflection.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/upgrades/dodge.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/upgrades/health.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |
| `data/blaster_ops/upgrades/power.tres` | Dados originais do projeto; trechos reutilizam mapas e atlas próprios de Operações | Mesma licença do projeto |

## Cabos das lâminas (task 23)

| Arquivo | Origem | Licença |
| --- | --- | --- |
| `data/hilts/hilt_catalog.tres` | Dados originais do projeto; o desenho é feito por código em `presentation/fighters/hilt_painter.gd` | Do projeto |

## Pipeline de imagens (task 25)

**Decisão sobre `art/source/`: as imagens ficam fora do git.** Cada frame-chave gerado tem de 1 a 3 MB. Com três poses por lutador, extras, retentativas, retratos e fundos, a conta passa de 300 MB ao fim do elenco, e o repositório inteiro hoje tem dezenas de MB. O histórico do git nunca perderia esse peso depois de versionado.

| O quê | Onde | Git |
| --- | --- | --- |
| Imagem bruta gerada | `art/source/<id>/*.png` | fora; o autor mantém cópia própria |
| Manifesto e registro de prompts | `art/source/<id>/parts.json`, `prompts.md` | versionados, são a receita reproduzível |
| Referência do sprite atual | `art/reference/<id>/` | fora; sai de `run.py reference` |
| Resultado intermediário e relatórios | `art/processed/<id>/` | fora; sai de `run.py` |
| Paleta `.gpl` | `art/palettes/*.gpl` | versionada; sai de `run.py gpl` |
| Peça final | `assets/characters/<id>/` | versionada, com linha nesta tabela |

A pasta `art/` não entra no export (`exclude_filter`) e tem `.gdignore`, para a Godot não importar as imagens brutas. Se a origem de uma peça se perder, a peça final no repositório continua valendo; só deixa de ser regenerável.

| Arquivo | Origem | Licença |
| --- | --- | --- |
| `art/palettes/*.gpl` | Gerado do documento `docs/art-briefs/_palettes.md`, com cores do próprio projeto | Do projeto |
| `art/source/guardian/idle_01.png` (local, fora do git; receita em `prompts.md`) | Gerador integrado OpenAI `image_gen` (gpt-image), plano sem API key, 07/11/2026; referência própria `guardian_idle_x4.png`; aprovada pelo autor em 07/11/2026 | Output atribuído ao usuário na medida permitida pela lei, conforme [Termos de Uso da OpenAI, seção Content](https://openai.com/policies/terms-of-use/), vigentes em 01/01/2026 e consultados em 07/11/2026; não implica exclusividade nem licença de terceiros |
| `art/source/guardian/attack_01.png` a `attack_09.png` (locais, fora do git; prompts em `prompts.md`) | Gerador integrado OpenAI `image_gen` (gpt-image), plano sem API key, 07/11/2026; referências próprias `guardian_idle_x4.png` e idle aprovado; 01–08 descartadas por chroma, 09 aprovada pelo autor em 07/11/2026 | Output atribuído ao usuário na medida permitida pela lei, conforme [Termos de Uso da OpenAI, seção Content](https://openai.com/policies/terms-of-use/), vigentes em 01/01/2026 e consultados em 07/11/2026; não implica exclusividade nem licença de terceiros |
| `art/source/guardian/hit_01.png` (local, fora do git; prompt em `prompts.md`) | Gerador integrado OpenAI `image_gen` (gpt-image), plano sem API key, 07/11/2026; referências próprias `guardian_idle_x4.png` e idle aprovado; aprovada pelo autor em 07/11/2026 | Output atribuído ao usuário na medida permitida pela lei, conforme [Termos de Uso da OpenAI, seção Content](https://openai.com/policies/terms-of-use/), vigentes em 01/01/2026 e consultados em 07/11/2026; não implica exclusividade nem licença de terceiros |
| `assets/characters/guardian_hybrid/{head,hair,torso,skirt,hilt}.png` e `_n.png`, `art.tres` | peças do Guardião (b, híbrido) extraídas de `art/source/guardian/idle_01.png` por `tools/art/pipeline/run.py parts`, 07/11/2026; texels encobertos completados pelas peças pintadas por código; demais peças continuam as de `assets/characters/guardian/` | mesma origem e termos de `idle_01.png` (acima), com as partes por código sob a licença do projeto |
| `assets/characters/guardian_ai/*.png`, `art.tres` | peças do Guardião (a, tudo por IA) extraídas do mesmo idle pela mesma ferramenta, 07/11/2026; sai do jogo se o autor escolher (b) | mesma origem e termos de `idle_01.png` |
| `docs/tasks/img/piloto_guardiao_comparacao.png` | captura do jogo (Guardião atual, a e b), 07/11/2026 | mesma licença do projeto e dos termos acima |

## Grade de 1,5 u (task 24)

As peças dos lutadores (`assets/characters/**`), as armas (`assets/blasters/**`) e as cenas das arenas geradas (`arenas/*/*.tscn`) foram regeneradas pelas mesmas ferramentas do projeto (`tools/art/paint_fighters.py`, `paint_blasters.py`, `make_arenas.py`), agora na grade lida de `EffectsConfig.units_per_pixel` por `tools/art/grid.py`. A origem e a licença continuam as já registradas acima. O gerador passou a pintar em todos os lutadores a peça opcional `plate`, o peitoral de placas da protagonista, que só aparece quando escolhida.


## ?udio original 1.2 ? teste do menu (task 29)

| Arquivo | Origem / ferramenta / data | Licen?a / atribui??o |
| --- | --- | --- |
| `assets/audio/music/test_menu.wav` | Composi??o pr?pria; numpy 2.4.5, `tools/audio/music/render.py`, 07/11/2026 | Mesma licen?a do projeto; sem material de terceiros; SHA-256 em `manifest_test_menu.json` |
| `assets/audio/music/test_menu.ogg` | Codifica??o do mestre pr?prio; ffmpeg 8.0/libvorbis, 07/11/2026 | Mesma licen?a do projeto; sem atribui??o externa; SHA-256 em `manifest_test_menu.json` |

## ?udio original 1.2 ? cat?logo (task 30)

| Arquivo | Origem / ferramenta / data | Licen?a / atribui??o |
| --- | --- | --- |
| `assets/audio/music/opening_base.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/opening_base.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/opening_percussion.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/opening_percussion.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/opening_tension.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/opening_tension.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `data/audio/opening_music.tres` | Dados pr?prios de sincroniza??o, 07/11/2026 | Mesma licen?a do projeto |
| `assets/audio/music/menu_base.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/menu_base.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/menu_percussion.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/menu_percussion.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/menu_tension.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/menu_tension.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `data/audio/menu_music.tres` | Dados pr?prios de sincroniza??o, 07/11/2026 | Mesma licen?a do projeto |
| `assets/audio/music/select_aurora_base.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/select_aurora_base.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/select_aurora_percussion.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/select_aurora_percussion.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/select_aurora_tension.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/select_aurora_tension.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `data/audio/select_aurora_music.tres` | Dados pr?prios de sincroniza??o, 07/11/2026 | Mesma licen?a do projeto |
| `assets/audio/music/select_eclipse_base.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/select_eclipse_base.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/select_eclipse_percussion.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/select_eclipse_percussion.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/select_eclipse_tension.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/select_eclipse_tension.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `data/audio/select_eclipse_music.tres` | Dados pr?prios de sincroniza??o, 07/11/2026 | Mesma licen?a do projeto |
| `assets/audio/music/arena_industrial_base.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/arena_industrial_base.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/arena_industrial_percussion.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/arena_industrial_percussion.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/arena_industrial_tension.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/arena_industrial_tension.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `data/audio/arena_industrial_music.tres` | Dados pr?prios de sincroniza??o, 07/11/2026 | Mesma licen?a do projeto |
| `assets/audio/music/arena_sacred_base.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/arena_sacred_base.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/arena_sacred_percussion.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/arena_sacred_percussion.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/arena_sacred_tension.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/arena_sacred_tension.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `data/audio/arena_sacred_music.tres` | Dados pr?prios de sincroniza??o, 07/11/2026 | Mesma licen?a do projeto |
| `assets/audio/music/arena_boss_base.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/arena_boss_base.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/arena_boss_percussion.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/arena_boss_percussion.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/arena_boss_tension.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/arena_boss_tension.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `data/audio/arena_boss_music.tres` | Dados pr?prios de sincroniza??o, 07/11/2026 | Mesma licen?a do projeto |
| `assets/audio/music/victory_base.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/victory_base.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/victory_percussion.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/victory_percussion.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/victory_tension.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/victory_tension.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `data/audio/victory_music.tres` | Dados pr?prios de sincroniza??o, 07/11/2026 | Mesma licen?a do projeto |
| `assets/audio/music/defeat_base.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/defeat_base.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/defeat_percussion.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/defeat_percussion.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/defeat_tension.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/defeat_tension.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `data/audio/defeat_music.tres` | Dados pr?prios de sincroniza??o, 07/11/2026 | Mesma licen?a do projeto |
| `assets/audio/music/arcade_final_base.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/arcade_final_base.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/arcade_final_percussion.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/arcade_final_percussion.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `assets/audio/music/arcade_final_tension.ogg` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `art/source/audio/arcade_final_tension.wav (mestre local regener?vel)` | Composi??o original; `tools/audio/music/render.py`, numpy e ffmpeg/libvorbis, 07/11/2026; SHA-256 em `manifest_all.json` | Mesma licen?a do projeto; sem material externo ou atribui??o exigida |
| `data/audio/arcade_final_music.tres` | Dados pr?prios de sincroniza??o, 07/11/2026 | Mesma licen?a do projeto |

## ?udio original 1.2 ? efeitos revisados (task 31)

| Arquivo | Origem / ferramenta / data | Licen?a / atribui??o |
| --- | --- | --- |
| `assets/audio/bolts/bolt_deflect.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/bolts/bolt_hit.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/bolts/bolt_reflect.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/bolts/bolt_shot.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/infiltration/alarm.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/infiltration/suspicion.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/absorption.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/arsenal_launch.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/barrier_absorb.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/barrier_loop.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/bolt_strike.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/cast.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/choke.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/cleave.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/cleave_return.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/drain_loop.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/focus.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/fracture.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/fracture_burst.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/freeze.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/freeze_break.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/heal.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/instinct.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/instinct_evade.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/lightning_loop.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/lightning_snap.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/mark_tick.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/mass_rumble.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/mind_twist.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/pull.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/repulse.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/resisted.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/rock_impact.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/rock_lift.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/sanctuary.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/sanctuary_break.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/singularity.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/singularity_extract.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/singularity_impact.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/singularity_throw.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/storm_rise.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/supreme_push.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/thunder.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/whistle.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/wrath.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/powers/wrath_armor.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/blade_hum.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/block.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/clash.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/dodge.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/evade.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/exhaustion.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/extinguish.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/guard_break.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/heartbeat.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/hit_heavy.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/hit_light.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/ignition.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/jump.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/knockout.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/land.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/lock_loop.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/lock_press.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/lock_tie.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/lock_win.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/parry.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/perfect_parry.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/rejected.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/shove.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/step.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/swing_heavy.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/swing_light.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/ui_back.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/ui_confirm.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/ui_move.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/sfx/wound.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/space/boost.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/space/charge.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/space/engine.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/space/explosion.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/space/hull.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/space/missile.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/space/shield.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |
| `assets/audio/space/shot.wav` | S?ntese original; `tools/audio/synth_audio.py --sfx --verify`, numpy 2.4.5, 07/11/2026; SHA-256 em `sfx_manifest.json` | Mesma licen?a do projeto; sem amostras externas ou atribui??o exigida |

## Recursos de integração de áudio (task 32)

| Arquivo | Origem / ferramenta / data | Licença / atribuição |
| --- | --- | --- |
| `data/audio/runtime_bus_layout.tres` | Layout original do projeto, filtros existentes e limitador do motor, 07/11/2026 | Mesma licença do projeto; sem conteúdo externo |
| `data/audio/screen_music.tres` | Mapeamento original das telas para as faixas próprias, 07/11/2026 | Mesma licença do projeto |
