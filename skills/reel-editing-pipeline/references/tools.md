# Tool contract

| Capability | Suggested default | Substitute requirement |
| --- | --- | --- |
| Media editing and encoding | FFmpeg (`ffmpeg` / `ffprobe`) | Can extract frames, detect scenes, cut and combine media, measure audio levels, encode MP4, and inspect finished outputs. |
| Speech recognition | `openai-whisper` (or `faster-whisper`) | Supports the chosen language or auto-detection and exports time-coded text (word or segment timestamps). |
| Speech generation | `edge-tts` | Produces audio in the requested language. For offline work use an installed local synthesizer or user-recorded audio. |
| Motion graphics and composition | HyperFrames (`npx hyperframes` — HTML/CSS/GSAP video compositor) | Supports a `1080 × 1920` vertical canvas, timeline layers/transitions, and preview or render. Use FFmpeg filtergraphs + ASS subtitles or another local compositor (e.g., Remotion) if it can reproduce the approved style. |

These are replaceable choices—keep the toolchain vendor-neutral and prefer tools already present in the environment. Use Python or Node only when the selected tools require them. Detect dependencies, consult current official docs, and confirm with the user before installing. Voice synthesis via `edge-tts` uses a network service; local speech recognition may require an initial model download. Record the selected tool and version for every capability.

## Final MP4 delivery spec

- **Canvas & aspect ratio:** `1080 × 1920` (`9:16`), square pixels (`SAR 1:1`), constant frame rate (30 or 60 fps).
- **Video & pixel format:** H.264 (`libx264`), `yuv420p` pixel format for reliable mobile and social-platform playback.
- **Audio:** AAC (`44.1 kHz` or `48 kHz`), stereo, verified non-silent and non-clipping (check with `volumedetect` or `ebur128`).
- **Container:** MP4 with fast-start metadata (`-movflags +faststart`).

## Setup checks

- Encode a three-second vertical synthetic test clip and inspect its duration, dimensions, and pixel format with `ffprobe`.
- Generate one line of speech with the chosen voice (if using `edge-tts`, prefer `en-US-AndrewNeural` for the check when available) and inspect its audio stream/levels.
- Transcribe the generated line or a supplied local sample and confirm the timed transcript contains the spoken phrase.
- Preview or render a three-second vertical title card with the chosen compositor; inspect its dimensions and extract a test frame to confirm the title renders cleanly.
- Save test media in `export/test/`. Mark each step `Pass`, `Fail`, or `Blocked` with the observed result.
