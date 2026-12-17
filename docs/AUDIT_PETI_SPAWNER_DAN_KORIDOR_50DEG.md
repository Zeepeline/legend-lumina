# Audit Fisika Peti, Titik Muncul Musuh, Objek Dunia & Koridor Antar-Bangunan 50°

**Tanggal Audit:** 16 Desember 2026 (Siklus 34A)  
**Mesin Verifikasi:** Godot 4.7.2 Headless (`PhysicsDirectSpaceState2D.intersect_shape` setelah 3 `physics_frame`, tanpa jendela live, tanpa `.py`).  
**Cakupan:** 21 peta aktif dipasang lewat `WorldSecretsSpawner.attach_standalone_map`; titik yang menyentuh tabrakan tanah/air dikonfirmasi ulang lewat `BenuaWorld.start_at` (runtime nyata untuk peta luar, yang membersihkan tabrakan air di bawah dek dermaga & jembatan).

> **Status Akhir: 0 peti tertanam · 0 objek interaktif tak terjangkau (runtime) · 0 musuh tertanam (`BenuaWorld`) · 0 koridor jebakan nyata (8 celah collider seluruhnya tertutup sprite).**  
> 6 musuh yang tertanam di tabrakan tanah ditemukan & dipindahkan ke titik bebas terdekat. 4 tumpang tindih collider bangunan dilaporkan sebagai rekomendasi; **3/3 rekomendasi geser bangunan telah diterapkan (Siklus 37A)** dan diverifikasi 0 tumpang tindih, 0 tertanam, 0 tak terjangkau.

---

## 1. Ringkasan Eksekutif

| Indikator | Hasil | Status |
| :--- | :---: | :---: |
| Peta diaudit | **21 / 21** | **LULUS** |
| Objek dunia tempatan diuji (`ChestProp` 29, `FishingSpot` 7, `FarmBed` 4, `MiningNode` 4, `DestructibleProp` 2, `CaravanStationCounter` 1) | **47** | — |
| Peti (`ChestProp`) yang collider-nya menabrak bangunan 50° / dinding / tile | **0 / 29** | **LULUS** |
| Peti yang tak dapat dijangkau pemain (lingkaran `InteractFinder` r=24) | **0 / 29** | **LULUS** |
| Pos Kafilah (`CaravanStationCounter`, `kgate`) | dapat dijangkau; titik loket memang berada di badan bangunan `CaravanStation` (jendela layanan), dengan posisi berdiri bebas di sekitarnya | **LULUS** |
| Titik pancing (`FishingSpot`) di air | berada di perairan **by design**; terjangkau dari tepi (`SwampFish` sudah diperbaiki di Siklus 29C; `Pancing0/1/2` bebas di `BenuaWorld`) | **LULUS** |
| `MiningNode` (4), `DestructibleProp` (2), `FarmBed` (4) | 0 tertanam, 0 tak terjangkau | **LULUS** |
| Musuh (`EnemyBase`) di 21 peta | **95** | — |
| Musuh yang tertanam di collider bangunan 50° | **0** | **LULUS** |
| Musuh yang tertanam di tabrakan tanah/air/pohon (sebelum -> sesudah) | **6 -> 0** (`BenuaWorld`) | **LULUS** *(diperbaiki)* |
| Struktur diuji untuk koridor (`LayeredBuilding` / `ModularHouse` / `BuildingProp`, tanpa pohon) | **205** (2.395 pasangan) | — |
| Celah koridor `1..13 px` (pemain `12×6` tak muat) | **8** | semua **tertutup visual** (Bagian 4.2) |
| Celah sempit `12..14 px` yang muat tetapi pas-pasan | **0** | **LULUS** |
| Tumpang tindih collider bangunan `>= 32 px²` | **17** (13 rumah deret kota yang memang bersambung; 4 lainnya Bagian 4.1) | **LULUS** *(catatan)* |

> **Catatan metode pemuatan:** peta luar di game dimuat sebagai chunk `BenuaWorld`, bukan standalone. Collider bangunan identik di kedua mode, tetapi tabrakan tanah/air berbeda (di standalone air di bawah dek dermaga tetap bertabrakan). Karena itu setiap temuan yang bertumpu pada `GroundTerrain` diverifikasi ulang di `BenuaWorld`.

---

## 2. Peti, Pos Kafilah & Objek Dunia

