# Cetak Biru Redesign Bangunan 50° Batch 4 & Refaktor `ModularHouse`

> **Status Dokumen:** Siap Eksekusi (Hasil Riset & Inspeksi Visual Offline Siklus 4A)  
> **Standar Acuan Wajib:** Patokan Desa Lumina (`house_arka` `295×277` & `house_cottage` `200×220`), proyeksi **50° ortogonal tampak depan datar**, arsitektur **4-layer `LayeredBuilding`** (`PorchFloor` z=-1, `Body` z=0, `FrontRailing` z=3, `Roof` z=7 + `RoofFadeArea`), outline hangat `#360501`/`#2e1e22`, dan palet tajam diskrit (`22–110` warna, **0 blur/resize referensi**).  
> **Cakupan:** Seluruh sisa bangunan non-Batch 3, audit 5 desa baru & Ibu Kota Kerajaan, bedah tuntas & rencana refaktor non-breaking `godot/systems/world/modular_house.gd` (**62 instansi aktif**), serta 4 ornamen plaza/taman (`fountain`, `acad_fountain`, `yard_pergola`, `star_pond`).

---

## 1. Ringkasan Eksekutif & Pemisahan Inventaris (USED vs ORPHAN)

Hasil audit menyeluruh pada seluruh **21 peta aktif** (`godot/maps/*.tscn`), 5 desa baru (`desa_pertanian`, `desa_rempah`, `desa_ternak`, `desa_pesisir`), dan `ibu_kota` menyimpulkan **4 temuan strategis**:

1. **4 Desa Baru 100% Tajam 50° & Ibu Kota Tinggal 1 Ornamen Buram:**
   - `desa_pertanian`: Seluruh bangunannya (`house_cottage`, `house_arka`, `village_well`, `village_barn`, dan `village_mill` yang baru rampung di Batch 3A) kini **100% tajam 50°**.
   - `desa_rempah`: `village_well`, `house_cottage`, `house_arka`, `stall_potion` — **100% tajam 50°**.
   - `desa_ternak`: `village_well`, `house_cottage`, `house_arka`, `village_barn`, `village_ranch` — **100% tajam 50°**.
   - `desa_pesisir`: `village_well`, `fishing_dock_left`, `fisher`, `rumah_pesisir`, `pesisir_b` — **100% tajam 50°**.
   - `ibu_kota`: Seluruh bangunan utama (`layered_acad_main_hall`, `layered_noble_manor`, `layered_market_pavilion`, `layered_city_inn`, `layered_house_arka`, `layered_house_cottage`, `sp_b_gatehouse.png`) sudah tajam 50°, **KECUALI 1 ornamen utama di alun-alun: `fountain.png` (`Properti6`)** yang sangat buram dan mencolok di samping Balai Utama Akademi & Manor Bangsawan!
2. **Pemisahan Tegas USED vs ORPHAN (Hemat Waktu, Nol Pekerjaan Sia-Sia):**
   - Dari daftar kandidat bangunan sisa, hanya **4 scene bangunan** yang benar-benar aktif dipakai di peta (`city_basic_shop`, `city_basic_townhouse`, `city_service_carpenter`, `camp_tent`).
   - **4 scene berstatus ORPHAN (`0 peta`)**: `city_basic_stable.tscn`, `city_basic_warehouse.tscn`, `gar_stable.tscn`, `gar_pen.tscn` (bersama `city_fountain_landmark.tscn`, `city_house_1..5.tscn`, `house_red/brown/proto/thatch*`). **JANGAN kerjakan aset orphan di Batch 4** — cukup arsipkan/tandai cadangan, kecuali nanti ada peta baru yang eksplisit memakainya.
3. **Temuan Kritis `ModularHouse` (`modular_house.gd` — 62 Instansi Aktif):**
   - 100% dari **62 instansi** `modular_house.tscn` berada di **4 distrik Kota Lumina** (`kpasar: 26`, `kbawah: 19`, `kpermukiman: 13`, `kgate: 4`; **0 instansi** di semua desa/alam liar).
   - 100% memakai **`wing_mode = 0` (`SINGLE`)** dan **HANYA 5 slot tekstur (`base_variant = 5..9` -> `sp_b_cityHouse1..5.png`, lebar `76–78 px`)**.
   - **Batas Lebar Non-Breaking Terukur:** Jarak pusat rumah bersebelahan pada satu deret (`min_same_row_dx`) mencapai **`56 px` di `kpasar`**, **`64 px` di `kpermukiman`**, **`66 px` di `kgate`**, dan **`80 px` di `kbawah`**. Mengganti `BASE_TEXTURES[5..9]` dengan rumah lebar (`180–224 px`) akan **menghancurkan seluruh tata letak 4 peta kota dan memblokir jalan**. Solusi non-breaking wajib mempertahankan kanvas ruko/rumah deret sempit **`80×112 px`** dengan pemisahan 2-layer (`Body` + `Roof`)!
   - **Bug Kanopi Ganda Terverifikasi:** Di `kpasar.tscn`, ada **6 instansi** dengan `base_variant = 8` (`sp_b_cityHouse4.png` yang sudah punya kanopi merah-putih menempel di PNG) **sekaligus** mengaktifkan `awning_color = 1..5`, menyebabkan dua kanopi saling menimpa secara jelek.
4. **Temuan Palet Merah (`analyze_colors` Offline) pada Ornamen:**
   - `sp_b_acad_fountain.png` (`61×56`) memiliki **2.388 warna** (anti-aliasing/downscale berat).
   - `sp_b_star_pond.png` (`124×89`) memiliki **7.121 warna** (hampir setiap piksel unik, 100% hasil resize bergradasi!).
   - Kedua ornamen ini wajib digambar ulang ke palet diskrit tajam (`<= 48` warna) bersama `fountain.png` dan `yard_pergola.png` (dipecah jadi 2 layer agar pemain bisa berjalan/duduk di bawah pergola!).

### Pembagian Eksekusi Optimal

| Sub-Batch | Fokus | Jumlah Aset | Output Utama |
| :--- | :--- | :---: | :--- |
| **Batch 4A** | 4 Bangunan Kota & Kamp Aktif Tersisa | **4 bangunan** (`16` PNG 4-layer) | `city_basic_shop`, `city_basic_townhouse`, `city_service_carpenter`, `camp_tent` (`LayeredBuilding`) |
| **Batch 4B-1** | Refaktor Non-Breaking `ModularHouse` | **5 rumah deret 2-layer** (`10` PNG) + `building_kit.png` + `modular_house.gd` | `city_row_1..5_{body,roof}.png`, refaktor `modular_house.gd` (Roof-only recolor & Roof-only fade) |
| **Batch 4B-2** | 4 Ornamen Plaza, Taman & Sungai 50° | **4 ornamen** (`5` PNG) | `fountain.png`, `sp_b_acad_fountain.png`, `yard_pergola_{body,roof}.png`, `sp_b_star_pond.png` |

---

