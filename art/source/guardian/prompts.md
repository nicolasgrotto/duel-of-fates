# Guardião — registro de geração (task 26)

## idle_01 — 07/11/2026

- Ferramenta: gerador integrado `image_gen` do plano (gpt-image), sem API key. Modelo específico não exposto pela ferramenta.
- Referência anexada: `art/reference/guardian/guardian_idle_x4.png`, grade de 1,5 u por pixel.
- Arquivo: `art/source/guardian/idle_01.png`, original de 1202×1308 pixels, copiado sem redução, limpeza ou alteração.
- Estado: **aceita pelo agente; aguardando aprovação do autor**. Corpo inteiro em perfil para a direita, guarda alta, pés visíveis, fundo magenta sem chão ou sombra, nenhuma letra, logo, emblema, insígnia ou símbolo observado. O anel do emissor é pequeno e fica parcialmente encoberto pela mão.
- Pipeline: `python tools/art/pipeline/run.py image art/source/guardian/idle_01.png --palette guardian --output art/processed/guardian`.
- Resultado: **0 `magenta_residue`**, critério de chroma da task 26 cumprido; saída 1 por 438 outros erros: 341 `off_palette`, 96 `rim_light` e 1 `color_count`. As marcações de `rim_light` estão na região da lâmina (x=89–121, y=47–96 na grade detectada); não foi observada luz de recorte pintada no corpo. Paleta/extração e validação das peças ficam para a task 27. Não declarar pipeline integralmente aprovado.
- Detecção: bloco 8, grade processada 150×164, 202 cores, paleta de 16; cinco detalhes isolados para revisão manual. A altura lógica exata e a adequação ao rig ainda não foram validadas; o original permanece intacto.
- Relatórios locais: `art/processed/guardian/report.txt` e `report.json`; serão sobrescritos pelo próximo comando de imagem, por isso o resumo acima preserva o resultado por tentativa.
- Limite do plano: não sinalizado. Não foi consultada nem estimada a cota restante.
- Continuidade: aguardar o autor aprovar esta pose; depois anexar a referência e `idle_01.png` ao pedido de `attack`. `hit` só depois da aprovação de `attack`.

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
