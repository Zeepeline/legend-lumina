# Kamus Terminologi & Aturan Kanon Tunggal — Legenda Lumina

> **Status:** Rujukan Kanon Tunggal Aktif (Godot 4.7.2 · PC/Mac & Android)  
> **Tujuan:** Menjaga *zero-drift* istilah, nama tokoh, wilayah, motif cerita, standar Okta-Quest 18 flag, dan arsitektur piksel 50° di seluruh kode, dialog, dokumen, serta alat visual.  
> **Bahasa Game:** Bahasa Indonesia alami (`kamu`/`aku`, 0 kata `kau`, 0 jargon Inggris, 0 em-dash `—`, 0 en-dash `–`, 0 elipsis Unicode `…`, & 0 glyph tak didukung `lumina_pixel.fnt` di seluruh string UI/dialog/database/CSV Godot).

---

## 1. 21 Wilayah Kanonik & Daftar Istilah Lama yang Dilarang

### 1.1 Peta 21 Wilayah Aktif (`godot/maps/*.tscn`)

| Lapisan | ID Peta | Nama Kanonik Resmi | Peran Utama di Dunia |
| :--- | :--- | :--- | :--- |
| **Desa (5)** | `village` | **Desa Lumina** | Desa Pohon Induk pimpinan Tetua Bram; rumah Arka, Kios Bu Sari, Bengkel Pak Besi, Penginapan Daun Emas. |
| **Desa** | `desa_pertanian` | **Desa Pertanian** | Lumbung Barat gandum pimpinan Bu Prapti; sumber pangan utama kota & jalur senyap ke Kota Bawah. |
| **Desa** | `desa_rempah` | **Desa Rempah** | Kebun berundak daun saga & lumut lumen milik Nimas; indikator ekologi pendar kristal. |
| **Desa** | `desa_ternak` | **Desa Ternak** | Kandang kuda beban, wol, & jalur kafilah timur pimpinan Juragan Mahesa. |
| **Desa** | `desa_pesisir` | **Desa Pesisir** | Dermaga Teluk Karang pimpinan Nahkoda Pandu; garam laut, ikan asap, & titik singgah kapal Benua Timur. |
| **Kota Lumina (5)** | `kgate` | **Gerbang Kota** (*Gerbang Seribu Lentera*) | Pos cukai & barak Kapten Bratasena, Aula Garnisun, serta markas **Balai Pemburu Tapak Senja**. |
| **Kota Lumina** | `kpasar` | **Distrik Pasar** (*Pasar Raya*) | Gudang Serikat Dagang Saudagar Prawira, Balai Lelang Bastian, & **Penginapan Seribu Lentera** (`kinn`, Bu Laras). |
| **Kota Lumina** | `kpermukiman` | **Distrik Permukiman** | Taman Air Mancur, Katedral Uskup Vaelen, & Balai Dewan Wakil Dewan Widya. |
| **Kota Lumina** | `kakademi` | **Distrik Akademi** (*Akademi Cahaya*) | Kompleks riset Rektor Seno & Kinanti, Kebun Herbal, Kolam Bintang, & Arsip Akademi (`arsip`). |
| **Kota Lumina** | `kbawah` | **Kota Bawah** | Dapur Umum Guru Lestari, Klinik Kang Jati & Perawat Kenanga, bengkel berat, Pasar Malam, & Gelanggang (`arena`). |
| **Istana (1)** | `ibu_kota` | **Ibu Kota Kerajaan** | Pelataran Istana Ratu Wali Nirmala, Garda Surya, ruang Panglima Gandewa, Bendahara Dananjaya, Pangeran Cakra, & Paviliun Duta Soraya. |
| **Alam & Jalur (10)** | `training_glade` | **Arena Latihan** | Lapangan latihan berpagar di sisi Desa Lumina (0 NPC statis). |
| **Alam & Jalur** | `forest` | **Hutan Lumina** | Hutan penyangga selatan; jalur patroli Pemburu Raka. |
| **Alam & Jalur** | `deepwood` | **Hutan Dalam** | Rimba dalam barat; bekas sarang bandit & tempat Sambo. |
| **Alam & Jalur** | `river` | **Jalur Sungai Senja** | Bantaran sungai & perlintasan tongkang; pos pemancing Pak Teguh. |
| **Alam & Jalur** | `lake` | **Danau Cermin** | Perairan kaca, Kuil Penjaga Cahaya (`temple`, Pendeta Elian), Nenek Ratih, & Pak Gun. |
| **Alam & Jalur** | `meadow` | **Padang Angin** | Sabana kincir gandum Pak Joko, pos pengintai Lintang, Pedagang Bayu, Darma, & Wati. |
| **Alam & Jalur** | `cave` | **Gua Batu** | Lorong tambang tua & urat kristal tempat Golem Purba (0 NPC statis). |
| **Alam & Jalur** | `swamp` | **Rawa Senja** | Rawa berkabut tenggara; pondok Pertapa Sura & sumber hulu racun Morgath. |
| **Alam & Jalur** | `snow` | **Puncak Beku** | Lereng es utara tempat Penjaga Nila & Naga Es Kryos. |
| **Alam & Jalur** | `road` | **Jalan Raya Lama** | Poros kafilah batu penghubung 5 desa menuju Gerbang Kota Lumina. |

