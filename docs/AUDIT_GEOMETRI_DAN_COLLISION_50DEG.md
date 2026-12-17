# Audit Geometri, Collision, RoofFadeArea & Night Glow 47 Bangunan 50° + 21 Peta Aktif

**Tanggal Audit:** 16 Desember 2026 (Siklus 23B · **Diperbarui & Dipoles tuntas pada Siklus 25B**)  
**Mesin Verifikasi:** Godot 4.7.2 Headless (eksekusi runtime pasca-`_ready()` pada frame pertama `SceneTree`, tanpa jendela live OpenGL3)  
**Cakupan:**
- **47/47 Aset Master Showcase 50° Ortogonal** (Village, Batch 1, Batch 2 Akademi, Batch 3A, Batch 3B, Batch 4A, Batch 4B-1, Batch 4B-2, Batch 5 Benteng, Batch 5B Reuse) beserta prefab utilitas & varian cermin (`well`, `covered_well`, `layered_acad_main_hall`, `StudentCenter`, `layered_village_mill`, `citywall_l/r`, dan 3 varian `_flip`)
- **62/62 Instansi `ModularHouse`** 2-layer (`BodyVisuals z=0` + `RoofVisuals z=7`)
- **124 Instansi `LayeredBuilding`** & **159 Node Benteng `sp_b_citywall_*`** pada **21/21 Peta Regional Aktif** (`godot/maps/*.tscn`)

> **Status Global: SELESAI DIPOLES — 100% LULUS (3/3 Temuan Minor Tuntas · 0 FAIL · 0 WARN Statis/Runtime · 0 Stale Override · 0 Skala Non-1:1 · 0 Tumpang Tindih Collider Akademi · 62/62 ModularHouse 2-Layer · 21/21 Peta Y-Sort Aktif).**

---

## 1. Ringkasan Eksekutif

| Indikator Audit Runtime | Hasil Terverifikasi | Target | Status |
| :--- | :---: | :---: | :---: |
| Aset Master Showcase 50° terverifikasi | **47 / 47** | 47 | **LULUS** |
| Prefab `LayeredBuilding` (39 prefab + `StudentCenter`) bebas `FAIL` runtime | **40 / 40** (`0 FAIL`) | 0 FAIL | **LULUS** |
| `Roof.z_index == 7` statis `.tscn` & runtime (bebas overlap Doll V2 `z=1..6`) | **100%** (`34/34` prefab + `StudentCenter`) | `7` | **LULUS** |
| `RoofFadeArea` aktif (`collision_mask = 2`, `monitoring = true`, `alpha ≈ 0.32`) | **100%** (124/124 instansi peta) | 100% | **LULUS** |
| `WindmillRotor` di atas atap (`z_index = 1`, `z_as_relative = true`) | **2 / 2** (`windmill`, `layered_village_mill`) | 2 / 2 | **LULUS** |
| Instansi `ModularHouse` 2-layer penuh (`Body z=0`, `Roof z=7`, `RoofFadeArea`, collider) | **62 / 62** (`0 legacy`) | 62 / 62 | **LULUS** |
| Peta regional aktif lolos `y_sort_enabled` & integritas bangunan | **21 / 21** (`0 FAIL`, `0 WARN`) | 21 / 21 | **LULUS** |
| Stale override `StaticBody2D` / `building_prop.gd` menimpa `LayeredBuilding` | **0** | 0 | **LULUS** |
| Bangunan / `ModularHouse` / `citywall` berskala non-1:1 (`|sx| != 1` atau `sy != 1`) | **0** | 0 | **LULUS** |
| Kesiapan `NightLightFx` (jendela kaca biru & `PorchLight` runtime) | **100% aktif di seluruh hunian/layanan, kincir, & 12/12 node Akademi** | Aktif | **LULUS** |

---

## 2. Matriks Audit 47 Aset Master Showcase 50° (+ Prefab Terkait)

