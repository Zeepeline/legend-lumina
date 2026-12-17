# Ringkasan Konsolidasi Akhir Audit & Redesign Visual 50° Ortogonal — Legenda Lumina

**Tanggal Konsolidasi:** 2026-12-17  
**Pelaksana:** `building-batch3b-city` & `building-audit-batch3` (100% Aseprite Lua + Aseprite MCP + Godot 4.7.2 Headless, **0 `.py` aset**, **0 live `opengl3`**)  
**Patokan Mutlak:** Proyeksi **50° ortogonal** + palet hangat & outline `#360501` identik `house_arka` / `house_cottage` (Desa Lumina), arsitektur 4-layer `LayeredBuilding` (`PorchFloor`, `Body`, `FrontRailing`, `Roof` `z=7`, `RoofFade 0.32`).

---

## 1. Status Global Audit Visual (> 1.340 PNG Terpindai)

| Domain Aset (`godot/assets/…`) | Jumlah PNG Diaudit | Status Ketajaman | Sisa Aset Piksel Aktif Blur | Dokumen Audit Rinci |
|---|---:|---|---:|---|
| **Bangunan 50° (`buildings/layered/`, `buildings/`, `academy/`)** | 439 | **100% tajam** (47 bangunan/struktur hand-crafted Batch 1–5B) | **0** | `docs/AUDIT_FINAL_ARSITEKTUR_50DEG.md` |
| **Prop Struktur & Interior (`props/**`, `interior/**`)** | 238 | **100% tajam** (`127/127` prop struktur, `34/34` interior, `123/123` utilitas) | **0** | `docs/AUDIT_PROP_STRUKTUR_50DEG.md` |
| **Alam & Rawa Mendalam (`nature/`, `swamp/`)** | 181 | **134/134 aset aktif = 100% tajam** (`2–54w`, `0` `#000000`; `47/47` `swamp/*` tajam; 3 statis pohon *legacy* `>100w` `ZERO_CALLERS_IN_GODOT`) | **0** | `docs/AUDIT_NATURE_DAN_SWAMP_50DEG.md` |
| **World Encounters, Monumen, Altar Kristal & `continent_sites.gd`** | 85 | **85/85 = 100% tajam** (`3–53w`, `0` `#000000`, `8/8` `world/encounters/`, `20/20` monumen/altar, `57/57` prop situs) | **0** | `docs/AUDIT_WORLD_LANDMARKS_DAN_ENCOUNTERS_50DEG.md` |
| **Jembatan, Transportasi & Sisa Lingkungan (`bridges/`, `transport/`)** | 195 | **100% tajam** (termasuk 5 sheet pohon rawa Batch 8A `19w`) | **0** | `docs/AUDIT_SISA_ART_LINGKUNGAN_50DEG.md` |
| **Tekstur Tanah 21 Peta (`ground/`)** | 30 | **100% tekstur aktif tajam** (Batch 8B `28w` + Batch 8C `8w`/`9w`; `lumina_tileset` fondasi Sprout utuh) | **0** | `docs/AUDIT_GROUND_21_WILAYAH_50DEG.md` |
| **Sub-Kit Pesisir/Pasar, Interior Tambahan, `fx/building_life/`, `animals/`** | 197 | **197/197 = 100% tajam** (`3–35w`, `0` `#000000`, `0` semi-alpha; seluruh `7/7` `fx/` ada di `fx/building_life/`) | **0** | `docs/AUDIT_SUBKIT_PESISIR_INTERIOR_DAN_HEWAN_50DEG.md` |
| **Sudut Akhir `props/shop_signs/` (`8/8`) & `props/farm/` (`6/6`)** | 14 | **14/14 = 100% tajam** (`2–27w`, `0` `#000000`, `0` semi-alpha; `0` file `fx/` di luar `building_life/`) | **0** | Audit Read-Only Siklus 49B (`shop_sign_rig.gd`, `farm_work.gd`, `farm_bed.gd`) |
| **UI & Ikon (`art/ui/**`, `icons/`)** | 205 | **201/201 aset piksel tajam** (Batch 9A `4–12w`, `0` semi-alpha; 4 ilustrasi/launcher OS wajar utuh) | **0** | `docs/AUDIT_UI_DAN_IKON_PALET_LUMINA.md` |
| **Fisika & Geometri 34 Scene (`21` peta + `13` interior)** | 34 scene | `npc_embedded=0`, `spot_bad=0`, `58/58` portal 2-arah, `80/80` spawn bebas, `29/29` peti bebas, `0` overlap 3 geseran 50° | **0** | `docs/AUDIT_GEOMETRI_DAN_COLLISION_50DEG.md`, `docs/AUDIT_PORTAL_DAN_INTERIOR_50DEG.md`, `docs/AUDIT_NPC_DAN_INTERACTABLE_50DEG.md`, `docs/AUDIT_PETI_SPAWNER_DAN_KORIDOR_50DEG.md`, `docs/AUDIT_RUNTIME_ENCOUNTER_DAN_KAFILAH_50DEG.md` |
| **Penjaga Regresi Otomatis (`verify_narrative_and_buildings.gd`)** | 45 PNG guard | **LULUS `45/45` (`VERIFY_ALL_PASS failures=0`)** | **0** | `godot/tools/verify_narrative_and_buildings.gd` |
| **Total Cakupan Visual** | **> 1.340 PNG** | **100% Konsisten Gaya Village 50°** | **0 aset piksel aktif blur tersisa** | — |