*(Ditambah **13 interior aktif** di `godot/maps/interiors/`: `home`, `home_gallery`, `inn`, `elderhome`, `linahome`, `temple`, `kinn`, `arsip`, `arena`, `balai_dewan`, `cathedral_hall`, `clinic_kitchen`, `garnisun_hall` — total 34 scene, 58 portal 2-arah, 80 spawn teraudit.)*

### 1.2 Tabel Istilah Lama yang WAJIB Dihindari (Zero-Drift)

| Istilah Lama / Dilarang | Pengganti Kanonik Wajib | Catatan |
| :--- | :--- | :--- |
| `Desa Kincir` | **Padang Angin** (`meadow`) | Kincir angin milik Pak Joko berada di Padang Angin. |
| `Desa Muara` | **Desa Pesisir** (`desa_pesisir`) | Nama resmi desa dermaga teluk selatan pimpinan Nahkoda Pandu. |
| `Akademi Sihir` | **Akademi Cahaya** (`kakademi`) | Institusi ilmu & pengukur lentera kristal pimpinan Rektor Seno. |
| `Distrik Bawah` | **Kota Bawah** (`kbawah`) | Distrik pekerja, Dapur Umum, & Pasar Malam. |
| `Perawat Sari` | **Perawat Kenanga** | Menghindari tabrakan nama dengan **Bu Sari** (Kios Desa Lumina). |
| `Pemanah Raka` | **Pemanah Guntur** | Menghindari tabrakan nama dengan **Pemburu Raka** (Hutan Lumina). |
| `Ronin Siber` | **Pendekar Kelana** | Penamaan bos/musuh fantasi klasik, bebas jargon siber/sci-fi. |
| Penginapan Bu Laras di `kpermukiman` | **Distrik Pasar (`kpasar` -> `kinn`)** | Penginapan Seribu Lentera berada di `kpasar.tscn`. |
| `budak`, `belenggu`, `tanda cahaya`, `sang terpilih` | **bandit penjarah / sandera**, **Kepingan Lencana Kuningan Ordo** | Anti-*chosen-one* & bebas konsep tanda lahir magis / perbudakan. |
| `kau`, em-dash (`—`), en-dash (`–`) | `kamu` / `aku`, tanda hubung biasa (`-`) atau koma/titik koma | Kompatibilitas font piksel `lumina_pixel.fnt` & gaya bahasa hangat. |

---

## 2. 15 Tokoh Pilar, Sekutu Utama & 10 Tokoh Desa Inti

### 2.1 15 Tokoh Pilar (5 Desa · 5 Kota Lumina · 5 Ibu Kota Kerajaan)

