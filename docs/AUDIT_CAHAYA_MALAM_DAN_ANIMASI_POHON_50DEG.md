# Audit & Perbaikan Cahaya Malam (`NightLightFx`), Kincir Angin, Animasi Pohon Rawa Batch 8A, & Margin Tepi Encounter (21 Peta)

**Tanggal:** 17 Desember 2026 (Audit Siklus 40C -> Perbaikan Selesai Siklus 44A)
**Status Akhir:** **SELESAI DIPERBAIKI - `0` bangunan berjendela gelap di malam hari (`22:00`) pada seluruh 21 peta.**
**Metode:** Verifikasi `--headless` Godot 4.7.2 penuh + Self-Review Gate Visual offline (`read_file` langsung pada overlay masker jendela; 0 live Godot, 0 skrip `.py`).

---

## 1. Ringkasan Eksekutif

| Area Audit / Perbaikan | Cakupan | Hasil Akhir (Pasca-44A) | Status |
| --- | --- | --- | --- |
| **Perbaikan Margin Tepi `WorldEncounterSpawner`** | `world_encounter_spawner.gd` (`WILD_EDGE_MARGIN = 24.0`, 4 arah kardinal) + uji 44 titik jalan (`861` sel unik, `3.584` node solid, `641` peti, `731` musuh) + `EncCell_22_36` | `bad=0`, `tertanam_musuh=0`, `kena_bangunan50=0`, `EncCell_22_36 ada_BanditCamp=false`, `HEXA_TRAVELER_REMARKS=16/16` (`0` flag = `""`), `--check-only` exit `0` | **SELESAI (LULUS)** |
| **Pohon Rawa Batch 8A (Sheet & Runtime)** | 5 spritesheet `tree_tall_swamp*_sheet.png` + `64` node `SproutTree` di `swamp.tscn` | `5/5` sheet (`512x124` / `384x92`), `19` warna diskrit, `0` piksel bocor tepi, `0` frame kosong; `64/64` node animasi 8-frame (`0..7`) lolos `0` galat | **LULUS 100%** |
| **Cahaya Malam `ModularHouse`** | `62` bangunan di `kgate`, `kpasar`, `kpermukiman`, `kbawah` | `62/62` `WindowGlow` & `PorchGlow` aktif pada `22:00` (`0` regresi) | **LULUS 100%** |
| **Cahaya Malam `BuildingProp`** | `18` bangunan (`12` gedung Akademi `bld_*` di `kakademi.tscn`) | `12/12` Akademi & seluruh bangunan berjendela aktif (`bp_roof_fp=0`, 0 atap biru menyala palsu); `RiverStarPond` & `RoadFountain` ornamen air (wajar) | **LULUS 100%** |
| **Cahaya Malam `LayeredBuilding`** | `124` node lintas 21 peta | **`83/83` (100%) bangunan berjendela nyata menyala hangat pada `22:00` (`24/24` temuan nyata diperbaiki)**; `0` false-positive struktur non-jendela; `2` instance `city_basic_shop` terverifikasi visual sebagai kios beranda terbuka tanpa kaca jendela (`PorchLight` lentera dinding aktif) | **SELESAI DIPERBAIKI (100%)** |
| **Animasi `WindmillRotor`** | `4` kincir angin (`village/Windmill`, `river/RiverWindmill`, `meadow/Windmill`, `desa_pertanian/Bangunan_8`) | `sp_b_blades_rot.png` (`5184x216`, `hframes=24`) & `_process(delta)` berputar mulus; jeda off-screen oleh `VisibleOnScreenNotifier2D` (optimasi CPU wajar) | **LULUS 100%** |

---

## 2. Verifikasi Perbaikan Margin Tepi `WorldEncounterSpawner` (Siklus 40C)

- **Perubahan di `godot/systems/world/world_encounter_spawner.gd`:**
  - Menambahkan `WILD_EDGE_MARGIN: float = 24.0` dan `WILD_EDGE_OFFSETS: Array[Vector2]` (4 arah kardinal `+-24 px`) pada `_is_open_wild_point(pos)` agar kemah/peti tidak menyentuh ubin kolisi air (`~16 px` di luar tepi `ContinentGeography.water_at`).