---

## 2. Kronologi Ringkas Redesign Hand-Crafted (Batch 1 – Batch 9A)

| Batch | Cakupan Aset | Skrip Aseprite Lua (0 `.py`) | Perubahan Palet / Hasil Utama |
|---|---|---|---|
| **Batch 1 V2** | 4 bangunan Garnisun & Desa (`gar_hall`, `gar_barracks`, `gatehouse`, `garden_shed`) | `build_batch1_v2_handcrafted.lua` | 4-layer 50° hand-crafted kitbash 1:1 |
| **Batch 2 V2** | 9 gedung Kampus Akademi Cahaya (`bld_*`) | `build_batch2_v2_academy.lua` | Atap genteng biru Akademi + fondasi batu kapur 50° |
| **Batch 3A** | 4 bangunan Desa (`village_mill`, `house_a`, `house_b`, `house_c`) | `build_batch3a_village_handcrafted.lua` | 4-layer 50° selaras `house_arka` / `house_cottage` |
| **Batch 3B** | 6 bangunan Kota + 3 `_flip` (`wide_townhouse`, `corner_l_house`, `industrial_row`, `city_service_{inn,bakery,apothecary}`) | `build_batch3b_city_handcrafted.lua` | 24 layer PNG + 9 `.tscn` + bersih 13 peta |
| **Batch 4A–4B** | 5 `city_basic_*` + `city_service_carpenter`, 5 `city_row_1..5`, `yard_pergola`, `camp_tent`, `fountain`, `sp_b_acad_fountain`, `sp_b_star_pond` | `build_batch4*_handcrafted.lua` | Seluruh deret kota & alun-alun tajam 1:1 |
| **Batch 5 & 5B** | 5 benteng kota `sp_b_citywall_*` + `watermill` & `swamp_hermit_hut` | `build_batch5*_handcrafted.lua` | Tembok kota menyatu 0 px ke `gatehouse` + kincir air & gubuk rawa |
| **Batch 6 & 6B** | 14 prop Garnisun & Akademi (`sp_b_gar_*`, `sp_b_acad_*`, `terrace_front.png`) | `build_batch6*_handcrafted.lua` | `127/127` prop struktur tajam `<= 40` warna |
| **Batch 7** | 4 prop interior (`int_chest{,_open}`, `int_box_small`, `int_lantern`) + quick-fix `fence_broken.png` | `build_batch7_interior_props_handcrafted.lua` | `34/34` interior & pagar desa tajam (`6–13w`) |
| **Batch 8A** | 5 spritesheet pohon rawa 8-frame (`tree_tall_swamp{,_v2,_v3,_v4,_young}_sheet.png`) | `build_batch8a_swamp_trees_handcrafted.lua` | `453–515 -> 19` warna, 0 `#000000`, 0 semi-alpha, `BATCH8A_PROBE_DONE failures=0` |
| **Batch 8B** | Lantai distrik Akademi `gnd_kakademi_custom.png` (`1408×992`) | `build_batch8b_kakademi_ground.lua` | `1.189 -> 28` warna (hijau neon `#72e521` -> rumput & batu kapur kota), `BATCH8B_PROBE_DONE failures=0` |
| **Batch 8C** | 2 tekstur tanah aktif `sprout_overworld.tres` (`gnd_wild_sprout.png`, `gnd_city_cobble.png`) | `build_batch8c_ground_tiles.lua` | `1.063 -> 8w` & `1.103 -> 9w`, seamless 100%, `BATCH8C_PROBE_DONE failures=0` |
| **Batch 9A** | 10 ornamen UI Grimoire & `combo/combo_pasang.png` | `build_batch9a_ui_grimoire_crisp.lua` | `110–1.167 -> 4–12` warna, `0` semi-alpha (`201/201` UI piksel tajam), `BATCH9A_PROBE_DONE failures=0` |

