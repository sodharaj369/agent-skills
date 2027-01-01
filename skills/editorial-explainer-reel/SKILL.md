---
name: editorial-explainer-reel
category: Media & Video
description: Produce audio-first, zero-AI-image animated vertical explainer reels (1080×1920, 30 fps) locally using chunked faster-whisper word timestamps, modular inline-SVG/HTML/GSAP animation, HyperFrames, procedural numpy/FFmpeg audio ducking, automated DOM/caption bounds audits, dedicated cover generation, and SHA256-verified QC reports. Works for any language, brand palette, or topic.
---

# Editorial Explainer Reel

Build clean, publication-ready animated vertical explainer videos (`1080 × 1920`, `9:16`, `30 fps`) from a supplied master voiceover and verified facts—using **local tools only** with **zero AI image generation and zero paid external APIs**.

Use [`reel-editing-pipeline`](https://github.com/sodharaj369/agent-skills/blob/main/skills/reel-editing-pipeline/SKILL.md) for raw-footage / talking-head / B-roll edits. Use **this skill** when producing code-driven vector motion explainers (finance, news, policy, tech, science, education, consumer rights).

Read [references/architecture.md](references/architecture.md) for safe zones, typography, layout pitfalls, audio loudness targets, factual/geography locking, and the QC schema.

## Core Principles

1. **Preserve the master voiceover** — never accelerate, trim, or rewrite supplied narration to hit a target runtime. The audio duration sets the final video length.
2. **Local-first & zero AI imagery** — use `faster-whisper`, inline SVG/HTML/CSS/JS, GSAP, HyperFrames, Python (`numpy`), Puppeteer, and FFmpeg. Reuse modular vector components across episodes instead of rebuilding from scratch.
3. **Phrase-level visual sync** — every meaningful spoken phrase must trigger a visual action, state change, reveal, or transition (aim for progression every `1.5–3.5 s`). Caption changes alone do not count as visual motion. Never reveal a future number or answer before the narration reaches it.
4. **Factual & geographic discipline** — record sourced numbers, dates, and qualifiers in `factual_data.json` before animating. Explicitly label hypotheticals, examples, estimates, or proposed rules. For any map or boundary, use verified official geometry or a labeled borderless schematic; otherwise declare `{"mode": "none"}` in `geography.json`. Never generate or approximate borders.
5. **One final render** — catch layout, clipping, contrast, and caption-wrapping issues in the browser *before* rendering the full MP4. Keep command logs concise.

## Workflow

### 1. Stage Audio & Workspace
Create `work/<slug>/{assets,vo,qc}` and `export/`. Copy the original narration untouched to `work/<slug>/vo/master-vo.wav` and record its exact duration and SHA256 with `ffprobe`. Keep `export/` outputs uniquely named per `<slug>`.

### 2. Chunked Local Transcription
Run [scripts/transcribe_chunked.py](scripts/transcribe_chunked.py):

```bash
python scripts/transcribe_chunked.py \
  --audio work/<slug>/vo/master-vo.wav \
  --out work/<slug>/vo/transcript_words.json \
  --lang auto \
  --chunk-sec 34
```

Use `condition_on_previous_text=False` and `vad_filter=False` (built into the script) to avoid Whisper's long-clip skips. Review any reported `GAP` warnings and re-slice those narrow windows (`5–10 s`, higher `--beam-size`) until every spoken key number, date, and phrase has an exact timestamp.

### 3. Design Reusable Components & Storyboard
- Start from [assets/primitives.js](assets/primitives.js) (color constants, easing, `pop`, `stroke`, `badge`, `<clipPath>` `phoneFrame`, exact `10×10` `grid100`, `docSheet`, `capCeiling`, `calendarCard`).
- Keep story visuals connected: reuse recurring characters, key anchor objects, and continuous camera/object transitions instead of unrelated slides.
- Give each episode its own `cues.txt` (`start|caption|shot_id`), `scenes_act*.js`, `factual_data.json`, and `geography.json`. Keep any brand-specific characters or props in a shared library folder indexed by function name and dependencies.
- Namespace top-level constants per library file so multiple asset files never collide in the global scope.
- Never embed unverified real personal data, working credentials/OTPs, scannable payment QR codes, or fabricated official seals/signatures.

### 4. Subtitles & Sound Mix
- Build `cues.txt` directly from word timestamps. Enforce **max 2 lines per cue** and comfortable line width (around `<= 42` characters at `44–50 px` on a `1080 px` canvas, respecting platform safe margins).
- Mix audio using [scripts/audio_mixer.py](scripts/audio_mixer.py): voice-dominant narration, subtle bed ducking, deliberate brief silence dips for dramatic reveals, and restrained synced foley (chimes, taps, flips, impacts).
- Normalize with FFmpeg `loudnorm=I=-15:TP=-1.5:LRA=9` to `48 kHz` stereo PCM (`assets/mix.wav`). Target **`-14` to `-16 LUFS` integrated** and **true peak `< -1 dBTP`**.

### 5. Pre-Render DOM Bounds, Cover & Contact-Sheet Check
Copy [assets/body.template](assets/body.template) and [assets/review.cjs](assets/review.cjs) into `work/<slug>/`. Run `review.cjs` via Node with `puppeteer-core` available:

```bash
node review.cjs --cover ../../export/<slug>-cover.png
```

Verify:
- `LOCAL_CHECK_ISSUES: []` (zero empty frames, zero caption overflows, zero out-of-bounds outer `<text>`).
- Inspect the dedicated `<slug>-cover.png` (designed separately — **not** an extracted random video frame) and the 24-frame `layout.jpg` contact sheet (with captions visible).
- Fix contrast, matra/descender clearance, overlaps, and clipped labels in one pass before rendering.

### 6. Single Final Render
Render once with HyperFrames at `1080 × 1920`, `30 fps`, H.264 (`yuv420p`), AAC `48 kHz` stereo, faststart enabled:

```bash
hyperframes render --fps 30 --quality looks --workers 2 \
  --output "../../export/<slug>-final.mp4"
```

Aim for ~`5–20 MB` depending on runtime and motion density.

### 7. Verify & Sign Off Honestly
Run [scripts/verify_mp4.py](scripts/verify_mp4.py):

```bash
python scripts/verify_mp4.py \
  --video export/<slug>-final.mp4 \
  --vo work/<slug>/vo/master-vo.wav
```

Confirm: `1080×1920`, `30/1`, `h264`, `yuv420p`, `aac 48000 Hz`, `faststart: true`, `-14` to `-16 LUFS` (or acceptable delivery loudness), peak `<= -1 dBTP`, and speech correlation `> 0.85` (typically `> 0.98`). Extract a compact MP4 contact sheet (e.g., 12 frames across the full runtime via FFmpeg `tile=4x3` with `-fps_mode vfr`) and inspect key frames straight from the finished MP4 before writing the QC report.

Always report honestly which checks were automated vs. visually inspected (e.g., note when no subjective human audio listening was performed beyond loudness/correlation telemetry, and flag any ASR phonetic ambiguities or narration-vs-source discrepancies).

## Deliverables Checklist
- `export/<slug>-final.mp4`
- `export/<slug>-hi.srt` (or `<lang>` SRT)
- `export/<slug>-cover.png`
- `export/<slug>-qc-report.md` (with `video_sha256`, stream/audio metrics, factual verification notes, and visual-review findings)
