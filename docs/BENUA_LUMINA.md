# Benua Lumina — Desain Dunia

> **Status: DISETUJUI pemilik.** Diimplementasikan bertahap mengikuti urutan bab di bagian 7. Detail yang belum dikunci (nama, musuh terakhir) tetap tanyakan pemilik.
> **Sudah dibuat (Fase 1):** prasasti lore di tiap wilayah, kincir angin Padang Angin (misi "Batas Ladang"), Danau Cermin, Kuil Penjaga Cahaya, Bab 4.
> **Fase 2:** Jalan Raya Lama, Kota Lumina (Gerbang + Balai Pemburu Tapak Senja, Distrik Pasar + Penginapan Seribu Lentera, Distrik Permukiman + Balai Dewan + Katedral + Klinik Timur, Distrik Akademi + Arsip, Kota Bawah + Dapur Umum & Gelanggang), Bab 5. Belum: Pelabuhan Danau (ada papan/pintu tertutup).
> **Fase 3 (11–16 Desember 2026):** benua baru `benua_design.json` dengan 5 desa, 5 distrik Kota Lumina, Ibu Kota Kerajaan, 6 landmark, dan 16 klaster lingkungan. Status lengkap ada di bagian **Peta 21 Wilayah Aktif** di bawah.
> **Kanon tokoh utama (2026-12-07, dikunci 2026-12-16):** Arka adalah penyintas biasa yang hanyut tanpa ingatan di Sungai Senja, **tanpa tanda ajaib di tubuh**. Satu-satunya petunjuk fisik asal-usulnya adalah **kepingan lencana kuningan kusam (bandul Ordo)** yang ikut terbawa arus.
> Mengikuti `docs/WORLD_DESIGN.md` (aturan dunia) dan `docs/GAME_DESIGN.md` (cerita & story bible).
> Lokasi bertanda ✅ sudah ada di game; 📝 usulan baru; 🔒 fondasi (disebut di lore, dibuat jauh nanti).

---

## Implementasi geografi — 11 Desember 2026

Desain terakhir di `docs/previews/benua_lumina_concept.html` kini menjadi data produksi `godot/data/world/benua_design.json`, diekspor oleh `node tools/export_continent_design.mjs`. Pesisir memakai path sumber, enam aliran sungai tersambung, dan 44 ruas mencakup jalan utama, akses landmark/kegiatan serta tiga pintasan. Skala mengikuti asumsi preview 32 piksel dunia per unit akhir; ukuran bangunan tetap asli. Lima kawasan relief relatif dan 15 zona lingkungan disimpan sebagai data; ini bukan DEM, level musuh, atau syarat misi baru.

`WorldLayout` kini menempatkan 18 wilayah pada rancangan benua. Lima scene baru: `desa_pertanian`, `desa_rempah`, `desa_ternak`, `desa_pesisir`, dan `ibu_kota`. Kota Lumina lama tetap terdiri dari lima distrik. Salju tidak dimasukkan dalam siluet benua baru; scene/portal lama tetap disimpan untuk kompatibilitas konten. Peta UI menggambar pesisir, danau, sungai, jalan, relief dan landmark dari data yang sama.

`ContinentTerrain` memuat medan penghubung dalam petak 512 px, diproses empat baris tile per frame dan dilepas saat jauh. Tile dasar 16 px memakai lumina_overworld yang ada. `ContinentSites` menghidupkan enam landmark dan 16 klaster lingkungan hanya di sekitar pemain. Jembatan pada pertemuan jalan/air memakai petak papan dari aset yang ada; tabrakan air dilepas pada dek. Batas persegi scene dan pohon penutup batas lama dilepas saat pemuatan, sedangkan portal interior tetap.

Desa pertanian mengikuti layout 1792×1536 px: enam rumah dari village.tscn, sumur ortografis 50°, penggilingan, lumbung berdinding putih dengan struktur kayu cokelat, tujuh ladang dan 19 pohon. PNG utilitas sama persis dengan sumber yang disetujui; hanya atap memudar menjadi 32%. Semua sumur baru dikenali sistem interaksi air. Bangun ulang dengan Godot headless `res://tools/build_farm_village.gd`; tiga desa lain dan ibu kota melalui `res://tools/build_continent_settlements.gd`.

