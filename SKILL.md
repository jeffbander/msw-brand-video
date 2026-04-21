---
name: msw-brand-video
description: |
  Generate Mount Sinai / MSW AI Lab branded videos using Hyperframes (HTML → MP4). Produces pixel-perfect, deterministic videos for the hero section of mswlab.ai, marketing clips, conference intros, social posts, and internal demos — without AI-hallucinated text or garbled on-screen content. Two ready-made templates: `full-hero` (branded 15s clip with logo, badge, staggered headline, subtext, stats bar, URL, Ken Burns skyline) and `bg-only` (clean Ken Burns background for use under HTML overlays). Use when the user asks to "make a new video", "new hero clip", "video for the website / deck / social / conference", "branded intro video", "background loop", or any MSW AI Lab / Mount Sinai video deliverable. The skill encodes brand tokens (colors, fonts, logo), Hyperframes framework rules (`data-start`, `data-duration`, `data-track-index`, `class="clip"`, `window.__timelines`), and the GSAP Ken Burns + staggered reveal patterns that are proven-working at /Users/jeffbot/agentlab/hero-video.
---

# MSW AI Lab Brand Video Generator

This skill turns the hero-video workflow we already validated at `/Users/jeffbot/agentlab/hero-video` into a repeatable generator. Use it whenever someone asks for another branded video.

## Before you start

Ask the user three things (if not obvious from the request):

1. **Which template** — `full-hero` (branded with logo + text + stats) or `bg-only` (clean Ken Burns background for HTML-overlay use)?
2. **Duration** — default `15s` for full-hero, `12s` for bg-only. Social-cut variants: 6s, 10s, 30s.
3. **Where it goes** — website hero (`/public/videos/`), deck, social media, conference loop? This affects the aspect ratio and whether text is baked in.

If the user wants text baked into the video, use `full-hero`. If the text will be rendered by React/HTML on top (like on the website), use `bg-only` — **never bake text into a video that will also be overlaid with HTML text**, because you get double-text.

## Brand tokens (non-negotiable)

```css
--navy:  #212070;  /* Mount Sinai primary */
--cyan:  #06ABEB;  /* accent 1 — used for badges, left elements */
--pink:  #DC298D;  /* accent 2 — used for highlights, right elements */
--dark:  #00002D;  /* background fill */
```

**Font**: Inter (300/400/600/700/800/900), loaded from Google Fonts in the composition HTML.
**Logo**: `shared-assets/logo.png` — always displayed with `filter: brightness(0) invert(1);` to render it white over dark backgrounds. Never use it at 100% opacity — target `0.85` so it doesn't fight with content.
**Gradient**: `linear-gradient(135deg, var(--cyan) 0%, var(--pink) 100%)` — use for bottom accent bars and text highlights.
**Hero image**: `shared-assets/skyline.jpg` — aerial of Mount Sinai West / Central Park. Use this unless the user asks for a different backdrop.

## Directory anatomy

A Hyperframes project is a directory (not a single file). The CLI renders directories. For each new video:

```
/Users/jeffbot/agentlab/hero-video/<project-name>/
├── index.html              # composition — ONE per project directory
├── hyperframes.json        # config (copy from templates, no changes needed)
├── assets/
│   ├── skyline.jpg         # or whatever imagery
│   └── logo.png            # only if using full-hero
└── renders/                # MP4 output lands here
```

## Workflow

1. **Scaffold** the project directory by copying the relevant template from this skill's `templates/` folder:
   ```bash
   cp -r ~/.claude/skills/msw-brand-video/templates/full-hero /Users/jeffbot/agentlab/hero-video/<name>
   cp ~/.claude/skills/msw-brand-video/shared-assets/*   /Users/jeffbot/agentlab/hero-video/<name>/assets/
   ```