| Peta | Objek tempatan | Tertanam | Tak terjangkau |
| :--- | :--- | :-: | :-: |
| `village` | `ChestProp` 1, `FarmBed` 4 | 0 | 0 |
| `forest` | `ChestProp` 3, `FishingSpot` 1 | 0 | 0 |
| `deepwood` | `ChestProp` 4 | 0 | 0 |
| `river` | `ChestProp` 2, `FishingSpot` 1 | 0 | 0 |
| `meadow` | `ChestProp` 2 | 0 | 0 |
| `cave` | `ChestProp` 4, `DestructibleProp` 2, `MiningNode` 4 | 0 | 0 |
| `swamp` | `ChestProp` 3, `FishingSpot` 1 | 0 | 0 |
| `snow` | `ChestProp` 3 | 0 | 0 |
| `lake` | `FishingSpot` 1 | 0 | 0 |
| `road` | `ChestProp` 2 | 0 | 0 |
| `kgate` | `ChestProp` 1, `CaravanStationCounter` 1 | 0 | 0 |
| `kpasar`, `kpermukiman`, `kakademi`, `kbawah` | `ChestProp` 1 per peta | 0 | 0 |
| `desa_pesisir` | `FishingSpot` 3 | 0 | 0 *(di `BenuaWorld`)* |
| `training_glade`, `ibu_kota`, `desa_pertanian`, `desa_rempah`, `desa_ternak` | — | — | — |
| **Total** | **47** | **0** | **0** |

Catatan positif-palsu standalone: `Pancing0 (1032,1272)` dan `Pancing1 (1032,1536)` terbaca "tak terjangkau" hanya karena tabrakan air di bawah dek dermaga pada pemuatan standalone; `BenuaWorld` membersihkannya dan kedua titik bebas (terverifikasi pada Siklus 29C). Api unggun (`CampfireRig`), titik panen (`BiomeForageNode`), dan `EnemySpawner` runtime (`WorldEncounterSpawner`/`OpenWorldMobSpawner`) dihasilkan skrip pada `BenuaWorld` dan tidak ada sebagai node tetap di peta standalone sehingga tidak termasuk dalam cakupan statis ini.

---

## 3. Titik Muncul Musuh (`EnemyBase`, 95 node di 21 peta)

Tidak ada musuh yang tertanam di dalam collider bangunan 50° atau tembok kota. Namun ditemukan **6 musuh tertanam di tabrakan tanah/pohon** (peta `deepwood` dan `meadow`) yang kemungkinan besar berasal dari tata letak medan yang dibangun ulang setelah musuh ditempatkan. Seluruhnya dipindahkan ke titik bebas terdekat (margin 5 px pada 4 arah) dan diverifikasi ulang di `BenuaWorld` (`free_now=true`).

| Musuh | Peta | Sebelum | Menabrak | Sesudah | Pergeseran |
| :--- | :--- | :---: | :--- | :---: | :---: |
| `PlantDw2` | `deepwood` | `(1980, 1020)` | pohon alam `NatTree_141` | `(1992, 1020)` | 12 px |
| `ShroomDw1` + 3 anak kawanan (`_Pack1..3`, offset `(0,-12)`, `(18,4)`, `(-18,4)`, `(0,20)` dari `pack_brain.gd`) | `deepwood` | `(1320, 440)` | tabrakan tanah/air `GroundTerrain` (keempat anggota) | `(1312, 354)` (seluruh 4 posisi pack bebas) | 86 px |
| `PlantM2` | `meadow` | `(752, 260)` | tabrakan tanah/air `GroundTerrain` | `(758, 354)` | 94 px |

> `ShroomDw1` dan `PlantM2` tidak punya titik bebas dalam radius `< 80 px` (kantong tabrakan lebar), sehingga pergeseran lebih jauh; dipilih titik bebas terdekat yang memuat seluruh formasi kawanan.

---

## 4. Koridor Antar-Bangunan

### 4.1 Tumpang tindih collider (17 pasang, `>= 32 px²`)

| Peta | Pasangan | Tumpang tindih | Penilaian |
| :--- | :--- | :---: | :--- |
| `kpasar` | 13 pasang rumah deret (`PasarNW1_a/b/c`, `NW3_a/b`, `NW4_b/c`, `NE1_a/b`, `NE3_a/b/c`, `NE5_a/b`, `SW1_a/b/c`, `SE2_a/b/c`) | `2..8 px` lebar | Wajar: rumah deret kota memang bersambung (jarak antar-rumah `58..66 px` untuk collider `64 px`) |
| `kgate` | `Gatehouse <-> CityWallL` / `CityWallR` | `23×18` / `24×18` | Wajar: pertemuan rumah gerbang dengan tembok kota |
| `meadow` | `Windmill <-> HouseMeadowW` | `16×10` | **SELESAI (Siklus 37A):** `HouseMeadowW` digeser `(150,248) -> (150,262)`; 0 tumpang tindih, 0 NPC/spot/spawn/portal terganggu. |
| `kgate` | `SouthRowW1 <-> GateNWYardShed` | `35×36` | **SELESAI (Siklus 37A):** `GateNWYardShed` digeser `(970,146) -> (1006,146)` (collider `x = 947..1065`, bebas dari `SouthRowW1` `x <= 946`); 0 tumpang tindih, 154 titik NPC/spot/jadwal/spawn diuji 0 tertanam. |
| `kpermukiman` | `PermSW4_b <-> PermVillaW3` | `40×6` | **SELESAI (Siklus 37A):** `PermSW4_b` digeser `(548,860) -> (548,868)`; 0 tumpang tindih, 104 titik diuji 0 tertanam. |

