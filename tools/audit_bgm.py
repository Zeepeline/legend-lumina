#!/usr/bin/env python3
"""Audit kelengkapan, durasi, loudness (dBFS), jeda hening, dan loop=true untuk BGM Legenda Lumina.

Pemakaian:
  python3 tools/audit_bgm.py                    # laporan status & kualitas semua BGM
  python3 tools/audit_bgm.py --fix-import-loop  # pastikan semua .mp3.import memakai loop=true
  python3 tools/audit_bgm.py --run-import       # jalankan Godot --import --quit lalu aktifkan loop=true
"""

from __future__ import annotations

import argparse
import math
import re
import shutil
import struct
import subprocess
import sys
import tempfile
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MUSIC_DIR = ROOT / "godot" / "assets" / "audio" / "music"
GODOT_DIR = ROOT / "godot"
GODOT_BIN = Path("/Applications/Godot.app/Contents/MacOS/Godot")

EXPECTED_TRACKS: list[tuple[str, str]] = [
    ("bgm_title.mp3", "Layar Judul"),
    ("bgm_village.mp3", "Desa Lumina"),
    ("bgm_indoor.mp3", "Interior Hangat (home/inn/elderhome/linahome/kinn/clinic_kitchen)"),
    ("bgm_meadow.mp3", "Padang Angin & Jalan Raya Lama"),
    ("bgm_forest.mp3", "Hutan Lumina & Jalur Sungai Senja"),
    ("bgm_deepwood.mp3", "Hutan Dalam & Gua Batu"),
    ("bgm_swamp.mp3", "Rawa Senja"),
    ("bgm_snow.mp3", "Puncak Beku"),
    ("bgm_lake_temple.mp3", "Danau Cermin, Kuil & Katedral"),
    ("bgm_city.mp3", "Kota Lumina & Garnisun (kgate/kpasar/kpermukiman/kbawah/garnisun_hall)"),
    ("bgm_academy.mp3", "Akademi Sihir, Arsip & Balai Dewan"),
    ("bgm_battle.mp3", "Arena Latihan & Arena Tempur"),
    ("bgm_boss.mp3", "Pertarungan Boss"),
]


def probe_afinfo(path: Path) -> dict[str, float | int]:
    info: dict[str, float | int] = {"size_kb": round(path.stat().st_size / 1024, 1)}
    afinfo = shutil.which("afinfo")
    if not afinfo:
        return info
    proc = subprocess.run([afinfo, str(path)], capture_output=True, text=True, check=False)
    if proc.returncode != 0:
        return info
    out = proc.stdout
    if m := re.search(r"estimated duration:\s*([0-9.]+)\s*sec", out):
        info["duration_s"] = round(float(m.group(1)), 2)
    if m := re.search(r"([0-9]+)\s*Hz", out):
        info["sample_rate"] = int(m.group(1))
    if m := re.search(r",\s*([0-9]+)\s*ch,", out):
        info["channels"] = int(m.group(1))
    if m := re.search(r"bit rate:\s*([0-9]+)\s*bits per second", out):
        info["bitrate_kbps"] = round(int(m.group(1)) / 1000)
    return info


