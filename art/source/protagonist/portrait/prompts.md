# AT-75 — Prompts do retrato

## Base 01 — 29/11/2026

OpenAI image_gen integrado, uma imagem. Referência de geometria `art/reference/protagonist/portrait/bust_1024.png`; máscara `art/reference/protagonist/portrait/mask_base_1024.png`. Arquivo `discarded/base_01.png`. Descartada pelas dimensões de origem (1254 × 1254), conforme [_revisao.md](_revisao.md).

```text
Use case: identity-preserve. Asset: one original dark sci-fi pixel-art portrait base layer for a customizable game protagonist. Edit reference 1 (gray pose mannequin). Reference 2 is the exact silhouette mask: every white square must be filled by skin, every black square replaced with uniform pure #FF00FF. Preserve the silhouette, canvas registration and proportions precisely, without crop or shift. 1024x1024 canvas, exactly a 64x64 square pixel grid enlarged 16x nearest-neighbor. Anatomical anchors from top left in grid cells: crown (32,8), eye line y=24, chin (32,38), neck base y=46, shoulders (6,52) and (58,52). Fill this head, neck and shoulder shape with a generic original adult with calm firm expression, face turned 20 degrees toward screen right, eyes looking right, no distinctive resemblance, entirely shaved clean scalp and jaw, skin only because garment, hair and facial hair are separate layers. Model the planes with three levels of skin tone around #c4936c, restrained angular brow and nose and tiny darker eyes, under a neutral overhead light. Sharp square pixels, without smoothing, gradients, dithering, or rim light. Neck and shoulders have no straps or garments. No extra objects, text, letters, numbers, logos, emblems, insignia, symbols, marks, badges or watermarks. Output one image only.
```

## G-6b — prova de conversão e de encaixe (29–30/11/2026)

A base `g6b/sources/base_01.png` é cópia byte a byte da tentativa de 29/11 registrada acima. Os pedidos abaixo usaram cada guia de cor e o manequim como referência de registro. Os derivados de 1024 × 1024 ficaram em `g6b/preview_final/`.

### outfit_wanderer_01

OpenAI image_gen integrado, PNG original `g6b/sources/outfit_wanderer_01.png`. Descartada na montagem: deixou faixas de pele junto ao lenço. As outras três amostras foram mantidas.

Referências: `art/reference/protagonist/portrait/bust_1024.png`, `art/source/protagonist/portrait/g6b/guides/outfit_wanderer.png`.

```text
Use case: precise-object-edit. Return exactly one square image: the isolated garment layer of an original dark-science-fiction pixel-art bust. Reference 1 is the pose mannequin for registration ONLY. Edit reference 2, the magenta-and-garment color template, as the exact full-canvas geometry. It is almost all bright magenta and the garment is only the bottom part: DO NOT resize, recenter, reframe or change any of its magenta boundary. Paint only inside the already colored pixels of reference 2, keeping every outer edge, neck notch, shoulder diagonal, and canvas contact point. The two slate-blue sides #3e4a5e are a simple heavy traveller's cape with subtle broad folds. The graphite center #1d222b is a rugged matte closed undercoat, slightly asymmetric folds, with a slim blue-grey fabric seam #7f90aa. The short brown shape #3a2c22 centered at the top of the garment is a folded cloth neckerchief. Crisp large square pixel steps as in reference 2, three simple flat-tone values per material, reserved and cinematic. Keep the magenta #FF00FF perfectly flat; no antialias, realistic noise, dithering, smooth gradients or lighting around the perimeter. Only cloth, no body parts, hands, hair, head, skin, accessories, text, symbols, emblems, ornaments, numbers, badges, logos or watermark.
```

### hair_short_01

OpenAI image_gen integrado, PNG original `g6b/sources/hair_short_01.png`. Selecionada para a prova G-6b, após conferir a silhueta, o encaixe e a ausência de texto e símbolos.

Referências: `art/reference/protagonist/portrait/bust_1024.png`, `art/source/protagonist/portrait/g6b/guides/hair_short.png`.

