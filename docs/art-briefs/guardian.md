# Brief: Guardião / Guardian

Herda [_style-base.md](_style-base.md). Referência: `art/reference/guardian/`. Task 26 em `build/agent_tasks/`. Paleta em [_palettes.md](_palettes.md).

> Antes de levar ao gerador, reescreva em inglês e descreva o personagem como original de ficção científica sombria. Nenhum nome do jogo no prompt.

## Dados do jogo

| Item | Valor |
| --- | --- |
| Caminho | Aurora |
| Lâminas | `#7fe4ff`, `#5f8bff`, `#3fffc8` |
| Movimento | Família de movimento — Guardião: econômico, preciso, guarda firme. Base baixa, guarda quase parada, preparação curta e corte direto, quase sem follow-through. P |

## Visual atual (`content/CHARACTERS.md`)

túnica até os joelhos em tom terroso (`#6b5a48`), corpo `#2e2925`; capuz abaixado; cabelo curto castanho; cinto largo de couro com fivela, braçadeiras de couro, botas escuras até a metade da canela. Postura ereta e controlada. Guarda alta: lâmina para cima e para a frente. Cabo com anel no emissor.

## Direção do piloto (task 26)

**Silhueta:** cabeça descoberta com cabelo curto, capuz abaixado formando um volume pequeno atrás do pescoço, ombros contidos, túnica reta até os joelhos com abertura para a passada. Base baixa e firme, pés separados, tronco controlado; guarda alta com lâmina inclinada para cima e para a direita. Preservar as proporções da referência `art/reference/guardian/guardian_idle_x4.png`, já na grade de 1,5 u por pixel, com corpo de aproximadamente 95–100 pixels lógicos.

**Roupa:** tecido fosco terroso em três tons no manto e na túnica externa, roupa interna carvão amarronzado, acabamento marrom discreto. Cinto largo de couro com fivela retangular lisa, braçadeiras de couro sem marcas e botas escuras até a metade da canela. Dobras grandes e poucas, legíveis na grade; nenhuma decoração, inscrição, insígnia ou símbolo. Pele morena e cabelo castanho curto conforme a referência e a paleta aprovada.

**Punho:** cabo reto curto com pega escura, pomo plano e um único anel metálico no emissor. Sem guarda transversal, ornamentos ou marcas. Metal nos dois tons da paleta; lâmina ciano `#7fe4ff` com núcleo branco, sem luz de recorte sobre roupa ou pele.

**Poses-chave:** `idle` com guarda alta estável; `attack` com passo curto e corte direto, sem giro e com pouca continuação; `hit` com tronco recuando e lâmina baixando, sem ferimento explícito. Gerar nessa ordem, somente após aprovação do autor da pose anterior. A partir de `attack`, anexar também a imagem `idle` aprovada.

**Retrato:** busto de 64×64, reservado à task 46.

## Prompt final — idle

Referência anexada: `art/reference/guardian/guardian_idle_x4.png`. Uma única imagem, sem redução ou limpeza do original. Prompt-base sem o trecho de recorte de luz.

```text
Use case: stylized-concept.
Asset type: single idle key pose for a modular 2D fighter rig.
Use the attached reference image for the fighter's identity, proportions, outfit, and controlled high guard. Generate one image of one fighter only.
Crisp pixel art character, original dark science fiction knight-samurai design.
Hard pixel edges, no anti-aliasing, no blur, no gradients, no dithering on the body.
Limited palette of about 16 body colors. Tinted outline, one shade darker than the adjacent color, never pure black.
Three-tone cel shading: light, mid, shadow.
Glowing energy blade with a pure white core and a saturated cyan edge (#7fe4ff); keep its edge hard and self-contained, without bloom or spill onto the background or body.
Full body, strict side view, facing right, both feet visible, neutral readable silhouette. Stable low fighting stance, upright controlled torso, short brown hair, uncovered head, lowered hood behind the neck. Hands forward holding the short hilt in a firm high guard, blade angled upward and forward to the right. Preserve the reference's compact proportions.
Matte earth-brown knee-length tunic with a simple split hem, dark brown-charcoal underclothes, restrained brown trim, broad leather belt with a plain rectangular buckle, plain leather bracers, dark mid-calf boots. Straight short dark grip, flat pommel, one simple metal emitter ring, no crossguard. Large readable cloth folds, no decorative markings.
Body palette: cloth #493b31 #6b5a48 #8b785e; underclothes #1f1b19 #2e2925 #3c3630; trim #413024 #5a4632; skin #855d49 #b08a6e; hair #352118 #4a3222; metal #697782 #9aa3ad; leather #3a2c22; eye #ffb22e.
Use one uniform coarse pixel grid across the entire image, approximately 95 to 100 logical pixels from head to soles, enlarged with identical square blocks and hard nearest-neighbor edges. Leave empty magenta margin around the complete body and blade.
Flat solid magenta background (#FF00FF), no floor, no cast shadow, no glow on the background. Every background pixel, including gaps between limbs and around the blade, must be exactly #FF00FF. No magenta or nearby pink-purple hues anywhere on the fighter. Neutral overhead/front form lighting only, no colored rim lighting or reflected blade lighting on body parts.
No text, no letters, no logos, no emblems, no insignia, no symbols on clothing, no watermark, no frame.
```

## Resultado e continuidade

Piloto iniciado em 07/11/2026. Tentativas e resultados do pipeline serão registrados em `art/source/guardian/prompts.md`; contagem em `_lessons.md`. A task permanece aberta até aprovação das três poses pelo autor.
