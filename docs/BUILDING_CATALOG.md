# Katalog Bangunan Utuh — Legenda Lumina

Dokumen ini menjadi daftar standar aset bangunan **1 sprite utuh per bangunan** (dapat dipakai ulang di Kota Lumina, desa, maupun kota baru di masa depan menggunakan variasi `roof_color` + `flip_h`).

---

## 1. Bangunan yang Sudah Tersedia (28 Aset Siap Pakai)

### A. Rumah Kota Sempit / 2 Lantai (`100×132`)

Cocok untuk gang pasar, deretan permukiman kota, dan rumah sudut (bisa divariasikan warna atap & `flip_h`).
| ID | File | Ukuran | Karakter Visual |
| --- | --- | :---: | --- |
| `city_house_1` | `godot/assets/art/buildings/sp_b_cityHouse1.png` | `100×132` | Atap terakota lancip, jendela berdaun & kotak bunga |
| `city_house_2` | `godot/assets/art/buildings/sp_b_cityHouse2.png` | `100×132` | Rumah kota 2 lantai, plester krem & kayu |
| `city_house_3` | `godot/assets/art/buildings/sp_b_cityHouse3.png` | `100×132` | Rumah kota 2 lantai varian fasad 3 |
| `city_house_4` | `godot/assets/art/buildings/sp_b_cityHouse4.png` | `100×132` | Rumah kota 2 lantai varian fasad 4 |
| `city_house_5` | `godot/assets/art/buildings/sp_b_cityHouse5.png` | `100×132` | Rumah kota 2 lantai varian fasad 5 |

### B. Rumah Pedesaan / Pekerja / Cottage (`136–160 px`)

Cocok untuk distrik barat (`kbawah`), pinggiran gerbang selatan (`kgate`), dan desa-desa luar.
| ID | File | Ukuran | Karakter Visual |
| --- | --- | :---: | --- |
| `house_red` | `godot/assets/art/buildings/sp_house_red_cottage.png` | `148×156` | Cottage atap merah miring + cerobong kiri + jendela berdaun |
| `house_brown` | `godot/assets/art/buildings/sp_house_brown_cottage.png` | `148×156` | Cottage atap cokelat lancip + tong kayu + cerobong |
| `house_a` | `godot/assets/art/buildings/sp_houseA.png` | `144×160` | Rumah pedesaan varian A |
| `house_b` | `godot/assets/art/buildings/sp_houseB.png` | `136×168` | Rumah pedesaan varian B |
| `house_c` | `godot/assets/art/buildings/sp_houseC.png` | `140×168` | Rumah pedesaan varian C |
| `house_proto` | `godot/assets/art/buildings/sp_house_proto.png` | `160×168` | Rumah besar prototipe |
| `house_thatch` | `godot/assets/art/buildings/sp_house_thatch.png` | `146×156` | Rumah desa beratap jerami hangat + tong kayu & cerobong batu |
| `house_thatch_l` | `godot/assets/art/buildings/sp_house_thatch_l.png` | `172×168` | Rumah desa jerami bentuk-L lebar + tumpukan kayu (semak dibersihkan) |
| `blacksmith_thatch` | `godot/assets/art/buildings/sp_blacksmith_thatch.png` | `148×160` | Pandai besi desa beratap jerami + tungku menyala & paron |

### C. Bangunan Lebar & Civic / Guild (`170–270 px`)

| ID                | File                                                  |  Ukuran   | Karakter Visual                                                 |
| ----------------- | ----------------------------------------------------- | :-------: | --------------------------------------------------------------- |
| `tavern`          | `godot/assets/art/buildings/sp_b_tavern.png`          | `200×151` | Tavern 2 lantai atap merah, jendela menyala, kanopi merah-putih |
| `noble_manor`     | `godot/assets/art/buildings/sp_b_noble_manor.png`     | `200×156` | Manor bangsawan atap biru gelap + lis emas                      |
| `academy`         | `godot/assets/art/buildings/sp_b_academy.png`         | `270×200` | Gedung utama Akademi / Istana (3 puncak atap)                   |
| `acad_dorm`       | `godot/assets/art/buildings/sp_b_acad_dorm.png`       | `184×140` | Gedung sayap lebar memanjang (cocok untuk asrama/perpustakaan)  |
| `acad_greenhouse` | `godot/assets/art/buildings/sp_b_acad_greenhouse.png` | `122×161` | Rumah kaca botani                                               |
| `balai_dewan`     | `godot/assets/art/buildings/sp_b_balaiDewan.png`      | `108×176` | Balai dewan bertingkat                                          |
| `barak_bayaran`   | `godot/assets/art/buildings/sp_b_barakBayaran.png`    | `114×116` | Pos tentara bayaran                                             |
| `gar_hall`        | `godot/assets/art/buildings/sp_b_gar_hall.png`        | `212×164` | Aula garnisun besar                                             |
| `gar_barracks`    | `godot/assets/art/buildings/sp_b_gar_barracks.png`    | `200×146` | Barak panjang garnisun                                          |
| `gar_stable`      | `godot/assets/art/buildings/sp_b_gar_stable.png`      | `190×145` | Kandang kuda kayu                                               |

