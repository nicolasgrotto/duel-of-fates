# Guardião — registro de geração (task 26)

## Encerramento — 07/11/2026

O autor aprovou as três poses em sequência: `idle_01.png`, `attack_09.png` e `hit_01.png`. Total: onze imagens geradas, três aprovadas e oito descartadas por chroma; nenhum limite do plano sinalizado. Reconferência conjunta das três selecionadas com o comando padrão, sem alterar tolerâncias: zero `magenta_residue` em cada uma. O relatório local atual contém as três imagens. Originais preservados fora do git; nenhuma peça do rig foi alterada. Próximo passo: task 27, por outro processo, para paleta, extração e comparação das peças.

## hit_01 — 07/11/2026

- Ferramenta: `image_gen` integrado (gpt-image), sem API key; modelo específico não exposto.
- Referências anexadas: `art/reference/guardian/guardian_idle_x4.png` e `art/source/guardian/idle_01.png`, aprovada pelo autor. Ataque `attack_09.png` aprovado pelo autor antes deste pedido.
- Arquivo: `art/source/guardian/hit_01.png`, original intacto de 1202×1309 pixels, copiado sem redução, limpeza ou retoque.
- Estado: **aceita pelo agente; aprovada pelo autor em 07/11/2026**. Corpo inteiro de lado para a direita, tronco recuando para a esquerda, guarda baixando e ambos os pés visíveis. Mantém rosto, cabelo, roupa e equipamento do idle aprovado; sem ferimento explícito, chão ou sombra. Nenhuma letra, logo, emblema, insígnia ou símbolo observado.
- Pipeline: `python tools/art/pipeline/run.py image art/source/guardian/hit_01.png --palette guardian --output art/processed/guardian`; **0 `magenta_residue`**, critério de chroma cumprido. Saída 1 por 210 `off_palette`, 43 `rim_light` na região da lâmina (x=78–114, y=102–124) e 1 `color_count`: 254 outros erros. Bloco 9, grade 134×146, 138 cores e três detalhes para revisão manual. Não declarar pipeline integralmente aprovado; paleta e extração das peças ficam para a task 27.
- Relatórios atuais: `art/processed/guardian/report.txt` e `report.json`; resultados das poses anteriores preservados neste registro.
- Limite do plano: não sinalizado; cota restante desconhecida.
- Continuidade atualizada: última pose aprovada pelo autor; task 26 concluída. Altura lógica exata e adequação ao rig não validadas nesta etapa; revisão das peças na task 27.

### Prompt enviado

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

## attack_09 — 07/11/2026

- Ferramenta: `image_gen` integrado (gpt-image), sem API key; modelo específico não exposto.
- Referências anexadas: `art/reference/guardian/guardian_idle_x4.png` e `art/source/guardian/idle_01.png`, aprovada pelo autor.
- Arquivo: `art/source/guardian/attack_09.png`, original intacto de 1202×1309 pixels.
- Estado: **aceita pelo agente; aprovada pelo autor em 07/11/2026**. Corpo inteiro em perfil para a direita, passo curto e corte direto, mesma identidade, roupa e equipamento do idle. Nenhuma letra, logo, emblema, insígnia ou símbolo observado; sem chão nem sombra. Original sem retoque, redução ou limpeza.
- Pipeline: `python tools/art/pipeline/run.py image art/source/guardian/attack_09.png --palette guardian --output art/processed/guardian`; **0 `magenta_residue`**. Saída 1 por 92 `rim_light` na região da lâmina (x=106–155, y=113–130), 366 `off_palette` e 1 `color_count`: 459 outros erros. Bloco 7,45, grade 162×176, 207 cores e quatro detalhes para revisão manual. Não declarar pipeline integralmente aprovado; paleta e extração das peças ficam para a task 27.
- Relatórios atuais: `art/processed/guardian/report.txt` e `report.json`. Resumos por tentativa preservados neste documento, pois o comando sobrescreve os relatórios.
- Limite do plano: não sinalizado; cota restante desconhecida.
- Continuidade atualizada: ataque aprovado pelo autor; `hit_01.png` gerada e aguardando aprovação. Não foi validada a altura lógica exata nem a adequação ao rig.

### Prompt enviado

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

## attack_08 — 07/11/2026

