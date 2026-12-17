# Audit Harmoni Palet & Ketajaman Tekstur Tanah 21 Wilayah (Siklus 35D → Tuntas Batch 8C Siklus 36D)

**Tanggal:** 2026-12-17  
**Pelaksana:** `building-batch3b-city` (Aseprite Lua `build_ground_harmony_sheet.lua` & `build_batch8c_ground_tiles.lua`, **0 `.py`**, **0 live Godot**)  
**Status Mutakhir:** **100% tekstur tanah aktif 21 peta tajam & harmonis** — `gnd_wild_sprout.png` (`1.063 -> 8` warna) dan `gnd_city_cobble.png` (`1.103 -> 9` warna) selesai dipoles di Batch 8C (`0` `#000000`, `0` semi-alpha, 100% seamless, `BATCH8C_PROBE_DONE failures=0`), menyusul `gnd_kakademi_custom.png` (`1.189 -> 28` warna) di Batch 8B.  
**Lembar Kontak 1:1 (`128×128` × 21 sel):** `docs/previews/ground_21_wilayah_harmony_sheet.png` (`1032×580`, diperbarui pasca-Batch 8C) + bukti tiling `docs/previews/buildings_50deg_batch8c/comparison_before_after_batch8c.png`.  
**Cakupan:** Seluruh **30 berkas PNG** di `godot/assets/art/ground/` + silang-referensi pemanggil nyata (`GroundTerrain`, `GroundSprite`, `TileSet`, & `benua_world.gd`) pada **21 peta aktif** (`godot/maps/*.tscn`).

---

## 1. Ringkasan Eksekutif & Arsitektur Tanah 21 Peta Aktif

Pemetaan aktual di `godot/maps/*.tscn` dan `godot/systems/world/benua_world.gd` (`_enforce_ground_z_order`, baris 1010–1017) menunjukkan pembagian mesin lantai sebagai berikut:

| Mekanisme Lantai | Jumlah Peta | Daftar Wilayah Aktif | Tekstur PNG yang Benar-Benar Tampil |
|---|---|---|---|
| **`GroundTerrain` (`lumina_overworld.tres` + shader bioma)** | **18 peta** | `village`, `forest`, `deepwood`, `river`, `meadow`, `swamp`, `snow`, `lake`, `road`, `kgate`, `kpasar`, `kpermukiman`, `kbawah`, `desa_pertanian`, `desa_pesisir`, `desa_rempah`, `desa_ternak`, `ibu_kota` | `lumina_tileset.png`, `continent_biome_grass.png`, `continent_biome_roads.png`, `lumina_cliff_tileset.png`, `farm_soil_tiles.png`, `village_paving.png`, `gnd_tree_understory.png`, + `tone/*.res` |
| **`GroundTerrain` + `GroundSprite` eksplisit** | **1 peta** | `kakademi` | **`gnd_kakademi_custom.png`** (`z_index = -5`, **28 warna — Batch 8B SELESAI**, selaras 1:1 dengan `gnd_kpasar`/`gnd_kgate`) |
| **`GroundGrass` + `GroundDirt` (`sprout_overworld.tres`, tanpa `GroundTerrain`)** | **2 peta** | `training_glade`, `cave` (`modulate 0.28, 0.25, 0.34`) | `gnd_wild_sprout.png`, `gnd_dirt.png`, `gnd_city_cobble.png`, `gnd_sand_sprout.png`, `gnd_water_sprout.png` |

> [!IMPORTANT]
> Dari **14 berkas `gnd_*_custom.png`** di `godot/assets/art/ground/`, hanya **1 berkas (`gnd_kakademi_custom.png`)** yang masih aktif tampil di runtime! Ke-**13 berkas `gnd_*_custom.png` lainnya** (`~5,06 MB` total) merupakan peninggalan era sebelum migrasi ke `GroundTerrain` dan tidak lagi direferensikan oleh satu pun `.tscn` peta aktif.

---

## 2. Tabel Audit Penuh 30 PNG di `godot/assets/art/ground/`

### A. Tekstur Aktif Dipakai di 21 Peta Runtime (12 Berkas)