### 2.1 Patokan Village & Batch 1 (8 Aset Master + 2 Utilitas Sumur)

Seluruh prefab berkelas `LayeredBuilding` 4-layer penuh (`PBFR`), collider menyatu rapat di dalam tapak visual sprite, `RoofFadeArea` ber-mask `2` (pemain), dan `PorchLight` aktif di runtime untuk seluruh bangunan berpenghuni.

| # | ID Aset | Scene / Sumber | Dimensi | Layer | `Roof z` (`.tscn -> rt`) | `RoofFadeArea` | Collider (`n`, rentang X & Y) | `NightLightFx` (Kaca / PorchLight) | Status |
| :-: | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| 1 | `house_arka` | `layered_house_arka.tscn` | `294×277` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `286×114`) | `7` (`-137..127`, `y=-133..-27`) | `win=true` (`147`), `night=true`, `porchL=true` | **PASS** |
| 2 | `house_cottage` | `layered_house_cottage.tscn` | `200×235` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `192×112`) | `5` (`-84..90`, `y=-95..-17`) | `win=true` (`57`), `night=true`, `porchL=true` | **PASS** |
| 3 | `gatehouse` | `gatehouse.tscn` | `264×240` | `PBFR` | `7 -> 7` | `0.35` (`m=2`, `248×168`) | `2` (`-114..114`, `y=-58..-14`) | `win=true` (`56`), `night=true`, `porchL=true` | **PASS** |
| 4 | `gar_hall` | `gar_hall.tscn` | `277×279` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `260×128`) | `3` (`-118..118`, `y=-100..-20`) | `win=true` (`117`), `night=true`, `porchL=true` | **PASS** |
| 5 | `gar_barracks` | `gar_barracks.tscn` | `224×176` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `208×86`) | `1` (`-97..97`, `y=-70..-24`) | `win=true` (`232`), `night=true`, `porchL=true` | **PASS** |
| 6 | `gar_barracks2` | `gar_barracks2.tscn` | `236×204` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `220×108`) | `1` (`-104..104`, `y=-72..-24`) | `win=true` (`69`), `night=true`, `porchL=true` | **PASS** |
| 7 | `barak_bayaran` | `barak_bayaran.tscn` | `172×176` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `158×92`) | `1` (`-73..73`, `y=-68..-24`) | `win=true` (`48`), `night=true`, `porchL=true` | **PASS** |
| 8 | `garden_shed` | `garden_shed.tscn` | `148×148` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `132×74`) | `1` (`-59..59`, `y=-50..-14`) | `win=false` (`37`), `night=false` (gudang) | **PASS** |
| + | `well` *(util)* | `well.tscn` | `128×176` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `106×114`) | `3` (`-32..34`, `y=-19..19`) | `win=false`, `night=false` (sumur terbuka) | **PASS** |
| + | `covered_well` *(util)* | `covered_well.tscn` | `128×176` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `106×114`) | `3` (`-32..34`, `y=-19..19`) | `win=false`, `night=false` (sumur beratap) | **PASS** |

---

### 2.2 Batch 2 Akademi (9 Aset Master `bld_*` di `kakademi.tscn` + `layered_acad_main_hall` + `StudentCenter`)

Ke-9 aset Batch 2 Akademi ditempatkan pada **12 node `BuildingProp`** di `godot/maps/kakademi.tscn` (semuanya berskala `1:1`, memiliki `FadeArea` `mask=2`, dan `nightFx=true` aktif saat runtime). Selain itu terdapat `layered_acad_main_hall.tscn` (dipakai di `ibu_kota.tscn`) dan `StudentCenter` (4-layer `LayeredBuilding` inline di `kakademi.tscn`).