def analyze_waveform(path: Path) -> dict[str, float]:
    """Decode ke WAV mono 11025 Hz via afconvert macOS untuk cek RMS dBFS, peak, dan hening awal/akhir."""
    afconvert = shutil.which("afconvert")
    if not afconvert:
        return {}
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tmp:
        wav_path = Path(tmp.name)
    try:
        proc = subprocess.run(
            [afconvert, "-f", "WAVE", "-d", "LEI16@11025", "-c", "1", str(path), str(wav_path)],
            capture_output=True,
            text=True,
            check=False,
        )
        if proc.returncode != 0 or not wav_path.is_file():
            return {}
        with wave.open(str(wav_path), "rb") as wf:
            sr = wf.getframerate()
            n_frames = wf.getnframes()
            raw = wf.readframes(n_frames)
        if n_frames == 0:
            return {}
        samples = struct.unpack(f"<{n_frames}h", raw)
        peak = max(abs(s) for s in samples)
        sum_sq = sum(s * s for s in samples)
        rms = math.sqrt(sum_sq / n_frames)
        rms_db = 20.0 * math.log10(max(rms, 1e-9) / 32768.0)
        peak_db = 20.0 * math.log10(max(peak, 1e-9) / 32768.0)

        # Hitung jeda hening (di bawah -45 dBFS ≈ amplitudo 185) di awal & akhir per blok 50 ms
        block = max(1, sr // 20)
        thresh = 185
        lead_blocks = 0
        for start in range(0, n_frames, block):
            chunk = samples[start : start + block]
            if max(abs(x) for x in chunk) > thresh:
                break
            lead_blocks += 1

        trail_blocks = 0
        for end in range(n_frames, 0, -block):
            chunk = samples[max(0, end - block) : end]
            if max(abs(x) for x in chunk) > thresh:
                break
            trail_blocks += 1

        return {
            "rms_db": round(rms_db, 1),
            "peak_db": round(peak_db, 1),
            "lead_silence_s": round(lead_blocks * 0.05, 2),
            "trail_silence_s": round(trail_blocks * 0.05, 2),
        }
    finally:
        wav_path.unlink(missing_ok=True)


def check_or_fix_import_loop(mp3_path: Path, fix: bool) -> str:
    imp_path = mp3_path.with_name(mp3_path.name + ".import")
    if not imp_path.is_file():
        return "BELUM IMPORT"
    text = imp_path.read_text(encoding="utf-8")
    if "loop=true" in text:
        return "loop=true"
    if fix:
        if "loop=false" in text:
            updated = text.replace("loop=false", "loop=true", 1)
        else:
            updated = text.rstrip() + "\nloop=true\n"
        imp_path.write_text(updated, encoding="utf-8")
        return "DIPERBAIKI->loop=true"
    return "loop=false (!)"


def run_godot_import() -> int:
    if not GODOT_BIN.is_file():
        print(f"[ERR] Godot binary tidak ditemukan di {GODOT_BIN}", file=sys.stderr)
        return 1
    print("Menjalankan Godot headless --import --quit ...")
    proc = subprocess.run(
        [str(GODOT_BIN), "--headless", "--path", str(GODOT_DIR), "--import", "--quit"],
        check=False,
    )
    return proc.returncode


def main() -> int:
    parser = argparse.ArgumentParser(description="Audit BGM MP3 Legenda Lumina")
    parser.add_argument("--fix-import-loop", action="store_true", help="Ubah loop=false menjadi loop=true di .mp3.import")
    parser.add_argument("--run-import", action="store_true", help="Jalankan Godot --import --quit lalu aktifkan loop=true")
    args = parser.parse_args()

    if args.run_import:
        rc = run_godot_import()
        if rc != 0:
            return rc
        args.fix_import_loop = True

    present = 0
    rms_values: list[tuple[str, float]] = []
    warnings: list[str] = []

    print(f"Folder BGM: {MUSIC_DIR}\n")
    print(f"{'File':<20} {'Status':<8} {'Durasi':>7} {'RMS':>7} {'Peak':>7} {'Hening(A/B)':>12} {'Import':<18} Wilayah")
    print("-" * 116)

    for fname, region in EXPECTED_TRACKS:
        fpath = MUSIC_DIR / fname
        if not fpath.is_file():
            print(f"{fname:<20} {'BELUM':<8} {'-':>7} {'-':>7} {'-':>7} {'-':>12} {'-':<18} {region}")
            continue

        present += 1
        info = probe_afinfo(fpath)
        wf = analyze_waveform(fpath)
        imp_status = check_or_fix_import_loop(fpath, fix=args.fix_import_loop)

        dur_str = f"{info.get('duration_s', 0):.1f}s" if "duration_s" in info else "-"
        rms_val = wf.get("rms_db")
        peak_val = wf.get("peak_db")
        rms_str = f"{rms_val:.1f}dB" if rms_val is not None else "-"
        peak_str = f"{peak_val:.1f}dB" if peak_val is not None else "-"
        sil_str = (
            f"{wf['lead_silence_s']:.2f}/{wf['trail_silence_s']:.2f}s"
            if "lead_silence_s" in wf
            else "-"
        )

        print(f"{fname:<20} {'ADA':<8} {dur_str:>7} {rms_str:>7} {peak_str:>7} {sil_str:>12} {imp_status:<18} {region}")

        if rms_val is not None:
            rms_values.append((fname, rms_val))
        if wf.get("lead_silence_s", 0.0) >= 1.0:
            warnings.append(f"{fname}: hening awal {wf['lead_silence_s']:.2f}s (sebaiknya dipangkas agar masuk langsung)")
        if wf.get("trail_silence_s", 0.0) >= 1.5:
            warnings.append(f"{fname}: hening akhir {wf['trail_silence_s']:.2f}s (loop akan terasa jeda)")
        if info.get("duration_s", 999) < 25.0:
            warnings.append(f"{fname}: durasi singkat ({info.get('duration_s')}s), cek apakah terpotong")
        if imp_status in ("BELUM IMPORT", "loop=false (!)"):
            warnings.append(f"{fname}: status import '{imp_status}' — jalankan dengan --run-import")

    print("-" * 116)
    print(f"Ringkasan: {present}/{len(EXPECTED_TRACKS)} trek tersedia.")

    if len(rms_values) >= 2:
        avg_rms = sum(v for _, v in rms_values) / len(rms_values)
        spread = max(v for _, v in rms_values) - min(v for _, v in rms_values)
        print(f"Rata-rata loudness: {avg_rms:.1f} dBFS (selisih maks-min: {spread:.1f} dB).")
        for fn, val in rms_values:
            if abs(val - avg_rms) > 4.0:
                warnings.append(f"{fn}: loudness {val:.1f} dBFS jauh dari rata-rata ({avg_rms:.1f} dBFS)")

    if warnings:
        print("\nCatatan audit:")
        for w in warnings:
            print(f"  - {w}")
    else:
        print("\nTidak ada masalah loudness/hening/loop pada trek yang tersedia.")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
