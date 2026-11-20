# Registro de geração — caminho B

## idle_01

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/idle_01.png. Selecionada pelo agente como fonte. Corpo esguio, capuz alto, capa irregular e rosto genérico coerentes com o manequim. A lâmina saiu horizontal; usada só como identidade, sem alteração de golpe. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/guard_full_x6.png.

```text
Image 1 is the character's own game mannequin, use it for identity, silhouette, slim body proportions, forward lean, pointed raised hood and ragged cloak, not as a painting to simply upscale. Create ONE richly detailed original dark science fiction hooded duelist in crisp pixel art, full body strict side view facing right, both boots visible, same narrow shoulders and slender legs as reference. Long near-black heavy cloth cloak with irregular torn pointed hem, matte layered dark underclothes, tall dark boots, restrained seam lines, readable large cloth folds, angular generic human profile partly visible beneath the hood, one small amber eye. Two hands together in a low forward guard, short dark grip with slightly curved pommel, simple metal emitter, straight cyan energy blade low forward with contained white core; no crossguard. Body palette cloth #15161c #1f2029 #282935; underclothes #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; hair #0e1013 #14151b; metal #596168 #7d8590; leather #18181e; eye #ffb22e. About 100 logical pixels tall on one UNIFORM coarse square grid, three-tone cel shading, tinted outline, hard edges, no antialiasing, gradients, texture noise or dithering. No painted rim light or reflected blade color on body. Large empty margin around the entire figure and blade. Flat solid magenta #FF00FF background in every gap, no magenta on character, no floor, shadow or background glow. No text, letters, numbers, logos, emblems, insignia, decorative symbols, watermark or frame. One idle identity pose only.
```

## body_guard01 — descartada após conferência

Pipeline frames shadow: zero erros próprios de chroma, mas IoU 0,668, grade detectada 12,88 e corpo 53×113. Abaixo do mínimo 0,85 do piloto. Original preservado em pilot_b/body_guard01.png; body_guard.png será substituído pela próxima tentativa. Os 11 erros globais desta execução são imagens ainda ausentes.

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_guard.png. Selecionada pelo agente como fonte. Candidato sem braços, com capuz, tronco e pernas na pose do manequim; aprovação técnica depende do relatório frames. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/guard_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/guard_full_x6.png.

```text
Image 1 is the EXACT target armless body mannequin; Image 2 is only identity/material reference; Image 3 shows where hands go later and must NOT be copied into this body. Generate ONE armless whole-body pixel art sprite matching Image 1's silhouette, pointed hood, head angle, forward torso lean, shoulder width, cloak length and shape, pelvis, knees and both soles as closely as possible. Same slim original hooded science fiction duelist as Image 2, but use the anatomy and pose of Image 1 absolutely. Native mannequin is 56x116 logical cells including margins (reference enlarged 6x); keep the same canvas proportions, uniform coarse square grid and empty margins. Head, complete torso under future arms, long ragged cloak and both complete legs stay connected as ONE body. REMOVE BOTH ARMS ENTIRELY, including hands and forearms; shoulders finish as small closed sleeves flush with torso, no hanging arm-shaped cloth. No hilt, blade or object. Rich large cloth folds and seams, generic side profile, small amber eye, tinted outline, three-tone cel shading. Palette cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, skin #63514b #8a7468, leather #18181e, eye #ffb22e. No rim light, texture, noise, dithering, antialiasing, blur or gradients. Flat exact magenta #FF00FF backdrop everywhere outside body including leg gaps; no floor, shadow or glow. No text, letters, numbers, logos, emblems, insignia, decorative symbols, watermark or frame. One armless body in the exact reference pose only.
```

## body_guard02

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_guard02.png. Selecionada pelo agente como fonte. Segunda tentativa de grade e silhueta; aguarda medição técnica. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/guard_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/guard_full_x6.png.

```text
Use case: style-transfer. Produce one strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless pose mannequin, immutable silhouette, native 56x116 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..49 y=6..109, body EXACTLY 44 cells wide and 104 cells tall. Same pointed hood size, generic profile, short exposed neck, narrow forward-leaning upper torso, belt height, long cloak, ragged hem, bent knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; no hilt, blade or object. Same slender original hooded duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 56x116 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no fine detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. CRITICAL: previous IoU only 0.668, body grew to 53x113 cells. Coarsen the grid to EXACTLY 44x104 occupied cells, trace mannequin silhouette without redesigning or moving any contour. One armless body only.
```