- **Hasil Verifikasi Headless:**
  - `--check-only`: **exit `0`**.
  - Uji ulang 44 sampel jalan Benua (`BenuaWorld`): `sel_unik=861`, `solid=3.584`, `peti=641`, `musuh=731`, **`bad=0`**, **`tertanam_musuh=0`**, **`kena_bangunan50=0`**.
  - `EncCell_22_36`: `ditemukan=true`, **`ada_BanditCamp=false`**.
  - `HEXA_TRAVELER_REMARKS`: **`16/16` flag utuh**, baseline `0` flag = `""`.

---

## 3. Audit Pohon Rawa Batch 8A (5 Sheet & 64 Node Runtime)

| Berkas Sheet | Ukuran PNG | Ukuran Frame | Bagi 8 | Warna Diskrit | Piksel Tepi Frame | Frame Kosong | Piksel Opaque/Frame (`0..7`) |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `tree_tall_swamp_sheet.png` | `512x124` | `64x124` | Ya | `19` | `0` | `0` | `2815, 2815, 2815, 2815, 2825, 2825, 2820, 2815` |
| `tree_tall_swamp_v2_sheet.png` | `512x124` | `64x124` | Ya | `19` | `0` | `0` | `2700, 2710, 2710, 2701, 2710, 2710, 2710, 2690` |
| `tree_tall_swamp_v3_sheet.png` | `512x124` | `64x124` | Ya | `19` | `0` | `0` | `2968, 2968, 2968, 2968, 2974, 2974, 2974, 2968` |
| `tree_tall_swamp_v4_sheet.png` | `512x124` | `64x124` | Ya | `19` | `0` | `0` | `2434, 2434, 2434, 2434, 2442, 2442, 2442, 2434` |
| `tree_tall_swamp_young_sheet.png` | `384x92` | `48x92` | Ya | `19` | `0` | `0` | `1517, 1521, 1517, 1517, 1517, 1521, 1517, 1517` |

- `swamp.tscn` memuat **`64/64`** node pohon rawa Batch 8A (`deepwood.tscn` = `288` pohon gelap/hutan, `forest.tscn` = `57` pohon hutan standar). Seluruh `64/64` node memiliki `hframes = 8` dan simulasi 16 langkah `_on_sway_tick(true)` melewati seluruh 8 frame unik (`0..7`) tanpa error (`tree_bad=0`).

---

## 4. Perbaikan Cahaya Malam (`NightLightFx` & `desa_pertanian.tscn`) - Siklus 44A

### 4.1 Dua Perbaikan yang Diterapkan

1. **`godot/maps/desa_pertanian.tscn` (`Bangunan_8` / `layered_village_mill.tscn`):**
   - Menghapus override lokal basi `enable_night_lights = false` (baris 133) sehingga kincir angin Desa Pertanian mengikuti prefab (`enable_night_lights = true`) dan menyala penuh pada malam hari.
2. **`godot/systems/world/night_light_fx.gd` (`_is_layered_body_key()` & `_compute_window_mask()`):**
   - Menambahkan deteksi khusus sprite dinding terpisah `_is_layered_body_key(key)` (`key.contains("/layered/") and key.ends_with("_body.png")`) yang diteruskan sebagai `body_only: bool` pada jalur sinkron (`window_glow_for`) maupun asinkron (`request_window_glow`), sehingga sprite tunggal `BuildingProp` (termasuk 12 gedung Akademi `bld_*`) **tidak berubah sama sekali** (`bp_roof_fp = 0`).
   - Khusus `body_only == true` (yang atapnya sudah terpisah di node `Roof`):
     - Batas vertikal atas diturunkan dari `0.34` ke `0.06` (`min_allowed_y = eff_top + int(eff_h * 0.06)`) agar jendela lantai atas dan menara lolos deteksi.
     - Batas horizontal dilebarkan dari `0.14..0.86` ke `0.08..0.92` agar jendela sayap samping (`village_mill_body`, `perm_manor_body`) menyala utuh simetris.
     - Kisi kaca horizontal lebar (`3.2 < bw/bh <= 3.8`, mis. `10x3` dan `11x3`) hanya diloloskan bila merupakan kaca biru langit cerah (`comp_max_b >= 140` & `comp_max_br >= 55`, menolak engsel besi pintu kusam) dan berpasangan dengan panel jendela lain (`normal_pane_count > 0 or wide_slats.size() >= 2`, menolak kotak dagangan tunggal di meja kios).

