# Audit Visual & Warna Aset `props/` & `village_utilities/` — Legenda Lumina

**Tanggal:** 2026-12-16  
**Auditor:** `building-audit-batch3` (Continuous Research & Execution Swarm — Siklus 21A)  
**Cakupan:** Pemindaian penuh seluruh **120 PNG** di `godot/assets/art/props/` (termasuk sub-folder `city/`, `farm/`, `shop_signs/`, `village_week/`) + **5 PNG aktif** di `godot/assets/art/buildings/village_utilities/` & `sp_b_covered_well.png` (`sp_b_well.png` ikut diaudit status pemakaiannya).  
**Metode:** Cross-check referensi aktif lintas `godot/maps/`, `systems/`, `core/`, `ui/`, `data/` + audit warna diskrit Aseprite Lua di scratch (`0 .py`, `0` edit PNG, `0` live window Godot) + inspeksi visual langsung via `read_file`.

**Status Terkini (Pasca Quick-Fix `fence_broken.png` — Siklus 22D):** **`117 / 117` (100,0%)** prop & utilitas aktif + **`2 / 2`** jembatan + **`4 / 4`** aset transportasi dagang = **`123 / 123` (100,0% TAJAM 50°, `<= 41` warna, `0` `#000000`)**!

---

## 1. Ringkasan Eksekutif

- **Skor Ketajaman Global:** **`117 / 117` (100,0%)** aset aktif di `props/` & `village_utilities/` (plus `2/2` `bridges/` & `4/4` `transport/` = **`123 / 123`**) kini **100% TAJAM 50° (`<= 41` warna diskrit, `0` piksel `#000000`)**!
- **Anomali Tunggal Sebelumnya (`fence_broken.png`, `397` warna) -> SELESAI DIPERBAIKI IN-PLACE (`tools/art/buildings_50deg/build_fix_fence_broken.lua`, 0 `.py`):**
  - **`assets/art/props/village_week/fence_broken.png`** (`46×18`): **`397 -> 6` warna (`-98,5%`)**, `0` semi-alpha, `0` `#000000`, outline `#360501` hangat Village (bukti Before vs After di `docs/previews/buildings_50deg_batch7/fix_fence_broken_before_after.png`).
- **Status `village_utilities/` & Sumur:**
  - Ke-4 layer `buildings/village_utilities/well_{PorchFloor,Body,FrontRailing,Roof}.png` (dipakai `well.tscn` di `kgate` & `river`) sangat tajam: **`3`, `12`, `5`, & `8` warna** (`0` semi-alpha, `0` `#000000`)!
  - `buildings/sp_b_covered_well.png` juga tajam (**`36` warna**).
  - `buildings/sp_b_well.png` (`85×75`, `2.179` warna) terkonfirmasi **ORPHAN (`0` peta & `0` `.tscn` aktif)** — hanya tercatat sebagai string pola lama di `world_env_binder.gd` & `building_ground_polish.gd`.
- **8 PNG di `props/` terkonfirmasi ORPHAN (`0` referensi aktif)** — dicatat di Bagian 4.

---

## 2. Ringkasan Audit Warna Per Kelompok (117 PNG Aktif)

| Kelompok Folder | Jumlah PNG Aktif | Rentang Warna Diskrit | Jumlah Blur (`> 100` warna) | `#000000` | Status 50° |
|---|---:|---:|---:|---:|---|
| `assets/art/props/` *(akar)* | 59 | `4 – 41` warna | **0** | `0` | **100% Tajam** |
| `assets/art/props/city/` | 34 | `4 – 15` warna | **0** | `0` | **100% Tajam** |
| `assets/art/props/farm/` | 6 | `2 – 13` warna | **0** | `0` | **100% Tajam** |
| `assets/art/props/shop_signs/` | 8 | `16 – 27` warna | **0** | `0` | **100% Tajam** |
| `assets/art/props/village_week/` | 5 | `3 – 37` warna | **0** *(pasca-fix `fence_broken` `397->6w`)* | `0` | **100% Tajam** |
| `assets/art/buildings/village_utilities/` | 4 | `3 – 12` warna | **0** | `0` | **100% Tajam (4-Layer)** |
| `assets/art/buildings/sp_b_covered_well.png` | 1 | `36` warna | **0** | `0` | **100% Tajam** |
| **TOTAL `props/` + `village_utilities/`** | **117** | **`2 – 41` warna** | **0** | **`0`** | **`100,0%` Tajam** |

---

## 3. Detail Temuan Anomali Tunggal & Rincian Utilitas

### A. Perbaikan Quick-Fix Anomali Tunggal (`fence_broken.png` — SELESAI!)

| Berkas PNG | Dimensi | Warna Sebelum | Warna Sesudah | Semi-Alpha | `#000000` | Hasil Verifikasi |
|---|---:|---:|---:|---:|---:|---|
| **`assets/art/props/village_week/fence_broken.png`** | `46×18` | `397` | **6** (`-98,5%`) | `0` | `0` | **SELESAI** — dua tiang kayu oak Village + papan patah berserpihan tajam 50° (`#360501`), master `.aseprite` di `tools/art/buildings_50deg/fence_broken.aseprite`, bukti di `docs/previews/buildings_50deg_batch7/fix_fence_broken_before_after.png`. |

