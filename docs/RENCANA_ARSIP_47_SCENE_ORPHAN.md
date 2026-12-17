# Rencana Arsip & Verifikasi Ganda 47 Scene Bangunan Orphan (`godot/maps/buildings/`)

**Tanggal:** 2026-12-16  
**Auditor:** `building-audit-batch3` (Continuous Research & Execution Swarm — Siklus 11D)  
**Sumber Daftar:** §4 `docs/AUDIT_FINAL_ARSITEKTUR_50DEG.md` (47 berkas `.tscn`)  
**Cakupan Verifikasi Ganda:** Pemindaian penuh lintas seluruh `godot/` (`maps/`, `systems/`, `core/`, `tools/`, `addons/`, `ui/`, `autoload/`, `data/`, `tests/`, `resources/`) dan `tools/art/**/*.lua` (0 `.py`, **0 berkas `.tscn`/`.png` dihapus** — murni laporan siap-keputusan pemilik).

---

## 1. Ringkasan Eksekutif & Temuan Kritis

Pemindaian ganda mengonfirmasi bahwa **0 dari 47 scene orphan** tersebut dimuat oleh 21 peta aktif (`godot/maps/*.tscn`) maupun skrip runtime permainan (`godot/systems/`, `godot/core/`, `godot/autoload/`, `godot/ui/`). Catatan klarifikasi penting:
- `godot/systems/world/continent_sites.gd:696` (`building(site, "mausoleum", ...)`) secara internal memuat `res://maps/buildings/layered_%s.tscn` (`layered_mausoleum.tscn`), **bukan** `mausoleum.tscn`.
- `godot/tools/build_continent_settlements.gd` (`stall_potion`, `noble_manor`, `market_pavilion`) juga secara internal memuat `layered_%s.tscn`.
- `godot/tools/build_layered_market_stalls.gd` hanya membangun `layered_stall_*.tscn` & `layered_market_pavilion.tscn` (tidak menyentuh prefab legacy).

Namun, **verifikasi ganda menemukan 4 ranjau penting** yang wajib dijaga sebelum melakukan penghapusan/pengarsipan agar tidak merusak generator, pengujian, maupun aset aktif:
1. **Generator `godot/tools/build_world_assets.gd`** masih memiliki entri pembangun untuk **43 dari 47 scene** tersebut. Jika berkas `.tscn`/PNG dihapus tanpa membersihkan entrinya di `build_world_assets.gd`, eksekusi ulang generator akan gagal memuat tekstur atau meregenerasi ulang scene lama.
2. **`godot/tests/test_world_rigs_lifecycle_and_perf.gd:10-11`** melakukan `preload(...)` keras terhadap `house_thatch.tscn` dan `blacksmith_thatch.tscn` (`sp_house_thatch.png` ikut dipakai bersama `house_thatch_flip.tscn`).
3. **19 berkas PNG bersifat SHARED dengan aset aktif (DILARANG DIHAPUS!):**
   - **9 PNG di `godot/systems/world/modular_house.gd`** (`BASE_TEXTURES` fallback & `NightLightFx.classify_building_light_profile`): `sp_b_acad_dorm.png`, `sp_b_balaiDewan.png`, `sp_b_cityHouse1..5.png`, `sp_house_brown_cottage.png`, `sp_house_red_cottage.png`.
   - **10 PNG di `godot/assets/art/buildings/fishing_dock/*.png`**: 100% dipakai aktif oleh `fishing_dock_left.tscn` di `desa_pesisir.tscn`.
4. **5 scene berkualitas / sumber kitbash / dijaga verifier** sebaiknya **DIPERTAHANKAN** (`city_basic_stable.tscn`, `city_basic_warehouse.tscn`, `layered_dairy_house.tscn`, `swamp_hermit_hut.tscn`, `watermill.tscn`).

---

## 2. Ringkasan Klasifikasi 47 Scene & Penghematan Disk