Desa Pesisir (11 Desember 2026, pilihan B pemilik) berada di tepi teluk: 1792×2048 px, dua dermaga, gudang jala, rak jemur ikan, dan perahu. Desanya dipindah sekitar 1.700 px ke selatan sampai pantai; pesisir benua di sekitarnya disesuaikan paling banyak sekitar 420 px. Bangun ulang dengan `res://tools/build_fishing_village.gd`. Tiga titik pancing ada di tepi dermaga; ikan khasnya Kakap Teluk. Tiga warga tinggal dan bekerja di sana dengan sebutan umum: Nelayan Tua memancing di ujung dermaga, Penjemur Ikan menata rak, Pembetul Jala menambal jala di pantai. Mereka punya jadwal, rumah, dan obrolan singkat, tanpa quest. Posisinya di `VILLAGERS` pada skrip yang sama.

Lahan antarwilayah (pilihan B pemilik, rimbun) ditumbuhi `systems/world/continent_flora.gd`: hutan rapat, semak, alang-alang, batu, dan penghias pinggir jalan, beda untuk padang, hutan, dan rawa. Letaknya berasal dari hash koordinat dunia, jadi selalu sama. Pohon di depan pemain menjadi tembus pandang di sekitar pemain (`continent_tree.gdshader`). Pohon ini belum bisa ditebang.

Batas konten: kawasan baru memakai eksterior/aset yang tersedia. Istana dan mercusuar belum memiliki artwork khusus; peternakan memakai bebek. Klaster calon air terjun masih berupa tebing batu; rak pengasapan khusus belum ada. Selain tiga warga Desa Pesisir, tidak menambahkan interior, NPC bernama, dialog, quest, atau sejarah baru. Pin peta dari save lama direlokasi dengan penanda world_layout_version=2; koordinat lokal scene tetap.

> **Pembaruan 16 Desember 2026:** batas konten di atas sudah dilampaui oleh keputusan pemilik berikutnya. 23 Tokoh Pilar (`docs/CHARACTER_BIBLE.md`) kini terpasang di 5 desa, 5 distrik Kota Lumina, Ibu Kota Kerajaan, dan Padang Angin, lengkap dengan dialog bercabang dan jadwal 24 jam.
> **Ekspansi Bioma Alami Benua (16 Desember 2026):** lahan antarwilayah Benua Lumina kini terbagi menjadi **8 bioma darat alami + pesisir pantai** (0 gurun, 0 salju, 0 bioma fantasi): `grassland` (Padang Rumput Subur), `flower_meadow` (Padang Bunga & Herba), `woodland` (Rimba Hutan Lebat), `autumn_woods` (Hutan Gugur Keemasan dengan maple amber, merah tembaga, dan birch perak emas), `pine_highlands` (Dataran Tinggi Pinus & bukit granit sejuk), `golden_steppe` (Sabana Keemasan dengan pohon ek payung & alang-alang emas), `river_valley` (Lembah Sungai Subur berjajaran willow & gelagah), `wetland` (Rawa & Lahan Basah), serta `coastal` (Pesisir Teluk Kelapa). Masing-masing memiliki **atlas tekstur ubin rumput `16×16` (`continent_biome_grass.png`) & jalan tanah `16×16` (`continent_biome_roads.png`)** + overlay lantai `GroundDeco` via `continent_ground_biome.gdshader` (dither pixel-art Bayer 4×4, meluruh mulus di tepi scene permukiman), flora & pohon 8-frame khas di `continent_flora.gd`, atmosfer split-toning di `atmosphere_controller.gd`, partikel angin di `continent_biome_fx.gd`, **ambien & BGM reaktif bioma** di `audio_manager.gd`, **satwa liar dinamis & 10 Micro-POI eksplorasi alami** di `continent_biome_wildlife.gd`, serta tampilan warna kartografi di `world_map_canvas.gd`.

---

## Peta 21 Wilayah Aktif — 16 Desember 2026

Daftar ini mengikuti `WorldLayout` dan `godot/data/world/benua_design.json`. Semua ID scene dipakai sebagai kunci tetap oleh save, misi, dan Peta Benua.