---

## 3. Indeks 8 Panorama 1:1, 9 Master Showcase & Proof, & 19 Lembar Bukti

### A. 8 Panorama 1:1 Exact Pixel & Lembar Ikhtisar 4×2 (`docs/previews/diorama_50deg/`)
- **Lembar Ikhtisar 4×2 (Semua 8 Wajah Benua Lumina):** `docs/previews/diorama_50deg/overview_8_panorama_50deg.png` (`1636×594`, nearest-neighbor tajam 0% distorsi dari seluruh 8 Panorama 50°)
1. `docs/previews/diorama_50deg/panorama_1_desa_lumina.png` — Desa Lumina & Ladang Barat (`1120×650`, 7 bangunan 4-layer)
2. `docs/previews/diorama_50deg/panorama_2_gerbang_benteng.png` — Gerbang Selatan & Alun-Alun Garnisun (`1152×664`, tembok + gatehouse + barak + tenda)
3. `docs/previews/diorama_50deg/panorama_3_koridor_pasar.png` — Koridor Pasar & Permukiman (`1260×640`, Batch 3B + 5 `city_row` + pergola)
4. `docs/previews/diorama_50deg/panorama_4_akademi_cahaya.png` — Kampus Akademi Cahaya (`1220×708`, 9 gedung + latar Batch 8B `28w` + `terrace_front` + 6 `sp_b_acad_lamp`)
5. `docs/previews/diorama_50deg/panorama_5_sungai_dan_rawa.png` — Jalur Sungai Senja & Rawa Senja (`1140×620`, `watermill` + `swamp_hermit_hut` + 5 varian pohon rawa Batch 8A `19w`)
6. `docs/previews/diorama_50deg/panorama_6_ibu_kota_dan_pedesaan.png` — Ibu Kota, Pos Kafilah & Pedesaan (`1280×720`, latar Batch 8C `8w`/`9w` + 11 aset Batch 3A/4A/4B)
7. `docs/previews/diorama_50deg/panorama_7_desa_pesisir_dan_pasar.png` — Desa Pesisir Teluk Karang & Kios Pasar Desa (`1280×720`, `rumah_pesisir`, `pesisir_b`, `fishing_dock` utuh, 6 kios `village_market`, `boat_trade`, `tree_coconut`, ikan teluk)
8. `docs/previews/diorama_50deg/panorama_8_kuil_dan_monumen_lumina.png` — Kuil Danau Cermin, Alun-Alun Monumen Pendiri & Reruntuhan Kuno Aurel (`1280×720`, `45` aktor 1:1: `Founder Statue`, `City Fountain`, `Lake Shrine`, `Mausoleum`, `Swamp Ruin Arch`, `Dragon Statue`, `Altar Lumina`, `Aurel Pillar`, `Mirror Lantern`, kristal gua/violet, `Runestone`, & `tree_tall_sheet` di atas latar Batch 8C `8w`/`9w`)