```text
Use case: precise-object-edit. Edit the SECOND reference only, the isolated solid brown hair shape on magenta, as a full square canvas. The first gray mannequin is a registration aid ONLY. This is a single short, dark-brown hair layer at the upper center of a pixel-art portrait. Preserve the silhouette of reference 2 pixel for pixel, including its very straight bottom edge at 30 percent of the image height, its rounded stepped crown, and all the vast magenta margins. Retain the same screen position, scale and simple flattened silhouette. Change ONLY the inside of the brown footprint: depict short, close-cropped coarse swept hair in three flat warm brown tones around #5a3d26, with subtle broad square stepped locks converging slightly toward screen right and crisp solid pixel cells. No hair strands outside the old boundary, no extra sideburns; the rest of the square stays flat #FF00FF. Do not draw the gray bust, skin, face, eyes or any other part. No blur, gradients, dithering, smooth shading, border highlights, text, logo, crest, emblems, symbols or watermarks. Output the entire square and exactly one image.
```

### beard_mustache_01

OpenAI image_gen integrado, PNG original `g6b/sources/beard_mustache_01.png`. Selecionada para a prova G-6b, após conferir a silhueta, o encaixe e a ausência de texto e símbolos.

Referências: `art/reference/protagonist/portrait/bust_1024.png`, `art/source/protagonist/portrait/g6b/guides/beard_mustache.png`.

```text
Use case: precise-object-edit. The SECOND image is the asset to edit. Keep the whole square exactly the same with its tiny one-shape brown footprint in the middle and the rest pure magenta #FF00FF. The FIRST gray mannequin is a registration reference only and must not appear. The brown footprint represents a small neat natural upper-lip moustache, isolated from any face. Keep its exact centered placement, short width (8 of the 64 pixel cells), height of only 2 cells, and stepped corners. Retain all its edges, margins, and alignment to reference 2. Change only its interior brown shading: one unobtrusive flat darker line and a few flat lighter warm brown cells, all around #5a3d26. Keep the outline opaque and hard and every magenta pixel intact, no rescaling, recentering or crop. No other facial hair, body parts, shadows, blur, gradients, dithering, lettering, symbols, emblems, insignia, logo or watermark. One square layer only.
```

### outfit_wanderer_02

OpenAI image_gen integrado, PNG original `g6b/sources/outfit_wanderer_02.png`. Selecionada para a prova G-6b, após conferir a silhueta, o encaixe e a ausência de texto e símbolos.

Referências: `art/reference/protagonist/portrait/bust_1024.png`, `art/source/protagonist/portrait/g6b/targets/guides/outfit_wanderer.png`.

```text
Use case: precise-object-edit. Output exactly one independent square garment layer. Edit the second reference, a slate and magenta color template, keeping its exact pixel footprint. The first gray mannequin is an alignment guide only. Leave the second image's magenta region perfectly intact, including the continuous stepped shoulder edge rising from both sides all the way to the square neckerchief. Paint no gaps in that continuous silhouette. Only shade the nonmagenta cells. Draw a dark original sci-fi travel cloak: subtle broad diagonal folds in the slate blue side fabric #3e4a5e, graphite closed undercoat #1d222b, small muted blue-grey seam #7f90aa and a dark brown cloth scarf #3a2c22 with one asymmetric fold. Shape, position, proportions and cropping are locked. Flat color steps with crisp square pixel blocks and three shades per material. Flat #FF00FF over the rest of the image. No face, skin, hands, extra fabric silhouette, stitching patterns, crests, smooth gradients, edge bloom, text, letters, numbers, emblems, symbols, logos or watermark.
```

## Cabelo curto 02 — condição do G-6b

OpenAI image_gen integrado. Referências: art/reference/protagonist/portrait/bust_1024.png, art/source/protagonist/portrait/g6b/targets_temples/guides/hair_short.png. Original `g6b/sources/hair_short_02.png`, selecionado para conferência.

```text
Precisely edit the SECOND image, a registered square magenta isolated haircut guide. The first gray mannequin is solely an alignment aid. Keep the second image's exact full canvas, margins, silhouette and brown footprint at every edge. This is short natural brown hair on a three-quarter bust: preserve BOTH tapering sideburns reaching ear level and the varied uneven lower hairline steps above the forehead. Shade only inside the given brown shape, using three flat values around #5a3d26, short locks angled toward screen right, tangible irregular hair texture drawn with relatively small square pixels and visible stepped tufts. Make it read as hair, with no continuous dark horizontal band across the forehead. No skin, face, eyes, hat, accessory, shadows, blur, gradients, text, logos, insignia, marks or symbols. Solid pure #FF00FF everywhere outside the template footprint. Output one complete square image.
```


## Lote G-6b — 30/11/2026