2. **Edit `index.html`** — change the text content, timing, and stats to match the user's request. See "What to edit" below.
3. **Lint**:
   ```bash
   cd /Users/jeffbot/agentlab/hero-video/<name> && npx hyperframes lint
   ```
   Fix every error. Warnings are usually fine.
4. **Render**:
   ```bash
   cd /Users/jeffbot/agentlab/hero-video/<name> && npx hyperframes render
   ```
   Output lands in `renders/`. 1920x1080 MP4 by default.
5. **Deploy** — if this replaces the website hero video:
   ```bash
   cp renders/<file>.mp4 /Users/jeffbot/agentic-lab-website/public/videos/hero.mp4
   ```

## What to edit in `full-hero/index.html`

| Element        | Line region | What to change                                                    |
| -------------- | ----------- | ----------------------------------------------------------------- |
| `#badge`       | content div | Location / subtitle line (currently "Mount Sinai West · Agentic Laboratory") |
| `.h-line1`     | content div | First headline line (white, 102px)                                |
| `.h-line2`     | content div | Gradient headline line (cyan→pink, 102px) — this is the hero line |
| `.h-line3`     | content div | Smaller closing line (white/90, 80px)                             |
| `#subtext`     | content div | One-line supporting copy under the headline                       |
| `#stats-bar`   | `.stat`s    | Update numbers and labels. Keep 5 stats or remove dividers evenly |
| `#url-label`   | bottom right| URL shown at end (default `mswlab.ai`)                            |
| Timeline       | `<script>`  | Move reveal anchors if you change total duration (see timing map) |
| `data-duration`| root + clips| Update everywhere if you change length (default 15)               |

## What to edit in `bg-only/index.html`

Almost nothing — it's a clean Ken Burns pan. Change:
- The `background-image` URL in `#bg` if you want a different photo
- `data-duration` if you want a different length (match value in both the `<div id="root">` and in the `.clip` children and in the GSAP `duration`)
- The `scale` end value (currently `1.25`) and `x/y` end values (`-50, 15`) for a different pan direction

Do NOT add text or overlays to `bg-only`. If you want text, use `full-hero` instead.

## Framework rules (Hyperframes — DO NOT VIOLATE)

1. Every timed element needs **`data-start`, `data-duration`, and `data-track-index`** AND `class="clip"`. Missing `class="clip"` = element doesn't animate.
2. The root element needs `data-composition-id`, `data-start`, `data-duration`, `data-width`, `data-height`.
3. Timeline MUST be `paused: true` and registered on `window.__timelines[<id>]`:
   ```js
   window.__timelines = window.__timelines || {};
   window.__timelines['<composition-id>'] = tl;  // matches data-composition-id
   ```
4. `<video>` elements must be `muted` and cannot be nested inside another element that has `data-start`. Audio tracks go in a sibling `<audio>` element.
5. No `Date.now()`, no `Math.random()`, no `fetch()` — renders must be deterministic.
6. Images load via `<img src="assets/..." />` or CSS `background: url('assets/...')`. The `assets/` path is relative to `index.html`.
7. **Do not put backticks inside inline `<script>` template literals** without escaping — lesson learned.

## Timing map for `full-hero` (15s default)

```
t=0.0  Ken Burns starts (15s duration, scale 1.0→1.28, pan −60/+20)
t=0.4  Logo fades in       (→ opacity 0.85, 1.0s)
t=0.7  Badge rises         (y +16 → 0, 0.7s)
t=1.0  Bottom bar sweep    (scaleX 0→1 over 14s)
t=1.1  Line 1 reveal       (y +40, 0.75s)
t=1.4  Line 2 reveal       (y +40, 0.75s)   ← gradient line
t=1.7  Line 3 reveal       (y +40, 0.75s)
t=2.6  Subtext fades in
t=6.0  Stats bar appears
t=6.5  Stat 1 rises
t=6.8  Stat 2
t=7.1  Stat 3
t=7.4  Stat 4
t=7.7  Stat 5
t=9.0  URL label fades in  (→ opacity 1.0, 1.0s)
```

