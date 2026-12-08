# Jurnal & Catatan Diskusi Cerita — Legenda Lumina

> Dokumen ini dikelola bersama antara pemilik proyek dan **Story Agent**.
> Berisi catatan ide, riset narasi, keputusan plot, rancangan bab baru, dan draf dialog sebelum diimplementasikan ke kode game (`src/data/story.js`, `src/data/quests.js`, `src/npc/`, dll).
>
> **Aturan Tetap:**
> - Ikuti prinsip 3 lapis tujuan (Immediate, Mid-term, Long-term) dari `docs/GAME_DESIGN.md`.
> - Jaga konsistensi dengan `docs/BENUA_LUMINA.md` dan `docs/DUNIA_FANTASI.md`.
> - **Jangan pernah membahas atau membocorkan isi `docs/SPOILER_ENDING.md` dengan pemilik.**

---

## Ringkasan Status Cerita Saat Ini (Baseline)

- **Status Narasi**: **PROLOG – BAB 5 TERINTEGRASI PENUH DI GODOT 4.7.2**
  - Seluruh alur awal (*Survival* terdampar di Sungai Senja + kehidupan membumi di Desa Lumina + serbuan Pemburu Budak + sumpah di makam Mila) telah dirangkai secara logis dan kanonik dengan misteri Benua Lumina (`docs/BENUA_LUMINA.md`, `docs/GAME_DESIGN.md`, `docs/DUNIA_FANTASI.md`): kristal sebagai paku segel, Gua Batu, Morgath di Rawa Senja, Naga Es Kryos di Puncak Beku, investigasi tanpa bos di Kuil Penjaga Cahaya & Danau Cermin, pilihan pemain saat menghadapi Tetua Bram, hingga perjalanan ke Kota Lumina dan Arsip Akademi Cahaya.
  - Mode **Eksplorasi Bebas (`story_stage == 0`)** tetap dipertahankan sebagai awal default agar pemain bebas berkeliling atau memulai Prolog kapan saja lewat **Pak Teguh** (Sungai Senja) maupun tombol **Mulai Cerita (Prolog)** di Menu Jeda.
  - **Sumber data tunggal & 3 Lapis Tujuan**: `godot/core/story_database.gd` (`StoryDatabase`) + `godot/systems/story/story_manager.gd` (`StoryManager`), terhubung ke HUD, Jurnal (3 Lapis Tujuan + 11 Catatan Lore), Peta Benua, Papan Pengumuman, dan dialog reaksi NPC.
  - **Pengujian otomatis headless**: `godot/tests/test_story_and_lore.gd` dan section 17 di `godot/tests/run_tests.gd`.

---

## Log Diskusi & Keputusan Cerita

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
  - [ ] Sinkronkan interaksi dialog/rumor/papan tempelan `inn.tscn` setelah tata letak interior dari agent `inn.tscn` rampung.

### [2026-12-07] Penyelarasan Identitas MC: Penyintas Hanyut (Bukan Budak), Tanpa Tanda Khusus, & Anti-Hero-Trope
- **Status**: Disepakati — Siap Audit Menyeluruh (Prolog–Bab 5, Quest, & Dialog NPC)
- **Akar Masalah (Feedback Pemilik)**:
  - MC terasa datang seakan-akan langsung menjadi "pahlawan (*hero* / *chosen one*)" dan terlalu dominan sebagai *one-man army*.
  - Latar "mantan budak berbekas rantai" terasa berlebihan dan terlalu dramatis; pemilik ingin pembukaan yang lebih bersih dan membumi.