| Kategori | Jumlah `.tscn` | Ukuran `.tscn` | PNG Eksklusif Dapat Dihemat (+ `.import`) | Total Hemat Disk | Rekomendasi |
|---|---:|---:|---:|---:|---|
| **A1. Aman Arsip Instan (0 Ref Total)** | **1** | `7,0 KB` | `0` PNG (`0,0 KB` — 10 PNG *shared*) | **`7,0 KB`** | Arsipkan/hapus `.tscn` kapan saja (0 edit skrip) |
| **A2. Aman Arsip Setelah Prune `build_world_assets.gd`** | **39** | `34,9 KB` | `25` PNG (`836,0 KB` + `23,7 KB` `.import`) | **`894,6 KB`** | Prune entri legacy di `build_world_assets.gd`, lalu arsipkan 39 `.tscn` + 25 PNG eksklusif |
| **B1. Terkunci `preload()` Suite Tes** | **2** | `1,9 KB` | `2` PNG (`25,9 KB` + `1,9 KB` `.import`) | **`29,7 KB`** | Pertahankan, atau migrasikan 2 baris `test_world_rigs_lifecycle_and_perf.gd:10-11` lebih dulu |
| **B2. Sumber Bahan Kitbash Aseprite Lua** | **1** | `3,0 KB` | `4` PNG (`10,8 KB` + `3,9 KB` `.import`) | `0 KB` *(simpan)* | **WAJIB PERTAHANKAN** (`dairy_house_*` bahan baku Batch 2 & 3B) |
| **C. Kandidat Reuse Peta Masa Depan (50° / Multi-Layer)** | **4** | `10,2 KB` | `18` PNG (`145,3 KB` + `17,4 KB` `.import`) | `0 KB` *(simpan)* | **PERTAHANKAN** untuk ekspansi peta (2 di antaranya Batch 4A baru & dicek `verify_narrative_and_buildings.gd`) |
| **TOTAL TERVERIFIKASI** | **47** | **`57,0 KB`** | **`49` PNG (`1.018,0 KB` + `47,0 KB`)** | **`901,6 KB` (A1+A2) / `931,3 KB` (+B1)** | **~0,91 MB** dapat dihemat aman tanpa merusak 1 pun peta/runtime/kitbash |

*(Catatan: `sp_house_thatch.png` `10,9 KB` dipakai bersama `house_thatch_flip.tscn` di A2 dan `house_thatch.tscn` di B1, sehingga baru dihitung penuh ketika B1 ikut dimigrasikan — total A1+A2+B1 = `42 .tscn` + `27 PNG` + `.import` = **`931,3 KB`** / **`0,91 MB`**.)*

---

## 3. Rincian Lengkap Per Kategori

### Kategori A — Aman Diarsipkan / Dihapus (`40` Scene `.tscn`)

#### A1. 0 Referensi Total di Seluruh Repo (`1` Scene)
| Scene `.tscn` | Ukuran | Referensi Repo | Status Tekstur PNG |
|---|---:|---|---|
| `fishing_dock.tscn` | `7,0 KB` | **0 (NONE)** | **DILARANG hapus PNG** — 10 PNG `assets/art/buildings/fishing_dock/*.png` dipakai aktif oleh `fishing_dock_left.tscn` (`desa_pesisir.tscn`). Hanya berkas `.tscn`-nya yang orphan. |

#### A2. 0 Referensi Peta & Runtime — Hanya Tercatat di Generator `build_world_assets.gd` (`39` Scene)
*(Sebagian ID juga disebut secara string-only di `addons/lumina_prefab_stamp/prefab_catalog.gd` untuk pengelompokan editor dan `tests/run_tests.gd:2303-2304` untuk cek string `NightLightFx.is_lit_building_path`, keduanya **tidak** memuat berkas `.tscn` dari disk.)*