- Ferramenta: `image_gen` integrado (gpt-image), sem API key; mesmas duas referências da tentativa 01.
- Arquivo: `art/source/guardian/attack_08.png`, original intacto de 1202×1309 pixels.
- Estado: **descartada**, sem retoque, por 1 `magenta_residue` em (58, 80).
- Pipeline: `python tools/art/pipeline/run.py image art/source/guardian/attack_08.png --palette guardian --output art/processed/guardian`; saída 1; 1 `magenta_residue`, 115 `rim_light`, 392 `off_palette`, 1 `color_count`. Bloco 7,58, grade 159×173, 177 cores e onze detalhes para revisão manual. Limite do plano não sinalizado.

### Prompt enviado

```text
Use case: stylized-concept.
Asset type: single attack key pose for a modular 2D fighter rig.
Image 1 is the original in-game reference. Image 2 is the approved idle pose and is the primary reference for the exact same person's face, hair, clothes, equipment, proportions, and pixel scale. Change only the pose to an attack. Generate one image of one fighter only.
Crisp pixel art character, original dark science fiction knight-samurai design.
Hard pixel edges, no anti-aliasing, no blur, no gradients, no dithering on the body.
Limited palette of about 16 body colors. Tinted outline, one shade darker than the adjacent color, never pure black.
Three-tone cel shading: light, mid, shadow.
Glowing energy blade with a pure white core and a saturated cyan edge (#7fe4ff); keep its edge hard and self-contained, without bloom or spill onto the background or body.
Full body, strict side view, facing right, both feet visible, neutral readable silhouette. Active moment of a short, precise downward-forward cut toward the right: front knee bent over a short forward step, rear foot planted, torso leaning forward slightly, both hands on the same short hilt extended forward at chest height. The single straight blade points horizontally to the right at the end of a short controlled downward cut from the high guard. Compact controlled movement with minimal follow-through, no spin. Short brown hair, uncovered head, lowered hood behind the neck. Preserve the approved idle's compact proportions and exact identity. Show one frozen attack pose, no motion trails, no arcs, no sparks, no extra weapons or objects.
Matte earth-brown knee-length tunic with a simple split hem, dark brown-charcoal underclothes, restrained brown trim, broad leather belt with a plain rectangular buckle, plain leather bracers, dark mid-calf boots. Straight short dark grip, flat pommel, one simple metal emitter ring, no crossguard. Large readable cloth folds, no decorative markings.
Body palette: cloth #493b31 #6b5a48 #8b785e; underclothes #1f1b19 #2e2925 #3c3630; trim #413024 #5a4632; skin #855d49 #b08a6e; hair #352118 #4a3222; metal #697782 #9aa3ad; leather #3a2c22; eye #ffb22e.
Use one uniform coarse pixel grid across the entire image, approximately 95 to 100 logical pixels from head to soles, enlarged with identical square blocks and hard nearest-neighbor edges. Leave empty magenta margin around the complete body and blade.
Flat solid magenta background (#FF00FF), no floor, no cast shadow, no glow on the background. Every background pixel, including gaps between limbs and around the blade, must be exactly #FF00FF. No magenta or nearby pink-purple hues anywhere on the fighter. Neutral overhead/front form lighting only, no colored rim lighting or reflected blade lighting on body parts.
No text, no letters, no logos, no emblems, no insignia, no symbols on clothing, no watermark, no frame.
Make the cyan-white blade strictly horizontal so its hard rectangular pixel edge aligns to the square pixel grid. Use a blunt stepped tip with no soft glow. Every background pixel must be exact #FF00FF, including the spaces touching the blade tip, hilt, hands, tunic hem, and boots. All foreground blocks are opaque and flat, never blended with magenta. Keep simple solid charcoal outlines.
```

## attack_07 — 07/11/2026

- Ferramenta: `image_gen` integrado (gpt-image), sem API key; mesmas duas referências da tentativa 01.
- Arquivo: `art/source/guardian/attack_07.png`, original intacto de 1202×1309 pixels.
- Estado: **descartada**, sem retoque, por 1 `magenta_residue`.
- Pipeline: `python tools/art/pipeline/run.py image art/source/guardian/attack_07.png --palette guardian --output art/processed/guardian`; saída 1; 1 `magenta_residue`, 80 `rim_light`, 283 `off_palette`, 1 `color_count`. Bloco 8,42, grade 143×155, 199 cores e dez detalhes para revisão manual. Limite do plano não sinalizado.

### Prompt enviado

