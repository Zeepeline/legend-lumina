# Audit Menyeluruh Bangunan 50° Ortogonal & Cetak Biru Redesign Batch 3

**Tanggal Audit:** 2026-12-16  
**Auditor:** `building-audit-batch3` (Continuous Research & Execution Swarm — Siklus 1)  
**Cakupan:** Seluruh 21 peta luar ruangan aktif (`godot/maps/*.tscn`), bangunan `res://maps/buildings/*.tscn`, aset `res://assets/art/buildings/`, serta perpustakaan komponen hand-crafted `godot/assets/art/buildings/layered/`.  
**Patokan Mutlak (Gold Standard):** Bangunan asli Desa Lumina — `house_arka_*.png` (`295×277`) & `house_cottage_*.png` (`200×220`) di `godot/assets/art/buildings/layered/`:
- Proyeksi **50° ortogonal** (fasad depan datar horizontal 100%, tanpa sudut isometrik miring ke belakang/bawah).
- Piksel tangan tajam (`TEXTURE_FILTER_NEAREST`), outline hangat gelap `#360501` / `#2e1e22`, palet diskrit **38–110 warna** (bukan resize blur bergradasi ratusan warna).
- Struktur **4 layer `LayeredBuilding`**: `PorchFloor` (`z_index = -1`), `Body` (`StaticBody2D`, Y-sorted), `FrontRailing` (`StaticBody2D`, Y-sorted), `Roof` (`z_index >= 7` via `LayeredBuilding.ROOF_MIN_Z`, memudar `0.32` saat pemain di `RoofFadeArea`).

---

## 1. Ringkasan Eksekutif & Temuan Kritis

Dari pemindaian seluruh 19 wilayah benua aktif + 2 lokasi khusus (`village`, `kgate`, `kpasar`, `kpermukiman`, `kbawah`, `kakademi`, `ibu_kota`, `desa_pertanian`, `desa_rempah`, `desa_ternak`, `desa_pesisir`, `meadow`, `road`, `river`, `lake`, `deepwood`, `forest`, `swamp`, `snow`, `cave`, `training_glade`):

1. **40+ bangunan/aset sudah lolos 50° Village Standard** (master `layered/` asli, Batch 1 V2 `gatehouse`/`gar_*`/`barak_bayaran`/`garden_shed`/`well`/`covered_well`, Batch 2 V2 Akademi `bld_*` + `student_center`, rumah panggung multi-layer `desa_pesisir`, dan `layered_village_barn`).
2. **Ditemukan 1 cacat struktural & visual paling kritis di peta awal (`village`, `meadow`, `river`, `desa_pertanian`):**
   - `windmill.tscn` (dipakai di `village`, `meadow`, `river`) masih berupa **single-layer `building_prop.gd`** (`sp_b_windmill.png`) dengan **alas batu 6-sisi miring isometrik (off-angle)** dan **TIDAK memiliki `WindmillRotor`** (lubang poros di bagian depan menara kosong melompong).
   - `layered_village_mill.tscn` (dipakai di `desa_pertanian`) memang memiliki `WindmillRotor`, tetapi keempat teksturnya (`village_utilities/mill_*.png`) adalah **hasil potong otomatis yang rusak** dari `sp_b_windmill.png`: `mill_Roof.png` memiliki **gigitan segitiga raksasa yang bolong** di tengah atap (karena `windmill_rotor.gd` memakai `z_index = 2`, kalah dari `LayeredBuilding.ROOF_MIN_Z = 7`), `mill_Body.png` dipenuhi lubang transparan bergerigi di dinding/batu, dan `mill_FrontRailing.png` tidak sengaja memotong jendela serta tembok sayap kiri.
3. **13 bangunan aktif lain di Kota & Pedesaan Awal masih berupa sprite AI-downscaled blur & single-layer (`building_prop.gd`):**
   - Pedesaan awal (`meadow`, `lake`): `house_a`, `house_b`, `house_c` — berukuran mini (`~104×126 px`, pintu hanya `~22 px` dibanding `house_cottage` `~46 px`), blur bergradasi, single-layer.
   - Kota Lumina (`kgate`, `kpasar`, `kpermukiman`, `kbawah`): `wide_townhouse`, `corner_l_house`, `industrial_row`, `city_service_inn`, `city_service_bakery`, `city_service_apothecary`, `city_service_carpenter`, `city_basic_shop`, `city_basic_townhouse`, `camp_tent`.
4. **Temuan Arsitektur `ModularHouse` (`godot/systems/world/modular_house.gd`):**
   - Dipakai intensif di `kgate`, `kpasar`, `kpermukiman`, dan `kbawah`, namun array `BASE_TEXTURES[0..13]` masih memuat **14 sprite lama single-layer blur/chibi** (`sp_house_red_cottage.png`, `sp_house_brown_cottage.png` yang bergaya RPG-Maker atap segitiga kasar, `sp_houseA/B/C.png`, `sp_b_cityHouse1..5.png`, dll.). Refaktor `ModularHouse` direkomendasikan di **Batch 4** tepat setelah aset dasar Batch 3 rampung agar satu kali ganti langsung menaikkan mutu seluruh perumahan kota.
5. **Ornamen & Utilitas Blur Tersisa:** `fountain.png` (dipakai langsung di `ibu_kota.tscn` dan `road.tscn`) sangat buram dibanding bangunan megah `layered_acad_main_hall` & `layered_noble_manor` di sekelilingnya; `acad_fountain`, `yard_pergola`, `star_pond` juga masih single-layer AI lama (masuk **Batch 4**).

---

## 2. Inventarisasi Lengkap Bangunan Aktif di Seluruh Peta Game

### 2.1 Kelompok A — Sudah Selesai (Lolos 50° Village Standard / Aman)