## body_attack_1

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_attack_1.png. Selecionada pelo agente como fonte. Candidato sem braços e sem marca observada; medir IoU na conferência conjunta. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/attack_1_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/attack_1_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless attack_1 pose mannequin, immutable silhouette, native 57x117 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..50 y=6..110, body EXACTLY 45 cells wide and 105 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 57x117 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only.
```

## body_attack_2

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_attack_2.png. Selecionada pelo agente como fonte. Candidato sem braços, tronco inclinado e sem marca observada; medir IoU. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/attack_2_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/attack_2_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless attack_2 pose mannequin, immutable silhouette, native 62x110 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..55 y=6..103, body EXACTLY 50 cells wide and 98 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 62x110 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only.
```

## body_attack_3

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_attack_3.png. Selecionada pelo agente como fonte. Candidato sem braços e sem marca observada; medir IoU. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/attack_3_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/attack_3_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless attack_3 pose mannequin, immutable silhouette, native 56x113 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..49 y=6..106, body EXACTLY 44 cells wide and 101 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 56x113 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only.
```

## body_defense

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_defense.png. Selecionada pelo agente como fonte. Candidato sem braços e sem marca observada; medir IoU. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/defense_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/defense_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless defense pose mannequin, immutable silhouette, native 57x115 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..50 y=6..108, body EXACTLY 45 cells wide and 103 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 57x115 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only.
```

## body_hit

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_hit.png. Selecionada pelo agente como fonte. Candidato sem braços, cabeça recuada e sem marca observada; medir IoU. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/hit_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/hit_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless hit pose mannequin, immutable silhouette, native 74x104 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..67 y=6..97, body EXACTLY 62 cells wide and 92 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 74x104 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only. Critical pose: head tilted BACK and looking upward, hood tip points left almost horizontally, torso recoils backward. Do not substitute standing guard.
```

## body_walk_1

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_walk_1.png. Selecionada pelo agente como fonte. Candidato sem braços e sem marca observada; medir IoU. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/walk_1_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/walk_1_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless walk_1 pose mannequin, immutable silhouette, native 60x117 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..53 y=6..110, body EXACTLY 48 cells wide and 105 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 60x117 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only.
```

## body_walk_2

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_walk_2.png. Selecionada pelo agente como fonte. Candidato sem braços e sem marca observada; medir IoU. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/walk_2_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/walk_2_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless walk_2 pose mannequin, immutable silhouette, native 57x116 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..50 y=6..109, body EXACTLY 45 cells wide and 104 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 57x116 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only.
```

## body_walk_3

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_walk_3.png. Selecionada pelo agente como fonte. Candidato sem braços e sem marca observada; medir IoU. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/walk_3_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/walk_3_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless walk_3 pose mannequin, immutable silhouette, native 56x117 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..49 y=6..110, body EXACTLY 44 cells wide and 105 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 56x117 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only.
```

## body_walk_4

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_walk_4.png. Selecionada pelo agente como fonte. Candidato sem braços e sem marca observada; medir IoU. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/walk_4_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/walk_4_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless walk_4 pose mannequin, immutable silhouette, native 57x118 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..50 y=6..111, body EXACTLY 45 cells wide and 106 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 57x118 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only.
```

## body_dodge_1

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_dodge_1.png. Selecionada pelo agente como fonte. Candidato sem braços e sem marca observada; medir IoU. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/dodge_1_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/dodge_1_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless dodge_1 pose mannequin, immutable silhouette, native 67x108 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..60 y=6..101, body EXACTLY 55 cells wide and 96 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 67x108 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only.
```

## body_dodge_2

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_dodge_2.png. Selecionada pelo agente como fonte. Candidato sem braços e sem marca observada; medir IoU. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/dodge_2_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/dodge_2_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless dodge_2 pose mannequin, immutable silhouette, native 65x108 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..58 y=6..101, body EXACTLY 53 cells wide and 96 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 65x108 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only.
```

## body_attack_202

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_attack_202.png. Selecionada pelo agente como fonte. Segunda tentativa; primeira descartada por IoU 0,686. Medir nova grade. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/attack_2_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/attack_2_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless attack_2 pose mannequin, immutable silhouette, native 62x110 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..55 y=6..103, body EXACTLY 50 cells wide and 98 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 62x110 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only. CRITICAL correction: previous detected body was 56x110 logical cells with IoU 0.686. Need exactly 50x98 occupied cells. Enlarge EVERY pixel block by 12 percent to coarsen the grid. Preserve reference contour and pose, especially narrow head and neck, belt height, chest angle and cloak hem. NO outline or seam thinner than one full square cell. Do not use extra thin black contour strokes.
```

