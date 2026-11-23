# AT-77 — Prompts da intro da Saga

## Aurora 1, fundo 01 — 29/11/2026

OpenAI image_gen integrado, uma imagem. Referência de planeta e luz `art/source/backgrounds/arenas/orbital_ring/composite_review.png`. Original `aurora/discarded/aurora_1_far_01.png`. Descartada pelas dimensões de origem. Consulte [_revisao.md](_revisao.md).

```text
Use case: illustration-story. Asset type: exactly one 16:9 far background layer for an original dark science-fiction pixel-art story sequence. Render on a native exact 2816 by 1584 pixel canvas, as a full-bleed 704 by 396 pixel grid with each square exactly 4 by 4 pixels. Reference image is solely the visual reference for its indigo planet and low light. Show a distant near-black blue space field with a large midnight-blue planet on the left, approximately centered at x=29%, y=39%, spanning about 43% of the image height. A thin controlled dark-blue terminator and a few broad, angular cold-blue atmospheric planes give it volume. Only occasional tiny subdued stars in sparse irregular placements. Leave center and right open for the immense industrial ring and cyan route trails to be composited later, so the star field reads against them. This image contains only the background planet and stars: no ring, orbit lines, trails, structures, characters, ships or ground. Pixel art with one uniform fine grid, crisp square corners, flat slabs of indigo, navy and near-black, at most twelve swatches, no smooth gradient, noise, smoothing, haze or bloom. All star and planet pixels dim relative to the future bright cyan trails. Opaque navy background to all edges, no chroma key, no letterbox. Preserve 32 pixels horizontal and 18 pixels vertical of world framing margin inside the final target. No text, letters, numbers, signage, logos, emblems, insignia, icons, symbols, frames or watermark anywhere. One image.
```

## G-7 — primeiras pranchas completas de Aurora e Eclipse (30/11/2026)

O PNG `g7/sources/aurora_1_far_01.png` é cópia byte a byte do fundo de 29/11, registrado acima. As outras cinco camadas vieram de pedidos individuais. A conversão para revisão produziu derivados em `g7/preview_final/`.

### aurora_1_middle_01

OpenAI image_gen integrado, selecionada para prova G-7. Original `g7/sources/aurora_1_middle_01.png` em 1672 × 941. Referências: `art/source/saga_intro/g7/guides/aurora_1_middle.png`, `art/source/saga_intro/aurora/discarded/aurora_1_far_01.png`.

```text
Use case: precise-object-edit. A single pixel-art midground cutout for an original dark industrial sci-fi cinematic scene. Edit reference 1, the colored tilted oval ring and docking block on bright magenta; reference 2 is only the night-space environment where this layer will be composited. Keep the entire panorama, exact frame, outer and inner stepped silhouette, empty center ring opening, and the hexagonal docking mass on its right edge as in reference 1. Repaint the blue shape with dimensional, heavy segmented steel ring panels, narrow dark structural seams, a few recessed light-blue apertures and small ribbed sections. Every detail stays INSIDE the exact current shape. Dark midnight blues and desaturated steel teal, lit in chunky hard square pixel planes, slightly lighter on the upper-right face. The block on the right is a broad connection dock where separate route traces will appear later. There are no traces, trail lines, rays, ships, planets, stars, people, holes inside the metal panels or extra objects in this layer. Preserve the flat pure #FF00FF outside and inside the hole; no blur, antialiasing, glow, gradients, text, numbers, signage, emblems, symbols, insignia, logos or watermark. Return one uncropped native 16:9 1672 by 941 panorama.
```

### aurora_1_front_01

OpenAI image_gen integrado, selecionada para prova G-7. Original `g7/sources/aurora_1_front_01.png` em 1672 × 941. Referência: `art/source/saga_intro/g7/guides/aurora_1_front.png`.

```text
Use case: precise-object-edit. One independent pixel-art foreground for an original dark sci-fi orbital scene. Precisely edit this full 16:9 reference. The ONLY foreground elements are the three thin cyan route filaments already shown, beginning inside an unseen docking terminal in the right third then bending outward. Preserve their exact left endpoints, separate curves, relative thickness, end points and full-canvas margins pixel for pixel. Keep the upper and center threads running through the right edge and the third descending to the lower center. In the colored traces only, add restrained cold cyan color steps: a narrow pale cyan thin core and a slightly darker teal hard pixel edge, with a few subtle value steps and a softer tapered end on the bottom trace. Use a perfectly flat pure #FF00FF background across the rest of the original full panorama and between all the filaments. No halo, gradients, blur, antialiasing, added marks, objects, rings, sparks, dots, text, numbers, insignia, symbols, logos, borders or watermark. Exactly one 1672 by 941 landscape image.
```

