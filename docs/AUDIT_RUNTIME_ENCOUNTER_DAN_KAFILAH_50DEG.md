# Audit Fisika Runtime `BenuaWorld`: Encounter, Situs Benua & Rute Kafilah vs Collider Bangunan 50°

**Tanggal Audit:** 16 Desember 2026 (Siklus 37A)  
**Mesin Verifikasi:** Godot 4.7.2 Headless; `BenuaWorld.start_at` + `update_streaming_at` + `ContinentTerrain.warm_up` + `ContinentSites.update_at` + `WorldEncounterSpawner._update_cells`, lalu `PhysicsDirectSpaceState2D.intersect_shape` (tanpa jendela live, tanpa `.py`).  
**Model uji:** kaki pemain `12×6` (mask `137`), bentuk gerobak `28×12` (rute kafilah), lingkaran pencari interaksi `r = 24`, margin `-0.2 px`.

> **Status Akhir: 0 rute kafilah terhalang · 0 interaktif tak terjangkau · 0 musuh tertanam · 0 objek runtime menabrak bangunan 50°.**  
> Hanya **2 dari 3.607** solid encounter (1 perkemahan bandit + petinya di sel `EncCell_22_36`) dan **8 prop situs `activity_13`** menyentuh tabrakan tanah (tile); seluruhnya terkait medan, bukan bangunan 50°, dan bersifat disengaja/ringan (Bagian 3 & 4).

---

## 1. Ringkasan Eksekutif

| Indikator | Hasil | Status |
| :--- | :---: | :---: |
| Rute kafilah per wilayah (`WorldTransportSim.REGION_ROAD_PATHS`, 12 jalur di 11 wilayah) | **2.449 titik** (langkah 6 px) | — |
| Titik rute terhalang bangunan 50° / dinding / tile (kaki `12×6`) | **0** | **LULUS** |
| Titik rute sempit untuk gerobak `28×12` | **0** | **LULUS** |
| Situs benua (`ContinentSites`, 6 landmark + 16 aktivitas) | **22 / 22 muncul**, **168** solid, **42** interaktif | — |
| Solid situs menabrak bangunan 50° | **0** | **LULUS** |
| Solid situs menyentuh tabrakan tanah (tile) | **8** (semuanya `activity_13`, batu tebing/lumut-air, disengaja) | **LULUS** *(catatan)* |
| Interaktif situs tak terjangkau | **0 / 42** | **LULUS** |
| Sampel encounter (`WorldEncounterSpawner`, 44 titik tengah jalan raya benua) | **3.607** solid unik, **6.399** area interaksi, **737** musuh, **645** peti | — |
| Solid encounter menabrak bangunan 50° | **0** | **LULUS** |
| Solid encounter menyentuh tabrakan tanah (tile) | **2** (perkemahan bandit + peti di `EncCell_22_36`) | **CATATAN** |
| Solid encounter yang hanya bersinggungan dengan prop/pohon (non-serius) | **15** | — |
| Interaktif encounter tak terjangkau | **0 / 6.399** | **LULUS** |
| Musuh encounter tertanam | **0 / 737** | **LULUS** |

---

## 2. Rute Kafilah (`WorldTransportSim.REGION_ROAD_PATHS`)

Gerobak kafilah (`HorseCart`) adalah `Node2D` tanpa fisika: ia menelusuri `route_points` dari `REGION_ROAD_PATHS` tanpa tabrakan. Karena itu audit mengukur apakah jalur yang dijanjikan "bebas kolisi" benar-benar tidak menembus bangunan 50°, tembok, atau tile, di `BenuaWorld` (runtime nyata).

| Jalur | Wilayah (`BenuaWorld`) | Titik diuji | Terhalang (kaki `12×6`) | Sempit (gerobak `28×12`) |
| :--- | :--- | :-: | :-: | :-: |
| `village` | `village` | 146 | 0 | 0 |
| `lake` | `lake` | 104 | 0 | 0 |
| `road` | `road` | 428 | 0 | 0 |
| `road_from_west` | `road` | 426 | 0 | 0 |
| `kgate` | `kgate` (koridor Gatehouse `x = 1300`) | 159 | 0 | 0 |
| `kpasar` | `kpasar` | 80 | 0 | 0 |
| `kbawah` | `kbawah` | 125 | 0 | 0 |
| `desa_pertanian` | `desa_pertanian` | 33 | 0 | 0 |
| `desa_rempah` | `desa_rempah` | 172 | 0 | 0 |
| `ibu_kota_west` | `ibu_kota` | 483 | 0 | 0 |
| `desa_pesisir` | `desa_pesisir` | 117 | 0 | 0 |
| `swamp` | `swamp` | 176 | 0 | 0 |
| **Total** | | **2.449** | **0** | **0** |

Catatan: koridor `kgate` melewati celah Gatehouse (`x = 1300`) dan tetap bebas setelah pergeseran `GateNWYardShed` Siklus 37A (gudang berada di `x = 947..1065`, jauh dari koridor).

Pos kafilah `CaravanStationCounter` (`kgate`) dan pelabuhan perahu niaga (`CURATED_BOAT_SHORE_SPOTS`) tidak diubah; loket kafilah terbukti terjangkau pada Siklus 34A.