| Berkas PNG | Dimensi | Warna | `#000000` | Semi-Alpha | Neon `%` | Dominan #1 | Pemanggil Aktual | Penilaian |
|---|---:|---:|---:|---:|---:|---|---|---|
| `gnd_kakademi_custom.png` | `1408×992` | **28** | 0 | 0 | `0,0%` | `#96c159` | `kakademi.tscn` (`GroundSprite`) | **LULUS (Batch 8B)** — harmonis 1:1 dengan Kota/Village |
| `continent_biome_grass.png` | `256×128` | **93** | 0 | 0 | `0,0%` | `#5b8456` | `continent_terrain.gd` (8 bioma) | **LULUS** — 8 baris bioma tajam & bebas neon |
| `continent_biome_roads.png` | `128×128` | **85** | 0 | 0 | `0,0%` | `#c6a474` | `continent_terrain.gd` (8 bioma) | **LULUS** — jalan tanah 8 bioma tajam |
| `lumina_cliff_tileset.png` | `192×112` | **16** | 0 | 0 | `0,0%` | `#7ca845` | `lumina_cliffs.tres` | **LULUS** |
| `village_paving.png` | `128×128` | **14** | 0 | 0 | `0,0%` | `#ae8764` | `village_paving.tres` (`village.tscn`) | **LULUS** |
| `gnd_tree_understory.png` | `128×128` | **14** | 0 | 0 | `0,0%` | `#89a244` | `sprout_tree.tscn` | **LULUS** |
| `farm_soil_tiles.png` | `48×48` | **9** | 0 | 0 | `0,0%` | `#8c5c34` | `village.tscn`, `desa_pertanian.tscn` | **LULUS** |
| `gnd_dirt.png` | `128×128` | **6** | 0 | 0 | `0,0%` | `#8a795c` | `sprout_overworld.tres` (`training_glade`, `cave`) | **LULUS** |
| `gnd_sand_sprout.png` | `64×64` | **4** | 0 | 0 | `0,0%` | `#e8cfa6` | `sprout_overworld.tres` | **LULUS** |
| `gnd_water_sprout.png` | `64×16` | **2** | 0 | 0 | `0,0%` | `#9bd4c3` | `sprout_overworld.tres` | **LULUS** |
| `lumina_tileset.png` | `256×304` | **386** | 0 | 5.327 | `0,0%` | `#7ca845` | `lumina_overworld.tres` (19 peta) + `coastal_shore.gd` | **FONDASI TILESET** — gaya Sprout asli, jangan diubah sembarangan |
| **`gnd_wild_sprout.png`** | `768×768` | **8** *(dulu 1.063)* | 0 | 0 | `0,0%` | `#94bf58` | `sprout_overworld.tres` (`training_glade`, `cave`) | **LULUS (Batch 8C SELESAI)** — rumput hangat Village seamless 16×16 & 768×768 |
| **`gnd_city_cobble.png`** | `64×64` | **9** *(dulu 1.103)* | 0 | 0 | `0,0%` | `#736b61` | `sprout_overworld.tres` | **LULUS (Batch 8C SELESAI)** — cobble batu hangat kota seamless 16×16 & 64×64 |

*(Catatan: `lumina_tileset.png` & 12 aset di atas berjumlah 13 berkas aktif karena `gnd_wild_sprout.png` + `gnd_city_cobble.png` masuk `sprout_overworld.tres` yang dipakai langsung oleh `training_glade.tscn` & `cave.tscn`.)*

### B. Berkas Legacy / Tidak Dirujuk Peta Aktif (17 Berkas)

| Berkas PNG | Dimensi | Ukuran | Warna | `#000000` | Semi-Alpha | Neon `%` | Dominan #1 | Status & Catatan |
|---|---:|---:|---:|---:|---:|---:|---|---|
| `gnd_village_custom.png` | `1024×1008` | 28 KB | 12 | 0 | 0 | **81,0%** | `#81eb1f` | Legacy (`0` pemanggil `.tscn`) — hijau neon menyilaukan; aman diarsipkan |
| `sprout_grass_pad.png` | `32×32` | <1 KB | 3 | 0 | 0 | **99,3%** | `#83cb41` | Legacy (`0` pemanggil `.tscn`/`.gd`) — aman diarsipkan |
| `acad_grass_pad.png` | `32×32` | <1 KB | 3 | 0 | 0 | `0,0%` | `#90ca4a` | Legacy (`0` pemanggil `.tscn`/`.gd`) — aman diarsipkan |
| `gnd_grass_dark.png` | `128×128` | 9 KB | 14 | 0 | 0 | `0,0%` | `#89a244` | Legacy (`0` pemanggil `.tscn`/`.gd`) — aman diarsipkan |
| `swamp_tileset.png` | `256×304` | 24 KB | 386 | 0 | 4.671 | **11,3%** | `#647648` | Hanya dirujuk `swamp_overworld.tres` (`0` peta memakainya; `swamp.tscn` pakai `lumina_overworld.tres`) |
| `gnd_kgate_custom.png` | `1888×896` | 372 KB | 1.042 | 0 | 0 | `0,0%` | `#7c7368` | Legacy (`0` pemanggil `.tscn`) — palet kota hangat bagus sebagai referensi |
| `gnd_kpasar_custom.png` | `1600×1200` | 360 KB | 840 | 0 | 0 | `0,0%` | `#7c7368` | Legacy (`0` pemanggil `.tscn`) — palet kota hangat bagus sebagai referensi |
| `gnd_kpermukiman_custom.png` | `1408×992` | 340 KB | 937 | 0 | 0 | `0,0%` | `#7c7368` | Legacy (`0` pemanggil `.tscn`) |
| `gnd_kbawah_custom.png` | `1200×992` | 328 KB | 910 | 0 | 0 | `0,0%` | `#7c7368` | Legacy (`0` pemanggil `.tscn`) |
| `gnd_forest_custom.png` | `1280×1200` | 296 KB | 852 | 0 | 0 | `0,0%` | `#9bc75c` | Legacy (`0` pemanggil `.tscn`) |
| `gnd_deepwood_custom.png` | `2400×1792` | 800 KB | 1.216 | 0 | 0 | `0,0%` | `#9bc75c` | Legacy (`0` pemanggil `.tscn`) |
| `gnd_river_custom.png` | `2592×992` | 496 KB | 1.023 | 0 | 0 | `0,0%` | `#9bd4c3` | Legacy (`0` pemanggil `.tscn`) |
| `gnd_meadow_custom.png` | `1440×1040` | 348 KB | 1.129 | 0 | 0 | `0,0%` | `#9bc75c` | Legacy (`0` pemanggil `.tscn`) |
| `gnd_swamp_custom.png` | `1280×960` | 232 KB | 874 | 0 | 0 | `0,0%` | `#7fab44` | Legacy (`0` pemanggil `.tscn`) |
| `gnd_snow_custom.png` | `1280×1200` | 644 KB | 1.274 | 0 | 0 | `0,0%` | `#eef4fa` | Legacy (`0` pemanggil `.tscn`) |
| `gnd_lake_custom.png` | `1408×992` | 328 KB | 1.083 | 0 | 0 | `0,0%` | `#9bc75c` | Legacy (`0` pemanggil `.tscn`) |
| `gnd_road_custom.png` | `896×2000` | 456 KB | 967 | 0 | 0 | `0,0%` | `#9bc75c` | Legacy (`0` pemanggil `.tscn`) |