## body_walk_302

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_walk_302.png. Selecionada pelo agente como fonte. Segunda tentativa; primeira descartada por IoU 0,792. Medir nova grade. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/walk_3_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/walk_3_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless walk_3 pose mannequin, immutable silhouette, native 56x117 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..49 y=6..110, body EXACTLY 44 cells wide and 105 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 56x117 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only. CRITICAL correction: previous body detected 49x112 cells, IoU 0.792. Need EXACT 44x105 occupied cells. Make EVERY block 8 percent larger, use a single COARSE lattice for face, cloak, outline and seams. No tiny cells or thin contour strokes. Copy reference knees, cloak hem and soles exactly.
```

## body_walk_402

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/body_walk_402.png. Selecionada pelo agente como fonte. Segunda tentativa; primeira descartada por IoU 0,706. Medir nova grade. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/walk_4_body_x6.png, art/source/shadow/idle_01.png, art/reference/shadow/poses/walk_4_full_x6.png.

```text
Use case: style-transfer. Produce ONE strict pixel-art sprite by REPAINTING REFERENCE 1 WITHOUT CHANGING ITS SHAPE. Image 1 exact armless walk_4 pose mannequin, immutable silhouette, native 57x118 logical pixels enlarged 6x. Image 2 identity/material only, NOT anatomy. Image 3 arms context, never copy arms. Trace exact occupied cells of Image 1: bounding box x=6..50 y=6..111, body EXACTLY 45 cells wide and 106 cells tall. Same pointed hood size, generic profile, head angle, short neck, narrow torso tilt, belt height, long cloak contour, ragged hem, knees and exact foot coordinates. Do NOT enlarge head or neck, lengthen torso, widen cloak, add shoulder caps or extend legs. Add rich large cloth folds and seams INSIDE EXISTING OUTLINE only. Both arms and hands completely absent; closed flush shoulders, no hilt, blade or object. Same slender original hooded science fiction duelist as image 2. ONE fixed uniform square pixel lattice, EXACT 57x118 logical-cell canvas including 6-cell margins, every detail aligned to whole cells, no detail smaller than one cell. Three-tone flat shading, tinted outline, neutral top/front light, NO rim. Cloth #15161c #1f2029 #282935; body #0c0d11 #121319 #171820; trim #1e2027 #2a2b36; skin #63514b #8a7468; eye #ffb22e. Replace grey backdrop with exact solid #FF00FF; no floor or shadow. No texture, gradients, blur, antialiasing, dithering or subpixels. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. Preserve pose exactly, no redesign. One armless body only. CRITICAL correction: previous body detected 53x114 cells, IoU 0.706. Need EXACT 45x106 occupied cells. Make EVERY block 12 percent larger, use a single COARSE lattice for face, cloak, outline and seams. No tiny cells or thin contour strokes. Copy reference knees, cloak hem and soles exactly.
```

## arm_upper_arm

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/arm_upper_arm.png. Selecionada pelo agente como fonte. Manga horizontal estreita com dobras e ombro arredondado; medidas guiadas pela primeira peça do próprio manequim. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/arms_x6.png, art/source/shadow/idle_01.png.

```text
Create ONE separate upper arm sleeve pixel art sprite. Image 1 is this fighter's OWN arm size chart: copy ONLY the FIRST LEFTMOST piece's exact silhouette and proportions, not the other pieces. Image 2 is material identity. Horizontal rounded shoulder LEFT, elbow RIGHT, narrow sleeve like reference, occupied native shape about 20x5 logical pixels, canvas 64x48 logical square pixels, sprite only 31 percent canvas width and 10 percent height, centered with huge empty margins. Dark near-black layered cloth #15161c #1f2029 #282935, shadow #0c0d11, seam #2a2b36. Two large stepped folds and one subtle seam, rounded shoulder junction, no smooth featureless bar. Same slim arm thickness as chart. Uniform coarse square cells, hard edges, flat three-tone shading, tinted outline. Neutral top/front light, NO rim or blade reflection. No skin, hand, body or other part. Exact flat magenta #FF00FF background, no floor, shadow, glow, texture, gradient, antialiasing, blur or dithering. No text, letters, numbers, logos, emblems, insignia, decorative symbols or watermark. Only one tiny sleeve centered.
```

## arm_forearm

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/arm_forearm.png. Selecionada pelo agente como fonte. Antebraço horizontal estreito com duas dobras e braçadeira escura; sem marca observada. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/arms_x6.png, art/source/shadow/idle_01.png.

```text
Create ONE separate forearm sleeve pixel art sprite. Image 1 is this fighter's OWN arm chart: copy ONLY SECOND piece from left, exact silhouette and thickness; Image 2 material identity. Horizontal elbow LEFT, wrist RIGHT. Narrow sleeve about 18x5 logical occupied cells, canvas 64x48 square cells, tiny centered sprite under 30 percent image width and 11 percent height with huge empty magenta margins. Near-black cloth #15161c #1f2029 #282935 on left with two large stepped folds, matte dark leather bracer #18181e and trim #2a2b36 near right, one simple seam. Same slim forearm thickness as reference. Uniform coarse square grid, hard edges, three-tone flat shading, tinted outline, neutral top/front light. NO rim or blade reflection. No hand, skin, body, weapon or other part. Flat exact magenta #FF00FF backdrop, no floor, shadow, glow, texture, gradients, blur, antialiasing or dithering. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. One tiny forearm sleeve only.
```

## arm_hand

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/arm_hand.png. Selecionada pelo agente como fonte. Mão fechada lateral com punho à esquerda e dedos recolhidos; sem arma nem marca observada. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/arms_x6.png, art/source/shadow/idle_01.png.

```text
Create ONE tiny separate CLOSED HAND pixel art game sprite. Image 1 this fighter's OWN arm chart: copy ONLY third piece from left, the closed hand, for scale and silhouette. Image 2 material identity. Wrist LEFT, knuckles and curled fingers RIGHT, compact side-view hand closed around an absent grip. No object or weapon in hand. Occupied shape about 5x6 logical cells, canvas 48x48 square cells, tiny sprite centered with huge magenta margins, only 10 to 13 percent canvas each side. Skin #63514b #8a7468, shadow outline #2a2b36; simple readable thumb and one broad knuckle highlight, no fingernail detail. Same hand thickness as mannequin. Uniform coarse square grid, hard edges, flat solid fills, neutral top/front form light, no rim. Exact solid magenta #FF00FF background in all gaps. No sleeve, arm, body, other parts, floor, shadow, texture, gradients, blur, antialiasing or dithering. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. One tiny closed hand only.
```

## arm_hand_open

08/11/2026. image_gen integrado, uma imagem neste pedido. Arquivo: art/source/shadow/pilot_b/arm_hand_open.png. Selecionada pelo agente como fonte. Palma lateral aberta, dedos à direita e polegar acima; forma do próprio manequim, sem marca observada. Sem retoque. Aprovação humana não presumida.

Referências: art/reference/shadow/poses/arms_x6.png, art/source/shadow/idle_01.png.

```text
Create ONE tiny OPEN HAND pixel art game sprite. Image 1 is this fighter's own arm chart: copy ONLY far RIGHT hand, exact side-view silhouette and thickness. Image 2 material identity. Wrist LEFT, fingers extending RIGHT, thumb above, readable open palm. Occupied shape about 8x7 logical cells, canvas 48x48 square cells, tiny centered sprite with huge empty margins, under 17 percent width and 15 percent height. Skin #63514b #8a7468, shadow outline #2a2b36, one simple broad highlight, no fingernails. Same slim hand as reference. ONE uniform coarse square grid, hard edges, flat solid cel shading, neutral top/front light, no rim. Exact solid magenta #FF00FF background in all gaps. No sleeve, arm, person, weapon, other parts, floor, shadow, texture, gradients, blur, antialiasing or dithering. No text, letters, numbers, logos, emblems, insignia, symbols or watermark. One tiny open hand only.
```






















## Conferência final — 08/11/2026

21 imagens geradas: 17 selecionadas (idle, 12 corpos, 4 peças), 4 descartadas. Primeiras tentativas de guard, attack_2, walk_3 e walk_4 descartadas por IoU 0,668; 0,686; 0,792; 0,706. Preservadas em pilot_b/body_guard01.png, body_attack_201.png, body_walk_301.png, body_walk_401.png. A classificação final desta seção substitui a seleção provisória dos registros individuais.

python tools/art/pipeline/run.py frames shadow: código de saída 0, Erros: 0, nenhum retoque manual ou limpeza reportados. IoU por corpo: guard=0.995, attack_1=0.992, attack_2=0.991, attack_3=0.951, defense=0.988, hit=0.974, walk_1=0.990, walk_2=0.993, walk_3=0.970, walk_4=0.997, dodge_1=0.988, dodge_2=0.991. Peças ajustadas pelo pipeline às medidas originais: upper_arm 26×11, forearm 24×10, hand 8×7, hand_open 10×9. Derivados locais em assets/characters/shadow_drawn/, sem stage ou edição manual. Sem aprovação humana presumida. Nenhum limite do plano sinalizado, saldo não exposto. Próximo: Bastião e Vespa para fechar lote 34.


## Reconferência após correção autorizada de extração

08/11/2026, pipeline a892d98. Mesmas fontes, nenhum retoque ou nova imagem. Saída 0, Erros: 0; estes números prevalecem sobre os medidos antes da correção. 21 geradas, 17 selecionadas, 4 descartadas, contagens inalteradas. Os motivos e números de descarte anteriores são históricos, medidos no fluxo anterior; não demonstram que a grade fosse a única causa.

| Corpo | IoU atual | Medida atual |
| --- | --- | --- |
| guard | 0.996 | 44x103 |
| attack_1 | 0.992 | 45x106 |
| attack_2 | 0.991 | 48x98 |
| attack_3 | 0.951 | 44x103 |
| defense | 0.988 | 45x103 |
| hit | 0.975 | 62x92 |
| walk_1 | 0.99 | 48x105 |
| walk_2 | 0.993 | 45x104 |
| walk_3 | 0.97 | 44x105 |
| walk_4 | 0.997 | 45x106 |
| dodge_1 | 0.988 | 55x95 |
| dodge_2 | 0.992 | 53x96 |

A extração de corpos sem lâmina preserva agora os tons claros. Outros fluxos mantêm o filtro de lâmina; paletas e tolerâncias inalteradas. Correção autorizada e teste em docs/art-briefs/_mirror-pipeline.md; 31 testes passaram. Identidade, juntas e movimento ainda dependem de integração e aprovação humana.

## Task 56 — body_guard01

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Selecionada, cópia canônica byte a byte; IoU 0,926, zero erros de peça. Conferir gola pintada sobre peças do rig na integração. Arquivo: pilot_b_c1/body_guard01.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/guard_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_guard.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet.
```