- **4 Pilar Keputusan Kanon Baru**:
  1. **Premis Prolog — Hanyut & Lupa Ingatan Saja (Tanpa Latar Budak/Rantai)**:
     - MC terdampar hanyut di Sungai Senja dalam keadaan lupa ingatan dan berpakaian lusuh/basah terseret arus (tanpa bekas belenggu, tanpa status tawanan/eks-budak).
     - Nama tampilan pakaian awal diubah dari *"Pakaian Tawanan"* menjadi pakaian lusuh/basah biasa.
     - Sikap waspada warga Desa Lumina di Hari 1 bersumber dari kehati-hatian wajar terhadap orang asing tanpa asal-usul yang tiba-tiba muncul, bukan ketakutan pada bekas rantai.
  2. **Musuh Bab 1 — Bandit / Perampok Hutan Biasa**:
     - Seluruh penyebutan *"Pemburu Budak"* / *"Kapten Pemburu Budak"* diganti menjadi **Bandit / Perampok Hutan** biasa yang menjarah lumbung/desa dan menyandera/menculik warga (aset tenda, gerobak, kerangkeng, dan bos tetap terpakai tanpa membuang aset).
     - Konflik mereka murni ancaman lokal yang kebetulan terjadi saat MC tinggal di desa — bukan urusan masa lalu MC.
  3. **Tanpa Tanda Fisik Khusus (*No Chosen-One Mark*)**:
     - Menghapus seluruh konsep "tanda cahaya / tanda khusus di pergelangan tangan MC" agar MC tidak terasa seperti tokoh terpilih secara takdir/darah.
     - Keterlibatan MC pada misteri kristal/reruntuhan di bab-bab berikutnya harus lahir dari rasa ingin tahu, kebutuhan bertahan hidup, petunjuk fisik/catatan nyata, atau dorongan pribadi — bukan karena tanda ajaib di tubuhnya.
  4. **Posisi MC — Orang Biasa & Penyintas (Bukan *One-Man Army* / Pahlawan)**:
     - Motivasi MC bersifat personal dan membumi (bertahan hidup, mencari tahu jati diri, membalas kebaikan personal), bukan misi suci menyelamatkan dunia.
     - Dalam konflik berbahaya (serbuan malam, pelacakan markas bandit, hingga ancaman besar di bab lanjut), MC tidak mendominasi sendirian: ia butuh bantuan, pengalihan, atau kerja sama tokoh lain (Penjaga Desa, Pemburu Raka, warga, dll.).
     - Dialog NPC, Jurnal 3 Lapis, quest sampingan, dan papan pengumuman tidak boleh memuja MC sebagai "pahlawan" atau menjadikan MC pusat semesta.
- **Tindak Lanjut (Tahap Audit Story)**:
  - [ ] Audit menyeluruh lintas file (Prolog–Bab 5 `story_manager.gd`, `story_database.gd`, `quest_database.gd`, `lumina.csv`, `data/dialogues/`, serta konsistensi lore `BENUA_LUMINA.md`) untuk memetakan semua kalimat/adegan yang masih mengandung: (a) referensi budak/rantai/tawanan, (b) referensi tanda khusus di tubuh MC, dan (c) nada *hero* / *chosen one* / *one-man army*.
  - [ ] Presentasikan daftar temuan & rencana perubahan per bab ke pemilik sebelum mengeksekusi penulisan ulang.

### [2026-12-06] Perombakan Pacing Bab 1A (3 Hari Nyata di Desa) & Kurva Kepercayaan Ganda (Bab 1A–1D)
- **Status**: Disepakati & Diimplementasikan ke Godot
- **File Kode**: `godot/core/story_database.gd`, `godot/systems/story/story_manager.gd`, `godot/systems/world/readable_prop.gd`, `godot/ui/hud.gd`, `godot/ui/journal_menu.gd`, `godot/ui/world_map.gd`, `godot/tests/test_story_and_lore.gd`
- **Akar Masalah yang Diperbaiki (Feedback Pemilik)**:
  - Sebelumnya MC tiba di Desa Lumina, pungut 3 kayu bakar, ketemu Mila 1 kali, lalu langsung diserbu Pemburu Budak & Mila tewas di malam pertama (< 2 menit di desa).
  - Warga desa & Tetua Bram terlalu cepat memercayai orang asing berbekas rantai seolah langsung jadi orang kepercayaan/pahlawan desa.
