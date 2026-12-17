# Referensi Arsitektur Dunia Nyata — Bangunan Kota Bawah (`kbawah`)

Dokumen + **5 gambar foto referensi arsitektur dunia nyata** di `tools/art/buildings_50deg/real_refs/` ini menjadi acuan mutlak bentuk, proporsi atap 50°, dan logika konstruksi untuk merombak 5 bangunan Kota Bawah (`kbw_arena`, `kbw_blacksmith`, `kbw_carpenter`, `kbw_mine`, `kbw_warehouse`).

> **ATURAN WAJIB (AGENTS.md #10):** Gambar referensi dunia nyata di `real_refs/` HANYA dipakai sebagai acuan bentuk, proporsi, susunan fasad, dan logika konstruksi! **DILARANG** me-resize, memotong, menjiplak piksel langsung, atau menempelkan piksel foto referensi ke aset akhir. Seluruh piksel akhir WAJIB digambar manual di Aseprite Lua (`tools/art/buildings_50deg/build_kbw_village.lua`) memakai palet tajam & gaya pixel art 50° Village (`house_arka`, `house_cottage`, `industrial_row`).

---

## Prinsip Struktural Mutlak (Nol Bubungan Tanpa Sebab!)

1. **ZERO bubungan / gable / dormer / kotak ventilasi tambahan yang tidak berdasar:**
   - **Arena (`kbw_arena`):** Hapus kotak louver kayu di atas bubungan! Pakai **SATU atap pelana sabak biru-abu menerus yang tinggi, bersih, dan tidak terpotong** seperti `ref_real_arena.jpg` (proporsi atap ~42–48% tinggi bangunan, penuh sampai puncak kanvas, jangan gepeng 24 px!).
   - **Pandai Besi (`kbw_blacksmith`):** Pakai **SATU atap pelana terakota menerus yang bersih** tanpa kotak/dormer apa pun, ditembus **satu cerobong batu besar meruncing** lurus vertikal tepat di atas ruang tungku kiri yang pintunya terbuka lebar (`ref_real_blacksmith.jpg`).
   - **Bengkel Kayu (`kbw_carpenter`):** Pakai **SATU atap pelana terakota menerus tanpa dormer**; sisi kanan atap **meluncur mulus ke bawah menjadi kanopi terbuka (*lean-to lumber shed*)** bertiang kayu ek & siku lengkung untuk menaungi tumpukan papan, meja kerja, dan kuda-kuda gergaji (`ref_real_carpenter.jpg`) — perubahan garis atap di sini punya sebab fungsional 100% jelas!
   - **Mulut Tambang (`kbw_mine`):** Hapus tembok papan vertikal aneh di atas batu! Pakai **tebing batu berlumut alami** yang melengkung langsung di atas portal balok ek berat + **deretan balok bulat penahan kerikil (*round timber lagging*) yang miring masuk ke bawah bibir batu** (`ref_real_mine.jpg`).
   - **Gudang (`kbw_warehouse`):** **HAPUS bubungan segitiga runcing yang memotong tengah atap!** Pakai **SATU atap pelana sabak biru-abu menerus yang rata dan utuh dari kiri ke kanan** seperti `ref_real_warehouse.jpg`! Pintu loteng lantai 2 duduk rapi tepat di bawah tritisan atap utama, dengan **balok kerekan horizontal pendek + katrol besi & tali** menjulur bersih dari bawah tritisan atap (tidak perlu memotong atap dengan bubungan segitiga!).
2. **Proporsi 50° Ortogonal Asli (Jangan Gepeng / Jangan Sia-siakan Ruang Atas Kanvas):**
   - Bandingkan dengan `house_arka`, `house_cottage`, dan `industrial_row`: pada sudut kamera 50°, bidang miring atap depan memakan **~42–50% tinggi visual bangunan** (minimal 7–10 baris genteng/sabak yang jelas & bertekstur, bukan pita tipis 3–4 baris!). Manfaatkan tinggi kanvas penuh (`y` mulai dekat atas kanvas) agar bangunan Kota Bawah tampil gagah dan bervolume seimbang dengan `industrial_row` & Village!
3. **Pelataran & Prop Depan Realistis (Non-Rumah Tinggal):**
   - `PorchFloor`: pelataran batu potong (*flagstone*), undakan batu, atau kerikil tambang + rel besi.
   - `FrontRailing`: prop fungsional kiri-kanan sesuai masing-masing foto referensi dunia nyata, dengan jalur tengah (`stairs_gap_x`) tetap terbuka bersih untuk pintu / rel / bongkar-muat.

---

## Pemetaan 5 Referensi Dunia Nyata (`tools/art/buildings_50deg/real_refs/`)

### 1. Arena Tarung / Gelanggang (`kbw_arena`, `160×166`)
- **Gambar Referensi:** `tools/art/buildings_50deg/real_refs/ref_real_arena.jpg`
- **Acuan Dunia Nyata:** *Medieval Stone-and-Timber Guildhall / Fighting Hall* (York *Merchant Adventurers' Hall* / Nuremberg *Fechthaus*).
- **Struktur Wajib:**
  - **Atap (`Roof`):** Satu bidang atap pelana sabak biru-abu menerus dan tinggi (8–10 baris genteng sabak, tritisan kayu gelap kokoh, ZERO kotak louver / ZERO bubungan segitiga).
  - **Lantai 2 (`Body` atas):** Dinding setengah kayu (*half-timbered* krem Village + balok kayu ek silang/diagonal) sedikit menjorok (*jettying*) bertumpu pada konsol kayu, dengan 2 jendela berkisi simetris kiri-kanan dan lambang perisai-pedang arena di panel kayu tengah.
  - **Lantai 1 (`Body` bawah):** Dinding batu potong kokoh dengan **gerbang lengkung batu (*round stone archway*)** menjorok di tengah, pintu ganda kayu ek berpaku besi, diapit 2 pilar penopang batu (*stone piers*).
  - **Depan (`PorchFloor` & `FrontRailing`):** Undakan batu lebar (`PorchFloor`) + 2 dinding pipi batu pendek ber-**anglo api besi tempa** kiri-kanan (`FrontRailing`).

### 2. Pandai Besi (`kbw_blacksmith`, `168×168`)
- **Gambar Referensi:** `tools/art/buildings_50deg/real_refs/ref_real_blacksmith.jpg`
- **Acuan Dunia Nyata:** *Traditional Medieval European Blacksmith Smithy* (Finch Foundry Devon / German *Fachwerk Schmiede*).
- **Struktur Wajib:**
  - **Atap (`Roof`):** Satu bidang atap pelana genteng terakota hangat Village menerus dan tinggi (8–10 baris genteng), ditembus **cerobong batu besar agak meruncing** lurus vertikal tepat di atas tungku kiri (dengan flashing pangkal cerobong yang rapi menyatu ke genteng).
  - **Sisi Kiri (`Body` kiri):** **Teluk tungku terbuka lebar** berdinding batu dengan daun pintu kayu bengkel ganda terbuka keluar ke kiri & kanan, memperlihatkan **tungku api batu menyala & ububan (*bellows*)** di dalam bayangan ruang kerja.
  - **Sisi Kanan (`Body` kanan):** Pondasi/dinding bawah batu + dinding atas rangka kayu krem Village, jendela bengkel berdaun terbuka (terlihat perkakas besi gantung di dalam) + pintu papan kayu ek kanan.
  - **Depan (`PorchFloor` & `FrontRailing`):** Pelataran batu potong acak (*stone flagstones*, `PorchFloor`) + bak batu bara batu, tong air celup kayu, dan **paron besi di atas tunggul kayu ek** di kiri-kanan (`FrontRailing`).

### 3. Bengkel Kayu (`kbw_carpenter`, `156×136`)
- **Gambar Referensi:** `tools/art/buildings_50deg/real_refs/ref_real_carpenter.jpg`
- **Acuan Dunia Nyata:** *Medieval Timber-Framed Joiner & Wheelwright Workshop* (Weald & Downland Living Museum).
- **Struktur Wajib:**
  - **Atap (`Roof`):** Satu bidang atap pelana genteng terakota Village tanpa dormer, di mana **sepertiga kanan atap menerus mulus turun lebih rendah** menjadi atap kanopi terbuka (*cat-slide / lean-to lumber shed*)!
  - **Badan Kiri & Tengah (`Body`):** Rangka kayu ek gelap (dengan siku kayu melengkung/diagonal autentik) + plaster krem + pondasi batu rendah; jendela bengkel berkisi lebar di kiri + **pintu bengkel ganda kayu lebar** di tengah.
  - **Teluk Kanopi Kanan (`Body` kanan):** Ruang kerja terbuka bertiang kayu ek + siku penyangga, menaungi **tumpukan papan kayu kering & meja serut tukang kayu**.
  - **Depan (`PorchFloor` & `FrontRailing`):** Pelataran batu rata (`PorchFloor`), tumpukan papan kayu panjang di kiri & kuda-kuda gergaji (*sawhorse*) + roda gerobak kayu di kanan (`FrontRailing`).

### 4. Mulut Tambang (`kbw_mine`, `148×136`)
- **Gambar Referensi:** `tools/art/buildings_50deg/real_refs/ref_real_mine.jpg`
- **Acuan Dunia Nyata:** *Historic European Drift Mine Adit Portal* (Rammelsberg Harz / Welsh Slate & Ore Drift Mines).
- **Struktur Wajib:**
  - **Tebing & Penutup Atas (`Roof`):** Bongkahan **tebing batu abu-cokelat berlumut alami** yang melengkung kokoh di atas portal + **deretan balok kayu bulat (*round oak lagging logs*)** yang tersusun miring masuk rapi ke bawah bibir batu untuk menahan kerikil jatuh (ZERO atap genteng, ZERO pagar papan tegak!).
  - **Portal Terowongan (`Body`):** Rangka kayu ek masif (2 tiang vertikal tebal, balok ambang horizontal berat dengan pelat besi pengikat, siku diagonal sudut, serta **2–3 bingkai penyangga kayu mundur masuk ke dalam lorong gelap** sehingga terasa kedalaman gua tambang!), diapit dinding batu tebing & 2 lentera minyak gantung hangat.
  - **Lantai & Prop (`PorchFloor` & `FrontRailing`):** Pelataran kerikil & tanah batu dengan **rel lori besi di atas bantalan kayu (*wooden sleepers*)** keluar lurus dari mulut lorong (`PorchFloor`), peti kayu penuh bongkahan bijih di kiri & tumpukan balok penyangga bulat (*pit-props*) di kanan (`FrontRailing`).

### 5. Gudang (`kbw_warehouse`, `156×158`)
- **Gambar Referensi:** `tools/art/buildings_50deg/real_refs/ref_real_warehouse.jpg`
- **Acuan Dunia Nyata:** *Historic Medieval Stone-and-Timber Merchant Warehouse* (Dockside / Tithe Warehouse).
- **Struktur Wajib:**
  - **Atap (`Roof`):** **SATU bidang atap pelana sabak biru-abu menerus yang rata dan utuh dari kiri ke kanan** (8–10 baris sabak bertekstur, **ZERO bubungan segitiga / ZERO dormer memotong atap!**).
  - **Lantai 2 (`Body` atas):** Dinding setengah kayu ek & plaster krem Village sedikit menjorok, dengan **pintu loteng kargo ganda tepat di tengah** langsung di bawah tritisan atap utama, lengkap dengan **balok kerekan pendek (*hoist beam*) + roda katrol besi & tali menggantung** langsung dari bawah tritisan.
  - **Lantai 1 (`Body` bawah):** Dinding batu potong kokoh dengan **pintu kargo ganda lebar** sejajar vertikal tepat di bawah pintu loteng lantai 2, diapit 2 jendela gudang kecil berjeruji besi.
  - **Depan (`PorchFloor` & `FrontRailing`):** Pelataran batu muat rendah terbuka di tengah (`PorchFloor`), tumpukan peti kayu kargo di kiri & tong kayu + karung gandum di kanan (`FrontRailing`).
