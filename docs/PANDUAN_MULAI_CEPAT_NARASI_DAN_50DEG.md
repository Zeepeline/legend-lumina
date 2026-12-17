# Panduan Mulai Cepat — Ekosistem Narasi, Tools & Arsitektur 50°

> Panduan praktis 1-2-3 untuk pemilik proyek Legenda Lumina (macOS + Godot 4.7.2). Seluruh alat di bawah siap pakai tanpa konfigurasi rumit.

---

## 1. Membuka Hub Terpadu & 18 Alat Visual HTML/Twine di Browser (1 Klik)

Semua alat visual di folder `eksperimen/` bersifat **mandiri** (tanpa server lokal, mendukung mode terang/gelap otomatis; ringkasan 1 halaman ada di [`eksperimen/README_ALAT_VISUAL.md`](../eksperimen/README_ALAT_VISUAL.md)):

1. Buka Finder -> folder `/Users/herlambang/Documents/legend-lumina/eksperimen/`.
2. **Double-click** berkas utama **`Pusat_Visual_Narasi_dan_Dunia_Lumina.html`** (Hub Terpadu yang menautkan seluruh **18 alat visual HTML/Twine** & 3 integrasi = **21 komponen**!).
3. Atau buka langsung berkas spesifik yang ingin ditinjau:
   - **Cerita, Lini Masa, Dialog & Lore:** `Peta_Alur_Cerita_Legenda_Lumina.html`, `Peta_Lini_Masa_Bab1_sampai_5_Lumina.html` (**19 tahap `STAGES`, 9 sub-hari Bab 1A, 18 discovery lore, 11 lore utama**), `Simulasi_Cerita_Legenda_Lumina.html` (**44 node** + `18` Warta + Epilog 18 Profil), `Peta_76_Dialog_dan_Cabang_Lumina.html` (slider `story_stage` 0–18 live untuk **84 `.dialogue`**, **`76/76` NPC reaktif 18 flag · `536` cabang**), `Wiki_Lore_Benua_Lumina.html` (**77 entri**, toggle ekologi), `Kamus_Kanon_dan_Ensiklopedia_Benda_Lumina.html` (4 Motif Fisik, 83 benda/jimat/jurus/rune, kuliner, kebun, & 17 koleksi), `Alur_Legenda_Lumina_Twine.html` (**44 passage**, 18 flag), `Jadwal_24Jam_Tokoh_Pilar_Lumina.html`.
   - **8 Graf Quest Weaver, 18 Flag, Ekonomi & Ekologi:** `Visualisasi_Quest_Weaver_Benang_Merah.html` (**8 Tab `.quest`**, `336` node / `361` koneksi, 18 jalur simulasi), `Peta_Dampak_14_Flag_Lumina.html` (*Ripple-Effect Explorer* **17 DB × 18 flag = `306` slot**), `Peta_Misi_dan_Ikatan_Lumina.html` (27 misi + 22 sikap + **144 baris ikatan sekutu**), `Simulator_18_Profil_Benang_Merah.html` (`P01–P18` + 5 overlay Misi #4–#8 × `WorldEconomySim` live 16 flag ekonomi), `Peta_Arus_Dagang_18_Profil_Lumina.html` (peta SVG 7 armada kafilah/perahu + overlay 18 flag), `Atlas_Bestiarium_dan_Ekologi_Lumina.html` (35 entri Bos/Mob/Ikan/Burung + sakelar ekologi live), `Peta_Koneksi_21_Wilayah_dan_Interior_Lumina.html` (**21 wilayah + 13 interior**, 58 portal 2-arah), `Peta_Audit_21_Wilayah_Lumina.html`.
   - **Arsitektur 50° (Tajam 100%):** `Galeri_Bangunan_50deg_Lumina.html` (**47 aset** + inspektor 4-layer, **22 lembar bukti**, **8 panorama 1:1** + Ikhtisar 4×2, & Roof Fade `0.32`), `Diorama_Arsitektur_50deg_Lumina.html` (**8 adegan panorama 1:1** Siang/Senja/Malam + **`83/83` cahaya malam**).
   - **Pratinjau PNG Langsung (tanpa browser):** lihat **Ikhtisar 4×2 8 Panorama** [`overview_8_panorama_50deg.png`](previews/diorama_50deg/overview_8_panorama_50deg.png), **Master Showcase #6 (5 Desa & Ibu Kota 1:1)** [`comparison_5villages_and_capital_50deg.png`](previews/comparison_5villages_and_capital_50deg.png), **Master Showcase #7 (5 Distrik Kota 1:1)** [`comparison_5city_districts_50deg.png`](previews/comparison_5city_districts_50deg.png), poster `docs/previews/buildings_50deg_master_showcase.png` (**47 aset** sejajar 1:1), serta **8 panorama** di `docs/previews/diorama_50deg/`.

---

## 2. Mengimpor Alur Cerita ke Aplikasi Twine 2 (`/Applications/Twine.app`)

1. Jalankan `/Applications/Twine.app` (Twine 2.12.1).
2. Klik tab **Library** -> tombol **Import**.
3. Pilih berkas `/Users/herlambang/Documents/legend-lumina/eksperimen/Alur_Legenda_Lumina_Twine.html`.
4. Seluruh **44 passage** (lengkap dengan anotasi seluruh **18 flag Okta-Quest** & rujukan 8 `.quest` Godot) langsung tampil rapi tanpa tumpang tindih.

---

## 3. Membuka & Mengedit 8 Graf `.quest` di Editor Quest Weaver v1.5.0 (Godot 4.7.2)

Secara bawaan, plugin Quest Weaver dalam mode **standby-safe** (0 overhead saat bermain). Untuk membuka editor graf node visualnya di Godot (panduan aktivasi 1-klik lengkap ada di [`AUDIT_KESIAPAN_RUNTIME_HEXA_QUEST.md`](AUDIT_KESIAPAN_RUNTIME_HEXA_QUEST.md)):

1. Buka proyek `godot/project.godot` di **Godot 4.7.2**.
2. Masuk ke **Project -> Project Settings -> Plugins**, lalu centang **Enable** pada **Quest Weaver** (`v1.5.0`).
3. Klik tab **Quest Weaver** di bagian atas editor, lalu buka salah satu dari **8 graf kanonik** (`336` node / `361` koneksi, mencakup **15/15 Tokoh Pilar + Balai Pemburu + Kuil/Katedral** & **18 flag cabang**) di `res://data/quests_weaver/`:
   - `karung_tak_bernomor.quest` — **BM1 Pajak & Pangan** (42 node, 48 koneksi, 3 cabang A/B/C)
   - `tapal_jalan_sunyi.quest` — **BM2 Rantai Serpihan Kristal** (49 node, 55 koneksi, 3 cabang A/B/C)
   - `akar_dan_dermaga.quest` — **BM3 Rahasia Segel & Ekologi** (41 node, 44 koneksi, 2 cabang A/B)
   - `nota_cap_kuningan.quest` — **Misi #4 Nota di Balik Cap Kuningan** (39 node, 41 koneksi, 2 cabang A/B)
   - `buku_tandingan.quest` — **Misi #5 Buku Data Tandingan** (42 node, 44 koneksi, 2 cabang A/B)
   - `gerbang_sendaru.quest` — **Misi #6 Beban Gerbang Sendaru** (41 node, 43 koneksi, 2 cabang A/B)
   - `balai_tapak_senja.quest` — **Misi #7 Sumpah Balai Tapak Senja** (41 node, 43 koneksi, 2 cabang A/B)
   - `lentera_kuil_retakan.quest` — **Misi #8 Lentera Kuil di Atas Retakan** (41 node, 43 koneksi, 2 cabang A/B)
4. Konfigurasi adapter (`LuminaQuestInventoryAdapter`, `LuminaQuestKillAdapter`, `lumina.csv`) & jembatan `LuminaQuestBridge` (sinkron `8/8` switch `VERDICT_EVENT_MAP`, seluruh 18 flag cabang, & `22/22` sikap `qw_bond_*`) sudah otomatis tersanitasi di `godot/addons/quest_weaver/quest_weaver_settings.tres` & `quest_registry.tres`.

---

## 4. Menggunakan 2 MCP Server Narasi & Static Lore Wiki

1. **`vibe-worldbuilding` (World `benua_lumina-a0455302`):**
   - Lokasi data: `.mcp_tools/worlds/benua_lumina-a0455302/` (12 entri kanon wilayah, faksi, landmark, & 3 Benang Merah).
   - Static Lore Wiki (21 halaman HTML hasil `build_static_site`) dapat dibuka langsung dari folder output wiki di dalam direktori world tersebut.
2. **`ai-writers-workshop` (Proyek `Legenda_Lumina`):**
   - Lokasi data: `.mcp_tools/ai_writers_workshop/` (20 tokoh pilar/Balai, 5 *character arcs*, & 3 *plotlines* BM1–BM3).
   - Keduanya dapat langsung dipanggil ulang oleh agent AI saat ingin menambah tokoh, mengecek konsistensi lore (`analyze_world_consistency`), atau memperluas plot Bab 6+.

---

## 5. Perintah Verifikasi CLI 1-Klik (Headless Godot 4.7.2)

Jalankan dari direktori akar `/Users/herlambang/Documents/legend-lumina` (tanpa membuka jendela Godot):

```bash
# 1. Impor ulang aset PNG / resource baru secara headless
/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --import --quit

# 2. Penjaga Regresi 7-Lapis (84 dialog / 76/76 NPC reaktif, StoryDB, 8 .quest, 21 peta + 62 ModularHouse + 26 LayeredBuilding, 17 DB × 18 flag = 306 slot, ekonomi 16 flag, & 55/55 anti-blur palette guard)
/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/verify_narrative_and_buildings.gd

# 3. Simulator End-to-End 18 Profil BM1-BM3 & Okta-Quest 8/8 (OKTA_8_QUESTS_PASS)
PROFILE=ALL /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/demo_quest_weaver_bm_flow.gd
```

Untuk peta tautan lengkap seluruh dokumen kanon, matriks 18 flag, peta reaksi 76/76 dialog (`536` cabang), audit arsitektur/RoofFade/CSV/glyph/UI/runtime, dan bukti visual, lihat:
- [`INDEKS_NARASI_DAN_ARSITEKTUR_50DEG.md`](INDEKS_NARASI_DAN_ARSITEKTUR_50DEG.md)
- [`PETA_REAKSI_DIALOG_14_FLAG.md`](PETA_REAKSI_DIALOG_14_FLAG.md)
- [`MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md`](MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md)
- [`AUDIT_KESIAPAN_RUNTIME_HEXA_QUEST.md`](AUDIT_KESIAPAN_RUNTIME_HEXA_QUEST.md)
- [`AUDIT_ROOFFADE_YSORT_DAN_POLISH_50DEG.md`](AUDIT_ROOFFADE_YSORT_DAN_POLISH_50DEG.md)
- [`AUDIT_LENGKAP_LUMINA_CSV_ZERO_DRIFT.md`](AUDIT_LENGKAP_LUMINA_CSV_ZERO_DRIFT.md)
- [`AUDIT_GLYPH_FONT_84_DIALOG_DAN_DB.md`](AUDIT_GLYPH_FONT_84_DIALOG_DAN_DB.md)
- [`AUDIT_LAYOUT_5_MODAL_NARASI_480x270.md`](AUDIT_LAYOUT_5_MODAL_NARASI_480x270.md)
- [`RINGKASAN_AUDIT_VISUAL_50DEG_LENGKAP.md`](RINGKASAN_AUDIT_VISUAL_50DEG_LENGKAP.md)