### 4.2 Celah koridor 1..13 px (8): seluruhnya tertutup sprite

Semua celah berada di antara dua collider rumah deret / gudang yang **sprite-nya saling bertumpuk** (sprite `80 px` untuk collider `64 px`, gudang sprite `148 px` untuk collider `118 px`), sehingga pemain melihat satu dinding utuh, bukan lorong. Uji celah visual (`celah_visual_x` negatif = sprite bertumpuk):

| Peta | Pasangan | Celah collider | Celah visual | Penilaian |
| :--- | :--- | :---: | :---: | :--- |
| `kgate` | `SouthRowW2a <-> SouthRowW2b` | 2 px | `-14 px` | Fasad deret tertutup |
| `kgate` | `SouthRowE1a <-> SouthRowE1b` | 3 px | `-13 px` | Fasad deret tertutup |
| `kpermukiman` | `PermNW2_a <-> PermNW2_b` | 4 px | `-12 px` | Fasad deret tertutup |
| `kpermukiman` | `PermSE1_b <-> PermClinicShed` | 11 px | `-12 px` | Tertutup sprite gudang |
| `kakademi` | `AcadStudyW <-> AcadObservatoryW` | 7 px | `-57 px` | Tertutup sprite bangunan (celah `161..154` di belakang sprite 266 px) |
| `kbawah` | `KbwNE2b <-> KbwNEShed` | 9 px | `-14 px` | Tertutup sprite gudang |
| `kbawah` | `KbwNE2c <-> KbwNEShed` | 5 px | `-18 px` | Tertutup sprite gudang |
| `kbawah` | `KbwSE2b <-> KbwSEShed` | 9 px | `-14 px` | Tertutup sprite gudang |

Tidak ada celah "tampak seperti jalan tapi tak muat": **0 jebakan visual**. Tidak ada celah sempit `12..14 px`.

---

## 5. Berkas yang Diubah

| Berkas | Perubahan |
| :--- | :--- |
| `godot/maps/deepwood.tscn` | `PlantDw2` `(1980,1020) -> (1992,1020)`; `ShroomDw1` `(1320,440) -> (1312,354)` |
| `godot/maps/meadow.tscn` | `PlantM2` `(752,260) -> (758,354)`; `HouseMeadowW` `(150,248) -> (150,262)` *(Siklus 37A)* |
| `godot/maps/kgate.tscn` | `GateNWYardShed` `(970,146) -> (1006,146)` *(Siklus 37A)* |
| `godot/maps/kpermukiman.tscn` | `PermSW4_b` `(548,860) -> (548,868)` *(Siklus 37A)* |

Tidak menyentuh `*.dialogue`, `verify_narrative_and_buildings.gd`, `region_codex_database.gd`, `bestiary_database.gd`, `quest_database.gd`, maupun `gnd_kakademi_custom.png`.

---

## 6. Verifikasi

| Pemeriksaan | Hasil |
| :--- | :--- |
| Probe headless 21 peta (sebelum) | `objek=47 embedded=8 ia_unreach=2 musuh_bad=6 overlap=17 trap=8` |
| Probe headless 21 peta (sesudah, tanpa `FishingSpot` di uji titik) | `embedded=1 (pos kafilah di badan CaravanStation, by design) ia_unreach=2 (Pancing0/1, positif-palsu standalone) musuh_bad=1 (PlantM2 hanya di standalone)` |
| Probe `BenuaWorld` (runtime nyata) pasca-perbaikan | `PlantDw2`, `ShroomDw1`, `Pack1..3`, `PlantM2`: **`free_now=true`** (6/6) |
| Berkas probe sementara | dihapus setelah lulus |

**Keterbatasan:** (1) objek tempatan yang dibangkitkan skrip pada `BenuaWorld` (api unggun, titik panen, `WorldEncounterSpawner`) tidak ada pada pemuatan standalone dan perlu audit tersendiri di `BenuaWorld`; (2) koridor hanya dihitung antar-struktur bangunan (`LayeredBuilding`, `ModularHouse`, `BuildingProp` bukan pohon), tidak terhadap pohon, tebing, dan air; (3) `PlantM2` pada pemuatan standalone masih terbaca tertanam di `GroundTerrain` karena tabrakan tanah standalone berbeda dari `BenuaWorld` (runtime nyata, bebas).