| Bangunan (`.tscn` / Aset) | Peta Pemakai | Ukuran Kanvas (px) | Status Sudut 50° & Gaya | Jumlah Layer / Script | Status |
|---|---|---|---|---|---|
| `layered_house_arka` (+ `_flip`) | `village`, `ibu_kota`, `desa_pertanian`, `desa_rempah`, `desa_ternak` | `295×277` | **Patokan 50° Asli** (tajam) | 4 layer (`LayeredBuilding`) | **Aman (Patokan)** |
| `layered_house_cottage` (+ `_flip`) | `village`, `ibu_kota`, `desa_pertanian`, `desa_rempah`, `desa_ternak` | `200×220` | **Patokan 50° Asli** (tajam) | 4 layer (`LayeredBuilding`) | **Aman (Patokan)** |
| `layered_city_inn` (`inn_*`) | `ibu_kota` | `277×279` | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_acad_main_hall` (`acad_main_*`) | `ibu_kota` | `325×315` | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_noble_manor` (`perm_manor_*`) | `kpermukiman`, `ibu_kota` | `224×240` | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_balai_dewan` (`perm_balai_*`) | `kpermukiman` | `152×216` | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_cathedral` (`perm_cathedral_*`) | `kpermukiman` | `160×236` | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_mausoleum` (`perm_mausoleum_*`) | `kpermukiman` | `116×160` | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_caravan_station` | `kgate` | `~400×240` | 50° tajam + kandang terbuka | 5 layer (`LayeredBuilding` + `BayPosts`) | **Aman** |
| `layered_village_ranch` | `village`, `desa_ternak` | Kompleks | 50° tajam + gerbang interaktif | Multi-layer (`LayeredBuilding`) | **Aman** |
| `layered_village_barn` (`village_utilities/barn_*`) | `desa_pertanian`, `desa_ternak` | `200×235` | 50° tajam (atap gambrel terakota) | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_village_well` | `desa_pertanian`, `desa_rempah`, `desa_ternak`, `desa_pesisir` | Utilitas | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_market_pavilion` | `kpasar`, `ibu_kota` | `128×104` | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_stall_{food,weapon,butcher,scroll,potion}` | `kpasar`, `desa_rempah` | `128×118` | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_kbw_{blacksmith,carpenter,warehouse,arena,mine}` | `kbawah` | `156–168×158–168` | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_lake_temple_shrine` | `lake` | `~104×126` | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_meadow_cave_entrance` | `meadow` | `~160×158` | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `layered_bandit_{leader_tent,hut,tower}` | `deepwood` | `80–148×122–156` | 50° tajam | 4 layer (`LayeredBuilding`) | **Aman** |
| `gatehouse`, `gar_hall`, `gar_barracks`, `gar_barracks2`, `barak_bayaran`, `garden_shed`, `well`, `covered_well` | `kgate`, `kpermukiman`, `kbawah`, `river`, `ibu_kota` (`sp_b_gatehouse.png`) | `148–277 px` | **Batch 1 V2** 50° tajam | 4 layer (`LayeredBuilding`) | **Aman (Batch 1 V2)** |
| `bld_{main,library,canteen,clinic,forge,house,lab,greenhouse,lab_glass}` + `student_center` | `kakademi` | `168–325 px` | **Batch 2 V2** 50° tajam | 4-layer master `.aseprite` + composite | **Aman (Batch 2 V2)** |
| `rumah_pesisir`, `pesisir_b`, `fisher`, `fishing_dock_left` | `desa_pesisir` | `~320×270+` | 50° tajam khas pesisir panggung | Multi-layer (`pesisir_depth.gd`) | **Aman** |
| `city_founder_statue` | `kpasar` | Khusus | Rig patung unik | `founder_statue_rig.gd` | **Aman (Khusus)** |

### 2.2 Kelompok B — Belum 50° / Rusak / Blur / Single-Layer (Kandidat Batch 3 & Batch 4)