OpenAI ImageGen integrado, uma imagem por pedido.

### g6b/lote_30_11/sources/outfit_watcher_01.png

Descartada (geometry). IoU 0.846045, contenção 98.64%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Close slate hood and dark fabric mask with a blank eye aperture; cape folds. Main #454d58, body #222730, trim #83909e, leather #2c2a2a. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only the costume, omitting all exposed skin and head details. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/outfit_watcher_02.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Targeted texture-only revision. Reference images: Image 1 is the fixed portrait mannequin and establishes canvas registration. Image 2 is its safety envelope. Image 3 is the ACTUAL IMAGE TO RECOLOR, of outfit watcher. Return exactly that entire square: preserve every edge, transparent hole, placement, overall silhouette, and thickness of every region without modifying any pure magenta pixel. Paint inside the non-magenta region only. Add a few broad, simple hard-edged pixel clusters to suggest the form and texture while matching the existing neutral brown hair or the cloth colors visible in image 3. Preserve existing precise temple placement and zig-zag forehead whenever present, and keep extensions as long as the reference. No skin, no face, no text, no symbols or accessories. Entire canvas pure #FF00FF outside the existing art.
```

### g6b/lote_30_11/sources/outfit_pilgrim_01.png

Descartada (exposed shoulders). IoU 0.971119, contenção 100.00%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Travel-worn layered cape with two plain rounded shoulder pads. Cloak #51483c, body #28231e, trim #a0957e, metal #9aa3ad, leather #3a2c22. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only the costume, omitting all exposed skin and head details. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/outfit_pilgrim_02.png

Selecionada. IoU 0.989170, contenção 100.00%.

```text
Texture-only revision of Image 3, the full-canvas costume silhouette. Image 1 is the bust mannequin, image 2 is the permitted envelope. Keep all pixels of the background pure #ff00ff and keep every outer silhouette pixel including the whole shoulder slope exactly as on Image 3. Cloth must cover the entire non-magenta shoulder area of Image 3 up to the neckline. From Image 4 take only the approximate amount of hand-placed texture. Travel-worn layered cape with two plain rounded shoulder pads. Cloak #51483c, body #28231e, trim #a0957e, metal #9aa3ad, leather #3a2c22. Add broad controlled contrasting cloth folds and varied hard shadow clusters with two shades per garment area. No new object, skin, head, symbol, icon, frame or watermark. Preserve position, proportions, openings, magenta key and 64-cell grid registration with absolute precision.
```

### g6b/lote_30_11/sources/outfit_plate_01.png

Selecionada. IoU 0.989170, contenção 100.00%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Plain angular steel chest plate and paired slightly articulated pauldrons, shapes integrated into fabric shoulders. Cloak #b9bcc7, body #2a2d33, trim #e4e2dc, metal #9aa3ad, leather #3a3530. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only the costume, omitting all exposed skin and head details. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/outfit_layered_01.png

Selecionada. IoU 0.867284, contenção 100.00%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Four overlapping folds of dense brown cape, raised collar at neck, off-axis folded opening. Cloak #2b2119, body #120f0d, trim #4d3c2d, metal #6b6f78; minimal leather #1a1412. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only the costume, omitting all exposed skin and head details. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/outfit_scout_01.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Olive travel jacket with flat folded scarf, differentiated layers on shoulders. Cloak #3c4630, body #1c2018, trim #8a946a, metal #7a7e86, leather #2a2218. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only the costume, omitting all exposed skin and head details. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/outfit_noble_01.png

Descartada (exposed shoulders). IoU 0.911922, contenção 100.00%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. High stiff plain collar and handsome wine-colored cape, narrow muted gold edging. Cloak #4a1c24, body #1c0f12, trim #c8a45a, metal #8a8f96, leather #2a1814. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only the costume, omitting all exposed skin and head details. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/outfit_noble_02.png

Selecionada. IoU 0.985765, contenção 100.00%.

```text
Texture-only revision of Image 3, the full-canvas costume silhouette. Image 1 is the bust mannequin, image 2 is the permitted envelope. Keep all pixels of the background pure #ff00ff and keep every outer silhouette pixel including the whole shoulder slope exactly as on Image 3. Cloth must cover the entire non-magenta shoulder area of Image 3 up to the neckline. From Image 4 take only the approximate amount of hand-placed texture. High stiff plain collar and handsome wine-colored cape, narrow muted gold edging. Cloak #4a1c24, body #1c0f12, trim #c8a45a, metal #8a8f96, leather #2a1814. Add broad controlled contrasting cloth folds and varied hard shadow clusters with two shades per garment area. No new object, skin, head, symbol, icon, frame or watermark. Preserve position, proportions, openings, magenta key and 64-cell grid registration with absolute precision.
```

### g6b/lote_30_11/sources/outfit_ash_01.png

Descartada (geometry). IoU 0.759482, contenção 100.00%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Ash gray hood framing a generous empty magenta face aperture, large folds on both shoulders, no mask. Cloak #4a4a4e, body #202024, trim #9a9aa0, metal #6a6e74, leather #1c1c20. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only the costume, omitting all exposed skin and head details. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/outfit_ash_02.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Targeted texture-only revision. Reference images: Image 1 is the fixed portrait mannequin and establishes canvas registration. Image 2 is its safety envelope. Image 3 is the ACTUAL IMAGE TO RECOLOR, of outfit ash. Return exactly that entire square: preserve every edge, transparent hole, placement, overall silhouette, and thickness of every region without modifying any pure magenta pixel. Paint inside the non-magenta region only. Add a few broad, simple hard-edged pixel clusters to suggest the form and texture while matching the existing neutral brown hair or the cloth colors visible in image 3. Preserve existing precise temple placement and zig-zag forehead whenever present, and keep extensions as long as the reference. No skin, no face, no text, no symbols or accessories. Entire canvas pure #FF00FF outside the existing art.
```