| Kelompok | ID scene | Nama tampilan | Isi kunci & tokoh |
| --- | --- | --- | --- |
| Desa | `village` | Desa Lumina | Pohon Induk & kristal terbesar, Tetua Bram, Bu Rina, Pak Darto, Penjaga Desa, Galih |
| Desa | `desa_pertanian` | Desa Pertanian (Lumbung Barat) | Lumbung putih, tujuh ladang, penggilingan, Bu Prapti |
| Desa | `desa_rempah` | Desa Rempah | Kebun herba berundak, rak pengering, lumut lumen yang meredup, Nimas |
| Desa | `desa_ternak` | Desa Ternak (Jalur Kafilah Timur) | Padang kandang, gudang pakan, kafilah timur, Juragan Mahesa |
| Desa | `desa_pesisir` | Desa Pesisir (Dermaga Teluk) | Dua dermaga, gudang jala, ikan asap, kabar Benua Timur, Nahkoda Pandu |
| Kota Lumina | `kgate` | Gerbang Kota Lumina | Kapten Bratasena, **Balai Pemburu Tapak Senja** (Ketua Baskara, Tantri, Lingga, Dirga, Damar, Yuda) |
| Kota Lumina | `kpasar` | Distrik Pasar | Serikat Dagang, Saudagar Prawira, Balai Lelang Bastian, **Penginapan Seribu Lentera (Bu Laras)** |
| Kota Lumina | `kpermukiman` | Distrik Permukiman & Balai Dewan | Wakil Dewan Widya, Katedral Lumina (Uskup Vaelen), Klinik Timur (Perawat Kenanga) |
| Kota Lumina | `kakademi` | Distrik Akademi & Arsip | Rektor Seno, Kinanti, Arsiparis |
| Kota Lumina | `kbawah` | Kota Bawah | Kang Jati, Dapur Umum Guru Lestari, Arena |
| Kerajaan | `ibu_kota` | Ibu Kota Kerajaan | Ratu Wali Nirmala, Garda Surya (Ksatria Wira), Panglima Gandewa, Bendahara Dananjaya, Pangeran Cakra, Duta Soraya |
| Alam | `training_glade` | Arena Latihan Desa | Boneka latihan, ronda Penjaga Desa |
| Alam | `forest` | Hutan Lumina | Zona tebang tepi utara, jejak gerobak Bab 1D, Pemburu Raka |
| Alam | `deepwood` | Hutan Dalam & Reruntuhan Aurel | Bekas markas Kapten Bandit, Sambo, pualam Aurel |
| Alam | `river` | Jalur Sungai Senja | Tempat Arka terdampar, Pak Teguh |
| Alam | `lake` | Danau Cermin & Kuil Penjaga Cahaya | Pendeta Elian, Nenek Ratih, altar berlekuk lencana |
| Alam | `meadow` | Padang Angin & Kincir Pak Joko | Kincir gandum Pak Joko di Padang Angin, sengketa ladang, Pengintai Lintang |
| Alam | `cave` | Gua Batu | Tambang tua Ordo, Golem Purba, gerbang rel ke Lembah Besi |
| Alam | `swamp` | Rawa Senja | Menara Morgath, Pertapa Sura, totem pemurni |
| Alam | `snow` | Puncak Beku | Wilayah puncak dataran tinggi bersalju khusus (akses celah utara Padang Angin, di luar dataran rendah benua utama): Naga Es Kryos, Penjaga Nila, obor & relief kuno |
| Alam | `road` | Jalan Raya Lama | Penghubung desa-desa selatan dengan Kota Lumina, cabang lapangan Balai Pemburu |

**6 landmark benua** (`continent_sites.gd`): `ruins` Reruntuhan Kota Kuno Aurel (pedalaman), `tower` Menara Pengawas Runtuh (akses Hutan Dalam), `stones` Lingkar Batu Rimba (inti rimba), `fort` Benteng Sendaru Terbengkalai (tepian rawa / celah tenggara), `lighthouse` Mercusuar Tua Tanjung Timur (pesisir timur), `tree` Pohon Raksasa Peralihan (antara hutan & padang). Ditambah **16 klaster lingkungan** (pinggiran permukiman, tempat singgah, penemuan, tujuan alam, aktivitas) sebagai bahan *environmental storytelling*.

### Tiga benang merah yang mengikat 21 wilayah

1. **Pangan & Pajak:** wajib militer dan ransum Panglima Gandewa serta tagihan Bendahara Dananjaya menekan Bu Prapti (`desa_pertanian`) dan Pak Joko (`meadow`). Saudagar Prawira menimbun stok dan mengikat utang Wakil Dewan Widya. Bu Prapti menyelundupkan sebagian gandum ke Kang Jati dan Guru Lestari (`kbawah`), sementara Pangeran Cakra yang menyamar melacaknya.
2. **Rantai Serpihan Kristal:** Galih (`village`) mencatat rute pinggiran untuk makelar Prawira (`kpasar`). Juragan Mahesa (`desa_ternak`) meloloskan peti gelap lewat jalan tikus timur, menghindari Kapten Bratasena (`kgate`). Widya terpaksa menerbitkan izin jalur cepat, Dananjaya merestui kuota bayangan demi baja dan obat, lalu Nahkoda Pandu (`desa_pesisir`) menerima uang sandar sekoci malam menuju kapal Duta Soraya (Benua Timur).
3. **Rahasia Segel, Ekologi & Ilmu:** Nimas (`desa_rempah`) menemukan lumut lumen dan bunga lentera mati saat serpihan dikeruk. Kinanti (`kakademi`) mencocokkan datanya dengan temuan Arka, laporan Pengintai Lintang (`meadow`), dan buku gerbang Bratasena, berhadapan dengan arsip terkunci Rektor Seno dan *Sumpah Sunyi* Ratu Wali Nirmala (`ibu_kota`). Balai Pemburu Tapak Senja dan Garda Surya menjaga jalan dari monster yang makin gelisah.

