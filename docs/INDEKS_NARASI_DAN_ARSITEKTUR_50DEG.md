# Indeks Induk Ekosistem Narasi, Tools & Arsitektur 50° — Legenda Lumina

> **Mesin:** Godot 4.7.2 (`GL Compatibility`, resolusi dasar `480×270`, jendela `1280×720`, target PC/Mac & Android)  
> **Standar Visual:** Proyeksi **50° ortogonal tampak depan datar** (Patokan Village `house_arka` & `house_cottage`), outline hangat `#360501` / `#2e1e22`, palet tajam diskrit (0 `.py` aset, 0 resize referensi).  
> **Verifikasi 1-Klik Headless:** `/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/verify_narrative_and_buildings.gd` (`VERIFY_ALL_PASS`, 7 lapis regresi).

---

## 1. Hub Terpadu & 18 Alat Visual HTML/Twine Mandiri (`eksperimen/`)

Buka peluncur tunggal [**`Pusat_Visual_Narasi_dan_Dunia_Lumina.html`**](../eksperimen/Pusat_Visual_Narasi_dan_Dunia_Lumina.html) (Hub Terpadu yang menautkan seluruh **18 alat visual HTML/Twine** + 3 integrasi MCP/Godot/Verifier = **21 komponen**; lihat juga panduan direktori [`eksperimen/README_ALAT_VISUAL.md`](../eksperimen/README_ALAT_VISUAL.md)), atau *double-click* langsung berkas spesifik berikut tanpa server (tema adaptif light/dark, 0 unit `vh`, `image-rendering: pixelated`):

