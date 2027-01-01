#!/usr/bin/env python3
"""Verify finished vertical MP4 specs, faststart atom order, loudness, and speech correlation.

Usage:
  python verify_mp4.py --video export/slug-final.mp4 --vo work/slug/vo/master-vo.wav
"""

import argparse
import hashlib
import json
import os
import struct
import subprocess
from pathlib import Path
import numpy as np


def atom_offsets(mp4: Path) -> tuple[int | None, int | None]:
    moov_off = mdat_off = None
    with mp4.open("rb") as f:
        pos, end = 0, mp4.stat().st_size
        while pos + 8 <= end:
            f.seek(pos)
            hdr = f.read(8)
            if len(hdr) < 8:
                break
            sz, atom = struct.unpack(">I4s", hdr)
            if sz == 1:
                sz = struct.unpack(">Q", f.read(8))[0]
            elif sz == 0:
                sz = end - pos
            if atom == b"moov":
                moov_off = pos
            elif atom == b"mdat":
                mdat_off = pos
            pos += sz
    return moov_off, mdat_off


def load_mono_16k(path: Path) -> np.ndarray:
    raw = subprocess.check_output(
        ["ffmpeg", "-v", "error", "-i", str(path), "-ac", "1", "-ar", "16000", "-f", "f32le", "-"]
    )
    return np.frombuffer(raw, dtype=np.float32)


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--video", required=True)
    ap.add_argument("--vo", default=None, help="Optional untouched master VO for sync correlation check")
    ap.add_argument("--width", type=int, default=1080)
    ap.add_argument("--height", type=int, default=1920)
    ap.add_argument("--fps", default="30/1")
    args = ap.parse_args()

    mp4 = Path(args.video)
    assert mp4.exists(), f"Missing {mp4}"
    moov_off, mdat_off = atom_offsets(mp4)

    probe = json.loads(subprocess.check_output([
        "ffprobe", "-v", "error", "-print_format", "json",
        "-show_format", "-show_streams", str(mp4),
    ], text=True))
    v = next(s for s in probe["streams"] if s["codec_type"] == "video")
    a = next(s for s in probe["streams"] if s["codec_type"] == "audio")

    vol = subprocess.check_output([
        "ffmpeg", "-hide_banner", "-i", str(mp4), "-af", "volumedetect", "-f", "null", os.devnull,
    ], stderr=subprocess.STDOUT, text=True)
    mean_db = max_db = None
    for line in vol.splitlines():
        if "mean_volume:" in line:
            mean_db = float(line.split("mean_volume:")[1].split("dB")[0].strip())
        if "max_volume:" in line:
            max_db = float(line.split("max_volume:")[1].split("dB")[0].strip())

    ebu = subprocess.check_output([
        "ffmpeg", "-hide_banner", "-i", str(mp4), "-af", "ebur128=peak=true", "-f", "null", os.devnull,
    ], stderr=subprocess.STDOUT, text=True)
    lufs = tp = None
    for line in ebu.splitlines():
        if "I:" in line and "LUFS" in line:
            try:
                lufs = float(line.split("I:")[1].split("LUFS")[0].strip())
            except ValueError:
                pass
        if "Peak:" in line and "dBFS" in line:
            try:
                tp = float(line.split("Peak:")[1].split("dBFS")[0].strip())
            except ValueError:
                pass

    corrs = []
    if args.vo:
        vo_path = Path(args.vo)
        vs, ms = load_mono_16k(vo_path), load_mono_16k(mp4)
        n = min(len(vs), len(ms))
        vs, ms = vs[:n], ms[:n]
        seg = 16000 * 10
        corrs = [
            round(float(np.corrcoef(vs[i:i+seg], ms[i:i+seg])[0, 1]), 3)
            for i in range(0, n - seg, seg)
            if np.std(vs[i:i+seg]) > 0.015
        ]

    rep = {
        "file": str(mp4),
        "size_mb": round(mp4.stat().st_size / (1024 * 1024), 2),
        "duration_s": round(float(probe["format"]["duration"]), 3),
        "width": v["width"],
        "height": v["height"],
        "codec": v["codec_name"],
        "pix_fmt": v["pix_fmt"],
        "r_frame_rate": v["r_frame_rate"],
        "nb_frames": int(v.get("nb_frames", 0)),
        "audio_codec": a["codec_name"],
        "audio_sr": int(a["sample_rate"]),
        "audio_channels": int(a["channels"]),
        "moov_offset": moov_off,
        "mdat_offset": mdat_off,
        "faststart": moov_off is not None and mdat_off is not None and moov_off < mdat_off,
        "mean_volume_db": mean_db,
        "max_volume_db": max_db,
        "integrated_lufs": lufs,
        "true_peak_dbfs": tp,
        "min_speech_corr": min(corrs) if corrs else None,
        "avg_speech_corr": round(sum(corrs) / len(corrs), 3) if corrs else None,
        "video_sha256": hashlib.sha256(mp4.read_bytes()).hexdigest(),
    }
    print(json.dumps(rep, indent=2))

    assert rep["faststart"], "MP4 missing faststart (moov must precede mdat)"
    assert rep["width"] == args.width and rep["height"] == args.height, "Unexpected dimensions"
    assert rep["pix_fmt"] == "yuv420p" and rep["codec"] == "h264", "Unexpected video codec/pix_fmt"
    assert rep["r_frame_rate"] == args.fps, f"Expected fps {args.fps}, got {rep['r_frame_rate']}"
    assert rep["audio_codec"] == "aac" and rep["audio_sr"] == 48000, "Unexpected audio format"
    assert max_db is not None and max_db <= -0.5, f"Peak too hot: {max_db} dB"
    if args.vo:
        assert rep["min_speech_corr"] is not None and rep["min_speech_corr"] > 0.85, "Low speech sync correlation"
    print("VERIFY_PASS")


if __name__ == "__main__":
    main()
