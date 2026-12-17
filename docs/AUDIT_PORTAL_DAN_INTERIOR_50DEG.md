# Audit Portal 2-Arah, Clear-Spawn & Integritas Interior 50°

**Tanggal Audit:** 16 Desember 2026 (Siklus 26C)  
**Mesin Verifikasi:** Godot 4.7.2 Headless (query fisika `PhysicsDirectSpaceState2D.intersect_shape` setelah 2 `physics_frame`, tanpa jendela live OpenGL3, tanpa file `.py`).  
**Model pemain yang diuji:** kaki `RectangleShape2D 12×6` @ `(0, -3)` dengan `collision_mask = 137` (lapisan 1, 4, 8, 128), persis seperti `player.tscn`.  
**Mode runtime:** setiap scene dipasang lewat `WorldSecretsSpawner.attach_standalone_map(...)` seperti `SceneService.change_map` (sehingga `HomesteadController`, mikro-POI, dan kuil cahaya ikut hadir), dengan **seluruh 8 upgrade Markas aktif** pada `home.tscn` (kasus terburuk, termasuk tangga loteng `ToGallery`).

> **Status Akhir: 100% LULUS — 0 FAIL.** `PROBE_PORTAL_DONE scenes=34 spawns=80 blocked=0 in_portal=0 portals=58 unreachable=0 links=58 ok=58 fails=0`  
> Audit menemukan **1 cacat nyata** (portal tangga loteng `ToGallery` di `home.tscn` terkubur di dalam tembok dan tak bisa dicapai pemain). **Sudah diperbaiki dan diverifikasi** (Bagian 4).

---

## 1. Ringkasan Eksekutif

| Indikator | Hasil | Status |
| :--- | :---: | :---: |
| Scene diaudit (21 peta regional + 13 interior) | **34 / 34** termuat & ter-instansiasi tanpa galat | **LULUS** |
| Marker spawn (`SpawnPoints`) | **80** | — |
| Spawn terblokir `CollisionShape2D` bangunan 50° / dinding (kaki pemain `12×6`) | **0 / 80** | **LULUS** |
| Spawn dengan celah `< 12 px` ke collider terdekat | **1 / 80** (`home.tscn#from_gallery`, celah tepat 4 px ke dinding utara) | **LULUS** *(wajar, bukan tabrakan)* |
| Spawn yang jatuh di dalam area `Portal` mana pun (risiko mantul instan) | **0 / 80** | **LULUS** |
| Spawn di luar batas `TileMapLayer` peta | **0 / 80** | **LULUS** |
| Portal (`Portal` / `Door*` / `To*`) | **58** (57 statis + 1 runtime `ToGallery`) | — |
| Portal yang tak bisa dijangkau kaki pemain | **0 / 58** (setelah perbaikan; sebelum perbaikan `1 / 58`) | **LULUS** |
| Tautan 2-arah (`target_map` valid, `spawn_id` ada, ada pintu pulang) | **58 / 58 OK** | **LULUS** |
| Target `spawn_id` tidak ditemukan (fallback ke marker pertama) | **0** | **LULUS** |
| Interior: `y_sort_enabled` (`YSorted`) & `metadata/is_indoor = true` | **13 / 13** | **LULUS** |
| Referensi tekstur / scene rusak saat dimuat | **0** | **LULUS** |

---

## 2. Audit Spawn & Portal per Scene

Semua spawn lolos uji kaki-pemain tanpa tabrakan. Kolom *Celah* = jarak bebas minimum kaki ke collider terdekat (uji margin 2/4/8/12 px). Kolom *Reach* = jumlah titik kaki bebas yang menyentuh area portal (hanya portal dengan `>0` yang dapat dipicu pemain).

### 2.1 Peta Luar (21 Peta Regional)