### eclipse_1_far_01

OpenAI image_gen integrado, selecionada para prova G-7. Original `g7/sources/eclipse_1_far_01.png` em 1672 × 941. Referência: `art/source/saga_intro/aurora/discarded/aurora_1_far_01.png`.

```text
Use case: illustration-story. Generate one original pixel-art far-background panorama, native 1672 by 941, 16:9. The reference is only the level of darkness, grain-free stepped pixel style, and full-image framing. Show distant wine-black outer space with a wide and quiet field of nearly black plum #0b0710, a very restrained distant interstellar dust bank made only of two or three very broad contiguous oxblood/plum flat blocks near the upper left and left edge, and a sparse scattering of tiny subdued dusty rose or dull lavender angular stars. Most of the canvas should be quiet and dark, especially the entire right half, where a dark steel orbital station and amber traces will be composited later. Every hue is dark and low contrast, moonless. Draw only outer space, no planets, visible moon, foreground, star field plus signs, compass rose, station, structures, horizon line, trails or ships. Full bleed dark background. Hard crisp square pixels, flat contiguous color only, no dithering, photorealistic noise, antialiasing, light spill or gradients. No text, numbers, markings, symbols, logo, emblem, insignia, watermark or frame.
```

### eclipse_1_middle_01

OpenAI image_gen integrado, selecionada para prova G-7. Original `g7/sources/eclipse_1_middle_01.png` em 1672 × 941. Referências: `art/source/saga_intro/g7/guides/eclipse_1_middle.png`, `art/source/saga_intro/g7/sources/aurora_1_middle_01.png`.

```text
Use case: precise-object-edit. One independent midground pixel-art cinematic layer. Edit the first magenta geometry guide for its exact panorama, silhouette of the tilted orbital ring, empty inner aperture, docking block and three amber route traces. The second image shows the same original station in another lighting situation and supplies its structural segmented metal panels. Recreate that same construction in muted stone-gray and earthy wine shadows with a few warm apertures. The thin amber traces attached to the right-hand dock are the brightest features and must keep their exact paths, including the two going out the right edge and the lower curve bowing down. Hard crisp square pixels and flat color planes. Keep the absolute size and spacing of elements identical, with a completely flat #FF00FF background around all objects and through the hole. No added marks, decorative panel motifs, signs, symbols, badges, lettering, text, numbers, insignia, logos, stars, planets, people, ships, glow, gradients or watermark. Output one entire 1672×941 landscape.
```

### eclipse_1_front_01

OpenAI image_gen integrado, selecionada para prova G-7. Original `g7/sources/eclipse_1_front_01.png` em 1672 × 941. Referência: `art/source/saga_intro/g7/guides/eclipse_1_front.png`.

```text
Use case: precise-object-edit. Original dark sci-fi cinematic pixel art, exactly one full 16:9 foreground layer. Keep the entire square-pixel panorama of the reference: there are exactly TWO small separate shadow silhouettes on the complete flat pure-magenta canvas, both on the right. Keep their original positions, size, chunky outline and empty margin pixel for pixel. Shade only the interiors as unembellished heavy industrial tug hulls: two or three dark charcoal-plum and desaturated stone-purple tones, one very subdued dark upper facet on each, simple blunt layered hulls without any windows or markings. Their bodies are dark solid occluders and will pass in front of amber routes painted on another layer. No emitted light, reflections, glow, bloom, exhaust, blast, lettering, symbols, signage, badges, numbers, logos, emblems, insignia, watermark, frame, route traces, rings or other scenery. Hard square pixel edges with flat color steps, no gradients, blur or antialias. Keep flat #FF00FF outside the two silhouettes. Native 1672 by 941 panorama.
```


## Lote G-7 · Aurora — 30/11/2026

OpenAI ImageGen integrado, uma imagem por pedido.

### aurora/candidates_30_11/aurora_2_far_01.png

Descartada na revisão de composição.