| # | Tokoh Pilar | Wilayah | Peran & Sudut Pandang Abu-Abu |
| :-: | :--- | :--- | :--- |
| 1 | **Galih** | `village` | Pencatat angkutan sebaya Arka; tergoda kontrak makelar kota demi mengisi stok kios desa. |
| 2 | **Bu Prapti** | `desa_pertanian` | Kepala Lumbung Barat; menjaga benih tujuh ladang & menyelundupkan gandum ke Kota Bawah. |
| 3 | **Nimas** | `desa_rempah` | Peramu herba & lumut lumen; membela kelestarian lereng rempah dari pemanen liar. |
| 4 | **Juragan Mahesa** | `desa_ternak` | Pemimpin kandang & kafilah timur; terpaksa menyewakan jalan tikus demi bertahan dari pajak. |
| 5 | **Nahkoda Pandu** | `desa_pesisir` | Kepala Dermaga Teluk Karang; terhimpit utang kayu perahu & sekoci kristal Benua Timur. |
| 6 | **Wakil Dewan Widya** | `kpermukiman` | Pengurus Balai Dewan; menyeimbangkan kas kota, gaji gerbang, & tekanan utang Serikat. |
| 7 | **Saudagar Prawira** | `kpasar` | Pemimpin Serikat Dagang; motor distribusi & rantai kristal yang menopang ratusan pekerja. |
| 8 | **Rektor Seno** | `kakademi` | Pemimpin Akademi Cahaya; rekan lama Tetua Bram yang mengunci arsip demi mencegah kepanikan. |
| 9 | **Kang Jati** | `kbawah` | Ketua paguyuban & tabib lorong Kota Bawah; menahan amarah pekerja sambil menjaga dapur warga. |
| 10 | **Kinanti** | `kakademi` | Asisten peneliti berakar Kota Bawah; pengukur lentera & penulis buku data tandingan. |
| 11 | **Ratu Wali Nirmala** | `ibu_kota` | Pemegang *Sumpah Sunyi* Istana; menimbang ketertiban kerajaan di atas transparansi cepat. |
| 12 | **Panglima Agung Gandewa** | `ibu_kota` | Komandan Garda Surya & Benteng Sendaru; menekan ransum & wajib militer demi pertahanan. |
| 13 | **Bendahara Utama Dananjaya** | `ibu_kota` | Pengelola *Neraca Dua Tinta* & kuota bayangan demi menukar baja halus serta obat timur. |
| 14 | **Pangeran Cakra Mahendra** | `ibu_kota` | Pewaris muda yang menyamar jadi juru ukur jalan; mendorong audit lapangan & reformasi sukarela. |
| 15 | **Duta Soraya Talin** | `ibu_kota` | Utusan Benua Timur; membeli kristal karena pelabuhan negerinya sendiri mulai ditelan gelap. |

### 2.2 Sekutu Inti, Balai Pemburu Tapak Senja, & 10 Tokoh Desa

- **Balai Pemburu Tapak Senja (`kgate` / `meadow`) & Garnisun/Garda:** **Ketua Baskara**, **Juru Kontrak Tantri**, **Perakit Lingga**, **Ksatria Damar**, **Dirga "Bilah Abu"**, **Pengintai Lintang**, **Pemburu Yuda**, **Kapten Bratasena** (Komandan Gerbang Kota), & **Ksatria Wira** (Garda Surya Istana).
- **Sekutu Penjaga Wilayah & Kota:** **Pertapa Sura** (`swamp`), **Penjaga Nila** (`snow`), **Pendeta Elian** (`temple`), **Nenek Ratih** (`lake`), **Guru Lestari** (`kbawah`), **Perawat Kenanga** (`clinic_kitchen`), **Bu Laras** (`kinn`), **Uskup Vaelen** (`cathedral_hall`), **Juru Lelang Bastian** (`kpasar`), & **Pak Joko** (`meadow`).
- **10 Tokoh Desa Lumina Inti:** **Tetua Bram** (`elder_intro`), **Pemburu Raka** (`hunter_greet` di `forest`), **Penjaga Desa** (`guard_greet`), **Pak Besi** (`smith_greet`), **Bu Sari** (`merchant_greet`), **Bu Rina** (`inn_greet`), **Lina** (`villager_greet`), **Bu Wulan** (`mom_greet`), **Pak Darto** (`farmer_greet`), & **Sambo** (`sambo_greet` di `deepwood`). *(Catatan: 5 warga standby Desa Lumina `ayu`, `karta`, `lastri`, `sekar`, `wiryo` siap pakai di `dm/`, sementara penebang kayu `lumberjack_greet` aktif dinamis via `logging_day.gd`.)*

---

## 3. 4 Motif Fisik Kanonik & Prinsip Narasi