```text
Use case: stylized-concept.
Asset type: single attack key pose for a modular 2D fighter rig.
Image 1 is the original in-game reference. Image 2 is the approved idle pose and is the primary reference for the exact same person's face, hair, clothes, equipment, proportions, and pixel scale. Change only the pose to an attack. Generate one image of one fighter only.
Crisp pixel art character, original dark science fiction knight-samurai design.
Hard pixel edges, no anti-aliasing, no blur, no gradients, no dithering on the body.
Limited palette of about 16 body colors. Tinted outline, one shade darker than the adjacent color, never pure black.
Three-tone cel shading: light, mid, shadow.
Glowing energy blade with a pure white core and a saturated cyan edge (#7fe4ff); keep its edge hard and self-contained, without bloom or spill onto the background or body.
Full body, strict side view, facing right, both feet visible, neutral readable silhouette. Active moment of a short, precise downward-forward cut toward the right: front knee bent over a short forward step, rear foot planted, torso leaning forward slightly, both hands firmly closed around a clearly visible short gray hilt extended forward at chest height. The single straight blade points forward diagonally down to the right, continuing the cut from the high guard. Compact controlled movement with minimal follow-through, no spin. Short brown hair, uncovered head, lowered hood behind the neck. Preserve the approved idle's compact proportions and exact identity. Show one frozen attack pose, no motion trails, no arcs, no sparks, no extra weapons or objects.
Matte earth-brown knee-length tunic with a simple split hem, dark brown-charcoal underclothes, restrained brown trim, broad leather belt with a plain rectangular buckle, plain leather bracers, dark mid-calf boots. Straight short dark grip, flat pommel, one simple metal emitter ring, no crossguard. Large readable cloth folds, no decorative markings.
Body palette: cloth #493b31 #6b5a48 #8b785e; underclothes #1f1b19 #2e2925 #3c3630; trim #413024 #5a4632; skin #855d49 #b08a6e; hair #352118 #4a3222; metal #697782 #9aa3ad; leather #3a2c22; eye #ffb22e.
Use one uniform coarse pixel grid across the entire image, approximately 95 to 100 logical pixels from head to soles, enlarged with identical square blocks and hard nearest-neighbor edges. Leave empty magenta margin around the complete body and blade.
Flat solid magenta background (#FF00FF), no floor, no cast shadow, no glow on the background. Every background pixel, including gaps between limbs and around the blade, must be exactly #FF00FF. No magenta or nearby pink-purple hues anywhere on the fighter. Neutral overhead/front form lighting only, no colored rim lighting or reflected blade lighting on body parts.
No text, no letters, no logos, no emblems, no insignia, no symbols on clothing, no watermark, no frame.
At the hands and the metal emitter, use a clean continuous fully opaque charcoal outline, with entirely opaque solid skin and gray metal inside. The cyan-white blade meets the metal emitter with a crisp cyan edge, no glow and no mixed-color fringe. All magenta matte outside this outline must be exact #FF00FF. No background color contamination anywhere on the sprite. Use uniformly flat opaque pixel squares and simple plain materials throughout.
```

## attack_06 — 07/11/2026

- Ferramenta: `image_gen` integrado (gpt-image), sem API key; mesmas duas referências da tentativa 01.
- Arquivo: `art/source/guardian/attack_06.png`, original intacto de 1202×1309 pixels.
- Estado: **descartada**, sem retoque, por 1 `magenta_residue` em (97, 111).
- Pipeline: `python tools/art/pipeline/run.py image art/source/guardian/attack_06.png --palette guardian --output art/processed/guardian`; saída 1; 1 `magenta_residue`, 66 `rim_light`, 272 `off_palette`, 1 `color_count`. Bloco 8,06, grade 149×162, 161 cores e onze detalhes para revisão manual. Limite do plano não sinalizado.

### Prompt enviado

