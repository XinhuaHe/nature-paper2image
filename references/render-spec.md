# Windows renderer specification

`render_brief.ps1` uses System.Drawing and requires Windows PowerShell or PowerShell on Windows. It makes no network calls and reads only the explicit JSON and images referenced by it. The JSON contains a `pages` array. Each page has a unique `name` (ASCII letters, numbers, hyphens or underscores) and an ordered `elements` array. Canvas defaults to 6000×4000; coordinates and font sizes are pixels.

Elements, drawn in order:

- `box`: `x,y,w,h,color`.
- `text`: `x,y,w,h,text`; optional `size` (default 76), `font` (default SimSun), `color` (default #111111), `bold` (default true), `lineHeight` (default 1.5). Newlines are respected; text wraps to width. A single character that does not fit, unsupported font, out-of-canvas box or overflowing text causes failure rather than a silently clipped output. Choose text geometry before rendering; there is no auto-shrink.
- `image`: `x,y,w,h,path`; aspect-ratio-preserving contain, with no crop. Relative image paths resolve against the JSON file's directory. Inspect original downloads before rendering.

Example page specification (replace with verified paper content and a real local figure):

```json
{
  "width": 6000,
  "height": 4000,
  "pages": [{
    "name": "01_background_design",
    "elements": [
      {"type":"box","x":0,"y":0,"w":6000,"h":24,"color":"#075363"},
      {"type":"text","x":150,"y":90,"w":5700,"h":180,"size":110,"text":"研究背景与设计策略"},
      {"type":"image","x":150,"y":500,"w":3000,"h":3000,"path":"fig1.jpg"},
      {"type":"text","x":3350,"y":500,"w":2450,"h":2400,"size":76,"text":"关键问题\n依据原文填写，区分证据与假设。"}
    ]
  }]
}
```

Outputs per page: `<name>.png` at 300 dpi and `<name>_preview.png` at 30% dimensions. A `render_report.json` records dimensions and wrapped text line counts, **not** a claim of visual or scientific QA. Names may not contain path separators. Existing outputs are replaced by rerendering. The helper does not embed fonts into PNG; rasterized glyph appearance is preserved.