- **Struktur 3 Hari Nyata Bab 1A (Stage 3–6 dengan `ch1a_day = 1..3`, kompatibel mundur 100% dengan `story_stage 0..18`)**:
  1. **Hari 1 — "Orang Asing Berbekas Rantai" (`stage 3 → 4 → 5`, `ch1a_day = 1`)**:
     - Warga (Penjaga Desa, Pak Darto, Pak Besi) bersikap dingin/waspada melihat bekas rantai. Tetua Bram tegas memberi izin berteduh bersyarat 3 ikat kayu bakar.
     - Setelah 3 kayu diserahkan, Bram hanya mengakui MC mau kerja keras dan memberi baju bersih agar warga tidak takut, lalu menyuruh beristirahat tanpa langsung akrab.
     - **Momen Mila #1 (Sapaan Malu-Malu)**: Mila yang polos & penasaran menyapa singkat dari dekat sumur, memberi sisa roti hangat, lalu pamit cepat sebelum dicari Ibu Lina (belum langsung memanggil "kakak di desa").
     - **Malam Hari 1 TENANG**: Istirahat di lentera gubuk memajukan hari (`world_day += 1`, pagi cerah `07:30`) tanpa serbuan — pemain benar-benar merasakan ketenangan pertama bebas dari rantai.
  2. **Hari 2 — "Ronda Pinggir Desa, Latihan Tempur & Firasat Bandit" (`stage 5`, `ch1a_day = 2`)**:
     - **Penjaga Desa (`npc_guard_name`)** di gerbang selatan masih skeptis tapi butuh tenaga ekstra karena suara aneh di perbatasan selatan. Ia menguji kemampuan tempur dasar MC pada **Boneka Latihan (`Ch1APracticePost`)** (uji ayunan & kuda-kuda) lalu meminta mengecek 2 jejak mencurigakan di pinggir selatan desa (**Bekas Sepatu Bot Berat** & **Puntung Obor Asing**).
     - **Firasat Halus (*Foreshadowing*) + Pemburu Raka**: Usai kedua jejak dicek, **Pemburu Raka** muncul mengonfirmasi jejak serupa di jalur hutan selatan. Penjaga sempat curiga apakah MC membawa masalah, namun Raka membela secara objektif dan Penjaga mulai menghargai teknik MC (`+15 G`, `+1 Ramuan`, `+20 EXP`).
     - **Momen Mila #2 (Sore Hari 2 — Cerita Pita Merah)**: Mila menunggu dekat sumur, bercerita tentang **pita merah peninggalan ibunya** sebagai tanda berani, dan mengajak MC berjanji pergi ke tepi sungai besok.
     - **Malam Hari 2 TENANG**: Pemain bebas menjelajahi desa dulu (reaksi warga mulai melunak), lalu beristirahat menuju pagi Hari ke-3 (`world_day += 1`, `08:00`, `stage = 6`, `ch1a_day = 3`).
  3. **Hari 3 — "Mulai Diterima Warga" → Sore Hangat → Malam Badai (`stage 6 → 7`, `ch1a_day = 3`)**:
     - **Tetua Bram** menyampaikan permintaan maaf atas sikap ketusnya di Hari 1 dan menerima MC sebagai bagian keseharian desa ("anggap gubuk itu tempat tinggalmu" — sekadar diterima sebagai tetangga, **belum** jadi orang kepercayaan/pahlawan).
     - **Momen Mila #3 (Sore Hari 3)**: Mila ceria membawakan roti hangat perayaan, baru di sini mengucapkan *"rasanya aku beneran punya kakak di desa sekarang"*, dan mengingatkan janji besok pagi ke sungai sebelum langit sore mendung.
     - **Malam Hari 3 (Bab 1B — Stage 7)**: Baru di malam hari ketiga hujan badai turun dan Pemburu Budak menyerbu, membuat pengorbanan Mila & ikatan pita merah di Bab 1C jauh lebih menyayat hati.
- **Kurva Kepercayaan Ganda (Bab 1D → Bab 2)**:
  - **Stage 9 (Awal Bab 1D)**: Tetua Bram & desa awalnya **ragu/melarang** MC mengejar sendirian ke hutan ("kamu baru tiga hari di sini, tunggu kurir ke Kota!"), namun MC nekat berangkat demi sumpah di makam Mila; Pemburu Raka menghormati tekad MC dan membantu melacak.
  - **Stage 11 → 12 (Akhir Bab 1D)**: BARU setelah MC pulang membawa warga desa yang selamat dari markas Kapten Pemburu Budak, Tetua Bram mengakui salah menilai dan warga memercayai MC sepenuhnya sebagai **orang kepercayaan desa**. MC sendiri yang mengajukan **Surat Kontrak Upeti** & tanda cahaya yang berkedip sebagai alasan menyelidiki Gua Batu di Bab 2 (Bram menawarkan dukungan penuh tanpa memerintah).