### g6b/lote_30_11/sources/outfit_duelist_01.png

Descartada (exposed shoulders). IoU 0.938938, contenção 100.00%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Charcoal close combat jacket with tall soft collar, two sculpted shoulder pads and narrow red seams. Cloak #1c1a1e, body #0e0d10, trim #a83a3a, metal #7a7e86; minimal leather #141012. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only the costume, omitting all exposed skin and head details. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/outfit_duelist_02.png

Selecionada. IoU 0.985765, contenção 100.00%.

```text
Texture-only revision of Image 3, the full-canvas costume silhouette. Image 1 is the bust mannequin, image 2 is the permitted envelope. Keep all pixels of the background pure #ff00ff and keep every outer silhouette pixel including the whole shoulder slope exactly as on Image 3. Cloth must cover the entire non-magenta shoulder area of Image 3 up to the neckline. From Image 4 take only the approximate amount of hand-placed texture. Charcoal close combat jacket with tall soft collar, two sculpted shoulder pads and narrow red seams. Cloak #1c1a1e, body #0e0d10, trim #a83a3a, metal #7a7e86; minimal leather #141012. Add broad controlled contrasting cloth folds and varied hard shadow clusters with two shades per garment area. No new object, skin, head, symbol, icon, frame or watermark. Preserve position, proportions, openings, magenta key and 64-cell grid registration with absolute precision.
```

### g6b/lote_30_11/sources/outfit_desert_01.png

Descartada (geometry). IoU 0.788534, contenção 99.90%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Sand hood with a broad face aperture and a cloth scarf at neck, contrasting pleated shoulders. Cloak #8a7450, body #3a3024, trim #d8c49a, metal #8a8478, leather #4a3a28. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only the costume, omitting all exposed skin and head details. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/outfit_desert_02.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Targeted texture-only revision. Reference images: Image 1 is the fixed portrait mannequin and establishes canvas registration. Image 2 is its safety envelope. Image 3 is the ACTUAL IMAGE TO RECOLOR, of outfit desert. Return exactly that entire square: preserve every edge, transparent hole, placement, overall silhouette, and thickness of every region without modifying any pure magenta pixel. Paint inside the non-magenta region only. Add a few broad, simple hard-edged pixel clusters to suggest the form and texture while matching the existing neutral brown hair or the cloth colors visible in image 3. Preserve existing precise temple placement and zig-zag forehead whenever present, and keep extensions as long as the reference. No skin, no face, no text, no symbols or accessories. Entire canvas pure #FF00FF outside the existing art.
```

### g6b/lote_30_11/sources/outfit_sentry_01.png

Selecionada. IoU 0.989170, contenção 100.00%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Deep navy military cape and uninterrupted flat steel chest plate, plain edge strips. Cloak #2c3a52, body #141a26, trim #9ab0cc, metal #a0a8b4, leather #1c2028. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only the costume, omitting all exposed skin and head details. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/hair_mid_wavy_01.png

Descartada (geometry). IoU 0.767386, contenção 98.79%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Medium loose waves to the ears, with short broken locks at the ends. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only hair, omitting face, skin and clothes; break the forehead edge into irregular tapered strands and keep both temple tips to the ear line. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/hair_mid_wavy_02.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Targeted texture-only revision. Reference images: Image 1 is the fixed portrait mannequin and establishes canvas registration. Image 2 is its safety envelope. Image 3 is the ACTUAL IMAGE TO RECOLOR, of hair mid wavy. Return exactly that entire square: preserve every edge, transparent hole, placement, overall silhouette, and thickness of every region without modifying any pure magenta pixel. Paint inside the non-magenta region only. Add a few broad, simple hard-edged pixel clusters to suggest the form and texture while matching the existing neutral brown hair or the cloth colors visible in image 3. Preserve existing precise temple placement and zig-zag forehead whenever present, and keep extensions as long as the reference. No skin, no face, no text, no symbols or accessories. Entire canvas pure #FF00FF outside the existing art.
```