```text
Paint a single original dark science-fiction narrative game cutscene far parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: industrial detention platform, slate and subdued amber; eye level camera and deck horizon at 65% frame height. Paint only this layer: opaque sky and distant furnace chimneys clustered to left and right; low plume shapes and dark distant catwalks. No figures or close ground. Opaque complete color field up to all four canvas edges. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### aurora/candidates_30_11/aurora_2_far_02.png

Selecionada.

```text
Create a revised single 1672 by 941 opaque pixel-art backdrop for this industrial detention platform. Keep the existing full width factory silhouette, both groups of chimneys, exact heights of the floor line and pipe silhouettes, dark navy slate and subdued orange furnace slits. Change the sky and nothing else: replace the large celestial body and stars with a terrestrial dark overcast sky made of 3 or 4 subdued solid smoky blue-gray shapes behind steam. No space or planetary motif. Fine consistent single-cell stair steps, no texture gradients, no foreground guards, characters, symbols, text, logos or lettering.
```

### aurora/candidates_30_11/aurora_2_middle_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene middle parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: industrial detention platform, slate and subdued amber; eye level camera and deck horizon at 65% frame height. Paint only this layer: detention checkpoint and line of six small civilian prisoners flanked by two patrol guards across the central width. The feet line is 76% down. No sky; only that row and its narrow deck strip. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### aurora/candidates_30_11/aurora_2_front_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene front parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: industrial detention platform, slate and subdued amber; eye level camera and deck horizon at 65% frame height. Paint only this layer: two near guards at x 19% and 83%, facing inward, waist-up silhouetted by distant ocher light with plain helmets; floor grating limited to bottom 20%; leave center clear above the floor. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### aurora/candidates_30_11/aurora_3_far_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene far parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: nocturnal forest clearing in deep fir green and cool cyan; open middle third at 70% frame height. Paint only this layer: opaque forest canopy and clear gap in center for a night assembly; interlocking shapes with isolated mineral-blue bioluminescent glints. No figures. Opaque complete color field up to all four canvas edges. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### aurora/candidates_30_11/aurora_3_middle_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene middle parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: nocturnal forest clearing in deep fir green and cool cyan; open middle third at 70% frame height. Paint only this layer: horseshoe of six small angular silhouetted knights with plain cloaks, open center. Feet at 73% frame height. Low overgrown stumps at sides. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only. The body and portrait references tell silhouette and outfit only. Keep figures small, with simple distinct limb masses, no facial closeups, no lettering. Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### aurora/candidates_30_11/aurora_3_front_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene front parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: nocturnal forest clearing in deep fir green and cool cyan; open middle third at 70% frame height. Paint only this layer: a single gaunt older guardian with broad tattered overcoat, swept pale hair and short long-jawed beard in profile at x 51%, head at 42% and feet at 86%; foreground roots in lowest 13%; no other figures. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only. The body and portrait references tell silhouette and outfit only. Keep figures small, with simple distinct limb masses, no facial closeups, no lettering. Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### aurora/candidates_30_11/aurora_4_far_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene far parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: same night forest clearing, across a glade with distant luminous leafy silhouettes; horizontally staged handing-over shot. Paint only this layer: opaque understory foliage and distant cold-lit trees, central opening in deep greens, dark earth at bottom; no figures. Opaque complete color field up to all four canvas edges. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### aurora/candidates_30_11/aurora_4_middle_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene middle parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: same night forest clearing, across a glade with distant luminous leafy silhouettes; horizontally staged handing-over shot. Paint only this layer: older gaunt guardian at x 43%, hand extended to right center x 52%, y 53%; weathered coat, swept pale hair, bearded silhouette turned right, feet at y 87%; a short pale mint energy blade points upper left; air around him transparent. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only. The body and portrait references tell silhouette and outfit only. Keep figures small, with simple distinct limb masses, no facial closeups, no lettering. Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### aurora/candidates_30_11/aurora_4_front_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene front parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: same night forest clearing, across a glade with distant luminous leafy silhouettes; horizontally staged handing-over shot. Paint only this layer: a neutrally built young adult in a plain dark cloak seen solely from behind at x 62%; head y 30%, feet y 98%, reaching left at y 55% toward x 54%; no facial detail, hands to align with the person to left on a separate layer. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only. The body and portrait references tell silhouette and outfit only. Keep figures small, with simple distinct limb masses, no facial closeups, no lettering. Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### aurora/candidates_30_11/aurora_5_far_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene far parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: broad outdoor refinery deck at muted ocher dusk, with brushed steel and iron. Paint only this layer: opaque sunset horizon, distant pipe silhouettes and low furnace clouds; luminance subdued, no people or foreground props. Opaque complete color field up to all four canvas edges. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### aurora/candidates_30_11/aurora_5_middle_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene middle parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: broad outdoor refinery deck at muted ocher dusk, with brushed steel and iron. Paint only this layer: fighter on the deck at x 60% facing left, head y 37% feet y 77%. Readable angular broad brow, short brown hair, lowered hood and stepped jacket; guard held close with one short vivid cyan energy blade. No foreground. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only. The body and portrait references tell silhouette and outfit only. Keep figures small, with simple distinct limb masses, no facial closeups, no lettering. Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### aurora/candidates_30_11/aurora_5_front_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene front parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: broad outdoor refinery deck at muted ocher dusk, with brushed steel and iron. Paint only this layer: anonymous dark-cloaked protagonist strictly seen from behind at x 25%, cut from the knees down by bottom edge; no face; foreground deck at bottom 17%, joins distant deck, leave x 52% to 76% clear. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only. The body and portrait references tell silhouette and outfit only. Keep figures small, with simple distinct limb masses, no facial closeups, no lettering. Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### aurora/candidates_30_11/aurora_6_far_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene far parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: dark orbital ring title backdrop in midnight blues, all text supplied later. Paint only this layer: opaque near-black midnight space, low contrast dark ring in bottom right with dark tiers and only a few 1-cell dim stars, central and upper center quiet for a title overlay; no lights brighter than muted navy. Opaque complete color field up to all four canvas edges. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```