## 2. Hasil Inspeksi Visual & Teknis Offline (Perbandingan 1:1 vs Patokan Village)

**Patokan Emas Desa Lumina:**
- `house_arka_body.png` (`294×277`) = **22 warna diskrit**, outline `#360501`, kaca biru langit `GLASS_HI #92ccd8` / `GLASS_L #5595a9`, 4 layer (`PorchFloor`, `Body`, `FrontRailing`, `Roof`).
- `house_cottage_body.png` (`200×235`) = **22 warna diskrit**, arsitektur pelana datar 50°, balok kayu tegas, tangga & teras batu walkable.

### 2.1 Tabel Audit Seluruh Target Batch 4A (Bangunan Aktif & Orphan)

| Aset / Scene | Status Peta | Ukuran & Warna Saat Ini | Skrip & Layer | Temuan Visual Offline vs Patokan Village | Keputusan Batch 4 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `city_basic_shop.tscn` | **USED (2 peta):** `kpasar` (`PasarShop`), `kpermukiman` (`PermVillaW3`) | Atlas `192×192` TR (`sp_city_buildings_basic.png`, `44` warna) | `building_prop.gd` (1 layer, collision `112×40` @ `(0,-22)`) | Sudah 50° & hangat, tapi **1-layer** (teras tidak bisa diinjak, seluruh gedung pudar bersama atap), bata & genteng agak berbintik hasil downscale, kaca jendela gelap mati tanpa `GLASS_HI`, awning kecil kurang tegas. | **WAJIB — Batch 4A.1** (Upgrade 4-layer `LayeredBuilding`) |
| `city_basic_townhouse.tscn` | **USED (1 peta):** `kpermukiman` (`PermVillaW2`) | Atlas `192×192` TL (`sp_city_buildings_basic.png`, `44` warna) | `building_prop.gd` (1 layer, collision `100×40` @ `(0,-22)`) | Siluet 2 lantai + dormer kanan bagus, tapi **1-layer** (tidak ada `PorchFloor` / `FrontRailing` / `Roof` fade terpisah), dinding plester & bata berbintik, kaca gelap mati. | **WAJIB — Batch 4A.2** (Upgrade 4-layer `LayeredBuilding`) |
| `city_service_carpenter.tscn` | **USED (1 peta):** `kgate` (`SouthWorkshopW`) | Atlas `192×192` BR (`sp_city_buildings_services.png`, `45` warna) | `building_prop.gd` (1 layer, collision `138×46` @ `(0,-25)`) | Bengkel kayu 2 lantai di dekat gerbang kota masih **1-layer** (3 sel lain di atlas ini sudah/sedang di-upgrade Batch 3B), detail tumpukan kayu & pintu gerobak bawah kurang tajam, jendela redup. | **WAJIB — Batch 4A.3** (Upgrade 4-layer `LayeredBuilding`) |
| `camp_tent.tscn` | **USED (2 peta, 3x):** `kgate` (`GarRestTentW`, `GarRestTentE`), `kbawah` (`WorkTent`) | `84×68` (`sp_b_camp_tent.png`, `33` warna) | `building_prop.gd` (1 layer, collision `66×28` @ `(0,-16)`) | Tenda kerucut kerdil, outline kotor tidak rata, lipatan kain buram, tanpa `Roof` fade untuk jalan di belakang tenda, terlalu kecil dibanding skala karakter `32 px` & `layered_bandit_leader_tent`. | **WAJIB — Batch 4A.4** (Upgrade 4-layer `LayeredBuilding`, gaya garnisun/pekerja non-bandit) |
| `city_basic_stable.tscn` | **ORPHAN (`0 peta`)** | Atlas `192×192` BR (`sp_city_buildings_basic.png`) | `building_prop.gd` | Tidak terpasang di satu pun dari 21 peta aktif. | **SKIP / ARSIP** (Lihat resep cadangan di §3.5 bila dibutuhkan kelak) |
| `city_basic_warehouse.tscn` | **ORPHAN (`0 peta`)** | Atlas `192×192` BL (`sp_city_buildings_basic.png`) | `building_prop.gd` | Tidak terpasang di satu pun peta aktif (distrik kota sudah pakai `layered_kbw_warehouse`). | **SKIP / ARSIP** |
| `gar_stable.tscn` | **ORPHAN (`0 peta`)** | `sp_b_gar_stable.png` | `building_prop.gd` | Tidak terpasang di satu pun peta aktif. | **SKIP / ARSIP** |
| `gar_pen.tscn` | **ORPHAN (`0 peta`)** | `sp_b_gar_pen.png` | `building_prop.gd` | Tidak terpasang di satu pun peta aktif. | **SKIP / ARSIP** |

### 2.2 Tabel Audit Target Batch 4B (`ModularHouse` & 4 Ornamen Aktif)

| Aset / Scene | Status Peta | Ukuran & Warna Saat Ini | Skrip & Layer | Temuan Visual Offline vs Patokan Village | Keputusan Batch 4 |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `modular_house.tscn` (`sp_b_cityHouse1..5.png` + `building_kit.png`) | **USED (4 peta, 62x):** `kpasar` (26), `kbawah` (19), `kpermukiman` (13), `kgate` (4) | `76×106` & `78×102` (`26–38` warna); `building_kit.png` `256×256` (`82` warna) | `modular_house.gd` (1-layer + shader heuristik `roof_cutoff_y=0.56`) | Skala pintu agak mungil, bata/genteng berbintik downscale, `cityHouse2` berdinding plester kosong polos, `cityHouse4` bentrok kanopi ganda (6x di `kpasar`), kaca biru mati, shader recolor bocor ke kayu lisplang/dormer, `RoofFadeArea` memudarkan seluruh rumah, dan kanopi/papan `building_kit.png` bergaya MS-Paint flat outline `#000000`! | **WAJIB — Batch 4B-1** (5 Rumah Deret 2-layer `80×112` + polish kit + refaktor `modular_house.gd`) |
| `fountain.png` & `fountain.tscn` | **USED (2 peta):** `ibu_kota` (`Properti6` raw PNG), `road` (`RoadFountain`) | `83×85` (`48` warna) | `ibu_kota` raw `Sprite2D` (`offset (0,-42.5)`); `fountain.tscn` `building_prop.gd` (`62×26` @ `(0,-15)`) | **PRIORITAS ORNAMEN #1:** Sangat buram/berbintik, bentuk batu & semburan air tidak tegas, outline gelap gerigi — sangat merusak estetika alun-alun `ibu_kota` di depan Akademi & Manor 50°! | **WAJIB — Batch 4B-2.1** (Gambar ulang in-place `84×85` tajam 50° di `fountain.png`) |
| `acad_fountain.tscn` (`sp_b_acad_fountain.png`) | **USED (2 peta):** `kgate` (`GateFountain`), `kpermukiman` (`GardenFountain`) | `61×56` (**2.388 warna!**) | `building_prop.gd` (`offset (0,-28)`, collision `52×24` @ `(0,-14)`) | **PARAH (2.388 warna):** Hasil downscale bergradasi penuh anti-aliasing, batu hijau lumut kusam dengan outline keruh, terlalu kecil & buram di samping gerbang kota. | **WAJIB — Batch 4B-2.2** (Gambar ulang in-place `64×64` tajam `<= 32` warna) |
| `yard_pergola.tscn` (`sp_b_yard_pergola.png`) | **USED (1 peta, 2x):** `kpermukiman` (`PermPergolaW`, `PermPergolaE`) | `116×106` (`41` warna) | `building_prop.gd` (`offset (0,-53)`, collision `92×32` @ `(0,-18)`) | Desain pergola kayu + mawar rambat + pilar batu + bangku kayu sudah cantik 50°, tapi **1-layer** sehingga pemain tidak bisa masuk ke bawah kisi-kisi atap & terasnya kaku; outline masih hitam kusam. | **WAJIB — Batch 4B-2.3** (Pecah 2-layer `Body` + `Roof` `z=7` + `RoofFadeArea` + outline `#360501`) |
| `star_pond.tscn` (`sp_b_star_pond.png`) | **USED (1 peta):** `river` (`RiverStarPond`) | `124×89` (**7.121 warna!**) | `building_prop.gd` (`offset (0,-44.5)`, collision `110×52` @ `(0,-28)`) | **EKSTREM (7.121 warna):** Hampir setiap piksel warna berbeda (100% hasil resize anti-aliased), outline hitam murni `#000000`, kilau sian sintetis agak bertabrakan dengan nuansa alami Jalur Sungai Senja. | **WAJIB — Batch 4B-2.4** (Gambar ulang in-place `124×89` tajam `<= 40` warna, outline `#2e1e22`, kilau bintang emas-biru harmonis) |

