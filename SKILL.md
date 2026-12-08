---
name: nature-paper2image
description: Turn a scientific paper, DOI, publisher URL or PDF into readable Chinese high-resolution literature briefing images with original figures. Use for 文献总结图、论文整理成图片、2–3张高清文献解读图、大字深色文献汇报. For editable PPTX use paper-to-PPT tools instead.
---

# 文献高清解读图

Deliver actual PNG images, not just an outline. Default to 2–3 pages; use 3 for a typical materials paper. Let evidence and readability determine layout. User requests for one page or a different scope take precedence.

## Read and establish evidence

- Verify title, authors, journal, DOI, online date and publication status from the source. Distinguish journal pre-proof from preprint, and online date from issue date.
- Read the abstract, relevant Results and figure legends. If full text or figures cannot be accessed, explain the gap and obtain source material instead of inventing it. An inaccessible page is not evidence that a paper does not exist.
- Try publisher HTML, legitimate OA repositories or an already authenticated browser when appropriate. Respect browser/tool access rules; never copy credentials or authenticated request URLs into output.
- Inventory every main figure, subpanel and graphical abstract with its evidence role. By default include all main figures and the graphical abstract; supplementary figures are included only when requested or essential to a claim. State unavailable items and any omissions.
- Acquire genuine high-resolution assets. Check that downloads are complete by decoding and visually inspecting the entire image: a valid JPEG header does not rule out a truncated gray lower half. Do not fabricate or AI-redraw experimental plots.

## Tell the scientific story

Use the following as an adaptable narrative, not fixed boxes:

1. **背景、关键问题、设计策略**: why the target matters, what specific bottleneck remains, how the design addresses it; synthesis and structure confirmation.
2. **重要证明表征与机理**: method → observation → supported claim. Explain what each figure/subpanel establishes, relevant controls and limits. Separate measured evidence from simulations and proposed mechanisms.
3. **性能、意义与研究启发**: principal performance comparisons and operating conditions, practical limitations, and user-relevant hypotheses clearly marked as hypotheses.

For battery papers preserve electrolyte, current density, SOC, temperature and cycling conditions where they materially change interpretation. Peak power, rate testing and cycling can use different conditions. Distinguish self-diffusion, permeance and whole-cell performance; do not equate them. Do not claim catalysis or suppressed hydrogen evolution from current increase alone. Adapt research implications to the user's actual field rather than assuming every paper concerns polysulfides.

## Typography and figure contract

- Default high-resolution canvas: **6000×4000 px, 300 dpi**, white background. Also export a **1800×1200 preview**. DPI alone does not improve legibility.
- Default Chinese SimSun, English Times New Roman; use a bold weight for Chinese explanation. If unavailable, disclose the font substitution. This is a large-format visual: use pixel sizes for readable display rather than applying a 12 pt document-body size literally to a 6000 px poster.
- Titles about 105–120 px; explanation **72–84 px** (approximately 22–25 px in the 1800 px preview); secondary labels ≥64 px. Source footer may be 48–54 px. Use approximately 1.5× line spacing for explanatory text.
- Body **#111111**; secondary text **#222222**; headings dark teal **#075363**. Light fills are allowed behind dark text. Avoid thin pale blue/gray type. Maintain contrast ≥7:1 for normal explanatory text.
- Enlarge boxes or shorten copy when text overflows. Never silently shrink below the explanatory minimum. If the evidence cannot fit readably, split into another page or provide a separate full-resolution figure; explain the tradeoff.
- Keep figures proportional, with complete panel letters, axes, legends, units and scale bars. Prefer full main figures; if splitting, account for every subpanel and preserve all necessary context. Never stretch or cover data labels. Keep interpretation close to the corresponding figure.
- Include DOI, original figure numbers and source attribution on each page. Distinguish original images, author-proposed models and the agent's interpretations. Reproduction rights should be checked before public distribution; creating a personal briefing does not authorize publishing source figures to a public repository.

## Render and verify

Use available deterministic composition tools for source-figure assembly. No image-generation model is needed to typeset verified text around original plots. The bundled Windows helper accepts a JSON page specification:

```powershell
pwsh -File scripts/render_brief.ps1 -SpecPath page.json -OutDir output
```

Read [references/render-spec.md](references/render-spec.md) before using it. On another platform use an available equivalent renderer while honoring the same geometry and typography contract.

Inspect **every complete rendered page at preview size and the original assets at full resolution**. Check cropped labels, clipped text, low contrast, unintended whitespace, notation, attribution, numeric conditions and figure coverage. Fix issues and render again. Automated bounds checks supplement visual review; they do not establish scientific correctness. Never call a layout checked unless actually inspected.

Deliver full-resolution PNG links plus inline previews, in reading order. Retain composition source and a brief local coverage/QA note identifying included figures, evidence limitations and actual checks. Do not publish private research notes, article binaries or generated article summaries to GitHub merely because the skill itself is being published.

## Invocation

“用 nature-paper2image 将这篇文献整理为3张中文高清解读图，放入所有主图，讲清研究背景、关键问题、设计策略、证明表征和性能。采用大字、深色文字，并说明对我的课题有哪些可验证启发。”