### [2026-12-05] Perombakan Dialog Bab 1 (1A–1D) & Panduan Visual Gubuk + Kayu Bakar
- **Status**: Disepakati & Diimplementasikan ke Godot
- **File Kode**: `godot/systems/story/story_manager.gd`, `godot/core/story_database.gd`, `godot/tests/test_story_and_lore.gd`
- **Ringkasan Perombakan Narasi Bab 1**:
  - Seluruh dialog Bab 1A (Tetua Bram & Mila), Bab 1B (Serbuan Malam Badai & aftermath), Bab 1C (Pemakaman Mila & 4 variasi ziarah), dan Bab 1D (Pemburu Raka, 2 jejak hutan, Sambo, Kapten Pemburu Budak, Kontrak Upeti, & laporan ke Tetua Bram) diubah ke gaya santai, membumi, & emosional tanpa bahasa klise/baku.
  - Perbaikan 5 bug POV orang pertama MC, serta penambahan potret & speaker langsung untuk `Mila` (`villager_petite_v7`), `Pemburu Budak` (`bandit_melee_v7`), dan `Kapten Pemburu Budak` (`bandit2_v7`).
  - Jurnal 3 Lapis (Stage 3–11) dan reaksi NPC Bab 1 (Lina, Bram, Raka, Sambo) di `story_database.gd` diselaraskan pakai `"kamu"`.
- **Peningkatan UX & Storytelling Visual Bab 1A (Permintaan Pemilik)**:
  1. **Highlight Gubuk Kosong (`HouseArka`)**: Kamera geser halus ke `HouseArka` saat Bram menyebut gubuk kosong, menampilkan 4 siku piksel emas, panah pantul, & label `"Gubuk Kosong"`.
  2. **Intip Bentuk & Kompas 3 Ikat Kayu Bakar**: 3 ikat kayu bakar piksel khusus bertali rami (`20×13` 1:1 — tidak lagi tertukar dengan gudang kayu dekorasi — lengkap dengan cincin oktagon emas di tanah & panah pantul) langsung di-spawn dalam cutscene dan kamera menyorot ikat pertama dengan bingkai siku emas + label `"Ikat Kayu Bakar"` saat Bram memberi tugas. Saat berjalan, panah kompas emas otomatis menunjuk kayu terdekat (`0/3 -> 1/3 -> 2/3`), lalu berbalik ke posisi live **Tetua Bram** saat `3/3` lengkap + tooltip progres real-time.
  3. **Panduan Lanjutan Stage 5–6**: Kamera intip + panah kompas emas mengarahkan pemain ke **Mila** di dekat sumur (Stage 5) lalu sorot `"Gubukmu"` + panah ke titik istirahat depan gubuk (Stage 6).

### [2026-12-05] Perombakan Gaya Dialog Prolog (Santai, Manusiawi, & Konsisten POV)
- **Status**: Disepakati & Diimplementasikan ke Godot
- **File Kode**: `godot/systems/story/story_manager.gd`, `godot/core/story_database.gd`
- **Ringkasan Keputusan Gaya Bahasa**:
  - Pemilik menyetujui pergeseran gaya dialog dari bahasa baku/sastra (*"kau"*, *"pakaianmu koyak"*, *"bekas belenggu"*) ke gaya **santai, membumi, dan terasa hidup** (sapaan konsisten `"kamu"` / `"aku"`, kalimat pendek dan natural tanpa kehilangan nuansa petualangan fantasi).
- **Perbaikan Spesifik Prolog (Stage 0 → 2)**:
  1. **Tawaran Pak Teguh**: Lebih ngobrol alami tanpa terasa seperti buku manual.
  2. **Bangun di Sungai Senja & Cuci Muka di Sembarang Tepi Sungai**: Memisahkan narasi batin dari petunjuk tombol `[E]`, menonjolkan rasa dingin, pusing, dan trauma rantai secara membumi. Perbaikan UX (2026-12-05): penanda awal tepi sungai dikunci di tepian Sungai Senja (`(184, 600)`, jauh dari batas Hutan Lumina sehingga tidak lagi kabur saat melintasi batas) PLUS pemain bebas mencuci muka di **sembarang tepi sungai** lewat `RiverbankWashSpot` dinamis; item survival & bandit tutorial otomatis menyesuaikan ke daratan kering di sekitar lokasi cuci muka pemain.
  3. **Bandit Pengintai Berdialog**: Diberi celetukan langsung soal bekas rantai MC + potret `bandit_melee_v7` agar musuh tutorial langsung punya tensi cerita.
  4. **Perbaikan Bug POV MC**: Menyelaraskan sudut pandang orang pertama (`"aku"`) pada monolog Arka seusai melawan bandit dan memisahkan narasi lingkungan vs monolog MC saat tiba di Desa Lumina.
  5. **Jurnal 3 Lapis (Stage 1–2)**: Diselaraskan ke sapaan `"kamu"` yang hangat dan tidak kaku.
- **Tindak Lanjut**: Siap lanjut bertahap ke Bab 1A (Desa Lumina: Tetua Bram & Mila), Dialog Quest (`quest_database.gd`), dan Celotehan Warga (`npc.gd` & `tavern_*`) sesuai persetujuan pemilik.