### g6b/lote_30_11/sources/hair_wavy_01.png

Descartada (geometry). IoU 0.682493, contenção 99.47%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Full wavy hair just below the jaw, loose side waves and clustered curls near the tips. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only hair, omitting face, skin and clothes; break the forehead edge into irregular tapered strands and keep both temple tips to the ear line. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/hair_wavy_02.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Targeted texture-only revision. Reference images: Image 1 is the fixed portrait mannequin and establishes canvas registration. Image 2 is its safety envelope. Image 3 is the ACTUAL IMAGE TO RECOLOR, of hair wavy. Return exactly that entire square: preserve every edge, transparent hole, placement, overall silhouette, and thickness of every region without modifying any pure magenta pixel. Paint inside the non-magenta region only. Add a few broad, simple hard-edged pixel clusters to suggest the form and texture while matching the existing neutral brown hair or the cloth colors visible in image 3. Preserve existing precise temple placement and zig-zag forehead whenever present, and keep extensions as long as the reference. No skin, no face, no text, no symbols or accessories. Entire canvas pure #FF00FF outside the existing art.
```

### g6b/lote_30_11/sources/hair_long_01.png

Descartada (geometry). IoU 0.696068, contenção 97.62%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Long softly wavy hair to the shoulders, draped on each side of the blank face aperture. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only hair, omitting face, skin and clothes; break the forehead edge into irregular tapered strands and keep both temple tips to the ear line. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/hair_long_02.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Targeted texture-only revision. Reference images: Image 1 is the fixed portrait mannequin and establishes canvas registration. Image 2 is its safety envelope. Image 3 is the ACTUAL IMAGE TO RECOLOR, of hair long. Return exactly that entire square: preserve every edge, transparent hole, placement, overall silhouette, and thickness of every region without modifying any pure magenta pixel. Paint inside the non-magenta region only. Add a few broad, simple hard-edged pixel clusters to suggest the form and texture while matching the existing neutral brown hair or the cloth colors visible in image 3. Preserve existing precise temple placement and zig-zag forehead whenever present, and keep extensions as long as the reference. No skin, no face, no text, no symbols or accessories. Entire canvas pure #FF00FF outside the existing art.
```

### g6b/lote_30_11/sources/hair_ponytail_01.png

Selecionada. IoU 0.902148, contenção 99.49%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Neat cap with tied short ponytail down the right edge; hair descends through both temples. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only hair, omitting face, skin and clothes; break the forehead edge into irregular tapered strands and keep both temple tips to the ear line. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/hair_bun_01.png

Selecionada. IoU 0.970501, contenção 99.70%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Neat swept cap and a compact top knot; hair descends through both temples. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only hair, omitting face, skin and clothes; break the forehead edge into irregular tapered strands and keep both temple tips to the ear line. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/hair_bob_01.png

