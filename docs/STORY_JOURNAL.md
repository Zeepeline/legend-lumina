# Jurnal & Catatan Diskusi Cerita — Legenda Lumina

> Dokumen ini dikelola bersama antara pemilik proyek dan **Story Agent**.
> Berisi catatan ide, riset narasi, keputusan plot, rancangan bab baru, dan draf dialog sebelum diimplementasikan ke kode game Godot 4.7.2 (`godot/core/story_database.gd`, `godot/core/quest_database.gd`, `godot/systems/story/`, `godot/localization/lumina.csv`, dll).
>
> **Aturan Tetap:**
> - Ikuti prinsip 3 lapis tujuan (Immediate, Mid-term, Long-term) dari `docs/GAME_DESIGN.md`.
> - Jaga konsistensi dengan `docs/BENUA_LUMINA.md` dan `docs/DUNIA_FANTASI.md`.
> - **Jangan pernah membahas atau membocorkan rahasia akhir cerita kepada pemilik.**

---

## 11 Desember 2026 — Implementasi desa pertanian dan geografi benua

Pemilik memilih desa pertanian dari layout preview sebagai lokasi lumbung/sumur baru, lalu meminta desain benua terakhir ikut diterapkan. Implementasi memakai source geometri preview (pesisir, sungai tersambung, jalan, pintasan, relief relatif, landmark) dan streaming medan penghubung. WorldLayout memuat 18 wilayah, termasuk empat desa baru dan ibu kota kerajaan; lima distrik Kota Lumina tetap dipertahankan. Desa pertanian mengikuti sembilan bangunan dan tujuh ladang dari draf, dengan putih hanya pada dinding dan struktur kayu cokelat, serta sumur yang seluruh bentuknya ortografis 50°.

Ini persetujuan implementasi geografi/eksterior, bukan penguncian nama tokoh, lore, quest, level bahaya atau interior baru. Istana/mercusuar dan klaster lingkungan memakai aset tersedia; peternakan memakai bebek, air terjun/rak pengasapan khusus masih membutuhkan aset. Detail teknis, jalur generator, batas konten dan kompatibilitas save tercatat pada bagian Implementasi geografi di BENUA_LUMINA.md.

---

## [2026-12-11] Draf geografis: jarak wilayah dan landmark eksplorasi

**Status:** Draf untuk preview; belum menjadi tata letak gameplay atau penetapan lore.

Pemilik meminta satu benua berlaut dengan daratan tengah lapang, Hutan Dalam luas, tanpa pegunungan salju pada konsep, serta cadangan empat desa dan satu ibu kota baru. Iterasi terbaru merenggangkan pusat kawasan sekitar 1,65× sambil mempertahankan ukuran permukiman; lima distrik Kota Lumina tetap berdekatan. Peningkatan jarak memberi ruang untuk alam dan penemuan di sela perjalanan.

Usulan tujuan eksplorasi: satu reruntuhan kota kuno di pedalaman, menara runtuh di akses Hutan Dalam, lingkar batu di inti rimba, benteng terbengkalai di tepian rawa, mercusuar tua di tanjung timur, dan pohon raksasa di peralihan hutan–padang rumput. Semua mempunyai jalur samping. Labelnya deskriptif sementara, bukan nama resmi atau keputusan sejarah/faksi.

- Tujuan dekat: mengenali penanda dari jalur perjalanan dan mencapai lokasi tersebut.
- Tujuan menengah: menjelajahi kawasan beserta jalur sampingnya, dengan variasi alam/reruntuhan/permukiman.
- Kaitan jangka panjang, hadiah, tahapan misi, dan dialog: belum ditetapkan dalam tugas visual ini.
- Dampak lingkungan yang diusulkan: jarak perjalanan lebih lapang, sungai tetap menyatu dari danau sampai muara, jalan melintasi air pada jembatan. Tidak mengubah koordinat NPC, progres cerita, atau simpanan pemain.
- Tindak lanjut: nilai preview di `docs/previews/benua_lumina_concept.html`, periksa jarak perjalanan/elevasi pada tahap implementasi setelah bentuknya cocok. Peta Godot tetap menggunakan layout yang ada.

### [2026-12-11] Tambahan draf: isi perjalanan di antara landmark

Pemilik menyetujui eksplorasi visual pinggiran permukiman, tempat singgah, dan bentang alam khas agar benua luas tidak kosong. Preview kini mencadangkan 16 titik berkelompok: lima pinggiran permukiman (ladang/penggilingan, kebun/lumbung, rempah, ternak, kebun pesisir), tiga tempat singgah (penginapan jalan, kemah pemburu, pos kafilah), tiga penemuan lingkungan (gerobak rusak, makam tua, bekas perkemahan), tiga tujuan alam (air terjun kecil, tebing pandang, padang bunga), serta dua aktivitas wilayah (dermaga/pancing dan jejak satwa).

Titik tersebut memberi usulan kegiatan dan petunjuk lingkungan, bukan wajib menjadi pertarungan/peti. Area pertanian dekat permukiman, tempat singgah dekat koridor perjalanan, penemuan di jalur samping, dan ruang alam kosong tetap dipertahankan. Nama, komoditas, identitas makam, sejarah, dialog, misi, hadiah, ekonomi, jadwal kafilah, serta AI satwa belum ditetapkan atau diimplementasikan. Status tetap **draf preview**, tanpa perubahan gameplay/progres cerita.

### [2026-12-11] Tambahan draf: relief dan perkembangan risiko

Pemilik menyetujui preview relief medan serta tingkat bahaya. Draf menempatkan dataran tinggi/perbukitan rendah di utara dan hulu, cekungan di Danau Cermin, lembah pada sungai utama, lereng lokal selatan sebagai asal anak sungai yang mengalir ke utara, dan dataran rendah menuju rawa/muara. Pegunungan salju tetap tidak ditampilkan.

Lapisan risiko membedakan sekitar permukiman yang relatif aman, kawasan peralihan di jalur/rimba tepian, dan inti liar di Hutan Dalam, reruntuhan, serta rawa. Kantong aman cadangan desa/ibu kota bersifat bersyarat jika kelak dihuni; tidak menetapkan wilayah bebas bahaya mutlak, level musuh, spawn, atau penguncian progres. Kontur, batas risiko, jalan pintas, dan waktu perjalanan belum menjadi data gameplay. Tujuannya memberi alasan geografis serta perkembangan suasana untuk perjalanan dan penemuan; tidak mengunci konflik atau lore baru.

### [2026-12-11] Sasaran waktu jalan kaki dan jalan pintas

**Status: draf kalibrasi dunia baru.** Waktu di bawah memakai menit:detik nyata saat berjalan normal tanpa pertempuran, berhenti, atau eksplorasi. Dasarnya panjang kurva jaringan preview × asumsi 32 px dunia/unit konsep ÷ kecepatan jalan pemain 92 px/detik, dengan faktor medan 1,00–1,30 dan rentang ±15%. Ini bukan hasil ukur pada peta gameplay sekarang. Lari/stamina tidak dimodelkan, skala akhir masih perlu dikalibrasi.

| Perjalanan | Jalur utama | Setelah pintas terkait dibuka |
|---|---|---|
| Desa Lumina–Danau Cermin | 0:35–0:45 | Sama |
| Desa Lumina–Padang Angin | 0:50–1:10 | Sama |
| Desa Lumina–Desa baru 2 | 3:30–4:45 | 2:35–3:30 (S1) |
| Desa Lumina–Kota Lumina | 4:10–5:35 | Sama |
| Kota Lumina–Ibu kota kerajaan | 4:45–6:30 | Sama |
| Desa Lumina–Ibu kota kerajaan | 8:55–12:05 | 6:10–8:20 (S2) |
| Hutan Lumina–Lingkar Batu | 3:20–4:30 | 2:35–3:35 (S3) |
| Hutan Lumina–Rawa Senja | 3:10–4:20 | Sama |
| Ibu kota–Desa baru 3 | 1:35–2:10 | Sama |
| Rawa Senja–Desa baru 4 | 1:10–1:35 | Sama |

- **S1, Lintasan lembah:** Desa baru 2–jalur Padang Angin, melewati satu jembatan papan. Usulan pembukaan: perbaikan jembatan dari sisi Padang Angin. Risiko peralihan; menghindari putaran lewat danau.
- **S2, Celah tebing tua:** Padang Angin–reruntuhan–koridor ibu kota. Usulan pembukaan: temukan reruntuhan lewat jalur utama lalu buka akses dari dalam. Melewati lereng dan kawasan liar, memutari kepala anak sungai tanpa penyeberangan baru.
- **S3, Lintasan rimba:** Hutan Lumina–Lingkar Batu melalui inti rimba. Usulan pembukaan: temukan lingkar batu lewat setapak utama lalu buka jalan semak dari sisi dalam. Risiko rimba liar; memangkas putaran menara untuk kunjungan ulang.

Preview menghitung rute terpendek pada jaringan bersambung, dengan percabangan tepat di titik akses landmark dan persimpangan. Checkbox pintas hanya simulasi pada halaman; saat semua ditutup rute kembali sama dengan jalur utama. Tidak memasang sistem pembukaan, quest, syarat item, atau perubahan simpanan pemain. Tindak lanjut: uji rasa jarak setelah peta baru dibangun, baru tetapkan waktu final dan syarat akses.

### [2026-12-11] Identitas dan hubungan empat desa cadangan

**Status: draf fungsi permukiman.** Pemilik menyetujui pengembangan identitas empat desa. Nama geografis resmi belum ditetapkan; ukuran dan lokasinya pada konsep tetap, tidak menjadi scene atau konten ekonomi gameplay.

| Cadangan desa | Fungsi & hasil | Kebutuhan dari luar | Ciri lingkungan |
|---|---|---|---|
| Desa 1, dataran barat | Pertanian: biji-bijian, sayur, tepung | Alat besi, kain, hasil laut | Lahan pangan, lumbung, penggilingan, sumur/saluran kebun |
| Desa 2, dataran tengah | Rempah/obat: herba kering, rempah, ramuan sederhana | Pangan, botol, perkakas | Kebun berundak kecil, rak pengering, rumah peramu |
| Desa 3, dataran timur | Peternakan: susu, wol, ternak angkut | Pakan cadangan, garam, alat besi | Padang berpagar renggang, kandang, gudang pakan |
| Desa 4, pesisir | Perikanan: ikan segar/asap, hasil pesisir | Kayu perahu, kain jala, pangan | Tambatan, rak pengasapan, gudang jala |

Usulan hubungan dagang: pangan Desa 1 mengalir ke pasar/permukiman lain; bahan Desa 2 mendukung peramu/tempat singgah; hasil Desa 3 melewati koridor ibu kota; ikan olahan Desa 4 mengikuti jalan darat melalui rawa. Sorotan preview hanya akses ke Pasar Kota Lumina, bukan simulasi pedagang/stok. Desa 4 memperbarui draf kebun pesisir sebelumnya menjadi tambatan/pengasapan pada titik isi perjalanan nomor 5.

Tujuan dekat pemain: menemui warga, membeli bahan khas, atau membantu pekerjaan lokal. Tujuan menengah: menyiapkan perjalanan dan mengenali hubungan kebutuhan antardesa. Kaitan jangka panjang/konflik cerita belum ditetapkan. Ritme pagi–siang–sore, kegiatan panen/perawatan kebun/penggembalaan/perbaikan jala, serta alasan kembali masih usulan; jadwal NPC, harga, resep, hadiah, misi, dialog, dan nama resmi belum dikunci. Tindak lanjut: tinjau keunikan fungsi sebelum menggambar bangunan atau mengimplementasikan ekonomi/AI.

### [2026-12-11] Draf layout detail Desa 1: pertanian