| No | Scene `.tscn` | Ukuran | Pengganti Aktif 50° | Tekstur PNG Eksklusif yang Aman Diarsipkan | Tekstur PNG *Shared* (**JANGAN HAPUS**) |
|---:|---|---:|---|---|---|
| 1 | `acad_dorm.tscn` | `0,9 KB` | `bld_house` (Batch 2) | — | `sp_b_acad_dorm.png` (`modular_house.gd`) |
| 2 | `acad_gate.tscn` | `0,7 KB` | `kakademi` Batch 2 | `sp_b_acad_gate.png` (`10,3 KB`) | — |
| 3 | `acad_greenhouse.tscn` | `1,0 KB` | `bld_greenhouse` (Batch 2) | `sp_b_acad_greenhouse.png` (`41,1 KB`) | — |
| 4 | `academy.tscn` | `0,9 KB` | `bld_main` (Batch 2) | `sp_b_academy.png` (`85,7 KB`) | — |
| 5 | `arena_hall.tscn` | `1,0 KB` | `layered_kbw_arena.tscn` | `sp_b_arena_hall.png` (`29,5 KB`) | — |
| 6 | `balai_dewan.tscn` | `1,0 KB` | `layered_balai_dewan.tscn` | — | `sp_b_balaiDewan.png` (`modular_house.gd`) |
| 7 | `cathedral.tscn` | `0,9 KB` | `layered_cathedral.tscn` | `sp_b_cathedral.png` (`35,0 KB`) | — |
| 8 | `city_academy_dorm.tscn` | `1,1 KB` | `bld_house` (Batch 2) | `sp_city_academy_kit.png` (`184,7 KB`, shared 8–11) | — |
| 9 | `city_academy_gate.tscn` | `0,9 KB` | `kakademi` Batch 2 | *(sama: `sp_city_academy_kit.png`)* | — |
| 10 | `city_academy_library.tscn` | `1,1 KB` | `bld_library` (Batch 2) | *(sama: `sp_city_academy_kit.png`)* | — |
| 11 | `city_academy_main.tscn` | `1,1 KB` | `bld_main` (Batch 2) | *(sama: `sp_city_academy_kit.png`)* | — |
| 12 | `market_pavilion.tscn` | `0,6 KB` | `layered_market_pavilion.tscn` | `sp_b_market_pavilion.png` (`9,1 KB`) | — |
| 13 | `market_stall.tscn` | `0,6 KB` | `layered_stall_*.tscn` | `sp_b_i_market.png` (`8,9 KB`) | — |
| 14 | `mausoleum.tscn` | `0,6 KB` | `layered_mausoleum.tscn` | `sp_b_mausoleum.png` (`12,9 KB`) | — |
| 15 | `mine_entrance.tscn` | `1,0 KB` | `layered_kbw_mine.tscn` | `sp_b_mine_entrance.png` (`17,4 KB`) | — |
| 16 | `noble_manor.tscn` | `1,0 KB` | `layered_noble_manor.tscn` | `sp_b_noble_manor.png` (`58,0 KB`) | — |
| 17 | `stall_butcher.tscn` | `0,6 KB` | `layered_stall_butcher.tscn` | `sp_b_stall_butcher.png` (`16,3 KB`) | — |
| 18 | `stall_food.tscn` | `0,6 KB` | `layered_stall_food.tscn` | `sp_b_stall_food.png` (`14,1 KB`) | — |
| 19 | `stall_potion.tscn` | `0,6 KB` | `layered_stall_potion.tscn` | `sp_b_stall_potion.png` (`14,7 KB`) | — |
| 20 | `stall_scroll.tscn` | `0,6 KB` | `layered_stall_scroll.tscn` | `sp_b_stall_scroll.png` (`14,7 KB`) | — |
| 21 | `stall_weapon.tscn` | `0,6 KB` | `layered_stall_weapon.tscn` | `sp_b_stall_weapon.png` (`15,8 KB`) | — |
| 22 | `tavern.tscn` | `0,9 KB` | `city_service_inn.tscn` (Batch 3B) | `sp_b_tavern.png` (`62,8 KB`) | — |
| 23 | `city_house_1.tscn` | `0,9 KB` | `ModularHouse` `city_row_1` | — | `sp_b_cityHouse1.png` (`modular_house.gd`) |
| 24 | `city_house_2.tscn` | `0,9 KB` | `ModularHouse` `city_row_2` | — | `sp_b_cityHouse2.png` (`modular_house.gd`) |
| 25 | `city_house_3.tscn` | `0,9 KB` | `ModularHouse` `city_row_3` | — | `sp_b_cityHouse3.png` (`modular_house.gd`) |
| 26 | `city_house_4.tscn` | `0,9 KB` | `ModularHouse` `city_row_4` | — | `sp_b_cityHouse4.png` (`modular_house.gd`) |
| 27 | `city_house_5.tscn` | `0,9 KB` | `ModularHouse` `city_row_5` | — | `sp_b_cityHouse5.png` (`modular_house.gd`) |
| 28 | `house_brown.tscn` | `1,0 KB` | `house_a/b/c` (Batch 3A) | — | `sp_house_brown_cottage.png` (`modular_house.gd`) |
| 29 | `house_proto.tscn` | `1,0 KB` | Prototipe lama | `sp_house_proto.png` (`6,0 KB`) | — |
| 30 | `house_red.tscn` | `1,0 KB` | `house_a/b/c` (Batch 3A) | — | `sp_house_red_cottage.png` (`modular_house.gd`) |
| 31 | `house_thatch_flip.tscn` | `1,0 KB` | `house_a/b/c` (Batch 3A) | *(tunggu B1: `sp_house_thatch.png` `10,9 KB`)* | — |
| 32 | `house_thatch_l.tscn` | `1,0 KB` | `corner_l_house` (Batch 3B) | `sp_house_thatch_l.png` (`20,1 KB`, shared 32–33) | — |
| 33 | `house_thatch_l_flip.tscn` | `1,0 KB` | `corner_l_house_flip` (Batch 3B) | *(sama: `sp_house_thatch_l.png`)* | — |
| 34 | `blacksmith.tscn` | `1,0 KB` | `layered_kbw_blacksmith.tscn` | `sp_blacksmith_forge.png` (`17,6 KB`) | — |
| 35 | `blades.tscn` | `0,9 KB` | `layered_stall_weapon.tscn` | `sp_b_blades.png` (`2,3 KB`) | — |
| 36 | `city_fountain_landmark.tscn` | `1,5 KB` | `fountain.tscn` (Batch 4B-2) | `sp_city_landmark_fountain_flowers_anim.png` (`46,8 KB`) | — |
| 37 | `gar_pen.tscn` | `0,6 KB` | Tidak terpakai (legacy AI) | `sp_b_gar_pen.png` (`20,5 KB`) | — |
| 38 | `gar_stable.tscn` | `1,0 KB` | `city_basic_stable.tscn` (Batch 4A) | `sp_b_gar_stable.png` (`54,1 KB`) | — |
| 39 | `prison_block.tscn` | `1,0 KB` | Tidak terpakai (legacy AI) | `sp_b_prison_block.png` (`37,7 KB`) | — |

