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

## Prompt final — attack

Referências anexadas, nesta ordem: `art/reference/guardian/guardian_idle_x4.png` e `art/source/guardian/idle_01.png`, aprovada pelo autor em 07/11/2026. Corte curto descendente para a frente, passo curto e ambas as mãos no mesmo cabo; preservar identidade e roupa do idle.

```text
Use case: stylized-concept.
Asset type: single attack key pose for a modular 2D fighter rig.
Image 1 is the original in-game reference. Image 2 is the approved idle pose and is the primary reference for the exact same person's face, hair, clothes, equipment, proportions, and pixel scale. Change only the pose to an attack. Generate one image of one fighter only.
Crisp pixel art character, original dark science fiction knight-samurai design.
Hard pixel edges, no anti-aliasing, no blur, no gradients, no dithering on the body.
Limited palette of about 16 body colors. Tinted outline, one shade darker than the adjacent color, never pure black.
Three-tone cel shading: light, mid, shadow.
Glowing energy blade with a pure white core and a saturated cyan edge (#7fe4ff); keep its edge hard and self-contained, without bloom or spill onto the background or body.
Full body, strict side view, facing right, both feet visible, neutral readable silhouette. Active moment of a short, precise downward-forward cut toward the right: front knee bent over a short forward step, rear foot planted, torso leaning forward slightly, both hands on the same short hilt extended forward at lower chest height. The single straight blade points forward and slightly downward to the right, continuing the cut from the high guard. Compact controlled movement with minimal follow-through, no spin. Short brown hair, uncovered head, lowered hood behind the neck. Preserve the approved idle's compact proportions and exact identity. Show one frozen attack pose, no motion trails, no arcs, no sparks, no extra weapons or objects.
Matte earth-brown knee-length tunic with a simple split hem, dark brown-charcoal underclothes, restrained brown trim, broad leather belt with a plain rectangular buckle, plain leather bracers, dark mid-calf boots. Straight short dark grip, flat pommel, one simple metal emitter ring, no crossguard. Large readable cloth folds, no decorative markings.
Body palette: cloth #493b31 #6b5a48 #8b785e; underclothes #1f1b19 #2e2925 #3c3630; trim #413024 #5a4632; skin #855d49 #b08a6e; hair #352118 #4a3222; metal #697782 #9aa3ad; leather #3a2c22; eye #ffb22e.
Use one uniform coarse pixel grid across the entire image, approximately 95 to 100 logical pixels from head to soles, enlarged with identical square blocks and hard nearest-neighbor edges. Leave empty magenta margin around the complete body and blade.
Flat solid magenta background (#FF00FF), no floor, no cast shadow, no glow on the background. Every background pixel, including gaps between limbs and around the blade, must be exactly #FF00FF. No magenta or nearby pink-purple hues anywhere on the fighter. Neutral overhead/front form lighting only, no colored rim lighting or reflected blade lighting on body parts.
No text, no letters, no logos, no emblems, no insignia, no symbols on clothing, no watermark, no frame.
Preserve the exact head, face profile, hair and lowered hood shapes from the approved idle image. Make the action restrained: torso almost upright, short forward step, hands slightly farther forward than idle, blade angled down-forward at about 20 degrees. Minimal displacement, same compact silhouette. Reproduce all boundaries using opaque charcoal or brown pixel squares. Exact flat #FF00FF matte everywhere outside the fighter and blade. No purple or pink fringes on any edge. Make the image clean pixel art with flat blocks and no texture. The background color must never mix into the subject.
```

## Prompt final — hit

Referências anexadas: `art/reference/guardian/guardian_idle_x4.png` e `art/source/guardian/idle_01.png`, aprovada pelo autor. `attack_09.png` também aprovada pelo autor em 07/11/2026. Tronco recuando para a esquerda, rosto ainda para a direita e guarda baixando; sem ferimento explícito.