### [2026-12-04] Penyatuan Kanon Prolog–Bab 5, Jurnal 3 Lapis, & Pengujian Headless
- **Status**: SELESAI DIIMPLEMENTASIKAN & TERUJI HEADLESS
- **File Kode**: `godot/core/story_database.gd`, `godot/systems/story/story_manager.gd`, `godot/autoload/game_state.gd`, `godot/autoload/audio_manager.gd`, `godot/ui/hud.gd`, `godot/ui/journal_menu.gd`, `godot/ui/world_map.gd`, `godot/ui/world_map_canvas.gd`, `godot/ui/pause_menu.gd`, `godot/systems/npc/npc.gd`, `godot/systems/world/readable_prop.gd`, `godot/localization/lumina.csv`, `godot/tests/test_story_and_lore.gd`, `godot/tests/run_tests.gd`.
- **Penjembatanan Lore Tanpa Kontradiksi (0 Tokoh/Lokasi Karangan Baru)**:
  1. **Asal-usul MC & Bekas Belenggu**: Enam belas tahun silam, **Selene** (Penjaga Cahaya terakhir) menyegel ulang *"Yang Tertidur di Bawah Akar"* di bawah Desa Lumina lalu menghilang. Bayi bertanda cahaya sempat dijauhkan agar tidak diincar, namun kekacauan di jalur selatan memutus jejaknya hingga tumbuh terpisah dan jatuh ke tangan pemburu budak. Saat terdampar amnesia di Sungai Senja lalu tiba di Desa Lumina, tanda cahaya di pergelangan tangannya tertutup bekas luka belenggu besi (kemudian tertutup **pita merah Mila**) — menjelaskan secara wajar mengapa **Tetua Bram** tidak mengenalinya di awal Bab 1A.
  2. **Skala Konflik Bertumbuh (Lokal → Benua)**: Serbuan Pemburu Budak di malam badai (Bab 1B) dan pemakaman Mila (Bab 1C) dimulai sebagai tragedi lokal yang membumi. Di tenda **Kapten Pemburu Budak** di Hutan Dalam (Bab 1D), ditemukan **Surat Kontrak Upeti** pesanan pekerja paksa sekaligus penjarahan **serpihan kristal** — menautkan ancaman lokal langsung ke rantai ekonomi kristal dan melemahnya paku segel benua.
- **Peta Tahapan Cerita (`story_stage` 0–18) & Pacing**:
  - **Stage 0**: Eksplorasi Bebas (dapat memulai Prolog via Pak Teguh atau Menu Jeda).
  - **Stage 1–2 (Prolog — *Survival*)**: Terdampar di Sungai Senja → Mata Air Refleksi (penamaan) → buah liar, dahan kayu, ular tepi sungai → ke Desa Lumina lewat Hutan Lumina.
  - **Stage 3–6 (Bab 1A — *Slice-of-Life*)**: Bertemu Tetua Bram → 3 ikat kayu bakar → pakaian desa (`mc2`) → bertemu Mila (menerima **Roti Hangat** `bread_mila`) → istirahat di depan rumah.
  - **Stage 7 (Bab 1B — *Crisis Combat*)**: Malam badai hujan deras, serbuan Pemburu Budak, kematian Mila, lawan 2 Pemburu Budak → rebut **Pedang Besi** (`iron_sword`).
  - **Stage 8 (Bab 1C — *Emotional / Non-Combat*)**: Pemakaman Mila di bawah pohon rindang timur laut desa & sumpah pita merah menutupi bekas belenggu.
  - **Stage 9–11 (Bab 1D — *Tracking + Boss 1*)**: Temui Pemburu Raka & lacak 2 jejak di Hutan Lumina → serbu Markas Pemburu Budak di Hutan Dalam (Sambo + **Kapten Pemburu Budak**) → bebaskan warga, temukan Surat Kontrak Upeti, kilasan pertama tanda di tangan → lapor Tetua Bram.
  - **Stage 12–13 (Bab 2 — *Exploration + Boss 2*)**: **Gua Batu** (tundukkan **Golem Purba** & baca prasasti paku segel tambang tua) → **Rawa Senja** (Pertapa Sura + hentikan **Morgath**, mantan murid Akademi; Morgath menyebut *"Dia di bawah akar"*, Pertapa Sura menyebut nama **Selene**).
  - **Stage 14 (Bab 3 — *Journey + Boss 3*)**: **Puncak Beku** (Penjaga Nila + tenangkan **Naga Es Kryos** yang terbangun oleh bisikan bawah tanah + periksa **Relief Obor Kuno** bergambar wanita bertanda sama).
  - **Stage 15–16 (Bab 4 — *Investigasi Tanpa Boss & Pilihan Pemain*)**: Kumpulkan 2 kesaksian di **Kuil Penjaga Cahaya** (Pendeta Elian, resonansi kristal) dan tepi **Danau Cermin** (Nenek Ratih, malam 16 tahun silam) → hadapi **Tetua Bram** dengan pilihan sikap (`"confront"` vs `"gentle"`), dicatat di flag `ch4_bram_choice` dan memengaruhi dialog serta isi catatan lore.
  - **Stage 17–18 (Bab 5 — *Perjalanan Kota Besar & Arsip Tanpa Boss*)**: Susuri Jalan Raya Lama → **Gerbang Kota Lumina** (Kapten Bratasena) → Distrik Akademi → **Arsip Akademi Cahaya** (Arsiparis membuka gulungan Perang Akar / Kerajaan Aurel, catatan pengusiran Morgath, rantai perdagangan serpihan kristal Serikat Dagang, dan arah jejak terakhir Selene menuju jalur tambang timur sebagai benih Bab 6).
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
  5. `slaver_tent`: Tenda kanvas compang-camping markas kapten pemburu budak dengan tambalan kulit kasar.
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
  1. **Bukan Pahlawan Sejak Awal**: Tokoh utama adalah seorang buruh/budak kasar yang melarikan diri atau jatuh ke sungai berarus deras hingga hanyut jauh ke hilir.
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
     - **Reaksi Warga**: Di batas desa/ladang, warga atau penjaga bersikap waspada dan curiga melihat sosok orang asing berpenampilan compang-camping dengan bekas luka belenggu di tangannya.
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

