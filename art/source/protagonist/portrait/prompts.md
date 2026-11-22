# AT-75 — Prompts do retrato

## Base 01 — 29/11/2026

OpenAI image_gen integrado, uma imagem. Referência de geometria `art/reference/protagonist/portrait/bust_1024.png`; máscara `art/reference/protagonist/portrait/mask_base_1024.png`. Arquivo `discarded/base_01.png`. Descartada pelas dimensões de origem (1254 × 1254), conforme [_revisao.md](_revisao.md).

```text
Use case: identity-preserve. Asset: one original dark sci-fi pixel-art portrait base layer for a customizable game protagonist. Edit reference 1 (gray pose mannequin). Reference 2 is the exact silhouette mask: every white square must be filled by skin, every black square replaced with uniform pure #FF00FF. Preserve the silhouette, canvas registration and proportions precisely, without crop or shift. 1024x1024 canvas, exactly a 64x64 square pixel grid enlarged 16x nearest-neighbor. Anatomical anchors from top left in grid cells: crown (32,8), eye line y=24, chin (32,38), neck base y=46, shoulders (6,52) and (58,52). Fill this head, neck and shoulder shape with a generic original adult with calm firm expression, face turned 20 degrees toward screen right, eyes looking right, no distinctive resemblance, entirely shaved clean scalp and jaw, skin only because garment, hair and facial hair are separate layers. Model the planes with three levels of skin tone around #c4936c, restrained angular brow and nose and tiny darker eyes, under a neutral overhead light. Sharp square pixels, without smoothing, gradients, dithering, or rim light. Neck and shoulders have no straps or garments. No extra objects, text, letters, numbers, logos, emblems, insignia, symbols, marks, badges or watermarks. Output one image only.
```