---

## 3. Cetak Biru Batch 4A — 4 Bangunan Kota & Kamp Tersisa (4-Layer Hand-Crafted 50°)

**Aturan Produksi Mutlak Batch 4A (`AGENTS.md` #9 & #10):**
- Dibangun **100% lewat skrip Aseprite Lua**: `tools/art/buildings_50deg/build_batch4a_handcrafted.lua` (**0 file `.py`**).
- Master tersimpan di `tools/art/buildings_50deg/{city_basic_shop,city_basic_townhouse,city_service_carpenter,camp_tent}.aseprite`.
- Ekspor 16 PNG 4-layer (`*_porch.png`, `*_body.png`, `*_railing.png`, `*_roof.png`) ke `godot/assets/art/buildings/layered/`.
- **DILARANG** memotong/me-resize `sp_city_buildings_basic.png`, `sp_city_buildings_services.png`, atau `sp_b_camp_tent.png` sebagai piksel hasil! Semua komponen diambil **1:1 (tanpa scaling)** dari sumber `godot/assets/art/buildings/layered/` (`house_arka`, `house_cottage`, `inn`, `dairy_house`, `caravan_station`, `kbw_carpenter`, `perm_manor`, `wild_bandit_leader_tent`) dipadukan gambar piksel manual di Aseprite dengan palet Village (`#360501` outline, `#7a3418..#e47b47` terakota, `#ebe0c4..#f8f0dc` plester, `#5595a9/#92ccd8` kaca biru langit).
- Keempat `.tscn` (`city_basic_shop.tscn`, `city_basic_townhouse.tscn`, `city_service_carpenter.tscn`, `camp_tent.tscn`) di-upgrade ke **`LayeredBuilding`** (`res://systems/world/layered_building.gd`) dengan mempertahankan **root origin di dasar tengah (`bottom-center`)** agar seluruh posisi peta (`kpasar`, `kpermukiman`, `kgate`, `kbawah`) tetap akurat tanpa menggeser jalan/NPC.

### 3.1 `4A.1 — city_basic_shop` (Ruko Perdagangan 2 Lantai Kota Lumina)

- **Lokasi Peta:** `kpasar.tscn` (`PasarShop` @ `1180, 1100`) & `kpermukiman.tscn` (`PermVillaW3` @ `468, 860`).
- **Riset Siluet Arsitektur Historis (*Medieval Timber-Framed Town Shop*):**
  - Ruko abad pertengahan selalu memiliki **lantai dasar terbuka berjendela etalase lebar (*shopfront stall*)** di samping pintu kayu berengsel besi, dilindungi **kanopi kain miring (*pentice awning*)** agar pembeli berteduh, sementara lantai 2 sedikit **menjorok keluar (*jetty overhang*)** berbingkai kayu (*half-timber*) dengan 2 jendela daun + papan gantung toko besi tempa.
- **Ukuran Kanvas Target:** **`176×206 px`** (proporsional dengan footprint lama `192×192`, pas di slot `PasarShop` & `PermVillaW3`, selaras 1:1 dengan `house_cottage` `200×235`).
- **Resep Kitbash 1:1 (`layered/` + Manual Lua):**
  - **`PorchFloor` (`z = -1`):** Strip trotoar batu krem 1:1 dari `inn_porch.png` / `house_cottage_porch.png` (`y = 178..204`), ditambah anak tangga batu lebar di depan pintu kiri & alas kaki etalase kanan (100% bisa diinjak pemain).
  - **`Body` (`z = 0`):**
    - Lantai 1: Dinding batu krem-cokelat hangat 1:1 dari `dairy_house_body.png` / `house_cottage_body.png` (`y = 122..182`). Sisi kiri = pintu kayu lengkung + lentera gantung 1:1 `house_arka_body.png`; sisi kanan = etalase toko kayu terbuka berisi keranjang roti/rempah/guci (digambar manual tajam palet Village) + papan kayu kecil di samping pintu.
    - Lantai 2 (*jetty* sedikit menonjol `2 px`): Dinding plester krem + rangka kayu cokelat 1:1 `inn_body.png` (`y = 76..124`), dilengkapi **2 jendela berkaca biru langit cerah (`GLASS_HI #92ccd8` / `GLASS_L #5595a9`)** dengan daun jendela terbuka & kotak bunga mini.
  - **`FrontRailing` (`z = 3`):** Pagar batu/kayu sudut kiri-kanan teras + tiang kanopi depan etalase kanan + peti barang mungil tepi teras (HANYA elemen di depan pijakan agar pemain yang berdiri di `PorchFloor` tertutup rapi oleh `FrontRailing`).
  - **`Roof` (`z = 7`):** Atap pelana datar 50° genteng terakota tajam 1:1 `house_cottage_roof.png` (`y = 14..88`, dipotong rapi ke lebar `176 px`), ditambah cerobong batu bata di sisi kiri atas & **kanopi kain bergaris merah-krem (`#b8422b` / `#f5ecd8`) ber-shading 50°** (bagian atap kanopi diletakkan di `Body` di bawah jendela lantai 2 atau di pinggir bawah `Roof` agar tidak terpotong aneh saat fade). *Catatan:* letakkan kanopi lantai 1 di `Body` (di atas etalase) dan atap utama + overhang lantai 2 di `Roof` sehingga saat pemain lewat belakang rumah, atap utama memudar mulus!
- **Collision & `RoofFadeArea` (Drop-in Safe):**
  - `CollisionShape2D`: `RectangleShape2D(128, 44)` @ `position = Vector2(0, -24)` (menutupi dinding lantai 1, membiarkan strip `PorchFloor` bagian depan selebar `~16 px` dapat diinjak).
  - `RoofFadeArea`: `RectangleShape2D(168, 128)` @ `position = Vector2(0, -142)`.
- **Daftar Larangan:** Dilarang menempelkan piksel dari `sp_city_buildings_basic.png`; dilarang membuat kaca jendela gelap kusam; dilarang menaruh barang dagangan melayang di luar bidang teras.

### 3.2 `4A.2 — city_basic_townhouse` (Rumah Kota 2 Lantai Berdormer)

- **Lokasi Peta:** `kpermukiman.tscn` (`PermVillaW2` @ `156, 860`).
- **Riset Siluet Arsitektur Historis (*Medieval Urban Timber-over-Stone Townhouse*):**
  - Rumah tinggal warga berada di distrik permukiman kota: dasar batu potongan rapi (*ashlar masonry*) penahan lembap, lantai 2 plester kapur putih-krem dengan balok vertikal dan penguat diagonal (*brace*), beranda kayu berpagar rendah, serta **1 jendela atap (*gable dormer*)** di sisi kanan atap genteng curam untuk pencahayaan loteng.
- **Ukuran Kanvas Target:** **`168×208 px`** (ramping-tinggi sesuai karakter townhouse, cocok di samping `PermVillaW3` di `kpermukiman`).
- **Resep Kitbash 1:1 (`layered/` + Manual Lua):**
  - **`PorchFloor` (`z = -1`):** Teras kayu hangat + pijakan batu tangga tengah-kiri 1:1 `house_cottage_porch.png` (`y = 180..206`).
  - **`Body` (`z = 0`):**
    - Lantai 1: Dinding batu blok krem 1:1 `perm_manor_body.png` / `house_cottage_body.png`, pintu kayu lengkung berbingkai kayu di sisi kiri-tengah, 1 jendela besar berdaun kayu + kotak bunga biru-merah di sisi kanan.
    - Lantai 2: Plester krem terang + balok *half-timber* 1:1 `inn_body.png`, 2 jendela simetris dengan kaca `GLASS_HI/L` berkilau + kotak bunga melati/mawar.
  - **`FrontRailing` (`z = 3`):** Pagar kayu beranda depan + 2 pot tanaman sudut kiri-kanan 1:1 `house_cottage_railing.png` (celah tangga terbuka bersih di depan pintu!).
  - **`Roof` (`z = 7`):** Atap pelana genteng terakota tajam 1:1 `house_cottage_roof.png` (`168 px`), ditambah **1 dormer pelana kecil di kanan atap** (kaca biru langit 4-kotak, lisplang kayu hangat) dan cerobong batu sisi kiri. *Opsional warna aksen:* tetap gunakan terakota hangat Village atau slate-terakota agar menyatu sempurna dengan `PermVillaW3` dan `layered_noble_manor`.
- **Collision & `RoofFadeArea` (Drop-in Safe):**
  - `CollisionShape2D`: `RectangleShape2D(120, 44)` @ `position = Vector2(0, -24)`.
  - `RoofFadeArea`: `RectangleShape2D(160, 130)` @ `position = Vector2(0, -142)`.
- **Daftar Larangan:** Dilarang membiarkan dinding plester polos tanpa balok kayu (pelajaran dari `sp_b_cityHouse2`); dilarang menutup celah pintu pada `FrontRailing`.

### 3.3 `4A.3 — city_service_carpenter` (Bengkel Pertukangan Gerbang Kota)

- **Lokasi Peta:** `kgate.tscn` (`SouthWorkshopW` @ `815, 515`).
- **Riset Siluet Arsitektur Historis (*Medieval Town Carpenter Workshop*):**
  - Bengkel tukang kayu kota memiliki **pintu gerobak papan ganda lebar (*double barn/cart doors*)** untuk keluar-masuk balok panjang, **rak kayu balok & papan bertumpuk** di serambi samping/depan, **meja kerja tukang (*workbench*)** dengan serutan/gergaji, serta lantai atas tempat tinggal/gudang kayu kering dengan atap pelana kokoh + lisplang kayu tebal.
- **Ukuran Kanvas Target:** **`188×208 px`** (lebar sedikit ekstra dibanding townhouse untuk menampung bengkel + tumpukan kayu, pas di ruang terbuka `kgate` `(815, 515)` yang sebelumnya memakai collision `138×46`).
- **Resep Kitbash 1:1 (`layered/` + Manual Lua):**
  - **`PorchFloor` (`z = -1`):** Lantai dek kayu bengkel + apron batu kerikil 1:1 `kbw_carpenter_porch.png` / `house_arka_porch.png` (`y = 180..206`), ditaburi sedikit serbuk kayu krem halus.
  - **`Body` (`z = 0`):**
    - Lantai 1: Dinding kayu log/papan gelap hangat + pondasi batu 1:1 dari **`kbw_carpenter_body.png`** (aset Batch 1 V2 yang sudah terbukti tajam!). Tengah-kiri = pintu ganda bengkel kayu berengsel besi; sisi kanan = jendela kerja lebar + meja kerja kayu di dinding; papan gantung ikon gergaji/palu kayu tajam di samping kusen.
    - Lantai 2: Rangka kayu + plester hangat 1:1 `inn_body.png` / `dairy_house_body.png`, 2 jendela terang `GLASS_HI/L` + balok katrol kayu mini di bawah bubungan (ciri khas gudang kayu tingkat!).
  - **`FrontRailing` (`z = 3`):** Tumpukan kayu gelondongan & papan rapi di sudut kanan depan teras + kuda-kuda kayu gergaji (*sawhorse*) di sudut kiri depan, menyisakan jalur lapang menuju pintu ganda.
  - **`Roof` (`z = 7`):** Atap pelana genteng terakota/cokelat-kayu 50° 1:1 `kbw_carpenter_roof.png` & `house_arka_roof.png` (`188 px`) lengkap dengan balok bubungan menonjol & cerobong tungku kecil.
- **Collision & `RoofFadeArea` (Drop-in Safe):**
  - `CollisionShape2D`: `RectangleShape2D(144, 46)` @ `position = Vector2(0, -25)` (hampir identik dengan `138×46` lama di `kgate.tscn`).
  - `RoofFadeArea`: `RectangleShape2D(180, 130)` @ `position = Vector2(0, -142)`.
- **Daftar Larangan:** Dilarang menduplikasi utuh `kbw_carpenter` tanpa pembeda lantai 2 (wajib 2 lantai + ciri bengkel Gerbang Kota agar berbeda dari bengkel Kota Bawah); dilarang membuat pintu gerobak miring isometrik.

### 3.4 `4A.4 — camp_tent` (Tenda Garnisun & Pekerja Kota 50°)

- **Lokasi Peta:** `kgate.tscn` (`GarRestTentW` @ `170, 720`, `GarRestTentE` @ `570, 720`) & `kbawah.tscn` (`WorkTent` @ `165, 715`).
- **Riset Siluet Arsitektur Historis (*Medieval Garrison Wedge / Ridge Pavilion Tent*):**
  - Berbeda dari tenda bandit yang compang-camping, tenda istirahat penjaga gerbang & pekerja kota memakai siluet **tenda pelana/paviliun kanvas rapi (*A-frame ridge tent* atau *rectangular pavilion*)** dengan **tiang kayu vertikal, tirai pintu kanvas tergulung/terbuka rapi, lis kain biru-abu/terakota seragam kota, dan tali pasak kayu tegas di kanan-kiri**. Proyeksi 50° ortogonal menampakkan bidang atap miring datar menghadap depan dan bukaan segitiga gelap-hangat di bagian bawah.
- **Ukuran Kanvas Target:** **`96×88 px`** (naik halus dari `84×68` agar proporsional terhadap karakter `32 px` dan pas di semua 3 lokasi `kgate` & `kbawah` tanpa menyentuh bangunan sekitar).
- **Resep Kitbash 1:1 (`layered/` + Manual Lua):**
  - **Referensi Struktural (bukan copy motif bandit!):** Ambil standar kerapatan piksel & lipatan kain dari `wild_bandit_leader_tent` (`layered/`), tetapi **bangun ulang 100% bersih** tanpa tengkorak, tambalan kumuh, atau warna merah-hitam bandit.
  - **Palet Kanvas Garnisun:** Kain linen krem-hangat (`#f2e6cf`, `#dbc9a8`, `#b8a27e`, `#8c7656`), lis pinggir kain biru-slate Kota Lumina (`#4f6d8a`, `#354b63`) atau terakota tipis, tiang kayu (`#7c4c2b`, `#52301a`), outline hangat `#360501`/`#2e1e22`.
  - **`PorchFloor` (`z = -1`):** Tikar/alas tanah padat + ujung tali pasak kayu di depan pintu tenda (`y = 74..86`).
  - **`Body` (`z = 0`):** Dinding samping kanvas, interior bukaan tenda gelap hangat (terlihat ujung peti kayu/gulungan selimut di dalam), 2 tirai pintu tersibak rapi di kiri-kanan tiang kayu.
  - **`FrontRailing` (`z = 3`):** 2 pasak kayu + tali pengikat depan kiri-kanan & lentera kamp kecil di samping tiang kanan (jalur masuk tenda terbuka).
  - **`Roof` (`z = 7`):** Atap pelana kanvas berlipat tajam 50° + puncak tiang kayu + **umbul-umbul segitiga kecil warna biru-emas Lumina** (menggantikan bendera merah buram lama) agar pemain bisa lewat di belakang tenda dengan efek fade `0.32`.
- **Collision & `RoofFadeArea` (Drop-in Safe):**
  - `CollisionShape2D`: `RectangleShape2D(68, 28)` @ `position = Vector2(0, -16)` (identik dengan ukuran lama `66×28` @ `(0,-16)`!).
  - `RoofFadeArea`: `RectangleShape2D(90, 52)` @ `position = Vector2(0, -58)`.
- **Daftar Larangan:** Dilarang memakai motif tengkorak/compang-camping bandit; dilarang me-resize `sp_b_camp_tent.png`; dilarang membuat tenda terlalu lebar (> `100 px`).

### 3.5 Catatan Cadangan untuk 4 Scene Orphan (TIDAK Dieksekusi di Batch 4)

- `city_basic_stable.tscn`, `city_basic_warehouse.tscn`, `gar_stable.tscn`, `gar_pen.tscn` berstatus **ORPHAN (`0 peta`)**.
- **Rekomendasi:** Jangan buang kuota Batch 4 untuk membangun aset orphan. Jika suatu saat peta baru (mis. perluasan pos kuda `road` atau kandang `kgate`) memerlukan kandang kuda 50°, gunakan resep cadangan historis *Medieval Timber Stable* (`184×188 px`, 4-layer: `PorchFloor` tanah+jerami, `Body` 2 bilik pintu separuh (*Dutch split doors*) + rak pelana dari `village_barn_body` & `caravan_station_body`, `FrontRailing` palung air + pagar kayu, `Roof` atap pelana + loteng jerami bermulut katrol).

---

## 4. Bedah Mendalam & Cetak Biru Batch 4B-1 — Refaktor Non-Breaking `ModularHouse`

### 4.1 Bedah Teknis `godot/systems/world/modular_house.gd` (Status Saat Ini)

Berdasarkan pembacaan penuh `modular_house.gd` (384 baris), `roof_recolor.gdshader` (34 baris), dan audit 62 instansi di 21 peta:

1. **Peta Pemakaian Nyata di Seluruh Proyek (62 Instansi, 4 Peta Kota):**

| Peta | Jumlah Instansi | `base_variant` Terpakai | `wing_mode` | `awning_color` | `shop_sign` | Jarak Deret Terdekat (`min_dx`) | Bug Terdeteksi |
| :--- | :---: | :--- | :---: | :--- | :--- | :---: | :--- |
| `kpasar.tscn` | **26** | `5..9` (semua 5) | 100% `SINGLE (0)` | `1..5` (semua!) | `1..4` | **`56 px`** (`PasarSE2_a/b`) | **6 instansi `bv=8` bertabrakan kanopi ganda!** |
| `kbawah.tscn` | **19** | `5..9` (semua 5) | 100% `SINGLE (0)` | `0` (none) | `0` (none) | **`80 px`** (`KbwNE1a/b`) | Dinding/kaca kusam, fade memudarkan seluruh badan |
| `kpermukiman.tscn` | **13** | `5..9` (semua 5) | 100% `SINGLE (0)` | mayoritas `0`, 3x `2/3` | `0` (none) | **`64 px`** (`PermNW1_a/b`) | `roof_recolor` membocorkan warna ke kayu/dormer |
| `kgate.tscn` | **4** | `5..8` | 100% `SINGLE (0)` | `1..4` | `0` (none) | **`66 px`** (`SouthRowW2a/b`) | Kanopi `building_kit.png` gaya MS-Paint hitam |
| **Distribusi Varian Global:** | **62** | `5`:18, `6`:15, `7`:13, `8`:11, `9`:5 | **`0`: 62 (100%)** | — | — | **Min global: `56 px`** | `BASE_TEXTURES[0..4]` & `[10..13]` = **0 instansi** |

2. **5 Masalah Arsitektural & Visual pada `modular_house.gd` Lama:**
   - **Masalah 1 (Single-Layer Recolor Bocor):** `roof_recolor.gdshader` bekerja pada seluruh tekstur 1-layer dan menebak genteng hanya via `UV.y <= 0.56` + `(r > b + 0.06 && sat > 0.12)`. Akibatnya balok lisplang kayu cokelat, bingkai dormer, atau bata merah bagian atas ikut tercat biru/hijau/ungu!
   - **Masalah 2 (Fade Memudarkan Seluruh Bangunan):** `_update_fade` memodulasi `_visuals.modulate.a = 0.45`, sehingga lantai 1, pintu, dan jendela ikut menghilang saat pemain lewat belakang rumah — tidak sesuai standar `LayeredBuilding` di mana **HANYA atap (`Roof`) yang pudar ke `0.32`**.
   - **Masalah 3 (Tekstur `sp_b_cityHouse1..5` Buram & `cityHouse2` Kosong):** Genteng/bata hasil downscale berbintik, kaca gelap mati, `cityHouse2` punya dinding plester polos sangat hampa, dan `cityHouse4` (`bv=8`) memiliki kanopi permanen yang bertabrakan dengan `awning_color > 0`.
   - **Masalah 4 (`building_kit.png` Gaya MS-Paint):** Kanopi (`16×10`) dan papan toko (`16×16`) memakai garis hitam murni `#000000` dengan warna flat 1-nada, terlihat tempelan kasar di atas piksel 50°.
   - **Masalah 5 (Jebakan Skala):** Karena 62 instansi sudah diletakkan rapat (`dx = 56–80 px`) agar membentuk **blok rumah deret (*terraced rowhouses*)**, lebar kanvas slot `5..9` **TIDAK BOLEH** diperbesar melampaui **`80 px`**.

### 4.2 Desain 5 Aset Rumah Deret 50° Baru (`city_row_1..5`) + Pembaruan `building_kit.png`

Dibangun melalui skrip Aseprite Lua `tools/art/buildings_50deg/build_batch4b_modular_and_ornaments.lua` (**0 `.py`**, **0 resize referensi**), mengekspor **10 PNG 2-layer tajam** ke `godot/assets/art/buildings/layered/`:
- **Ukuran Kanvas Seragam Non-Breaking:** **`80×112 px`** (selisih hanya `+2..4 px` dari `76–78 × 102–106 px`, sehingga `total_w = 80`, lebar tabrakan `maxf(64, 80 - 16) = 64 px` **IDENTIK 100%** dengan tabrakan lama `64×42 px` @ `(0, -23)`!).
- **Struktur 2-Layer Bersih per Varian:**
  - `city_row_{1..5}_body.png` (`80×112`, `z_index = 0`): Pondasi + pijakan tangga batu rapi, dinding lantai 1 & lantai 2, pintu proporsional (`22–24 px` tinggi, tegas berbingkai kayu), jendela berkaca biru langit tajam (`GLASS_HI #92ccd8` / `GLASS_L #5595a9`), balok *half-timber* bersih, kotak bunga cerah, outline `#360501`.
  - `city_row_{1..5}_roof.png` (`80×112`, `z_index = 7`): **HANYA genteng atap pelana 50° + bubungan + dormer/cerobong terpisah**. Karena terpisah dari `Body`, `roof_recolor.gdshader` kini hanya dipasang pada sprite `Roof` dengan `roof_cutoff_y = 1.0` (seluruh genteng 100% akurat terwarnai tanpa pernah menyentuh dinding lantai 1/2, dan lisplang/cerobong batu dikecualikan lewat saturasi/warna netral!).

| Slot `base_variant` | File Lama | Aset Baru 2-Layer (`80×112`) | Karakter Arsitektur 50° (Beragam & Harmonis Saat Berderet) |
| :---: | :--- | :--- | :--- |
| **`5`** | `sp_b_cityHouse1.png` | `city_row_1_{body,roof}.png` | **Ruko Bata-Plester Klasik:** Lantai 1 bata hangat (pintu lengkung kiri + jendela bunga kanan), lantai 2 plester *half-timber* 2 jendela biru langit, atap pelana lurus + cerobong kiri. |
| **`6`** | `sp_b_cityHouse2.png` | `city_row_2_{body,roof}.png` | **Rumah Pelana Depan (*Front-Gable*):** Memperbaiki kekosongan `cityHouse2` lama! Pintu ganda kayu tengah diapit 2 lentera + lis kayu vertikal & 2 jendela lantai 1 sempit, lantai 2 *half-timber* + pelana segitiga depan tajam berjendela loteng di `Roof` + cerobong kanan. |
| **`7`** | `sp_b_cityHouse3.png` | `city_row_3_{body,roof}.png` | **Rumah Dormer Kanan:** Lantai 1 bata hangat (jendela bunga kiri + pintu lengkung kanan — memberi ritme bolak-balik saat berderet dengan `city_row_1`!), lantai 2 2 jendela, atap dengan **dormer tajam di kanan** + cerobong kiri. |
| **`8`** | `sp_b_cityHouse4.png` | `city_row_4_{body,roof}.png` | **Ruko Etalase Pasar (Bebas Bug Kanopi Ganda!):** Lantai 1 batu krem, pintu kayu engsel besi di kiri + **jendela etalase/meja pajang kayu di kanan TANPA kanopi permanen** (sehingga `awning_color = 1..5` di `kpasar` terpasang mulus tanpa bertabrakan!). Lantai 2 2 jendela, **dormer tajam di kiri** + cerobong kanan. |
| **`9`** | `sp_b_cityHouse5.png` | `city_row_5_{body,roof}.png` | **Rumah Papan Kayu Pekerja (`kbawah` & `kpasar`):** Lantai 1 dinding papan kayu horizontal hangat 1:1 palet `house_arka` + pintu tengah berengsel besi diapit 2 jendela kecil/tong mini, lantai 2 plester *half-timber* 2 jendela bunga, atap pelana + cerobong kiri. |

- **Peningkatan `building_kit.png` (In-Place, Koordinat Region Tetap 100% Kompatibel):**
  - Gambar ulang **5 petak kanopi (`y = 132`, `16×10` tiap warna: Merah, Biru, Hijau, Oranye, Ungu)** dan **5 petak papan toko (`y = 148`, `16×16`: Kedai/Bir, Senjata, Ramuan, Sihir, Klinik)** di dalam `godot/assets/art/buildings/building_kit.png` pada **koordinat `Rect2` yang SAMA PERSIS** dengan konstanta `AWNING_REGIONS` & `SIGN_REGIONS` di `modular_house.gd`, memakai outline hangat `#360501`, shading kain berombak 3-nada (pinggir bawah melengkung *scalloped*), dan papan kayu berbingkai besi tempa.

### 4.3 Rencana Refaktor Non-Breaking `godot/systems/world/modular_house.gd`

**Prinsip Non-Breaking Mutlak:**
- **0 perubahan pada 62 node di `kpasar.tscn`, `kbawah.tscn`, `kpermukiman.tscn`, `kgate.tscn`!**
- Seluruh `@export` (`base_variant`, `wing_variant`, `wing_mode`, `roof_color`, `flip_h`, `awning_color`, `shop_sign`) dan enum (`RoofColor`, `WingMode`, `AwningColor`, `ShopSign`) **dipertahankan 100% nama, tipe, dan indeksnya (`0..13`)**.
- **Static Typing 100%**, **0 `print(` mentah**, autoload selalu via `*.ref` (`AGENTS.md` #1–#3).

**Perubahan Bedah di `modular_house.gd`:**

1. **Tabel Pair 2-Layer (`LAYERED_BASE_PAIRS`) untuk Varian Aktif & Cadangan:**
   - Tambahkan konstanta `LAYERED_BASE_PAIRS: Dictionary` memetakan indeks `5..9` -> `{"body": preload("res://assets/art/buildings/layered/city_row_1_body.png"), "roof": preload("res://assets/art/buildings/layered/city_row_1_roof.png")}` dst.
   - Slot lama `BASE_TEXTURES[0..4]` dan `[10..13]` tetap ada sebagai *fallback* (atau diarahkan aman ke tekstur 50° tajam bila nanti dipakai di editor), sehingga tidak ada *index out of bounds* atau *broken scene*.
2. **Pisahkan Container Visual (`_body_visuals` z=0 & `_roof_visuals` z=7):**
   - Saat ini `modular_house.gd` menaruh semua sprite di 1 `_visuals: Node2D`.
   - Refaktor memisahkan menjadi:
     - `_body_visuals: Node2D` (`z_index = 0`): menampung `Body` sprite, kanopi (`Awning`), papan toko (`ShopSign`), dan `NightLightFx`.
     - `_roof_visuals: Node2D` (`z_index = 7`): menampung `Roof` sprite yang mendapat `ShaderMaterial` `ROOF_SHADER` (hanya bila `roof_color != RoofColor.DEFAULT`, dengan `roof_cutoff_y = 1.0` karena seluruh piksel pada layer ini adalah atap!).
   - Untuk varian 1-layer *fallback* (jika ada slot luar `5..9`), perilaku lama otomatis tetap berjalan aman.
3. **Upgrade `RoofFadeArea` ke Standar `LayeredBuilding`:**
   - Ganti target tween fade dari `_visuals.modulate.a` (`0.45`) menjadi **`_roof_visuals.modulate.a` (`0.32`, durasi `0.15 s`)**! Kini saat pemain berjalan di belakang ruko kota, **HANYA atap yang memudar halus**, sementara badan gedung, pintu, dan kanopi tetap solid dan tajam.
4. **Kunci Geometri Tabrakan & Posisi Aksesoris:**
   - Pertahankan rumus tabrakan: `col_w := maxf(64.0, float(total_w) - 16.0)` (`64.0 px` untuk `total_w = 80`), `col_h := 42.0`, `position = Vector2(0.0, -23.0)` -> **0 perubahan kolisi/jalan/save/pintu di keempat peta kota!**
   - Posisi kanopi (`awning_y = -48.0` di atas etalase lantai 1, `z_index = 2`) dan papan toko (`sign_x = total_w * 0.5 - 12.0`, `sign_y = -62.0`, `z_index = 2`) disetel presisi ke ketinggian lantai 1 `city_row_1..5` (`80×112 px`).
   - Karena `city_row_4` (`bv=8`) tidak lagi punya kanopi permanen di PNG, seluruh 6 instansi `bv=8` + `awning_color > 0` di `kpasar` otomatis bersih tanpa bug kanopi ganda!
5. **Peningkatan Ringan `roof_recolor.gdshader` (Opsional & Backward-Compatible):**
   - Pertahankan seluruh nama uniform (`recolor_enabled`, `roof_cutoff_y`, `col_dark`, `col_mid`, `col_hi`) agar tidak merusak material lama. Dengan pemisahan layer `Roof` (`roof_cutoff_y = 1.0`), pengecualian `is_plaster` & `lum < 0.14` menjaga outline `#360501`, cerobong batu krem, dan kaca dormer biru tetap utuh sementara genteng terakota berubah warna secara bersih dan merata!

---

## 5. Cetak Biru Batch 4B-2 — 4 Ornamen Plaza, Taman & Sungai 50°

Dibangun dalam skrip Aseprite Lua yang sama (`tools/art/buildings_50deg/build_batch4b_modular_and_ornaments.lua`) dengan palet Village tajam (`<= 48` warna diskrit per ornamen, **0 warna gradasi anti-aliased**).

### 5.1 `4B.2.1 — fountain` (Air Mancur Alun-Alun Ibu Kota & Jalan Raya — PRIORITAS #1)

- **Lokasi Peta:** `ibu_kota.tscn` (`Properti6` raw `fountain.png`, `offset (0, -42.5)`) & `road.tscn` (`RoadFountain` via `fountain.tscn`, `offset (0, -42.5)`).
- **Riset Siluet Historis (*Medieval Octagonal Stone Town Fountain*):**
  - Bak batu gamping segi delapan (*octagonal basin*) berbibir tebal dengan sambungan balok batu yang jelas di tampak depan 50°, air biru cerah berkilau di cekungan, pilar batu bertingkat (*two-tier pedestal*) di tengah, mangkuk atas, dan lengkungan percikan air jatuh (*water arcs*) dengan buih putih tajam di permukaan kolam.
- **Target File & Ukuran:** Overwrite **in-place** `godot/assets/art/buildings/fountain.png` pada ukuran tepat **`84×85 px`** (selisih lebar `+1 px`, tinggi **identik `85 px`** sehingga `offset = Vector2(0, -42.5)` di `ibu_kota.tscn` dan `fountain.tscn` **tetap pas ke tanah tanpa edit peta**!).
- **Palet & Target Warna:** Batu gamping krem-abu `perm_balai`/`house_cottage` (`#f2ebd9`, `#d4c9b2`, `#a69b86`, `#73695b`), air biru langit `GLASS_HI #92ccd8`, `GLASS_L #5595a9`, `#356b82`, buih `#f8fcfc`, outline hangat `#2e1e22`/`#360501` (**target `20–32` warna diskrit**).

### 5.2 `4B.2.2 — acad_fountain` (Air Mancur Halaman Akademi & Taman Permukiman)

- **Lokasi Peta:** `kgate.tscn` (`GateFountain` @ `1098, 455`) & `kpermukiman.tscn` (`GardenFountain` @ `1186, 726`).
- **Masalah Kritis:** Saat ini **`2.388` warna** (anti-aliasing/downscale parah) pada kanvas mungil `61×56 px`.
- **Target File & Ukuran:** Overwrite **in-place** `godot/assets/art/buildings/sp_b_acad_fountain.png` pada ukuran **`64×64 px`** (update `offset = Vector2(0, -32)` di `acad_fountain.tscn`; collision tetap `52×24` @ `(0, -14)`!).
- **Desain 50°:** Air mancur halaman kompak bergaya Akademi: bak batu bundar/segi delapan batu terang + aksen lumut hijau Village halus di dasar luar (`#5a8a44`, `#3e6330`), mangkuk piala tunggal berukir dengan pancuran air jernih biru-putih, outline `#2e1e22`, **target `22–30` warna diskrit** (turun >98% dari 2.388 warna!).

### 5.3 `4B.2.3 — yard_pergola` (Pergola Taman Permukiman — Upgrade 2-Layer Walkable!)

- **Lokasi Peta:** `kpermukiman.tscn` (`PermPergolaW` @ `506, 442`, `PermPergolaE` @ `902, 442`).
- **Masalah Utama:** Single-layer `116×106 px` membuat pemain tidak bisa melangkah masuk ke bawah pergola, dan outline masih hitam kusam.
- **Target File & Ukuran:** Pecah menjadi **2 layer tajam 50°** (`116×108 px`) di `godot/assets/art/buildings/layered/`:
  - `yard_pergola_body.png` (`z = 0`): 4 tiang batu krem + alas kaki berukir, 2 guci bunga di pilar depan, dan bangku taman kayu hangat di sisi belakang-tengah.
  - `yard_pergola_roof.png` (`z = 7`): Kisi-kisi balok kayu atap pergola (*timber rafters & cross-beams*) + sulur daun hijau Village & bunga mawar merah-krem merambat di atasnya.
- **Upgrade `yard_pergola.tscn`:** Gunakan `LayeredBuilding` (atau 2 sprite `Body` + `Roof` + `RoofFadeArea` `110×70` @ `(0, -72)`), perkecil `CollisionShape2D` dari `92×32` menjadi **2 pilar/area belakang bangku (`84×18` @ `(0, -34)`)** sehingga pemain kini bisa **berjalan masuk ke bawah naungan mawar pergola** sambil atap kisi-kisinya memudar halus! (Kompatibel bila kelak ingin ditambahkan `SeatInteractable` di bangku tengah).
- **Target Warna:** **`28–38` warna diskrit**, outline `#360501`.

### 5.4 `4B.2.4 — star_pond` (Kolam Bintang Jalur Sungai Senja)

- **Lokasi Peta:** `river.tscn` (`RiverStarPond` @ `1615, 695`).
- **Masalah Kritis:** Saat ini **`7.121` warna** (rekor terparah — 100% hasil resize anti-aliased!) dengan outline hitam murni `#000000`.
- **Target File & Ukuran:** Overwrite **in-place** `godot/assets/art/buildings/sp_b_star_pond.png` pada ukuran **identik `124×89 px`** (`offset = Vector2(0, -44.5)` & collision `110×52` @ `(0, -28)` di `star_pond.tscn` tetap 100% utuh!).
- **Desain 50°:** Kolam batu segi delapan dengan dinding batu gamping hangat (bukan abu-hitam), permukaan air biru tua-cerah selaras palet `river`, **ukiran bintang bercahaya lembut warna emas-biru pucat (`#f5e49c`, `#92ccd8`)** di dasar kolam (menggantikan neon sian sintetis), ditambah 3–4 daun teratai + 1 bunga teratai merah muda-putih piksel tajam, outline `#2e1e22`/`#360501`, **target `28–40` warna diskrit** (turun >99,4% dari 7.121 warna!).

---

## 6. Protokol Verifikasi Wajib & 3 Bukti (`AGENTS.md` #0, #7, #8, #9, #10)

Eksekutor Batch 4A dan Batch 4B **WAJIB** lulus seluruh gerbang berikut sebelum melapor selesai:

1. **Larangan Mutlak:**
   - **0 file `.py`** baru (seluruh pembuatan/komposit/ekspor PNG wajib lewat **Aseprite Lua / Aseprite MCP**).
   - **0 resize / potong / tempel piksel** dari gambar referensi atau sprite buram lama (`sp_city_buildings_*`, `sp_b_acad_fountain`, `sp_b_star_pond`, `fountain.png`).
   - **0 live window Godot (`--rendering-driver opengl3`)** dan **0 eksekusi `run_tests.gd`**.
2. **3 Bukti Wajib per Sub-Batch:**
   - **Folder Batch 4A:** `docs/previews/buildings_50deg_batch4a/`
     1. `comparison_1to1_vs_village.png` — 4 bangunan Batch 4A (`city_basic_shop`, `city_basic_townhouse`, `city_service_carpenter`, `camp_tent`) dijajar **1:1 berdampingan** dengan `house_arka` & `house_cottage` asli.
     2. `{city_basic_shop,city_basic_townhouse,city_service_carpenter,camp_tent}_4layers.png` — tampilan **4 layer terpisah** (`PorchFloor`, `Body`, `FrontRailing`, `Roof`) membuktikan 0 piksel bocor antar-layer.
     3. `color_audit_batch4a.txt` — hasil `analyze_colors` (target `<= 90` warna diskrit tajam per bangunan).
   - **Folder Batch 4B:** `docs/previews/buildings_50deg_batch4b/`
     1. `comparison_1to1_vs_village.png` — 5 rumah deret `city_row_1..5` (berderet + 1 contoh dengan awning & papan `building_kit.png`) + 4 ornamen (`fountain`, `acad_fountain`, `yard_pergola`, `star_pond`) dijajar **1:1** dengan `house_cottage` & `house_arka`.
     2. `city_rows_2layers.png` & `ornaments_before_after.png` — bukti pemisahan `Body`/`Roof` untuk `city_row_1..5` & `yard_pergola`, plus perbandingan sebelum/sesudah untuk 4 ornamen.
     3. `color_audit_batch4b.txt` — hasil `analyze_colors` membuktikan `city_row_1..5` (`<= 55` warna), `fountain` (`<= 32`), `acad_fountain` (`<= 30`, turun dari `2.388`!), `yard_pergola` (`<= 38`), dan `star_pond` (`<= 40`, turun dari `7.121`!).
3. **Verifikasi Teknis Headless Godot 4.7.2:**
   - Impor aset: `/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --import --quit` (exit 0).
   - Cek sintaks skrip (Batch 4B): `/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --check-only --script res://systems/world/modular_house.gd` (exit 0, 0 error/warning tipe).
   - Probe headless ringan (instansiasi `.tscn` yang diubah + pemuatan `kpasar`, `kbawah`, `kpermukiman`, `kgate`, `ibu_kota`, `road`, `river` secara `--headless` untuk memastikan 0 missing texture, 62/62 `ModularHouse` berhasil build `_body_visuals` & `_roof_visuals`, dan 0 crash).
4. **Self-Review Gate Visual Mandiri (`AGENTS.md` #0):**
   - Inspeksi langsung setiap gambar di `docs/previews/buildings_50deg_batch4{a,b}/` memakai `read_file` sebelum menyerahkan hasil. Pastikan atap menyatu utuh tanpa celah, pintu & jendela sejajar ortogonal 50°, tidak ada kanopi ganda pada `city_row_4`, dan skala antar-bangunan serasi dengan patokan Desa Lumina.
