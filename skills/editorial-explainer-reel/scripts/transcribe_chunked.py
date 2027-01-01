#!/usr/bin/env python3
"""Chunked local faster-whisper transcriber with automatic skipped-gap flagging.

Usage:
  python transcribe_chunked.py --audio master-vo.wav --out transcript_words.json \
      --lang en --chunk-sec 34 --model small --beam-size 1
"""

import argparse
import json
import subprocess
import time
from pathlib import Path
from faster_whisper import WhisperModel


def probe_duration(path: Path) -> float:
    out = subprocess.check_output(
        ["ffprobe", "-v", "error", "-show_entries", "format=duration",
         "-of", "default=noprint_wrappers=1:nokey=1", str(path)],
        text=True,
    )
    return float(out.strip())


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--audio", required=True, help="Input voiceover file")
    ap.add_argument("--out", required=True, help="Output JSON path")
    ap.add_argument("--model", default="small", help="Whisper model size")
    ap.add_argument("--device", default="cpu")
    ap.add_argument("--compute-type", default="int8")
    ap.add_argument("--lang", default=None, help="ISO language code, or omit/'auto' to detect")
    ap.add_argument("--chunk-sec", type=float, default=34.0)
    ap.add_argument("--beam-size", type=int, default=1)
    ap.add_argument("--gap-threshold", type=float, default=3.0)
    args = ap.parse_args()

    vo = Path(args.audio)
    out = Path(args.out)
    tmp_dir = out.parent / "_chunks"
    tmp_dir.mkdir(parents=True, exist_ok=True)
    lang = None if not args.lang or args.lang == "auto" else args.lang

    total = probe_duration(vo)
    model = WhisperModel(args.model, device=args.device, compute_type=args.compute_type)

    all_segs = []
    all_words = []
    t = 0.0
    idx = 0
    while t < total:
        dur = min(args.chunk_sec, total - t)
        wav = tmp_dir / f"chunk_{idx:02d}.wav"
        subprocess.check_call([
            "ffmpeg", "-y", "-v", "error", "-ss", f"{t:.2f}", "-t", f"{dur:.2f}",
            "-i", str(vo), "-ar", "16000", "-ac", "1", str(wav),
        ])
        t0 = time.time()
        segs, _ = model.transcribe(
            str(wav),
            language=lang,
            word_timestamps=True,
            vad_filter=False,
            condition_on_previous_text=False,
            beam_size=args.beam_size,
        )
        print(f"=== CHUNK {idx} [{t:.2f} -> {t+dur:.2f}] ({time.time()-t0:.1f}s) ===", flush=True)
        for s in segs:
            st, en = round(t + s.start, 2), round(t + s.end, 2)
            txt = s.text.strip()
            print(f"  [{st:6.2f} - {en:6.2f}] {txt}", flush=True)
            ws = []
            if s.words:
                for w in s.words:
                    wo = {"w": w.word.strip(), "s": round(t + w.start, 2), "e": round(t + w.end, 2)}
                    ws.append(wo)
                    all_words.append(wo)
            all_segs.append({"s": st, "e": en, "text": txt, "words": ws})
        t += dur
        idx += 1

    # Flag potential skipped spans for targeted higher-beam re-transcription
    gaps = []
    prev_end = 0.0
    for s in all_segs:
        if s["s"] - prev_end > args.gap_threshold:
            gaps.append({"start": round(prev_end, 2), "end": s["s"], "duration": round(s["s"] - prev_end, 2)})
        prev_end = max(prev_end, s["e"])
    if total - prev_end > args.gap_threshold:
        gaps.append({"start": round(prev_end, 2), "end": round(total, 2), "duration": round(total - prev_end, 2)})

    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(
        json.dumps({"duration": total, "segments": all_segs, "words": all_words, "flagged_gaps": gaps},
                   ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(f"DONE words={len(all_words)} segs={len(all_segs)} flagged_gaps={len(gaps)}", flush=True)
    for g in gaps:
        print(f"  GAP WARNING: {g['start']:.2f}s -> {g['end']:.2f}s ({g['duration']:.2f}s) — consider re-slicing", flush=True)


if __name__ == "__main__":
    main()
