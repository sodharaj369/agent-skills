# Editorial Explainer Reel — Architecture & QC Reference

## 1. Canvas, Safe Zones & Typography (`1080 × 1920`, `9:16`)

Leave clear margins for Reels / Shorts / TikTok UI overlays:

| Edge | Safe Margin | Typical Usage |
| :--- | :--- | :--- |
| Top | `170 px` | Keep headlines below `y = 180 px` |
| Bottom | `335 px` | Place captions around `top: 1388 px` (bottom `<= 1595 px`) |
| Left | `75 px` | Keep text `x >= 50–75 px` |
| Right | `124 px` | Avoid action icons (`right <= 968–995 px`) |

Suggested type scale (at `1080 × 1920`):
- **Hero numbers / key metrics:** `110–210 px`
- **Main headlines:** `74–105 px`
- **Supporting labels & badges:** `28–60 px`
- **Subtitles:** `44–56 px`, bold, max 2 lines, balanced wrap, high-contrast pill (`#142638` background, `#FFFBF0` text, accent bottom bar).

### Font Loading Note
Install or reference local fonts via `@font-face` using a generic family alias (e.g., `font-family: LocalSans`) rather than hardcoding OS-specific font names inside CSS `font-family` rules, so headless renderers and linters resolve cleanly across Latin, Devanagari, Arabic, CJK, and other scripts.

For complex scripts (Devanagari, Thai, Arabic, etc.), add extra vertical spacing between stacked headline lines and widen pill badges slightly so upper/lower vowel marks and diacritics never clip or touch.

---

## 2. Chunked Transcription & Gap Recovery

On longer recordings (`> 60 s`), single-pass Whisper runs can silently skip `5–30 s` spans or hallucinate repeated tokens. Prevent this by:
1. Slicing audio into `30–36 s` chunks with `ffmpeg`.
2. Running `faster-whisper` with `condition_on_previous_text=False` and `vad_filter=False`.
3. Printing and checking every gap between consecutive segment timestamps (`> 3.0 s`) or near chunk boundaries.
4. Re-transcribing any flagged gap as a tight `5–10 s` slice with higher `--beam-size` (e.g., `3–5`) before authoring `cues.txt`.
5. Checking ASR-transcribed numbers/years against the actual voice and primary sources—flag genuine discrepancies rather than silently changing the supplied audio.

---

## 3. Common Visual Pitfalls to Catch Before Rendering

- **Titles inside zooming `<g>` transforms:** keep headers and captions outside camera zoom containers so they never drift past top/side safe margins.
- **White/light text on cream backgrounds:** scenes using dark headers (`#16283B`) must explicitly paint a full-canvas dark background rect starting at `y = 0`.
- **Ghost bounds on exiting elements:** fade dismissed UI cards completely to `opacity: 0` (and skip rendering when `op <= 0`) so DOM bounds checks stay clean.
- **Duplicate top-level constants:** prefix library-specific palette constants (`LIB_...`) so loading two reusable `.js` modules never throws a `SyntaxError`.
- **Captions hidden in `layout.jpg`:** if `cover()` hides `#cap`, reset `cap.style.display = ''` before rendering the 24-frame contact sheet so caption/graphic spacing is actually reviewed.
- **Unclipped phone screens:** always wrap inner screen elements in a unique `<clipPath id="...">` per phone instance so scrolling or tilted UI never crosses the bezel.
- **Number-exact visuals:** generate percentage grids, unit counts, and comparisons programmatically (e.g., an exact `10 × 10` grid with unique cell IDs)—never approximate visually.
- **Stamp / label overlap:** never stamp an angled badge directly over the center of large text inside a circular token; offset the stamp cleanly or shift the inner label.

---

## 4. Audio Design Targets

- **Voice dominance:** narration always leads (`gain ~1.05–1.10`, music ducked under voice).
- **Dynamics:** use deliberate brief silence drops before major twists, shock amounts, or final takeaways—constant wall-to-wall music flattens retention.
- **Loudness:** normalize via `ffmpeg -af loudnorm=I=-15:TP=-1.5:LRA=9 -ar 48000 -ac 2`.
- **Targets:** integrated loudness **`-14` to `-16 LUFS`**, true peak **`< -1 dBTP`**, speech correlation vs. raw master **`> 0.85`** (typically `0.98–0.995`).
- Note that some headless compositors (including HyperFrames) automatically attenuate a mix slightly if an inter-sample peak touches the delivery ceiling. Always re-verify the *final exported MP4*, not just the intermediate WAV.

---

## 5. Factual, Privacy & Geography Lock

Before rendering, verify:
- **`factual_data.json`:** every claim, number, unit, percentage, date, formula, and source URL recorded accurately. Use visible qualifiers (`Example`, `Hypothetical`, `Estimated`, `Proposed`, `Subject to conditions`) wherever applicable.
- **No sensitive/fake artifacts:** never display real personal info, working OTPs/PINs, scannable payment QR codes, or fabricated official seals/signatures.
- **`geography.json`:** always declare geography explicitly—even when no map appears (`{"mode": "none", "reason": "..."}`). When a map *is* required, use official up-to-date authoritative geometry or a clearly labeled borderless schematic, and inspect the actual rendered map frames and cover before delivery.

---

## 6. Recommended `review.json` Schema

Record honest review findings pinned to the final MP4 SHA256:

```json
{
  "reviewer": "name-or-agent",
  "verified": true,
  "facts_checked": true,
  "cover_checked": true,
  "critical_seconds": [1.5, 8.0, 24.5],
  "delivery_sha256": "<sha256-of-final-mp4>",
  "checked_sha256": "<sha256-of-final-mp4>",
  "criteria": {
    "style_and_motion": "Written findings from inspected frames and cover.",
    "factual_accuracy": "Source checks, qualifiers, and any discrepancies flagged.",
    "caption_and_audio_sync": "Cue count, overflow check, LUFS, true peak, speech correlation.",
    "map_accuracy": "Either 'No maps appear in video or cover' or specific verified map checks."
  },
  "notes": "Any minor accepted cosmetic notes, ASR ambiguities, or unperformed checks (e.g., no subjective audio listening)."
}
```