---

## 3. Situs Benua (`ContinentSites`, 22 rekaman `benua_design.json`)

Setiap situs dimuat dengan memindahkan pemain ke koordinat dunianya (jarak spawn `900 px`), lalu seluruh solid (`StaticBody2D`) & interaktif (`Area2D` lapis 64) di bawah node situs diuji.

| Kelompok | Situs | Hasil |
| :--- | :--- | :--- |
| Landmark (6) | `ruins` (34 anak), `tower` (13), `stones` (10), `fort` (34), `lighthouse` (9), `tree` (10) | 0 menabrak |
| Aktivitas (16) | `activity_1..16` (6 s.d. 71 anak) | 8 sentuhan tile pada `activity_13` saja |

`activity_13` (`25610, 20294`, jenis `nature`): `SiteInspectProp`, `BatuTebing1..5`, `BatuLumutAir`, dan 1 `StaticBody2D` batu menyentuh tabrakan tanah. Namanya sendiri menunjukkan batu tebing & batu lumut di air, jadi bersinggungan dengan tile tebing/air memang disengaja. Seluruh **42 interaktif situs dapat dijangkau**.

---

## 4. Encounter Liar (`WorldEncounterSpawner`, sel `768 px`)

Pembangkitan encounter hanya menaruh objek pada titik terbuka `_is_open_wild_point` (daratan, bukan air, di luar persegi wilayah + `96 px`). Bangunan 50° seluruhnya berada di dalam persegi wilayah, sehingga secara konstruksi encounter tidak mungkin menabraknya (terverifikasi: `enc_bld_hits = 0`).

Sampel: 44 titik tengah jalan raya benua (`roads`), masing-masing memuat cincin 5×5 sel (batas muat 2, batas buang 3) dan menunggu 4 `physics_frame`.

| Jenis objek (anak sel) | Jumlah unik |
| :--- | :-: |
| `Node2D` (perkemahan, reruntuhan, gatherable, titik istirahat) | 3.823 |
| `AmbientAnimal` | 1.487 |
| `EnemyBase` | 737 |
| `ChestProp` | 645 |

**Satu-satunya anomali nyata:** sel `EncCell_22_36`, perkemahan bandit di sekitar `(17263, 28214)` dan petinya di `(17253, 28205)` bersinggungan dengan tabrakan tanah (tile) sehingga dua solid menyentuh tile. Interaksi peti tetap terjangkau (`ia_bad = 0`) dan tidak ada musuh yang tertanam. **Akar masalah:** `_is_open_wild_point` memakai `ContinentGeography.is_land` + `water_at` (poligon) tanpa jarak aman ke tile air/tebing. **Rekomendasi (tidak diubah, logika inti spawner):** tambahkan uji margin `~24 px` (mis. `not water_at(pos ± 24 px)`) pada `_is_open_wild_point`, atau tolak titik yang tabrakan tile melalui `PhysicsDirectSpaceState2D`.

---

## 5. Verifikasi Ulang 3 Pergeseran Bangunan 50° (Siklus 37A bagian 1)

Rekomendasi `AUDIT_PETI_SPAWNER_DAN_KORIDOR_50DEG.md` 3/3 diterapkan dan diuji di scene standalone terkait.

| Peta | Bangunan | Sebelum -> Sesudah | Tumpang tindih collider | Titik NPC/spot/jadwal/spawn diuji | Tertanam | Interaktif tak terjangkau |
| :--- | :--- | :---: | :-: | :-: | :-: | :-: |
| `kgate` | `GateNWYardShed` | `(970,146) -> (1006,146)` | **0** (sebelumnya `35×36` dengan `SouthRowW1`) | 154 | **0** | **0 / 24** |
| `meadow` | `HouseMeadowW` | `(150,248) -> (150,262)` | **0** (sebelumnya `16×10` dengan `Windmill`) | 46 | **0** | **0 / 10** |
| `kpermukiman` | `PermSW4_b` | `(548,860) -> (548,868)` | **0** (sebelumnya `40×6` dengan `PermVillaW3`) | 104 | **0** | **0 / 17** |

`PROBE_SHIFT_DONE fails=0`. Tidak ada NPC, titik spot, titik jadwal, spawn, portal, maupun titik interaksi yang berada dalam 4 px dari collider bangunan yang digeser.

---

## 6. Keterbatasan

1. Encounter diaudit dengan **44 sampel** (cincin 5×5 sel di tiap titik) dari rangkaian sel yang dihasilkan RNG per sel; bukan seluruh ±4.000 sel benua. Karena aturan titik terbuka yang sama berlaku untuk semua sel, anomali jenis `EncCell_22_36` (tile dekat air) mungkin muncul di sel lain yang tidak disampel.
2. `ContinentSites` hanya diuji pada waktu muat pertama (jarak 900 px); animasi/`NpcActor` situs tidak diperiksa.
3. Perahu niaga (`BoatActor`) bergerak di perairan dan tidak diuji terhadap bangunan 50° (tidak ada bangunan 50° di perairan).
4. Positif-palsu standalone (tabrakan air di bawah dek dermaga) tidak muncul di sini karena seluruh pengujian memakai runtime `BenuaWorld`.