| # | ID Aset | Node di `kakademi.tscn` / Scene | Dimensi | Kelas | Skala | Collider (`n`, rentang X & Y) | `FadeArea` (`mask=2`) | `NightLightFx` | Status & Catatan |
| :-: | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :--- |
| 9 | `bld_main` | `AcadMainHall` | `325×315` | `BuildingProp` | `1.00×1.00` | `1` (`-130..130`, `y=-120..0`) | `272×448` | `nightFx=true` (`glass=6058`) | **PASS** (lebar col 80% sprite) |
| + | `bld_main` *(4L)* | `layered_acad_main_hall.tscn` | `325×315` | `LayeredBuilding` | `1.00×1.00` | `6` (`-146..146`, `y=-155..-21`) | `317×104` (`0.32`) | `win=true` (`172`), `porchL=true` | **PASS** (`rf_z=7 -> 7`) |
| 10 | `bld_library` | `AcadLibraryNW`, `AcadHallSW` | `168×216` | `BuildingProp` | `1.00×1.00` | `1` (`-74..74`, `y=-70/-64..0`) | `160×210` / `160×216` | `nightFx=true` (`glass=2231`) | **PASS** (lebar col 88% sprite) |
| 11 | `bld_canteen` | `AcadCanteenNE` | `277×279` | `BuildingProp` | `1.00×1.00` | `1` (`-116..116`, `y=-74..0`) | `256×210` | `nightFx=true` (`glass=4151`) | **PASS** *(dipoles Siklus 25B; `232×74`, +47 px koridor)* |
| 12 | `bld_clinic` | `AcadClinicNW`, `AcadStudyW` | `266×247` | `BuildingProp` | `1.00×1.00` | `1` (`-110..110`, `y=-66..0`) / (`-76..108`, `y=-62..0`) | `244×170` / `244×170` | `nightFx=true` (`glass=4613`) | **PASS** *(dipoles Siklus 25B; `220×66` & `184×62`, 0 overlap `AcadObservatoryW`)* |
| 13 | `bld_forge` | `AcadForgeNE` | `168×168` | `BuildingProp` | `1.00×1.00` | `1` (`-53..53`, `y=-56..0`) | `118×128` | `nightFx=true` (`glass=1012`) | **PASS** (col 106 px, margin 31 px/sisi) |
| 14 | `bld_house` | `AcadDormW`, `AcadDormE` | `200×220` | `BuildingProp` | `1.00×1.00` | `1` (`-65..65`, `y=-66..0`) | `142×118` | `nightFx=true` (`glass=3291`) | **PASS** (col 130 px, margin 35 px/sisi) |
| 15 | `bld_lab` | `AcadLabSW` | `216×228` | `BuildingProp` | `1.00×1.00` | `1` (`-73..73`, `y=-68..0`) | `158×80` | `nightFx=true` (`glass=1117`) | **PASS** (col 146 px, margin 35 px/sisi) |
| 16 | `bld_greenhouse` | `AcadGreenhouseW` | `168×188` | `BuildingProp` | `1.00×1.00` | `1` (`-52..52`, `y=-62..0`) | `116×91` | `nightFx=true` (`glass=1487`) | **PASS** (col 104 px, margin 32 px/sisi) |
| 17 | `bld_lab_glass` | `AcadLabGlassE` | `168×188` | `BuildingProp` | `1.00×1.00` | `1` (`-50..50`, `y=-62..0`) | `112×112` | `nightFx=true` (`glass=2054`) | **PASS** (col 100 px, margin 34 px/sisi) |
| + | `student_center` *(inline)* | `kakademi/StudentCenter` | `512×468` | `LayeredBuilding` | `1.00×1.00` | `7` (`18..494`, `y=149..454`) | `332×110` (`0.32`, `m=2`) | `win=true` (`371`), `porchL=true` | **PASS** (`rf_z=7 -> 7`; tapak `y=454` pas di dasar `468`) |

> **Pembaruan Siklus 25B:** Ketiga node Akademi (`AcadCanteenNE`, `AcadClinicNW`, `AcadStudyW`) dan `StudentCenter/Roof` telah dipoles penuh di `godot/maps/kakademi.tscn` dengan verifikasi `acad_overlaps=0` lintas seluruh 13 bangunan `BuildingProp` Akademi.

