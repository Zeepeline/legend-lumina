---
name: env-ux-critic
description: Alur kerja audit lingkungan, UX navigasi, dan environmental storytelling di Legenda Lumina langsung oleh Antigravity menggunakan audit_env_ux.gd dan tour_env_ux.gd tanpa API eksternal. Gunakan skill ini setiap kali pemilik meminta audit UX/story peta, tur screenshot, atau evaluasi tata letak lingkungan.
---

# Env & UX Critic — Legenda Lumina

Gunakan skill ini saat pemilik meminta audit UX, *wayfinding*, suasana *story*, atau review visual lingkungan pada peta-peta `godot/maps/`. Semua evaluasi dilakukan langsung oleh Antigravity tanpa API eksternal.

## Alur Kerja Standar

1. **Audit Spasial, Zona Aman & Cakupan Quest (`--headless`):**
   ```bash
   /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tests/audit_env_ux.gd
   ```
   Baca hasilnya di `godot/tests/ENV_UX_REPORT.md` (cek konflik portal-interaksi, zona aman NPC vs musuh, spawn vs air `GroundWater`, *dead-zone*, kepadatan cerita, dan cakupan `QuestDatabase`).

2. **Tur Screenshot Kamera Berbasis Alur Cerita (`opengl3`):**
   * **Mode alur cerita utama (`StoryManager` + `QuestDatabase`):**
     ```bash
     TOUR_MAP=story /Applications/Godot.app/Contents/MacOS/Godot --path godot --rendering-driver opengl3 --script res://tests/tour_env_ux.gd
     ```
   * **Mode malam hari:** tambahkan `TOUR_NIGHT=1` untuk menguji keterbacaan jalan & pencahayaan malam.
   * **Peta spesifik:** ganti `TOUR_MAP=village,kpasar` atau `TOUR_MAP=all`.
   * Output tersimpan di `/tmp/gt/tour/tour_manifest.json` beserta PNG tiap titik `spawn`, `npc`, interaksi, dan `boss`.

3. **Inspeksi Visual Prioritas oleh Antigravity:**
   * Baca `/tmp/gt/tour/tour_manifest.json` dan **prioritaskan titik yang memiliki `risk_flags`** (`enemy_near_npc`, `dense_trees`, `no_landmark`, `edge_of_map`), lalu buka screenshot PNG-nya dengan `read_file`.
   * Evaluasi setiap titik berdasarkan rubrik berikut:
     * **Wayfinding (1–5):** Apakah jalur, pintu masuk, atau tujuan pemain langsung terbaca pada frame `480×270`?
     * **Story & Atmosfer (1–5):** Apakah properti sekitar mendukung `story_context`, suasana bioma, dan alur misi?
     * **Kejelasan Visual & Penempatan (1–5):** Apakah NPC/peti/bos menonjol, aman dari musuh sekitar, dan tidak tertutup kanopi/prop?
   * Sajikan ringkasan temuan, skor, serta saran perbaikan koordinat/prop yang konkret (dan langsung terapkan ke `godot/tools/` + `.tscn` bila diminta pemilik).