Descartada (geometry). IoU 0.774067, contenção 98.83%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Chin length rounded bob with defined ends, gentle stagger in the bangs. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only hair, omitting face, skin and clothes; break the forehead edge into irregular tapered strands and keep both temple tips to the ear line. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/hair_bob_02.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Targeted texture-only revision. Reference images: Image 1 is the fixed portrait mannequin and establishes canvas registration. Image 2 is its safety envelope. Image 3 is the ACTUAL IMAGE TO RECOLOR, of hair bob. Return exactly that entire square: preserve every edge, transparent hole, placement, overall silhouette, and thickness of every region without modifying any pure magenta pixel. Paint inside the non-magenta region only. Add a few broad, simple hard-edged pixel clusters to suggest the form and texture while matching the existing neutral brown hair or the cloth colors visible in image 3. Preserve existing precise temple placement and zig-zag forehead whenever present, and keep extensions as long as the reference. No skin, no face, no text, no symbols or accessories. Entire canvas pure #FF00FF outside the existing art.
```

### g6b/lote_30_11/sources/hair_long_straight_01.png

Descartada (geometry). IoU 0.686916, contenção 99.25%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Straight long lengths to the shoulders, sharp stepped tips and parted crown. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only hair, omitting face, skin and clothes; break the forehead edge into irregular tapered strands and keep both temple tips to the ear line. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/hair_long_straight_02.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Targeted texture-only revision. Reference images: Image 1 is the fixed portrait mannequin and establishes canvas registration. Image 2 is its safety envelope. Image 3 is the ACTUAL IMAGE TO RECOLOR, of hair long straight. Return exactly that entire square: preserve every edge, transparent hole, placement, overall silhouette, and thickness of every region without modifying any pure magenta pixel. Paint inside the non-magenta region only. Add a few broad, simple hard-edged pixel clusters to suggest the form and texture while matching the existing neutral brown hair or the cloth colors visible in image 3. Preserve existing precise temple placement and zig-zag forehead whenever present, and keep extensions as long as the reference. No skin, no face, no text, no symbols or accessories. Entire canvas pure #FF00FF outside the existing art.
```

### g6b/lote_30_11/sources/hair_braid_01.png

Descartada (geometry). IoU 0.687243, contenção 100.00%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Neat short crown and a plait visibly interwoven down the right side. Hair descends through both temples. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only hair, omitting face, skin and clothes; break the forehead edge into irregular tapered strands and keep both temple tips to the ear line. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/hair_braid_02.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Targeted texture-only revision. Reference images: Image 1 is the fixed portrait mannequin and establishes canvas registration. Image 2 is its safety envelope. Image 3 is the ACTUAL IMAGE TO RECOLOR, of hair braid. Return exactly that entire square: preserve every edge, transparent hole, placement, overall silhouette, and thickness of every region without modifying any pure magenta pixel. Paint inside the non-magenta region only. Add a few broad, simple hard-edged pixel clusters to suggest the form and texture while matching the existing neutral brown hair or the cloth colors visible in image 3. Preserve existing precise temple placement and zig-zag forehead whenever present, and keep extensions as long as the reference. No skin, no face, no text, no symbols or accessories. Entire canvas pure #FF00FF outside the existing art.
```

### g6b/lote_30_11/sources/hair_high_ponytail_01.png

Selecionada. IoU 0.855649, contenção 99.57%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. High knot above the right side of crown, short high tail falling on the right, cap covers both temples. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only hair, omitting face, skin and clothes; break the forehead edge into irregular tapered strands and keep both temple tips to the ear line. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/hair_side_bangs_01.png

Selecionada. IoU 0.938907, contenção 99.01%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Short silhouette, dramatic asymmetric fringe swept across the left of the forehead while leaving the eyes open; both temples continue down. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only hair, omitting face, skin and clothes; break the forehead edge into irregular tapered strands and keep both temple tips to the ear line. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/beard_short_01.png

Descartada (geometry). IoU 0.166667, contenção 86.54%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Close boxed beard around the lower jaw, show a central negative space for the neutral mouth and distinctive short contour. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only facial hair, omitting face, skin, clothes and head hair. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/beard_short_02.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Targeted texture-only revision. Reference images: Image 1 is the fixed portrait mannequin and establishes canvas registration. Image 2 is its safety envelope. Image 3 is the ACTUAL IMAGE TO RECOLOR, of beard short. Return exactly that entire square: preserve every edge, transparent hole, placement, overall silhouette, and thickness of every region without modifying any pure magenta pixel. Paint inside the non-magenta region only. Add a few broad, simple hard-edged pixel clusters to suggest the form and texture while matching the existing neutral brown hair or the cloth colors visible in image 3. Preserve existing precise temple placement and zig-zag forehead whenever present, and keep extensions as long as the reference. No skin, no face, no text, no symbols or accessories. Entire canvas pure #FF00FF outside the existing art. Keep the beard very low and small, exactly across the jaw in the lower middle of the square with the blank mouth opening the same; all above and below remains magenta.
```