---

### 2.3 Batch 3A Pedesaan (4 Aset Master + `layered_village_mill`)

Seluruh 5 prefab Batch 3A langsung **PASS 100%** bahkan pada nilai statis `.tscn` (`Roof.z_index = 7`).

| # | ID Aset | Scene | Dimensi | Layer | `Roof z` (`.tscn -> rt`) | `RoofFadeArea` | Collider (`n`, rentang X & Y) | `NightLightFx` & Rotor | Status |
| :-: | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| 18 | `village_mill` | `windmill.tscn` | `200×258` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `172×164`) | `2` (`-89..77`, `y=-60..-14`) | `win=true` (`85`), `porchL=true`, **`WindmillRotor z=1 (rel=true)`** | **PASS** |
| + | `village_mill` *(varian)* | `layered_village_mill.tscn` | `200×258` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `172×164`) | `2` (`-89..77`, `y=-60..-14`) | `win=true` (`85`), `night=true`, `porchL=true`, **`WindmillRotor z=1 (rel=true)`** | **PASS** |
| 19 | `house_a` | `house_a.tscn` | `180×218` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `174×108`) | `5` (`-78..78`, `y=-92..-16`) | `win=true` (`32`), `night=true`, `porchL=true` | **PASS** |
| 20 | `house_b` | `house_b.tscn` | `180×218` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `174×108`) | `5` (`-78..79`, `y=-92..-16`) | `win=true` (`36`), `night=true`, `porchL=true` | **PASS** |
| 21 | `house_c` | `house_c.tscn` | `196×226` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `190×114`) | `5` (`-87..87`, `y=-94..-16`) | `win=true` (`180`), `night=true`, `porchL=true` | **PASS** |

---

### 2.4 Batch 3B Kota Layanan & Rumah Deret Besar (6 Aset Master + 3 Varian `_flip`)

Seluruh 9 prefab `LayeredBuilding` 4-layer (`PBFR`) lolos 100% di runtime (`Roof z` diclamp `5 -> 7`), collider & `RoofFadeArea` presisi di dalam sprite, serta `NightLightFx` + `PorchLight` aktif penuh.

| # | ID Aset | Scene (+ `_flip`) | Dimensi | Layer | `Roof z` (`.tscn -> rt`) | `RoofFadeArea` | Collider (`n`, rentang X & Y) | `NightLightFx` | Status |
| :-: | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| 22 | `wide_townhouse` | `wide_townhouse.tscn` & `_flip` | `224×228` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `214×118`) | `3` (`-98..98`, `y=-87..-17`) | `win=true` (`92`), `porchL=true` | **PASS** |
| 23 | `corner_l_house` | `corner_l_house.tscn` & `_flip` | `216×232` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `204×122`) | `4` (`-96..90` / `-90..96`, `y=-68..-6`) | `win=true` (`73`), `porchL=true` | **PASS** |
| 24 | `industrial_row` | `industrial_row.tscn` & `_flip` | `224×220` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `216×110`) | `3` (`-99..99`, `y=-84..-6`) | `win=true` (`126`), `porchL=true` | **PASS** |
| 25 | `city_service_inn` | `city_service_inn.tscn` | `234×256` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `222×126`) | `3` (`-102..102`, `y=-92..-17`) | `win=true` (`130`), `porchL=true` | **PASS** |
| 26 | `city_service_bakery` | `city_service_bakery.tscn` | `224×224` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `214×112`) | `1` (`-99..99`, `y=-82..-32`) | `win=true` (`45`), `porchL=true` | **PASS** |
| 27 | `city_service_apothecary` | `city_service_apothecary.tscn` | `224×224` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `214×112`) | `1` (`-99..99`, `y=-82..-32`) | `win=true` (`54`), `porchL=true` | **PASS** |

---