**Penceritaan lingkungan:** ketiga benang ini wajib terlihat tanpa dijelaskan: karung tanpa nomor di lumbung barat, bekas roda gerobak malam di jalan tikus timur, sekoci tanpa bendera di dermaga selatan, lumut lumen yang padam di kebun Nimas, lentera kota yang redup di sektor timur, dan papan kontrak berlembar merah di Balai Pemburu.

---

## 1. Gagasan inti: kristal adalah paku segel

Satu ide yang mengikat geografi, ekonomi, dan misteri utama:

**Kristal-kristal Lumina yang tersebar di benua sebenarnya adalah paku segel** yang ditanam para Penjaga Cahaya untuk mengunci "Yang Tertidur di Bawah Akar". Akar makhluk itu menjalar di bawah seluruh benua, dan setiap kristal menahan satu bagiannya.

Akibatnya:
- **Geografi:** tempat-tempat penting tumbuh di dekat kristal, karena kristal membuat tanah subur, air jernih, dan malam terang. Desa Lumina berdiri di sekitar kristal terbesar.
- **Ekonomi:** serpihan kristal sangat berharga dan diperdagangkan sampai ke benua lain.
- **Konflik:** menambang dan menjual serpihan kristal ikut melemahkan segel. Awalnya ini terlihat seperti masalah dagang biasa, dan baru belakangan terungkap terhubung dengan misteri utama.
- **Ending perang besar:** pasukan bayangan keluar lewat kristal-kristal yang paling rusak. Lokasi-lokasi yang pemain kenal menjadi front perang.

---

## 2. Sejarah singkat benua

| Zaman | Peristiwa | Jejak yang bisa ditemukan pemain |
| --- | --- | --- |
| Zaman Akar (± 1.000 tahun lalu) | Makhluk di bawah akar bangkit. **Kerajaan Aurel**, ibu kota lama benua, runtuh. Terjadi **Perang Akar**. | Reruntuhan Aurel di dalam hutan, Benteng Sendaru, relief di kuil |
| Zaman Penjaga | Ordo **Penjaga Cahaya** menanam kristal-kristal segel. Penduduk yang selamat membangun **Kota Lumina** jauh dari pusat akar. | Kuil Penjaga Cahaya, prasasti di dekat setiap kristal |
| Zaman Dagang (± 200 tahun lalu) | Jalur dagang tumbuh. **Serikat Dagang** di Simpang Rantau menjadi kuat, dan serpihan kristal mulai dijual. | Lembah Besi, Teluk Karang, catatan dagang |
| 16 tahun lalu | Segel di bawah Desa Lumina retak. **Selene**, Penjaga Cahaya terakhir, menyegel ulang lalu menghilang. Sebelumnya ia menitipkan seorang anak kecil beserta **kepingan lencana Ordo** untuk dijauhkan ke selatan; rombongan pengantar tercerai-berai dalam badai. | Pengakuan Tetua Bram (Bab 4), lencana kuningan Arka |
| Sekarang | Kristal meredup, monster mengamuk, harga pangan naik, dan "suara" menghasut orang-orang yang hatinya retak. Serpihan kristal mengalir ke Benua Timur. | Prolog–Bab 5 (sudah ada) |

Perang Akar adalah **gema dari ending**: perang besar di akhir game mengulang sejarah, dan kali ini pemain yang menentukan hasilnya.

---

## 3. Peta geografis (kasar)

