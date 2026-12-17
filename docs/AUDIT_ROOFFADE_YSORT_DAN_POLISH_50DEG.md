# Audit & Perbaikan `RoofFadeArea` (Walk-Behind Coverage), `Y-Sort`, `ChimneySmokeRig`, & `BuildingGroundPolish` pada 21 Peta Aktif (50°)

**Tanggal:** 17 Desember 2026 (Siklus 48C)
**Status Akhir:** **SELESAI DIPERBAIKI - `0` celah mati walk-behind nyata, `0` asap cerobong tertutup atap, `0` efek melayang, `0` error runtime lintas 21 peta.**
**Metode:** Audit & verifikasi `--headless` Godot 4.7.2 penuh (`probe_rooffade_and_polish_50deg.gd` pada seluruh 21 peta + `--check-only` 5 skrip dunia; 0 live Godot, 0 skrip `.py`).

---

## 1. Ringkasan Eksekutif

| Area Audit | Cakupan | Sebelum Perbaikan | Sesudah Perbaikan | Status |
| --- | --- | --- | --- | --- |
| **`LayeredBuilding` `RoofFadeArea` (Walk-Behind)** | `124` bangunan di 21 peta | `26` bangunan berjendela/beratap memiliki celah mati `9..43 px` tepat di belakang dinding utara (`fade_miss=0`, `mask=0`) | **`0` celah mati nyata** (`2` entri `VillageRanch`/`Kandang` adalah halaman kandang terbuka tanpa atap di antara 2 bangunan - wajar); `0` false-fade sisi depan bangunan tertutup | **SELESAI DIPERBAIKI (100%)** |
| **`LayeredBuilding` `Y-Sort` & `Roof z_index`** | `124` bangunan di 21 peta | `ysort=0`, `roofz=0` (seluruh `Roof z >= 7`, `Body z < 7`) | `ysort=0`, `roofz=0` | **LULUS 100%** |
| **`ModularHouse` `RoofFadeArea` & 2-Layer `Y-Sort`** | `62` bangunan (`kgate`, `kpasar`, `kpermukiman`, `kbawah`) | `62/62` `BodyVisuals z=0` & `RoofVisuals z=7`, `fade_bad=0`, `z_bad=0` | `62/62` lulus penuh (`0` regresi) | **LULUS 100%** |
| **`BuildingProp` Akademi `FadeArea`** | `12` gedung Akademi `bld_*` di `kakademi.tscn` | `4` gedung (`AcadLabSW`, `AcadGreenhouseW`, `AcadDormE`, `AcadDormW`) memiliki celah mati `18..40 px` di belakang dinding utara | **`12/12` lulus penuh (`fade_bad=0`)** | **SELESAI DIPERBAIKI (100%)** |
| **`ChimneySmokeRig` `z_index` & Posisi** | `63` cerobong aktif di 21 peta | **`63/63` memiliki `z_index = 6 <= Roof z_index (7)`** sehingga kepulan asap tertutup atap; `0` asap melayang (`smk_flt=0`) | **`63/63` naik ke `z_index = 8`** (bersih di atas `Roof z=7` & Doll V2 `z=1..6`), `smk_z=0`, `smk_flt=0` | **SELESAI DIPERBAIKI (100%)** |
| **`BuildingGroundPolish` & `fx/building_life/`** | `7` tekstur 4-frame, `72` `BuildingMicroAnimRig`, `99` `GroundContactShadow` | `7/7` tekstur valid (lebar habis dibagi 4), `0` tekstur null, `0` efek melayang di luar siluet (`PorchFloor`+`Body`+`Roof`), `0` `print(` mentah, 100% static typing & `*.ref` | `7/7` valid, `mic_null=0`, `mic_flt=0`, `0` error runtime | **LULUS 100%** |

---

## 2. Temuan Nyata & Perbaikan yang Diterapkan

### 2.1 Temuan #1 - Seluruh `63/63` `ChimneySmokeRig` Tertutup Layer `Roof` (`z_index = 6 <= 7`)

- Sejak Siklus 25B, seluruh `LayeredBuilding/Roof` dinaikkan ke `ROOF_MIN_Z = 7` agar karakter Doll V2 (`z_index 1..6`) tidak tampak berdiri di atas atap. Namun `ChimneySmokeRig` masih menyetel `z_index = 6`, sehingga asap yang mengepul dari cerobong di bidang tengah atap terpotong di belakang genteng.
- **Perbaikan (2 baris):**
  - `godot/systems/world/chimney_smoke_rig.gd:163`: `z_index = 8` (sebelumnya `6`).
  - `godot/systems/world/layered_house_polish.gd:206`: `smk.z_index = 8` (sebelumnya `6`).
- **Hasil:** Seluruh **`63/63`** `ChimneySmokeRig` (termasuk `kakademi/StudentCenter` yang dibuat di `building_ground_polish.gd:516`) kini berada pada `z_index = 8` di atas `Roof` (`z=7`).

### 2.2 Temuan #2 - `26` `LayeredBuilding` + `4` Gedung Akademi `BuildingProp` Memiliki Celah Mati Walk-Behind (`9..43 px`)

Pada 30 instansi bangunan berikut, batas bawah `RoofFadeArea` / `FadeArea` berhenti `9..43 px` di sebelah utara tepi atas `CollisionShape2D` dinding utara, sehingga pemain yang berjalan tepat menyusuri bagian belakang dinding berdiri tersembunyi di balik atap tanpa memicu pemudaran atap (`alpha = 0.32`):