### g6b/lote_30_11/sources/beard_full_01.png

Descartada (geometry). IoU 0.487500, contenção 86.49%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Full carefully groomed beard, wider than the short beard, connected at the sideburns with negative space for mouth. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only facial hair, omitting face, skin, clothes and head hair. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/beard_full_02.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Targeted texture-only revision. Reference images: Image 1 is the fixed portrait mannequin and establishes canvas registration. Image 2 is its safety envelope. Image 3 is the ACTUAL IMAGE TO RECOLOR, of beard full. Return exactly that entire square: preserve every edge, transparent hole, placement, overall silhouette, and thickness of every region without modifying any pure magenta pixel. Paint inside the non-magenta region only. Add a few broad, simple hard-edged pixel clusters to suggest the form and texture while matching the existing neutral brown hair or the cloth colors visible in image 3. Preserve existing precise temple placement and zig-zag forehead whenever present, and keep extensions as long as the reference. No skin, no face, no text, no symbols or accessories. Entire canvas pure #FF00FF outside the existing art. Keep the beard very low and small, exactly across the jaw in the lower middle of the square with the blank mouth opening the same; all above and below remains magenta.
```

### g6b/lote_30_11/sources/beard_long_01.png

Descartada (geometry). IoU 0.566327, contenção 91.43%.

```text
Produce one square original hand-painted pixel-art game portrait overlay on pure solid magenta #FF00FF. Long dense tapered beard with a soft blunt tip, extending to the neck, exact face and mouth opening. The first reference is the exact full canvas bust mannequin for registration only. The second reference is the approved permitted zone. The third image is the exact silhouette and placement guide: paint only where it has non-magenta pixels and preserve the canvas registration, bounding box, and openings precisely. The fourth reference is the approved texture/scale precedent only. Only facial hair, omitting face, skin, clothes and head hair. Main hair #5a3d26. Keep the 64-cell pixel grid, three discrete shade values per material, with crisp chunky hand-placed shapes and no antialiasing. No text, symbols, lettering, logos, insignia, watermark, frames, gradients, light rim or cast shadow.
```

### g6b/lote_30_11/sources/beard_long_02.png

Selecionada. IoU 1.000000, contenção 100.00%.

```text
Targeted texture-only revision. Reference images: Image 1 is the fixed portrait mannequin and establishes canvas registration. Image 2 is its safety envelope. Image 3 is the ACTUAL IMAGE TO RECOLOR, of beard long. Return exactly that entire square: preserve every edge, transparent hole, placement, overall silhouette, and thickness of every region without modifying any pure magenta pixel. Paint inside the non-magenta region only. Add a few broad, simple hard-edged pixel clusters to suggest the form and texture while matching the existing neutral brown hair or the cloth colors visible in image 3. Preserve existing precise temple placement and zig-zag forehead whenever present, and keep extensions as long as the reference. No skin, no face, no text, no symbols or accessories. Entire canvas pure #FF00FF outside the existing art. Keep the beard very low and small, exactly across the jaw in the lower middle of the square with the blank mouth opening the same; all above and below remains magenta.
```

## Estudo de enquadramento anterior ao lote G-6b — 30/11/2026

`g6b/lote_30_11/estudos/outfit_watcher_00.png`. OpenAI ImageGen integrado. Estudo de capuz e abertura dos olhos descartado antes da seleção. O pedido antecedeu o guia exato da variante, por isso a imagem ficou fora da contagem das 38 gerações do lote medido.

```text
One square pixel art game asset on pure solid #FF00FF background. Draw only the Watcher costume layer of a registered 64x64 pixel art character bust, integer-scaled. The first reference locks framing, exact shoulder contour and head placement. The second reference is a permitted envelope, not a fill instruction. The third reference shows exact pixel scale, placement of shoulders and flat shading of an approved costume. Draw a lowered dark slate cloak over both shoulders, close-fitting full hood outlining the blank magenta eye opening, and a plain fabric mask covering the nose to chin. Leave the eye opening solid magenta so that the portrait base is visible there. Use body #222730, cloak #454d58, trim #83909e, only three discrete shades per material. Full canvas with no crop and no shifts. No eyes, skin, neck, hands, gradients, edge lighting, letters, emblems, text, symbols, frames, logos or texture.
```