## Task 56 — body_attack_101

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Selecionada, cópia canônica byte a byte; IoU 0,965, zero erros de peça. Arquivo: pilot_b_c1/body_attack_101.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/attack_1_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_attack_1.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet. Target pose: attack_1. Preserve Image1 geometry above everything else.
```


## Task 56 — body_attack_201

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Descartada: IoU 0,787, abaixo de 0,85, zero erros de peça. Arquivo: pilot_b_c1/body_attack_201.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/attack_2_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_attack_2.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet. Target pose: attack_2. Preserve Image1 geometry above everything else.
```


## Task 56 — body_attack_202

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Selecionada, cópia canônica byte a byte; IoU 0,985, zero erros de peça. Arquivo: pilot_b_c1/body_attack_202.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/attack_2_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_attack_2.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet. CRITICAL GEOMETRY: trace Image1 occupied cells. Never lengthen exposed neck, widen torso or reshape coat using Image2. Only change colors/shading inside Image1 outline. Make each cell the same coarse square. The other images cannot change the geometry. Collar must not extend beyond Image1 neckline. Image1 native canvas 63x101 logical cells; occupied bbox x=6..54 y=6..94, 49 cells wide and 89 tall. Preserve those exact proportions. Target pose: attack_2. Preserve Image1 geometry above everything else.
```


## Task 56 — body_attack_301

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Selecionada, cópia canônica byte a byte; IoU 0,996, zero erros de peça. Arquivo: pilot_b_c1/body_attack_301.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/attack_3_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_attack_3.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet. CRITICAL GEOMETRY: trace Image1 occupied cells. Never lengthen exposed neck, widen torso or reshape coat using Image2. Only change colors/shading inside Image1 outline. Make each cell the same coarse square. The other images cannot change the geometry. Collar must not extend beyond Image1 neckline. Target pose: attack_3. Preserve Image1 geometry above everything else.
```