If the user wants a different length, scale these anchors proportionally. For a 10s version, multiply all anchors by `10/15 = 0.667`. For 30s, multiply by `2.0` and consider adding a second act of content during the extra time.

## Ken Burns mechanics (critical)

The skyline is 1920×600, but the frame is 1920×1080. This works because:

```css
#bg {
  position: absolute;
  inset: -120px -200px;              /* overshoot: image extends past edges */
  background: url('assets/skyline.jpg') center / cover no-repeat;
  transform-origin: center center;
}
```

GSAP then animates `transform` (scale + translate) on `#bg`:
```js
tl.fromTo('#bg',
  { scale: 1.0, x: 0, y: 0 },
  { scale: 1.28, x: -60, y: 20, duration: 15, ease: 'power1.inOut' },
  0
);
```

The overshoot is what lets you pan without revealing edges. **Never use `object-fit` on the image** — it breaks the ease.

## Common failures and fixes

| Symptom                             | Cause                                                     | Fix                                                     |
| ----------------------------------- | --------------------------------------------------------- | ------------------------------------------------------- |
| `npx hyperframes render` says "Not a directory" | You pointed the CLI at a file, not a project directory    | `cd` into the project directory first, then run the CLI |
| Video is double-dark on website      | Baked overlay + Hero.tsx overlay                          | Use `bg-only` template for website, not `full-hero`     |
| `video_nested_in_timed_element`     | `<video data-start>` inside `<div id="root" data-start>`  | Drop `data-start/duration/track-index` from the `<video>` |
| Text appears in wrong order         | Timeline anchors out of sequence                          | Check the timing map above, order your `tl.*()` calls   |
| Black frames at the end             | `data-duration` on root shorter than child clips          | Match all `data-duration` values                        |
| Render "freezes" at animation       | Element missing `class="clip"`                            | Add `class="clip"` to every timed element               |
| Linter reports unknown composition  | `window.__timelines[id]` doesn't match `data-composition-id` | Align the two                                        |

## When the user wants something outside these templates

- **Aspect ratio change** (vertical for Instagram/TikTok, square): edit `data-width`/`data-height` on root AND the corresponding `width`/`height` in the `html, body` CSS. Re-flow text sizes.
- **Different photo**: drop it in `assets/` and update the `background-image` URL in `#bg`. Check it's at least 1920-wide; if not, the cover-crop may look soft.
- **Logo on a light background**: remove `filter: brightness(0) invert(1);` to use the color logo.
- **No Ken Burns, just a still**: delete the `tl.fromTo('#bg', ...)` GSAP call. The image will render statically.
- **Audio**: add `<audio class="clip" src="assets/voiceover.mp3" data-start="0" data-duration="15" data-track-index="N">` as a sibling of other clips. Videos with audio need this because `<video>` must be `muted`.

## After render — always do this

1. Visually QA the MP4 — open it and scrub through. Confirm the headline reads correctly (no garbled text), the logo is visible, the Ken Burns pan doesn't expose image edges, and the final frame is clean.
2. Report file size. If over 10MB for a 15s 1080p clip, consider re-encoding:
   ```bash
   ffmpeg -i renders/in.mp4 -c:v libx264 -crf 23 -preset slow -c:a aac -b:a 128k renders/out.mp4
   ```
3. If replacing the website hero: copy to `/Users/jeffbot/agentic-lab-website/public/videos/hero.mp4` and note the file size change in the commit.

## Templates

Templates live inside this skill at:

- `~/.claude/skills/msw-brand-video/templates/full-hero/` — 15s branded clip
- `~/.claude/skills/msw-brand-video/templates/bg-only/` — 12s Ken Burns only
- `~/.claude/skills/msw-brand-video/shared-assets/` — logo.png, skyline.jpg

Copy them as a starting point. Do not edit the templates directly — the skill is reusable.
