# Caçada a chefes

Missões independentes da campanha, com o Guardião já experiente. Não alteram a cronologia, os finais ou os atributos permanentes. Regras, fases e recompensas em [GAME_DESIGN.md](../GAME_DESIGN.md#caçada-a-chefes-task-09); apresentação em [UI_UX.md](../design/UI_UX.md#caçada-a-chefes). Dados em `data/hunts/`, textos em `localization/strings.csv` com prefixo `HUNT_`.

## A última lição / The Last Lesson

O Ancião recebe o Guardião no Santuário Alagado. A prova mede a leitura de fortes, depois a paciência contra a defesa, por fim a escolha de poderes para encerrar o Instinto Superior. Três parries perfeitos e vitória liberam o visual Viajante do Guardião; o treino não pede que o jogador deixe de atacar.

| Parte | Voz | Português | English |
| --- | --- | --- | --- |
| Antes | Ancião | Não procure a abertura na minha lâmina. Escute o intervalo entre os golpes. | Do not search my blade for an opening. Listen to the space between strikes. |
| Depois | Narração | A água volta ao silêncio. A lição segue nos passos de quem parte. | The water falls silent again. The lesson travels with the one who leaves. |

## O olho da tempestade / Eye of the Storm

O Soberano intercepta o Guardião no Convés em Voo. Raio controla a aproximação; Tempestade exige ler as marcas e mudar de lugar. O limite de 90 segundos impede esperar indefinidamente pelo medidor. Vitória dentro do prazo libera a cor do Arcade do Guardião.

| Parte | Voz | Português | English |
| --- | --- | --- | --- |
| Antes | Soberano | O convés não vai esperar. Atravesse a tempestade antes que o céu se feche. | The deck will not wait. Cross the storm before the sky closes. |
| Depois | Narração | As nuvens se abrem atrás do cargueiro. Pela primeira vez, o horizonte está livre. | The clouds part behind the freighter. For the first time, the horizon is clear. |

## O peso do vazio / Weight of the Void

A Sombra Desperta ocupa a Cidadela do Eclipse. Avanços e Puxão dão lugar à Singularidade e à perseguição curta. É preciso deixar uma massa ser lançada e terminar seu percurso com os dois vivos, depois derrotar a Sombra. Interromper todas as criações ou matar antes não cumpre a prova. A recompensa é a cor do desafio da Sombra comum.

| Parte | Voz | Português | English |
| --- | --- | --- | --- |
| Antes | Sombra Desperta | Tudo cai na mesma direção. Quero ver você escolher outro caminho. | Everything falls the same way. Show me you can choose another path. |
| Depois | Narração | A última pedra toca o chão. Sem a esfera, a cidadela parece imensa e vazia. | The last stone reaches the ground. Without the sphere, the citadel feels vast and empty. |

Os três epílogos podem ser revistos pela lista de caçadas concluídas. Não liberam encontros ou finais da Galeria da História, que conserva a progressão da campanha.

## Caçadas da Saga

Ficam em `data/saga/` e não entram no menu avulso de Caçadas. Todas usam a IA do duelo por fase (limiar de vida, perfil e poderes do personagem), sem vida inflada.

### O guardião do santuário / The Sanctuary Warden (capítulo 5, Eclipse)

Bastião no Santuário Alagado; três defesas perfeitas e vitória. `data/saga/sanctuary_warden.tres`.

### A última defesa / The Last Defense (capítulo 7, Aurora)

A Brasa segura o portão do Anel Orbital. Fases: Brasa acesa (Puxão para a pressão curta), Gelo na passagem (a partir de 60%: Congelar primeiro, mais poderes) e Última defesa (a partir de 30%: Raio e agressão alta). Condição: vencer em até 100 s. `data/saga/hunts/ember_gate.tres`.

| Parte | Voz | Português | English |
| --- | --- | --- | --- |
| Antes | Brasa | O portão é meu. Venha buscá-lo. | The gate is mine. Come and take it. |
| Depois | Narração | A Brasa recua. O portão do Anel fica aberto. | Ember falls back. The Ring's gate stands open. |

### A última dança / The Last Dance (capítulo 7, Eclipse)

A Garça guarda o acesso à Floresta Lumínica. Fases: Passo leve (Repulsão), Pedras no ar (a partir de 60%: Arremesso primeiro, fortes mais frequentes) e Última dança (a partir de 30%: agressão alta). Condição: vencer em até 120 s, antes que a dança acabe. `data/saga/hunts/heron_gate.tres`.

| Parte | Voz | Português | English |
| --- | --- | --- | --- |
| Antes | Garça | A floresta é minha pista. Dance comigo uma última vez. | The forest is my floor. Dance with me one last time. |
| Depois | Narração | A Garça para de dançar. O caminho até o Ancião se abre. | Heron stops dancing. The way to the Elder opens. |