```text
Use case: stylized-concept.
Asset type: single attack key pose for a modular 2D fighter rig.
Image 1 is the original in-game reference. Image 2 is the approved idle pose and is the primary reference for the exact same person's face, hair, clothes, equipment, proportions, and pixel scale. Change only the pose to an attack. Generate one image of one fighter only.
Crisp pixel art character, original dark science fiction knight-samurai design.
Hard pixel edges, no anti-aliasing, no blur, no gradients, no dithering on the body.
Limited palette of about 16 body colors. Tinted outline, one shade darker than the adjacent color, never pure black.
Three-tone cel shading: light, mid, shadow.
Glowing energy blade with a pure white core and a saturated cyan edge (#7fe4ff); keep its edge hard and self-contained, without bloom or spill onto the background or body.
Full body, strict side view, facing right, both feet visible, neutral readable silhouette. Active moment of a short, precise downward-forward cut toward the right: front knee bent over a short forward step, rear foot planted, torso leaning forward slightly, both hands on the same short hilt extended forward at waist height. The single straight blade points forward and slightly downward to the right, continuing the cut from the high guard. Compact controlled movement with minimal follow-through, no spin. Short brown hair, uncovered head, lowered hood behind the neck. Preserve the approved idle's compact proportions and exact identity. Show one frozen attack pose, no motion trails, no arcs, no sparks, no extra weapons or objects.
Matte earth-brown knee-length tunic with a simple split hem, dark brown-charcoal underclothes, restrained brown trim, broad leather belt with a plain rectangular buckle, plain leather bracers, dark mid-calf boots. Straight short dark grip, flat pommel, one simple metal emitter ring, no crossguard. Large readable cloth folds, no decorative markings.
Body palette: cloth #493b31 #6b5a48 #8b785e; underclothes #1f1b19 #2e2925 #3c3630; trim #413024 #5a4632; skin #855d49 #b08a6e; hair #352118 #4a3222; metal #697782 #9aa3ad; leather #3a2c22; eye #ffb22e.
Use one uniform coarse pixel grid across the entire image, approximately 95 to 100 logical pixels from head to soles, enlarged with identical square blocks and hard nearest-neighbor edges. Every pixel block is a single completely flat color. Leave empty magenta margin around the complete body and blade.
Flat solid magenta background (#FF00FF), no floor, no cast shadow, no glow on the background. Every background pixel, including gaps between limbs and around the blade, must be exactly #FF00FF. No magenta or nearby pink-purple hues anywhere on the fighter. Neutral overhead/front form lighting only, no colored rim lighting or reflected blade lighting on body parts.
No text, no letters, no logos, no emblems, no insignia, no symbols on clothing, no watermark, no frame.
Keep the exact same clothing, hair and face as image 2, not more ornate. Absolutely flat pure RGB 255,0,255 background. Entire silhouette outlined in opaque dark charcoal-brown; no pink, purple or magenta color mixed into character edges. Clean chroma separation is essential. Do not use textured edges, fuzzy borders, or small semitransparent details.
```

## attack_05 — 07/11/2026

- Ferramenta: `image_gen` integrado (gpt-image), sem API key; mesmas duas referências da tentativa 01.
- Arquivo: `art/source/guardian/attack_05.png`, original intacto de 1202×1309 pixels.
- Estado: **descartada**, sem retoque, por 1 `magenta_residue`.
- Pipeline: `python tools/art/pipeline/run.py image art/source/guardian/attack_05.png --palette guardian --output art/processed/guardian`; saída 1; 1 `magenta_residue`, 79 `rim_light`, 315 `off_palette`, 1 `color_count`. Bloco 7,24, grade 166×181, 200 cores e quatro detalhes para revisão manual. Limite do plano não sinalizado.

### Prompt enviado

```text
Use case: stylized-concept.
Asset type: single attack key pose for a modular 2D fighter rig.
Image 1 is the original in-game reference. Image 2 is the approved idle pose and is the primary reference for the exact same person's face, hair, clothes, equipment, proportions, and pixel scale. Change only the pose to an attack. Generate one image of one fighter only.
Crisp pixel art character, original dark science fiction knight-samurai design.
Hard pixel edges, no anti-aliasing, no blur, no gradients, no dithering on the body. Completely flat solid pixel blocks, including dark silhouette outlines.
Limited palette of about 16 body colors. Tinted outline, one shade darker than the adjacent color, never pure black.
Three-tone cel shading: light, mid, shadow.
Glowing energy blade with a pure white core and a saturated cyan edge (#7fe4ff); keep its edge hard and self-contained, without bloom or spill onto the background or body.
Full body, strict side view, facing right, both feet visible, neutral readable silhouette. Active moment of a short, precise downward-forward cut toward the right: front knee bent over a very short forward step, rear foot planted close enough to retain a compact stance, torso leaning forward slightly, both hands on the same short hilt extended forward at lower chest height. The single straight blade points forward and slightly downward to the right, continuing the cut from the high guard. Compact controlled movement with minimal follow-through, no spin. Short brown hair, uncovered head, lowered hood behind the neck. Preserve the approved idle's compact proportions and exact identity. Show one frozen attack pose, no motion trails, no arcs, no sparks, no extra weapons or objects.
Matte earth-brown knee-length tunic with a simple split hem, dark brown-charcoal underclothes, restrained brown trim, broad leather belt with a plain rectangular buckle, plain leather bracers, dark mid-calf boots. Straight short dark grip, flat pommel, one simple metal emitter ring, no crossguard. Large readable cloth folds, no decorative markings.
Body palette: cloth #493b31 #6b5a48 #8b785e; underclothes #1f1b19 #2e2925 #3c3630; trim #413024 #5a4632; skin #855d49 #b08a6e; hair #352118 #4a3222; metal #697782 #9aa3ad; leather #3a2c22; eye #ffb22e.
Use one uniform coarse pixel grid across the entire image, approximately 95 to 100 logical pixels from head to soles, enlarged with identical square blocks and hard nearest-neighbor edges. Leave generous empty magenta margin around the complete body and blade. Place the full fighter closer to the center of the canvas.
Flat solid magenta background (#FF00FF), no floor, no cast shadow, no glow on the background. Every background pixel, including gaps between limbs and around the blade, must be exactly #FF00FF. No magenta or nearby pink-purple hues anywhere on the fighter. Neutral overhead/front form lighting only, no colored rim lighting or reflected blade lighting on body parts.
No text, no letters, no logos, no emblems, no insignia, no symbols on clothing, no watermark, no frame.
The magenta background must stop exactly at the dark brown outline of the sprite. Keep one complete dark brown opaque outline block around every skin, cloth, boot, and metal edge. There must be no pink or purple edge pixels. Clean solid colors only. The blade retains its own hard cyan edge. One pose, one image.
```