---

### Kategori B — Dipakai Test / Bahan Kitbash (PERTAHANKAN / Migrasi Dulu) (`3` Scene `.tscn`)

| Scene `.tscn` | Ukuran | Referensi Aktif di Repo | Aksi Aman |
|---|---:|---|---|
| `house_thatch.tscn` | `0,9 KB` | `godot/tests/test_world_rigs_lifecycle_and_perf.gd:10` (`preload`), `build_world_assets.gd` | Pertahankan sampai baris `preload` di test diarahkan ke `house_a.tscn`; setelah itu bisa diarsipkan bersama `sp_house_thatch.png` (`10,9 KB`). |
| `blacksmith_thatch.tscn` | `1,0 KB` | `godot/tests/test_world_rigs_lifecycle_and_perf.gd:11` (`preload`), `build_world_assets.gd` | Pertahankan sampai baris `preload` di test diarahkan ke `layered_kbw_blacksmith.tscn`; setelah itu bisa diarsipkan bersama `sp_blacksmith_thatch.png` (`15,0 KB`). |
| `layered_dairy_house.tscn` | `3,0 KB` | 4 PNG `dairy_house_*.png` (`10,8 KB`) dipakai langsung oleh `tools/art/buildings_50deg/build_batch2_v2_handcrafted.lua` & `build_batch3b_city_handcrafted.lua` | **WAJIB PERTAHANKAN** sebagai perpustakaan komponen 1:1 etalase & jendela Village. |

