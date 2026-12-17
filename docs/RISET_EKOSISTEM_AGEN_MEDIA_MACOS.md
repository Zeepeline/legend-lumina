# Playbook Teknis Pilar 5 — Ekosistem AI Media, Otomasi macOS, & Pipeline MCP 100% Kompatibel Kuota Antigravity

> **Dokumen Referensi Arsitektur & Operasional (`Siklus 13A–30B` — Utas `c6c40f8d`)**  
> Cetak biru teknis untuk mengadopsi pola terbaik studio media AI multi-tahap (`wide-trace/open-higgsfield`) dan orkestrasi agen desktop/multi-cabang (`walidboulanouar/freefall`, `OpenAI Skydive`, `Codex + Dots`) ke dalam ekosistem pengembangan **Legenda Lumina (Godot 4.7.2)** di Apple Silicon secara **100% kompatibel kuota Antigravity (`agy`)**, **0 biaya API eksternal tambahan**, dan **100% patuh aturan `AGENTS.md`**.
>
> **Baseline Produksi Terverifikasi (`Siklus 13A–30B`):**
> - **Biner Rilis `.pck` Headless (`Siklus 26C`):** **`111,35 MB`** (**`116.759.996` byte**, **`14.945` entri**, pemangkasan kumulatif **`-24,33 MB`** dari `135,68 MB`, **`0` byte aset editor/orphan bocor** melalui eksklusi aset editor-only `addons/` & penghapusan 4 PNG pohon statis pra-sheet orphan).
> - **Skala Produksi Aset, `18` Shader Runtime GLES3 `highp`, Multi-Rasio `expand` Dunia, & Zero-Alloc Runtime (`Siklus 26B–30B`):** **`109` pohon bioma V3 aktif lintas `14` scene `.tscn`** (`15–17` warna tajam, `0` blur, grounding `_sheet_bottom_pad_px = 2,0 px`) + **18 shader runtime GLES3 `highp` & `mod(TIME)`** (`14` shader dunia/atmosfer termasuk `continent_ground_biome` timur benua `> 48.400 px` & `atmosphere_grade`/`sunbeam_overlay` `viewport_size` + **4 shader tempur & karakter V2**: `combat_sprite.gdshader` anti-overflow `Inf`/`NaN` FP16 pasca-`49,6 menit`, `modular_recolor_v2.gdshader` `80` NPC + Arka V2, `swim_water_clip.gdshader`, `rig_limb_outline.gdshader`; `0` `SHADER ERROR`) + **pendar lentera malam `7/7` armada penuh** (`5` gerobak `HorseCart` `CartLantern` + `2` perahu `BoatActor` anti-racun `NaN` + `2` `BoatRescueBeacon_*` + `ShopSignRig` + `DockBoatRig` `swamp` via singleton `NightLightFx` `0` `PointLight2D`, `LanternWick` Mode Hemat, `112/112` lulus) + **zona aman niaga `OpenWorldMobSpawner`** (`10` Pos `240 px`, `6` Toko `220 px`, `2` Suar `220 px`, Mode Hemat `-30%` `10 → 7`) & clearance 3 mikro-POI polilin `HorseCart` (`45/45` lulus) + **sinergi hasil sampingan tambang `MiningNode`** (`fine_sand` `55%` / `pebble_shard` `45%`, `35/35` `ITEM_SOURCE_HINTS <= 46` kar, `104/104` lulus) + **Hari Pasar meja `dual` `resolve_dual_station_mode()`** (`18:00–20:00` kudapan & tutup lentera `04:30`) + `prune_old_flags(gs)` 365-hari di `MarketFestivalDatabase`/`DistrictLifeDatabase` & sanitasi `\u2013`/`\u2014` `ContinentGeography` (`64/64` lulus) + **multi-rasio Android `expand` dunia** (`ContinentBiomeFx.get_wrap_box_size()` `920×460`/`760×580`, `AtmosphereController` `viewport_size`, `ContinentTerrain._flora_in_view` `Rect2 + 160 px`, `47/47` lulus) + **zero-alloc hot-path ramah M1 `8 GB` & Android** (`CoastalShore` SoA `-11.200 Dict/dtk` + Mode Hemat `5 FPS`, `NpcWorkActionFx` `-3.600 Dict/mnt` & `-3.600 redraw/mnt` + `_EmissiveWorkOverlay`, `WeatherOverlay` `MAX_SPLASHES = 44` `-13.800 Dict/mnt`, `FoliageRustleSystem` `48` partikel, `BiomeForageNode` SoA, `DryDayVignette` `15 Hz`, `RainPuddles`, `Wildfire`, `QuadRig` `_rig_json_cache`, `HomesteadController` `remove_child` pra-`queue_free` + static shader dedup, `WoodLogPile`/`DestructibleProp` guard `"Dummy"`, & unscaled `SceneService._fade_to`), serta `29` barter regional & makro **365 hari `O(1)` (`8` kunci)** lintas `21` wilayah luar & `13` interior.
> - **Orkestrasi Swarm Aktif:** **3 akun Antigravity aktif** (`Zeepline 3`, `Amazon P`, `Supri Agung 5` pada `Gemini 4 Carbon High`) berkoordinasi lewat protokol 4-tahap **Cross-Swarm Lock Handshake `docs/AGENT_REVIEW.md`** di dalam anggaran memori MacBook Pro Apple M1 `8 GB`.

---

## §1. Bedah Arsitektur `open-higgsfield`, `freefall`, & `Skydive vs Codex + Dots`

Eksplorasi awal Pilar 5 (Runs 1–16) membedah tiga gelombang kakas AI modern: studio generasi media terpadu, agen pengendali GUI macOS, dan orkestrasi swarm multi-agen asinkron. Tabel dan analisis berikut memisahkan **arsitektur inti**, **pola rekayasa positif yang layak diadopsi**, serta **alasan teknis & finansial mengapa ketergantungan langsungnya ditolak** di *Legenda Lumina*.

### 1.1 Ikhtisar Perbandingan Arsitektur Eksternal