### 2.5 Batch 4A Kota Basic & Carpenter + Batch 5B Reuse (7 Aset Master)

Seluruh 7 prefab Batch 4A & 5B **PASS 100% tanpa satupun WARN** (`Roof.z_index = 7` sejak `.tscn`, `PBFR`, `RoofFadeArea` presisi, `PorchLight` aktif).

| # | ID Aset | Scene | Dimensi | Layer | `Roof z` (`.tscn -> rt`) | `RoofFadeArea` | Collider (`n`, rentang X & Y) | `NightLightFx` | Status |
| :-: | :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| 28 | `city_basic_shop` | `city_basic_shop.tscn` | `204×224` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `194×114`) | `1` (`-88..88`, `y=-88..-38`) | `win=true` (`10`), `porchL=true` | **PASS** |
| 29 | `city_basic_townhouse` | `city_basic_townhouse.tscn` | `196×252` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `190×120`) | `3` (`-86..86`, `y=-92..-14`) | `win=true` (`9`), `porchL=true` | **PASS** |
| 30 | `city_basic_stable` | `city_basic_stable.tscn` | `204×214` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `194×112`) | `1` (`-90..90`, `y=-88..-38`) | `win=false` (`0`, kandang terbuka), `porchL=true` | **PASS** |
| 31 | `city_basic_warehouse` | `city_basic_warehouse.tscn` | `196×214` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `190×110`) | `3` (`-86..86`, `y=-88..-16`) | `win=true` (`138`), `porchL=true` | **PASS** |
| 32 | `city_service_carpenter` | `city_service_carpenter.tscn` | `204×214` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `194×110`) | `1` (`-90..90`, `y=-88..-38`) | `win=true` (`81`), `porchL=true` | **PASS** |
| 33 | `swamp_hermit_hut` | `swamp_hermit_hut.tscn` | `204×236` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `198×136`) | `5` (`-91..91`, `y=-98..-30`) | `win=true` (`68`), `porchL=true` | **PASS** *(prefab siap-pasang)* |
| 34 | `watermill` | `watermill.tscn` | `256×236` | `PBFR` | `7 -> 7` | `0.32` (`m=2`, `238×138`) | `4` (`-89..151`, `y=-96..-16`) | `win=true` (`170`), `porchL=true` | **PASS** *(prefab siap-pasang)* |

---

### 2.6 Batch 4B-1 `city_row_1..5` (5 Aset Master · 62 Instansi `ModularHouse`)

Seluruh 5 pasangan tekstur 2-layer (`_body.png` + `_roof.png`) berukuran eksak `80×112 px` dengan piksel kaca biru jendela terdeteksi penuh oleh `NightLightFx`, dan seluruh **62/62 instansi `ModularHouse`** aktif di `kgate` (4), `kpasar` (26), `kpermukiman` (13), dan `kbawah` (19) beroperasi dalam mode **2-layer penuh** (`_has_layered_roof = true`, `BodyVisuals z=0`, `RoofVisuals z=7`, `RoofFadeArea` `mask=2`, `CollisionShape2D` aktif, skala `1:1`, `0 fallback legacy`).

| # | ID Aset | Tekstur 2-Layer (`layered/`) | Dimensi Body / Roof | Piksel Kaca (`sample /2`) | Runtime `ModularHouse` | Status |
| :-: | :--- | :--- | :---: | :---: | :--- | :---: |
| 35 | `city_row_1` | `city_row_1_{body,roof}.png` | `80×112` / `80×112` | `52` | `Body z=0`, `Roof z=7`, `fade 0.32` | **PASS** |
| 36 | `city_row_2` | `city_row_2_{body,roof}.png` | `80×112` / `80×112` | `68` | `Body z=0`, `Roof z=7`, `fade 0.32` | **PASS** |
| 37 | `city_row_3` | `city_row_3_{body,roof}.png` | `80×112` / `80×112` | `61` | `Body z=0`, `Roof z=7`, `fade 0.32` | **PASS** |
| 38 | `city_row_4` | `city_row_4_{body,roof}.png` | `80×112` / `80×112` | `126` | `Body z=0`, `Roof z=7`, `fade 0.32` | **PASS** |
| 39 | `city_row_5` | `city_row_5_{body,roof}.png` | `80×112` / `80×112` | `70` | `Body z=0`, `Roof z=7`, `fade 0.32` | **PASS** |