## Lote G-7 · Eclipse — 30/11/2026

OpenAI ImageGen integrado, uma imagem por pedido.

### eclipse/candidates_30_11/eclipse_2_far_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene far parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: vast austere citadel hall, wine tinted shadows and worn cold slate stone; vanishing point centered at 62% height. Paint only this layer: opaque monumental stone ribs and geometric wine-dark doors, antique industrial sconces dimmed. Lower stair treads with deep atmospheric perspective; no people. Opaque complete color field up to all four canvas edges. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### eclipse/candidates_30_11/eclipse_2_middle_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene middle parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: vast austere citadel hall, wine tinted shadows and worn cold slate stone; vanishing point centered at 62% height. Paint only this layer: slim imposing ruler in squarish high-collared cloak matching game references, standing facing camera at x 53% and y 33–67% on its narrow upper dais. Dignified still silhouette. Hood shape and solid cape edges read clearly; no insignia. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only. The body and portrait references tell silhouette and outfit only. Keep figures small, with simple distinct limb masses, no facial closeups, no lettering. Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### eclipse/candidates_30_11/eclipse_2_front_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene front parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: vast austere citadel hall, wine tinted shadows and worn cold slate stone; vanishing point centered at 62% height. Paint only this layer: kneeling cloaked fighter seen from rear side at x 34%, from y 55% through bottom, angular high hood and lowered head, sharply uneven cloak hem. Foreground strip of stone in bottom 14%. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only. The body and portrait references tell silhouette and outfit only. Keep figures small, with simple distinct limb masses, no facial closeups, no lettering. Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### eclipse/candidates_30_11/eclipse_3_far_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene far parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: citadel teaching courtyard in cold slate and subdued wine; camera aimed along queue at middle distance. Paint only this layer: opaque arches of rectangular dressed stone and a long courtyard central opening; low fog beyond and textured stone floor; no figures. Opaque complete color field up to all four canvas edges. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### eclipse/candidates_30_11/eclipse_3_middle_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene middle parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: citadel teaching courtyard in cold slate and subdued wine; camera aimed along queue at middle distance. Paint only this layer: single line of four anonymous apprentices starting around x 28% and receding into the right of the courtyard; shoulder, legs and robe silhouettes differentiated, feet around 73%; leave central foreground empty. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only. The body and portrait references tell silhouette and outfit only. Keep figures small, with simple distinct limb masses, no facial closeups, no lettering. Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### eclipse/candidates_30_11/eclipse_3_front_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene front parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: citadel teaching courtyard in cold slate and subdued wine; camera aimed along queue at middle distance. Paint only this layer: hooded adult trainer at x 42% facing right, angular tall bronze-wine silhouette from y 30% to 89%; pause facing the chosen trainee at x 63%, seen strictly from behind, anonymous short cape. Keep two distinct silhouettes. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only. The body and portrait references tell silhouette and outfit only. Keep figures small, with simple distinct limb masses, no facial closeups, no lettering. Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### eclipse/candidates_30_11/eclipse_4_far_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene far parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: edge of a cold luminous forest, restrained blue-green and wine shadows, stark incarceration. Paint only this layer: opaque sparse dark teal trees and pale cold strips of haze; trunks frame a central blue-emerald glade; no buildings or people. Opaque complete color field up to all four canvas edges. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### eclipse/candidates_30_11/eclipse_4_middle_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene middle parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: edge of a cold luminous forest, restrained blue-green and wine shadows, stark incarceration. Paint only this layer: three modular cell blocks at middle distance in a row across the width, dark-slated frames and dark wine-cloaked captive agents as small distinct silhouettes glimpsed through openings; no text. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### eclipse/candidates_30_11/eclipse_4_front_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene front parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: edge of a cold luminous forest, restrained blue-green and wine shadows, stark incarceration. Paint only this layer: a few near dark iron uprights spaced evenly along the left and right sides, low rail across bottom 15%; central x 30–68% open to see prisoners clearly. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### eclipse/candidates_30_11/eclipse_5_far_01.png