```text
                    [Pegunungan Tulang Naga]
          Tapal Salju 📝 ── Puncak Beku ✅          Lembah Besi 📝
                              │                       │
   Kota Lumina 📝             │                  Gua Batu ✅
   (barat laut, di            │                       │
    tepi Danau Cermin)        │                       │
        │                     │                       │
   Kuil Penjaga ── Desa Lumina ✅ ── Padang Angin ✅ ── Simpang Rantau 📝 ── Teluk Karang 📝
   Cahaya 📝 (pulau     │  (Pohon Induk     (persimpangan,     (kota dagang)        (kota pelabuhan)
   di danau)            │   + kristal)       Kincir Pak Joko ✅)                            │
                        │                        │                                Desa Pesisir ✅
                  Hutan Lumina ✅               Rawa Senja ✅ ── Sungai Senja ──────────┘
                  └ Hutan Dalam:              Benteng Sendaru 📝
                    Reruntuhan Aurel 📝       (celah tenggara)

                       Wilayah Rahasia: ???
```

> Peta teks di atas adalah konsep awal. Tata letak produksi mengikuti `benua_design.json` (lihat **Peta 21 Wilayah Aktif**): Kota Lumina ✅, Kuil Penjaga Cahaya ✅, Padang Angin ✅, dan **Desa Pesisir ✅** (`desa_pesisir`). Empat permukiman baru (Desa Pertanian, Desa Rempah, Desa Ternak, Ibu Kota Kerajaan) dan enam landmark belum tergambar di diagram ini. Simpang Rantau, Teluk Karang, Lembah Besi, dan Tapal Salju tetap 📝/🔒 dan baru muncul lewat kabar, catatan, dan barang.

- **Sungai Senja** mengalir dari Puncak Beku melewati Rawa Senja ke laut di teluk Desa Pesisir. Karena itu, kerusakan di hulu terasa sampai ke hilir.
- **Jalan Raya Lama**, peninggalan Kerajaan Aurel, menghubungkan Kota Lumina, Desa Lumina, Padang Angin, Simpang Rantau, dan Teluk Karang. Ini tulang punggung perdagangan benua.
- Padang Angin sudah menjadi persimpangan di game. Usulan ini memberinya alasan: ia memang simpul jalan raya.

---

## 4. Arus ekonomi (hubungan antarlokasi)

```text
Desa Pertanian & Padang Angin ── gandum ┐
Desa Pesisir ── ikan & garam ───────────┤
Tapal Salju ── bulu, kayu cemara ───┼──► Simpang Rantau (Serikat Dagang) ──► Teluk Karang ──► benua lain
Lembah Besi ── bijih & SERPIHAN ────┘            │                               │
               KRISTAL                           ▼                               ▼
                                         Kota Lumina (pajak,          kapal membawa kabar,
                                         Akademi, pasukan)            barang asing, masalah
                                                 │
                                                 ▼
                                   Desa Lumina (bergantung pada pedagang keliling)
```

Rantai yang nanti menyambung ke cerita besar:
**Lembah Besi menambang kristal → Serikat Dagang menjualnya ke luar benua → kristal meredup lebih cepat → monster mengamuk di Desa Lumina.**

Di peta produksi, rantai ini melewati wilayah yang sudah bisa dikunjungi: jalan tikus **Desa Ternak** → izin jalur cepat di **Gerbang Kota Lumina** → gudang Serikat di **Distrik Pasar** → sekoci malam **Desa Pesisir** → kapal Benua Timur. Surat Kontrak Upeti Bab 1D adalah ujung kecil rantai yang sama: bandit penjarah dibayar makelar kota untuk mencongkel serpihan dari tambang tua.
Pemain bisa menemukan rantai ini sedikit demi sedikit, tanpa ada yang menjelaskannya sekaligus.

---

## 5. Kartu lokasi

Format setiap kartu: **fungsi, identitas, alasan ada, penghuni & mata pencaharian, sejarah, konflik lokal, hubungan, ukuran & sub-area, gameplay khas, dan perubahan saat dikunjungi ulang.**

### ✅ Desa Lumina — desa berkembang
- **Identitas:** desa yang tumbuh mengelilingi **Pohon Induk**, pohon raksasa yang akarnya memeluk kristal terbesar. Malamnya tidak pernah benar-benar gelap.
- **Alasan ada:** didirikan Penjaga Cahaya untuk menjaga kristal utama. Sebagian besar penduduknya sudah lupa tujuan awal itu.
- **Penghuni:** petani kebun, pandai besi, pedagang kecil, dan penjaga. Hidup dari kebun, kerajinan, dan jasa bagi pelintas Jalan Raya Lama.
- **Konflik lokal (non-utama):** desa makin sepi karena pemuda pindah ke Kota Lumina. Bu Sari kesulitan stok karena pedagang keliling jarang datang.
- **Ukuran:** sekarang 1024×712, terlalu kecil untuk "desa berkembang". Usulannya diperluas menjadi ±1600×1100 dengan bagian **Alun-alun & Pohon Induk**, **permukiman**, **ladang**, **makam tua**, dan **jalan dagang**.
- **Kunjungan ulang:** pedagang kembali setelah jalan aman. Setelah Bab 4, makam tua mendapat makna baru. Saat perang, desa menjadi markas.