| Bangunan (`.tscn` / Sumber PNG) | Peta Pemakai | Ukuran Saat Ini (px) | Temuan Audit Visual & Teknis Offline | Layer & Script Saat Ini | Prioritas |
|---|---|---|---|---|---|
| **`windmill.tscn`** (`sp_b_windmill.png`) & **`layered_village_mill.tscn`** (`village_utilities/mill_*.png`) | `village`, `meadow`, `river`, `desa_pertanian` (**4 peta!**) | `~188×258` | **KRITIS:** `windmill.tscn` off-angle (alas batu 6-sisi isometrik miring), single-layer, **tanpa `WindmillRotor`** (poros kosong). `layered_village_mill.tscn` hasil auto-slice rusak: `mill_Roof.png` bolong segitiga besar, `mill_Body.png` bolong bergerigi, `mill_FrontRailing.png` memotong dinding & jendela sayap kiri. | `building_prop.gd` (1 layer) / `LayeredBuilding` (4 layer rusak) | **BATCH 3 (#1)** |
| **`house_a.tscn`**, **`house_b.tscn`**, **`house_c.tscn`** (`sp_houseA/B/C.png`) | `meadow` (`A`, `B`), `lake` (`C`), + `modular_house.gd` varian 2–4 | `~104×126` s/d `108×134` | **Blur AI-downscaled**, skala kekecilan (pintu `~22 px` vs Village `46 px`), warna jendela gelap kusam, cerobong buram, single-layer tanpa beranda bisa diinjak. Terlihat di 10 menit pertama permainan! | `building_prop.gd` (1 layer) | **BATCH 3 (#2)** |
| **`wide_townhouse.tscn`** (+ `_flip`) (`sp_b_wide_townhouse.png`) | `kgate`, `kpermukiman` | `~142×174` | **Blur AI-downscaled** ratusan warna, bata kabur & jendela gelap kecil, tangga & pagar menyatu ke 1 sprite, skala terasa menciut di sebelah `layered_noble_manor`. | `building_prop.gd` (1 layer) | **BATCH 3 (#3)** |
| **`corner_l_house.tscn`** (+ `_flip`) (`sp_b_corner_l_house.png`) | `kgate`, `kpermukiman` | `~134×174` | **Blur AI-downscaled**, sayap pelana kanan & beranda kiri satu bidang datar tanpa pemisahan `PorchFloor`/`FrontRailing`/`Roof`, tekstur bata & genteng kusam. | `building_prop.gd` (1 layer) | **BATCH 3 (#4)** |
| **`industrial_row.tscn`** (+ `_flip`) (`sp_b_industrial_row.png`) | `kbawah` | `~150×168` | **Blur AI-downscaled**, mendominasi lorong Distrik Bawah, atap biru-abu berbintik blur, tong kayu menempel di sprite lantai tanpa depth YSort, kontras drastis dengan `layered_kbw_*` yang tajam. | `building_prop.gd` (1 layer) | **BATCH 3 (#5)** |
| **`city_service_inn.tscn`** (`sp_city_buildings_services.png` `Rect2(0,0,192,192)`) | `kgate`, `kpasar` | `192×192` | **Blur AI-downscaled** dari atlas layanan kota, pintu & jendela kusam, pagar beranda tidak terpisah layer. Padahal `inn_*` asli sangat tajam namun terlalu lebar (`277 px`) untuk kavling padat `kgate`/`kpasar`. | `building_prop.gd` (1 layer) | **BATCH 3 (#6)** |
| **`city_service_bakery.tscn`** (`sp_city_buildings_services.png` `Rect2(192,0,192,192)`) | `kpasar` | `192×192` | **Blur AI-downscaled** di jantung Distrik Pasar, kanopi merah-putih & etalase roti tampak buram bergradasi, single-layer. | `building_prop.gd` (1 layer) | **BATCH 3 (#7)** |
| **`city_service_apothecary.tscn`** (`sp_city_buildings_services.png` `Rect2(0,192,192,192)`) | `kpasar`, `kpermukiman` | `192×192` | **Blur AI-downscaled**, rak herbal & kanopi hijau-krem kabur, kontras tajam terhadap `layered_stall_*` & `layered_balai_dewan` di sebelahnya. | `building_prop.gd` (1 layer) | **BATCH 3 (#8)** |
| `city_basic_shop.tscn` (`sp_city_buildings_basic.png` `Rect2(192,0,192,192)`) | `kpasar`, `kpermukiman` | `192×192` | Blur AI-downscaled dari atlas dasar kota, single-layer. | `building_prop.gd` (1 layer) | **Batch 4** |
| `city_basic_townhouse.tscn` (`sp_city_buildings_basic.png` `Rect2(0,0,192,192)`) | `kpermukiman` | `192×192` | Blur AI-downscaled dari atlas dasar kota, single-layer. | `building_prop.gd` (1 layer) | **Batch 4** |
| `city_service_carpenter.tscn` (`sp_city_buildings_services.png` `Rect2(192,192,192,192)`) | `kgate` | `192×192` | Blur AI-downscaled, single-layer (bisa di-kitbash cepat dari `kbw_carpenter_*` + lantai 2 kayu). | `building_prop.gd` (1 layer) | **Batch 4** |
| `camp_tent.tscn` (`sp_b_camp_tent.png`) | `kgate`, `kbawah` | `~74×68` | Blur AI mini dengan outline kotor, single-layer. Dapat dibuat versi 50° tajam dari kanvas `wild_bandit_leader_tent` (recolor krem-biru militer/pekerja). | `building_prop.gd` (1 layer) | **Batch 4** |
| `modular_house.tscn` (`modular_house.gd` `BASE_TEXTURES[0..13]`) | `kgate`, `kpasar`, `kpermukiman`, `kbawah` | Beragam (`~64–140 px`) | Memuat 14 sprite lama: `sp_house_red/brown_cottage` (gaya RPG-Maker lancip beda sendiri), `sp_houseA/B/C`, `sp_b_cityHouse1..5` (semua blur), plus shader recolor atap di atas sprite single-layer. | `ModularHouse` (`StaticBody2D`) | **Batch 4 (Refaktor)** |
| `fountain.tscn` & `fountain.png` | `ibu_kota`, `road` | `~76×85` | Sangat blur & bergradasi halus; mencolok saat diletakkan di plaza utama `ibu_kota.tscn`. | `building_prop.gd` / `Sprite2D` | **Batch 4 (Ornamen)** |
| `acad_fountain.tscn` (`sp_b_acad_fountain.png`) | `kgate`, `kpermukiman` | `~56×56` | Blur AI-downscaled, single-layer. | `building_prop.gd` | **Batch 4 (Ornamen)** |
| `yard_pergola.tscn` (`sp_b_yard_pergola.png`) | `kpermukiman` | `~104×106` | Blur AI-downscaled; pergola tidak bisa dimasuki/diduduki karena single-layer solid. Idealnya 2-layer (`Body` pilar + `Roof` teralis sulur `z_index = 7`). | `building_prop.gd` | **Batch 4 (Ornamen)** |
| `star_pond.tscn` (`sp_b_star_pond.png`) | `river` | `~120×89` | Sedikit lebih rapi dari aset AI lama, tetapi tetap bergradasi halus berlawanan dengan batu tajam Village. | `building_prop.gd` | **Batch 4 (Ornamen)** |
| `citywall_l/r.tscn`, `sp_b_citywall_{h,v,tower}.png` | `kgate`, `kpasar`, `kpermukiman`, `kbawah`, `kakademi` | `480×116` (L/R) | Sudah datar ortogonal & cukup terbaca, namun tekstur batanya sedikit lebih buram dibanding `gatehouse` Batch 1 V2. Rendah urgensinya; dipoles terakhir setelah bangunan utama selesai. | `building_prop.gd` / `Sprite2D` | **Batch 4 (Opsional)** |

---

## 3. Katalog Bahan Kitbash 1:1 Hand-Crafted (`godot/assets/art/buildings/layered/`)

Sesuai **Aturan #9 & #10 `AGENTS.md`**, semua redesign Batch 3 **WAJIB** menggunakan fungsi `blit(...)` 1:1 tanpa resize dari komponen hand-crafted asli di `godot/assets/art/buildings/layered/` + piksel manual Aseprite Lua. Berikut bahan baku terbaik yang sudah terverifikasi tajam:

| Kode Sumber Lua | File Sumber di `layered/` | Dimensi (px) | Komponen 1:1 Unggulan untuk Kitbash Batch 3 |
|---|---|---|---|
| `SRC.arka_*` | `house_arka_{porch_floor,body,front_railing,roof}.png` | `295×277` | Atap genteng terakota Village + pelana tengah (`gable`) + dormer kanan + 2 cerobong batu + pintu ganda kayu + jendela biru langit + kotak bunga + dek kayu & pagar depan. |
| `SRC.cot_*` | `house_cottage_{porch_floor,body,front_railing,roof}.png` | `200×220` | Atap terakota bersih + dormer kiri + cerobong kanan + pintu kayu tunggal berengsel besi + jendela berdaun ganda + kotak bunga + pondasi batu abu-cokelat. |
| `SRC.inn_*` | `inn_{porch_floor,body,front_railing,roof}.png` | `277×279` | Fasad 2 lantai lengkap (lantai 1 batu bata hangat + lantai 2 rangka kayu *Fachwerk* diagonal + pelana tengah tinggi), 2 cerobong berornamen, beranda batu + tangga tengah, pagar kayu rapi. |
| `SRC.dai_*` | `dairy_house_{porch_floor,body,front_railing,roof}.png` | `266×247` | **Konter etalase toko berkanopi garis** di sisi kanan, pintu kayu tunggal, lentera dinding gantung, jendela kotak kiri, atap terakota + dormer tengah. |
| `SRC.crv_*` | `caravan_station_{porch_floor,body,front_railing,roof}.png` | `~400×240` | Kanopi garis terakota-krem dengan jendela konter terbuka, pintu gerbang lengkung kayu berengsel besi, papan gantung roda/toko, jendela 6-kotak biru langit, pondasi batu potong rapi. |
| `SRC.blk_*` | `kbw_blacksmith_{porch_floor,body,front_railing,roof}.png` | `168×168` | Cerobong bata raksasa & tungku/oven batu melengkung menyala (ideal untuk **oven batu toko roti** di `city_service_bakery`!). |
| `SRC.wrh_*` | `kbw_warehouse_{porch_floor,body,front_railing,roof}.png` | `156×158` | Dinding lantai 1 batu abu-abu kokoh + lantai 2 papan kayu cokelat hangat + **balok katrol kerekan (*timber hoist*)** + atap biru-sabak kombinasi pelana terakota (ideal untuk `industrial_row`!). |
| `SRC.crp_*` | `kbw_carpenter_{porch_floor,body,front_railing,roof}.png` | `~164×156` | Dinding plester rangka kayu + meja kerja kayu + pintu ganda + atap terakota miring + dormer kanan (sangat cocok untuk `city_service_carpenter` di Batch 4). |
| `SRC.bal_*` | `perm_balai_{porch_floor,body,front_railing,roof}.png` | `152×216` | **Kubah oktagonal bersih 50°**, jendela lengkung gotik, undakan batu (ideal untuk **kubah atap kincir angin** `windmill`!). |
| `SRC.cat_*` | `perm_cathedral_{porch_floor,body,front_railing,roof}.png` | `160×236` | Pilaster batu sudut, pondasi batu lumut gelap, dinding kapur hangat, jendela lengkung ramping. |
| `SRC.man_*` | `perm_manor_{porch_floor,body,front_railing,roof}.png` | `224×240` | Pelengkung pintu batu tebal, lentera besi gantung kembar, atap biru-sabak kelas atas, jendela bertingkat. |

### Palet Warna Standar Village-Compatible (Wajib Dipakai di Aseprite Lua)
Gunakan ramp warna tajam identik dengan `build_batch1_v2_handcrafted.lua` & `build_batch2_v2_handcrafted.lua`:
- **Outline:** `#360501` (`OUT` utama Village), `#2e1e22` (`DARK_OUT` batu/besi).
- **Dinding Plester:** `#feeed8` (`WALL_HI`), `#e6cca7` (`WALL`), `#d6b892` (`WALL_SH`).
- **Kayu Rangka & Pintu:** `#b28a6b` (`WOOD_HI`), `#a06a51` (`WOOD_L1`), `#9d5532` (`WOOD_M2`), `#70462e` (`WOOD_M1`), `#673827` (`WOOD_D1`), `#5d2214` (`WOOD_D2`).
- **Atap Terakota Village:** `#e39163` (`ROOF_HI`), `#d56f4d` (`ROOF_L1`), `#c4552c` (`ROOF_M`), `#a94322` (`ROOF_D1`), `#8f3015` (`ROOF_D2`).
- **Atap Biru-Sabak Kota:** `#7ebbd6` (`SLATE_HI`), `#5794b8` (`SLATE_L1`), `#3c6e91` (`SLATE_M`), `#2c556e` (`SLATE_D1`), `#1f3548` (`SLATE_D2`).
- **Batu & Fondasi:** `#a2988e` (`STONE_L`), `#74574a` (`STONE_B`), `#6e686a` (`STONE_G`), `#4a4648` (`STONE_D`).
- **Kaca Jendela (WAJIB biru langit tajam, bukan abu kusam):** `#92ccd8` (`GLASS_HI`), `#68b4cc` (`GLASS_L`), `#4286a6` (`GLASS_M`), `#2c556e` (`GLASS_D`).
- **Aksen Kanopi / Herbal / Roti / Besi:** Merah `#ba3e2e`/`#7e241e`, Hijau Herbal `#7d9255`/`#3d5b1e`, Emas/Roti `#f2c668`/`#d58f3a`, Besi `#8c909a`/`#60646e`/`#3a3c44`.

---

## 4. Cetak Biru Detail Batch 3 (8 Bangunan Prioritas Utama)

Semua skrip produksi Batch 3 ditulis dalam **1 berkas Aseprite Lua** (`tools/art/buildings_50deg/build_batch3_v2_handcrafted.lua`, **0 berkas `.py`**), menyimpan master `.aseprite` di `tools/art/buildings_50deg/batch3/`, mengekspor 4 layer PNG ke `godot/assets/art/buildings/layered/`, dan mengeluarkan **3 Bukti Wajib** di `docs/previews/buildings_50deg_batch3/`.

---

### Bangunan 3.1 — `windmill` & Penyatuan `layered_village_mill` (Kincir Angin Menara Desa)

- **Peta Pemakai:** `village.tscn`, `meadow.tscn`, `river.tscn`, `desa_pertanian.tscn` (**4 peta utama**).
- **Riset Siluet Arsitektur Nyata (*European Stone-Base Smock / Tower Windmill*):**
  - Menara meruncing halus ke atas dengan **alas batu masonry kokoh** (tahan angin, pintu kayu lengkung ganda di tengah, tangga batu pendek).
  - **Balkon galeri kayu (*staging gallery*)** melingkar horizontal rata 50° di batas lantai 1–2 untuk akses merawat layar kincir.
  - **Badan atas plester krem & balok kayu vertikal** (tanpa bidang miring isometrik di dasar!) dengan jendela melengkung biru langit di tengah.
  - **Kubah atap oktagonal (*timber cap*)** genteng terakota Village utuh dengan penunjuk arah angin (*weathervane*) kuningan di puncak, serta **sayap gudang tepung kecil beratap miring** di sisi kiri yang rata horizontal 50°.
  - **Baling-baling silang raksasa 4 bilah** (`WindmillRotor`) menonjol keluar dari pelana poros depan di bawah kubah.
- **Dimensi Target:** `208 × 264 px` (menjaga lebar alas `~168 px` agar muat persis di posisi eksisting `village`, `meadow`, `river`, dan `desa_pertanian` tanpa menggeser jalan/pohon).
- **Resep Kitbash 1:1 (`layered/` + Piksel Manual Lua):**
  - `PorchFloor`: Undakan batu depan (`SRC.inn_pf` segmen tangga batu) + lantai alas batu datar horizontal 50° di bawah pintu & sayap kiri (BUKAN heksagon miring!).
  - `Body`:
    - Alas lantai 1 (`y = 176..244`): batu potong dari `SRC.wrh_bd` (tint batu kapur-cokelat hangat) + pintu gerbang lengkung kayu dari `SRC.crv_bd` (atau `SRC.inn_bd`) + 2 karung gandum rapi di kiri tangga.
    - Sayap gudang tepung kiri (`x = 12..62, y = 178..236`): dinding plester & jendela kecil 4-kotak dari `SRC.arka_bd` + pondasi batu datar horizontal (sejajar lurus dengan dasar menara!).
    - Lantai 2 menara (`x = 60..164, y = 98..172`): dinding plester krem `WALL` + 4 tiang kayu vertikal `WOOD_D1/M2` + jendela lengkung biru langit `SRC.cat_bd` (recolor kaca biru `GLASS_M/L`) + rumah poros (*windshaft housing*) melingkar besi-kayu di tengah atas (`y = 88..112`).
  - `FrontRailing`: HANYA pagar balkon galeri kayu depan (`y = 154..176`, baluster tajam dari `SRC.arka_fr`) & pagar tangga pendek bila ada — **0 piksel dinding atau jendela** boleh bocor ke layer ini!
  - `Roof`:
    - Kubah oktagonal genteng terakota **100% UTUH** (kitbash dasar dari `SRC.bal_rf` recolor terakota Village + sisik genteng manual Lua agar tajam di 50°) + weathervane kuningan di puncak + atap genteng miring sayap gudang kiri (`SRC.arka_rf` potongan sisi kiri).
    - **TANPA gigitan segitiga bolong** di tengah atap!
- **Catatan Teknis Kritis — Integrasi `WindmillRotor`, Collision & `RoofFadeArea`:**
  - **Bug Z-Index Rotor yang WAJIB Diperbaiki di Siklus 2:** `LayeredBuilding._ready()` memaksa `Roof.z_index = max(z_index, 7)` (`ROOF_MIN_Z = 7`), sedangkan `windmill_rotor.gd` menyetel `z_index = 2`. Akibatnya, jika `WindmillRotor` saudara sejajar `Roof`, bilah kincir terpotong di belakang atap!
  - **Solusi Bersih (0 kerusakan animasi rotor `sp_b_blades_rot.png` 24 frame `216×216`):**
    1. Jadikan node `WindmillRotor` sebagai **anak langsung dari `Roof`** (`parent="Roof"`, `z_as_relative = true`, `z_index = 1` sehingga z efektif = `8`, selalu di depan kubah `Roof` yang utuh!) ATAU tambahkan dukungan `if get_parent() != null and get_parent().name == "Roof": z_index = 1` pada `windmill_rotor.gd` (bila sibling, gunakan `z_index = 8`).
    2. Dengan `WindmillRotor` menjadi anak `Roof`, ketika pemain berjalan di belakang kincir dan `RoofFadeArea` memudarkan `Roof` ke `alpha = 0.32`, baling-baling otomatis ikut memudar lembut tanpa menutupi pemain!
    3. Samakan kedua scene (`windmill.tscn` & `layered_village_mill.tscn`) agar keduanya memakai 4 tekstur baru `layered/windmill_{porch_floor,body,front_railing,roof}.png` dan memiliki `WindmillRotor` hidup! (Dengan demikian kincir di Desa Lumina, Padang Angin, dan Sungai Senja kini akhirnya berputar hidup seperti di Desa Pertanian!).
  - **Collision:** `Body/WallTowerCol` `Vector2(96, 48)` di dasar menara + `Body/WallAnnexCol` `Vector2(48, 36)` di sayap kiri; `RoofFadeArea` `Vector2(156, 152)` di belakang menara.
- **Daftar Larangan:** Dilarang mempertahankan alas 6-sisi miring isometrik; dilarang melubangi `Roof` dengan potongan segitiga; dilarang menyertakan dinding/jendela ke `FrontRailing`; dilarang mengubah ukuran/format `sp_b_blades_rot.png` (`216×216 × 24 frame`).

---

### Bangunan 3.2 — Paket Pondok Pedesaan `house_a`, `house_b`, `house_c` (3 Varian dari 1 Sistem 50°)

- **Peta Pemakai:** `meadow.tscn` (`house_a`, `house_b`), `lake.tscn` (`house_c`), serta `modular_house.gd` (`BASE_TEXTURES[2..4]`).
- **Riset Siluet Arsitektur Nyata (*Rural European Timber Cottage — 3 Vernacular Variations*):**
  - Pondok pedesaan 1 lantai proporsional terhadap karakter & `house_cottage` (bukan versi chibi mini!), dibedakan secara arsitektural lewat **posisi pintu, dormer, & aksen pelana** sehingga tidak terasa salin-tempel:
    - **`house_a` (Pondok Pedesaan A — Atap Pelana Lurus + Tong Kayu):** Atap genteng terakota lurus bersih, cerobong batu di kiri, pintu kayu kiri + jendela berdaun & kotak bunga di kanan, tong kayu rapi di sudut kanan beranda.
    - **`house_b` (Pondok Pedesaan B — Pondok Ber-Dormer + Panel Papan Bawah):** Atap genteng terakota dengan 1 dormer kanan, cerobong kiri, panel papan kayu hangat (*wainscoting*) di setengah bawah dinding, jendela kiri + pintu kanan.
    - **`house_c` (Pondok Tepi Danau C — Pelana Tengah Simetris):** Pelana tengah (*central gable*) menaungi pintu masuk tengah diapit 2 jendela biru langit berdaun ganda, cerobong batu di kanan, atap terakota sedikit lebih hangat-cokelat/lumut tipis khas tepi Danau Cermin.
- **Dimensi Target:** `168 × 188 px` (skala pintu `~38 px` dan tinggi dinding `~58 px`, **1:1 serasi** dengan `house_cottage` `200×220` tanpa terlalu raksasa untuk kavling `meadow` & `lake`!).
- **Resep Kitbash 1:1 (`layered/` + Piksel Manual Lua):**
  - `PorchFloor`: Dek papan kayu Village 1:1 dari `SRC.cot_pf` dipangkas presisi lebar `152 px` + tangga kayu 2 undak sesuai posisi pintu masing-masing varian (kiri untuk A, kanan untuk B, tengah untuk C).
  - `Body`: Salin langsung pintu berengsel besi, jendela kaca biru langit berdaun ganda + kotak bunga, tiang sudut kayu `WOOD_D1/M2`, & pondasi batu dari `SRC.cot_bd` (untuk C, tambahkan segitiga dinding pelana tengah dari `SRC.arka_bd`).
  - `FrontRailing`: Pagar kayu rendah dari `SRC.cot_fr` dengan bukaan tepat di depan tangga masing-masing varian.
  - `Roof`: Genteng terakota tajam 1:1 dari `SRC.cot_rf` (varian A: tanpa dormer; varian B: dormer dari `SRC.cot_rf` di sisi kanan; varian C: atap pelana tengah dari `SRC.arka_rf` dipersempit rapi 1:1 secara modular per kolom genteng tanpa resize!).
- **Collision & `RoofFadeArea`:** `Body/WallMainCol` `Vector2(142, 46)`, `FrontRailing` kiri/kanan menyisakan celah tangga `~38 px`, `RoofFadeArea` `Vector2(158, 96)`.
- **Catatan Kompatibilitas `modular_house.gd`:** Selain mengekspor 4 layer untuk `house_{a,b,c}.tscn`, skrip Lua juga mengekspor composite 1:1 ke `sp_houseA.png`, `sp_houseB.png`, `sp_houseC.png` (dengan izin eksplisit saat eksekusi Siklus 2) sehingga instansi `ModularHouse` yang memakai varian 2–4 otomatis naik kelas menjadi tajam sementara menunggu refaktor penuh Batch 4.
- **Daftar Larangan:** Dilarang mengecilkan jendela/pintu hingga skala chibi; dilarang memakai kaca jendela abu gelap kusam; dilarang menempelkan properti tambahan berlebihan (pagar halaman luar, semak acak) di luar beranda.

---

### Bangunan 3.3 — `wide_townhouse` (+ `wide_townhouse_flip`) (Rumah Bandar 2 Lantai Atap Sabak)

- **Peta Pemakai:** `kgate.tscn`, `kpermukiman.tscn`.
- **Riset Siluet Arsitektur Nyata (*Medieval European Wide 2-Story Jetty Townhouse*):**
  - Lantai 1 **dinding batu bata-kapur kokoh** (tahan api & beban jalan kota) dengan pintu tengah + 2 jendela berdaun & kotak bunga di kiri-kanan.
  - Lantai 2 **menjorok tipis (*jetty overhang*) 2 px** dengan rangka kayu *Fachwerk* diagonal (plester krem kontras dengan balok oak gelap `WOOD_D2/M1`) dan 2 jendela lantai atas.
  - Atap miring **50° genteng biru-sabak (*slate blue*)** dengan **2 dormer simetris** dan 1 cerobong batu di sisi kiri atas.
- **Dimensi Target:** `224 × 228 px` (cukup gagah berdampingan dengan `layered_noble_manor` `224×240` dan `gar_barracks` `224×176`, tidak mepet kavling `kgate`/`kpermukiman`).
- **Resep Kitbash 1:1 (`layered/` + Piksel Manual Lua):**
  - `PorchFloor`: Teras batu ubin dari `SRC.inn_pf` (lebar `204 px`) + undakan batu tengah 2 lapis.
  - `Body`:
    - Lantai 1: Dinding batu hangat & pintu kayu tengah dari `SRC.inn_bd` (sayap kiri-kanan + pintu tengah tanpa pelana besar), jendela berdaun & kotak bunga rapi.
    - Garis balok *jetty* horizontal dengan bayangan jatuh 2 px ke lantai 1.
    - Lantai 2: Panel plester krem `WALL` + kayu diagonal sudut dari `SRC.inn_bd` + 2 jendela biru langit sejajar jendela bawah.
  - `FrontRailing`: Pagar kayu rendah dari `SRC.inn_fr` di sisi kiri-kanan tangga batu tengah.
  - `Roof`: Atap genteng dari `SRC.cot_rf` disambung 1:1 hingga lebar `224 px` lalu **recolor ke ramp biru-sabak** (`terracotta_to_slate`, menjaga cerobong & kayu tetap hangat!), ditambah 2 dormer simetris 1:1 dari `SRC.cot_rf` (recolor biru-sabak) + 1 cerobong batu kiri.
- **Collision & `RoofFadeArea`:** `Body/WallMainCol` `Vector2(198, 52)`, `FrontRailing` kiri/kanan `Vector2(70, 8)` (celah tangga tengah `54 px`), `RoofFadeArea` `Vector2(214, 118)`, `has_dirt_apron = false` (paving kota).
- **Varian `_flip`:** `wide_townhouse_flip.tscn` memakai `is_flipped_h = true` + `flip_h = true` pada sprite (mengikuti pola `layered_house_arka_flip.tscn`) agar tidak menggandakan file PNG.
- **Daftar Larangan:** Dilarang memakai bata blur; dilarang membuat jendela lantai 2 lebih kecil secara aneh atau gelap tanpa kilau `GLASS_HI`; dilarang menambah balkon ekstra atau ornamen menara yang merusak siluet *wide townhouse*.

---

### Bangunan 3.4 — `corner_l_house` (+ `corner_l_house_flip`) (Rumah Sudut Pelana Silang L)

- **Peta Pemakai:** `kgate.tscn`, `kpermukiman.tscn`.
- **Riset Siluet Arsitektur Nyata (*Medieval Cross-Gable L-Wing Townhouse*):**
  - Denah **asimetris berbentuk L**: sayap kanan menonjol maju 16–20 px ke arah jalan dengan **atap pelana depan tinggi (*cross-gable*)** bertiang rangka *Fachwerk* pada segitiga pelananya; sayap kiri mundur membentuk **ceruk beranda terlindung** tempat pintu masuk utama berada.
  - Perpaduan klasik kota: lantai 1 dinding batu + lantai 2 plester berbingkai kayu + atap genteng terakota Village hangat sehingga memberi kontras warna yang indah di sebelah `wide_townhouse` beratap biru-sabak.
- **Dimensi Target:** `216 × 232 px`.
- **Resep Kitbash 1:1 (`layered/` + Piksel Manual Lua):**
  - `PorchFloor`: Teras batu hanya di sisi kiri (ceruk L `x = 14..118`) + tangga batu depan pintu kiri (`SRC.inn_pf` segmen kiri & tangga); sayap kanan berdiri langsung di atas pondasi batu hingga garis depan `y = 224`.
  - `Body`:
    - Sayap kiri (mundur): Lantai 1 dinding batu + pintu kayu + lantai 2 plester + 1 jendela berdaun dari `SRC.inn_bd`.
    - Sayap kanan (maju +18 px): Lantai 1 batu + jendela kotak bunga, lantai 2 plester + jendela biru langit + segitiga pelana kayu diagonal (`SRC.inn_bd` bagian pelana tengah digeser ke sayap kanan!).
  - `FrontRailing`: Pagar kayu pendek hanya mengapit ceruk beranda kiri (`SRC.inn_fr` potongan kiri & kanan tangga).
  - `Roof`: Atap terakota utama di belakang-kiri (`SRC.arka_rf` segmen datar) berpotongan mulus dengan **atap pelana depan (*cross-gable*)** di sisi kanan (`SRC.inn_rf` pelana tengah ditempatkan di sayap kanan) + 1 cerobong batu di kanan atas.
- **Collision & `RoofFadeArea`:** **2 kotak collision** mengikuti bentuk L: `Body/WallLeftCol` `Vector2(102, 46)` (posisi mundur) + `Body/WallRightWingCol` `Vector2(92, 64)` (posisi maju); `RoofFadeArea` `Vector2(204, 122)`, `has_dirt_apron = false`.
- **Daftar Larangan:** Dilarang menjadikan bentuk L menjadi persegi datar (identitas utamanya adalah ceruk pintu kiri vs sayap maju kanan!); dilarang memotong miring genteng dengan blur/rotasi otomatis (pakai blok pelana 1:1 `inn_rf`/`arka_rf`).

---

### Bangunan 3.5 — `industrial_row` (+ `industrial_row_flip`) (Rumah Gudang & Bengkel Deret Distrik Bawah)

- **Peta Pemakai:** `kbawah.tscn` (bangunan residensial-pekerja dominan di Distrik Bawah!).
- **Riset Siluet Arsitektur Nyata (*Hanseatic / Medieval Stone-Undercroft Merchant & Artisan Row House*):**
  - Lantai 1 **dinding batu abu-abu kokoh (*stone undercroft*)** dengan pintu ganda kayu berat di kiri-tengah dan jendela bengkel lebar berjeruji/kisi di kanan — praktis, tahan api, dan terasa "kelas pekerja / gudang kota bawah".
  - Lantai 2 **plester kusam hangat + rangka kayu gelap berat** dengan 3 jendela berdaun simetris dan **balok katrol kerekan kecil (*timber hoist beam*)** di bawah cucuran atap tengah untuk menaikkan karung/peti.
  - Atap panjang **biru-sabak gelap** dengan **2 cerobong bata pekerja** di kiri dan kanan (asap tungku rumah tangga & bengkel).
  - Beranda batu datar memanjang dengan **undakan pendek di depan pintu** — tanpa pagar mewah (terbuka untuk bongkar-muat peti/tong!).
- **Dimensi Target:** `224 × 220 px` (serasi langsung dengan `layered_kbw_warehouse` `156×158` & `layered_kbw_blacksmith` `168×168` di `kbawah.tscn`).
- **Resep Kitbash 1:1 (`layered/` + Piksel Manual Lua):**
  - `PorchFloor`: Teras batu panjang datar dari `SRC.wrh_pf` + tangga batu 2 undak tepat di bawah pintu ganda kiri-tengah.
  - `Body`:
    - Lantai 1: Dinding batu abu-abu `SRC.wrh_bd` + pintu ganda berengsel besi berat (`SRC.wrh_bd`) di kiri-tengah + jendela lebar 2×2 kaca biru langit (`SRC.kbw_carpenter` / `SRC.arka_bd`) di kanan.
    - Lantai 2: Panel plester & balok kayu `SRC.inn_bd` (tint plester 6% lebih redup/hangat khas Kota Bawah) + 3 jendela berdaun kayu + balok katrol & kait besi kecil 1:1 dari `SRC.wrh_bd` di tengah atas.
  - `FrontRailing`: **Sengaja dibiarkan kosong / hanya 2 tong kayu rendah di ujung kiri & kanan teras** (dipisah ke `FrontRailing` agar pemain bisa berjalan mulus di belakang tong dan tetap ter-YSort benar!).
  - `Roof`: Atap genteng biru-sabak gelap (kitbash 1:1 `SRC.wrh_rf` + `SRC.cot_rf` recolor biru-sabak gelap `SLATE_D2..L1` dengan 2–3 genteng tambalan tua) + 2 cerobong batu dari `SRC.arka_rf` di kiri & kanan.
- **Collision & `RoofFadeArea`:** `Body/WallMainCol` `Vector2(204, 52)`, `FrontRailing/BarrelLeftCol` & `BarrelRightCol` `Vector2(16, 14)`, `RoofFadeArea` `Vector2(216, 110)`, `chimney_positions` 2 titik, `has_dirt_apron = false`.
- **Daftar Larangan:** Dilarang memberi kotak bunga warna-warni mewah (tidak cocok dengan atmosfer Kota Bawah!); dilarang menyatukan tong ke `PorchFloor` tanpa pemisahan `FrontRailing` YSort.

---

### Bangunan 3.6 — `city_service_inn` (Penginapan & Kedai Kota Ringkas)

- **Peta Pemakai:** `kgate.tscn`, `kpasar.tscn`.
- **Riset Siluet Arsitektur Nyata (*Medieval Compact Coaching Inn & Tavern*):**
  - Siluet langsung dikenali sebagai penginapan ramah pelancong: **pelana tengah menjulang** di atas pintu ganda melengkung, **2 cerobong perapian hangat**, jendela kotak bunga berjendela cerah, dan **papan gantung besi berikon cangkir/lentera kedai** di kanan pintu.
  - Berbeda dengan `layered_city_inn.tscn` (`277×279`, dipakai di plaza luas `ibu_kota`), `city_service_inn` membutuhkan **tapak lebih ramping (`228×236`)** agar pas 100% di kavling padat `kgate.tscn` dan `kpasar.tscn` tanpa menabrak jalan paving atau bangunan tetangga.
- **Dimensi Target:** `228 × 236 px`.
- **Resep Kitbash 1:1 (`layered/` + Piksel Manual Lua):**
  - `PorchFloor`: Teras batu + tangga tengah dari `SRC.inn_pf` dipadatkan horizontal 1:1 (memotong 24 px area batu berulang di kiri & kanan tanpa resize!).
  - `Body`: Pusat pelana + pintu ganda lengkung + jendela lantai 2 dari `SRC.inn_bd` (100% utuh!), dipadu sayap batu kiri & kanan 1-jendela yang lebih ringkas, plus **papan gantung besi bergambar gelas kayu** (piksel manual Lua `14×16 px`, outline `#360501`) di sebelah kanan pintu.
  - `FrontRailing`: Pagar kayu beranda kiri & kanan dari `SRC.inn_fr` disesuaikan lebar `228 px`.
  - `Roof`: Pelana tengah + atap genteng terakota + 2 cerobong batu dari `SRC.inn_rf` (dipangkas simetris per 1 kolom genteng di kiri & kanan, 0 resize!).
- **Collision & `RoofFadeArea`:** `Body/WallMainCol` `Vector2(196, 54)`, `FrontRailing` kiri/kanan `Vector2(66, 8)` (celah tangga tengah `60 px`), `RoofFadeArea` `Vector2(218, 114)`, `chimney_positions` 2 titik, `lantern_pos` dekat pintu, `has_dirt_apron = false`.
- **Daftar Larangan:** Dilarang me-resize `inn_*.png` dari `277` ke `228` (WAJIB potong-sambung 1:1 per kolom genteng/bata!); dilarang membuat warna atap bentrok dengan `city_service_bakery` jika berdampingan (bedakan dengan aksen terakota hangat klasik vs oven bata & kanopi garis di bakery).

---

### Bangunan 3.7 — `city_service_bakery` (Toko Roti & Oven Kota)

- **Peta Pemakai:** `kpasar.tscn`.
- **Riset Siluet Arsitektur Nyata (*Medieval Half-Timbered Bakehouse & Bread Shop*):**
  - Ciri khas utama toko roti abad pertengahan: **etalase jendela-konter terbuka berkanopi garis merah-krem** berisi roti bundar emas, baguette, & kue pai hangat, dipadukan dengan **cerobong oven batu bata tebal** menjulang di sisi kanan atap (menandakan tungku panggang aktif di dalam!).
  - Lantai 1 batu kota + pintu masuk kayu di kiri; lantai 2 plester krem rangka kayu dengan 2 jendela kotak bunga; atap genteng terakota dengan 1 dormer kecil di kiri.
- **Dimensi Target:** `224 × 224 px`.
- **Resep Kitbash 1:1 (`layered/` + Piksel Manual Lua):**
  - `PorchFloor`: Teras batu kota datar (`SRC.inn_pf`) dengan tangga batu 2 undak tepat di depan pintu sisi kiri.
  - `Body`:
    - Sisi kiri: Lantai 1 dinding batu + pintu kayu tunggal berengsel besi (`SRC.cot_bd`/`SRC.dai_bd`), lantai 2 plester & jendela biru langit (`SRC.inn_bd`).
    - Sisi kanan: **Konter etalase & kanopi garis dari `SRC.dai_bd`** (recolor kanopi biru-krem -> **merah-terakota & krem hangat** khas toko roti!), isi rak digambar ulang piksel manual Lua 1:1: **3 roti bundar emas (`GOLD_M/HI`), nampan roti panjang, & keranjang gandum** di atas meja kayu hangat.
    - Tambahan papan gantung kecil berikon gandum/roti di tiang antara pintu dan etalase.
  - `FrontRailing`: **Kosong** (teras depan etalase toko terbuka agar pelanggan/NPC bisa berdiri tepat di depan konter roti!).
  - `Roof`: Atap terakota 1:1 (`SRC.cot_rf` disambung ke `224 px`) dengan 1 dormer kiri + **cerobong oven bata tebal** 1:1 dari `SRC.blk_rf` (kiri cerobong batu-bata `kbw_blacksmith`) dipasang di sisi kanan atap!
- **Collision & `RoofFadeArea`:** `Body/WallMainCol` `Vector2(204, 52)`, `RoofFadeArea` `Vector2(214, 112)`, `chimney_positions` 1 titik di cerobong oven kanan (asap hangat terus mengepul!), `has_dirt_apron = false`.
- **Daftar Larangan:** Dilarang membiarkan botol susu/keju atau kepala sapi `dairy_house` tersisa; dilarang menutup depan konter roti dengan pagar `FrontRailing`.

---

### Bangunan 3.8 — `city_service_apothecary` (Toko Ramuan & Herbal Kota)

- **Peta Pemakai:** `kpasar.tscn`, `kpermukiman.tscn`.
- **Riset Siluet Arsitektur Nyata (*Medieval Herbalist & Apothecary Storefront*):**
  - Harus langsung terbaca sebagai toko obat/herbal sekaligus **jelas berbeda dari `bld_clinic` Akademi** (`kakademi` beratap biru-sabak & palang merah):
  - Memakai **atap terakota hangat-cokelat dengan dormer kanan** & cerobong peracikan di kiri; fasad lantai 1 batu abu-hangat + pintu kayu kiri; sisi kanan berupa **etalase terbuka berkanopi garis hijau-lumut & krem** berisi guci keramik apotek (*albarelli*), rak botol ramuan merah/hijau/biru, ikatan daun herbal kering gantung di balok atas, dan 2 pot tanaman obat di samping pintu.
- **Dimensi Target:** `224 × 224 px`.
- **Resep Kitbash 1:1 (`layered/` + Piksel Manual Lua):**
  - `PorchFloor`: Teras batu kota datar (`SRC.inn_pf`) dengan tangga batu 2 undak di depan pintu kiri.
  - `Body`:
    - Sisi kiri: Dinding batu kota + pintu kayu berengsel besi (`SRC.dai_bd`) + 1 pot herbal terakota rapi di sisi kiri pintu; lantai 2 plester & 2 jendela kotak bunga herbal.
    - Sisi kanan: **Konter etalase & kanopi dari `SRC.dai_bd`** (recolor kanopi -> **hijau-lumut `LEAF_D/L` & krem `WALL_HI`**!), isi rak digambar tajam piksel manual Lua: **botol ramuan kaca berkilau, 2 pot daun obat segar, & mangkuk lumpang alu (*mortar & pestle*)**, ditambah ikatan herbal kering kecil tergantung di bawah kanopi.
  - `FrontRailing`: **Kosong** (teras terbuka di depan etalase agar pembeli bisa mendekati konter herbal).
  - `Roof`: Atap genteng terakota 1:1 (`SRC.cot_rf` dengan dormer di sisi kanan + cerobong batu peracikan di sisi kiri, tanpa palang klinik agar terasa seperti toko herbal rakyat & bangsawan kota).
- **Collision & `RoofFadeArea`:** `Body/WallMainCol` `Vector2(204, 52)`, `RoofFadeArea` `Vector2(214, 112)`, `chimney_positions` 1 titik di cerobong kiri, `has_dirt_apron = false`.
- **Daftar Larangan:** Dilarang menyalin mentah `bld_clinic.png` Akademi (atapnya biru-sabak + palang klinik); dilarang membiarkan sisa kaleng susu `dairy_house`; dilarang memakai warna neon/fantasi berkilau berlebihan pada botol ramuan.

---

## 5. Rencana Lanjutan Batch 4 (Ringkasan Cakupan)

Agar peta kota dan benua 100% seragam 50° ortogonal setelah Batch 3 tuntas, Batch 4 direkomendasikan mengeksekusi 3 sub-paket terarah:
1. **4 Bangunan Kota & Kamp Tersisa (Kitbash Cepat 4-Layer):**
   - `city_basic_shop` (`kpasar`, `kpermukiman`): kitbash dari `dairy_house` + `caravan_station` (kanopi garis oranye-krem, rak barang umum & kain).
   - `city_basic_townhouse` (`kpermukiman`): kitbash dari `inn` + `house_cottage` (atap terakota + 1 dormer kanan, teras berpagar kayu).
   - `city_service_carpenter` (`kgate`): kitbash langsung dari `kbw_carpenter` diperluas dengan meja gergaji kayu & tumpukan papan di teras kanan.
   - `camp_tent` (`kgate`, `kbawah`): kitbash 4-layer/2-layer tajam dari `wild_bandit_leader_tent` direcolor kanvas krem-biru jaga kota (tanpa tengkorak/tambalan bandit!).
2. **Refaktor `ModularHouse` (`godot/systems/world/modular_house.gd`):**
   - Ganti `BASE_TEXTURES[0..13]` yang masih merujuk sprite blur/chibi (`sp_house_red/brown_cottage`, `sp_b_cityHouse1..5`, `sp_b_acad_dorm`, dll.) dengan komposit 50° tajam hasil Batch 1–4 (`house_a/b/c`, `wide_townhouse`, `corner_l_house`, `industrial_row`, `city_basic_*`, `gar_barracks`, `barak_bayaran`) + pastikan `roof_recolor.gdshader` menjaga outline `#360501` tetap tajam.
3. **Ornamen & Utilitas Kota/Jalan (`fountain`, `acad_fountain`, `yard_pergola`, `star_pond`):**
   - Bangun ulang `fountain.png` (prioritas pertama karena tampil di pusat plaza `ibu_kota.tscn` & `road.tscn`) dan `acad_fountain.png` dalam proyeksi 50° batu kapur tajam + air biru langit Village.
   - Pisahkan `yard_pergola` menjadi 2 layer (`Body` pilar batu + bangku `SeatInteractable`, `Roof` teralis kayu & mawar rambat `z_index = 7`) agar pemain benar-benar bisa duduk di bawah pergola!

---

## 6. Protokol Verifikasi Wajib untuk Eksekusi Siklus 2 (Batch 3)

Setiap aset hasil eksekusi Batch 3 **WAJIB** lulus seluruh gerbang mutu berikut sebelum dinyatakan selesai:
1. **0 Berkas `.py` & 0 Resize Referensi:** Seluruh aset dibangun murni lewat Aseprite Lua (`tools/art/buildings_50deg/build_batch3_v2_handcrafted.lua`) + Aseprite MCP, hanya memakai `blit(...)` 1:1 dari `layered/` dan piksel manual Lua.
2. **3 Bukti Wajib (`docs/previews/buildings_50deg_batch3/` — Aturan #10 `AGENTS.md`):**
   - **Bukti 1:** Lembar perbandingan **1:1 berdampingan** seluruh 8 bangunan Batch 3 sejajar lantai dengan `house_arka` & `house_cottage` asli Village.
   - **Bukti 2:** Lembar **4 layer terpisah** (`PorchFloor`, `Body`, `FrontRailing`, `Roof`) untuk setiap bangunan guna membuktikan 0 piksel bocor antarlayer (khusus `windmill`: `Roof` utuh tanpa bolong segitiga, `FrontRailing` murni pagar galeri!).
   - **Bukti 3:** Hasil **`analyze_colors` Aseprite MCP** memastikan jumlah warna diskrit tajam (`~38–110` warna, 0 gradasi blur ratusan warna).
3. **Verifikasi Teknis Godot Headless (TANPA membuka jendela `opengl3`):**
   - `/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --import --quit` (exit 0, seluruh `.png.import` baru terbentuk).
   - `--check-only` pada `windmill_rotor.gd` (bila diubah untuk dukungan `z_index` di bawah `Roof`) dan probe headless memuat semua `.tscn` Batch 3 + 6 peta terdampak (`village`, `meadow`, `river`, `lake`, `desa_pertanian`, `kgate`, `kpasar`, `kpermukiman`, `kbawah`) dengan `0` error.