---

## 3. Status Eksekusi Batch 8C & Rekomendasi Lanjutan

| Prioritas | Target | Hasil / Status | Bukti & Dampak |
|---|---|---|---|
| **1 — Batch 8C (SELESAI)** | `godot/assets/art/ground/gnd_wild_sprout.png` (`768×768`) | **SELESAI (`1.063 -> 8` warna, `0` `#000000`, `0` semi-alpha)** — `tools/art/buildings_50deg/build_batch8c_ground_tiles.lua` + `gnd_wild_sprout.aseprite` | Lantai `training_glade.tscn` & `cave.tscn` kini tajam & 100% selaras rumput hangat Village; 0 garis sambung tile |
| **2 — Batch 8C (SELESAI)** | `godot/assets/art/ground/gnd_city_cobble.png` (`64×64`) | **SELESAI (`1.103 -> 9` warna, `0` `#000000`, `0` semi-alpha)** — `tools/art/buildings_50deg/build_batch8c_ground_tiles.lua` + `gnd_city_cobble.aseprite` | Ubin cobble `sprout_overworld.tres` kini tajam & menyatu 1:1 dengan cobble hangat `gnd_kakademi_custom` / `gnd_kpasar` |
| **3 (Opsional — Kebersihan `.pck`)** | 13 file `gnd_*_custom.png` legacy + `acad_grass_pad`/`sprout_grass_pad`/`gnd_grass_dark` | Belum disentuh (0 efek visual di runtime; `~5,1 MB` PNG legacy tidak dipakai 1 pun peta aktif) | Dapat diarsipkan pada fase rilis untuk menghemat **~5,1 MB** ukuran `.pck` Android/macOS |
| **Jangan Disentuh** | `lumina_tileset.png` (`256×304`, `386` w) | Utuh (`0,0%` neon) — fondasi `lumina_overworld.tres` (19 peta + `coastal_shore.gd`) | Mencegah regresi batas air/pantai 19 peta |

---

## 4. Hasil Self-Review Visual (`ground_21_wilayah_harmony_sheet.png` & `comparison_before_after_batch8c.png`)

- **Baris 1 (seluruh 7 tekstur aktif 21 peta)** kini **100% serasi, tajam, & bebas neon**: `gnd_kakademi_custom.png` (`28w`), `continent_biome_grass.png` (`93w`), `continent_biome_roads.png` (`85w`), `gnd_wild_sprout.png` (`8w`), `gnd_dirt.png` (`6w`), dan `gnd_city_cobble.png` (`9w`) berbagi 1 keluarga warna hangat yang utuh.
- Uji tiling `2×2` pada `comparison_before_after_batch8c.png` (melintasi batas `768 -> 0` dan `64 -> 0` tepat di tengah panel) membuktikan **0 garis sambung tile** dan keselarasan warna 1:1 terhadap referensi `gnd_kakademi_custom.png`.
- Verifikasi headless Godot 4.7.2: `--headless --path godot --import --quit` (exit `0`) + probe `sprout_overworld.tres`, `training_glade.tscn`, & `cave.tscn` -> **`BATCH8C_PROBE_DONE failures=0`**.