- **`LayeredBuilding` (`26` instansi lintas 15 prefab):**
  - `windmill.tscn` & `layered_village_mill.tscn` (`4`: `village/Windmill`, `river/RiverWindmill`, `meadow/Windmill`, `desa_pertanian/Bangunan_8`) - celah `16 px`
  - `layered_bandit_tower.tscn` (`2`: `deepwood/CampBandit_TowerE`, `CampBandit_TowerW`) - celah `36 px`
  - `layered_meadow_cave_entrance.tscn` (`1`: `meadow/CaveEntrance`) - celah `9 px`
  - `gar_hall.tscn` (`1`: `kgate/GarHall`) - celah `34 px`
  - `gar_barracks.tscn` (`1`: `kgate/GarBarracksW`) - celah `11 px`
  - `gar_barracks2.tscn` (`1`: `kgate/GarBarracksE`) - celah `12 px`
  - `barak_bayaran.tscn` (`1`: `kgate/BarakBayaran`) - celah `10 px`
  - `corner_l_house.tscn` & `_flip.tscn` (`3`: `kgate/SouthRowE2`, `kgate/SouthGuildHallW`, `kpermukiman/PermNE4`) - celah `43 px`
  - `city_service_inn.tscn` (`2`: `kgate/SouthTavern`, `kpasar/PasarInnBldg`) - celah `33 px`
  - `wide_townhouse.tscn` & `_flip.tscn` (`3`: `kgate/SouthRowW1`, `kpermukiman/PermSW1`, `kpermukiman/PermNW3`) - celah `22 px`
  - `city_service_apothecary.tscn` (`2`: `kpasar/PasarApothecary`, `kpermukiman/EastClinicHall`) - celah `26 px`
  - `city_service_bakery.tscn` (`1`: `kpasar/PasarBakery`) - celah `26 px`
  - `city_basic_townhouse.tscn` (`1`: `kpermukiman/PermVillaW2`) - celah `22 px`
  - `layered_balai_dewan.tscn` (`1`: `kpermukiman/BalaiDewan`) - celah `9 px`
  - `industrial_row.tscn` & `_flip.tscn` (`2`: `kbawah/KbwSE3b`, `kbawah/KbwNE3b`) - celah `23 px`
- **`BuildingProp` Akademi (`4` instansi di `kakademi.tscn`):**
  - `AcadLabSW` (`bld_lab.png`) - celah `40 px`
  - `AcadGreenhouseW` (`bld_greenhouse.png`) - celah `18 px`
  - `AcadDormE` & `AcadDormW` (`bld_house.png`) - celah `18 px`

**Perbaikan Terpusat & Non-Breaking (tanpa mutasi subresource bersama):**
- **`godot/systems/world/layered_building.gd` (`_ensure_roof_fade_walk_behind()`):** saat `_ready()`, menghitung tepi utara `CollisionShape2D` dinding (`col_top_local`); bila batas bawah `RoofFadeArea` berhenti di atas `col_top_local`, menduplikasi `RectangleShape2D` dan memperpanjang batas bawah tepat ke `col_top_local + 2.0` (aman berada di tepi utara kolisi, mustahil tersentuh dari sisi depan bangunan).
- **`godot/systems/world/building_prop.gd` (`_ensure_fade_area_walk_behind()`):** menerapkan perpanjangan aman yang sama untuk `FadeArea` pada `BuildingProp` non-pohon (`not (self is SproutTree)`).

**Catatan Wajar (Bukan Bug):**
- `village/VillageRanch` & `desa_ternak/Kandang` (`layered_village_ranch.tscn`) memiliki 2 `CollisionShape2D` terpisah (`BarnRoofFadeCol` di kiri & `ShelterRoofFadeCol` di kanan) dengan halaman kandang terbuka tanpa atap di tengahnya, sehingga titik sampel tengah tidak memudarkan atap secara disengaja.
- `16` instansi lapak/pendopo terbuka (`layered_stall_*.tscn`, `layered_market_pavilion.tscn`) sengaja memudarkan atap kanopi saat pemain berdiri di bawah tenda depan. Seluruh bangunan hunian/gedung tertutup memiliki **`0` false-fade** saat pemain berdiri di sisi depan (`y = col_bot + 8`).

---

## 3. Audit `BuildingGroundPolish` & `fx/building_life/`

### 3.1 Tekstur 4-Frame `godot/assets/art/fx/building_life/` (`7/7` Lulus)

| Berkas | Dimensi | Bagi 4 | Status |
| --- | --- | --- | --- |
| `fx_porch_lantern_4f.png` | `64x24` | Ya (`16x24`) | **OK** |
| `fx_academy_banner_4f.png` | `64x28` | Ya (`16x28`) | **OK** |
| `fx_citywall_banner_4f.png` | `64x28` | Ya (`16x28`) | **OK** |
| `fx_citywall_torch_4f.png` | `48x20` | Ya (`12x20`) | **OK** |
| `fx_grass_tuft_sway_4f.png` | `64x16` | Ya (`16x16`) | **OK** |
| `fx_sakura_petal_4f.png` | `64x16` | Ya (`16x16`) | **OK** |
| `fx_butterfly_4f.png` | `48x12` | Ya (`12x12`) | **OK** |

### 3.2 Audit Statis & Runtime

- Seluruh 5 skrip (`building_ground_polish.gd`, `layered_house_polish.gd`, `chimney_smoke_rig.gd`, `layered_building.gd`, `building_prop.gd`):
  - `--check-only`: **`CHECK_ONLY_5_PASS`** (exit `0` semua).
  - Static typing 100%, referensi autoload `*.ref`, `0` `print(` mentah.
- Seluruh `99` `GroundContactShadow`, `72` `BuildingMicroAnimRig`, dan `63` `ChimneySmokeRig` lintas 21 peta terinstansiasi bersih tanpa `null` tekstur (`mic_null=0`), tanpa efek melayang keluar siluet `PorchFloor+Body+Roof` (`mic_flt=0`, `smk_flt=0`), dan `0` galat runtime.