---

### 2.7 Batch 4B-2 Ornamen & Tenda + Batch 5 Benteng Kota (8 Aset Master + `citywall_l/r`)

Seluruh 8 aset ornamen, tenda, dan benteng lolos **PASS 100%** dengan collider rapat di dasar & skala `1:1` di semua distrik kota.

| # | ID Aset | Scene / Pemakaian Peta | Dimensi Asli | Kelas & Layer | Collider (`n`, rentang X & Y) | `RoofFadeArea` / Keterangan | Status |
| :-: | :--- | :--- | :---: | :---: | :---: | :--- | :---: |
| 40 | `fountain` | `fountain.tscn` | `84×85` | `StaticBody2D` (1L) | `1` (`-31..31`, `y=-28..-2`) | Ornamen air mancur alun-alun | **PASS** |
| 41 | `sp_b_acad_fountain` | `acad_fountain.tscn` | `64×64` | `StaticBody2D` (1L) | `1` (`-26..26`, `y=-26..-2`) | Ornamen air mancur Akademi | **PASS** |
| 42 | `sp_b_star_pond` | `star_pond.tscn` | `124×89` | `StaticBody2D` (1L) | `1` (`-55..55`, `y=-54..-2`) | Kolam bintang | **PASS** |
| 43 | `yard_pergola` | `yard_pergola.tscn` | `116×108` | `LayeredBuilding` (`-B-R`) | `3` (`-50..50`, `y=-42..-3`) | `rf_z=7->7`, `fade=0.32` (`m=2`, `108×76`), lorong bawah bisa dilalui | **PASS** |
| 44 | `camp_tent` | `camp_tent.tscn` | `96×88` | `LayeredBuilding` (`PBFR`) | `3` (`-45..45`, `y=-30..-2`) | `rf_z=7->7`, `fade=0.32` (`m=2`, `90×52`), `night=false` (tenda kain) | **PASS** |
| 45 | `sp_b_citywall_tower` | 14 node di 5 distrik kota | `108×176` | `StaticBody2D` (1L) | Collider per node kota | 14/14 skala `1.00×1.00`, 0 drift | **PASS** |
| 46 | `sp_b_citywall_h` | 87 node di 5 distrik kota | `112×116` | `StaticBody2D` (1L) | Collider per node kota | 87/87 skala `1.00×1.00`, 0 drift | **PASS** |
| 47 | `sp_b_citywall_v` | 58 node di 5 distrik kota | `56×140` | `StaticBody2D` (1L) | Collider per node kota | 58/58 skala `1.00×1.00`, 0 drift | **PASS** |
| + | `citywall_l` & `_r` | `citywall_l.tscn`, `citywall_r.tscn` | `488×116` / `486×116` | `StaticBody2D` (1L) | `1` (`-240..240`, `y=-28..-2`) | Tembok sayap gerbang kota | **PASS** |

---

## 3. Matriks Audit 21 Peta Regional Aktif (`godot/maps/*.tscn`)

Seluruh **21/21 peta aktif** lolos verifikasi runtime `PASS` tanpa satu pun stale override `StaticBody2D`/`building_prop.gd`, tanpa satu pun skala non-1:1, tanpa satu pun `RoofFadeArea` rusak, dan seluruh bangunan berada di bawah hierarki `y_sort_enabled = true`.