| # | Peta | Spawn | Portal | Celah Spawn | Portal Dapat Dijangkau | Catatan |
| :-: | :--- | :-: | :-: | :---: | :---: | :--- |
| 1 | `village` | 9 | 8 | semua `>= 12 px` | **8 / 8** | 4 pintu rumah (`DoorHome`, `DoorInn`, `DoorElderHome`, `DoorLinaHome`) + 4 tepi peta; spawn keluar pintu 27 px di selatan pintu |
| 2 | `training_glade` | 2 | 1 | `>= 12 px` | **1 / 1** | |
| 3 | `forest` | 4 | 3 | `>= 12 px` | **3 / 3** | |
| 4 | `deepwood` | 2 | 1 | `>= 12 px` | **1 / 1** | |
| 5 | `river` | 3 | 2 | `>= 12 px` | **2 / 2** | |
| 6 | `meadow` | 5 | 4 | `>= 12 px` | **4 / 4** | `ToCave` dekat tebing (`56/78` titik bebas) |
| 7 | `cave` | 2 | 1 | `>= 12 px` | **1 / 1** | |
| 8 | `swamp` | 3 | 2 | `>= 12 px` | **2 / 2** | `ToMeadow` dekat tepi rawa (`26/78` titik bebas) |
| 9 | `snow` | 2 | 1 | `>= 12 px` | **1 / 1** | |
| 10 | `lake` | 4 | 3 | `>= 12 px` | **3 / 3** | `DoorTemple` (`ToTemple`) `54/78` |
| 11 | `road` | 3 | 2 | `>= 12 px` | **2 / 2** | |
| 12 | `kgate` | 4 | 3 | `>= 12 px` | **3 / 3** | `DoorGarrison` depan `gar_hall`/barak 50° (`78/78` titik bebas, spawn `from_garrison` bebas `>= 12 px`) |
| 13 | `kpasar` | 6 | 5 | `>= 12 px` | **5 / 5** | `DoorKInn` depan `city_service_inn` (`78/78`) |
| 14 | `kpermukiman` | 5 | 4 | `>= 12 px` | **4 / 4** | `DoorCathedral`/`DoorBalaiDewan` `37/78`, `DoorClinic` `78/78` |
| 15 | `kakademi` | 3 | 2 | `>= 12 px` | **2 / 2** | `DoorArsip` `39/78` di belakang `AcadMainHall` (setelah pelebaran collider Siklus 25B tetap bebas) |
| 16 | `kbawah` | 3 | 2 | `>= 12 px` | **2 / 2** | `DoorArena` `35/78` |
| 17 | `ibu_kota` | 1 | 0 | `>= 12 px` | — | Hanya spawn `default` `(2048, 2800)`; wilayah ini ditempuh lewat `BenuaWorld` (tanpa portal berkas) |
| 18 | `desa_pertanian` | 2 | 0 | `>= 12 px` | — | `default` & `east` di titik yang sama `(1680, 777)` |
| 19 | `desa_rempah` | 1 | 0 | `>= 12 px` | — | |
| 20 | `desa_ternak` | 1 | 0 | `>= 12 px` | — | |
| 21 | `desa_pesisir` | 1 | 0 | `>= 12 px` | — | |
| | **Total peta luar** | **66** | **44** | **66 / 66 bebas** | **44 / 44** | |

### 2.2 Interior (13 Scene `godot/maps/interiors/`)