### ✅ Hutan Lumina — wilayah alam luas
- **Identitas:** hutan yang **bercahaya di malam hari** karena lumut lumen tumbuh dari sisa cahaya Kerajaan Aurel yang terkubur di bawahnya.
- **Penghuni:** pemburu seperti Raka, pengumpul jamur, dan pondok penjaga hutan.
- **Konflik lokal:** pemburu dan pengumpul berselisih soal wilayah. Ada pemburu gelap dari kota yang mengambil lumut lumen untuk dijual.
- **Ukuran & sub-area:** **Hutan Selatan** (yang sekarang), **Jalur Sungai**, **Hutan Dalam**, dan **Reruntuhan Aurel** 📝 di jantung hutan.
- **Gameplay khas:** navigasi malam memakai cahaya lumut, berburu, dan lore di reruntuhan.

### ✅ Padang Angin & Kincir Pak Joko — persimpangan & lumbung
- **Identitas:** angin tak pernah berhenti. Kincir Pak Joko di Padang Angin bersama Desa Pertanian menjadi lumbung gandum utama yang memberi makan Kota Lumina.
- **Alasan ada:** tanah datar subur di simpul Jalan Raya Lama.
- **Konflik lokal:** keluarga Joko berebut lahan dengan petani pendatang yang disponsori Serikat Dagang. Bandit pengacau merusak panen.
- **Ukuran:** padang luas (1440×1040) lengkap dengan kincir angin menara batu 50° dan ladang gandum sekitarnya.
- **Kunjungan ulang:** hasil panen berubah mengikuti musim dan cuaca. Saat perang, jalur ini menjadi koridor logistik utama.

### ✅ Gua Batu + Lembah Besi 📝 — tambang
- **Identitas:** Gua Batu sebenarnya **tambang tua yang ditinggalkan**. Golem-golemnya penjaga yang dibuat Penjaga Cahaya, bukan monster.
- **Lembah Besi** (desa penambang, di balik gua): hidup dari bijih dan **serpihan kristal**.
- **Konflik lokal:** penambang butuh uang, dan Serikat Dagang membayar mahal untuk serpihan kristal. Tetua penambang sudah curiga, karena setiap urat kristal yang dibuka membuat lembah makin dingin.
- **Hubungan:** inilah sumber rantai kristal (bagian 4). Konflik ini terlihat lokal, padahal terhubung ke misteri utama.
- **Gameplay khas:** jalur bawah tanah, kereta tambang, dan investigasi.

### ✅ Rawa Senja + Desa Pesisir ✅
- **Identitas:** rawa di dataran rendah tempat Sungai Senja melambat. Menara Morgath berdiri di atas **pemukiman tenggelam** dari zaman Aurel.
- **Desa Pesisir** (`desa_pesisir`, nelayan di teluk selatan, Nahkoda Pandu): ikan, ikan asap, dan garam awet.
- **Konflik lokal:** racun dari rawa (ulah Morgath) membuat ikan di muara mati, dan nelayan menyalahkan Desa Lumina di hulu. Belakangan dermaga selatan juga disinggahi sekoci gelap pembawa peti kristal.
- **Kunjungan ulang (dunia bereaksi):** setelah Morgath kalah, air perlahan jernih dan ikan kembali ke muara. Ini payoff Bab 2 yang bisa dilihat pemain langsung.

### ✅ Puncak Beku + Tapal Salju 📝 + Pegunungan Tulang Naga 📝
- **Identitas:** pegunungan yang bentuknya seperti tulang punggung naga. Legenda setempat menyebut Kryos tidur di sana sejak Perang Akar.
- **Tapal Salju** (desa pegunungan, rumah Penjaga Nila): penggembala kambing salju, penebang cemara, dan pemandu celah gunung.
- **Konflik lokal:** pemuda ingin pindah ke kota. Celah gunung tertutup badai sehingga dagang terputus.
- **Kunjungan ulang:** setelah Kryos ditenangkan bersama Penjaga Nila, celah terbuka dan dagang dengan Lembah Besi pulih. Relief di obor kuno memahat Selene memegang lencana Ordo yang bentuknya sama persis dengan kepingan lencana kuningan milik Arka (foreshadowing).