---

### Kategori C — Kandidat Reuse Peta Masa Depan (PERTAHANKAN) (`4` Scene `.tscn`)

| Scene `.tscn` | Ukuran | Aset PNG | Status Kualitas & Referensi | Potensi Penempatan Masa Depan |
|---|---:|---|---|---|
| `city_basic_stable.tscn` | `2,2 KB` | 4-layer Batch 4A (`12,4 KB`, `41` warna) | **Lulus 50° 4-Layer** (`verify_narrative_and_buildings.gd` aktif memvalidasinya!) | `desa_ternak.tscn` (kandang kafilah Juragan Mahesa), `road.tscn`, atau `kgate.tscn`. |
| `city_basic_warehouse.tscn` | `2,7 KB` | 4-layer Batch 4A (`23,4 KB`, `67` warna) | **Lulus 50° 4-Layer** (`verify_narrative_and_buildings.gd` aktif memvalidasinya!) | `desa_pesisir.tscn` (gudang dermaga), `kbawah.tscn`, atau `kpasar.tscn`. |
| `swamp_hermit_hut.tscn` | `3,1 KB` | 4-layer rawa (`33,1 KB`) | **4-Layer `LayeredBuilding`** (4 PNG dirujuk `godot/tests/test_swamp_redesign.gd`) | `swamp.tscn` (pondok Pertapa Sura / pos ekspedisi rawa). |
| `watermill.tscn` | `2,2 KB` | 6 PNG animasi kincir air (`93,9 KB`) | Multi-bagian beranimasi (`rotation.png`, `ripples.png`) | `river.tscn` atau `desa_pertanian.tscn` (kincir air tepi Sungai Senja setelah audit warna 50°). |

---

## 4. Prosedur Eksekusi Aman (Bila Pemilik Menyetujui Pembersihan)

1. **Langkah 1 (Opsional — Instan, 0 Risiko):** Hapus `godot/maps/buildings/fishing_dock.tscn` saja (**jangan** sentuh folder `assets/art/buildings/fishing_dock/`).
2. **Langkah 2 (Penghematan Utama ~`894,6 KB`):**
   - Hapus 39 entri pembangun legacy pada `godot/tools/build_world_assets.gd` (dan rapikan nama legacy di `prefab_catalog.gd` bila diinginkan).
   - Pindahkan (atau hapus) 39 berkas `.tscn` Kategori A2 + **25 berkas PNG eksklusif** (dan `.png.import`-nya) di kolom "Tekstur PNG Eksklusif" — **wajib lewati 9 PNG `modular_house.gd`** serta `sp_house_thatch.png` bila Kategori B1 belum dimigrasikan.
3. **Langkah 3 (Opsional +`29,7 KB`):** Ganti 2 `preload` di `godot/tests/test_world_rigs_lifecycle_and_perf.gd:10-11` ke `house_a.tscn` & `layered_kbw_blacksmith.tscn`, lalu arsipkan `house_thatch.tscn`, `blacksmith_thatch.tscn`, `sp_house_thatch.png`, & `sp_blacksmith_thatch.png`.
4. **Langkah 4 (Verifikasi Wajib Pasca-Pembersihan):** Jalankan `/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --import --quit` diikuti `/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/verify_narrative_and_buildings.gd` — wajib kembali `VERIFY_ALL_PASS (failures=0)`.