## attack_04 — 07/11/2026

- Ferramenta: `image_gen` integrado (gpt-image), sem API key; mesmas duas referências da tentativa 01.
- Arquivo: `art/source/guardian/attack_04.png`, original intacto de 1202×1309 pixels.
- Estado: **descartada**, sem retoque, por 1 `magenta_residue`.
- Pipeline: `python tools/art/pipeline/run.py image art/source/guardian/attack_04.png --palette guardian --output art/processed/guardian`; saída 1; 1 `magenta_residue`, 69 `rim_light`, 266 `off_palette`, 1 `color_count`. Bloco 9, grade 134×145, 162 cores e dois detalhes para revisão manual. Limite do plano não sinalizado.

### Prompt enviado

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
Highest priority technical requirement: exact flat #FF00FF background and an entirely opaque sprite with no chroma contamination. Build the image as flat-color pixel blocks on a uniform 8-by-8 pixel grid, including silhouette edges. No subpixel details. Silhouette boundary blocks must be solid #1f1b19, except the cyan-white blade. Keep all magenta background blocks untouched and uniformly #FF00FF. Avoid reddish shadows; use brown #493b31 or charcoal #1f1b19 shadows only. Keep boots especially simple: flat dark leather blocks with hard charcoal boundaries, no tiny accents or reflections. Keep the hands fully opaque tan-brown blocks and hilt fully opaque gray blocks, with no background-colored seams. Prioritize clean flat blocks over texture and fine detail. Exactly one fighter in one attack pose.
```

## attack_03 — 07/11/2026

- Ferramenta: `image_gen` integrado (gpt-image), sem API key; mesmas duas referências da tentativa 01.
- Arquivo: `art/source/guardian/attack_03.png`, original intacto de 1202×1309 pixels.
- Estado: **descartada**, sem retoque, por 1 `magenta_residue`.
- Pipeline: `python tools/art/pipeline/run.py image art/source/guardian/attack_03.png --palette guardian --output art/processed/guardian`; saída 1; 1 `magenta_residue`, 76 `rim_light`, 281 `off_palette`, 1 `color_count`. Bloco 8,41, grade 143×156, 190 cores e três detalhes para revisão manual. Limite do plano não sinalizado.

### Prompt enviado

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
Critical production constraint: this is an opaque hard-edged sprite on an exact chroma-key matte, not a textured illustration. Render all background areas as a single unvarying #FF00FF color. Render the entire silhouette boundary in solid dark brown #493b31 or charcoal #1f1b19, with cyan confined to the blade. Do not sample, reflect, or mix any background color into the character. Use only brown, charcoal, tan, gray metal and cyan-white blade colors inside the silhouette. Absolutely no purple, burgundy, reddish-purple, violet, pink, or magenta pixels on the silhouette or its boundary. Every edge pixel must be either fully opaque character color or exactly #FF00FF. Pixel blocks must be perfectly flat solid squares, no texture or noise within blocks. Keep exactly one consistent square-pixel grid. Create one new full-body attack pose.
```

