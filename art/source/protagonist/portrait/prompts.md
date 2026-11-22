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