| # | Peta (`godot/maps/*.tscn`) | Mode `y_sort_enabled` | `LayeredBuilding` | `ModularHouse` (2L) | Akademi `bld_*` | Benteng `citywall_*` | Stale Override | Skala != 1:1 | `RoofFadeArea` Buruk | Status |
| :-: | :--- | :---: | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :---: |
| 1 | `village.tscn` | `YSorted` (`true`) | `6` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 2 | `training_glade.tscn` | `YSorted` (`true`) | `0` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 3 | `forest.tscn` | `YSorted` (`true`) | `0` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 4 | `deepwood.tscn` | `YSorted` (`true`) | `5` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 5 | `river.tscn` | `YSorted` (`true`) | `2` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 6 | `meadow.tscn` | `YSorted` (`true`) | `4` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 7 | `cave.tscn` | `YSorted` (`true`) | `0` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 8 | `swamp.tscn` | `YSorted` (`true`) | `0` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 9 | `snow.tscn` | `YSorted` (`true`) | `0` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 10 | `lake.tscn` | `YSorted` (`true`) | `2` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 11 | `road.tscn` | `YSorted` (`true`) | `0` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 12 | `kgate.tscn` | `YSorted` (`true`) | `17` | `4/4` | `0` | `16` | `0` | `0` | `0` | **PASS** |
| 13 | `kpasar.tscn` | `YSorted` (`true`) | `18` | `26/26` | `0` | `24` | `0` | `0` | `0` | **PASS** |
| 14 | `kpermukiman.tscn` | `YSorted` (`true`) | `14` | `13/13` | `0` | `38` | `0` | `0` | `0` | **PASS** |
| 15 | `kakademi.tscn` | `YSorted` (`true`) | `1` *(StudentCenter)* | `0/0` | `12` | `47` | `0` | `0` | `0` | **PASS** |
| 16 | `kbawah.tscn` | `YSorted` (`true`) | `11` | `19/19` | `0` | `34` | `0` | `0` | `0` | **PASS** |
| 17 | `ibu_kota.tscn` | `Root` (`true`) | `17` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 18 | `desa_pertanian.tscn` | `YSorted` (`true`) | `9` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 19 | `desa_rempah.tscn` | `Root` (`true`) | `8` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 20 | `desa_ternak.tscn` | `Root` (`true`) | `9` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| 21 | `desa_pesisir.tscn` | `Root` (`true`) | `1` | `0/0` | `0` | `0` | `0` | `0` | `0` | **PASS** |
| **TOTAL** | **21 Peta Regional Aktif** | **21 / 21 `true`** | **124** | **62 / 62** | **12** | **159** | **0** | **0** | **0** | **21 / 21 PASS** |

---

## 4. Verifikasi Khusus Mekanik Lapisan & Efek Malam

1. **Perlindungan Doll V2 `z_index 1..6`:**  
   `LayeredBuilding._ready()` menjalankan clamp `if _roof_sprite.z_index < ROOF_MIN_Z: _roof_sprite.z_index = 7` dan `ModularHouse._ensure_containers()` menyetel `_roof_visuals.z_index = 7`. Terverifikasi 100% pada 124 instansi `LayeredBuilding` dan 62 instansi `ModularHouse` di runtime.
2. **Animasi Kincir Angin (`WindmillRotor`):**  
   Pada `windmill.tscn` maupun `layered_village_mill.tscn`, `WindmillRotor` berada sebagai anak node `Roof` dengan `z_index = 1` dan `z_as_relative = true`, sehingga kipas kincir selalu tampil di depan atap (`effective z = 8`) dan otomatis ikut memudar bersama atap saat Arka berjalan di belakang menara kincir.