### B. 9 Master Showcase & Proof 1:1 + Lembar Harmoni
- `docs/previews/buildings_50deg_master_showcase.png` — Showcase 1:1 bangunan 50° utama
- `docs/previews/buildings_50deg_props_and_nature_showcase.png` — Showcase 1:1 **24 aset pasca-Batch 5B** (Batch 6, 6B, 7, 8A + patokan `tree_tall_sheet`)
- `docs/previews/interiors_13_ruangan_50deg_showcase.png` — Showcase 1:1 **seluruh 13 ruangan interior aktif** (`25–35w`) + 4 prop Batch 7 (`8–13w`, `1368×1318`, 0 resize/blur)
- `docs/previews/world_landmarks_and_crystals_50deg_showcase.png` — Showcase 1:1 **6 monumen/gerbang 50°, `8/8` `world/encounters/`, Altar Kristal Lumina, & 20 prop khas `continent_sites.gd`** (`1160×786`, 0 resize/blur)
- `docs/previews/ground_21_wilayah_harmony_sheet.png` — Lembar kontak 1:1 crop `128×128` × 21 tekstur tanah
- `docs/previews/comparison_5villages_and_capital_50deg.png` — **Master Showcase #6:** Perbandingan 1:1 berdampingan seluruh **5 Desa (`village`, `desa_pertanian`, `desa_rempah`, `desa_ternak`, `desa_pesisir`) & Ibu Kota Kerajaan (`ibu_kota`)** terhadap patokan emas `house_arka` & `house_cottage` (`1500×1206`, `16/16` bangunan unik `14–103w`, `0` `#000000`, garis lantai sejajar)
- `docs/previews/comparison_5city_districts_50deg.png` — **Master Showcase #7 (FINAL):** Perbandingan 1:1 berdampingan seluruh **5 Distrik Kota Lumina (`kgate`, `kpasar`, `kpermukiman`, `kbawah`, `kakademi`)** terhadap patokan emas `house_arka` & `house_cottage` (`1720×1520`, `28/28` bangunan unik `24–110w`, `0` `#000000`, garis lantai sejajar)
- `docs/previews/layered_4layer_anatomy_50deg_proof.png` — **Master Proof #8A:** Anatomi 4-layer terpisah (`PorchFloor` | `Body` | `FrontRailing` | `Roof` | `Komposit 1:1`) dari 6 bangunan ikonik lintas batch (`village_mill`, `wide_townhouse`, `corner_l_house`, `industrial_row`, `swamp_hermit_hut`, `watermill`) — bukti instan Aturan #10 `AGENTS.md`
- `docs/previews/night_lights_50deg_showcase.png` — **Master Proof #8B:** Pratinjau 1:1 **Siang (`12:00`) vs Malam Hangat (`22:00`)** untuk 6 bangunan berjendela hasil Siklus 44A (`house_cottage` `182 px`, `gatehouse` `252 px`, `city_service_bakery` `201 px`, `city_service_apothecary` `231 px`, `perm_manor` `929 px`, `village_mill` `407 px` — masker identik `night_light_fx.gd`)