## Task 56 — body_defense01

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Selecionada, cópia canônica byte a byte; IoU 0,913, zero erros de peça. Arquivo: pilot_b_c1/body_defense01.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/defense_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_defense.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet. CRITICAL GEOMETRY: trace Image1 occupied cells. Never lengthen exposed neck, widen torso or reshape coat using Image2. Only change colors/shading inside Image1 outline. Make each cell the same coarse square. The other images cannot change the geometry. Collar must not extend beyond Image1 neckline. Target pose: defense. Preserve Image1 geometry above everything else.
```


## Task 56 — body_hit01

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Selecionada, cópia canônica byte a byte; IoU 0,968, zero erros de peça. Arquivo: pilot_b_c1/body_hit01.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/hit_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_hit.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet. CRITICAL GEOMETRY: trace Image1 occupied cells. Never lengthen exposed neck, widen torso or reshape coat using Image2. Only change colors/shading inside Image1 outline. Make each cell the same coarse square. The other images cannot change the geometry. Collar must not extend beyond Image1 neckline. Target pose: hit. Preserve Image1 geometry above everything else.
```


## Task 56 — body_walk_101

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Selecionada, cópia canônica byte a byte; IoU 0,963, zero erros de peça. Arquivo: pilot_b_c1/body_walk_101.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/walk_1_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_walk_1.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet. CRITICAL GEOMETRY: trace Image1 occupied cells. Never lengthen exposed neck, widen torso or reshape coat using Image2. Only change colors/shading inside Image1 outline. Make each cell the same coarse square. The other images cannot change the geometry. Collar must not extend beyond Image1 neckline. Target pose: walk_1. Preserve Image1 geometry above everything else.
```


## Task 56 — body_walk_201

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Selecionada, cópia canônica byte a byte; IoU 0,983, zero erros de peça. Arquivo: pilot_b_c1/body_walk_201.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/walk_2_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_walk_2.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet. CRITICAL GEOMETRY: trace Image1 occupied cells. Never lengthen exposed neck, widen torso or reshape coat using Image2. Only change colors/shading inside Image1 outline. Make each cell the same coarse square. The other images cannot change the geometry. Collar must not extend beyond Image1 neckline. Target pose: walk_2. Preserve Image1 geometry above everything else.
```