### ✅ Kota Lumina — kota besar (5 distrik aktif)
- **Identitas:** "Kota Seribu Lentera", dibangun penyintas Kerajaan Aurel di tepi Danau Cermin. Di sinilah pusat Dewan dan **Akademi Cahaya**.
- **Hubungan cerita:** Tetua Bram dulu mengajar di Akademi bersama Rektor Seno; Morgath murid yang mereka usir karena sihir terlarang (sesuai dialog Bab 2). Arsip Akademi menyimpan catatan tentang Penjaga Cahaya dan Selene.
- **Area aktif:** `kgate` **Gerbang & Jembatan Danau** + **Balai Pemburu Tapak Senja**, `kpasar` **Distrik Pasar**, `kpermukiman` **Permukiman & Balai Dewan**, `kakademi` **Distrik Akademi & Arsip**, `kbawah` **Kota Bawah** (kumuh). **Pelabuhan Danau** masih 📝.
- **Konflik lokal:** Dewan versus Serikat Dagang soal pajak. Kota Bawah kekurangan pangan karena pasokan Desa Pertanian dan Padang Angin terganggu.
- **Ukuran:** 5–7 area, masing-masing ±1600×1200. Ini harus jadi momen "dunia ternyata besar".

### 📝 Simpang Rantau — kota dagang
- **Identitas:** kota perempatan dengan gudang-gudang besar dan bendera serikat, tempat semua barang benua bertemu.
- **Konflik:** kekuasaan Serikat Dagang, penyelundupan serpihan kristal, dan persaingan antar-serikat.
- **Gameplay khas:** investigasi, menyamar, pilihan memihak siapa, dan ekonomi (harga berubah).

### 📝 Teluk Karang — kota pelabuhan
- **Identitas:** satu-satunya pelabuhan besar menuju benua lain. Penuh pelaut asing, bahasa campur, dan kabar dari luar.
- **Fungsi cerita:** pintu foreshadowing benua lain. Kapal yang membawa serpihan kristal keluar juga membawa kabar bahwa kristal di benua lain pun meredup.
- **Area:** dermaga, pasar ikan, gudang serikat, distrik pelaut, dan mercusuar.

### ✅ Kuil Penjaga Cahaya — lokasi khusus (padat makna)
- **Identitas:** kuil di pulau kecil di Danau Cermin. Hanya bisa dicapai saat air surut atau lewat jalan rahasia.
- **Isi:** altar kristal dengan lekukan mekanisme berbentuk lencana (Pendeta Elian mencocokkan lencana kuningan Arka di sini), relief sejarah Perang Akar, dan kamar Selene yang terkunci (📝).
- **Gameplay:** puzzle + lore, **tanpa boss.** Cocok untuk Bab 4 (investigasi).

### ✅ Reruntuhan Aurel — lokasi khusus (landmark `ruins` + sisi utara Hutan Dalam)
- **Identitas:** sisa ibu kota lama di dalam Hutan Dalam, ditelan akar raksasa.
- **Gameplay:** eksplorasi + environmental storytelling. Pemain melihat akar yang terlalu besar untuk pohon biasa (tanpa penjelasan).

### ✅ Benteng Sendaru — lokasi khusus (eksterior landmark `fort` ✅, sub-area 📝)
- **Identitas:** benteng dari Perang Akar di celah tenggara, kini dihuni bandit dan hantu prajurit.
- **Area:** gerbang, halaman, barak, ruang komando, penjara, dan bawah tanah.
- **Fungsi cerita:** saat ending, benteng ini **dipulihkan menjadi garis depan perang besar.** Sejarahnya terulang.

### ✅ Desa Pertanian, Desa Rempah, Desa Ternak — tiga desa baru
- **Desa Pertanian** (`desa_pertanian`, Bu Prapti): lumbung putih, tujuh ladang, penggilingan. Pemasok gandum utama Kota Lumina; paling terhimpit pajak dan ransum.
- **Desa Rempah** (`desa_rempah`, Nimas): kebun berundak dan rak pengering. Lumut lumen dan bunga lentera di sini jadi bukti ekologis pertama bahwa pengerukan kristal mematikan alam.
- **Desa Ternak** (`desa_ternak`, Juragan Mahesa): padang kandang dan pos kafilah timur. Pintu masuk jalan tikus peti kristal gelap.

### ✅ Ibu Kota Kerajaan — pusat takhta (`ibu_kota`)
- **Identitas:** Pelataran Istana dan Garda Surya. Ratu Wali Nirmala memegang *Sumpah Sunyi* warisan penyintas Aurel.
- **Konflik:** stabilitas versus kebenaran: pajak dan wajib militer Gandewa, kuota ekspor bayangan Dananjaya, rasa ingin tahu Pangeran Cakra, dan Duta Soraya yang membeli kristal karena negerinya sendiri mulai padam.
- **Fungsi cerita:** bayangan kebijakan di Bab 5, ditemui langsung di Bab 6–7.