### C. 19 Lembar Bukti Before / After (`docs/previews/`)
- Batch 1–5B (Bukti #1–#11): `buildings_50deg_batch1_v2/`, `buildings_50deg_batch2_v2/`, `buildings_50deg_batch3a/`, `buildings_50deg_batch3b/`, `buildings_50deg_batch4a/`, `buildings_50deg_batch4b1/`, `buildings_50deg_batch4b2/`, `buildings_50deg_batch5/`, `buildings_50deg_batch5b/`
- Batch 6–7 (Bukti #12–#14): `buildings_50deg_batch6/`, `buildings_50deg_batch6b/`, `buildings_50deg_batch7/`
- Batch 8A (Bukti #15): `buildings_50deg_batch8a/comparison_before_after_batch8a.png` & `swamp_sheets_full_1x.png`
- Batch 8B (Bukti #16): `buildings_50deg_batch8b/comparison_full_before_after_batch8b.png` & `comparison_crops_1x1_batch8b.png`
- Showcase Prop & Alam (Bukti #17): `buildings_50deg_props_and_nature_showcase.png`
- Batch 8C (Bukti #18): `buildings_50deg_batch8c/comparison_before_after_batch8c.png` & `ground_21_wilayah_harmony_sheet.png`
- Batch 9A UI Grimoire & Combo (Bukti #19): `ui_grimoire_batch9a/comparison_before_after_batch9a.png`

---

## 4. Daftar Aset Legacy / Orphan Aman Diarsipkan (Tidak Dihapus Saat Ini)

Seluruh daftar berikut **tidak lagi direferensikan oleh satu pun dari 34 scene aktif**, sehingga aman diarsipkan pada fase pemangkasan `.pck` rilis Android/macOS (0 dampak visual di game):

1. **13 berkas `gnd_*_custom.png` legacy + 3 pad/grass non-aktif di `godot/assets/art/ground/` (`~5,1 MB`):**
   - `gnd_{village,kgate,kpasar,kpermukiman,kbawah,forest,deepwood,river,meadow,swamp,snow,lake,road}_custom.png` (termasuk `gnd_village_custom.png` 81% neon `#81eb1f`), plus `acad_grass_pad.png`, `sprout_grass_pad.png` (99,3% neon), `gnd_grass_dark.png`.
   - *(Pertahankan `gnd_kakademi_custom.png`, `gnd_wild_sprout.png`, `gnd_city_cobble.png`, `lumina_tileset.png`, & seluruh aset aktif!)*
2. **21 PNG bangunan legacy & 47 scene `.tscn` orphan di `godot/assets/art/buildings/` & `godot/maps/buildings/`:**
   - Tercatat rinci pada `docs/AUDIT_SISA_ART_LINGKUNGAN_50DEG.md` §2-A (catatan: ganti dulu 3 fallback tak terpakai di `modular_house.gd` `BASE_TEXTURES[10, 11, 13]` sebelum memindahkan `sp_b_acad_dorm`, `sp_b_gar_barracks`, `sp_b_balaiDewan`).
3. **111 berkas PNG kit cadangan non-aktif (sudah tajam `3–35w`) di `village_market/`, `interior/{prop_kit,tavern,modular_props}/`:**
   - Tercatat pada `docs/AUDIT_SUBKIT_PESISIR_INTERIOR_DAN_HEWAN_50DEG.md` §3 — opsional dipertahankan jika direncanakan untuk ekspansi dekorasi interior masa depan.
4. **3 berkas pohon statis 1-frame *legacy* non-aktif (`ZERO_CALLERS_IN_GODOT`) di `godot/assets/art/nature/`:**
   - `tree_pine.png` (`1.925w`), `tree_tall_swamp.png` (`515w`), `tree_tall_swamp_young.png` (`453w`) — ketiganya sudah digantikan 100% oleh `*_sheet.png` animasi tajam (`16–19w`); tercatat pada `docs/AUDIT_NATURE_DAN_SWAMP_50DEG.md` §3.
5. **12 berkas PNG prototipe utilitas desa (`104 KB`, `24` berkas termasuk `.import`) di `godot/assets/art/buildings/prototypes/village_utilities_v2/` + 3 `.tscn` di `godot/maps/buildings/prototypes/`:**
   - `barn_*`, `mill_*`, `well_*` hanya dirujuk oleh `village_utility_{barn,mill,well}.tscn`, yang ketiganya memiliki **`0` pemanggil aktif (`ZERO_ACTIVE_CALLERS_OF_PROTOTYPE_SCENES`)** di seluruh 34 scene aktif & `systems/` (sudah digantikan penuh oleh `layered_village_barn`, `layered_village_mill` Batch 3A, & sumur desa aktif).