```text
Use case: stylized-concept.
Asset type: single hit-reaction key pose for a modular 2D fighter rig.
Image 1 is the original in-game reference. Image 2 is the approved idle pose and is the primary reference for the exact same person's face, hair, clothes, equipment, proportions, and pixel scale. Change only the pose to a restrained hit reaction. Generate one image of one fighter only.
Crisp pixel art character, original dark science fiction knight-samurai design.
Hard pixel edges, no anti-aliasing, no blur, no gradients, no dithering on the body.
Limited palette of about 16 body colors. Tinted outline, one shade darker than the adjacent color, never pure black.
Three-tone cel shading: light, mid, shadow.
Glowing energy blade with a pure white core and a saturated cyan edge (#7fe4ff); keep its edge hard and self-contained, without bloom or spill onto the background or body.
Full body, strict side view, facing right, both feet visible, neutral readable silhouette. A readable restrained hit reaction: torso and shoulders recoil backward toward the left, chin lifted slightly, knees bent and both feet planted in a stable short stance. The fighter still faces right. Both hands retain the same short hilt, but the guard drops toward the front hip and the single straight blade points diagonally downward to the right, with its tip fully visible and away from the boots. Keep the head, face profile, short brown hair and lowered hood exactly recognizable from image 2. Preserve the approved idle's compact proportions. One frozen pose only, no attacker, no blood, no wounds, no impact marks, no motion trails, no sparks, no extra objects.
Matte earth-brown knee-length tunic with a simple split hem, dark brown-charcoal underclothes, restrained brown trim, broad leather belt with a plain rectangular buckle, plain leather bracers, dark mid-calf boots. Straight short dark grip, flat pommel, one simple metal emitter ring, no crossguard. Large readable cloth folds, no decorative markings.
Body palette: cloth #493b31 #6b5a48 #8b785e; underclothes #1f1b19 #2e2925 #3c3630; trim #413024 #5a4632; skin #855d49 #b08a6e; hair #352118 #4a3222; metal #697782 #9aa3ad; leather #3a2c22; eye #ffb22e.
Use one uniform coarse pixel grid across the entire image, approximately 95 to 100 logical pixels from head to soles, enlarged with identical square blocks and hard nearest-neighbor edges. Leave empty magenta margin around the complete body and blade.
Flat solid magenta background (#FF00FF), no floor, no cast shadow, no glow on the background. Every background pixel, including gaps between limbs and around the blade, must be exactly #FF00FF. No magenta or nearby pink-purple hues anywhere on the fighter. Neutral overhead/front form lighting only, no colored rim lighting or reflected blade lighting on body parts.
No text, no letters, no logos, no emblems, no insignia, no symbols on clothing, no watermark, no frame.
Use opaque charcoal or brown squares for clean silhouette boundaries. Exact flat #FF00FF matte everywhere outside the fighter and blade. No purple or pink fringes on any edge. Flat color pixel blocks with no texture. The background color must never mix into the subject.
```

## Resultado e continuidade

Piloto concluído em 07/11/2026. `idle_01.png`, `attack_09.png` e `hit_01.png` aprovadas pelo autor, nessa ordem. Ataque: nove gerações, oito descartadas por resíduo de magenta; idle e hit aceitas na primeira geração. As três selecionadas têm zero `magenta_residue`, confirmado novamente em execução conjunta do pipeline; os demais erros de paleta e as marcações de recorte na lâmina estão registrados para a task 27. Total: onze gerações, três aprovadas e oito descartes; nenhum limite do plano sinalizado. Os prompts acima são os das tentativas aceitas. Prompts completos e resultados por tentativa em `art/source/guardian/prompts.md`; contagem em `_lessons.md`. Próximo passo: extração e comparação das peças na task 27, sem alterar o rig nesta task.

## Retrato — task46,09/11/2026

Fonte: `art/source/portraits/guardian.png`; tentativa `art/source/portraits/guardian_01.png`. Busto em três quartos, cabeça inteira, fundo magenta, luz de borda na cor padrão da lâmina. Cabelo curto castanho, rosto sem barba e capuz baixado preservados; rim ciano #7fe4ff. Sem símbolos identificados. Prompt completo e referências em `art/source/portraits/prompts.md`. Original preservado sem redução, limpeza ou quantização; destino64×64 na integração. Seleção técnica, aprovação humana pendente.