### B. Rincian Utilitas Sumur (`village_utilities/` & `sp_b_*well.png`)

| Berkas PNG | Dimensi | Warna Unik | Semi-Alpha | `#000000` | Status Pemakaian |
|---|---:|---:|---:|---:|---|
| `buildings/village_utilities/well_PorchFloor.png` | `128×176` | **3** | `0` | `0` | Aktif (`well.tscn` -> `kgate`, `river`) — **Tajam** |
| `buildings/village_utilities/well_Body.png` | `128×176` | **12** | `0` | `0` | Aktif (`well.tscn` -> `kgate`, `river`) — **Tajam** |
| `buildings/village_utilities/well_FrontRailing.png` | `128×176` | **5** | `0` | `0` | Aktif (`well.tscn` -> `kgate`, `river`) — **Tajam** |
| `buildings/village_utilities/well_Roof.png` | `128×176` | **8** | `0` | `0` | Aktif (`well.tscn` -> `kgate`, `river`) — **Tajam** |
| `buildings/sp_b_covered_well.png` | `74×102` | **36** | `0` | `0` | Aktif (`covered_well.tscn`) — **Tajam** |
| `buildings/sp_b_well.png` | `85×75` | `2.179` | `0` | `0` | **Orphan (`0` peta/`0` `.tscn`)** — aman diarsipkan (bukan aset aktif) |

### C. Sampel 10 Prop Aktif Terbanyak Warnanya di Kelompok Tajam (Semua `<= 41` Warna!)

| Berkas PNG | Dimensi | Warna Unik | Semi-Alpha | Status |
|---|---:|---:|---:|---|
| `assets/art/props/village_stairs.png` | `48×28` | **41** | `32` *(bayangan tepi)* | **Tajam** |
| `assets/art/props/home_exterior_upgrades.png` | `192×96` | **39** | `137` *(lembar 8 upgrade)* | **Tajam** |
| `assets/art/props/snow_ancient_brazier.png` | `30×42` | **37** | `11` | **Tajam** |
| `assets/art/props/village_week/soup_pot.png` | `62×82` | **37** | `0` | **Tajam** |
| `assets/art/props/snow_tapal_sled.png` | `38×26` | **34** | `41` | **Tajam** |
| `assets/art/props/snow_wayfinder_cairn.png` | `22×30` | **34** | `2` | **Tajam** |
| `assets/art/props/village_stone_wall_corner.png` | `24×28` | **34** | `0` | **Tajam** |
| `assets/art/props/village_stone_wall_short.png` | `40×28` | **33** | `0` | **Tajam** |
| `assets/art/props/acad_dragon_statue.png` | `64×83` | **32** | `0` | **Tajam** |
| `assets/art/props/acad_observatory.png` | `76×115` | **32** | `0` | **Tajam** |

---

## 4. Catatan 8 PNG Orphan di `assets/art/props/` (`0` Referensi Aktif)

Berkas berikut ada di disk tetapi tidak direferensikan oleh peta maupun skrip aktif (aman dipertahankan untuk dekorasi masa depan atau diarsipkan bersama rencana pembersihan):
- `assets/art/props/acad_cafe_set.png`
- `assets/art/props/crop_pumpkin.png`
- `assets/art/props/city/city_basket_empty.png`
- `assets/art/props/city/city_bucket.png`
- `assets/art/props/city/city_butcher_board.png`
- `assets/art/props/city/city_crate_fruit_open.png`
- `assets/art/props/city/city_linen_stack.png`
- `assets/art/props/city/city_meat_rack.png`

---

## 5. Audit Tambahan — Jembatan (`bridges/`) & Aset Transportasi Dagang (`transport/`)

Seluruh **6 aset** di kedua folder ini **100% TAJAM 50° (`9–15` warna, `0` `#000000`)**:

| Berkas PNG | Dimensi | Warna Unik | Semi-Alpha | `#000000` | Status 50° |
|---|---:|---:|---:|---:|---|
| `assets/art/bridges/river_2.png` | `160×48` | **9** | `0` | `0` | **Lulus (Tajam 50°)** — jembatan kayu horizontal Sungai Senja |
| `assets/art/bridges/snow_0.png` | `192×48` | **11** | `36` *(tepi salju)* | `0` | **Lulus (Tajam 50°)** — jembatan kayu horizontal salju & padang |
| `assets/art/transport/boat_trade_sheet.png` | `256×192` | **15** | `0` | `0` | **Lulus (Tajam 50°)** — armada perahu dagang `WorldTransportSim` |
| `assets/art/transport/carry_goods_basket.png` | `60×20` | **11** | `0` | `0` | **Lulus (Tajam 50°)** |
| `assets/art/transport/carry_grain_sack.png` | `60×20` | **9** | `0` | `0` | **Lulus (Tajam 50°)** |
| `assets/art/transport/carry_peddler_pack.png` | `60×20` | **12** | `0` | `0` | **Lulus (Tajam 50°)** |

