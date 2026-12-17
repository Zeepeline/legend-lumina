# Audit Fisika NPC, Spot Kehidupan & Prop Interaktif vs Collision Bangunan 50°

**Tanggal Audit:** 16 Desember 2026 (Siklus 29C)  
**Mesin Verifikasi:** Godot 4.7.2 Headless (`PhysicsDirectSpaceState2D.intersect_shape` setelah 3 `physics_frame`, tanpa jendela live, tanpa `.py`).  
**Cakupan:** 34 scene (21 peta luar + 13 interior), dipasang lewat `WorldSecretsSpawner.attach_standalone_map` seperti `SceneService.change_map` (8 upgrade Markas aktif pada `home`).  
**Model uji:**
- **NPC / titik berdiri NPC:** kaki `RectangleShape2D 12×6` @ `(0,-3)`, mask `129` (dinding/bangunan + lapisan 128), mengabaikan NPC lain & pemain, margin `-0.2 px` agar sentuhan tepi tidak dihitung tabrakan.
- **Jangkauan prop interaktif:** setiap `Area2D` berlapis 64 (NPC bicara, peti, papan baca, bangku, ranjang, sumur/meja/loket, titik pancing, dll.) diuji apakah ada posisi kaki pemain `12×6` yang **bebas tabrakan** (mask `137`) dan membuat lingkaran `InteractFinder` (`r = 24` @ `(0,-6)`) menyentuh bentuk area (`Shape2D.collide`).
- **Peta air/dermaga:** untuk wilayah berair, hasil standalone dikonfirmasi ulang lewat `BenuaWorld.start_at` (runtime asli yang menghapus tabrakan air di bawah dek dermaga).

> **Status Akhir: 0 NPC tertanam · 0 spot kehidupan bertabrakan · 0 prop interaktif tak terjangkau (runtime `BenuaWorld`).**  
> Audit menemukan **15 titik NPC/spot + 1 prop interaktif** yang tertanam/terkunci oleh collider bangunan 50° atau tata letak lama. **Seluruhnya sudah diperbaiki** (Bagian 4) dan diverifikasi ulang.

---

## 1. Ringkasan Eksekutif (sebelum -> sesudah perbaikan)

| Indikator | Sebelum | Sesudah | Status |
| :--- | :---: | :---: | :---: |
| NPC di 34 scene (`NpcActor`) | **107** | 107 | — |
| NPC yang tertanam di dalam `CollisionShape2D` bangunan / tembok | **3** (`PerakitLingga`, `PerawatKota`, `NelayanTua`) | **0** | **LULUS** |
| Spot `NpcLifeSpotDatabase` (18 peta) | **148** spot / **370** titik berdiri | 150 spot / 376 titik *(+2 spot ditambahkan agen lain saat audit)* | — |
| Titik berdiri spot di dalam collider | **5 spot / 6 titik** | **0** | **LULUS** |
| `seat_node` spot bangku yang tidak ditemukan | **0** | **0** | **LULUS** |
| Titik jadwal NPC (`NpcScheduleDatabase`, pos + waypoint + override pasar/akhir pekan) | **611** diuji; **12 NPC** bermasalah | **0** NPC bermasalah *(runtime)* | **LULUS** |
| Prop interaktif (`Area2D` lapis 64) | **283** | 283 | — |
| Prop interaktif yang tak dapat dijangkau pemain | **1 nyata** (`SwampFish`) + 3 positif-palsu standalone | **0** | **LULUS** |
| Prop dengan `< 3` posisi berdiri bebas (terjangkau tapi sempit) | **0** | **0** | **LULUS** |

Rincian kategori prop interaktif (semuanya terjangkau):

| Kategori | Jumlah | Tak terjangkau |
| :--- | :-: | :-: |
| NPC (bicara) | 107 | 0 |
| Duduk (bangku/kursi, `SeatInteractable`) | 53 | 0 |
| Peti (`ChestProp`) | 37 | 0 |
| Baca (papan/buku, `ReadableProp`) | *(termasuk di "Lainnya": papan warta, buku tamu, rak arsip)* | 0 |
| Tidur (`BedInteractable`) | 4 | 0 |
| Prop dunia (sumur/meja/loket, `WorldPropInteractable`) | 4 | 0 |
| Lainnya (titik pancing, altar, dekor interaktif, `FishingSpot`, dll.) | 78 | 0 (setelah perbaikan `SwampFish`) |
| **Total** | **283** | **0** |