Descartada na revisão de composição.

```text
Paint a single original dark science-fiction narrative game cutscene far parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: wide glass salt flats in harsh noon with muted ivory white and rust heat; silhouettes provide contrast. Paint only this layer: opaque cool salt crust horizon, subtle flattened amber cloud slabs, isolated angular crystal ridges and a few near-white salt lines; no figures or tall foreground. Opaque complete color field up to all four canvas edges. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### eclipse/candidates_30_11/eclipse_5_far_02.png

Selecionada.

```text
Revise this pixel-art GAME BACKGROUND layer to be a sun-bleached salt desert AT MIDDAY with no visible sun disc. Preserve exact 1672 by 941 composition, 16:9 full opaque canvas, salt horizon height, palette coordination with warm red-brown crystal boulders and ocher sand, and the existing placement of foreground-free salt surface. Change the sky to muted dusty pale sand, ceiling of dry haze and three angular flat pale clay cloud shapes, no purple-black night regions, no stars. Reserve the brightest color for a sword on a separate layer: the sky and salt remain muted light gray-tan. Uniform fine pixel grid, hard edges, no gradient, dithering, words, symbols, characters or logos.
```

### eclipse/candidates_30_11/eclipse_5_middle_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene middle parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: wide glass salt flats in harsh noon with muted ivory white and rust heat; silhouettes provide contrast. Paint only this layer: tall lean masked fighter at x 65% facing left with broad flat rust-colored double energy staff angled up-left to down-right, angular mask and drooping split weathered garment based on art references, head y 37% feet y 80%; no landscape except thin grounding patch. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only. The body and portrait references tell silhouette and outfit only. Keep figures small, with simple distinct limb masses, no facial closeups, no lettering. Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### eclipse/candidates_30_11/eclipse_5_front_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene front parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: wide glass salt flats in harsh noon with muted ivory white and rust heat; silhouettes provide contrast. Paint only this layer: neutral dark-cloaked anonymous protagonist at x 29% seen strictly from behind, cropped at lower legs, with a rough dark ridge of cracked salt in bottom 17%; leave staff area unobstructed. Everything other than this layer's shapes is a single pure #FF00FF magenta chroma background. Edges of the shapes must be hard. The orbital image supplied demonstrates the grid and limited palette only. The body and portrait references tell silhouette and outfit only. Keep figures small, with simple distinct limb masses, no facial closeups, no lettering. Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```

### eclipse/candidates_30_11/eclipse_6_far_01.png

Selecionada.

```text
Paint a single original dark science-fiction narrative game cutscene far parallax layer on a board exactly 16:9, with the same single-cell pixel grid everywhere. Scene direction for coordination: dark orbital ring title backdrop in deep wine and cool charcoal, all text supplied later. Paint only this layer: opaque charcoal-wine space with a dim unlit flattened orbital ring in bottom right, quiet central and upper center left for title; only a few 1-cell stars. No naves, emblems or lit routes. Opaque complete color field up to all four canvas edges. The orbital image supplied demonstrates the grid and limited palette only.  Leave safe margins of 5% each edge and keep layer features in the specified position. Native sharp pixel-art quality with clean one-cell diagonal steps, no moiré, no antialias, no gradient, no dithering, no photographic texture. Few broad tonal colors, tinted outlines and at most three stepped shades per material. Dark muted colors, one highlight for an energy blade if described. No words, glyphs, symbols, logos, insignia, emblems, watermarks, borders or visible interface.
```
