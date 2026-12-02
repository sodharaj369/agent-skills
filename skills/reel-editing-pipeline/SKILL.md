---
name: reel-editing-pipeline
category: Media & Video
description: Set up and use a vendor-neutral short-form video editing workflow for raw footage, visual style references, captions, voiceover, motion graphics, previews, and approved vertical MP4 exports (Reels, Shorts, TikTok). Use for short-form vertical videos made from recordings or a topic.
---

# Reel Editing Pipeline

Use the current workspace and preserve all original files in `raw_footage/` and `style_reference/` (never modify or delete source media; only update `style_reference/master_style_sheet.md` when managing styles). This workflow is agent- and vendor-neutral: it works with any agent that can read and write project files and run local or installed media tools. Prefer the user's existing toolchain when practical. Read [the tool contract](references/tools.md) for setup, substitutions, encoding specs, and test checks.

## Setup once

1. Create `raw_footage/`, `style_reference/`, `work/`, `export/previews/`, and `export/test/` when missing. Keep temporary intermediates inside `work/` and only clean them up after the final export is approved or when requested.
2. Detect the operating system, available tools and versions, and execution permissions across four capabilities: media editing and encoding, speech recognition, optional speech generation, and motion graphics or timeline composition. Prefer already-installed tools. Before running any install command, explain what it installs, follow the tool's official instructions, and confirm with the user. Report unavailable permissions or capabilities and continue with independent setup steps.
3. Run the setup checks in [the tool contract](references/tools.md). Write setup details (selected tools, versions, actual commands, smoke results, known limitations, and network-dependent steps) to `REEL_PIPELINE.md`, or update `README.md` only if no unrelated project README exists.

## Learn or extend a style

1. Inspect the media in `style_reference/`. For videos, use scene-change detection and contact sheets or `0.5s` frame sampling (with tighter sampling around detected cuts) so long clips stay inspectable without overloading context. Transcribe speech when present and derive sound rules from audible evidence and measurements.
2. Draft `style_reference/master_style_sheet.md` using [the style template](assets/style-template.md). Use named profiles and one actionable rule per line. Record approximate font matches, hex colors, framing and safe zones, caption placement, graphics density rules, cut cadence, transition durations, sound effects, and music relative to speech. Label estimates and unspecified properties. Use the reference for styling cues only and source separate assets for edits unless the user supplies reuse rights.
3. Show the draft and wait for approval before saving. Add or update the named profile in `style_reference/master_style_sheet.md` without overwriting other existing profiles. For image-only references, mark timing and audio properties as unspecified unless the user supplies rules.

## Edit one reel

1. Identify the requested footage (or confirm there is none for a topic-only request). For topic-only requests, draft a roughly 45-second script matching the chosen style and tone (defaulting to simple, witty, direct English unless another tone or language is requested). Present the draft script, voice choice, and edit settings for user approval before generating speech or building media.
2. Gather any missing edit preferences concisely—skip answers the user already supplied, skip speech-cleanup options (`cut silence`, `remove retakes`) when there is no spoken raw footage, and group unanswered options with sensible defaults unless the interface requires one question at a time:
   - Speech cleanup (spoken footage only): cut silence; remove retakes or mistakes
   - Style profile from `style_reference/master_style_sheet.md` (or custom)
   - Language or auto-detect (preserve spoken language in multilingual audio unless translation is requested)
   - Vertical framing for non-9:16 footage (center crop, subject/face-tracked crop, or blurred background pad)
   - Captions: off, burned-in, or burned-in plus `.srt` sidecar
   - Graphics density (`light`, `medium`, `heavy`) and background music/SFX (off or user-supplied track)
   - Workflow mode: plan first or edit directly
3. When the user chooses a plan, show source in and out points, output timestamps, framing choices, caption cues, graphics, and audio changes, then wait for approval before building. Flag uncertain retakes instead of guessing which take to remove, preserve deliberate pauses, and align transcript and caption timings to the post-cut edited timeline. (In direct-edit mode, still note any uncertain retakes alongside the preview.)
4. Build the edit using the chosen compositor and present a preview. Write a distinct low-resolution preview file under `export/previews/` (for example `export/previews/<slug>-preview.mp4`), or start the compositor's preview and share its URL/path. Inspect crop, platform safe zones, caption readability, audio sync, loudness, timing, and graphics—extracting representative preview PNG frames when image inspection is available—and apply feedback to the preview.
5. After preview approval, wait for the user's explicit render command before creating the final file. Export a uniquely named vertical `1080 × 1920` MP4 in `export/` (for example `export/<slug>.mp4`) meeting the encoding spec in [the tool contract](references/tools.md). Verify dimensions, aspect ratio, pixel format, duration, stream presence, and audio levels via media inspection, and verify visual output via extracted PNG frames or playback when available. Report the actual output path and checks performed.