| # | Interior | Spawn | Portal | Celah Spawn | Portal Dapat Dijangkau | `y_sort` / `is_indoor` | Catatan |
| :-: | :--- | :-: | :-: | :---: | :---: | :---: | :--- |
| 1 | `home` | 2 | 2 | `default` `>= 12 px`; `from_gallery` 4 px | **2 / 2** | ya / ya | `ToVillage` + tangga loteng `ToGallery` (runtime, lihat Bagian 4) |
| 2 | `home_gallery` | 1 | 1 | `>= 12 px` | **1 / 1** | ya / ya | `ToHome` -> `home#from_gallery` |
| 3 | `inn` | 1 | 1 | `>= 12 px` | **1 / 1** | ya / ya | |
| 4 | `elderhome` | 1 | 1 | `>= 12 px` | **1 / 1** | ya / ya | |
| 5 | `linahome` | 1 | 1 | `>= 12 px` | **1 / 1** | ya / ya | |
| 6 | `temple` | 1 | 1 | `>= 12 px` | **1 / 1** | ya / ya | |
| 7 | `kinn` | 1 | 1 | `>= 12 px` | **1 / 1** | ya / ya | |
| 8 | `arsip` | 1 | 1 | `>= 12 px` | **1 / 1** | ya / ya | |
| 9 | `arena` | 1 | 1 | `>= 12 px` | **1 / 1** | ya / ya | |
| 10 | `balai_dewan` | 1 | 1 | `>= 12 px` | **1 / 1** | ya / ya | |
| 11 | `cathedral_hall` | 1 | 1 | `>= 12 px` | **1 / 1** | ya / ya | |
| 12 | `clinic_kitchen` | 1 | 1 | `>= 12 px` | **1 / 1** | ya / ya | |
| 13 | `garnisun_hall` | 1 | 1 | `>= 12 px` | **1 / 1** | ya / ya | |
| | **Total interior** | **14** | **14** | **14 / 14 bebas** | **14 / 14** | **13 / 13** | |

> **Catatan metrik "front14":** pada pintu interior bertipe dinding selatan, titik uji 14 px di selatan portal memang jatuh di luar ruangan sehingga terbaca "terhalang". Itu bukan cacat (bagian dari batas ruangan) dan tidak dihitung sebagai kegagalan.

---

## 3. Integritas Tautan Portal 2-Arah (58 / 58 OK)

Setiap portal diperiksa: `target_map` termuat, `target_spawn_id` benar-benar ada di scene tujuan, spawn tujuan tidak terblokir dan tidak berada di dalam area portal, serta ada portal pulang di scene tujuan yang kembali ke scene asal dengan `spawn_id` valid.

| Kelompok | Tautan | Hasil |
| :--- | :-: | :---: |
| Peta luar <-> peta luar (`village`, `forest`, `deepwood`, `river`, `meadow`, `cave`, `swamp`, `snow`, `lake`, `road`, `kgate`, `kpasar`, `kpermukiman`, `kakademi`, `kbawah`, `training_glade`) | 32 | **32 OK** |
| Peta luar -> interior (`home`, `inn`, `elderhome`, `linahome`, `temple`, `garnisun_hall`, `kinn`, `cathedral_hall`, `balai_dewan`, `clinic_kitchen`, `arsip`, `arena`) | 12 | **12 OK** |
| Interior -> peta luar (pintu pulang) | 12 | **12 OK** |
| `home` <-> `home_gallery` (tangga loteng runtime `ToGallery` + `ToHome`) | 2 | **2 OK** |
| **Total** | **58** | **58 / 58 OK** |

*Catatan:* `ToGallery` hanya muncul bila upgrade Markas `gallery_wing` dibangun (`HomesteadController._spawn_gallery_ladder`). Pada audit statis tanpa upgrade, tautan `home_gallery#ToHome -> home#from_gallery` tampak "tanpa pintu pulang"; mode runtime penuh membuktikan pintu pulang itu ada (`ToGallery`).

---

## 4. Temuan Nyata & Perbaikan

### 4.1 [DIPERBAIKI] Tangga loteng `ToGallery` di `home.tscn` terkubur di dalam tembok