### ✅ Balai Pemburu Tapak Senja — organisasi (`kgate`, cabang `meadow`/`road`)
- **Identitas:** serikat pemburu netral ("bukan tameng Istana, bukan anjing Saudagar") pimpinan Ketua Baskara, dengan peringkat Besi → Perunggu → Perak → Surya.
- **Fungsi cerita:** wajah kerja sama di dunia luar. Arka bergabung sebagai pemburu biasa yang naik peringkat, bukan pahlawan terpilih.

### Wilayah Rahasia — ???
- Tetap misteri. Satu-satunya petunjuk untuk agent: tempat ini **ada di bawah sesuatu yang dilihat pemain setiap hari**, dan alasannya disembunyikan adalah **sengaja disegel**. Jangan didefinisikan tanpa persetujuan pemilik.

### 🔒 Benua lain
Hanya muncul lewat kabar, barang, dan NPC di Teluk Karang: Benua Barat, Benua Timur, Kepulauan Selatan, Benua Utara, dan Wilayah Terlarang. Satu benang yang disarankan: **pembeli utama serpihan kristal berasal dari Benua Timur.** Alasannya belum diungkap.

---

## 6. Skala dibanding sekarang

| Lokasi | Sekarang | Usulan |
| --- | --- | --- |
| Desa Lumina | 1 peta 1024×712 | 1 peta ±1600×1100 (5 bagian) |
| Desa kecil (Pertanian, Rempah, Ternak, Pesisir, Tapal Salju) | — | 1 peta ±1000×800 s/d 1792×2048 |
| Lembah Besi | — | 1 peta ±1300×1000 + tambang |
| Hutan Lumina | 1 peta 1280×1200 | 4 zona |
| Kota Lumina | — | 5–7 area ±1600×1200 |
| Simpang Rantau / Teluk Karang | — | 3–4 area per kota |
| Kuil / Reruntuhan | — | kecil tapi padat (2–4 ruang) |
| Benteng Sendaru | — | 6 sub-area |

---

## 7. Urutan dunia terbuka (pemain merasa "dunianya ternyata besar")

1. **Prolog–Bab 3 (sudah ada):** Desa Lumina dan alam sekitarnya. Petunjuk asal-usul Arka hanya lewat benda fisik: kepingan lencana kuningan, Surat Kontrak Upeti, prasasti Gua Batu, dan relief obor Puncak Beku.
2. **Bab 4 (investigasi, tanpa boss, sudah ada):** Kuil Penjaga Cahaya, kesaksian Nenek Ratih, dan pengakuan Tetua Bram. Memperkenalkan nama "Penjaga Cahaya" dan Selene.
3. **Bab 5 (perjalanan, sudah ada):** Jalan Raya Lama menuju **Kota Lumina**, momen kota besar pertama: Gerbang & Balai Pemburu, Distrik Pasar, lalu Arsip Akademi. Tiga gulungan arsip membuka tiga benang merah yang mengikat 5 desa, Kota Lumina, dan Ibu Kota Kerajaan.
4. **Bab 6 (konflik sosial/ekonomi):** Lembah Besi dan Simpang Rantau. Rantai serpihan kristal terungkap. Pilihan pemain: membela penambang atau menghentikan tambang.
5. **Bab 7 (dunia melebar):** Teluk Karang dan Desa Pesisir. Kabar dari benua lain datang.
6. **Menjelang akhir:** Benteng Sendaru dipulihkan, sekutu dikumpulkan, lalu **perang besar**.

---

## 8. Keputusan

- Disetujui: kristal = paku segel, nama-nama lokasi, urutan bab.
- Disetujui 2026-12-07 (dikunci 2026-12-16): Arka bukan tokoh terpilih. Tidak ada tanda di tubuhnya; petunjuk asal-usul hanya kepingan lencana kuningan Ordo. Musuh Bab 1 adalah komplotan Bandit Penjarah biasa.
- Disetujui 2026-12-16: 21 wilayah aktif + 6 landmark + 16 klaster lingkungan, diikat tiga benang merah (Pangan & Pajak, Rantai Serpihan Kristal, Rahasia Segel & Ilmu).
- Masih terbuka: Siapa musuh terakhir (wajah dari makhluk di bawah akar)? Ini masih terbuka dari diskusi sebelumnya.