### [2026-11-19] Titik Balik Krisis: Serbuan Pemburu Budak di Malam Badai (The Ruthless Raid)
- **Status**: Disepakati (Arah Gelap / Dark Fantasy)
- **Suasana & Pemicu**:
  - Terjadi setelah beberapa hari MC menikmati kehidupan damai di desa (sudah bertani, menambal atap gubuk, dan akrab dengan warga).
  - Malam hari saat hujan badai lebat dan guntur menggelegar, meredam suara langkah kaki para penyusup.
- **Peristiwa Serbuan**:
  - Desa diserang oleh komplotan bersenjata: **Pemburu Liar (Outlaw Slavers / Bandit Liar)** yang beroperasi di perbatasan hutan dan lembah liar.
  - Alasan memilih pemburu liar: Memberikan **ruang perkembangan bertahap bagi MC** (skala ancaman dimulai dari gerombolan liar jalanan yang realistis, sebelum kelak menyentuh faksi besar).
  - Mereka menyerang saat hujan badai malam, membakar lumbung hasil panen, menjarah ternak, dan memperlakukan warga desa seperti mangsa tak berdaya.
- **Kematian Karakter yang Berdampak (Emotional Death - Anak Kecil Desa)**:
  - Korban tewas adalah **seorang anak kecil desa yang polos dan yatim piatu** (misal: "Mila" / bocah kecil yang selama hari-hari awal setia mampir ke kebun samping gubuk MC membawakan roti sisa atau buah hutan, dan selalu tersenyum memanggil MC *"Kakak"*).
  - Saat badai dan jeritan terjadi, anak kecil ini berlari ketakutan mencari perlindungan ke arah MC di tengah kobaran api.
  - Sebelum MC sempat meraih tangannya, salah satu pemburu liar membabat/menikamnya tanpa belas kasihan hanya untuk menyingkirkannya dari jalan.
  - Anak itu roboh di lumpur berdarah, menghembuskan napas terakhir di pelukan MC yang membeku dalam duka dan amarah yang tak terhingga.
- **Pertarungan Hidup-Mati Pertama MC**:
  - Trauma masa lalu MC sebagai mantan budak bertabrakan langsung dengan kenyataan pahit: *ia tidak bisa lari dari kekejaman dunia.*
  - MC mengambil alat kerja kasarnya (kapak penebang kayu atau sabit ladang), menerjang para pemburu budak dalam pertempuran berdarah (*Souls-lite combat* melawan musuh manusia berpedang).
  - MC membunuh pemburu budak untuk pertama kalinya dengan tangannya sendiri, lalu merebut pedang besi pertama miliknya dari jasad musuh.