### 4.2 Hasil Verifikasi Sebelum vs Sesudah (Jam `22:00`, 21 Peta)

| Tekstur `layered/*_body.png` | Jumlah Instance | Piksel Cahaya (Sebelum -> Sesudah) | Hasil Self-Review Gate Visual (`read_file`) |
| --- | --- | --- | --- |
| `house_cottage_body.png` | **19** (`village` 2, `ibu_kota` 6, `desa_pertanian` 5, `desa_rempah` 3, `desa_ternak` 3) | `0 -> 182 px` | 6/6 kaca jendela menyala penuh, `0` piksel liar |
| `house_a_body.png` | **1** (`meadow/HouseMeadowW`) | `0 -> 182 px` | 6/6 kaca jendela menyala penuh, `0` piksel liar |
| `house_b_body.png` | **1** (`meadow/HouseMeadowE`) | `0 -> 182 px` | 6/6 kaca jendela menyala penuh, `0` piksel liar |
| `gatehouse_body.png` | **1** (`kgate/Gatehouse`) | `0 -> 252 px` | 2/2 jendela menara lengkung menyala penuh, `0` piksel liar |
| `city_service_bakery_body.png` | **1** (`kpasar/PasarBakery`) | `0 -> 201 px` | 8/8 kaca jendela lantai atas menyala penuh, `0` piksel liar |
| `village_mill_body.png` (+`desa_pertanian/Bangunan_8`) | **4** (`village`, `river`, `meadow`, `desa_pertanian`) | `303 -> 407 px` (`Bangunan_8`: mati -> menyala) | Jendela menara + 4/4 kaca gudang samping kiri kini menyala simetris (sebelumnya 2 kaca kiri terpotong `0.14*w`) |
| `perm_manor_body.png` *(bonus perbaikan)* | **1** (`kpermukiman`) | `553 -> 929 px` | Jendela dormer atap + 4/4 jendela sayap luar menyala simetris utuh |
| `city_service_apothecary_body.png` *(bonus perbaikan)* | **1** (`kpasar`) | `30 -> 231 px` | 8/8 kaca jendela lantai atas kini menyala utuh |
| `gar_barracks_body.png` *(bonus perbaikan)* | **1** (`kgate`) | `708 -> 918 px` | 3/3 jendela dormer atas menyala utuh, `0` engsel baru menyala |
| `kbw_warehouse_body.png` *(bonus perbaikan)* | **1** (`kbawah`) | `300 -> 603 px` | Jendela loteng atas menyala utuh, `0` engsel baru menyala |
| `city_basic_shop_body.png` *(klarifikasi visual)* | **2** (`kpasar/PasarShop`, `kpermukiman/PermVillaW3`) | `0 -> 0 px` (disengaja) | Inspeksi visual memastikan kios ini **tidak memiliki jendela kaca** (fasad depan terbuka beratap tenda + lentera dinding `PorchLight`); `30 px` biru di atas peti meja adalah tutup kotak dagangan sehingga sengaja dijaga tidak menyala palsu |

### 4.3 Hasil Probe Final (`22:00`, 21 Peta) & Anti-False-Positive

- `--headless --path godot --check-only --script res://systems/world/night_light_fx.gd`: **exit `0`**.
- `--headless --path godot --import --quit`: **exit `0`**.
- **`LayeredBuilding` (`124` node):** **`83/83` (100%) bangunan berjendela nyata memiliki `WindowGlow` aktif pada `22:00`** (`lb_glow_ok=83`), `0` false-positive pada 26 struktur non-jendela (sumur/gudang/tenda/lapak/pendopo/mausoleum), serta `0` false-positive tutup kotak meja pada `2` `city_basic_shop`.
- **`ModularHouse` (`62/62`):** `100%` aktif, `0` regresi.
- **`BuildingProp` (`12/12` Akademi `bld_*`):** `100%` aktif, **`bp_roof_fp = 0`** (0 piksel atap biru menyala palsu).
- **`WindmillRotor` (`4/4` kincir):** lolos penuh (`sp_b_blades_rot.png` `5184x216`, `hframes=24`, `_process(delta)` berputar halus, jeda off-screen `VisibleOnScreenNotifier2D` bekerja sesuai rancangan).