### D. Landmark Khusus & Industri

| ID              | File                                                 |  Ukuran   | Karakter Visual                                    |
| --------------- | ---------------------------------------------------- | :-------: | -------------------------------------------------- |
| `cathedral`     | `godot/assets/art/buildings/sp_b_cathedral.png`      | `127×190` | Katedral batu + menara lonceng + kaca patri mawar  |
| `blacksmith`    | `godot/assets/art/buildings/sp_blacksmith_forge.png` | `164×160` | Pandai besi dengan tungku menyala & paron          |
| `prison_block`  | `godot/assets/art/buildings/sp_b_prison_block.png`   | `148×142` | Benteng penjara batu gelap + gerbang jeruji & obor |
| `mine_entrance` | `godot/assets/art/buildings/sp_b_mine_entrance.png`  | `115×114` | Mulut tambang batu + balok kayu & rel kereta       |
| `mausoleum`     | `godot/assets/art/buildings/sp_b_mausoleum.png`      | `66×100`  | Mausoleum pemakaman batu                           |
| `blades`        | `godot/assets/art/buildings/sp_b_blades.png`         |  `80×80`  | Gerbang/balai gelanggang                           |

---

## 2. Daftar 6 Bangunan Baru yang Direkomendasikan (Untuk Melengkapi Katalog)

Agar kota tidak didominasi rumah sempit `100×132` dan siluetnya kaya seperti gambar target, cukup tambahkan **6 bangunan utuh baru** berikut (semuanya reusable untuk kota/desa lain dengan `roof_color` + `flip_h`):

|  #  | Nama Aset                 | Target Ukuran | Fungsi & Bentuk                                                                                                                     | Zona Utama                       |
| :-: | ------------------------- | :-----------: | ----------------------------------------------------------------------------------------------------------------------------------- | -------------------------------- |
|  1  | `sp_b_wide_townhouse.png` |   `196×144`   | **Ruko Kota Lebar Memanjang** — 2 lantai, atap horizontal lebar + 1 _gable_ samping, jendela etalase toko & kanopi                  | `kpasar`, `kgate`, `kpermukiman` |
|  2  | `sp_b_corner_l_house.png` |   `188×152`   | **Rumah Sudut Bentuk-L** — 2 lantai asimetris (sayap kiri menjorok ke depan) untuk memecah barisan lurus                            | `kpasar`, `kpermukiman`          |
|  3  | `sp_b_industrial_row.png` |   `204×140`   | **Bengkel & Rumah Pekerja Gandeng** — kayu gelap + batu + 2 cerobong asap + tumpukan kayu di samping                                | `kbawah`                         |
|  4  | `sp_b_carriage_hall.png`  |   `196×136`   | **Balai Kereta / Gudang 3 Lengkung** — atap merah lebar dengan 3 pintu lengkung besar (seperti di kiri-atas Gerbang Selatan target) | `kgate`, `kbawah`                |
|  5  | `sp_b_clinic_white.png`   |   `192×148`   | **Klinik / Balai Putih** — fasad batu putih bersih, atap biru slate, pintu lengkung ganda & lambang palang merah                    | `kpermukiman` (selatan Katedral) |
|  6  | `sp_b_magic_guild.png`    |   `176×152`   | **Toko / Guild Sihir** — atap merah dengan lis emas, jendela menyala hangat, & emblem kristal biru di fasad                         | `kpermukiman`, `kpasar`          |

---

## 3. Aturan Pakai Ulang (Supaya Tidak Terlihat Copy-Paste)

- Setiap bangunan **1 sprite utuh** (tidak menumpuk 2 sprite rumah menjadi satu).
- Pakai kombinasi **`roof_color`** (`Original`, `TerracottaRed`, `RoyalBlue`, `SlateBlue`, `WarmBrown`, `MossGreen`, `Burgundy`) + **`flip_h`** agar 1 sprite bisa dipakai ulang 4–6 kali di distrik berbeda tanpa terasa kembar.
- Untuk Citadela Utara (`kakademi`), pakai palet `RoyalBlue` di atap agar langsung serasi dengan Manor & Katedral.
