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