3. **Kesiapan `NightLightFx` (Cahaya Jendela & Beranda):**  
   - Seluruh bangunan hunian/layanan `LayeredBuilding` memiliki piksel kaca biru Village yang terdeteksi otomatis (`9..371` sampel piksel kaca) serta memunculkan node `PorchLight` di runtime.
   - Seluruh 12 node Akademi (`BuildingProp`) di `kakademi.tscn` memiliki `_has_night_fx() == true` (`glass=1012..6058`).
   - Seluruh 5 tekstur `city_row_1..5_body.png` memiliki piksel kaca biru (`52..126` sampel) dan seluruh 62 `ModularHouse` membuat `PorchGlow` + `WindowGlow` otomatis tanpa membebani shadow GPU Android.
   - Pengecualian wajar (`enable_night_lights = false` atau `enable_window_glow = false`): `garden_shed`, `well`, `covered_well`, `yard_pergola`, `camp_tent`, dan `city_basic_stable` (`winGlow=false` karena kandang terbuka, namun `PorchLight` tetap menyala hangat di malam hari).

---

## 5. Status Penyelesaian Pemolesan Minor (Siklus 25B — 3/3 Tuntas)

Seluruh **3 temuan pemolesan minor** dari Siklus 23B telah dieksekusi dan terverifikasi **0 FAIL / 0 WARN / 0 overlap** (`PROBE_SIKLUS25B_DONE lb_prefabs=34 acad_nodes=13 acad_overlaps=0 mh=62/62 failures=0`):

1. **[SELESAI — Siklus 25B] Pelebaran `CollisionShape2D` & `FadeArea` pada 3 Node Akademi di `godot/maps/kakademi.tscn`:**
   - `YSorted/AcadCanteenNE` (`bld_canteen.png` `277×279`): `CollisionShape2D` dilebarkan `156×70 -> 232×74` (`position = (0, -37)`, menyisakan koridor bersih `47 px` terhadap `AcadForgeNE`), `FadeArea` `168×210 -> 256×210`.
   - `YSorted/AcadClinicNW` (`bld_clinic.png` `266×247`): `CollisionShape2D` dilebarkan `100×56 -> 220×66` (`position = (0, -33)`, koridor bersih `32 px` terhadap `AcadLibraryNW` & `67 px` terhadap `AcadMainHall`), `FadeArea` `112×128 -> 244×170`.
   - `YSorted/AcadStudyW` (`bld_clinic.png` `266×247`): `CollisionShape2D` disesuaikan `88×52 -> 184×62` (`position = (16, -31)`, menyisakan celah bersih `+7 px` dari `AcadObservatoryW` di barat dengan `0` tumpang tindih), `FadeArea` `100×132 -> 244×170`.
2. **[SELESAI — Siklus 25B] Aktivasi `enable_night_lights = true` pada `godot/maps/buildings/layered_village_mill.tscn`:**
   - Kincir angin Desa Pertanian kini setara `windmill.tscn` (`enable_night_lights = true`, `PorchLight` aktif di runtime, `85` sampel piksel kaca jendela, `WindmillRotor z=1 rel=true`).
3. **[SELESAI — Siklus 25B] Penyelarasan Statis `Roof.z_index = 7` di 21 `.tscn`:**
   - Seluruh 20 prefab (`layered_house_arka`, `layered_house_cottage`, `gatehouse`, `gar_hall`, `gar_barracks`, `gar_barracks2`, `barak_bayaran`, `garden_shed`, `well`, `covered_well`, `layered_acad_main_hall`, serta 9 prefab Batch 3B `wide_townhouse*`, `corner_l_house*`, `industrial_row*`, `city_service_{inn,bakery,apothecary}`) dan inline `kakademi/StudentCenter` kini menyimpan `Roof.z_index = 7` secara statis, sehingga pratinjau Godot Editor 2D 100% identik dengan runtime `LayeredBuilding._ready()`.
4. **[Tetap Opsional / Siap-Pasang] Prefab Batch 5B (`swamp_hermit_hut.tscn` & `watermill.tscn`):**
   - Sesuai arahan, tata letak `swamp.tscn` & `river.tscn` tidak diubah; kedua prefab 4-layer 50° Batch 5B berstatus **siap-pasang** dengan `Roof z=7` & kelulusan 100%.