Pemilik menyetujui langkah membuat satu layout desa sebagai patokan skala. Desa pertanian barat dipilih untuk preview `docs/previews/desa_pertanian_layout.html`; data koordinat pendamping di `desa_pertanian_layout.json`. Setelah koreksi pemilik, model rumah WAJIB mengikuti scene yang dipakai `godot/maps/village.tscn`: `layered_house_cottage` 200×235 px dan `layered_house_arka` 294×277 px, termasuk versi cermin. Keempat lapisan porch/body/railing/roof disusun menurut offset scene, bukan memakai `sp_house_thatch` atau `sp_house_brown_cottage` lama. Kanvas diperlebar menjadi 1792×1536 px agar ukuran PNG asli tetap dipakai; acuan grid 16 px, dengan enam rumah, sumur di tepi pelataran asimetris, penggilingan, dan lumbung khusus. Utilitas yang sebelumnya belum seragam kini mempunyai prototipe empat lapisan mengikuti format village.tscn: PorchFloor, Body, FrontRailing, dan Roof. Lumbung berpintu ganda memakai material cottage; sumur memperoleh alas batu lebih lebar; penggilingan diselaraskan paletnya sambil mempertahankan siluet menara dan rotor terpisah. Sumber suntingan Aseprite dan manifest berada di docs/previews/village_utilities_v2/, PNG runtime di godot/assets/art/buildings/prototypes/village_utilities_v2/, serta tiga scene di godot/maps/buildings/prototypes/village_utility_*.tscn. Preview menyediakan perbandingan sebelum/sesudah dan transparansi atap 32%; prototipe belum dipasang ke peta gameplay. Posisi lumbung di draf digeser ke (1610,1160) agar bangunan besar tidak menimpa rumah F; akses muat diarahkan ulang. Koreksi pemilik berikutnya: yang harus sama adalah gaya visual, bukan bentuk atap cottage. Atap lumbung digambar ulang menjadi atap patah dengan muka loteng kayu dan ventilasi; sumur memakai kanopi empat bidang, sedangkan siluet atap menara penggilingan dipertahankan. Pemilik menetapkan acuan kamera ortografis 50°; geometri atap baru dihitung dengan elevasi 50° dari horizontal (proyeksi kedalaman sin50 dan tinggi cos50), tanpa pengecilan perspektif. Ini revisi sprite prototipe, bukan perubahan Camera2D atau rekonstruksi 3D badan lama. Snapshot sebelum koreksi disimpan di before_roof_revision/ untuk perbandingan ukuran yang sama. Pemilik kemudian meminta genteng tidak terlalu rapat: pola atap lumbung diperbesar dari 10×9 menjadi 18×14 unit bidang atap, kanopi sumur dari 9×8 menjadi 15×13; sambungan dibuat lebih lembut. Geometri atap, elevasi ortografis 50°, dan badan dipertahankan. Preview membandingkan snapshot before_tile_spacing/ dengan versi baru. Pemilik meminta kayu diseragamkan dengan warna dinding: muka loteng dan rangka/lis atap lumbung kini memakai ramp dinding bawah (#70462e, #9d5532, #b28a6b, bayangan #360501). Tiang/balok sumur mengikuti ramp yang sama, dengan masker area kayu; warna genteng dan geometri dipertahankan. Snapshot before_wood_palette/ menjadi pembanding di preview. Varian putih gading hangat dibuat terpisah atas permintaan pemilik di docs/previews/village_utilities_v2/ivory/ (Aseprite, PNG komposit dan empat lapisan). Preview docs/previews/village_ivory_wood.html membandingkan lumbung dan sumur cokelat dengan usulan putih; bayangan krem kecokelatan mempertahankan papan/balok. Warna genteng, batu/air/tali sumur, geometri dan acuan 50° dipertahankan. Varian cokelat dan resource/peta gameplay tidak diganti. Koreksi pemilik: putih hanya untuk bidang dinding seperti rumah village, bukan seluruh struktur. Varian house_style/ mempertahankan pintu/kusen/balok/railing/tangga cokelat dan bidang infill lumbung putih. Pemilik juga menilai badan sumur belum sesuai 50°: seluruh sumur kini dibentuk ulang dengan satu proyeksi ortografis elevasi 50° dari horizontal, orientasi 30°; bibir melingkar menggunakan rasio minor/mayor sin(50°), tiang dan atap memakai koordinat yang sama. Sumur memakai material batu dan kayu cokelat, tanpa putih menyeluruh. Sumber empat lapisan dan PNG berada di house_style/, dengan preview village_house_style_revision.html. Masih varian review, tidak mengganti peta/resource gameplay.

Rumah mengikuti jalan berkelok, memiliki halaman depan dan beberapa kebun samping. Jalan lingkungan selatan dipakai bersama, bukan lingkaran terpisah untuk setiap rumah. Tiga ladang pangan, satu lahan sayur utama, dan tiga kebun keluarga berada di pinggiran; penggilingan dekat ladang, lumbung dan halaman muat dekat akses jalan pasar. Jalur angkut diusulkan ladang → penggilingan → lumbung → jalan pasar. Sumur tidak menutup poros jalan; akses pintu keluar ke halaman sebelum menyambung jalan.

Bangunan/vegetasi menggunakan PNG internal ukuran sumber sebagai acuan, sedangkan ground, jalur, pagar, dan patokan manusia 32 px adalah diagram. Tidak membuat aset bitmap baru, NPC, interior, collider atau scene desa. Rutinitas dan nama warga belum ditetapkan. Status **draf layout**, bukan tampilan gameplay atau layout yang sudah lolos navigasi engine; tindak lanjut adalah menilai kepadatan, akses halaman, dan proporsi sebelum implementasi peta.

Penyesuaian model rumah juga mengubah anchor jalan ke celah tangga dari scene sumber. Rumah D memakai cottage dan digeser agar atap tidak menimpa jalan utama; rumah F dan koridor timurnya direnggangkan, serta kebun samping dan tumpukan kayu dipindahkan dari footprint rumah yang kini lebih besar. Ini koreksi preview, tidak mengganti bangunan di peta gameplay.

## Ringkasan Status Cerita Saat Ini (Baseline)

- **Status Narasi**: **PROLOG – BAB 5 TERINTEGRASI PENUH DI GODOT 4.7.2**
  - Seluruh alur awal (*Survival* terdampar di Sungai Senja + kehidupan membumi di Desa Lumina + serbuan Bandit Penjarah + sumpah di makam Mila) telah dirangkai secara logis dan kanonik dengan misteri Benua Lumina (`docs/BENUA_LUMINA.md`, `docs/GAME_DESIGN.md`, `docs/DUNIA_FANTASI.md`): kristal sebagai paku segel, Gua Batu, Morgath di Rawa Senja, Naga Es Kryos di Puncak Beku, investigasi tanpa bos di Kuil Penjaga Cahaya & Danau Cermin, pilihan pemain saat menghadapi Tetua Bram, hingga perjalanan ke Kota Lumina dan Arsip Akademi Cahaya.
  - Mode **Eksplorasi Bebas (`story_stage == 0`)** tetap dipertahankan sebagai awal default agar pemain bebas berkeliling atau memulai Prolog kapan saja lewat **Pak Teguh** (Sungai Senja) maupun tombol **Mulai Cerita (Prolog)** di Menu Jeda.
  - **Sumber data tunggal & 3 Lapis Tujuan**: `godot/core/story_database.gd` (`StoryDatabase`) + `godot/systems/story/story_manager.gd` (`StoryManager`), terhubung ke HUD, Jurnal (3 Lapis Tujuan + 11 Catatan Lore), Peta Benua, Papan Pengumuman, dan dialog reaksi NPC.
  - **Pengujian otomatis headless**: `godot/tests/test_story_and_lore.gd` dan section 17 di `godot/tests/run_tests.gd`.

---

## Log Diskusi & Keputusan Cerita

### [2026-12-14] Penguncian Identitas Game: "Action-RPG Souls-lite + Rumah Cozy" (Prolog 2 Menit Action-First)
- **Keputusan Pemilik:** Tulang punggung *Legenda Lumina* adalah **Action-RPG Souls-lite** dengan **Rumah Cozy (Farming & Building)** sebagai markas pemulihan & sumber *Rested Buff* / bekal, serta **RPG Role** fungsional untuk karakter.
- **Prolog 2 Menit Action-First:** Arka bangun di tepi sungai langsung pegang kontrol (< 5 detik, tanpa tembok teks), ambil ranting & beri, langsung uji tempur, lalu menolong penjaga/warga yang dicegat 2 slime di depan Gerbang Selatan Desa Lumina sebelum masuk desa secara mulus.
- **Keterkaitan Cozy Building → Combat:** Dekorasi & fasilitas rumah Arka menambah **Level Kenyamanan (*Comfort*)** yang memicu **Rested Buff** (bonus regen stamina, HP maks, serangan, durasi panjang) saat tidur di ranjang rumah.

### [2026-12-14] Standar Dialog Natural & Alur Adegan Organik (Prolog + Bab 1A Hari 1)
- **Status**: Diimplementasikan di `godot/systems/player/states/player_locked.gd`, `godot/systems/story/story_manager.gd`, dan `godot/systems/story/logging_day.gd`.
- **Masalah sebelumnya**: Teks terasa kaku (bahasa tulis/eksposisi, narator menjelaskan visual, onomatope teks seperti `*BYUR...*`, `*SRUP... NYAM!*`, `*KLOTAK.*`, `*KRUYUK...*`, tutorial kontrol di mulut NPC) dan adegan terasa terlalu *scripted* (bar hitam sinematik di obrolan biasa + reset pose `idle` patah-patah di tiap pergantian baris).
- **Standar baru**:
  - Dialog lisan, pendek, dan berkarakter (Arka irit kata/sungkan, Bu Rina hangat & ceplas-ceplos, Penebang santai, Tetua Bram singkat & tegas).
  - Hapus teks onomatope kaku; ganti dengan SFX & *speech bubble* di atas kepala (`StoryManager.show_speech_bubble` memakai `NpcChatBubble`).
  - Bar hitam sinematik (`begin_cutscene`) hanya untuk momen berbobot (bangun di sungai, gerbang desa, pulang gerobak, penyerahan gubuk oleh Tetua Bram); obrolan kedai & tepi hutan berjalan ringan tanpa bar hitam.
  - `PlayerLockedState` mendukung `keep_anim` sehingga pergantian baris dialog tidak memutus pose/gestur Arka ke `idle`.
  - **Paket Lively Dialogue (`DialogueBox` + `StoryManager`)**: kotak dialog nyambung tanpa kedip antar pembicara (`begin_dialogue_chain`/`end_dialogue_chain` + *portrait bounce*), `RichTextLabel` BBCode hidup (`[shake]`, `[wave]`, `[color]`), tombol/pintasan Skip cepat (`[Tab]` / `[Esc]` / klik `Lewati`), micro-acting (`actor_hop`, `actor_emote`, `camera_focus_zoom`), serta pilihan respon cepat Arka di Gerbang Desa (`honest` / `passing` / `silent`).

### [2026-12-10] Hari 1: Dari Kedai Langsung Menebang Kayu (disetujui pemilik)
- **Status**: Diimplementasikan di `godot/systems/story/logging_day.gd` (`LoggingDay`), uji `godot/tests/test_story_day1_wood.gd`.
- **Alur**: makan di kedai → MC mendengar kayu tungku hampir habis dan **menawarkan diri** → kapak dari Bu Rina → menebang bersama Penduduk Desa → gerobak didorong pulang ke kedai → Bu Rina menyuruh menemui Tetua Bram → gubuk kosong dan baju bersih sebagai balasan, bukan upah.
- **Dihapus**: 3 ikat kayu yang tergeletak di desa, perintah "tidak ada yang gratis" dari Tetua Bram, dan firasat bekas golok saat menebang (menggantikan poin *Foreshadowing* di catatan 2026-12-07).
- **Peta**: `SlaverF1` dan `ArcherF1` dipindah ke selatan, jauh dari area tebang.
- **Cara kerja**: satu adegan per satu adegan; adegan berikutnya menunggu persetujuan pemilik.
- **[2026-12-14] Animasi**: penebang memakai klip `kerja_tebang` (bukan pose cangkul); di kedai Arka memainkan `kerja2_makan` saat makan, `kerja2_bawa` bila membantu mengangkat peti, dan `harian_regang` bila memilih istirahat.
- **[2026-12-14] Bayar sup**: sesudah makan Arka menyerahkan seluruh recehnya ke Bu Rina (emas jadi 0); kekurangannya dibayar dengan menebang kayu (keputusan pemilik).

### [2026-12-07] Rancangan Interaksi Tavern (Kedai Daun Emas) & Sub-Misi Bantu Tebang Pohon (Tepi Utara Hutan Lumina)
- **Status**: Disepakati — Siap Implementasi
- **Ringkasan Narasi & 3 Lapis Tujuan**:
  - **Immediate**: Selesai makan hangat di Kedai Daun Emas (`inn.tscn`), MC pergi ke *clearing* penebangan di tepi utara Hutan Lumina (`forest.tscn`) untuk membantu **Penduduk Desa** menebang pohon memakai `wood_axe` dan menyetorkan gelondongan kayu ke gerobak/tumpukan kayu.
  - **Mid-term**: Mendapat upah kerja jujur, stok kayu bakar untuk tungku Tavern, serta kayu untuk menambal atap/dinding gubuk kosong (`HouseArka`) dan rekomendasi baik warga agar **Tetua Bram** mengizinkan MC tinggal.
  - **Long-term (*Foreshadowing* Halus)**: Saat menebang di tepi hutan, MC dan NPC sama-sama melihat kejanggalan (bekas bacokan golok berat / burung hutan mendadak hening) sebagai benih ancaman **Bandit Hutan** tanpa *info-dump*.
- **Interaksi di Dalam Tavern (`inn.tscn` — Kedai Daun Emas)**:
  1. **Konter Bar**: Menu 3 pilihan ringan (Sup Jamur Hangat, Teh/Sari Gandum buff stamina ringan, Roti Bekal) + opsi *"Ada kabar apa hari ini?"* (rumor berubah mengikuti hari, cuaca, & bab).
  2. **Kursi Duduk & Menguping Gosip**: Kursi/bangku panjang yang bisa diduduki (`SeatInteractable`); balon obrolan tamu berubah sesuai progres (Hari 1 waspada orang asing → Hari 2–3 keluhan kurir/pedagang soal bandit jalur selatan + mampirnya Pemburu Raka → pasca Bab 1B/1C suasana berduka + bangku kosong untuk Mila → Bab 2–5 rumor dunia luar tanpa memuja MC).
  3. **Papan Tempelan, Peta Dinding, Buku Tamu, & Perapian**: Selebaran warga/peringatan bandit, catatan lama hulu Sungai Senja di Buku Tamu, serta kehangatan perapian saat hujan/malam.
  4. **Kerja Serabutan / Mini-Interaksi (Opsional)**: Bantu kayu tungku dapur atau permainan receh malam hari.
- **Lokasi & Siklus Sub-Misi Bantu Tebang Pohon (`forest.tscn` Utara)**:
  - **Lokasi**: *Clearing* penebangan di **tepi utara Hutan Lumina (`forest.tscn`)**, tepat beberapa langkah di selatan gerbang Desa Lumina (zona aman penuh pepohonan rimbun dari 53+ `sprout_tree`, menjaga `village.tscn` tidak gundul).
  - **Properti Lokasi**: 6–8 pohon `choppable = true`, 1 **Gerobak Kayu / Tumpukan Log** (visual progres: kosong → setengah → penuh), 1 talenan kapak, dan **NPC Penduduk Desa** yang bekerja bersama di lokasi.
  - **Siklus Pohon (*Renewable*)**: Pohon tumbang → tunggul (`STUMP_SHEET`) → menjatuhkan gelondongan `wood` (+ peluang kecil buah liar/jamur kayu) → tumbuh kembali setelah beberapa hari *in-game* (`chop_regrow_seconds` / `regrow_tree`) sebagai spot *farming* kayu berkelanjutan.
  - **Dampak Visual & Kegunaan Kayu**:
    1. Disetor langsung ke gerobak NPC di lokasi (tumpukan kayu naik visualnya).
    2. **Stok Tungku Tavern**: Muncul tumpukan kayu bakar rapi di dekat Tavern / dapur.
    3. **Tambal Gubuk Kosong (`HouseArka`)**: Kayu dipakai membenahi atap/papan gubuk tempat tinggal MC.
    4. **Loop Jangka Panjang**: Kayu ekstra berguna untuk **kerajinan (`craft`) / tempa** atau **dijual receh** ke pedagang/bengkel.
- **Checklist Teknis Implementasi**:
  - [x] Siapkan *clearing* penebangan & properti gerobak/talenan di tepi utara `godot/maps/forest.tscn` (pastikan musuh `SlaverF1` aman jaraknya dari zona tebang awal).
  - [x] Sambungkan alur setelah beat makan `inn.tscn` → bantu NPC tebang pohon di tepi utara `forest.tscn` → setor ke gerobak → efek stok kayu Tavern & jembatan ke Tetua Bram di `story_manager.gd` & `story_database.gd`.
  - [x] Sinkronkan interaksi dialog/rumor/papan tempelan `inn.tscn` setelah tata letak interior dari agent `inn.tscn` rampung.

### [2026-12-07] Penyelarasan Identitas MC: Penyintas Hanyut, Tanpa Tanda Khusus, & Anti-Hero-Trope
- **Status**: Disepakati & Tuntas Diterapkan (dikunci 2026-12-16)
- **Akar Masalah (Feedback Pemilik)**:
  - MC terasa datang seakan-akan langsung menjadi "pahlawan (*hero* / *chosen one*)" dan terlalu dominan sebagai *one-man army*.
  - Draf lama awal proyek terasa terlalu melodramatis; pemilik menginginkan pembukaan yang lebih bersih, natural, dan membumi.
- **4 Pilar Keputusan Kanon Aktif**:
  1. **Premis Prolog — Hanyut & Lupa Ingatan Saja**:
     - MC terdampar hanyut di Sungai Senja dalam keadaan lupa ingatan dan berpakaian lusuh/basah terseret arus (tanpa bekas rantai, tanpa status tawanan).
     - Pakaian awal adalah pakaian lusuh/basah biasa.
     - Sikap waspada warga Desa Lumina di Hari 1 bersumber dari kehati-hatian wajar terhadap orang asing tanpa asal-usul yang tiba-tiba muncul.
  2. **Musuh Bab 1 — Bandit Penjarah Hutan Biasa**:
     - Seluruh antagonis awal diselaraskan menjadi **Bandit Pengintai**, **Bandit Penjarah**, dan **Kapten Bandit** yang menjarah lumbung/desa dan menyandera warga untuk tebusan serta menjarah serpihan kristal tambang tua.
     - Konflik mereka murni ancaman lokal yang kebetulan terjadi saat MC tinggal di desa — bukan urusan masa lalu MC.
  3. **Tanpa Tanda Fisik Khusus (*No Chosen-One Mark*)**:
     - Tidak ada tanda ajaib di tubuh atau pergelangan tangan MC; satu-satunya petunjuk fisik adalah **kepingan lencana kuningan kusam (bandul Ordo)** yang ikut hanyut.
     - Keterlibatan MC pada misteri kristal/reruntuhan lahir dari rasa ingin tahu, kebutuhan bertahan hidup, petunjuk fisik/catatan nyata, dan kerja sama dengan warga.
  4. **Posisi MC — Orang Biasa & Penyintas (Bukan *One-Man Army* / Pahlawan)**:
     - Motivasi MC bersifat personal dan membumi (bertahan hidup, mencari tahu jati diri, membalas kebaikan warga), bukan misi suci menyelamatkan dunia sendirian.
     - Dalam konflik berbahaya (serbuan malam, pelacakan markas bandit, hingga ancaman besar di bab lanjut), MC selalu bekerja sama dengan tokoh lain (Penjaga Desa, Pemburu Raka, warga, dll.).
     - Dialog NPC, Jurnal 3 Lapis, quest sampingan, dan papan pengumuman tidak memuja MC secara berlebihan.
- **Tindak Lanjut (Tahap Audit Story)**:
  - [x] Audit menyeluruh lintas file (`story_manager.gd`, `story_database.gd`, `quest_database.gd`, `lumina.csv`, `data/dialogues/`, serta `BENUA_LUMINA.md`) tuntas pada 2026-12-16 lewat Mega-Swarm Penyatuan Kanon.
  - [x] Disetujui pemilik sebagai `MASTER_STORY_CANON_CONTRACT` 2026-12-16.

### [2026-12-06] Perombakan Pacing Bab 1A (3 Hari Nyata di Desa) & Kurva Kepercayaan Ganda (Bab 1A–1D)
- **Status**: Disepakati & Diimplementasikan ke Godot
- **File Kode**: `godot/core/story_database.gd`, `godot/systems/story/story_manager.gd`, `godot/systems/world/readable_prop.gd`, `godot/ui/hud.gd`, `godot/ui/journal_menu.gd`, `godot/ui/world_map.gd`, `godot/tests/test_story_and_lore.gd`
- **Akar Masalah yang Diperbaiki (Feedback Pemilik)**:
  - Sebelumnya MC tiba di Desa Lumina, pungut 3 kayu bakar, ketemu Mila 1 kali, lalu langsung diserbu Bandit Penjarah & Mila tewas di malam pertama (< 2 menit di desa).
  - Warga desa & Tetua Bram terlalu cepat memercayai orang asing seolah langsung jadi orang kepercayaan desa.
- **Struktur 3 Hari Nyata Bab 1A (Stage 3–6 dengan `ch1a_day = 1..3`, kompatibel mundur 100% dengan `story_stage 0..18`)**:
  1. **Hari 1 — "Orang Asing di Gerbang Desa" (`stage 3 → 4 → 5`, `ch1a_day = 1`)**:
     - Warga (Penjaga Desa, Pak Darto, Pak Besi) bersikap dingin/waspada terhadap pendatang tak dikenal. Tetua Bram tegas memberi izin berteduh bersyarat 3 ikat kayu bakar.
     - Setelah 3 kayu diserahkan, Bram hanya mengakui MC mau kerja keras dan memberi baju bersih, lalu menyuruh beristirahat tanpa langsung akrab.
     - **Momen Mila #1 (Sapaan Malu-Malu)**: Mila yang polos & penasaran menyapa singkat dari dekat sumur, memberi sisa roti hangat, lalu pamit cepat sebelum dicari Ibu Lina.
     - **Malam Hari 1 TENANG**: Istirahat di lentera gubuk memajukan hari (`world_day += 1`, pagi cerah `07:30`) tanpa serbuan.
  2. **Hari 2 — "Ronda Pinggir Desa, Latihan Tempur & Firasat Bandit" (`stage 5`, `ch1a_day = 2`)**:
     - **Penjaga Desa (`npc_guard_name`)** di gerbang selatan masih skeptis tapi butuh tenaga ekstra karena suara aneh di perbatasan selatan. Ia menguji kemampuan tempur dasar MC pada **Boneka Latihan (`Ch1APracticePost`)** lalu meminta mengecek 2 jejak mencurigakan di pinggir selatan desa (**Bekas Sepatu Bot Berat** & **Puntung Obor Asing**).
     - **Firasat Halus (*Foreshadowing*) + Pemburu Raka**: Usai kedua jejak dicek, **Pemburu Raka** muncul mengonfirmasi jejak serupa di jalur hutan selatan (`+15 G`, `+1 Ramuan`, `+20 EXP`).
     - **Momen Mila #2 (Sore Hari 2 — Cerita Pita Merah)**: Mila menunggu dekat sumur, bercerita tentang **pita merah peninggalan ibunya** sebagai tanda berani, dan mengajak MC berjanji pergi ke tepi sungai besok.
     - **Malam Hari 2 TENANG**: Pemain bebas menjelajahi desa dulu (reaksi warga mulai melunak), lalu beristirahat menuju pagi Hari ke-3 (`world_day += 1`, `08:00`, `stage = 6`, `ch1a_day = 3`).
  3. **Hari 3 — "Mulai Diterima Warga" → Sore Hangat → Malam Badai (`stage 6 → 7`, `ch1a_day = 3`)**:
     - **Tetua Bram** menyampaikan permintaan maaf atas sikap ketusnya di Hari 1 dan menerima MC sebagai bagian keseharian desa ("anggap gubuk itu tempat tinggalmu" — sekadar diterima sebagai tetangga).
     - **Momen Mila #3 (Sore Hari 3)**: Mila ceria membawakan roti hangat perayaan, mengucapkan *"rasanya aku beneran punya kakak di desa sekarang"*, dan mengingatkan janji besok pagi ke sungai sebelum langit sore mendung.
     - **Malam Hari 3 (Bab 1B — Stage 7)**: Baru di malam hari ketiga hujan badai turun dan Bandit Penjarah menyerbu, membuat pengorbanan Mila & ikatan pita merah di Bab 1C jauh lebih menyayat hati.
- **Kurva Kepercayaan Ganda (Bab 1D → Bab 2)**:
  - **Stage 9 (Awal Bab 1D)**: Tetua Bram & desa awalnya **ragu/melarang** MC mengejar sendirian ke hutan; Pemburu Raka menghormati tekad MC dan membantu melacak bersama Sambo.
  - **Stage 11 → 12 (Akhir Bab 1D)**: BARU setelah MC pulang membawa warga desa yang selamat dari markas Kapten Bandit bersama Raka, Tetua Bram mengakui salah menilai. MC menunjukkan **Surat Kontrak Upeti** & kecocokan segel **lencana kuningan Ordo** sebagai alasan menyelidiki Gua Batu di Bab 2.

### [2026-12-05] Perombakan Dialog Bab 1 (1A–1D) & Panduan Visual Gubuk + Kayu Bakar
- **Status**: Disepakati & Diimplementasikan ke Godot
- **File Kode**: `godot/systems/story/story_manager.gd`, `godot/core/story_database.gd`, `godot/tests/test_story_and_lore.gd`
- **Ringkasan Perombakan Narasi Bab 1**:
  - Seluruh dialog Bab 1A (Tetua Bram & Mila), Bab 1B (Serbuan Malam Badai & aftermath), Bab 1C (Pemakaman Mila & 4 variasi ziarah), dan Bab 1D (Pemburu Raka, 2 jejak hutan, Sambo, Kapten Bandit, Kontrak Upeti, & laporan ke Tetua Bram) diubah ke gaya santai, membumi, & emosional tanpa bahasa klise/baku.
  - Perbaikan 5 bug POV orang pertama MC, serta penambahan potret & speaker langsung untuk `Mila` (`villager_petite_v7`), `Bandit Penjarah` (`bandit_melee_v7`), dan `Kapten Bandit` (`bandit2_v7`).
  - Jurnal 3 Lapis (Stage 3–11) dan reaksi NPC Bab 1 (Lina, Bram, Raka, Sambo) di `story_database.gd` diselaraskan pakai `"kamu"`.
- **Peningkatan UX & Storytelling Visual Bab 1A (Permintaan Pemilik)**:
  1. **Highlight Gubuk Kosong (`HouseArka`)**: Kamera geser halus ke `HouseArka` saat Bram menyebut gubuk kosong, menampilkan 4 siku piksel emas, panah pantul, & label `"Gubuk Kosong"`.
  2. **Intip Bentuk & Kompas 3 Ikat Kayu Bakar**: 3 ikat kayu bakar piksel khusus bertali rami (`20×13` 1:1) langsung di-spawn dalam cutscene dengan panah kompas emas otomatis menuju kayu terdekat (`0/3 -> 1/3 -> 2/3`) lalu ke **Tetua Bram** saat `3/3`.
  3. **Panduan Lanjutan Stage 5–6**: Kamera intip + panah kompas emas mengarahkan pemain ke **Mila** di dekat sumur (Stage 5) lalu sorot `"Gubukmu"` + panah ke titik istirahat depan gubuk (Stage 6).

### [2026-12-05] Perombakan Gaya Dialog Prolog (Santai, Manusiawi, & Konsisten POV)
- **Status**: Disepakati & Diimplementasikan ke Godot
- **File Kode**: `godot/systems/story/story_manager.gd`, `godot/core/story_database.gd`
- **Ringkasan Keputusan Gaya Bahasa**:
  - Pemilik menyetujui pergeseran gaya dialog dari bahasa baku/sastra (*"kau"*, *"pakaianmu koyak"*) ke gaya **santai, membumi, dan terasa hidup** (sapaan konsisten `"kamu"` / `"aku"`, kalimat pendek dan natural).
- **Perbaikan Spesifik Prolog (Stage 0 → 2)**:
  1. **Tawaran Pak Teguh**: Lebih ngobrol alami tanpa terasa seperti buku manual.
  2. **Bangun di Sungai Senja & Cuci Muka di Sembarang Tepi Sungai**: Memisahkan narasi batin dari petunjuk tombol `[E]`, menonjolkan rasa dingin dan pusing secara membumi, plus `RiverbankWashSpot` dinamis.
  3. **Bandit Pengintai Berdialog**: Dilengkapi potret `bandit_melee_v7` agar musuh tutorial langsung punya tensi cerita.
  4. **Perbaikan Bug POV MC**: Menyelaraskan sudut pandang orang pertama (`"aku"`) pada monolog Arka.
  5. **Jurnal 3 Lapis (Stage 1–2)**: Diselaraskan ke sapaan `"kamu"` yang hangat dan tidak kaku.

### [2026-12-04] Penyatuan Kanon Prolog–Bab 5, Jurnal 3 Lapis, & Pengujian Headless
- **Status**: SELESAI DIIMPLEMENTASIKAN & TERUJI HEADLESS
- **File Kode**: `godot/core/story_database.gd`, `godot/systems/story/story_manager.gd`, `godot/autoload/game_state.gd`, `godot/autoload/audio_manager.gd`, `godot/ui/hud.gd`, `godot/ui/journal_menu.gd`, `godot/ui/world_map.gd`, `godot/ui/world_map_canvas.gd`, `godot/ui/pause_menu.gd`, `godot/systems/npc/npc.gd`, `godot/systems/world/readable_prop.gd`, `godot/localization/lumina.csv`, `godot/tests/test_story_and_lore.gd`, `godot/tests/run_tests.gd`.
- **Penjembatanan Lore Tanpa Kontradiksi (0 Tokoh/Lokasi Karangan Baru)**:
  1. **Asal-usul MC & Lencana Kuningan Ordo**: Enam belas tahun silam, **Selene** (Penjaga Cahaya terakhir) menyegel ulang *"Yang Tertidur di Bawah Akar"* di bawah Desa Lumina lalu menghilang. Rombongan yang membawa anak kecil beserta **kepingan lencana kuningan Ordo** tercerai-berai; saat terdampar amnesia di Sungai Senja lalu tiba di Desa Lumina, Arka hanyalah pemuda biasa yang membawa kepingan lencana kusam tersebut.
  2. **Skala Konflik Bertumbuh (Lokal → Benua)**: Serbuan Bandit Penjarah di malam badai (Bab 1B) dan pemakaman Mila (Bab 1C) dimulai sebagai tragedi lokal yang membumi. Di tenda **Kapten Bandit** di Hutan Dalam (Bab 1D), ditemukan **Surat Kontrak Upeti** penjarahan **serpihan kristal** — menautkan ancaman lokal langsung ke rantai ekonomi kristal dan melemahnya paku segel benua.
- **Peta Tahapan Cerita (`story_stage` 0–18) & Pacing**:
  - **Stage 0**: Eksplorasi Bebas (dapat memulai Prolog via Pak Teguh atau Menu Jeda).
  - **Stage 1–2 (Prolog — *Survival*)**: Terdampar di Sungai Senja → Mata Air Refleksi (penamaan) → buah liar, dahan kayu, ancaman tepi sungai → ke Desa Lumina lewat Hutan Lumina.
  - **Stage 3–6 (Bab 1A — *Slice-of-Life*)**: Bertemu Tetua Bram → 3 ikat kayu bakar → pakaian desa (`mc2`) → bertemu Mila (menerima **Roti Hangat** `bread_mila`) → istirahat di depan rumah.
  - **Stage 7 (Bab 1B — *Crisis Combat*)**: Malam badai hujan deras, serbuan Bandit Penjarah, kematian Mila, lawan Bandit → rebut **Pedang Besi** (`iron_sword`).
  - **Stage 8 (Bab 1C — *Emotional / Non-Combat*)**: Pemakaman Mila di bawah pohon rindang timur laut desa & sumpah pita merah keberanian.
  - **Stage 9–11 (Bab 1D — *Tracking + Boss 1*)**: Temui Pemburu Raka & lacak 2 jejak di Hutan Lumina → serbu Markas Bandit di Hutan Dalam (Sambo + **Kapten Bandit**) → bebaskan warga, temukan Surat Kontrak Upeti yang segelnya cocok dengan lencana kuningan → lapor Tetua Bram.
  - **Stage 12–13 (Bab 2 — *Exploration + Boss 2*)**: **Gua Batu** (tundukkan **Golem Purba** & baca prasasti paku segel tambang tua) → **Rawa Senja** (Pertapa Sura + hentikan **Morgath**, mantan murid Akademi; Morgath menyebut *"Dia di bawah akar"*, Pertapa Sura menyebut nama **Selene**).
  - **Stage 14 (Bab 3 — *Journey + Boss 3*)**: **Puncak Beku** (Penjaga Nila + tenangkan **Naga Es Kryos** yang terbangun oleh bisikan bawah tanah + periksa **Relief Obor Kuno** bergambar peneliti segel).
  - **Stage 15–16 (Bab 4 — *Investigasi Tanpa Boss & Pilihan Pemain*)**: Kumpulkan 2 kesaksian di **Kuil Penjaga Cahaya** (Pendeta Elian, kecocokan lencana) dan tepi **Danau Cermin** (Nenek Ratih, malam 16 tahun silam) → hadapi **Tetua Bram** dengan pilihan sikap (`"confront"` vs `"gentle"`), dicatat di flag `ch4_bram_choice`.
  - **Stage 17–18 (Bab 5 — *Perjalanan Kota Besar & Arsip Tanpa Boss*)**: Susuri Jalan Raya Lama → **Gerbang Kota Lumina** (Kapten Bratasena) → Distrik Akademi → **Arsip Akademi Cahaya** (Arsiparis membuka gulungan Perang Akar / Kerajaan Aurel, catatan pengusiran Morgath, rantai perdagangan serpihan kristal Serikat Dagang, dan 3 Benang Merah).
- **Perbaikan Konsistensi & Bug**:
  - Memperbaiki `GameStateStore.from_dict()` & `reset()` agar `story_stage` dan `player_name` tersimpan/termuat utuh.
  - Memperbaiki koordinat properti cerita `StoryManager` agar selalu dikonversi ke koordinat global `BenuaWorld`.
  - Menambahkan `AudioService.play_bgm_id()` & SFX `&"pickup"` agar cutscene Bab 1B tidak error saat mengganti musik.
  - Memperbaiki arah geografis papan penunjuk (`sign_village_1`, `sign_road_1`, `sign_lake_1`, `sign_river_1`) sesuai `WorldLayout`, serta menyelaraskan deskripsi `sq_bandit_hutan_desc` dengan `enemy_squeen_name` (`Ratu Jamur`).
  - Memisahkan pemicu kekalahan `slaver_captain` di `deepwood` vs `arena` agar pertempuran Arena tidak memicu atau mengunci progres Bab 1D.
- **Tindak Lanjut / Checklist Teknis**:
  - [x] `StoryDatabase` (19 stage, 3 lapis tujuan, 11 catatan lore, reaksi NPC, validator integritas)
  - [x] `StoryManager` penuh (Prolog–Bab 5 + modal pilihan + fast-mode headless)
  - [x] Integrasi HUD, Jurnal, WorldMap, NPC, ReadableProp, PauseMenu
  - [x] Pengujian headless end-to-end (`test_story_and_lore.gd` & `run_tests.gd`)

---

*(Entri diskusi baru akan dicatat di bawah ini oleh Story Agent)*

### [2026-11-21] Pembuatan Aset Visual Baru untuk Prolog & Bab 1
- **Status**: SELESAI DIIMPLEMENTASIKAN DI KODE
- **File Kode**: `src/art/story_props.js`, `index.html`, `src/gfx/textures.js`, `src/world/objects.js`, `src/world/spawn/spawn_2.js`.
- **Daftar Aset Baru**:
  1. `mila_grave`: Makam pohon Mila dengan nisan kayu sederhana bertali pita merah dan taburan bunga liar.
  2. `ruined_shack`: Gubuk reyot Arka di awal (atap bocor, dinding papan lapuk dan miring sebelum direnovasi).
  3. `slaver_cage`: Kerangkeng kayu berlumpur dengan pintu rantai dan gembok kuningan kusam.
  4. `prisoner_wagon`: Gerobak pengangkut tahanan berterali jeruji besi/kayu di atas dua roda besar.
  5. `slaver_tent`: Tenda kanvas compang-camping markas kapten bandit dengan tambalan kulit kasar.
  6. `slaver_barricade`: Pancang kayu runcing menyilang bertali rotan untuk barikade pertahanan sarang.
  7. `reflection_spring`: Mata air pegunungan jernih alami di lereng bebatuan tepi sungai untuk momen penamaan Arka.
  8. `burnt_ruin`: Puing balok kayu arang hitam sisa lumbung terbakar dengan sisa bara api menyala.
  9. `mud_tracks`, `dropped_torch`, `cloth_scrap`: Properti pelacakan jejak di hutan (alur roda gerobak amblas, obor padam jatuh, sobekan kain berdarah).
- **Interaksi Objek**: `mila_grave`, `reflection_spring`, dan `slaver_cage` dilengkapi dialog inspeksi saat didekati pemain.

### [2026-11-20] Reset Total Seluruh Skenario & Dialog Lama (Clean Slate)
- **Status**: SELESAI DITERAPKAN DI KODE
- **Keputusan Pemilik**: Menghapus seluruh dialog dan skenario dalam sejarah game/proyek ini. Benar-benar mengulang dari 0 agar tidak ada logika lama yang saling tumpang tindih, tidak ada dialog penjaga/prolog yang berulang atau memblokir layar, dan pemain dapat bergerak bebas.
- **Implementasi Kode**:
  1. `src/npc/dialog.js`: Seluruh switch case dialog cerita lama dihapus. Interaksi NPC biasa kini menggunakan sapaan ringan mengambang (`popWorld`), sementara toko/bengkel/penginapan tetap fungsional.
  2. `src/systems/chapter4.js` & `src/systems/chapter5.js`: `storyTalk` dan `ch5Talk` dinonaktifkan.
  3. `src/systems/prolog.js` & `src/systems/scene_nav.js`: Seluruh event dialog otomatis (`guardStop`, `spawnProlog`, dll.) telah dibersihkan.
  4. `src/data/quests.js`: Semua stage misi lama diubah menjadi mode eksplorasi bebas tanpa tanda panah pembatas.
  5. `src/ui/widgets.js`: Kotak dialog `say()` dilengkapi tombol tutup langsung (✕) dan responsif terhadap tombol aksi.

### [2026-11-19] Inisiasi Story Agent & Jurnal Cerita
- **Status**: Sistem Siap
- **Ringkasan**: Agent khusus narasi (`story_agent` / `story-architect`) resmi dibentuk untuk mendampingi pemilik dalam berdiskusi, merancang babak cerita selanjutnya, menyusun dialog emosional, serta mencatat setiap kesepakatan plot secara rapi dan berkelanjutan.

### [2026-11-19] Perombakan Asal-Usul MC: Survival & Struggle di Awal Cerita
- **Status**: SELESAI DIIMPLEMENTASIKAN KE KODE (v1.49.2)
- **File Kode**: `src/systems/prolog.js`, `src/core/state.js` (`newState()`), `src/ui/title.js`, `src/data/items.js` (`branch`, `cloth_torn`, `bread_mila`), `src/data/quests.js`.
- **Konsep Inti**:
  1. **Bukan Pahlawan Sejak Awal**: Tokoh utama adalah penyintas biasa yang hanyut terbawa sungai berarus deras hingga terdampar jauh ke hilir.
  2. **Terdampar Sendirian (No Rescue)**:
     - Dia **tidak ditemukan oleh siapa pun**. Bangun sendirian dalam kondisi basah kuyup, memar, dan kedinginan di bebatuan tepi sungai.
     - Tidak ada kamar hangat atau tabib yang menyambut. Semua dimulai dari titik terendah.
  3. **Amnesia & Sistem Penamaan Karakter**:
     - MC tidak mengingat namanya sendiri saat siuman.
     - **Momen Penamaan Terpilih**: Bukan langsung di detik pertama bangun. MC harus melewati ujian survival awal terlebih dahulu (mengatasi dingin, lapar, dan bahaya rimba). Saat menemukan mata air/telaga kecil yang jernih untuk membersihkan darah dan lumpur di wajahnya, ia menatap pantulannya di permukaan air.
     - Di momen hening refleksi itu, muncul kilasan bisikan suara samar masa lalu yang memanggil sebuah nama. Di titik inilah pemain menginput/menentukan nama karakter (default: Arka).
  4. **Unsur "Struggle" di Awal Permainan (Gameplay & Narasi Selaras)**:
     - **Fisik Lemah & Dingin**: Langkah kaki awal terseok-seok, pandangan sedikit buram sesaat, stamina sangat cepat habis jika memaksakan diri.
     - **Improvisasi Alat Bertahan Hidup**: Tidak punya pedang atau tameng besi. Menggunakan dahan kayu patah (*wooden branch*) dan batu kali untuk mengusir predator liar tepi sungai (ular rawa/hewan buas kecil) atau membuka semak berduri.
     - **Kebutuhan Dasar**: Mengumpulkan buah liar/jamur hutan atau membasuh luka dingin untuk mengembalikan sedikit stamina dan HP.
  5. **Transisi Menuju Desa Lumina**:
     - Dari lereng bukit/tebing setelah mata air jernih, MC melihat kepulan asap cerobong dari kejauhan (Desa Lumina).
     - **Reaksi Warga**: Di batas desa/ladang, warga atau penjaga bersikap waspada dan curiga melihat sosok orang asing berpenampilan compang-camping yang muncul tanpa asal-usul jelas.
     - **Membuktikan Diri Lewat Kerja Kasar**: MC tidak langsung dielu-elukan. Ia diizinkan berteduh sementara di gubuk tua kosong yang rusak (calon Rumah Arka) dengan syarat harus membantu pekerjaan kasar desa: memotong kayu, membersihkan ladang dari hama, atau membantu angkat beban.
     - Dari keringat dan kerja keras inilah MC perlahan diterima oleh warga desa, membangun ikatan emosional, dan melatih ketangguhan fisiknya.

### [2026-11-19] Desain Awal Permainan: Kehidupan Membumi & Pengenalan Fitur (Grounded Pacing)
- **Status**: Disepakati
- **Prinsip Pacing Awal**:
  1. **Tanpa Bencana Akbar / Kristal Sakti di Awal**:
     - Di desa **tidak ada peristiwa besar yang heboh** (tidak ada monster raksasa menyerang mendadak, tidak ada ledakan kristal suci).
     - Alur cerita berjalan membumi (*grounded / slice-of-life survival*), berfokus pada adaptasi manusia biasa yang mencoba hidup damai.
  2. **Pengenalan Fitur Utama Terintegrasi Cerita**:
     - **Menebang Pohon (*Logging*)**: Mengumpulkan kayu bakar dan bahan papan untuk menambal atap dan dinding gubuk yang bocor.
     - **Bercocok Tanam (*Farming*)**: Mengolah petak tanah tandus di samping gubuk untuk menanam benih sayur/umbi sebagai cadangan pangan mandiri.
     - **Berburu & Meramu (*Hunting & Gathering*)**: Memasang perangkap atau memburu hewan kecil (kelinci hutan/ayam liar) serta memetik jamur liar di tepi hutan untuk bahan makanan dan memasak.
     - **Memancing (*Fishing*)**: Memancing di tepi sungai desa yang tenang untuk santapan malam.
  3. **Ikatan Emosional yang Tumbuh Alami**:
     - Pemain benar-benar merasakan kedamaian dan kehangatan desa lewat rutinitas harian yang menenangkan.
     - Hubungan dengan warga (Lina, Bram, pandai besi, dll.) terjalin lewat interaksi wajar bertetangga, bukan karena MC dipuja sebagai penyelamat.
     - Ketika kelak di kemudian hari ada keanehan kecil yang mengancam ketenangan ini, pemain secara emosional terdorong untuk melindunginya karena desa itu adalah hasil jerih payahnya sendiri.

### [2026-11-19] Titik Balik Krisis: Serbuan Bandit Penjarah di Malam Badai (The Ruthless Raid)
- **Status**: Disepakati & Diselaraskan ke Kanon 2026-12-16
- **Suasana & Pemicu**:
  - Terjadi setelah beberapa hari MC menikmati kehidupan damai di desa (sudah bertani, menambal atap gubuk, dan akrab dengan warga).
  - Malam hari saat hujan badai lebat dan guntur menggelegar, meredam suara langkah kaki para penyusup.
- **Peristiwa Serbuan**:
  - Desa diserang oleh komplotan bersenjata: **Bandit Penjarah** yang beroperasi di perbatasan hutan dan lembah liar.
  - Alasan memilih bandit liar: Memberikan **ruang perkembangan bertahap bagi MC** (skala ancaman dimulai dari gerombolan liar jalanan yang realistis, sebelum kelak menyentuh faksi besar).
  - Mereka menyerang saat hujan badai malam, membakar lumbung hasil panen, menjarah ternak, dan mengancam warga desa.
- **Kematian Karakter yang Berdampak (Emotional Death - Anak Kecil Desa)**:
  - Korban tewas adalah **Mila**, anak kecil desa yang selama hari-hari awal setia mampir ke kebun samping gubuk MC membawakan roti hangat.
  - Saat badai dan jeritan terjadi, anak kecil ini berlari ketakutan ke arah MC di tengah kobaran api dan menjadi korban keganasan bandit.
- **Pertarungan Hidup-Mati Pertama MC**:
  - Kenyataan pahit memaksa MC melawan: ia mengambil alat kerja kasarnya, menghadapi para **Bandit Penjarah** dalam pertempuran *Souls-lite* bersama Penjaga Desa, lalu merebut pedang besi pertama miliknya.
- **Dampak Pasca Serbuan (Aftermath & Call to Action)**:
  - Penyerang yang tersisa kabur ke kegelapan sambil menyandera beberapa warga desa untuk tebusan.
  - Desa rusak terbakar di tengah hujan; MC bertekad melacak sarang bandit bersama Pemburu Raka untuk membebaskan warga.

### [2026-11-19] Babak Pemakaman & Awal Pengejaran: Sumpah di Bawah Pohon (The Burial & The Vow)
- **Status**: Disepakati & Diselaraskan ke Kanon 2026-12-16
- **Adegan Pemakaman Personal (Emotional Weight)**:
  - Di pagi dingin berkabut, MC menggali makam Mila di bawah pohon rindang timur laut desa dan menancapkan nisan kayu sederhana.
  - MC mengikatkan **pita merah peninggalan Mila** di pergelangan tangannya sebagai janji keberanian dan perlindungan bagi warga desa.
- **Tekad Memburu (The Pursuit Begins)**:
  - Berbekal pedang besi rampasan dari bandit dan bantuan pelacakan Pemburu Raka, MC menyusuri **jejak roda gerobak, patahan ranting, dan bekas obor** menuju hutan lebat.

### [2026-11-19] Babak Pengejaran & Penyerbuan Sarang Bandit (The Bandit Hideout)
- **Status**: Disepakati Penuh (Blueprint Prolog & Bab 1)
- **Struktur Alur Gameplay & Narasi**:
  1. **Fase Pelacakan Hutan (*Tracking Phase*)**: MC dan Pemburu Raka menyusuri hutan basah berkabut pasca-badai melacak bekas roda gerobak, dahan patah, dan obor padam.
  2. **Pos Pengintai Terluar**: Pos jaga kecil berisi bandit pengintai di sekitar api unggun perbatasan.
  3. **Benteng / Sarang Utama (Hutan Dalam)**: Warga desa yang disandera dikurung di kandang kayu berlumpur.
  4. **Boss Pertama: Kapten Bandit**:
     - **Profil**: Pemimpin bandit kekar beringas bersenjata kapak berat dua tangan.
     - **Dialog/Sikap**: Meremehkan MC sebagai pendatang desa yang sok berani melawan komplotan bersenjata.
     - **Pola Pertarungan (*Souls-lite*)**: Ayunan berat dengan *punish window* jelas untuk digulingi, serangan jarak menengah, dan tendangan pendobrak.
  5. **Pembebasan & Penutup Babak 1**:
     - Mengalahkan sang kapten dan membebaskan seluruh warga desa yang disandera.
     - Di tenda pemimpin, MC menemukan **Surat Kontrak Upeti** penjarahan serpihan kristal bertanda segel yang cocok dengan lencana kuningan Ordo, membuka benang merah faksi luar.
     - MC memandu warga kembali ke Desa Lumina dan mulai diterima tulus sebagai bagian dari warga desa.


---

## [2026-12-07] Rancangan Pacing Bab 1A: 3 Hari Membantu Warga Desa (Menebang, Bertani, Berburu)
- **Status**: Disepakati (Siap Implementasi)
- **Ringkasan Narasi & Motivasi Tokoh**:
  - Setelah tiba di Desa Lumina dari Prolog (terdampar di Sungai Senja dengan baju sobek & bekas rantai), pemain tidak langsung terburu-buru masuk ke konflik tempur besar.
  - Selama 3 hari di Bab 1A, pemain menjalani kehidupan membumi membantu warga lewat 3 aktivitas yang saling terhubung (**Menebang Pohon -> Bertani -> Berburu**) dengan benang merah membangun tempat tinggal, menyumbang pangan untuk jamuan sederhana desa, dan perlahan mengubah kecurigaan warga menjadi rasa kekeluargaan - sehingga tragedi serbuan malam badai di Bab 1B (Mila) terasa jauh lebih menusuk.
- **Prinsip Pacing (Anti-Checklist & Tidak Terburu-Buru)**:
  1. **Sebab -> Akibat**: Tiap aktivitas punya dampak nyata ke hari berikutnya (kayu -> perbaiki gubuk & tungku; hasil panen -> bahan masakan desa; buruan -> lauk & ujian lapangan).
  2. **Ruang Napas (*Breathing Room*)**: Ritme tiap hari adalah *Pagi (1 aktivitas utama) -> Siang/Sore (waktu bebas keliling desa, ngobrol dengan NPC yang sikapnya makin hangat, mancing/bengkel, momen kecil bersama Mila) -> Malam (pemain sendiri pulang ke gubuk saat siap tidur)*.
  3. **Remah Misteri (*Foreshadowing*) Bertahap**: Tiap aktivitas harian menyisipkan 1 tanda bahaya kecil yang akhirnya bermuara pada serbuan Bandit Penjarah di Malam Hari 3.
- **Struktur 3 Hari Bab 1A**:
  1. **Hari 1 - Menebang Pohon (Tetua Bram / Pak Besi)**:
     - Pemain dipinjami **Kapak Tebang (`wood_axe`)** untuk menebang pohon di pinggir desa dan menyetor kayu bakar.
     - *Foreshadowing*: Burung di tepi hutan mendadak senyap; ditemukan bekas tebasan senjata berat di batang pohon yang bukan milik warga.
     - *Penutup hari*: Dapat baju bersih, gubuk mulai layak huni, dan pertemuan pertama malu-malu dengan **Mila** yang mengantar roti hangat.
  2. **Hari 2 - Bertani (Pak Darto di Ladang Barat `FarmSoil`)**:
     - Membantu Pak Darto mencangkul, menanam, dan menyiram petak ladang barat untuk pasokan pangan desa.
     - *Foreshadowing*: Pagar ladang barat patah bukan karena hewan liar biasa, dan ternak Pak Darto gelisah tiap malam.
     - *Penutup hari*: Pak Darto luluh dan berbagi hasil panen; sore hari Mila bercerita soal pita merah peninggalan ibunya dan mengajak janji memancing di sungai.
  3. **Hari 3 - Berburu di Pinggir Hutan (Pemburu Raka & Penjaga Desa)**:
     - Diajak Pemburu Raka berburu bahan lauk di tepi Hutan Lumina / Arena Latihan (menguji tempur & stamina menghadapi mob liar seperti gerombolan Jamur Air).
     - *Foreshadowing (Klimaks)*: Remah misteri Hari 1 & 2 terjawab - ditemukan **jejak sepatu bot berat & obor ter hitam** milik komplotan luar.
     - *Penutup hari*: Tetua Bram resmi menerima pemain sebagai bagian Desa Lumina; sore hangat bersama Mila sebelum langit mendung gelap -> memicu **Bab 1B (Serbuan Malam Badai)**.
- **Draf Dialog Kunci (Gaya Komik/Manhwa)**:
  - *Hari 1 (Tebang Pohon)*: `"Bekas tebasan di batang ini... bukan kapak kayu. Terlalu dalam. Dan kenapa burung hutan tiba-tiba diam semua?"`
  - *Hari 2 (Ladang Pak Darto)*: `"Pagar kayu setebal ini patah bersih... bukan babi hutan. Semalam kambingku nggak mau berhenti mengembik."`
  - *Hari 3 (Berburu bersama Raka)*: `"Sepatu bot berat... dan obor ter hitam? Sial. Mereka udah di pinggir desa."`
- **Dampak ke Dunia & Lingkungan**:
  - Perubahan progresif sikap NPC (Hari 1 curiga -> Hari 2 mulai melunak -> Hari 3 menyapa ramah dengan nama pemain).
  - Gubuk pemain tampak makin rapi dari Hari 1 ke Hari 3; ladang barat Pak Darto tampak tergarap dan terairi di Hari 2-3.
- **Tindak Lanjut / Checklist Teknis**:
  - [x] Integrasikan mekanik menebang pohon (`wood_axe` + `sprout_tree.gd`) pada Hari 1 di `story_manager.gd`.
  - [x] Tambahkan interaksi bertani ringan di area `FarmSoil` Pak Darto pada Hari 2.
  - [x] Sambungkan misi berburu pinggir hutan bersama Pemburu Raka pada Hari 3 menuju penemuan jejak sepatu bot & transisi Bab 1B.


---

## [2026-12-07] Revisi Prolog & Bab 1: Pace Lebih Tenang & Penyintas Membumi
- **Status**: Disepakati & Diimplementasikan
- **Perubahan Kanon Narasi**:
  - **Narasi Prolog bersih & membumi:** Seluruh unsur latar tawanan/rantai besi dihapus dari Prolog hingga Bab 5.
  - **Latar awal tokoh utama:** Terdampar di tepi Sungai Senja dalam keadaan baju compang-camping dan hilang ingatan akibat terbawa arus badai. Satu-satunya petunjuk fisik adalah kepingan lencana kuningan Ordo yang ikut hanyut.
  - **Antagonis awal:** Diganti menjadi **Bandit Pengintai**, **Bandit Penjarah**, dan **Kapten Bandit** yang merampok jalur hutan, menjarah lumbung desa, menyandera warga untuk tebusan, serta dibayar jaringan luar untuk menjarah serpihan kristal tambang tua.
- **Pacing Prolog Lebih Santai & Mengalir**:
  1. Bangun tenang di tepi Sungai Senja -> basuh muka pelan di air jernih -> suara samar memanggil nama -> pilih nama.
  2. Tarik napas dulu, mencari buah beri liar & ranting kayu sebagai bekal dan pegangan jalan.
  3. Dicegat ancaman awal tepi sungai (di implementasi Prolog 2 Menit live `prologue_arrival.gd`: Slime Bara liar) sebelum mencapai jalan desa.
  4. Setelah menang, mengikuti jalan tanah ke arah **utara** menuju Gerbang Selatan Desa Lumina tanpa kesan panik terburu-buru -> lanjut ke **Bab 1A (Menebang Pohon -> Bertani -> Berburu & Minggu Desa)**.

---

## [2026-12-16] Draf Character Bible — 15 Tokoh Pilar Desa, Kota Lumina, & Ibu Kota Kerajaan
- **Status:** `[Disepakati & Terpasang di Game]`
- **Dokumen Lengkap:** [CHARACTER_BIBLE.md](CHARACTER_BIBLE.md)
- **Arah Politik Disepakati:** **Abu-abu & realistis** — setiap faksi (Takhta/Istana, Garnisun, Bendahara, Dewan Kota, Serikat Dagang, Akademi Cahaya, Kota Bawah, 5 Desa, serta Duta Benua Timur) memiliki alasan ekonomi/stabilitas/kelangsungan hidup yang masuk akal dan saling bertabrakan tanpa *villain* kartun.
- **Ringkasan 15 Tokoh Pilar (0 bentrok nama kanon):**
  - **Lapisan Desa (5):** **Galih** (`village` — calon agen Serikat sebaya Arka), **Bu Prapti** (`desa_pertanian` — kepala lumbung penyelundup pangan ke Kota Bawah), **Nimas** (`desa_rempah` — peramu penjaga lumut lumen), **Juragan Mahesa** (`desa_ternak` — kepala kafilah yang menyewakan "jalan tikus" timur), **Nahkoda Pandu** (`desa_pesisir` — kepala dermaga penerima kabar redupnya kristal Benua Timur).
  - **Lapisan Kota Lumina (5):** **Wakil Dewan Widya** (`kpermukiman` — terhimpit pajak Istana & utang Serikat), **Saudagar Prawira** (`kpasar` — wajah karismatik Serikat Dagang & motor rantai kristal), **Rektor Seno** (`kakademi`/`arsip` — rekan lama Tetua Bram & pengusir Morgath yang mengunci arsip segel), **Kang Jati** (`kbawah` — tabib & ketua paguyuban Kota Bawah), **Kinanti** (`kakademi`/keliling — asisten arsip berakar Kota Bawah & penghubung investigasi Bab 5+).
  - **Lapisan Ibu Kota Kerajaan (`ibu_kota`, 5):** **Ratu Wali Nirmala** (pemegang *Sumpah Sunyi* soal segel kristal), **Panglima Agung Gandewa** (atasan Kapten Bratasena, penggerak wajib militer & Benteng Sendaru), **Bendahara Dananjaya** (realis fiskal dengan *Neraca Dua Tinta* & kuota ekspor bayangan), **Pangeran Cakra Mahendra** (pewaris muda yang menyamar jadi "juru ukur jalan", rival intelektual Arka), **Duta Soraya Talin** (utusan Benua Timur yang membeli kristal karena negerinya sendiri mulai padam).
- **Tiga Benang Merah Lintas Lapisan:** (1) Rantai Pangan & Pajak (*Gandewa/Dananjaya ↔ Prapti/Prawira/Widya ↔ Jati/Cakra*), (2) Rantai Serpihan Kristal (*Galih → Prawira/Mahesa → Widya/Dananjaya → Pandu → Soraya*), (3) Rahasia Segel & Ilmu (*Nimas → Kinanti ↔ Seno/Bram ↔ Nirmala/Cakra/Soraya*).
- **Tindak Lanjut:** **SELESAI & TERPASANG** — Tahap 2 (Visual/Preset Rig V2 Modular) dan Tahap 3 (Pemasangan ke Scene Godot, Dialog `.tres`/`dm/*.dialogue`, Jadwal 24 jam, & Lokalisasi CSV) telah diselesaikan dan diselaraskan pada 16 Desember 2026.

---

## [2026-12-16] 8 Tokoh Pilar Guild Pemburu & Ksatria Zirah Besar — Balai Pemburu Tapak Senja + Garda Surya
- **Status:** `[Disepakati & Terpasang di Game]`
- **Dokumen Lengkap:** [CHARACTER_BIBLE.md](CHARACTER_BIBLE.md#7-lapisan-guild-pemburu--ksatria-zirah-besar-8-tokoh-pilar--upgrade-panglima-gandewa)
- **Identitas Guild:** **Balai Pemburu Tapak Senja** (markas di `SouthGuildHallW`, `SouthWorkshopW`, & papan `mercenary_bounty` pada `kgate.tscn`, 4 peringkat: *Besi → Perunggu → Perak → Surya*) serta **Garda Surya** di pelataran Istana (`ibu_kota.tscn`).
- **8 Role Tokoh Pilar Terpasang (0 bentrok nama kanon) + Upgrade Zirah Besar & Greatsword:**
  - **Inti Balai (`kgate`):** **Ketua Baskara** (Guildmaster veteran, Zirah Besar & Greatsword), **Juru Kontrak Tantri** (Clerk/Handler papan bounty), **Perakit Lingga** (Quartermaster & perakit 5 gaya senjata + minyak bilah/jebakan), **Ksatria Damar "Tembok Besi"** (Vanguard Tank Balai, Ketopong Zirah + Zirah Besar + Greatsword).
  - **Lapangan (`kgate` / `meadow`):** **Dirga "Bilah Abu"** (Ace Hunter Peringkat Surya & rival sparring Arka, Zirah Besar & Greatsword), **Lintang** (Pengintai & pelacak Bestiarium di `meadow`), **Yuda** (Pemburu muda Peringkat Besi dari Kota Bawah & saingan sehat Arka).
  - **Pengawal Utama Takhta (`ibu_kota`):** **Ksatria Wira "Garda Surya"** (Ketopong perak-nilam, Zirah Besar berkilau, & Greatsword Surya di sisi kanan tangga Istana), mendampingi peningkatan visual **`PanglimaGandewa`** yang kini mengenakan Zirah Besar & Greatsword V2.
- **Integrasi Game:** Seluruh aset 3D-baked V2 (`top_heavy_plate`, `weapon_greatsword`, `hair_greathelm`), 12 palet 6-tone, 8 outfit + upgrade `PanglimaGandewa`, 24 key lokalisasi CSV, 8 pasang dialog bercabang (`.tres` + `dm/*.dialogue`), penempatan di `kgate.tscn`/`meadow.tscn`/`ibu_kota.tscn`, dan jadwal 24 jam `npc_schedule_database.gd` telah terpasang dan terverifikasi (`VERIFY_GUILD8_ALL_PASS`).

---

## [2026-12-16] Penyatuan Kanon Menyeluruh — Lencana Kuningan Ordo, Anti-Chosen-One, 3 Benang Merah 21 Wilayah, & Environmental Storytelling
- **Status:** `[Disepakati & Diimplementasikan]` (acuan: `MASTER_STORY_CANON_CONTRACT` Mega-Swarm 2026-12-16)
- **Lencana Kuningan Ordo sebagai petunjuk tunggal:** petunjuk asal-usul Arka kini hanya **kepingan lencana kuningan kusam (bandul Ordo)** yang tersangkut di tali bajunya saat hanyut. Benda biasa, tidak berpendar sembarangan, dan baru bermakna karena dicocokkan: segel Surat Kontrak Upeti (Bab 1D), prasasti Gua Batu (Bab 2), relief obor Puncak Beku (Bab 3), dan lekukan altar Kuil Penjaga Cahaya (Bab 4). Pita merah Mila murni janji keberanian.
- **Anti-Chosen-One & kerja sama:** `godot/core/story_database.gd` ditulis ulang (19 stage, 11 lore utama, lore penemuan, reaksi NPC). Tiap konflik kini menyebut rekan: Penjaga Desa & warga menahan gerbang (1B), Raka melacak dan mengalihkan pengintai bersama Sambo (1D), Sura, Nila, Elian, Ratih (Bab 2–4), Kinanti, Rektor Seno, dan Balai Pemburu Tapak Senja (Bab 5). Reaksi warga berterima kasih pada kerja bersama, bukan memuja Arka. Pendeta Elian menegaskan: "Yang istimewa lencananya, bukan pembawanya."
- **3 Benang Merah 21 Wilayah:** lore XI dan Bab 5 menautkan Pangan & Pajak, Rantai Serpihan Kristal, serta Rahasia Segel & Ilmu ke 5 desa, 5 distrik Kota Lumina, dan Ibu Kota Kerajaan. `docs/BENUA_LUMINA.md` mendapat tabel **Peta 21 Wilayah Aktif**, 6 landmark, 16 klaster, kartu tiga desa baru, Ibu Kota, dan Balai Pemburu; desa pesisir teluk selatan resmi bernama **Desa Pesisir**.
- **Environmental Storytelling:** benang merah wajib terlihat lewat lingkungan tanpa *info-dump*: karung tanpa nomor di lumbung barat, bekas roda malam di jalan tikus timur, sekoci tanpa bendera di dermaga selatan, lumut lumen padam di kebun Nimas, lentera sektor timur yang redup, dan lembar kontrak merah di Balai Pemburu.
- **Kompatibilitas:** ID stage `0..18`, seluruh ID lore lama untuk kompatibilitas save, `req_flag`, dan semua signature publik tidak diubah. String UI bebas en-dash dan memakai sapaan "kamu"/"aku".

---

## [2026-12-16] Audit Tuntas 76 Dialog (`97/100`), Trilogi `.quest` 3 Benang Merah, 10 Database Reaktif & 11 Alat Visual
- **Status:** `[Disepakati, Diimplementasikan & Terverifikasi VERIFY_ALL_PASS]`
- **Indeks Induk:** [INDEKS_NARASI_DAN_ARSITEKTUR_50DEG.md](INDEKS_NARASI_DAN_ARSITEKTUR_50DEG.md) · **Peta Jalan Bab 5:** [PETA_JALAN_BAB5_BENANG_MERAH.md](PETA_JALAN_BAB5_BENANG_MERAH.md)
- **Tuntas 9/9 Temuan P0 & Kesehatan 76 `.dialogue` (`97/100`):**
  - Seluruh **76 berkas `.dialogue`** (`73` di `godot/data/dialogues/dm/` + `3` misi cabang di `dm/quests/`) lulus `DMCompiler 0 error`, 0 em-dash/en-dash, 0 jargon Inggris, dan selaras dengan `lumina.csv` (`1.741` baris `BAD=0 DUP=0 EM=0 EN=0`).
  - Memperbaiki isolasi **7 Penjaga Kota Lumina** (`guard_gate_greet.dialogue` tidak lagi tertimpa dialog Penjaga Desa), menghapus shadowing Bab 4–5 pada **14/14 NPC kunci**, dan membuka akses penuh ke **11/11 NPC Layanan** lewat pola *Sapaan Babak Pertama + Auto-Modal* (`npc.gd`).
- **Trilogi `.quest` Quest Weaver v1.5.0 + Bridge Standby-Safe:**
  - Terbangun 3 graf misi bercabang di `godot/data/quests_weaver/`: **`karung_tak_bernomor.quest`** (BM1, 42 node / 48 koneksi), **`tapal_jalan_sunyi.quest`** (BM2, 49 node / 55 koneksi), dan **`akar_dan_dermaga.quest`** (BM3, 41 node / 44 koneksi) — total **132 node, 147 koneksi, `validation_errors = 0`**, disertai 3 `.dialogue` cabang (`bm1_*`, `bm2_*`, `bm3_*`), 3 adapter (`LuminaQuestBridge`, `LuminaQuestInventoryAdapter`, `LuminaQuestKillAdapter`), sanitasi `quest_weaver_settings.tres`/`quest_registry.tres`, serta kaitan opsional standby-safe ke `SaveService` (v5) & `JournalMenu`.
- **Reaktivitas 8 Cabang BM1–BM3 pada 10 Database Dunia & 18 Profil (`P01–P18`):**
  - Seluruh 8 flag kanonik (`bm1_pajak_ditinjau_istana`, `bm1_kuota_kompromi_aktif`, `bm1_jalur_pangan_terbuka`, `bm2_kontrak_galih_aktif`, `bm2_jalur_tikus_disegel`, `bm2_peti_bertanda_dilacak`, `bm3_ekologi_pulih_keras`, `bm3_manifes_timur_terbuka`) kini memicu reaksi terpadu di **10 database** (`WorldEconomySim`, `WartaLuminaDatabase`, `NpcWorldSim`, `DistrictLifeDatabase`, `InteriorStoryDatabase`, `CivicInteriorDatabase`, `ArchiveLibraryDatabase`, `BondDatabase`, `GuildCommissionDatabase`, `CaravanTradeDatabase`), termasuk tab Ikatan `JournalMenu`, papan pengumuman `ReadableProp`, & interaksi distrik `DistrictLifeInteractable`, serta dipetakan dalam **18 Profil Kondisi Benua (`P01–P18`)**.
- **Ekosistem 11 Alat Visual HTML/Twine & Verifikasi 1-Klik:**
  - Seluruh 11 berkas mandiri di `eksperimen/` (`Pusat_Visual_Narasi_dan_Dunia_Lumina.html`, `Peta_Alur_Cerita`, `Simulasi_Cerita`, `Alur_Twine`, `Wiki_Lore`, `Visualisasi_Quest_Weaver`, `Peta_76_Dialog`, `Peta_Audit_21_Wilayah`, `Simulator_18_Profil`, `Galeri_Bangunan_50deg`, `Diorama_Arsitektur_50deg`) terverifikasi `PASS=11/11`, `VH_COUNT=0`, `BROKEN=0`, `BANNED_DRIFT_HITS=0`, didampingi skrip verifikasi regresi 6-lapis `godot/tools/verify_narrative_and_buildings.gd` (`VERIFY_ALL_PASS`).


---

## [2026-12-17] Hexa-Quest 6/6 (15/15 Tokoh Pilar), 14 Flag Cabang, 13/13 DB (`182` Slot), & 73/73 NPC Dialog Reaktif
- **Status:** `[Disepakati, Diimplementasikan & Terverifikasi VERIFY_ALL_PASS 7-Lapis]`
- **Dokumen Rujukan:** [KAMUS_TERMINOLOGI_DAN_ATURAN_KANON.md](KAMUS_TERMINOLOGI_DAN_ATURAN_KANON.md) · [MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md](MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md) · [PETA_REAKSI_DIALOG_14_FLAG.md](PETA_REAKSI_DIALOG_14_FLAG.md) · [AUDIT_KESIAPAN_RUNTIME_HEXA_QUEST.md](AUDIT_KESIAPAN_RUNTIME_HEXA_QUEST.md)
- **Hexa-Quest 6/6 (`254` Node / `275` Koneksi · 15/15 Tokoh Pilar):**
  - Melengkapi Trilogi BM1–BM3 dengan 3 graf `.quest` & `.dialogue` misi baru di `godot/data/quests_weaver/` dan `dm/quests/`: **Misi #4 *Nota di Balik Cap Kuningan*** (`nota_cap_kuningan.quest`, 39/41), **Misi #5 *Buku Data Tandingan*** (`buku_tandingan.quest`, 42/44), dan **Misi #6 *Beban Gerbang Sendaru*** (`gerbang_sendaru.quest`, 41/43) — total **6 graf `.quest` (`254` node / `275` koneksi, `validation_errors = 0`)** dan **79 `.dialogue`**.
  - `LuminaQuestBridge` diaudit & disempurnakan untuk menyinkronkan seluruh 6 switch, 54 flag, dan 30 event sikap Tokoh Pilar (`qw_bond_*`) yang tampil di `JournalMenu`.
- **Reaktivitas Dunia 14/14 Flag Lintas Seluruh Lapisan:**
  - **13 / 13 Database Dunia (`182 / 182` slot terverifikasi Lapis `[5/7]`):** `WartaLuminaDatabase` (`<= 160` kar), `NpcWorldSim`, `DistrictLifeDatabase`, `InteriorStoryDatabase`, `CivicInteriorDatabase`, `ArchiveLibraryDatabase`, `BondDatabase`, `GuildCommissionDatabase`, `CaravanTradeDatabase`, `MarketFestivalDatabase`, `AnglerGuildDatabase`, `HomesteadDatabase`, dan `LivedInPropsRig`, plus modulator ekonomi 12 flag di `WorldEconomySim` (`4.004` uji anti-flip lulus).
  - **5 / 5 Layar UI & Interaksi Dunia:** `JournalMenu` (termasuk `qw_bond_*`), `BedInteractable`, `FishingSpot`, `MarketFestivalRig`/`FestivalInteractable`, `CaravanStationCounter`, & `ReadableProp`.
  - **73 / 73 NPC `.dialogue` (100%):** Seluruh warga desa, kota, pesisir, alam liar, Balai Pemburu, & 15 Tokoh Pilar kini memuat blok kondisional `~ dampak_pilihan` (**379 cabang reaksi spesifik**, 14/14 flag terwakili).
- **Ekosistem Visual & Verifikasi:** Hub Terpadu + **15 alat visual HTML/Twine** (`18` komponen), **34 scene** teraudit fisika (`58/58` portal 2-arah & `80/80` spawn bebas tabrakan), serta **Batch 7–8A** (`34/34` prop interior, `123/123` prop/utilitas/jembatan/transportasi, `5` sheet pohon rawa 19 warna).

---

## [2026-12-17] Hepta-Quest 7/7 (*Sumpah Balai Tapak Senja*), 16 Flag Cabang, 17/17 DB (`272` Slot), 76/76 NPC (`488` Cabang), & Sapu Bersih Visual Batch 8B–9A
- **Status:** `[Disepakati, Diimplementasikan & Terverifikasi VERIFY_ALL_PASS + SIM_HEPTA_RUNTIME_PASS]`
- **Dokumen Rujukan:** [INDEKS_NARASI_DAN_ARSITEKTUR_50DEG.md](INDEKS_NARASI_DAN_ARSITEKTUR_50DEG.md) · [KAMUS_TERMINOLOGI_DAN_ATURAN_KANON.md](KAMUS_TERMINOLOGI_DAN_ATURAN_KANON.md) · [MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md](MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md) · [PETA_REAKSI_DIALOG_14_FLAG.md](PETA_REAKSI_DIALOG_14_FLAG.md) · [RINGKASAN_AUDIT_VISUAL_50DEG_LENGKAP.md](RINGKASAN_AUDIT_VISUAL_50DEG_LENGKAP.md)
- **Hepta-Quest 7/7 (`295` Node / `318` Koneksi · 15/15 Tokoh Pilar + Balai Pemburu Tapak Senja):**
  - Menambahkan **Misi #7 *Sumpah Balai Tapak Senja*** (`godot/data/quests_weaver/balai_tapak_senja.quest`, 41 node / 43 koneksi + `dm/quests/bm_balai_tapak_senja.dialogue`) dengan 2 jalur cabang realistis: **Opsi A (`bm_balai_mandiri_koperasi`)** bertahan mandiri lewat iuran koperasi 5 desa & kafilah vs **Opsi B (`bm_balai_piagam_garnisun`)** meneken Piagam Garnisun bersama Kapten Bratasena & Panglima Gandewa.
  - Seluruh integrasi runtime diverifikasi end-to-end lewat `godot/tools/sim_hepta_quest_runtime.gd` (`SIM_HEPTA_RUNTIME_PASS quests=7/7 paths=16/16 errors=0 checks=608`, `VERDICT_EVENT_MAP` 7/7, `SaveService` v5 round-trip aman standby & aktif).
- **Reaktivitas Penuh 16/16 Flag di Seluruh Lapisan Dunia:**
  - **17 / 17 Database Dunia (`272 / 272` slot terverifikasi Lapis `[5/7]`):** memperluas 13 DB sebelumnya ditambah `RegionCodexDatabase`, `BestiaryDatabase`, `AcademyActivitiesDatabase`, & `VillageWeekDatabase` hingga 16/16 flag, plus 3 sistem ambient (bark NPC `16/16`, patroli gerbang `12/12`, pelintas jalan `16/16`), **14 flag ekonomi** di `WorldEconomySim` (`5.880` uji `0` flip), serta 4 modal UI utama (`journal_menu`, `shop_menu`, `world_map`, `quest_offer_modal`) lulus audit viewport nyata `480×270` (`0` bocor layar, `0` elipsis Warta).
  - **83 Berkas `.dialogue` (`76 / 76` NPC Reaktif + `7` Misi QW):** menambahkan 3 NPC Gerbang Kota (`Prajurit Anggara`, `Pemanah Guntur`, `Pak Sardi`) serta menyebarkan reaksi Misi #7 ke **40 / 76 NPC** (total **488 cabang** `~ dampak_pilihan`, `16/16` flag terwakili).
- **Sapu Bersih Visual 50° & Ekosistem 17 Alat Visual (`eksperimen/`):**
  - **Batch 8B–8C** (`gnd_kakademi_custom`, `gnd_wild_sprout` 8w, `gnd_city_cobble` 9w -> **`45/45` Anti-Blur Guard**), **Batch 9A** (10 ornamen UI Grimoire & `combo_pasang` -> **`201/201` UI/ikon tajam**), audit **`197/197` sub-kit pesisir/pasar/interior/hewan** tajam, perbaikan 3 geseran overlap 50° (`0` overlap) & `WorldEncounterSpawner` (`bad=0`), **7 Panorama 1:1**, **19 lembar bukti**, & **17 alat visual HTML/Twine** (`41` passage Simulasi/Twine, `76` entri Wiki, `README_ALAT_VISUAL.md`).

---

## [2026-12-17] Okta-Quest 8/8 (*Lentera Kuil di Atas Retakan*), 18 Flag Cabang (`536` Cabang Dialog · `306` Slot DB), 8 Panorama & 7 Master Showcase 50°, & Zero-Drift Glyph Font
- **Status:** `[Disepakati, Diimplementasikan & Terverifikasi VERIFY_ALL_PASS + SIM_HEPTA_RUNTIME_PASS + OKTA_8_QUESTS_PASS]`
- **Dokumen Rujukan:** [INDEKS_NARASI_DAN_ARSITEKTUR_50DEG.md](INDEKS_NARASI_DAN_ARSITEKTUR_50DEG.md) · [KAMUS_TERMINOLOGI_DAN_ATURAN_KANON.md](KAMUS_TERMINOLOGI_DAN_ATURAN_KANON.md) · [PETA_REAKSI_DIALOG_14_FLAG.md](PETA_REAKSI_DIALOG_14_FLAG.md) · [MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md](MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md) · [RINGKASAN_AUDIT_VISUAL_50DEG_LENGKAP.md](RINGKASAN_AUDIT_VISUAL_50DEG_LENGKAP.md)
- **Okta-Quest 8/8 (`336` Node / `361` Koneksi · 15/15 Tokoh Pilar + Balai Pemburu + Kuil/Katedral):**
  - Menambahkan **Misi #8 *Lentera Kuil di Atas Retakan*** (`godot/data/quests_weaver/lentera_kuil_retakan.quest`, 41 node / 43 koneksi + `dm/quests/bm_lentera_kuil_retakan.dialogue`, gerbang `story_stage >= 15` di Danau Cermin) dengan dilema abu-abu realistis antara **Opsi A (`bm_kuil_rawat_warga`)** — Pendeta Elian, Pertapa Sura, & Penjaga Nila membagikan panduan perawatan lentera & tanda paku segel terbuka ke perajin lima desa (desa mandiri, Katedral cemas kebocoran serpihan ke pemburu liar) — melawan **Opsi B (`bm_kuil_jaga_katedral`)** — Uskup Vaelen & Rektor Seno memusatkan stok serpihan & perawatan di Katedral/Akademi (lentera kota stabil & penjarah menjauh, desa luar bergantung pada kuota kurir kota).
  - Verifikasi runtime end-to-end penuh: `SIM_HEPTA_RUNTIME_PASS (quests=8/8 paths=18/18 errors=0 checks=675)` dan `OKTA_8_QUESTS_PASS (quests=8/8 extra_paths=10/10 errors=0)` + `DEMO_ALL_18_PROFILES_PASS`.
- **Reaktivitas Penuh 18/18 Flag, 16 Flag Ekonomi, & Zero-Drift Font Piksel:**
  - **17 / 17 Database Dunia (`306 / 306` slot)**, **3 sistem ambient** (`npc.gd` 18/18 = `72` balon, `city_wall_patrol_rig.gd` 14/14, `world_encounter_spawner.gd` 18/18), **`WorldEconomySim` 16 flag (`6.664` uji nol-flip)**, **5/5 layar UI** (`journal_menu` 18/18 + `22/22` sikap termasuk `Uskup Vaelen`, `shop_menu` 18/18, `world_map` 18/18 -> uji stres viewport `480×270` `20.930` controls `0` bocor), serta **84 `.dialogue`** (`76/76` NPC pure ASCII · **`536` cabang** `~ dampak_pilihan`, `M8-A/B = 24` NPC).
  - **Sapu Bersih Glyph & Sutradara Cerita:** **1.748/1.748 baris `lumina.csv`** (`0` glyph tak didukung pasca penggantian 3 panah `→`), **`0` glyph hilang `lumina_pixel.fnt`** di `33` berkas `godot/ui/`, `77` berkas `core+ui`, & `102` berkas `systems/world/`, plus audit **`6.908` baris `systems/story/*.gd`** (`StoryManager._action_hint()` menggantikan `[E]` hardcoded -> 0 drift).
- **8 Panorama 1:1, 7 Master Showcase 1:1, & 18 Alat Visual HTML/Twine:**
  - Menuntaskan **Panorama #8 FINAL** (`panorama_8_kuil_dan_monumen_lumina.png`), **Lembar Ikhtisar 4×2** (`overview_8_panorama_50deg.png`), **Master Showcase #6** (`comparison_5villages_and_capital_50deg.png` 16/16 tajam), **Master Showcase #7** (`comparison_5city_districts_50deg.png` 28/28 tajam), **`55/55` Anti-Blur Guard**, **`83/83` cahaya malam bangunan**, **`63/63` asap cerobong `z=8`**, **`0` celah walk-behind `RoofFadeArea`**, serta **Alat Visual #18** (`Peta_Lini_Masa_Bab1_sampai_5_Lumina.html` — `44` passage Simulasi/Twine, `77` entri Wiki, `27` misi, `144` baris ikatan).