1. **Kepingan Lencana Kuningan Ordo:** Petunjuk asal-usul tunggal milik Arka (benda fisik biasa yang tersangkut di tali bajunya saat hanyut, tidak berpendar magis). Nilainya muncul lewat pencocokan nyata: segel Surat Kontrak Upeti (Bab 1D), prasasti Gua Batu (Bab 2), relief obor Puncak Beku (Bab 3), lekukan altar Kuil Penjaga Cahaya (Bab 4), & katalog Arsip Akademi (Bab 5).
2. **Pita Merah Mila:** Murni simbol kenangan & janji keberanian warga desa — bukan jimat sakti.
3. **Paku Segel Kristal & Lentera Kota:** Penggerak ketegangan ekologi & ekonomi (pengerukan kristal liar -> lumut lumen Nimas layu -> lentera timur meredup -> migrasi monster).
4. **Karung Tak Bernomor & Cap Ganda:** Simbol nyata konflik distribusi pangan, penyelundupan jalur cepat berstempel kuningan, serta *Neraca Dua Tinta*.

**Prinsip Narasi Wajib:**
- **Anti *Hero-Worship*:** Arka adalah pendatang yang tumbuh lewat kerja sama. Setiap krisis diselesaikan bersama rekan (Penjaga Desa, Raka, Sambo, Sura, Nila, Elian, Kinanti, Balai Pemburu, warga) — **dilarang** memuja Arka sebagai penyelamat tunggal.
- **Politik Abu-Abu Realistis:** Tidak ada pilihan bebas harga; setiap keputusan menyelamatkan satu kelompok sembari menimbulkan beban ekonomi, ekologi, atau sosial di sisi lain.

---

## 4. Ringkasan Standar Okta-Quest (8 Graf `.quest`, 18 Flag, Ekonomi & Font)