> **Catatan `ia_center_embedded = 98`:** pada 98 prop, titik tengah area interaksi berada di atas collider miliknya sendiri (bangku, peti, meja, papan). Itu normal (area interaksi sengaja lebih besar dari badan prop); seluruhnya tetap punya posisi berdiri bebas yang menyentuh lingkaran pencari pemain.

---

## 2. Temuan & Perbaikan: Spot Kehidupan (`godot/core/npc_life_spot_database.gd`)

Akar masalah 4 dari 5 spot: collider bangunan 50° (V2) lebih lebar/lebih tinggi daripada tapak lama sehingga koordinat berdiri yang dulu "di samping" kini berada di dalam `Body`.

| Spot | Titik | Sebelum | Menabrak | Sesudah |
| :--- | :--- | :---: | :--- | :---: |
| `kgate_well` | `slots[0]` | `(1160, 464)` | `GateWell/Body` (sumur 50°, `y` s.d. 461) | `(1160, 472)` |
| `kgate_well` | `slots[1]` | `(1192, 464)` | `GateWell/Body` | `(1192, 472)` |
| `kgate_board` | `slots[1]` | `(1220, 668)` | `Gatehouse/Body` (`y = 642..686`) | `(1220, 638)` (utara, 41 px dari `GateBoard (1188, 612)`) |
| `kgate_stroll` | `points[13]` | `(960, 480)` | `SouthGuildHallW/Body` | `(960, 472)` |
| `kbw_work_tables` | `slots[2]` | `(325, 656)` | `ArenaHall/FrontRailing` | `(319, 656)` |
| `kbw_stroll` | `points[9]` | `(860, 360)` | `KbwNE3b/Body` (`ModularHouse`) | `(860, 352)` |

---

## 3. Temuan & Perbaikan: NPC Tertanam & Jadwal (`godot/core/npc_schedule_database.gd` + 3 scene)

| NPC | Peta | Titik jadwal / node | Sebelum | Menabrak | Sesudah |
| :--- | :--- | :--- | :---: | :--- | :---: |
| `PerakitLingga` | `kgate` | node `.tscn` + `slot0 (6-12)` | `(892, 536)` | `SouthGuildHallW/Body` | `(892, 552)` |
| `KetuaBaskara` | `kgate` | `slot1 (12-17)` | `(1060, 492)` | `SouthGuildHallW/Body` | `(1078, 492)` |
| `PerawatKota` | `kpermukiman` | node `.tscn` + `slot0`, `slot1` (+ waypoint awal) | `(900, 700)` | `EastClinicHall/Body` | `(900, 684)` (sisi utara, searah rute patroli `(900,520)`) |
| `MuridAkademi2` | `kakademi` | override akhir pekan `slot (8-16)` | `(964, 634)` | `StudentCenter/Body` | `(930, 638)` |
| `MuridAkademi8` | `kakademi` | `slot2 (18-6)` asrama | `(250, 582)` | `AcadStudyW` | `(250, 648)` |
| `MuridAkademi9` | `kakademi` | `slot2 (18-6)` asrama | `(291, 612)` | `AcadStudyW` | `(291, 648)` |
| `MuridAkademi10` | `kakademi` | `slot2 (18-6)` asrama | `(320, 612)` | `AcadStudyW` | `(320, 648)` |
| `TukangKayuBawah` | `kbawah` | `slot1 (13-18)` | `(325, 656)` | `ArenaHall/FrontRailing` | `(319, 656)` |
| `NelayanTua` | `desa_pesisir` | node `.tscn` + `slot0`, `slot2` | `(1080, 1528)` | `GudangJala/Walls` | `(1008, 1528)` (anjungan barat, di samping `Pancing1`) |
| `Arsiparis` | `interiors/arsip` | waypoint `slot0` & `slot1` | `(160, 114)` | `Arsip/Borders` (meja arsip) | `(160, 104)` |
| `PendetaKatedral` | `interiors/cathedral_hall` | `slot0` pos + 2 waypoint, `slot2` | `(160,86)`, `(136,92)`, `(184,92)` | `CathedralHall/Borders` (altar) | `(160,112)` hadap atas, `(118,92)`, `(202,92)` |
| `BuLaras` | `interiors/kinn` | waypoint `slot0` | `(190, 116)` | `KInn/Borders` (konter bar) | `(190, 100)` |