## Task 56 — body_walk_301

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Selecionada, cópia canônica byte a byte; IoU 0,998, zero erros de peça. Arquivo: pilot_b_c1/body_walk_301.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/walk_3_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_walk_3.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet. CRITICAL GEOMETRY: trace Image1 occupied cells. Never lengthen exposed neck, widen torso or reshape coat using Image2. Only change colors/shading inside Image1 outline. Make each cell the same coarse square. The other images cannot change the geometry. Collar must not extend beyond Image1 neckline. Target pose: walk_3. Preserve Image1 geometry above everything else.
```


## Task 56 — body_walk_401

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Selecionada, cópia canônica byte a byte; IoU 0,997, zero erros de peça. Arquivo: pilot_b_c1/body_walk_401.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/walk_4_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_walk_4.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet. CRITICAL GEOMETRY: trace Image1 occupied cells. Never lengthen exposed neck, widen torso or reshape coat using Image2. Only change colors/shading inside Image1 outline. Make each cell the same coarse square. The other images cannot change the geometry. Collar must not extend beyond Image1 neckline. Target pose: walk_4. Preserve Image1 geometry above everything else.
```


## Task 56 — body_dodge_101

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Selecionada, cópia canônica byte a byte; IoU 0,988, zero erros de peça. Arquivo: pilot_b_c1/body_dodge_101.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/dodge_1_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_dodge_1.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet. CRITICAL GEOMETRY: trace Image1 occupied cells. Never lengthen exposed neck, widen torso or reshape coat using Image2. Only change colors/shading inside Image1 outline. Make each cell the same coarse square. The other images cannot change the geometry. Collar must not extend beyond Image1 neckline. Target pose: dodge_1. Preserve Image1 geometry above everything else.
```


## Task 56 — body_dodge_201

15/11/2026. OpenAI image_gen integrado, uma imagem por pedido. Selecionada, cópia canônica byte a byte; IoU 0,991, zero erros de peça. Arquivo: pilot_b_c1/body_dodge_201.png. Sem capuz, sem texto/símbolos identificados; sem retoque. Referências: C:/dev/gd-sw-duel-of-fates/art/reference/shadow/poses_c1/dodge_2_body_x6.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/pilot_b/body_dodge_2.png; C:/dev/gd-sw-duel-of-fates/art/source/shadow/idle_01.png. Aprovação do autor pendente.

```text
Use case: identity-preserve. ONE armless whole-body pixel-art sprite. Image1 is immutable GEOMETRY of costume WITHOUT HOOD: trace its exact occupied silhouette, head with exposed short dark hair and small amber eye, forward lean, torso, long ragged coat, knee bends and feet. Image2 gives approved cloth folds, palette and same outfit; remove its hood only, use Image1 exposed head. Image3 identity/material only, do NOT copy its hood, weapon or arms. Same slim original dark science fiction duelist, generic male profile, warm grey-brown skin #63514b #8a7468, dark hair #0e1013 #14151b, small amber eye #ffb22e. Cloth #15161c #1f2029 #282935, underclothes #0c0d11 #121319 #171820, trim #1e2027 #2a2b36, leather #18181e. Coat and boots exactly match Image1 length and width. Keep neckline/scarf strictly as Image1; no raised hood or pointed head covering anywhere. Full body facing right, feet visible. Hard pixel edges, one uniform coarse square cell grid, limited palette, broad three-tone cel shading, tinted outline. Flat exact solid magenta #FF00FF background, empty margins. NO arms, hands, weapon, blade, hood, head covering, extra collar, floor, cast shadow, rim light, gradients, blur, antialiasing, dithering, texture noise, text, letters, numbers, logos, emblems, insignia, symbols or watermark. One body only, no sheet. CRITICAL GEOMETRY: trace Image1 occupied cells. Never lengthen exposed neck, widen torso or reshape coat using Image2. Only change colors/shading inside Image1 outline. Make each cell the same coarse square. The other images cannot change the geometry. Collar must not extend beyond Image1 neckline. Target pose: dodge_2. Preserve Image1 geometry above everything else.
```


## Fechamento task 56

13 geradas / 12 selecionadas / 1 descartadas; IoU 0.913–0.998. Cópias canônicas byte a byte verificadas. Sem frames ou escrita em assets. Folha local pilot_b_c1/contact_sheet.html; docs/art-briefs/_hoodless-review.md contém pendências. Aprovação humana pendente.


## Task 118 — reações da R3 (26/11/2026)

### force_toward — tentativa 01 — selecionada

OpenAI image_gen integrado. Original sem retoque em `reactions/body_force_toward_01.png`. Cópia canônica em `reactions/body_force_toward.png`. IoU 1,000 na redução em memória. Capuz pontudo visível e cauda do manto, joelho dianteiro e pés seguem o manequim. A contagem de pixels do olho fica para a conferência da task 119.

Referências, em ordem: `art/reference/shadow/poses_reactions/force_toward_body.png`, `assets/characters/shadow_drawn/frames/guard.png`, `art/reference/shadow/poses_reactions/force_toward_body_x6.png`.

```text
Use case: precise-object-edit. Create exactly ONE armless full-body pixel-art sprite by directly repainting Image 1, the pose mannequin. Image 3 is an exact 6x nearest-neighbor enlargement of Image 1, to trace its grid. Image 2 is the integrated guard outfit in false-color material encoding, for costume cut, seams and block finish. Keep the natural character palette of Image 1 and the costume identity in Image 2. Original near-black navy hood and long dark slate-violet coat, blank cloth with broad muted folds, dark pants and boots, small amber eye and existing tiny face slit. No new mask or accessories, no armor decals or heraldry, use generic facial details inside the hood. Treat Image 1 and Image 3 as a locked alpha channel. Canvas 80?107, occupied x6?63 and y6?100. Match every silhouette edge, the exact head and shoulder angles, pelvis position, knees, heels, soles and toe endpoints. Preserve the fixed leading deep knee bend, back leg hidden behind the draped coat, feet resisting, pelvis behind the chest and forward-tilted head. Match the exact pointed hood contour and its position from Image 1, including the narrow opening. The hood must remain visible and fully cover the hair. Preserve the right-facing profile and the reference expression. Render the same logical canvas magnified uniformly in square pixels. Solid flat #FF00FF background. One body, separate rig arms completely absent, no hands, weapon, blade, floor, shadow, rim lighting, effects, text, logos, emblems, insignia, watermark, gradients, dithering, texture or antialiasing.
```