- **8 Graf `.quest` (`godot/data/quests_weaver/*.quest`, `336` node / `361` koneksi, 15/15 Tokoh Pilar + Balai Pemburu Tapak Senja + Kuil/Katedral, `validation_errors = 0`):**
  1. `karung_tak_bernomor.quest` (**BM1**) — `bm1_pajak_ditinjau_istana`, `bm1_kuota_kompromi_aktif`, `bm1_jalur_pangan_terbuka`
  2. `tapal_jalan_sunyi.quest` (**BM2**) — `bm2_kontrak_galih_aktif`, `bm2_jalur_tikus_disegel`, `bm2_peti_bertanda_dilacak`
  3. `akar_dan_dermaga.quest` (**BM3**) — `bm3_ekologi_pulih_keras`, `bm3_manifes_timur_terbuka`
  4. `nota_cap_kuningan.quest` (**Misi #4**) — `bm_nota_widya_diam`, `bm_nota_bratasena_buka`
  5. `buku_tandingan.quest` (**Misi #5**) — `bm_buku_publikasi_terbuka`, `bm_buku_protokol_terkendali`
  6. `gerbang_sendaru.quest` (**Misi #6**) — `bm_sendaru_reformasi_cakra`, `bm_sendaru_pasokan_gandewa`
  7. `balai_tapak_senja.quest` (**Misi #7**) — `bm_balai_mandiri_koperasi`, `bm_balai_piagam_garnisun`
  8. `lentera_kuil_retakan.quest` (**Misi #8**) — `bm_kuil_rawat_warga`, `bm_kuil_jaga_katedral`
- **Cakupan Reaktivitas Terverifikasi:**
  - **18 Profil Kondisi Benua (`P01–P18`):** kombinasi 3 BM1 × 3 BM2 × 2 BM3 + 5 overlay Misi #4–#8 (`OKTA_8_QUESTS_PASS` & `SIM_HEPTA_RUNTIME_PASS 8/8 · 18/18 · 675 cek`).
  - **17 Database Dunia × 18 Flag = `306 / 306` slot reaktif** + **3 sistem ambient** (bark 18/18 = `72` balon, patroli 14/14, pelintas 18/18) + **5/5 layar UI** (`22/22` sikap Pilar/Balai/Katedral termasuk `Uskup Vaelen`, `20.930` controls uji stres `480×270` `0` bocor) + **84 berkas `.dialogue`** (`76/76` NPC reaktif pure ASCII · **`536` cabang** `~ dampak_pilihan` + `8` misi `.quest`, [`PETA_REAKSI_DIALOG_14_FLAG.md`](PETA_REAKSI_DIALOG_14_FLAG.md)).
  - **Ekonomi (`WorldEconomySim`):** **16 flag ekonomi** aktif (termasuk `fine_sand`/`herb` untuk Misi #8); pita pasokan dikunci ketat di **`[-2..+2]`**; pajak Serikat `kpasar` **`-10%`** (`0.90`) melonggar jadi **`-5%`** (`0.95`) saat `bm2_peti_bertanda_dilacak` / `bm3_manifes_timur_terbuka`; 5 penjaga anti-eksploitasi mutlak (`0` flip harga lokal `sell < buy`, **`6.664` uji lulus**).
  - **Aturan Font Piksel (`lumina_pixel.fnt`):** **0 em-dash (`—`), 0 en-dash (`–`), 0 elipsis Unicode (`…`), & 0 glyph tak didukung** di seluruh **84 `.dialogue`** (pure ASCII), **1.748/1.748 baris `lumina.csv`**, `godot/core/*.gd`, `godot/ui/*.gd`, `godot/systems/story/*.gd` (`6.908` baris), & `godot/systems/world/*.gd` (`102` berkas). Headline Warta Lumina dipadatkan **`<= 160` karakter** (maks 158 kar) agar bersih di layar `480×270`.

---

## 5. Standar Arsitektur 50° Ortogonal & Aset Piksel

- **Patokan Proyeksi:** **50° ortogonal tampak depan datar** menyamai bangunan asli Village (`house_arka` & `house_cottage` di `godot/assets/art/buildings/layered/`).
- **Garis Luar & Palet:** Outline hangat `#360501` / `#2e1e22` (**0 `#000000`**, **0 semi-alpha**). Batas penjaga anti-blur: **`<= 120` warna diskrit** (**`55/55` Anti-Blur Palette Guard** + **`201/201` aset UI/ikon piksel tajam** + **`16/16` bangunan unik 5 desa & Ibu Kota** + **`28/28` bangunan unik 5 distrik kota** + **`14/14` `props/{shop_signs,farm}`**; prop struktur/interior/pohon target **`<= 24–48` warna**).
- **Lapisan, Cahaya Malam & Kedalaman Runtime:** Struktur 4-layer (`PorchFloor`, `Body`, `FrontRailing`, `Roof`) atau 2-layer `ModularHouse` (`BodyVisuals z=0`, `RoofVisuals z=7`). Seluruh `Roof` statis & runtime memakai **`z_index = 7`** dengan **`RoofFadeArea` alpha `0.32`** (`collision_mask = 2`, **`0` celah mati walk-behind** di seluruh `124` `LayeredBuilding` + `62` `ModularHouse` + `12` `BuildingProp` Akademi), **`83/83` bangunan berjendela menyala malam** (`bp_roof_fp = 0`), serta **`63/63` asap cerobong `ChimneySmokeRig` di `z_index = 8`** di atas atap.
- **Anti Jalan Pintas & 3 Bukti Wajib Bangunan:**
  - **0 file `.py` baru** untuk membuat/mengedit aset (wajib Aseprite Lua / `.aseprite` -> PNG). **Dilarang** resize/tempel piksel gambar referensi.
  - Wajib 3 bukti visual offline (`read_file` langsung — **0 live Godot `opengl3`** tanpa izin pemilik): (1) perbandingan 1:1 berdampingan dengan `house_arka`/`house_cottage`, (2) gambar setiap layer terpisah, dan (3) hasil analisis warna (`color_analysis.txt`).

---

## 6. Dokumen Rujukan Terkait

- [`INDEKS_NARASI_DAN_ARSITEKTUR_50DEG.md`](INDEKS_NARASI_DAN_ARSITEKTUR_50DEG.md) · [`PANDUAN_MULAI_CEPAT_NARASI_DAN_50DEG.md`](PANDUAN_MULAI_CEPAT_NARASI_DAN_50DEG.md)
- [`MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md`](MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md) · [`PETA_REAKSI_DIALOG_14_FLAG.md`](PETA_REAKSI_DIALOG_14_FLAG.md) · [`PETA_JALAN_BAB5_BENANG_MERAH.md`](PETA_JALAN_BAB5_BENANG_MERAH.md)
- [`CHARACTER_BIBLE.md`](CHARACTER_BIBLE.md) · [`BENUA_LUMINA.md`](BENUA_LUMINA.md) · [`ART_BIBLE.md`](ART_BIBLE.md) · [`PLACEMENT_RULES.md`](PLACEMENT_RULES.md)