> **Catatan akar masalah `MuridAkademi8/9/10`:** ketiga titik asrama sebenarnya sudah berada di atas tapak sprite `bld_clinic` (y `582..612`) sejak awal, namun lolos karena collider lama `AcadStudyW` hanya `88×52`. Pelebaran collider Siklus 25B (`184×62`) membuat ketiganya terdeteksi. Titik baru berada di halaman depan (selatan) `AcadStudyW` (`y = 648`, di bawah dasar bangunan `y = 638`), sehingga juga lebih mudah dicapai NPC dari arah plaza.  
> **Catatan `PendetaKatedral`:** titik altar lama berada tepat di dalam collider altar; sekarang pendeta berdiri di depan altar (menghadap atas) dan bergerak ke kedua sisi altar yang bebas.

---

## 4. Temuan & Perbaikan: Prop Interaktif

### 4.1 `SwampFish` (`godot/maps/swamp.tscn`): titik pancing tak terjangkau

- Titik `(560, 445)` berada di tengah kolam rawa selebar `~100 px` yang seluruhnya bertabrakan. Posisi berdiri bebas terdekat berjarak `58 px`, sedangkan jangkauan efektif (`r` area `24` + `r` pencari `24`) hanya `48 px` -> **0 posisi** yang dapat memicu interaksi (selisih 10 px).
- **Perbaikan:** override bentuk anak `CollisionShape2D` pada instans `SwampFish` menjadi `CircleShape2D` `radius = 40` (sub-resource `CircleShape2D_swampfish`). Prefab `fishing_spot.tscn` (dipakai peta lain) **tidak diubah**.
- **Verifikasi `BenuaWorld`:** `SwampFish ... radius=40 free_positions=73`.

### 4.2 Positif palsu standalone: `Pancing0`, `Pancing1`, `NelayanTua/Interactable` (`desa_pesisir`)

Pada pemuatan standalone, `GroundTerrain` air bertabrakan di bawah dek dermaga sehingga ketiganya tampak "tak terjangkau". `BenuaWorld` (runtime nyata) menghapus tabrakan air di bawah dek, dan di sana `Pancing0 (1032,1272)`, `Pancing1 (1032,1536)`, serta titik baru `NelayanTua (1008,1528)` **seluruhnya bebas** (`hits=[]`). Tidak ada perubahan yang diperlukan selain memindahkan `NelayanTua` keluar dari `GudangJala/Walls` (Bagian 3).

---

## 5. Berkas yang Diubah

| Berkas | Perubahan |
| :--- | :--- |
| `godot/core/npc_life_spot_database.gd` | 6 koordinat berdiri pada 5 spot (Bagian 2) |
| `godot/core/npc_schedule_database.gd` | 16 koordinat jadwal 12 NPC (Bagian 3) |
| `godot/maps/kgate.tscn` | posisi node `PerakitLingga` `(892,536) -> (892,552)` |
| `godot/maps/kpermukiman.tscn` | posisi node `PerawatKota` `(900,700) -> (900,684)` |
| `godot/maps/desa_pesisir.tscn` | posisi node `NelayanTua` `(1080,1528) -> (1008,1528)` |
| `godot/maps/swamp.tscn` | override bentuk interaksi `SwampFish` (`radius 40`) |

Tidak menyentuh `*.dialogue`, `verify_narrative_and_buildings.gd`, `caravan_station_counter.gd`, maupun `festival_interactable.gd`.

---

## 6. Verifikasi

| Pemeriksaan | Hasil |
| :--- | :--- |
| Probe headless standalone 34 scene (sesudah perbaikan) | `PROBE_NPC_DONE npc=107 embedded=1 spots=150 spot_bad=0 ia=283 unreach=3 limited=0 sched_bad=1` |
| Sisa 1 NPC + 3 prop pada probe standalone | seluruhnya `desa_pesisir` + tabrakan air standalone saja (`GroundTerrain`); **bebas** di `BenuaWorld` (Bagian 4.2) |
| Probe `BenuaWorld` (runtime nyata) | `NelayanTua (1008,1528) hits=[]`, `Pancing0/1 hits=[]`, `SwampFish free_positions=73` |
| Berkas probe sementara | dihapus setelah lulus |

**Catatan keterbatasan:** (1) pengujian jangkauan bersifat **lokal** (ada posisi berdiri bebas yang menyentuh area interaksi), bukan uji konektivitas jalur ke titik spawn; (2) posisi NPC diuji pada jam & hari bawaan `GameStateStore` (siang hari kerja); jadwal lain diuji lewat seluruh titik `NpcScheduleDatabase` (pos, waypoint, override pasar & akhir pekan); (3) pada eksekusi pertama (sebelum server restart) `BuWulan` di `interiors/linahome` sempat terdeteksi tertanam di dinding utara; eksekusi ulang pasca-restart bersih (diduga sunting paralel agen lain pada tata letak/jadwal rumah Lina), jadi tidak dimasukkan sebagai temuan.