| Kakas / Ekosistem | Arsitektur & Fungsi Inti | Ketergantungan Bawaan | Status Adopsi di *Legenda Lumina* |
| :--- | :--- | :--- | :--- |
| **`wide-trace/open-higgsfield`** | Antarmuka web studio produksi media AI (Next.js/TypeScript) dengan satu *prompt bar* terpusat, galeri riwayat lokal, dan orkestrasi multi-tahap (*storyboard*, *multi-angle shots*, *character consistency anchors*, *inpainting*, *lipsync*) lintas puluhan model (Flux, Kling, Wan, LTX, MiniMax, Veo). | **API Berbayar Eksternal:** UI bersifat *open-source*, namun inferensi default menembak `api.higgsfield.ai` (`HF_API_BASE_URL`) atau penyedia *serverless GPU* berbayar (`fal.ai`, `Replicate`, `OpenAI`). | **Pola alur diadopsi; kakas ditolak.** Digantikan oleh pipeline `bake_modular_layers_v2.gd` + `image-generator` (Nano Banana) + Aseprite CLI Lua + `StoryManager` + `lyria-music` MCP. |
| **`walidboulanouar/freefall`** | Agen kontrol desktop macOS *open-source* (MIT, Swift + Python, macOS 14+ Apple Silicon) bergaya *"talk, it clicks"*. Memakai arsitektur *Two-Brain* (tata bahasa/gerbang keamanan Swift lokal + perencana LLM), mode latar belakang tanpa membajak kursor utama, tombol darurat `Esc × 2`, dan eksposur server MCP. | **Kunci API / Sesi Non-AGY:** Di `src/freefall/accounts.py`, jembatan akun bawaan hanya mendukung sesi ChatGPT (`codex login`), API key berbayar (`GEMINI_API_KEY`, OpenAI, Anthropic), atau Ollama lokal—**tanpa jalur OAuth/ACP kuota Antigravity (`agy`)**. | **Pola isolasi & keamanan diadopsi; app dihapus (Run 14–16).** Digantikan oleh probe `--headless` Godot 4.7.2, Aseprite MCP, dan (bila kelak dibutuhkan untuk app non-Godot) *dumb peripheral* MCP murni di bawah kendali otak AGY. |
| **`OpenAI Skydive`** | Agen *computer-use* sinkron *real-time* di aplikasi desktop ChatGPT macOS. Mengalirkan tangkapan layar hidup (`ScreenCaptureKit` + `VideoToolbox`) ke model multimodal untuk menganotasi layar dan mengklik lintas aplikasi saat pengguna menonton. | **Langganan Ekosistem OpenAI:** Menguras kuota interaktif ChatGPT/Codex secara kontinu selama *screen streaming* aktif dan menuntut jendela GUI terbuka di layar utama. | **Ditolak untuk QA rutin.** Bertentangan langsung dengan `AGENTS.md` Aturan #8 (*dilarang live window tanpa izin eksplisit pemilik*) dan jauh lebih lambat dibanding probe GDScript headless. |
| **`OpenAI Codex + Dots`** | Orkestrasi multi-agen dua lapis: **Dots** berjalan sebagai agen *always-on* asinkron di VM cloud terpisah (memiliki memori persisten, sistem berkas, & penjadwal *cron*), lalu mendelegasikan rekayasa kode paralel ke **Codex** cloud untuk membangun fitur & PR. | **Cloud VM & Kuota OpenAI:** Bergantung pada infrastruktur sandbox cloud eksternal yang tidak memiliki akses langsung ke Aseprite lokal, biner Godot 4.7.2 Mac, maupun server MCP lokal proyek. | **Pola pembagian peran diadopsi penuh secara lokal.** Diterjemahkan menjadi **T3 Code Multi-Account Antigravity Swarm** (`.agents/skills/orchestra/SKILL.md`) dengan kunci berkas `docs/AGENT_REVIEW.md`. |

### 1.2 Empat Pola Positif yang Diadopsi ke Pipeline Internal

1. **Jangkar Konsistensi Karakter Multi-Sudut (*Single-Source Character Anchor* dari `open-higgsfield`):**  
   Alih-alih meminta AI menggambar ulang tokoh dari nol di setiap adegan (yang selalu memicu *style drift* pada wajah, proporsi senjata, dan jumlah piksel), konsistensi dikunci pada **satu sumber geometri & palet kanonik**—yakni mesh 3D modular beroklusi Z-buffer (`godot/tools/bake_modular_layers_v2.gd`) yang merender 8 arah secara matematis ke 7 slot warna kanonik (`CANON_PAL`).
2. **Pipeline Bertahap *Concept-to-Locked-Asset* (*Staged Production* dari `open-higgsfield`):**  
   Memisahkan tahap **eksplorasi siluet/konsep** (`image-generator` Nano Banana di folder referensi `refs/`) dari tahap **penguncian piksel produksi** (kuantisasi *majority-vote* 3×3 + penguncian ramp warna diskrit `9–17` warna + penegakan *outline* `1 px` melalui Aseprite CLI Lua & Aseprite MCP).
3. **Pemisahan *Reasoning Brain* vs *Dumb Peripheral* (`freefall` MCP Pattern):**  
   Kakas otomasi lokal tidak boleh menyimpan atau menagih kunci API LLM sendiri. Seluruh penalaran, perencanaan kode, dan inspeksi multimodal wajib berada di **sesi Antigravity (`agy`) di T3 Code**, sementara kakas lokal (Godot CLI, Aseprite CLI/MCP, MCP narasi, `osascript`) bekerja murni sebagai eksekutor deterministik bebas biaya API.
4. **Koordinasi Swarm Multi-Cabang Bebas Konflik (`Dots + Codex` Pattern):**  
   Satu utas **Koordinator** memegang rencana arsitektur, kontrak antarmuka, dan integrasi akhir, sementara pekerja paralel bekerja pada irisan berkas yang dikunci eksplisit di papan `docs/AGENT_REVIEW.md` (atau `isolation: "worktree"` pada `delegate_task`) dan dibangunkan secara reaktif (*reactive wakeup*, 0 *polling*).

### 1.3 Mengapa Ketergantungan API Eksternal (`fal.ai` / `Replicate` / `OpenAI API`) Dihindari Mutlak