| # | Alat Visual | Berkas | Cakupan Utama |
| :-: | :--- | :--- | :--- |
| 1 | **Peta Alur Cerita & Jaring Narasi** | [`eksperimen/Peta_Alur_Cerita_Legenda_Lumina.html`](../eksperimen/Peta_Alur_Cerita_Legenda_Lumina.html) | Diagram `story_stage` 1–18, S2/S16, 3 Benang Merah + 5 Misi Lanjutan Okta-Quest (18 flag), & graf 15 Tokoh Pilar. |
| 2 | **Simulasi Cerita Interaktif** | [`eksperimen/Simulasi_Cerita_Legenda_Lumina.html`](../eksperimen/Simulasi_Cerita_Legenda_Lumina.html) | Buku cerita interaktif **44 node** (29 inti + 5 persimpangan Misi #4–#8 · `WARTA=18`) + Epilog dinamis 18 Profil Benua (`P01–P18`). |
| 3 | **Arsip Flowchart Twine 2.12.1** | [`eksperimen/Alur_Legenda_Lumina_Twine.html`](../eksperimen/Alur_Legenda_Lumina_Twine.html) | **44 passage**, anotasi seluruh **18 flag kanonik Okta-Quest**, siap impor Twine 2 (`0 broken`, `0 overlap`). |
| 4 | **Wiki Lore & Rantai Ekologi** | [`eksperimen/Wiki_Lore_Benua_Lumina.html`](../eksperimen/Wiki_Lore_Benua_Lumina.html) | **77 entri kanon** (termasuk 8 misi Quest Weaver & 3 NPC baru `kgate`), *cross-links* & *backlinks* otomatis, serta toggle ekologi Pra/Pasca. |
| 5 | **Visualisasi Graf Quest Weaver** | [`eksperimen/Visualisasi_Quest_Weaver_Benang_Merah.html`](../eksperimen/Visualisasi_Quest_Weaver_Benang_Merah.html) | **8 Tab Graf `.quest`** (BM1, BM2, BM3, Nota, Buku, Sendaru, Balai, & Lentera Kuil di Atas Retakan · 18 jalur simulasi, `336` node / `361` koneksi, `SVG_OVERLAPS=0`). |
| 6 | **Explorer 84 Dialog & Cabang** | [`eksperimen/Peta_76_Dialog_dan_Cabang_Lumina.html`](../eksperimen/Peta_76_Dialog_dan_Cabang_Lumina.html) | Slider `story_stage` 0–18 live untuk **84 `.dialogue`** (`76/76` NPC reaktif 18 flag · `536` cabang + `8` misi Quest Weaver). |
| 7 | **Simulator 18 Profil & Overlay 18 Flag** | [`eksperimen/Simulator_18_Profil_Benang_Merah.html`](../eksperimen/Simulator_18_Profil_Benang_Merah.html) | Pemilih `P01–P18` + 5 overlay Misi #4–#8, simulasi `WorldEconomySim` live (16 flag ekonomi, nol-flip), sikap Pilar, 18 Warta, & 18 rumor. |
| 8 | **Peta Arus Kafilah & Perahu** | [`eksperimen/Peta_Arus_Dagang_18_Profil_Lumina.html`](../eksperimen/Peta_Arus_Dagang_18_Profil_Lumina.html) | Peta SVG interaktif 7 armada kafilah/tongkang/perahu + overlay 18 flag, 18 buletin kafilah, & 18 nota Balai Pemburu. |
| 9 | **Jadwal Hidup 24 Jam Tokoh Pilar** | [`eksperimen/Jadwal_24Jam_Tokoh_Pilar_Lumina.html`](../eksperimen/Jadwal_24Jam_Tokoh_Pilar_Lumina.html) | Garis waktu 24 jam rutin harian Tokoh Pilar, Balai Pemburu, & warga lintas 21 wilayah. |
| 10 | **Peta Dampak 18 Flag Okta-Quest** | [`eksperimen/Peta_Dampak_14_Flag_Lumina.html`](../eksperimen/Peta_Dampak_14_Flag_Lumina.html) | *Ripple-Effect Explorer* lintas **17 database reaktif (`306/306` slot)**, 5 layar UI, & ekonomi untuk seluruh 18 flag cabang. |
| 11 | **Peta Misi & Ikatan Sekutu** | [`eksperimen/Peta_Misi_dan_Ikatan_Lumina.html`](../eksperimen/Peta_Misi_dan_Ikatan_Lumina.html) | **27 Misi** (`19` klasik + `8` Okta-Quest), 18 nota Balai, `22` sikap Pilar/Balai/Katedral, & **144 baris ikatan sekutu** (`8` sekutu × `18` flag). |
| 12 | **Kamus Kanon & Ensiklopedia Benda** | [`eksperimen/Kamus_Kanon_dan_Ensiklopedia_Benda_Lumina.html`](../eksperimen/Kamus_Kanon_dan_Ensiklopedia_Benda_Lumina.html) | 4 Motif Fisik, tabel zero-drift kanon, 83 senjata/zirah/jimat/jurus/rune, 10 kuliner, 2 tanaman kebun, & 17 koleksi loteng (`0` kunci CSV mentah). |
| 13 | **Peta Koneksi 21 Wilayah & Interior** | [`eksperimen/Peta_Koneksi_21_Wilayah_dan_Interior_Lumina.html`](../eksperimen/Peta_Koneksi_21_Wilayah_dan_Interior_Lumina.html) | Peta graf koneksi **21 wilayah aktif & 13 interior** (`58` portal 2-arah, `80` spawn teraudit, jembatan, & 3 lapisan filter). |
| 14 | **Atlas Bestiarium & Ekologi** | [`eksperimen/Atlas_Bestiarium_dan_Ekologi_Lumina.html`](../eksperimen/Atlas_Bestiarium_dan_Ekologi_Lumina.html) | 35 entri kanonik (6 Bos, 18 Mob, 7 Ikan, 4 Burung Liar) + sakelar status bos & kebijakan ekologi live. |
| 15 | **Galeri Bangunan 50°** | [`eksperimen/Galeri_Bangunan_50deg_Lumina.html`](../eksperimen/Galeri_Bangunan_50deg_Lumina.html) | Inspektor 4-layer/2-layer live **47 Aset Master Showcase**, **22 lembar bukti**, & galeri **8 panorama 1:1** + Ikhtisar 4×2. |
| 16 | **Diorama Arsitektur 50°** | [`eksperimen/Diorama_Arsitektur_50deg_Lumina.html`](../eksperimen/Diorama_Arsitektur_50deg_Lumina.html) | **8 Adegan Panorama 1:1** (Desa Lumina, Gerbang Benteng, Koridor Pasar, Akademi Cahaya, Sungai & Rawa, Ibu Kota & Pedesaan, Desa Pesisir, & Kuil/Monumen Aurel · Siang/Senja/Malam + Roof Fade `0.32`). |
| 17 | **Peta Audit 21 Wilayah** | [`eksperimen/Peta_Audit_21_Wilayah_Lumina.html`](../eksperimen/Peta_Audit_21_Wilayah_Lumina.html) | Inspektor 5 blok (Narasi × Dialog × Bangunan 50° × Misi/Ekologi × Reaktivitas) untuk 21/21 wilayah aktif. |
| 18 | **Peta Lini Masa Bab 1–5** | [`eksperimen/Peta_Lini_Masa_Bab1_sampai_5_Lumina.html`](../eksperimen/Peta_Lini_Masa_Bab1_sampai_5_Lumina.html) | 3 swimlane kronologis **`19/19` tahap `STAGES` (S0–S18)**, **`9/9` sub-hari Bab 1A**, **`18/18` discovery lore**, **`11/11` lore utama**, & gerbang Okta-Quest. |

---

## 2. Integrasi MCP Narasi & Addon `Quest Weaver v1.5.0`

| Komponen | Lokasi | Status Terverifikasi |
| :--- | :--- | :--- |
| **MCP `vibe-worldbuilding`** | `.mcp_tools/worlds/benua_lumina-a0455302/` | 12 entri kanon dunia + 21 halaman Static Lore Wiki (`build_static_site`). |
| **MCP `ai-writers-workshop`** | `.mcp_tools/ai_writers_workshop/` (Proyek `Legenda_Lumina`) | 20 tokoh, 5 *character arcs* inti, & 3 *plotlines* BM1–BM3. |
| **Okta-Quest `.quest` (8 Graf · 15/15 Pilar + Balai + Kuil)** | `godot/data/quests_weaver/{karung_tak_bernomor,tapal_jalan_sunyi,akar_dan_dermaga,nota_cap_kuningan,buku_tandingan,gerbang_sendaru,balai_tapak_senja,lentera_kuil_retakan}.quest` | **336 node, 361 koneksi, `validation_errors = 0`** (`bm1` 42/48, `bm2` 49/55, `bm3` 41/44, `nota` 39/41, `buku` 42/44, `sendaru` 41/43, `balai` 41/43, `kuil` 41/43). |
| **Bridge & Adapter Standby-Safe** | `godot/systems/quest_weaver_bridge/{lumina_quest_bridge,lumina_quest_inventory_adapter,lumina_quest_kill_adapter}.gd` | Terhubung opsional ke `SaveService` (v5) & `JournalMenu` (sinkron `8/8` switch `VERDICT_EVENT_MAP`, prefiks `kuil_` + `balai_` + 10 prefiks lama, & `22/22` sikap `qw_bond_*`; 0 overhead saat plugin standby; lihat [`AUDIT_KESIAPAN_RUNTIME_HEXA_QUEST.md`](AUDIT_KESIAPAN_RUNTIME_HEXA_QUEST.md)). |

---

## 3. Dialog (`84 .dialogue` · `76/76` NPC Reaktif 18 Flag · `536` Cabang) & 17 Database Dunia (`306/306` Slot)

- **Dialog In-Game (`Dialogue Manager 3`):** **84 berkas** (`76` di `godot/data/dialogues/dm/` + `8` di `godot/data/dialogues/dm/quests/`), `DMCompiler 0 error`, **100% pure ASCII** (`non_ascii = 0` — 0 em/en-dash, 0 elipsis Unicode, 0 kutip melengkung), 0 jargon Inggris. **Seluruh 76/76 NPC `.dialogue` (100%)** memuat blok kondisional `~ dampak_pilihan` yang bereaksi langsung terhadap **18/18 flag Okta-Quest** (**`536` cabang reaksi**, Misi #7 di `40/76` NPC & Misi #8 di `24/76` NPC; peta lengkap di [`PETA_REAKSI_DIALOG_14_FLAG.md`](PETA_REAKSI_DIALOG_14_FLAG.md)). 11/11 NPC layanan terbuka via pita babak (`npc.gd`), 7/7 Penjaga Kota bebas leak, `godot/localization/lumina.csv` **1.748 baris** (`0` duplikat, `0` glyph tak didukung `lumina_pixel.fnt`), & `godot/systems/story/*.gd` (`6.908` baris, 0 drift).
- **18 Flag Kanonik (8 Graf `.quest` · 15/15 Tokoh Pilar + Balai Pemburu + Kuil/Katedral):**
  - **BM1 (Pajak & Pangan):** `bm1_pajak_ditinjau_istana`, `bm1_kuota_kompromi_aktif`, `bm1_jalur_pangan_terbuka`
  - **BM2 (Rantai Serpihan Kristal):** `bm2_kontrak_galih_aktif`, `bm2_jalur_tikus_disegel`, `bm2_peti_bertanda_dilacak`
  - **BM3 (Rahasia Segel & Ekologi):** `bm3_ekologi_pulih_keras`, `bm3_manifes_timur_terbuka`
  - **Misi #4 (Nota di Balik Cap Kuningan):** `bm_nota_widya_diam`, `bm_nota_bratasena_buka`
  - **Misi #5 (Buku Data Tandingan):** `bm_buku_publikasi_terbuka`, `bm_buku_protokol_terkendali`
  - **Misi #6 (Beban Gerbang Sendaru):** `bm_sendaru_reformasi_cakra`, `bm_sendaru_pasokan_gandewa`
  - **Misi #7 (Sumpah Balai Tapak Senja):** `bm_balai_mandiri_koperasi`, `bm_balai_piagam_garnisun`
  - **Misi #8 (Lentera Kuil di Atas Retakan):** `bm_kuil_rawat_warga`, `bm_kuil_jaga_katedral`
- **17 Database & Sistem Dunia Reaktif (`17 × 18 = 306/306` slot terverifikasi + `WorldEconomySim` 16 flag / `6.664` cek anti-flip):**
  1. `godot/core/warta_lumina_database.gd` — **18/18** headline koran cabang (`<= 160` kar, maks 158 kar), tampil di `readable_prop.gd` & `quest_offer_modal.gd`.
  2. `godot/core/npc_world_sim.gd` — **18/18** gelombang rumor warga lintas wilayah (`branch_rumors()`).
  3. `godot/core/district_life_database.gd` — **18/18** catatan kehidupan 5 distrik kota (`branch_district_note()`).
  4. `godot/core/interior_story_database.gd` — **18/18** entri Buku Tamu penginapan `inn` & `kinn`.
  5. `godot/core/civic_interior_database.gd` — **18/18** catatan gedung sipil (Klinik, Balai Dewan, Garnisun, Katedral).
  6. `godot/core/archive_library_database.gd` — **18/18** lampiran Arsip Akademi Cahaya.
  7. `godot/core/bond_database.gd` — **18/18** komentar 8 sekutu kunci (`144` baris) + tampilan `22/22` sikap Tokoh Pilar, Balai, & Katedral (`qw_bond_*`) di `journal_menu.gd`.
  8. `godot/core/guild_commission_database.gd` — **18/18** nota lapangan Balai Pemburu Tapak Senja.
  9. `godot/core/caravan_trade_database.gd` — **18/18** buletin kafilah, terhubung ke `caravan_station_counter.gd`.
  10. `godot/core/market_festival_database.gd` — **18/18** catatan Hari Pasar & Lentera Langit (`market_festival_rig.gd`, `festival_interactable.gd`).
  11. `godot/core/angler_guild_database.gd` — **18/18** catatan Serikat Pemancing & perairan (`fishing_spot.gd`).
  12. `godot/core/homestead_database.gd` — **18/18** refleksi batin hangat Arka di Rumah Cozy (`bed_interactable.gd`).
  13. `godot/systems/world/lived_in_props_rig.gd` — **18/18** suasana keseharian permukiman (`branch_daily_mood()` & `describe_region_daily_life()`).
  14. `godot/core/region_codex_database.gd` — **18/18** catatan perkembangan Atlas 21 wilayah (`journal_menu.gd`).
  15. `godot/core/bestiary_database.gd` — **18/18** catatan ekologi Bestiarium (`journal_menu.gd`).
  16. `godot/core/academy_activities_database.gd` — **18/18** catatan aktivitas Akademi Cahaya (`academy_activity_interactable.gd`).
  17. `godot/core/village_week_database.gd` — **18/18** kabar alun-alun mingguan Desa Lumina (`world_prop_interactable.gd`).
  *(Ditambah 3 sistem ambient — bark NPC `18/18` (`72` balon), patroli gerbang `14/14`, pelintas jalan `18/18` — serta modulator ekonomi **16 flag** di `godot/core/world_economy_sim.gd` dengan 5 penjaga anti-eksploitasi mutlak; rincian matriks lengkap di [`MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md`](MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md).)*

---

## 4. Arsitektur 50° Ortogonal Patokan Village (Batch 1 – Batch 9A)

| Batch | Cakupan | Aset & Hasil Utama | Bukti Visual (`docs/previews/`) |
| :--- | :--- | :--- | :--- |
| **Patokan Village** | Desa Lumina & 4 Desa Baru | `house_arka`, `house_cottage`, `village_well`, `village_barn`, `village_ranch` (22–28w) | `godot/assets/art/buildings/layered/` |
| **Batch 1 V2** | Gerbang, Garnisun, Gudang | 8 aset 4-layer (`gatehouse`, `gar_hall`, `gar_barracks*`, `barak_bayaran`, `garden_shed`, dll.) | `docs/previews/buildings_50deg_batch1/` |
| **Batch 2 V2** | Kompleks Akademi Cahaya | 9 bangunan `bld_main` s.d. `bld_lab_glass` | `docs/previews/buildings_50deg_batch2_academy/` |
| **Batch 3A** | Pedesaan & Kincir Angin | `village_mill` (+ `WindmillRotor` anak `Roof`), `house_a`, `house_b`, `house_c` (28–76w) | `docs/previews/buildings_50deg_batch3a/` |
| **Batch 3B** | Kota Lumina Utama | 6 bangunan + 3 `_flip` (`wide_townhouse`, `corner_l_house`, `industrial_row`, `city_service_{inn,bakery,apothecary}`, 48–80w) | `docs/previews/buildings_50deg_batch3b/` |
| **Batch 4A** | Kota Basic & Carpenter | 5 bangunan 4-layer (`city_basic_{shop,townhouse,stable,warehouse}`, `city_service_carpenter`, 41–75w) | `docs/previews/buildings_50deg_batch4a/` |
| **Batch 4B-1** | Refaktor `ModularHouse` | 5 rumah deret 2-layer `city_row_1..5` (`80×112`, 29–34w) + `building_kit.png` -> **62/62 instansi kota** | `docs/previews/buildings_50deg_batch4b1/` |
| **Batch 4B-2** | 4 Ornamen + Tenda Garnisun | `fountain` (14w), `acad_fountain` (15w), `star_pond` (19w), `yard_pergola` 2L walkable (24w), `camp_tent` 4L (20w) | `docs/previews/buildings_50deg_batch4b/` |
| **Batch 5 & 5B** | Set Benteng & Bangunan Ekstra | `sp_b_citywall_{tower,h,v,l,r}` (28–66w) + aset tambahan -> **47 Aset Master Showcase** | `docs/previews/buildings_50deg_batch5/` |
| **Batch 6 & 6B** | Sapu Bersih Prop Struktur | **127 / 127 (100%)** prop struktur aktif tajam 50° (termasuk 9 prop akhir Batch 6B & polish `sp_b_gar_dummy` 10w) | `docs/previews/buildings_50deg_batch6/` & `batch6b/` |
| **Batch 7 & Quick-Fix** | Prop Interior & Utilitas | **34 / 34 (100%)** prop interior (`int_chest`, `int_chest_open`, `int_box_small`, `int_lantern`: `8–13w`) + **123 / 123 (100%)** prop/utilitas/jembatan/transportasi (`fence_broken.png` `397->6w`) | `docs/previews/buildings_50deg_batch7/` |
| **Batch 8A** | 5 Sheet Pohon Rawa | `tree_tall_swamp{,_v2,_v3,_v4,_young}_sheet.png` dirombak in-place (`453–515 -> 19` warna diskrit, 0 `#000000`, selaras `tree_tall_sheet.png`) | `docs/previews/buildings_50deg_batch8a/` |
| **Batch 8B & 8C** | Tekstur Tanah 21 Wilayah | `gnd_kakademi_custom`, `gnd_wild_sprout` (`1.063->8w`), & `gnd_city_cobble` (`1.103->9w`) -> **100% tanah aktif 21 peta tajam & harmonis** (`45/45` Anti-Blur Guard) | `docs/previews/buildings_50deg_batch8c/` & `ground_21_wilayah_harmony_sheet.png` |
| **Batch 9A** | 10 Ornamen UI Grimoire & Combo | `grimoire_{flourish,ic_heart,cursor,ic_leaf,star4}`, `grimoire_vine_{tl,tr,bl,br}`, & `combo_pasang` (`110–1.167 -> 4–12w`, `0` semi-alpha) -> **`201/201` UI/ikon piksel tajam** | `docs/previews/ui_grimoire_batch9a/` |
| **Audit Geometri, Portal, RoofFade & Runtime** | 34 Scene + `BenuaWorld` | **0 FAIL** geometri/collision (`0` overlap), **58/58** portal 2-arah & **80/80** spawn, **`83/83` cahaya malam**, **`63/63` asap cerobong `z=8`**, **`0` celah mati walk-behind `RoofFadeArea`**, **2.449** titik kafilah `0` terhalang, & **20.930** controls uji stres Okta-Quest 5 modal `480×270` `0` bocor | [`AUDIT_ROOFFADE_YSORT_DAN_POLISH_50DEG.md`](AUDIT_ROOFFADE_YSORT_DAN_POLISH_50DEG.md) · [`AUDIT_GEOMETRI_DAN_COLLISION_50DEG.md`](AUDIT_GEOMETRI_DAN_COLLISION_50DEG.md) |
| **8 Panorama & 7 Master Showcase 1:1** | Poster 1:1 & 8 Adegan Nyata | **8 Panorama 1:1** + **Ikhtisar 4×2** ([`overview_8_panorama_50deg.png`](previews/diorama_50deg/overview_8_panorama_50deg.png)) + **7 Master Showcase 1:1** (termasuk [`comparison_5villages_and_capital_50deg.png`](previews/comparison_5villages_and_capital_50deg.png) `16/16` tajam & [`comparison_5city_districts_50deg.png`](previews/comparison_5city_districts_50deg.png) `28/28` tajam) · **`55/55` Anti-Blur Palette Guard** · **`14/14` `props/{shop_signs,farm}` tajam** | [`RINGKASAN_AUDIT_VISUAL_50DEG_LENGKAP.md`](RINGKASAN_AUDIT_VISUAL_50DEG_LENGKAP.md) & `docs/previews/diorama_50deg/` |

---

## 5. Indeks Dokumen Kanon, Matriks & Audit (`docs/`)

- **Desain, Dunia & Tokoh:** [`KAMUS_TERMINOLOGI_DAN_ATURAN_KANON.md`](KAMUS_TERMINOLOGI_DAN_ATURAN_KANON.md) · [`GAME_DESIGN.md`](GAME_DESIGN.md) · [`CHARACTER_BIBLE.md`](CHARACTER_BIBLE.md) · [`BENUA_LUMINA.md`](BENUA_LUMINA.md) · [`DUNIA_FANTASI.md`](DUNIA_FANTASI.md) · [`GEOGRAFI.md`](GEOGRAFI.md) · [`NPC_ROSTER.md`](NPC_ROSTER.md) · [`STORY_JOURNAL.md`](STORY_JOURNAL.md)
- **Gaya Visual & Penempatan:** [`ART_BIBLE.md`](ART_BIBLE.md) · [`PLACEMENT_RULES.md`](PLACEMENT_RULES.md) · [`CETAK_BIRU_BANGUNAN_50DEG_BATCH4.md`](CETAK_BIRU_BANGUNAN_50DEG_BATCH4.md) · [`RINGKASAN_AUDIT_VISUAL_50DEG_LENGKAP.md`](RINGKASAN_AUDIT_VISUAL_50DEG_LENGKAP.md)
- **Narasi, Okta-Quest 8/8, Font & Reaktivitas 18 Flag:** [`PETA_JALAN_BAB5_BENANG_MERAH.md`](PETA_JALAN_BAB5_BENANG_MERAH.md) · [`MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md`](MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md) · [`PETA_REAKSI_DIALOG_14_FLAG.md`](PETA_REAKSI_DIALOG_14_FLAG.md) · [`AUDIT_KESIAPAN_RUNTIME_HEXA_QUEST.md`](AUDIT_KESIAPAN_RUNTIME_HEXA_QUEST.md) · [`AUDIT_KEUTUHAN_DATA_NARASI_HEXA.md`](AUDIT_KEUTUHAN_DATA_NARASI_HEXA.md) · [`AUDIT_KONSISTENSI_NARASI_LORE.md`](AUDIT_KONSISTENSI_NARASI_LORE.md) · [`AUDIT_73_DIALOGUE_KANON.md`](AUDIT_73_DIALOGUE_KANON.md) · [`AUDIT_13_DATABASE_CORE_TAMBAHAN.md`](AUDIT_13_DATABASE_CORE_TAMBAHAN.md) · [`AUDIT_SYSTEMS_STORY_ZERO_DRIFT.md`](AUDIT_SYSTEMS_STORY_ZERO_DRIFT.md) · [`AUDIT_LENGKAP_LUMINA_CSV_ZERO_DRIFT.md`](AUDIT_LENGKAP_LUMINA_CSV_ZERO_DRIFT.md) · [`AUDIT_GLYPH_FONT_84_DIALOG_DAN_DB.md`](AUDIT_GLYPH_FONT_84_DIALOG_DAN_DB.md) · [`AUDIT_UI_DIALOG_BOX_DAN_CSV_FALLBACK.md`](AUDIT_UI_DIALOG_BOX_DAN_CSV_FALLBACK.md) · [`AUDIT_LAYOUT_5_MODAL_NARASI_480x270.md`](AUDIT_LAYOUT_5_MODAL_NARASI_480x270.md) · [`AUDIT_LAYOUT_UI_INTI_480x270.md`](AUDIT_LAYOUT_UI_INTI_480x270.md)
- **Audit Arsitektur 50°, Fisika & Aset Lingkungan:** [`AUDIT_FINAL_ARSITEKTUR_50DEG.md`](AUDIT_FINAL_ARSITEKTUR_50DEG.md) · [`AUDIT_ROOFFADE_YSORT_DAN_POLISH_50DEG.md`](AUDIT_ROOFFADE_YSORT_DAN_POLISH_50DEG.md) · [`AUDIT_PROP_STRUKTUR_50DEG.md`](AUDIT_PROP_STRUKTUR_50DEG.md) · [`AUDIT_INTERIOR_8_RUANGAN_50DEG.md`](AUDIT_INTERIOR_8_RUANGAN_50DEG.md) · [`AUDIT_PROPS_DAN_UTILITAS_50DEG.md`](AUDIT_PROPS_DAN_UTILITAS_50DEG.md) · [`AUDIT_SISA_ART_LINGKUNGAN_50DEG.md`](AUDIT_SISA_ART_LINGKUNGAN_50DEG.md) · [`AUDIT_GROUND_21_WILAYAH_50DEG.md`](AUDIT_GROUND_21_WILAYAH_50DEG.md) · [`AUDIT_UI_DAN_IKON_PALET_LUMINA.md`](AUDIT_UI_DAN_IKON_PALET_LUMINA.md) · [`AUDIT_SUBKIT_PESISIR_INTERIOR_DAN_HEWAN_50DEG.md`](AUDIT_SUBKIT_PESISIR_INTERIOR_DAN_HEWAN_50DEG.md) · [`AUDIT_CAHAYA_MALAM_DAN_ANIMASI_POHON_50DEG.md`](AUDIT_CAHAYA_MALAM_DAN_ANIMASI_POHON_50DEG.md) · [`AUDIT_GEOMETRI_DAN_COLLISION_50DEG.md`](AUDIT_GEOMETRI_DAN_COLLISION_50DEG.md) · [`AUDIT_PORTAL_DAN_INTERIOR_50DEG.md`](AUDIT_PORTAL_DAN_INTERIOR_50DEG.md) · [`AUDIT_PETI_SPAWNER_DAN_KORIDOR_50DEG.md`](AUDIT_PETI_SPAWNER_DAN_KORIDOR_50DEG.md) · [`AUDIT_RUNTIME_ENCOUNTER_DAN_KAFILAH_50DEG.md`](AUDIT_RUNTIME_ENCOUNTER_DAN_KAFILAH_50DEG.md) · [`RENCANA_ARSIP_47_SCENE_ORPHAN.md`](RENCANA_ARSIP_47_SCENE_ORPHAN.md)

---

## 6. Perintah Verifikasi 1-Klik (Headless Godot 4.7.2)

```bash
# 1. Impor aset baru/diperbarui tanpa jendela GUI
/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --import --quit

# 2. Jalankan penjaga regresi 7-lapis (84 dialog / 76/76 NPC reaktif, StoryDB, 8 .quest, 21 peta + 62 ModularHouse + 26 LayeredBuilding, 17 DB × 18 flag = 306 slot, ekonomi 16 flag, & 55/55 anti-blur palette guard)
/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/verify_narrative_and_buildings.gd

# 3. Simulator end-to-end 18 profil BM1-BM3 & Okta-Quest 8/8 (OKTA_8_QUESTS_PASS)
PROFILE=ALL /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/demo_quest_weaver_bm_flow.gd

# 4. Uji integrasi runtime end-to-end Okta-Quest 8/8 (LuminaQuestBridge, adapter, Save v5 round-trip -> 675 cek)
/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/sim_hepta_quest_runtime.gd
```
