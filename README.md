# MSW Brand Video

**Generate Mount Sinai / MSW AI Lab branded videos in under a minute.**

A Claude Code skill that turns the validated [Hyperframes](https://hyperframes.heygen.com) HTML\u2192MP4 workflow into a repeatable generator. Two templates, brand tokens baked in, Ken Burns skyline ready to go.

Built by the MSW AI Lab at Mount Sinai Health System.

---

## What you get

- **`full-hero`** \u2014 15s branded video with logo, badge, staggered headline, subtext, stats bar, URL label, and Ken Burns skyline pan. Use for hero sections, conference intros, social posts with baked-in text.
- **`bg-only`** \u2014 12s clean Ken Burns background over the Mount Sinai / Central Park skyline. Use under HTML overlays (e.g. the mswlab.ai hero where React renders the text on top).
- **Brand tokens** \u2014 navy `#212070`, cyan `#06ABEB`, pink `#DC298D`, dark `#00002D`, Inter type family, gradient direction, logo usage.
- **Shared assets** \u2014 Mount Sinai logo (white-filtered for dark backgrounds) and 1920\u00d7600 aerial skyline photo.
- **Working timing map** \u2014 the 15s reveal sequence that's already on the website, with instructions on scaling it for shorter/longer clips.
- **Common-failure table** \u2014 the bugs we already hit (video nesting, double-dark overlay, missing `class="clip"`, backticks in template literals) and their fixes.

---

## Install

### Option 1: One-line install script

```bash
curl -sL https://raw.githubusercontent.com/jeffbander/msw-brand-video/master/install.sh | bash
```

### Option 2: Clone from GitHub

```bash
git clone https://github.com/jeffbander/msw-brand-video.git
mkdir -p ~/.claude/skills
cp -r msw-brand-video ~/.claude/skills/msw-brand-video
```

### Option 3: Direct copy (no GitHub needed)

```bash
# from an existing install, copy to another machine via scp/rsync:
rsync -av ~/.claude/skills/msw-brand-video/ other-machine:~/.claude/skills/msw-brand-video/
```

### Verify

Start a new Claude Code session and ask for a video. The skill fires on prompts like:

- "make a new video for the lab"
- "new hero video with different stats"
- "background loop for the deck"
- "branded intro for the conference"

---

## Prerequisites

- [Hyperframes CLI](https://hyperframes.heygen.com) \u2014 `npx hyperframes` should work. Installed via npm the first time it's invoked.
- Node.js 18+
- ffmpeg (only needed if you want to re-encode / compress the output)

---

## How it works

When the skill fires, it:

1. Asks you which template (`full-hero` or `bg-only`), duration, and destination.
2. Scaffolds a project directory (defaults to `/Users/jeffbot/agentlab/hero-video/<name>/`) by copying the template and shared assets.
3. Edits the `index.html` in that directory to match your request \u2014 text, timing, stats, URL.
4. Runs `npx hyperframes lint` to catch framework violations before rendering.
5. Runs `npx hyperframes render` to produce a 1920\u00d71080 MP4.
6. If this is a website replacement, copies the MP4 to `/public/videos/hero.mp4`.

Nothing about the templates or brand tokens is guessed \u2014 everything is carried over from the already-deployed mswlab.ai hero.

---

## Uninstall

```bash
rm -rf ~/.claude/skills/msw-brand-video
```

---

## License

MIT