## attack_02 — 07/11/2026

- Ferramenta: `image_gen` integrado (gpt-image), sem API key; referências: sprite original e idle aprovado, nos mesmos caminhos da tentativa 01.
- Arquivo: `art/source/guardian/attack_02.png`, original intacto de 1202×1309 pixels.
- Estado: **descartada**, sem retoque, por 3 `magenta_residue`.
- Pipeline: `python tools/art/pipeline/run.py image art/source/guardian/attack_02.png --palette guardian --output art/processed/guardian`; saída 1; 3 `magenta_residue`, 101 `rim_light`, 364 `off_palette`, 1 `color_count`. Bloco 7,23, grade 166×181, 234 cores e onze detalhes para revisão manual. Limite do plano não sinalizado.

### Prompt enviado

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
Background cleanup requirement for this new generation: use a perfectly uniform RGB(255,0,255) matte. All subject edges must meet this exact background with a hard opaque step. Do not blend the background color into edge pixels, seams, boots, skin, metal, or cloth; avoid any reddish violet or pink fringe, including isolated single pixels. Preserve the same approved character and attack pose. Generate a new image, not a cleaned version of a previous attempt.
```

**Aprovação do autor:** `idle_01.png` aprovada em 07/11/2026 ("Sim, muito bom"). A aprovação substitui o estado pendente registrado abaixo na primeira revisão.

## idle_01 — 07/11/2026

- Ferramenta: gerador integrado `image_gen` do plano (gpt-image), sem API key. Modelo específico não exposto pela ferramenta.
- Referência anexada: `art/reference/guardian/guardian_idle_x4.png`, grade de 1,5 u por pixel.
- Arquivo: `art/source/guardian/idle_01.png`, original de 1202×1308 pixels, copiado sem redução, limpeza ou alteração.
- Estado: **aceita pelo agente; aprovada pelo autor em 07/11/2026**. Corpo inteiro em perfil para a direita, guarda alta, pés visíveis, fundo magenta sem chão ou sombra, nenhuma letra, logo, emblema, insígnia ou símbolo observado. O anel do emissor é pequeno e fica parcialmente encoberto pela mão.
- Pipeline: `python tools/art/pipeline/run.py image art/source/guardian/idle_01.png --palette guardian --output art/processed/guardian`.
- Resultado: **0 `magenta_residue`**, critério de chroma da task 26 cumprido; saída 1 por 438 outros erros: 341 `off_palette`, 96 `rim_light` e 1 `color_count`. As marcações de `rim_light` estão na região da lâmina (x=89–121, y=47–96 na grade detectada); não foi observada luz de recorte pintada no corpo. Paleta/extração e validação das peças ficam para a task 27. Não declarar pipeline integralmente aprovado.
- Detecção: bloco 8, grade processada 150×164, 202 cores, paleta de 16; cinco detalhes isolados para revisão manual. A altura lógica exata e a adequação ao rig ainda não foram validadas; o original permanece intacto.
- Relatórios locais: `art/processed/guardian/report.txt` e `report.json`; serão sobrescritos pelo próximo comando de imagem, por isso o resumo acima preserva o resultado por tentativa.
- Limite do plano: não sinalizado. Não foi consultada nem estimada a cota restante.
- Continuidade atualizada: idle aprovado; ataque gerado com ambas as referências. Aguardar aprovação do autor de `attack_09.png` antes de gerar `hit`.

### Prompt enviado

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

## attack_01 — 07/11/2026

- Ferramenta: gerador integrado `image_gen` (gpt-image), sem API key; modelo específico não exposto.
- Referências anexadas: `art/reference/guardian/guardian_idle_x4.png` e `art/source/guardian/idle_01.png`, aprovada pelo autor.
- Arquivo: `art/source/guardian/attack_01.png`, original intacto de 1202×1309 pixels.
- Estado: **descartada**, sem retoque, por um `magenta_residue` em (66, 147).
- Pipeline: `python tools/art/pipeline/run.py image art/source/guardian/attack_01.png --palette guardian --output art/processed/guardian`; saída 1; 1 `magenta_residue`, 87 `rim_light`, 302 `off_palette`, 1 `color_count`. Bloco 8, grade 150×163, 204 cores e nove detalhes para revisão manual. Não apresentada para aprovação; repetir com fundo mais limpo.
- Limite do plano: não sinalizado.

### Prompt enviado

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
```