- **Dampak Pasca Serbuan (Aftermath & Call to Action)**:
  - Penyerang yang tersisa kabur ke kegelapan, berhasil menyeret dan menculik beberapa pemuda/gadis desa dalam belenggu rantai.
  - Desa hancur terbakar, rintihan duka warga menggema di tengah air hujan.
  - MC menyadari bahwa sekadar sembunyi dan hidup pasif tidak akan pernah memberinya kedamaian.
  - **Tujuan Nyata Lahir**: Mengejar rombongan pemburu liar itu ke perkemahan tersembunyi mereka di hutan/lembah, membebaskan warga yang diculik, dan membalaskan dendam darah anak kecil yang tak berdosa.

### [2026-11-19] Babak Pemakaman & Awal Pengejaran: Sumpah di Bawah Pohon (The Burial & The Vow)
- **Status**: Disepakati
- **Adegan Pemakaman Personal (Emotional Weight)**:
  - Di pagi yang dingin berselimut kabut dan abu sisa kebakaran, MC **menggali liang kubur dengan tangannya sendiri** di bawah pohon rindang di tepi batas desa.
  - MC membaringkan jasad anak kecil tersebut, menimbunnya dengan tanah basah, dan menancapkan sebilah nisan kayu sederhana atau batu kali sebagai penanda makam.
  - MC mengambil kenang-kenangan kecil (pita rambut / kain berdarah peninggalan anak itu) lalu mengikatkannya di pergelangan tangannya—tepat menutupi bekas luka belenggu besi perbudakannya.
  - Simbolisme: Pergelangan tangan yang dulu diikat rantai kepasrahan, kini diikat pita janji pelindung dan keadilan.
- **Tekad Memburu (The Pursuit Begins)**:
  - MC tidak menunggu bantuan atau membiarkan warga desa yang tua dan terluka menanggung beban ini.
  - Berbekal pedang besi rampasan dari pemburu budak yang ia bunuh semalam dan insting bertahan hidup di alam liar, MC melangkah meninggalkan desa seorang diri.
  - Misi utama babak ini: **Melacak jejak roda gerobak, patahan ranting, dan bekas darah** para pemburu liar yang mengarah ke hutan lebat dan ngarai bebatuan.

### [2026-11-19] Babak Pengejaran & Penyerbuan Sarang Pemburu Liar (The Slaver Hideout)
- **Status**: Disepakati Penuh (Final Blueprint Prolog & Bab 1 Baru)
- **Struktur Alur Gameplay & Narasi**:
  1. **Fase Pelacakan Hutan (*Tracking Phase*)**:
     - MC menyusuri hutan lebat yang basah berkabut pasca-badai.
     - Melacak jejak fisik: bekas roda gerobak yang amblas di lumpur, dahan patah, obor padam, dan ceceran kain warga.
     - Ancaman predator liar (serigala/anjing hutan) yang terpicu bau darah di jalan setapak.
  2. **Pos Pengintai Terluar (*The Slaver Outpost*)**:
     - Pos jaga kecil berisi 2–3 pemburu liar di sekitar api unggun perbatasan ngarai.
     - Menguji mekanik *stealth sneak attack* atau duel *Souls-lite* menjaga stamina dan jarak serang.
     - Dari pos ini, MC mengamankan kunci jeruji atau peta kasar menuju perkemahan utama mereka.
  3. **Benteng / Sarang Utama (*The Slaver Camp / Rocky Gorge*)**:
     - Berada di lembah batu tersembunyi / reruntuhan galian tambang tua.
     - Warga desa yang diculik dikurung di dalam kandang kayu/besi berlumpur, bersiap dipindahkan.
  4. **Boss Pertama: Pemimpin Pemburu Liar (*The Slaver Captain*)**:
     - **Profil**: Manusia kejam berotot kekar, beringas, bersenjata kapak berat dua tangan atau cemeti berduri.
     - **Dialog/Sikap**: Menghina MC sebagai "budak rongsokan yang berani lari dan sok jadi pahlawan".
     - **Pola Pertarungan (*Souls-lite*)**: Serangan ayunan berat bertenaga dengan jeda pemulihan (*punish window*) yang jelas untuk digulingi, cambukan jarak menengah, dan tendangan pendobrak.
  5. **Pembebasan & Penutup Babak 1**:
     - Mengalahkan sang pemimpin, membebaskan warga desa dari belenggu.
     - Di tenda pemimpin, MC menemukan dokumen kontrak upeti / daftar pesanan budak bertanda segel khusus, memberi petunjuk awal bahwa ada faksi penguasa yang lebih besar di luar sana.
     - MC memandu warga desa yang selamat kembali ke Desa Lumina, disambut haru dan rasa hormat tulus dari seluruh penduduk desa. MC kini bukan lagi "orang asing yang dicurigai", melainkan bagian tak terpisahkan dari desa.