- **Nol Pembengkakan Biaya & Nol Kebocoran Kredensial:** Pemilik telah mengalokasikan kuota multi-akun **Antigravity (`agy`)** di T3 Code. Menambah tagihan *pay-per-generation* (`fal.ai`, `Replicate`, `api.higgsfield.ai`, atau token `OPENAI_API_KEY`) menciptakan biaya ganda yang tidak perlu serta risiko pengelolaan `.env` rahasia di ruang kerja multi-agen.
- **Ketidakcocokan Output Difusi Mentah dengan Estetika Pixel-Art `480×270`:** Model gambar/video komersial di balik `open-higgsfield` menghasilkan citra *anti-aliased* dengan ribuan gradasi warna, piksel non-persegi (*mixels*), dan latar belakang bocor. Memasukkan hasil mentah atau *downscale* bilinear ke Godot (`GL Compatibility`, resolusi dasar `480×270`, filter `Nearest`) merusak tajamnya pakem **proyeksi ortogonal 50°** dan langsung gagal pada audit `analyze_colors` (`AGENTS.md` Aturan #0 & #10).
- **Determinisme & Reprodusibilitas 100% Offline:** Skrip GDScript baker (`bake_modular_layers_v2.gd`) dan Aseprite Lua (`tools/art/**/*.lua`) menghasilkan keluaran bit-demi-bit yang dapat direproduksi kapan saja di Mac lokal tanpa bergantung pada antrean GPU cloud pihak ketiga atau perubahan bobot model eksternal.

---

## §2. Hasil Audit Nyata Mesin Pengembangan Lokal

Seluruh data di bawah ini diperoleh dari pemeriksaan **100% baca-saja non-GUI** (`sysctl`, `sw_vers`, `system_profiler`, `df`, `--version`, `which`, `ls`) pada mesin pengembangan pemilik pada `2026-12-16`.

### 2.1 Spesifikasi Perangkat Keras & Sistem Operasi

| Parameter Perangkat | Nilai Faktual Terukur | Implikasi Teknis Langsung |
| :--- | :--- | :--- |
| **Model & Arsitektur** | **MacBook Pro** (`aarch64-apple-darwin`) | Eksekusi native ARM64 Apple Silicon untuk Godot, Aseprite, Node, Bun, & `uv`. |
| **SoC / Chip** | **Apple M1** (`8` Core CPU: `4` Performance + `4` Efficiency) | Sangat cepat untuk kompilasi skrip, *headless probe* Godot, dan rasterisasi Z-buffer 3D-ke-2D CPU/Metal. |
| **GPU & Grafis** | **Apple M1 GPU (`8` Core)** — Dukungan **`Metal 4`** | Mendukung akselerasi perangkat keras Media Engine (H.264/HEVC via `AVFoundation` / `VideoToolbox`). |
| **Memori Terpadu (RAM)** | **`8 GB` Unified Memory** (`8.589.934.592` byte, SVM aktif) | **Batas arsitektur paling kritis** (lihat analisis anggaran RAM di §2.2). |
| **Kapasitas SSD (`/`)** | Volume `460 GiB`, tersedia bebas **`~173 GiB`** (`7%` volume root terpakai) | Lega untuk aset `.aseprite`/`.png`, build `.apk`/`.app`, dan arsip lore lokal; namun tidak bijak dihamburkan untuk `70–150 GB` checkpoint video DiT raksasa. |
| **Sistem Operasi** | **macOS `26.6.2`** (Build `25G83`) | Mendukung penuh `ScreenCaptureKit`, `AVFoundation` (`avconvert`), `CoreAudio` (`afconvert`), & `osascript`. |

### 2.2 Analisis Realistis Kapasitas Inferensi MLX vs Baking Lokal pada Apple M1 `8 GB`

Temuan bahwa mesin pengembangan ini memiliki **`8 GB` Unified Memory** (dibagi bersama antara CPU, GPU, macOS WindowServer, T3 Code IDE, dan proses server MCP) menentukan batas tegas antara beban yang **wajib dijalankan lokal** dan beban yang **pantang dijalankan lokal**:

1. **Anggaran Memori Bebas Nyata (`~2,5 – 3,5 GB`):**  
   Dalam sesi kerja normal ketika macOS, T3 Code, dan server MCP stdio aktif, konsumsi memori dasar berada di kisaran `4,2 – 5,5 GB`. Headroom aman sebelum macOS jatuh ke zona *yellow/red memory pressure* dan *SSD swap thrashing* hanyalah **`~2,5 – 3,5 GB`**.
2. **Mengapa `ltx-video-mac` / Video Diffusion Besar TIDAK Layak Dijalankan di Mesin Ini:**  
   Fondasi video difusi modern berbasis MLX (seperti `LTX-2 / LTX-2.5` 22B termasuk encoder teks & *spatial upscaler*) membutuhkan **`~10–12 GB`** bobot statis bahkan pada kuantisasi `4-bit (q4)` dan mensyaratkan **minimum `16–24 GB` Unified Memory** (serta `32 GB+` untuk `q8`) untuk menampung lonjakan tensor aktivasi saat *denoising*. Memaksakan inferensi `ltx-video` lokal di M1 `8 GB` akan membekukan T3 Code atau memicu terminasi OOM.
3. **Beban Lokal yang SANGAT OPTIMAL di M1 `8 GB`:**
   - **Baking 3D-ke-Pixel V2 Godot (`bake_modular_layers_v2.gd` `--headless`):** Jejak RAM hanya `~180–350 MB`, selesai dalam hitungan detik tanpa GPU eksternal.
   - **Batch Aseprite CLI Lua (`aseprite -b --script`):** Jejak RAM `< 120 MB`, kuantisasi ribuan piksel dalam `< 2 detik`.
   - **Koreografi Cutscene In-Engine (`StoryManager`) + Hardware Encoder M1 (`avconvert`):** Merender langsung adegan `480×270` tajam dengan `< 300 MB` RAM dan mengompresi video melalui *dedicated Media Engine* Apple M1 tanpa membebani RAM dengan model difusi.
   - **Anggaran Konkurensi Swarm Lintas 3 Akun Aktif (`Zeepline 3`, `Amazon P`, `Supri Agung 5`):** Membatasi paralelisme di `3–4` pekerja agen aktif serentak (dengan maksimum `1–2` proses `--headless` Godot ~`180–350 MB` atau `1` proses `aseprite -b` `< 120 MB` pada detik yang sama) menjaga puncak beban tambahan swarm tetap `< 1,2 GB` di dalam headroom `~2,5 – 3,5 GB` (`0` *memory pressure*, `0` *swap thrashing*).
   - **Batas Maksimum MLX Lokal (Bila Kelak Diinginkan Pemilik):** Hanya model mikro terkuantisasi `4-bit` berukuran **`≤ 1,5B–3B` parameter** (jejak RAM `< 1,8 GB`), dan hanya dijalankan secara sekuensial ketika tidak ada swarm paralel berat. Untuk generasi gambar konsep & BGM berkualitas tinggi, offload ke **`image-generator` (Nano Banana)** dan **`lyria-music` MCP** memberikan hasil jauh lebih baik dengan **`0 MB` beban VRAM lokal** dan **`0` biaya di luar ekosistem aktif**.

### 2.3 Inventaris Biner Kreatif, Runtime, & Otomasi macOS di Mesin Ini

| Kategori | Kakas / Biner | Lokasi Aktual | Status & Versi Terukur | Peran Resmi dalam Pipeline *Legenda Lumina* |
| :--- | :--- | :--- | :--- | :--- |
| **Game Engine** | **Godot Engine** | `/Applications/Godot.app/Contents/MacOS/Godot` | **Terpasang** — `4.7.2.stable.official.ed1daf0bf` | Eksekusi `--headless` untuk `--import`, `--check-only`, baker 3D-ke-2D V2, generator peta, & probe layout UI `480×270`. |
| **Pixel Art Studio** | **Aseprite** | `/Applications/Aseprite.app/Contents/MacOS/aseprite` (& `/opt/homebrew/bin/aseprite`) | **Terpasang** — `Aseprite 1.x-dev` | Backend utama Aseprite MCP & eksekutor batch skrip Lua (`-b --script tools/art/**/*.lua`). |
| **Prototipe Narasi** | **Twine** | `/Applications/Twine.app` | **Terpasang** — `2.12.1` | Prototyping visual pohon percabangan cerita lokal & ekspor HTML Twine. |
| **DCC 3D Eksternal** | **Blender** | `/Applications/Blender.app` | **Tidak Terpasang** | **Tidak diperlukan**—seluruh mesh pakaian/senjata V2 dibangun prosedural via GDScript `V2ItemMesh` (`v2_item_mesh.gd`). |
| **Runtime JS / MCP** | **Node.js / npx / Bun** | `/opt/homebrew/bin/node`, `/opt/homebrew/bin/npx`, `~/.bun/bin/bun` | **Terpasang** — Node `v25.9.0`, npx `11.12.1`, Bun `1.3.13` | Menjalankan server MCP berbasis Node/TS dan skrip tool JS eksisting (mis. `tools/export_continent_design.mjs`). |
| **Runtime Python** | **Python 3 & `uv`** | `~/.local/pipx/venvs/pip/bin/python3`, `~/.local/bin/uv` | **Terpasang** — Python `3.13.4`, `uv 0.11.14` | Menjalankan server MCP lokal di `.mcp_tools/` & skrip rig legacy eksisting. **DILARANG membuat `.py` baru (`AGENTS.md` #9)!** |
| **Manajer Paket** | **Homebrew & GitHub CLI** | `/opt/homebrew/bin/brew`, `/opt/homebrew/bin/gh` | **Terpasang** — Homebrew `7.0.21` | Manajemen paket sistem oleh pemilik (agen pantang menginstal paket tanpa perintah eksplisit). |
| **Transkode Video/Audio Native** | **`avconvert` & `afconvert`** | `/usr/bin/avconvert`, `/usr/bin/afconvert` | **Terpasang (Native macOS)** | Transkode video H.264/HEVC berakselerasi hardware M1 & konversi audio WAV/OGG/AAC/CAF tanpa butuh `ffmpeg`. |
| **Olah Citra & WebP CLI** | **`sips` & `libwebp` CLI** | `/usr/bin/sips`, `/opt/homebrew/bin/{cwebp,dwebp,gif2webp,img2webp,webpmux}` | **Terpasang** | Inspeksi dimensi/format citra cepat & pengemasan animasi WebP ringan untuk dokumentasi/arsip. |
| **Otomasi macOS Native** | **`osascript` & `shortcuts`** | `/usr/bin/osascript`, `/usr/bin/shortcuts`, `/usr/bin/qlmanage` | **Terpasang (Native macOS)** | Eksekusi AppleScript / JXA deterministik (hanya untuk alur kerja sistem non-Godot yang diminta pemilik). |
| **Kakas Eksternal Opsional** | `ffmpeg`, `mlx`, `ltx-video`, `peekaboo` | *(Tidak ditemukan di `PATH` / `/opt/homebrew/bin`)* | **Belum Terpasang** | Tidak menghambat produksi: peran `ffmpeg` ringan ditangani `avconvert`/`afconvert`/`img2webp`; `ltx-video` sengaja dihindari di RAM `8 GB`. |

### 2.4 Inventaris Server MCP Aktif, Direktori `.mcp_tools/`, & 22 Skill Lokal

#### A. Server MCP & Subagent Native yang Aktif di Sesi T3 Code / Antigravity
1. **`aseprite` MCP (66 tools):** Pembuatan & penyuntingan `.aseprite` langsung (`create_sprite`, `add_layer`, `add_frame`, `draw_pixels`, `outline`, `replace_color`, `analyze_colors`, `render_sprite`, `export_png`).
2. **`godot` MCP (14 tools):** Inspeksi proyek & manipulasi scene (`get_godot_version`, `get_project_info`, `create_scene`, `add_node`, `save_scene`, `update_project_uids`). *(Catatan: `launch_editor` & `run_project` tunduk pada larangan GUI `AGENTS.md` Aturan #8).*
3. **`ai-writers-workshop` MCP (28 tools — lokal di `.mcp_tools/ai_writers_workshop`):** Struktur proyek narasi, arketipe & *character arc*, *plotline*, graf pengetahuan cerita berbasis berkas, dan analisis kohesi narasi.
4. **`vibe-worldbuilding` MCP (10 tools — lokal di `.mcp_tools/vibe-worldbuilding-mcp`, data di `.mcp_tools/worlds/`):** Taksonomi lore Benua Lumina, entri dunia, `analyze_world_consistency`, dan pembangun situs statis lore.
5. **`graphify` MCP (12 tools):** Pemetaan graf kode & dependensi (`query_graph`, `affected`, `god_nodes`, `shortest_path`, `import_cycles`).
6. **`lyria-music` MCP (6 tools):** Generasi BGM & musik adaptif (`generate_bgm`, `generate_music`, `get_bgm_presets`, `convert_audio`).
7. **`pixellab` MCP (114 tools):** Pipeline bantu generasi & pengolahan referensi pixel-art terarah.
8. **`t3-code` MCP (Core + Deferred Tools):** Orkestrasi lintas akun (`orchestrator_capabilities`, `delegate_task`, `task_status`) serta perender visual panel T3 (`html_preview`, `html_render`).
9. **`colab` MCP (1 tool) & `posthog` MCP (5 tools):** Koneksi notebook Colab eksternal (cadangan komputasi cloud bila kelak dibutuhkan di luar RAM 8 GB) & analitik.
10. **Subagents Native Antigravity:** `image-generator` (Nano Banana — pembangkit gambar konsep dalam kuota sesi), `story_agent` (spesialis narasi & `docs/STORY_JOURNAL.md`), `research` (eksplorasi baca-saja), dan `self`.

#### B. Daftar Lengkap 22 Skill Proyek di `.agents/skills/`
- **10 Skill Kustom Spesifik *Legenda Lumina*:**  
  `env-ux-critic`, `orchestra`, `pixel-combat-vfx`, `pixel-sword-combo-vfx`, `pixel-tree-assets`, `pixelfx`, `pixellab-pixel-art-mastery`, `story-architect`, `vfx-gerak-lumina`, `village-organic-layout`.
- **12 Skill Teknis Terkurasi (`awesome-gamedev-agent-skills`):**  
  `audio-design`, `camera-systems`, `game-feel`, `game-visuals`, `godot-animation`, `godot-export`, `godot-physics`, `godot-shaders`, `godot-ui-control`, `level-design`, `performance-optimization`, `shader-programming`.

---

## §3. Matriks Pemetaan 1:1 Fitur `open-higgsfield` & `freefall` ke Pipeline Native 0-Biaya-Tambahan *Legenda Lumina*

Diagram alir berikut memetakan bagaimana seluruh kapabilitas studio media & orkestrasi agen dijalankan 100% di dalam kuota Antigravity + perangkat keras Apple M1 `8 GB` pemilik:

```mermaid
flowchart TD
    subgraph AGY["Kuota Antigravity (agy) di T3 Code — 0 Biaya API Tambahan"]
        COORD["Koordinator Utas Utama\n(orchestra + AGENT_REVIEW.md)"]
        SWARM["Pekerja Paralel Multi-Akun AGY\n(invoke_subagent / delegate_task)"]
        IMGGEN["Subagent image-generator\n(Nano Banana — Konsep Kasar)"]
        LYRIA["lyria-music MCP\n(BGM & Musik)"]
        LORE["ai-writers-workshop +\nvibe-worldbuilding + graphify MCP"]
    end

    subgraph MAC["Eksekusi Deterministik Lokal — MacBook Pro Apple M1 (8 GB RAM)"]
        BAKEV2["Godot 4.7.2 Headless Baker\nbake_modular_layers_v2.gd (<350 MB RAM)"]
        ASELUA["Aseprite CLI Lua + Aseprite MCP\n3x3 Majority-Vote + 9-17 Warna Tajam"]
        CUTSCENE["In-Engine Choreography\nStoryManager + PlayerCameraRig (480x270)"]
        PROBE["Offline Verification Gate\n--check-only + 480x270 UI Probe + analyze_colors"]
        MEDIA["Native Media Engine M1\navconvert / afconvert / img2webp"]
    end

    COORD --> SWARM
    SWARM --> LORE
    SWARM --> IMGGEN
    IMGGEN -->|"Konsep refs/ (bukan aset akhir)"| ASELUA
    SWARM --> BAKEV2
    SWARM --> CUTSCENE
    LYRIA --> MEDIA
    CUTSCENE --> MEDIA
    BAKEV2 --> PROBE
    ASELUA --> PROBE
```

### 3.1 Tabel Pemetaan 1:1 Lintas Fitur

| Kapabilitas `open-higgsfield` / `freefall` / `Dots` | Pengganti Native *Legenda Lumina* (0 Biaya Tambahan) | Komponen & Berkas Kunci di Repo | Keunggulan Teknis & Penghematan RAM M1 `8 GB` |
| :--- | :--- | :--- | :--- |
| **Character Turnaround & Multi-Angle Consistency** (*Soul / Element Character Anchors*) | **Rig 3D-ke-Pixel V2** + **Recolor Shader Runtime GLES3 `highp`** + **Aseprite CLI Lua Majority-Vote Quantization** | `godot/tools/bake_modular_layers_v2.gd`, `godot/tools/bake_body_variants_v2.gd`, `godot/tools/v2_items/v2_item_mesh.gd`, `modular_recolor_v2.gdshader`, `combat_sprite.gdshader`, `tools/art/nature/build_biome_trees_v3.lua` | Konsistensi anatomi 8 arah 100% presisi Z-buffer (termasuk *1px internal part-seam crease* & varian tubuh `heavy`/`hulking`), shader karakter/tempur V2 lulus GLES3 `highp` & `mod(TIME)` (`0` overflow FP16 pasca-`49,6 mnt`), palet diskrit tajam `7` slot kanonik & **`109` pohon bioma V3 lintas `14` scene `.tscn`** (`15–17` warna, `0` blur, `0` PNG pohon orphan), RAM `< 350 MB`. |
| **Inpainting, Prop Remixing, & Style Matching** | **Aseprite MCP Layer Editing** + **Komponen Bangunan Berlapis 50°** | `godot/assets/art/buildings/layered/`, `tools/art/**/*.aseprite`, Aseprite MCP (`draw_pixels`, `replace_color`, `outline`, `analyze_colors`) | Pengeditan non-destruktif per layer (`PorchFloor`, `Body`, `FrontRailing`, `Roof`), patuh proyeksi ortogonal 50°, `0` artefak halusinasi inpainting difusi. |
| **Multi-Shot Cutscene, Camera Pan/Zoom, & Lipsync** | **`StoryManager` In-Engine Choreography** + **`PlayerCameraRig`** + **`DialogueBox` Potret/Blip** + **Hardware Encoder M1** | `godot/systems/story/story_manager.gd`, `godot/systems/player/player_camera_rig.gd`, `godot/systems/dialogue/dialogue_box.gd`, `/usr/bin/avconvert` | Piksel `480×270` 100% tajam & konsisten dengan gameplay nyata; teks lokalisasi `lumina.csv` dapat diubah instan tanpa *re-render* video `22B` parameter yang mustahil muat di RAM `8 GB`. |
| **Storyboard & Branching Narrative Studio** | **MCP Narasi Lokal (`ai-writers-workshop` + `vibe-worldbuilding`)** + **Twine 2.12.1** + **Addon `quest_weaver`** | `.mcp_tools/ai_writers_workshop/`, `.mcp_tools/worlds/benua_lumina-a0455302/`, `/Applications/Twine.app`, `godot/addons/quest_weaver/`, `docs/STORY_JOURNAL.md` | Pemeriksaan konsistensi lore lintas `21` wilayah luar, `13` interior, `84` berkas `.dialogue` kanon, paritas `"24 jam"` Warta/Komisi/CSV, & `80+` tokoh bernama secara lokal dengan kuota AGY murni. |
| **Multi-Agent Autonomous Swarm** (`freefall` / `OpenAI Dots + Codex`) | **T3 Code Multi-Account Antigravity Swarm** + **Protokol 4-Tahap Cross-Swarm Lock Handshake `AGENT_REVIEW.md`** | `.agents/skills/orchestra/SKILL.md`, `docs/AGENT_REVIEW.md`, `invoke_subagent`, `delegate_task` (`isolation: "worktree"`) | Membagi rata beban lintas **3 akun Antigravity aktif** (`Zeepline 3`, `Amazon P`, `Supri Agung 5`) dari kolam 5 akun tanpa tabrakan berkas antar-utas, dibangunkan via *reactive wakeup* (`0` *polling*), menjaga biner `.pck` ramping di **`111,35 MB` (`116.759.996` byte, `14.945` entri, `-24,33 MB` kumulatif, `0` byte bocor)**. |
| **Desktop GUI Watcher & Visual QA** (`OpenAI Skydive` / `freefall` Screen Control) | **Headless Godot Multi-Rasio `expand` Probes** + **Aseprite Contact Sheets** + **T3 `html_preview`/`html_render`** | `--headless --check-only` (`480×270`..`600×270`/`480×360`), Aseprite MCP `render_sprite` & `analyze_colors`, `eksperimen/*.html`, `docs/previews/*.html` | `0` pembajakan kursor/layar pemilik, `0` pelanggaran Aturan #8 `AGENTS.md`, verifikasi tata letak UI/dunia 4 rasio `expand`, kompilasi 18 shader GLES3 `highp`, & jumlah warna 100% matematis & deterministik. |

### 3.2 Bedah Mendalam 4 Alur Produksi Inti

#### 1. Konsistensi Karakter & Aset Piksel: 3D-ke-Pixel V2 + Aseprite Lua Majority-Vote (`0` Blur)
- **Untuk Karakter Humanoid, Zirah, & Senjata (8 Arah):**  
  `godot/tools/bake_modular_layers_v2.gd` memuat geometri dasar `human_doll_3d_v2_data.json` dan mesh item prosedural `V2ItemMesh`, lalu melakukan rasterisasi supersampling `3×3` (`SS = 3`, pitch kamera `35°`) lengkap dengan cache Z-buffer tubuh (`_body_z_cache`) dan *Pass 2b 1px Internal Part-Seam Crease* (`PART_SID_BASE` memisahkan dada, bahu, & lengan secara tajam). Setiap layer dikeluarkan dalam **7 warna kanonik (`CANON_PAL`)** sehingga satu spritesheet mendukung ratusan kombinasi warna NPC/musuh di runtime lewat `modular_recolor_v2.gdshader` tanpa duplikasi tekstur.
- **Untuk Flora, Prop Dunia, & Ikon (Dari Konsep ke Pixel-Art Murni):**  
  Bila agen membutuhkan eksplorasi bentuk kompleks, `image-generator` (Nano Banana) hanya dipakai menghasilkan **referensi konsep kasar** di subdirektori `refs/`. Skrip **Aseprite CLI Lua** (pola acuan: `tools/art/nature/build_biome_trees_v3.lua`) kemudian melakukan:
  1. **Sub-pixel `3×3` Sampling / Majority-Luminance Voting** ke ukuran kanvas target (`targetW × targetH`) tanpa *bilinear blur*.
  2. **Penguncian Palet Diskrit Ketat** (`mapLeafByLum` / `nearestBark`) ke `9–17` warna proyek yang sah.
  3. **Pembersihan Pulau Piksel Melayang** (`keepMainComponent` BFS 8-arah) dan **Penegakan Outline Tunggal `1 px`** (`enforceOuterOutline`).
  4. Penyimpanan ganda: master berlapis `.aseprite` di `tools/art/...` dan ekspor `.png` bersih di `godot/assets/art/...`, diverifikasi wajib dengan `analyze_colors` Aseprite MCP.

#### 2. Cutscene Multi-Shot & Trailer Sesuai Kapasitas Apple M1 `8 GB`
- **Koreografi In-Engine Real-Time (`StoryManager` + `PlayerCameraRig`):**  
  Seluruh adegan cerita (Prolog hingga Bab 5) dikoreografikan langsung di `godot/systems/story/story_manager.gd`. Saat `begin_cutscene()` aktif:
  - `HitStop.cancel()` dan `clear_camera_impulse(true)` membersihkan sisa getaran tempur.
  - `is_controlling_camera()` memastikan pan/zoom sinematik tidak ditimpa oleh *look-ahead* eksponensial `PlayerCameraRig`.
  - Letterbox sinematik `22 px` muncul di atas kanvas `480×270`, aktor memakai kostum V2 asli (`CUTSCENE_SPEAKER_NPCS` / `CUTSCENE_SPEAKER_SKINS`) dengan klip ekspresi tubuh nyata (`pray`, `wave`, `bow`, `talk`), dan `DialogueBox` menampilkan potret kepala `22×22` + audio blip karakter (menggantikan kebutuhan *AI video lipsync*).
- **Perekaman Trailer / Showcase (Hanya Bila Diminta Eksplisit oleh Pemilik):**  
  Ketika pemilik meminta rekaman video promosi, gunakan **Godot Movie Maker** (`--write-movie /tmp/lumina_cut.avi --fixed-fps 60`, hanya atas instruksi pemilik karena membutuhkan konteks render non-Dummy), lalu transkode ke MP4 H.264/HEVC menggunakan akselerator perangkat keras Apple M1 bawaan macOS:
  - **Tanpa instal apa pun (terpasang saat ini):** `/usr/bin/avconvert --source /tmp/lumina_cut.avi --destination /tmp/lumina_trailer.mp4 --preset PresetHighestQuality`
  - **Untuk klip pratinjau ringan berbasis frame PNG:** `/opt/homebrew/bin/img2webp -loop 0 -d 125 frame_*.png -o preview.webp`
  - **Bila kelak pemilik memasang `ffmpeg`:** wajib gunakan encoder hardware VideoToolbox (`-c:v h264_videotoolbox` atau `-c:v hevc_videotoolbox`) dengan penskalaan integer `-vf "scale=1920:1080:flags=neighbor"` agar ketajaman piksel `4×` dari `480×270` tetap murni `100%` dan beban RAM tetap `< 250 MB`.

#### 3. Orkestrasi Swarm Multi-Agen & Protokol 4-Tahap Cross-Swarm Lock Handshake (`docs/AGENT_REVIEW.md`)
- Mengikuti `.agents/skills/orchestra/SKILL.md`, pada Siklus 13A–30B beban kerja paralel disebar secara seimbang ke **3 akun Antigravity aktif** di T3 Code (`antigravity_3` / **`Zeepline 3`**, `antigravity_4` / **`Amazon P`**, dan `antigravity_5` / **`Supri Agung 5`** pada `Gemini 4 Carbon` dengan `thought_level: "high"`), sementara akun kolam lain (`antigravity` / *Biezum* & `antigravity_antigravity_2` / *Main account*) dapat keluar-masuk sesuai ketersediaan kuota yang dilaporkan `orchestrator_capabilities`:
  - Cabang dalam akun koordinator yang sama: `invoke_subagent` (untuk riset baca-saja `research`, generasi konsep `image-generator`, diskusi plot `story_agent`, atau pekerja implementasi berpagar berkas ketat).
  - Cabang lintas akun Antigravity (`antigravity_3`, `antigravity_4`, `antigravity_5`): panggil `orchestrator_capabilities` sekali per utas, lalu gunakan `delegate_task` dengan `target.providerInstanceId`, `target.model`, dan `target.options` yang valid untuk akun tersebut.
- **Protokol 4-Tahap Cross-Swarm Lock Handshake (`docs/AGENT_REVIEW.md`):**  
  Ketika beberapa utas swarm berjalan beriringan di repo yang sama (mis. Swarm Utas `c6c40f8d` Siklus 20–21 berjalan berdampingan dengan Gelombang 11 Rig V2 dan Swarm Ekosistem Bioma), setiap gelombang wajib mematuhi jabat-tangan 4 tahap berikut:
  1. **Tahap 1 — *Pre-Flight Lock Scan & Deferral* (Pindai Kunci Sebelum Delegasi):** Koordinator membaca penuh bagian `## Sedang dikerjakan` di `docs/AGENT_REVIEW.md` dan mendaftar setiap berkas yang sedang dipegang swarm/utas lain. Berkas yang sedang terkunci (contoh nyata Siklus 21: `arena_trial_controller.gd` saat dikunci `W11-3` atau `game_state.gd` saat dikunci `S20-C`) **pantang disentuh** dan otomatis ditangguhkan ke siklus berikutnya.
  2. **Tahap 2 — *Atomic Claim & Strict File Fence* (Klaim Irisan & Pagar Berkas Mutlak):** Koordinator menulis satu baris `SEDANG DIKERJAKAN` di `docs/AGENT_REVIEW.md` yang mencantumkan pemetaan eksplisit paket pekerja ke path berkasnya (`[S21-A]`, `[S21-B]`, `[S21-C]`). Setiap pekerja menerima **Batas Kunci Berkas Mutlak** (hanya boleh mengedit berkas di daftarnya; berkas bersama seperti `lumina.csv`, `project.godot`, `export_presets.cfg`, dan `AGENT_REVIEW.md` hanya disunting oleh Koordinator / pemegang kunci tunggal). Bila dibutuhkan isolasi checkout cabang, gunakan `isolation: "worktree"` resmi pada `delegate_task` (`0` `git worktree` manual via shell).
  3. **Tahap 3 — *RAM-Budgeted Parallel Execution & Isolated `/tmp` Probes* (Ramah Apple M1 `8 GB`):** Batasi gelombang aktif di **`3–4` pekerja serentak** lintas `Zeepline 3`, `Amazon P`, dan `Supri Agung 5` dengan *reactive wakeup* (`0` loop polling) sehingga maksimum hanya `1–2` proses `--headless` Godot (`~180–350 MB`/proses) yang memverifikasi skrip pada saat bersamaan. Seluruh probe runtime wajib menulis data uji ke path terisolasi di `/tmp/` (dilarang keras menyentuh `user://saves` pemain nyata) dan menghapus bersih `/tmp/_probe_*` dengan `rm -f` segera setelah lulus.
  4. **Tahap 4 — *Post-Wave Re-Read, Metric Aggregation, & Lock Release* (Pelepasan Kunci Bersih):** Seusai seluruh pekerja melapor lulus `--check-only` & probe terisolasi, Koordinator membaca ulang `docs/AGENT_REVIEW.md` (menangani temuan `OPEN` reviewer bila ada), mencatat ringkasan bukti verifikasi, lalu memperbarui status klaim menjadi `SELESAI ... File dilepas` agar gelombang berikutnya dapat mengambil alih berkas secara deterministik.

#### 4. Verifikasi Visual, UI, & Otomasi macOS Tanpa Jendela Live
- **UI & HUD (`480×270`):** Diverifikasi dengan probe GDScript `--headless` yang menginstansiasi Control/Scene di memori, memaksa ukuran root `Vector2(480, 270)`, memanggil fungsi layout, dan memeriksa batas `get_global_rect()` setiap tombol/label (`0` overlap, `0` keluar layar, `focus_mode` gamepad aktif).
- **Aset Piksel & Bangunan 50°:** Diverifikasi offline lewat `read_file` langsung pada PNG hasil ekspor, `render_sprite` & `analyze_colors` Aseprite MCP, serta perakitan *contact sheet* perbandingan `1:1` berdampingan dengan aset acuan (`house_arka`, `house_cottage`, `tree_tall`, atau `Arka V2`).
- **Presentasi Visual di T3 Code:** Dikemas sebagai berkas HTML mandiri (*self-contained* Base64 PNG dengan CSS `image-rendering: pixelated;`) di `eksperimen/` atau `docs/previews/`, lalu ditampilkan ke pemilik menggunakan tool T3 `html_preview` diikuti `html_render` (tanpa pernah menyalakan HTTP server lokal).
- **Posisi `@steipete/macos-automator-mcp`, `@steipete/peekaboo`, & `/usr/bin/osascript`:**  
  Node `v25.9.0` dan `/usr/bin/osascript` sudah siap di Mac ini. Namun, dalam pengembangan *Legenda Lumina*, kakas otomasi GUI/AppleScript **bukan jalur QA game** dan **dilarang keras** dipakai untuk diam-diam membuka atau memotret jendela Godot/aplikasi GUI demi menghindari Aturan #8 `AGENTS.md`. Kakas tersebut hanya relevan apabila pemilik secara eksplisit meminta otomasi aplikasi desktop macOS di luar runtime Godot.

---

## §4. Resep Operasional Siap-Pakai & Batas Aman (`AGENTS.md` Guardrails)

Bagian ini menyediakan komando siap-pakai yang telah diverifikasi cocok dengan biner nyata di MacBook Pro M1 pemilik dan mematuhi seluruh larangan keras proyek.

### 4.1 Enam Resep CLI & MCP Siap-Pakai (100% Headless & 0 `.py`)

#### Resep 1 — Eksekusi Batch Aseprite CLI Lua + Impor Headless Godot
Gunakan pola ini setiap kali membangun/memperbarui sprite, tileset, atau *contact sheet* dari skrip `.lua` di `tools/art/`:
```zsh
# 1. Jalankan skrip Lua Aseprite secara headless (--batch / -b, TANPA membuka GUI Aseprite!)
/Applications/Aseprite.app/Contents/MacOS/aseprite -b \
  --script /Users/herlambang/Documents/legend-lumina/tools/art/nature/build_biome_trees_v3.lua

# 2. Wajib audit jumlah warna & visual offline via Aseprite MCP (analyze_colors & render_sprite / read_file PNG)
#    Pastikan jumlah warna diskrit tajam (mis. 9–17 warna, 0 gradasi blur ratusan warna).

# 3. Daftarkan tekstur/aset baru ke Godot (.import) secara headless
/Applications/Godot.app/Contents/MacOS/Godot --headless \
  --path /Users/herlambang/Documents/legend-lumina/godot --import --quit
```

#### Resep 2 — Rebake Selektif Layer Karakter Modular 3D-ke-Pixel V2
Gunakan variabel lingkungan `ONLY_ANIMS` dan `OUT_DIR` agar uji perubahan mesh V2 selesai dalam hitungan detik di RAM `< 350 MB` tanpa menimpa layer produksi sebelum lulus *Self-Review*:
```zsh
# Bake prototipe klip idle & walk saja ke folder sementara /tmp/v2_preview_layers
ONLY_ANIMS="idle,walk" OUT_DIR="/tmp/v2_preview_layers" \
  /Applications/Godot.app/Contents/MacOS/Godot --headless \
  --path /Users/herlambang/Documents/legend-lumina/godot \
  --script res://tools/bake_modular_layers_v2.gd
```

#### Resep 3 — Verifikasi Statis Cepat Skrip GDScript yang Diubah
Sesuai `AGENTS.md` Aturan #1, #2, #5, & #7 (tanpa menjalankan `run_tests.gd` di tugas harian kecuali diminta pemilik):
```zsh
# Jika menambah class_name baru, jalankan --import --quit satu kali terlebih dahulu:
/Applications/Godot.app/Contents/MacOS/Godot --headless \
  --path /Users/herlambang/Documents/legend-lumina/godot --import --quit

# Periksa tipe statis & sintaks skrip yang dimodifikasi:
/Applications/Godot.app/Contents/MacOS/Godot --headless \
  --path /Users/herlambang/Documents/legend-lumina/godot \
  --check-only --script res://systems/player/player_camera_rig.gd
```

#### Resep 4 — Konversi Media & Inspeksi Citra Native macOS (Tanpa `ffmpeg`, Ramah `8 GB` RAM)
Memanfaatkan biner native yang sudah terpasang di Mac pemilik:
```zsh
# Cek dimensi piksel & profil warna berkas PNG secara baca-saja:
/usr/bin/sips -g pixelWidth -g pixelHeight -g hasAlpha \
  /Users/herlambang/Documents/legend-lumina/godot/assets/art/ui/ic_item_wheat_sack.png

# Rangkai frame PNG hasil render Aseprite menjadi animasi WebP tajam bebas blur untuk dokumentasi:
/opt/homebrew/bin/img2webp -loop 0 -lossless -d 110 frame_01.png frame_02.png -o anim_preview.webp

# Konversi audio WAV ke CAF/AAC/M4A native CoreAudio (atau gunakan lyria-music:convert_audio untuk OGG):
/usr/bin/afconvert -f m4af -d aac input_bgm.wav output_bgm.m4a
```

#### Resep 5 — Audit Konsistensi Lore & Dampak Kode via MCP Lokal
- **Sebelum menyentuh sistem bersilang di `godot/core/` atau `godot/systems/`:** panggil `graphify` MCP (`query_graph` / `affected` / `get_neighbors`) untuk melihat seluruh pemanggil yang terdampak.
- **Saat menyusun misi, dialog wilayah, atau buletin `WartaLuminaDatabase`:** gunakan `vibe-worldbuilding` MCP (`analyze_world_consistency` pada workspace `.mcp_tools/worlds/benua_lumina-a0455302/`) dan `ai-writers-workshop` MCP (`analyze_narrative` / `read_graph`), lalu catat keputusan cerita kanonik ke `docs/STORY_JOURNAL.md` (tanpa pernah menyentuh/membahas `docs/SPOILER_ENDING.md`).

#### Resep 6 — Audit Biner Rilis `.pck` Headless & Verifikasi `0` Byte Bocor
Gunakan resep ini setiap selesai memodifikasi `godot/export_presets.cfg`, menambah aset `.png`/`.json`/`.quest` baru, atau merapikan addon agar ukuran distribusi tetap ramping sesuai baseline Siklus 26C (**`111,35 MB`, `116.759.996` byte, `14.945` entri, `-24,33 MB` kumulatif dari `135,68 MB`, `0` byte aset editor/orphan bocor**):
```zsh
# 1. Ekspor paket biner .pck secara 100% headless ke /tmp (tanpa membungkus .app/.apk penuh):
/Applications/Godot.app/Contents/MacOS/Godot --headless \
  --path /Users/herlambang/Documents/legend-lumina/godot \
  --export-pack "macOS" /tmp/_verify_lumina.pck

# 2. Periksa ukuran byte eksak & audit isi tabel entri .pck (0 berkas .py baru; gunakan stat + node one-liner baca-saja):
stat -f "%z bytes" /tmp/_verify_lumina.pck
/opt/homebrew/bin/node -e '
const fs = require("fs");
const buf = fs.readFileSync("/tmp/_verify_lumina.pck");
const str = buf.toString("latin1");
const leaks = ["graphify-out/", ".aseprite", "addons/quest_weaver/examples/", "addons/quest_weaver/editor/", "addons/phantom_camera/examples/", "assets/rig_3d/", "assets/rig_chibi_v3/", "tree_pine.png", ".DS_Store"].filter(p => str.includes(p));
const mustHave = ["localization/lumina.id.translation", "tree_pine_sheet.png", "boat_trade_sheet.png", "outfits.json"].filter(p => !str.includes(p));
console.log({ bytes: buf.length, mib: +(buf.length / 1048576).toFixed(2), leaks, missingRequired: mustHave });
if (leaks.length || mustHave.length) process.exit(1);
'

# 3. Wajib hapus bersih berkas .pck sementara segera sesudah verifikasi lulus:
rm -f /tmp/_verify_lumina.pck
```

---

### 4.2 Matriks Kepatuhan 7 Batas Aman Mutlak (`AGENTS.md` Guardrails)

Setiap agen masa depan yang memanfaatkan playbook ini **WAJIB** meloloskan pekerjaannya terhadap 7 pagar pengaman berikut sebelum melapor selesai:

| # | Guardrail Mutlak | Larangan Keras (Pantang Dilanggar) | Jalur Resmi yang Diizinkan |
| :-: | :--- | :--- | :--- |
| **1** | **`0` Berkas `.py` Baru untuk Aset** (`AGENTS.md` #9) | Dilarang membuat skrip Python (`.py`) baru di `tools/`, `/tmp/`, maupun `scratch/` untuk menggambar, memotong, me-resize, mewarnai ulang, atau membuat *contact sheet* aset. | Gunakan **Aseprite MCP** secara langsung dan/atau skrip **Aseprite CLI Lua (`.lua`)** dengan `aseprite -b --script`, serta GDScript `@tool` / `SceneTree` untuk baker 3D V2. |
| **2** | **`0` Live Window `opengl3` Tanpa Izin** (`AGENTS.md` #8) | Dilarang menjalankan Godot tanpa `--headless`, dilarang memanggil `godot` MCP `launch_editor` / `run_project`, dan dilarang mengakali screenshot jendela via `/usr/sbin/screencapture`, `osascript`, atau `peekaboo` tanpa permintaan eksplisit pemilik. | Gunakan `--headless` untuk seluruh komando Godot; lakukan inspeksi visual secara **offline** (`read_file` PNG, Aseprite MCP `render_sprite`, atau HTML Base64 via `html_preview` + `html_render`). |
| **3** | **`0` Kebocoran Berkas Kerja ke `.pck`** (`godot/export_presets.cfg`) | Dilarang menaruh master `.aseprite`, skrip `.lua`, berkas `.md`, folder `refs/`, galeri `.html`, aset editor-only/contoh addon, PNG pohon statis orphan, atau cache `.mcp_tools/` / `graphify-out/` ke folder runtime yang ikut terpaket ke `.pck` Android/macOS. | Simpan sumber `.aseprite` & `.lua` di `tools/art/`, pratinjau HTML di `eksperimen/` atau `docs/previews/`, dan MCP lokal di `.mcp_tools/` (`.gitignore`). Pertahankan baseline `.pck` terverifikasi **`111,35 MB` (`116.759.996` byte, `14.945` entri, `-24,33 MB` kumulatif dari `135,68 MB`, `0` byte bocor)** melalui Resep 6, serta pastikan `.json` / `.quest` runtime baru tercakup `include_filter` di kedua preset (`Android` & `macOS`). |
| **4** | **Self-Review Gate & 3 Bukti Bangunan** (`AGENTS.md` #0 & #10) | Dilarang menyerahkan aset mentah atau memotong/me-resize langsung piksel gambar referensi ke berkas akhir. | Audit mandiri sambungan anatomi, jitter frame, & ketajaman palet via `analyze_colors`. Untuk aset bangunan berlapis 50°, wajib lampirkan **3 bukti**: (1) perbandingan `1:1` dengan `house_arka`/`house_cottage`, (2) render tiap layer terpisah (`PorchFloor`, `Body`, `FrontRailing`, `Roof`), dan (3) bukti `analyze_colors`. |
| **5** | **Disiplin Memori Apple M1 `8 GB`** (§2.2 Playbook Ini) | Dilarang mengunduh atau menjalankan model video/gambar difusi raksasa lokal (`ltx-video`, Flux BF16/Q8, ComfyUI berat) atau menyalakan puluhan proses berat serentak yang memicu *swap thrashing*. | Gunakan `bake_modular_layers_v2.gd` (`ONLY_ANIMS` selektif), Aseprite CLI `-b`, serta offload generasi konsep gambar ke `image-generator` (Nano Banana) dan musik ke `lyria-music` MCP. |
| **6** | **Disiplin Kode GDScript Godot 4.7.2** (`AGENTS.md` #1–#7) | Dilarang memakai nama autoload telanjang (`Events`, `GameState`), `var` tanpa tipe, `print(` mentah, `load("res://...")` literal di runtime, `.play()` audio saat driver `"Dummy"`, atau menjalankan `run_tests.gd` tanpa diminta. | Wajib `EventsBus.ref` / `GameStateStore.ref` / `AudioService.ref` / `SaveService.ref` / `SceneService.ref`, `100%` static typing, `print_rich`/`print_verbose`, `preload`/`ResourceLoader.load(path_var)`, dan guard `AudioServer.get_driver_name() != "Dummy"`. |
| **7** | **Kerahasiaan Ending & Kunci Swarm** (`AGENTS.md` #00) | Dilarang pernah membahas isi `docs/SPOILER_ENDING.md` dengan pemilik, dan dilarang menimpa berkas yang sedang dikunci agen lain di `docs/AGENT_REVIEW.md`. | Selalu baca `docs/AGENT_REVIEW.md` sebelum mulai & sebelum selesai; patuhi pembatasan berkas eksklusif pada setiap tugas swarm paralel. |