| Item | Sebelum | Sesudah |
| :--- | :--- | :--- |
| Posisi portal `ToGallery` | `(87, 42)`, ukuran `10×6` -> menempati `y = 39..45`, **di dalam `Wall_0`** (`y = 0..62`) | `(254, 60)`, ukuran `14×8` -> `y = 56..64`, menyentuh kaki pemain yang menempel dinding utara (`y = 62`) |
| Keterjangkauan (uji kaki pemain) | **0 / 6 titik** (mustahil dicapai; pemain dengan upgrade `gallery_wing` tak bisa naik ke loteng) | **12 / 72 titik** (dapat dipicu) |
| Sprite `HomeLoftLadder` (`prop_loft_ladder.png` `12×32`) | digambar di `(81, 10)`, **menimpa jendela kiri** dan menggandakan tangga | tetap ada sebagai node (tes `run_tests.gd` bergantung pada namanya) tetapi `visible = false` |
| Kilau tangga (`_draw`) | `Rect2(83, 12, 8, 4)` di atas jendela | `Rect2(250, 22, 10, 4)` di puncak tangga asli |
| Spawn pulang `from_gallery` | `(254, 72)` (sudah benar, di bawah tangga yang tergambar di `home_bg.png`) | tidak diubah; celah ke portal baru 2 px (**tidak** memicu portal lagi) |

**Akar masalah:** tata letak interior `home` 3-layer (`home_bg.png`) memindahkan tangga loteng asli ke pojok kanan atas (`x ≈ 247..262`, `y ≈ 24..62`, art berbeda dari `prop_loft_ladder.png`, terverifikasi `0/340` piksel cocok), dan spawn `from_gallery` sudah dipindah ke `(254, 72)`, tetapi portal & sprite runtime di `HomesteadController` masih memakai koordinat tata letak lama `(81..87, 10..42)`.

**Berkas diubah (1):** `godot/systems/world/homestead_controller.gd` (`_spawn_gallery_ladder()` + satu `draw_rect` kilau). `--check-only` exit 0; probe runtime ulang: `ToGallery OK free=12/72`, `spawn_in_portal=0`, `unreachable=0`.

### 4.2 [CATATAN INFORMASI] Spawn `from_gallery` celah 4 px

`home.tscn#from_gallery` `(254, 72)`: kaki `12×6` berada tepat 4 px di bawah dasar `Wall_0` (`y = 62`) dan 6 px di atas `Wall_7`. Tidak ada tabrakan; cukup untuk berjalan ke selatan. Tidak perlu diubah.

### 4.3 [CATATAN INFORMASI] Sprite tanpa tekstur saat instansiasi (31 peringatan, semuanya wajar)

Seluruh peringatan `null_tex` berasal dari node yang memang diisi saat runtime / placeholder: `ModularCharacterV/{JurusVfxFront,JurusVfxBack,PropSprite,WeaponFront,WeaponBack,HairBack,Bottom}`, `PixelKitRig/{WeaponSprite,...}`, `Forearm/Weapon`, `Torso/FistToward`, `Cart/CargoOverlay` (bagian rig NPC/pemain), serta `*/GroundSprite` (placeholder kosong, hampir semua interior & `training_glade`/`cave`). **Tidak ada satu pun tekstur bangunan 50°, prop interior Batch 7 (`int_chest`, `int_chest_open`, `int_box_small`, `int_lantern`), atau latar interior yang hilang** (`0` galat pemuatan sumber daya).

---

## 5. Verifikasi Teknis

| Perintah | Hasil |
| :--- | :--- |
| `--headless --path godot --script probe_portals_interiors.gd` (sementara, di scratch) | `PROBE_PORTAL_DONE scenes=34 spawns=80 blocked=0 in_portal=0 portals=58 unreachable=0 links=58 ok=58 fails=0 warns=31` |
| `--headless --path godot --check-only --script res://systems/world/homestead_controller.gd` | exit `0` |
| Berkas probe sementara | dihapus setelah lulus (`PROBE_CLEANED=true`) |

**Tidak** menjalankan suite `run_tests.gd` (Aturan #7); tes yang ada (`run_tests.gd` baris `3570-3572`) tetap valid karena node `HomeLoftLadder` dan `ToGallery` (`target_map = home_gallery.tscn`) masih dibuat.