---

## [2026-12-07] Rancangan Pacing Bab 1A: 3 Hari Membantu Warga Desa (Menebang, Bertani, Berburu)
- **Status**: Disepakati (Siap Implementasi)
- **Ringkasan Narasi & Motivasi Tokoh**:
  - Setelah tiba di Desa Lumina dari Prolog (terdampar di Sungai Senja dengan baju sobek & bekas rantai), pemain tidak langsung terburu-buru masuk ke konflik tempur besar.
  - Selama 3 hari di Bab 1A, pemain menjalani kehidupan membumi membantu warga lewat 3 aktivitas yang saling terhubung (**Menebang Pohon -> Bertani -> Berburu**) dengan benang merah membangun tempat tinggal, menyumbang pangan untuk jamuan sederhana desa, dan perlahan mengubah kecurigaan warga menjadi rasa kekeluargaan - sehingga tragedi serbuan malam badai di Bab 1B (Mila) terasa jauh lebih menusuk.
- **Prinsip Pacing (Anti-Checklist & Tidak Terburu-Buru)**:
  1. **Sebab -> Akibat**: Tiap aktivitas punya dampak nyata ke hari berikutnya (kayu -> perbaiki gubuk & tungku; hasil panen -> bahan masakan desa; buruan -> lauk & ujian lapangan).
  2. **Ruang Napas (*Breathing Room*)**: Ritme tiap hari adalah *Pagi (1 aktivitas utama) -> Siang/Sore (waktu bebas keliling desa, ngobrol dengan NPC yang sikapnya makin hangat, mancing/bengkel, momen kecil bersama Mila) -> Malam (pemain sendiri pulang ke gubuk saat siap tidur)*.
  3. **Remah Misteri (*Foreshadowing*) Bertahap**: Tiap aktivitas harian menyisipkan 1 tanda bahaya kecil yang akhirnya bermuara pada serbuan Pemburu Budak di Malam Hari 3.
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
  - [ ] Integrasikan mekanik menebang pohon (`wood_axe` + `sprout_tree.gd`) pada Hari 1 di `story_manager.gd`.
  - [ ] Tambahkan interaksi bertani ringan di area `FarmSoil` Pak Darto pada Hari 2.
  - [ ] Sambungkan misi berburu pinggir hutan bersama Pemburu Raka pada Hari 3 menuju penemuan jejak sepatu bot & transisi Bab 1B.


---

## [2026-12-07] Revisi Prolog & Bab 1: Pace Lebih Tenang & Hapus Keterkaitan Perbudakan
- **Status**: Disepakati & Diimplementasikan
- **Perubahan Kanon Narasi**:
  - **Bebas unsur perbudakan:** Seluruh unsur budak, bekas rantai besi, kerja paksa, dan *Pemburu Budak* dihapus dari Prolog hingga Bab 5.
  - **Latar awal tokoh utama:** Terdampar di tepi Sungai Senja dalam keadaan baju compang-camping, hilang ingatan akibat terbawa arus badai, dan memiliki **bekas luka bakar samar di pergelangan tangan** (yang menutupi Tanda Cahaya Ordo sampai diikat pita merah Mila).
  - **Antagonis awal:** Diganti menjadi **Bandit Pengintai**, **Bandit Penjarah**, dan **Kapten Bandit** yang merampok jalur hutan, menjarah lumbung desa, menyandera warga untuk tebusan, serta dibayar jaringan luar untuk menjarah serpihan kristal tambang tua.
- **Pacing Prolog Lebih Santai & Mengalir**:
  1. Bangun tenang di tepi Sungai Senja -> basuh muka pelan di air jernih -> suara samar memanggil nama -> pilih nama.
  2. Tarik napas dulu, mencari buah beri liar & ranting kayu sebagai bekal dan pegangan jalan.
  3. Dicegat Bandit Pengintai yang mengira MC adalah pengelana karam pembawa barang berharga.
  4. Setelah menang, melihat asap perapian yang mengepul tenang di balik pepohonan barat -> berjalan santai menuju Desa Lumina tanpa kesan panik terburu-buru -> lanjut ke **Bab 1A (3 Hari: Menebang Pohon -> Bertani -> Berburu)**.
