#!/usr/bin/env python3
"""Lightweight local voice-ducking audio mixer, procedural SFX helpers, and SRT writer.

Dependencies: numpy, ffmpeg (no paid APIs, no external SFX packs required).
"""

import subprocess
import wave
from pathlib import Path
import numpy as np

SR = 48000


def load_wav_mono(path: str, sr: int = SR) -> np.ndarray:
    raw = subprocess.check_output([
        "ffmpeg", "-v", "error", "-i", str(path),
        "-ac", "1", "-ar", str(sr), "-f", "f32le", "-",
    ])
    return np.frombuffer(raw, dtype=np.float32).copy()


def _band_noise(n: int, seed: int = 0, lp: float = 0.08, hp: float = 0.0) -> np.ndarray:
    rng = np.random.default_rng(seed)
    x = rng.standard_normal(n).astype(np.float32)
    y = np.zeros_like(x)
    acc = 0.0
    for i in range(n):
        acc += lp * (x[i] - acc)
        y[i] = acc
    if hp > 0:
        acc2 = 0.0
        for i in range(n):
            acc2 += hp * (y[i] - acc2)
            y[i] -= acc2
    mx = float(np.max(np.abs(y))) or 1.0
    return y / mx


def sfx_ping(freq: float = 880.0, dur: float = 0.22, sr: int = SR) -> np.ndarray:
    n = int(sr * dur)
    t = np.arange(n, dtype=np.float32) / sr
    sig = (0.7 * np.sin(2 * np.pi * freq * t) + 0.3 * np.sin(2 * np.pi * freq * 1.5 * t)) * np.exp(-t * 12.0)
    return sig * np.minimum(1.0, t / 0.005) * 0.24


def sfx_chime(f1: float = 659.25, f2: float = 987.77, dur: float = 0.34, sr: int = SR) -> np.ndarray:
    n = int(sr * dur)
    t = np.arange(n, dtype=np.float32) / sr
    h = n // 2
    s = np.zeros(n, dtype=np.float32)
    s[:h] = np.sin(2 * np.pi * f1 * t[:h]) * np.exp(-t[:h] * 12.0)
    t2 = t[h:] - t[h]
    s[h:] = np.sin(2 * np.pi * f2 * t2) * np.exp(-t2 * 9.0)
    return s * np.minimum(1.0, t / 0.008) * 0.22


def sfx_tap(sr: int = SR) -> np.ndarray:
    dur = 0.055
    n = int(sr * dur)
    t = np.arange(n, dtype=np.float32) / sr
    return (np.sin(2 * np.pi * 1100.0 * t) * 0.55 + _band_noise(n, 33, 0.35, 0.08) * 0.3) * np.exp(-t * 90.0) * 0.20


def sfx_impact(sr: int = SR) -> np.ndarray:
    dur = 0.42
    n = int(sr * dur)
    t = np.arange(n, dtype=np.float32) / sr
    f = 140.0 * np.exp(-t * 6.0) + 42.0
    sub = np.sin(2 * np.pi * np.cumsum(f) / sr) * np.exp(-t * 6.5)
    body = _band_noise(n, 17, 0.08, 0.01) * np.exp(-t * 14.0) * 0.25
    return (sub + body) * np.minimum(1.0, t / 0.008) * 0.30


class AudioMixer:
    def __init__(self, duration_sec: float, sr: int = SR):
        self.sr = sr
        self.n = int(np.ceil(duration_sec * sr))
        self.vo = np.zeros(self.n, dtype=np.float32)
        self.beds = np.zeros(self.n, dtype=np.float32)
        self.sfx = np.zeros(self.n, dtype=np.float32)

    def add_vo(self, path: str, start_sec: float = 0.0, gain: float = 1.05) -> None:
        sig = load_wav_mono(path, self.sr) * gain
        i0 = int(start_sec * self.sr)
        end = min(self.n, i0 + len(sig))
        if end > i0:
            self.vo[i0:end] += sig[:end - i0]

    def add_stem(self, sig: np.ndarray, start_sec: float = 0.0, gain: float = 1.0, duck_under_vo: bool = True) -> None:
        i0 = int(start_sec * self.sr)
        end = min(self.n, i0 + len(sig))
        if end <= i0:
            return
        chunk = sig[:end - i0].astype(np.float32) * gain
        if duck_under_vo:
            self.beds[i0:end] += chunk
        else:
            self.sfx[i0:end] += chunk

    def export_normalized(self, out_wav: str, target_lufs: float = -15.0, true_peak: float = -1.5, lra: float = 9.0) -> dict:
        # Envelope-based ducking of beds under speech
        win = int(self.sr * 0.08)
        env = np.convolve(np.abs(self.vo), np.ones(win, dtype=np.float32) / win, mode="same")
        duck = np.where(env > 0.025, 0.35, 1.0).astype(np.float32)
        duck = np.convolve(duck, np.ones(win, dtype=np.float32) / win, mode="same")

        mix = self.vo + self.beds * duck + self.sfx
        peak = float(np.max(np.abs(mix))) or 1.0
        if peak > 0.9:
            mix = mix * (0.9 / peak)

        out_path = Path(out_wav)
        raw_path = out_path.with_suffix(".raw.wav")
        pcm = np.clip(mix * 32767.0, -32767, 32767).astype(np.int16)
        with wave.open(str(raw_path), "wb") as wf:
            wf.setnchannels(1)
            wf.setsampwidth(2)
            wf.setframerate(self.sr)
            wf.writeframes(pcm.tobytes())

        subprocess.check_call([
            "ffmpeg", "-y", "-v", "error", "-i", str(raw_path),
            "-af", f"loudnorm=I={target_lufs}:TP={true_peak}:LRA={lra}",
            "-ar", str(self.sr), "-ac", "2", "-c:a", "pcm_s16le", str(out_path),
        ])
        raw_path.unlink(missing_ok=True)
        return {"pre_norm_peak": round(peak, 3), "output": str(out_path)}


def _fmt_srt_time(sec: float) -> str:
    ms = int(round(max(0.0, sec) * 1000))
    hh, ms = divmod(ms, 3_600_000)
    mm, ms = divmod(ms, 60_000)
    ss, ms = divmod(ms, 1000)
    return f"{hh:02d}:{mm:02d}:{ss:02d},{ms:03d}"


def write_srt(cues: list, out_path: str) -> None:
    lines = []
    for i, (st, en, text) in enumerate(cues, 1):
        lines.append(f"{i}\n{_fmt_srt_time(st)} --> {_fmt_srt_time(en)}\n{text}\n")
    Path(out_path).write_text("\n".join(lines), encoding="utf-8")
