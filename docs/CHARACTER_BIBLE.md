# Character Bible — 15 Tokoh Pilar Legenda Lumina (Desa, Kota, & Kerajaan)

> **Status:** `[Disepakati & Terpasang di Game — 10 Peta, 15 NPC, V2 Modular, Dialog Bercabang, & Jadwal 24 Jam]`  
> **Tanggal:** 16 Desember 2026  
> **Nuansa Politik:** **Abu-abu & Realistis** — tidak ada tokoh jahat kartun maupun faksi yang sepenuhnya benar. Istana menjaga stabilitas benua, Serikat Dagang menghidupi ratusan pekerja lewat jalur kristal, Akademi menahan kebenaran demi mencegah kepanikan, Kota Bawah berjuang agar tidak kelaparan, dan lima desa berupaya bertahan hidup di tengah himpitan pajak serta perubahan alam.  
> **Acuan Lore & Visual:** Selaras dengan [BENUA_LUMINA.md](BENUA_LUMINA.md), [DUNIA_FANTASI.md](DUNIA_FANTASI.md), [ART_BIBLE.md](ART_BIBLE.md), [NPC_ROSTER.md](NPC_ROSTER.md), dan [STORY_JOURNAL.md](STORY_JOURNAL.md).  
> **Skala Visual (Rig V2 Modular):** Proporsi dewasa ±30–32 px, garis tepi gelap berwarna (bukan hitam murni), palet hangat "Senja Emas", 2–3 warna dominan per tokoh, dan **1 aksesoris ikonik** agar langsung terbaca berbeda dari warga figuran.

---

## 1. Peta Ringkas 15 Tokoh Pilar

| # | ID Usulan | Nama & Gelar | Lapisan / Scene | Faksi | Palet Dominan & Aksesoris Ikonik | Kompromi Abu-Abu Inti |
| :-: | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `npc_galih` | **Galih**, Juru Catat Angkutan Desa | Desa · `village` | Warga Desa Lumina (condong Serikat) | Biru nila · krem · tembaga — *Buku catatan kulit tembaga di sabuk* | Bocorkan rute & sketsa kristal pinggiran ke makelar Serikat demi status agen & stok desa |
| 2 | `npc_prapti` | **Bu Prapti**, Kepala Lumbung Barat | Desa · `desa_pertanian` | Paguyuban Tani Barat | Merah bata · goni · kayu tua — *Rangkaian kunci lumbung & canting kayu* | Palsukan timbangan panen demi benih desa & selundupkan gandum ke Kota Bawah |
| 3 | `npc_nimas` | **Nimas**, Peramu Kebun Rempah | Desa · `desa_rempah` | Peramu Independen | Hijau lumut · kunyit · kulit — *Tabung kaca lumut lumen hidup di pinggang* | Encerkan rempah untuk makelar kota & pernah jual lumut mutasi ke peneliti Akademi |
| 4 | `npc_mahesa` | **Juragan Mahesa**, Kepala Kandang & Kafilah | Desa · `desa_ternak` | Paguyuban Peternak & Kafilah Timur | Cokelat kulit · krem wol · marun — *Tali kekang & lonceng kuningan kafilah* | Sewakan kuda & "jalan tikus" timur bagi peti kristal gelap demi biaya pakan desa |
| 5 | `npc_pandu` | **Nahkoda Pandu**, Kepala Dermaga Teluk | Desa · `desa_pesisir` | Paguyuban Nelayan Pesisir | Biru bahari · putih garam · jati — *Teropong kuningan berikat rami di dada* | Terima uang sandar sekoci kristal malam demi kayu perbaikan perahu & beras warga |
| 6 | `npc_dewan_widya` | **Wakil Dewan Widya**, Wakil Ketua Dewan Kota | Kota · `kpermukiman` | Dewan Kota Lumina | Biru nila kusam · krem gading · kuningan — *Tusuk sanggul gading & stempel segel berantai* | Teken utang lunak Serikat + izin "jalur cepat tanpa bongkar" demi gaji gerbang & pangan |
| 7 | `npc_prawira` | **Saudagar Prawira**, Kepala Cabang Serikat Dagang | Kota · `kpasar` | Serikat Dagang | Merah anggur · krem linen · tembaga — *Lencana timbangan emas & buku kas kuningan* | Hidupkan ratusan buruh & sumbang Dapur Umum, tapi jadi motor rantai ekspor serpihan kristal |
| 8 | `npc_seno` | **Rektor Seno**, Kepala Akademi Cahaya | Kota · `kakademi` / `arsip` | Akademi Cahaya | Biru dongker · perak uban · teal pucat — *Tongkat lentera kristal redup* | Segel arsip paku kristal & rahasia 16 tahun lalu demi cegah panik massal & perang saudara |
| 9 | `npc_jati` | **Kang Jati**, Tabib Lorong & Ketua Paguyuban | Kota · `kbawah` | Paguyuban Rakyat Kota Bawah | Hijau lumut gelap · cokelat usang · terakota — *Tas selempang tabib berisi botol herba* | Kelola pangan gelap & mata-mata jalanan sambil menahan faksi muda agar tak anarkis |
| 10 | `npc_kinanti` | **Kinanti**, Asisten Peneliti Arsip & Pengukur Lentera | Kota · `kakademi` (keliling `kgate`–`kpasar`–`kbawah`) | Akademi Cahaya *(berakar Kota Bawah)* | Toska-sage · krem · cokelat tembaga — *Lensa pembesar kuningan di leher & catatan lapangan* | Susun buku data tandingan anomali kristal yang berisiko melukai mentor & Dapur Umum |
| 11 | `npc_wali_nirmala` | **Ratu Wali Nirmala**, Wali Takhta Kerajaan | Istana · `ibu_kota` | Takhta Kerajaan *(Sumpah Sunyi)* | Biru nilam gelap · krem gading · emas pudar — *Sirklet Sunyi bermata kristal redup* | Menahan kebenaran paku segel & menutup mata atas pajak keras demi beli waktu pertahanan |
| 12 | `npc_panglima_gandewa` | **Panglima Agung Gandewa**, Panglima Kerajaan | Istana · `ibu_kota` | Angkatan Bersenjata Kerajaan | Baja arang · marun kusam · kulit tua — *Pelindung bahu kiri baja ukir matahari retak* | Wajib militer keras, intai Benteng Sendaru, & rekrut bayaran di luar anggaran Dewan |
| 13 | `npc_bendahara_dananjaya` | **Bendahara Utama Dananjaya**, Penasihat Kas Istana | Istana · `ibu_kota` | Birokrasi Istana | Hijau zamrud gelap · krem · kuningan — *Rantai kunci & sempoa kuningan mini di sabuk* | Restui kuota ekspor bayangan kristal ke Benua Timur demi membeli besi, obat, & gandum |
| 14 | `npc_pangeran_cakra` | **Pangeran Cakra Mahendra**, Pewaris Takhta Lapangan | Istana · `ibu_kota` & keliling desa/Kota Bawah | Pewaris Takhta *(Independen)* | Biru sabak · cokelat pasir · gading — *Buku peta bertali merah-emas & syal longgar* | Menyamar turun lapangan, kontak jaringan Kota Bawah, & bocorkan jadwal razia pajak |
| 15 | `npc_duta_soraya` | **Duta Soraya Talin**, Utusan Dagang Benua Timur | Istana · `ibu_kota` (jalur `desa_pesisir` / Teluk Karang) | Konsorsium Pelabuhan Benua Timur | Teal laut dalam · putih pasir · tembaga — *Lentera kaca serpihan kristal hampir padam* | Memborong kristal Lumina bukan karena serakah, melainkan karena pelabuhan negerinya mulai padam |

---

## 2. Jaring Relasi Lintas 3 Lapisan (Tiga Benang Merah Utama)

Tiga konflik realistis mengikat seluruh 15 tokoh pilar dengan tokoh kanon (*Tetua Bram, Kapten Bratasena, Guru Lestari, Juru Lelang Bastian, Bu Laras, Pak Joko, Pemburu Raka, Bu Sari, Morgath, Selene*):

1. **Benang Merah Pangan & Pajak:** Tekanan pajak & ransum dari **Panglima Gandewa** dan **Bendahara Dananjaya** menekan **Bu Prapti** (`desa_pertanian`) serta **Pak Joko** → **Saudagar Prawira** menimbun stok dan memberi pinjaman ke **Wakil Dewan Widya** → **Bu Prapti** menyelundupkan sebagian gandum ke **Kang Jati** & **Guru Lestari** (`kbawah`) → **Pangeran Cakra** yang menyamar melacak "karung hilang" itu dan terjebak antara hukum dan rasa iba.
2. **Benang Merah Rantai Serpihan Kristal:** **Galih** (`village`) membocorkan rute & sketsa pinggiran ke makelar **Saudagar Prawira** → **Juragan Mahesa** (`desa_ternak`) meloloskan peti gelap lewat jalan tikus timur menghindari **Kapten Bratasena** → **Wakil Dewan Widya** terpaksa menerbitkan izin jalur cepat demi utang gaji gerbang → **Bendahara Dananjaya** menyetujui kuota bayangan demi baja/obat → **Nahkoda Pandu** (`desa_pesisir`) menerima uang sandar sekoci malam menuju kapal **Duta Soraya** (Benua Timur).
3. **Benang Merah Rahasia Segel & Ilmu:** **Nimas** (`desa_rempah`) menemukan bukti ekologis matinya lumut lumen saat kristal ditambang dan menjual sampel mutasi ke Akademi → **Kinanti** (`kakademi`) mencocokkan data Nimas + bukti Arka + buku gerbang **Bratasena** melawan arsip terkunci **Rektor Seno** (rekan lama **Tetua Bram** & pengusir **Morgath**) → yang sejalan sekaligus bertabrakan dengan *Sumpah Sunyi* **Ratu Wali Nirmala** (`ibu_kota`), sementara **Duta Soraya** diam-diam ingin bertukar catatan gejala redupnya kristal di benua seberang.

```mermaid
flowchart TB
  subgraph ISTANA["Lapisan Ibu Kota Kerajaan (ibu_kota)"]
    NIRMALA["Ratu Wali Nirmala\n(Sumpah Sunyi)"]
    GANDEWA["Panglima Gandewa\n(Wajib Militer & Sendaru)"]
    DANANJAYA["Bendahara Dananjaya\n(Neraca Dua Tinta)"]
    CAKRA["Pangeran Cakra\n(Juru Ukur Menyamar)"]
    SORAYA["Duta Soraya\n(Benua Timur Sekarat)"]
  end

  subgraph KOTA["Lapisan Kota Lumina (5 Distrik)"]
    WIDYA["Wakil Dewan Widya\n(Balai Dewan)"]
    PRAWIRA["Saudagar Prawira\n(Serikat Dagang)"]
    SENO["Rektor Seno\n(Akademi Cahaya)"]
    JATI["Kang Jati\n(Kota Bawah)"]
    KINANTI["Kinanti\n(Penyidik Arsip)"]
  end

  subgraph DESA["Lapisan 5 Desa Benua"]
    GALIH["Galih\n(Desa Lumina)"]
    PRAPTI["Bu Prapti\n(Desa Pertanian)"]
    NIMAS["Nimas\n(Desa Rempah)"]
    MAHESA["Juragan Mahesa\n(Desa Ternak)"]
    PANDU["Nahkoda Pandu\n(Desa Pesisir)"]
  end

  NIRMALA -. "tahan rahasia segel" .-> SENO
  NIRMALA -- "tekan & tahan" --> GANDEWA
  CAKRA -. "curigai bibi & audit" .-> NIRMALA
  DANANJAYA -- "kuota kristal bayangan" --> PRAWIRA
  DANANJAYA -- "barter baja & obat" --> SORAYA
  GANDEWA -- "tarik ransum & hewan" --> PRAPTI
  GANDEWA -- "wajib militer" --> MAHESA
  WIDYA -- "utang & jalur cepat" --> PRAWIRA
  PRAWIRA -- "makelar & stok desa" --> GALIH
  PRAWIRA -- "jalur peti gelap" --> MAHESA
  PRAPTI -- "gandum gelap" --> JATI
  NIMAS -- "sampel lumut mutasi" --> KINANTI
  KINANTI -. "buku tandingan" .-> SENO
  CAKRA -. "kontak lapangan" .-> JATI
  CAKRA -. "tukar data" .-> KINANTI
  PANDU -- "uang sandar sekoci" --> SORAYA
  SORAYA -. "tukar gejala kristal" .-> SENO
```

---

## 3. Dossier Lengkap — Lapisan Desa (5 Tokoh Pilar)

### 3.1 Galih — Juru Catat Angkutan Desa (`npc_galih`)
- **Usia / Lokasi / Faksi:** 21 tahun (sebaya Arka) · `village` (sekitar jalan dagang, depan kios Bu Sari, papan pengumuman, sore di Kedai Daun Emas) · Warga Desa Lumina *(condong ke Serikat Dagang)*.
- **Identitas Visual Khas (Rig V2):** Siluet ramping tegak berpotongan lebih rapi dari warga desa; rambut hitam kecokelatan poni miring ala anak kota; kemeja linen krem berlengan digulung polos + rompi dagang pendek **biru nila tua** + celana gelap + bot bersih; **aksesoris ikonik: buku catatan kulit tembaga berpitakan merah-kuning terselip di sabuk depan**.
- **Kepribadian & Gaya Bicara:** Pragmatis, cepat menghitung, ambisius, dan tulus ingin desa tak mati sepi; melihat Arka sebagai pembanding diam-diam ("orang asing yang mendadak dipercaya warga").
  - *"Kamu yang kemarin bantu dorong gerobak kayu buat Bu Rina, ya? Lumayan juga tenagamu. Cuma jangan kelamaan puas dibayar sup hangat. Di desa ini, kalau nggak pintar cari jalan ke kota, tua-tua paling cuma mewarisi cangkul."*
  - *"Aku nggak benci Tetua Bram. Beliau itu yang dulu ngajarin aku baca hitung. Tapi lihat sendiri rak Bu Sari makin kosong! Doa di bawah Pohon Induk nggak bakal bikin gerobak garam nyampe sini. Kalau kontrak Serikat bikin desa ini punya duit lagi, salahnya di mana?"*
- **Permukaan vs Rahasia Abu-Abu:** Ingin menghidupkan stok kios Bu Sari & bengkel Pak Besi. Diam-diam menyerahkan **catatan rute hutan, jadwal ronda, dan sketsa bongkahan kristal pinggiran Pohon Induk** kepada makelar anak buah **Saudagar Prawira** di `kpasar` demi status agen resmi—tanpa sadar datanya bocor ke pengumpul liar.
- **Jaring Relasi:** Berdebat terus dengan **Tetua Bram** & **Pemburu Raka**; berusaha membantu **Bu Sari** & **Pak Besi**; berkorespondensi dengan agen **Saudagar Prawira** (`kpasar`) & **Pedagang Bayu**; mengincar surat izin dari **Wakil Dewan Widya** & jalur pengadaan **Bendahara Dananjaya**.
- **Peran Alur Bab & Quest Sampingan (*"Tinta di Atas Kontrak"*, Bab 2–5):** Penyeimbang manusiawi bagi tradisi Bram di Bab 1–3; pintu masuk akses pasar di Bab 4–5; terguncang moral di Bab 6 saat melihat dampak tambang Serikat. Di questnya, Arka menengahi kontrak pasokan eksklusif untuk Bu Sari: **Opsi A (Dukung kontrak terbatas)** stok kios pulih & harga turun, tapi pengumpul luar masuk tepi hutan; **Opsi B (Bongkar klausul denda ke Bu Sari & Bram)** hutan aman, tapi Galih terancam denda makelar kota.

### 3.2 Bu Prapti — Kepala Lumbung Barat (`npc_prapti`)
- **Usia / Lokasi / Faksi:** 49 tahun · `desa_pertanian` (pelataran lumbung putih, penggilingan, sumur desa) · Paguyuban Tani Barat.
- **Identitas Visual Khas (Rig V2):** Siluet kokoh bertolak pinggang; rambut hitam beruban disanggul rapat berbalut ikat kepala lurik krem-cokelat; kebaya kerja **merah bata/terakota**, rok lilit cokelat kayu tua, celemek goni tebal; **aksesoris ikonik: serangkai kunci besi lumbung & canting takar kayu menggantung di pinggang kanan**.
- **Kepribadian & Gaya Bicara:** Blak-blakan, galak ke penagih pajak & makelar, sangat melindungi warga kecil.
  - *"Kalau kamu utusan dari Balai Dewan, bilang saja ke atasanmu: lumbung ini bukan sumur tanpa dasar! Pajak dinaikkan, harga beli Serikat ditekan separuh, terus petani sini suruh makan sekam?"*
  - *"Tiap gerobak gandum berangkat ke Kota Lumina, aku tahu separuhnya bakal ditimbun dulu di gudang pasar biar harga naik. Sementara anak-anak di Kota Bawah ngantre bubur encer. Coba bilang, aku harus nurut aturan yang mana?"*
- **Permukaan vs Rahasia Abu-Abu:** Menjaga cadangan benih 7 ladang & melindungi petani dari gagal bayar pajak. Diam-diam memalsukan timbangan panen (*"susut hama"*) untuk menyembunyikan 15% panen di loteng lumbung—separuhnya dibarter bebas cukai, separuhnya diselundupkan malam hari ke **Kang Jati** & warga lapar **Kota Bawah**.
- **Jaring Relasi:** Sekutu lama **Pak Joko** & **Wati** (Padang Angin); bertukar bibit dengan **Pak Darto** (`village`) dan garam dengan **Nahkoda Pandu** (`desa_pesisir`); tertekan pajak **Wakil Dewan Widya**, kontrak harga **Bendahara Dananjaya**, jatah ransum **Panglima Gandewa**, dan penimbunan **Saudagar Prawira**; diam-diam diamati **Pangeran Cakra**.
- **Peran Alur Bab & Quest Sampingan (*"Karung Tak Bernomor"*, Bab 5–6):** Mengungkap akar krisis pangan Kota Lumina; penopang suplai garis depan di bab akhir. Saat inspektur Dewan + pengawal Serikat sidak lumbung: **Opsi A (Loloskan ke jalur Kang Jati)** Kota Bawah tertolong tapi razia gerbang diperketat; **Opsi B (Buka buku & banding ke Balai Dewan bersama Pak Joko)** desa kena denda jangka pendek tapi permainan harga Serikat tercatat resmi; **Opsi C (Serahkan jatah Kota Bawah demi benih desa)** desa aman penuh tapi kondisi Kota Bawah memburuk.

### 3.3 Nimas — Peramu Kebun Rempah (`npc_nimas`)
- **Usia / Lokasi / Faksi:** 33 tahun · `desa_rempah` (kebun berundak, rak pengering herba, rumah peramu) · Peramu Independen Desa Rempah.
- **Identitas Visual Khas (Rig V2):** Siluet ramping gesit berbalut selendang kerja asimetris di satu bahu; rambut hitam bergelombang diikat setengah dengan pita hijau lumut; tunik **hijau lumut teduh**, selendang **kuning kunyit/okre**, celana kulot cokelat gelap + selempang 3 botol ramuan; **aksesoris ikonik: lentera tabung kaca kecil berisi lumut lumen hidup berpendar biru-teal lembut di sabuk depan**.
- **Kepribadian & Gaya Bicara:** Tenang, jeli pada detail alam, curiga pada utusan kota bermodal tebal; bicara halus namun menyindir tajam.
  - *"Hati-hati, jangan kesenggol rak kiri—itu daun saga terakhir dari lereng utara. Seminggu ini pengumpul dari kota datang bawa karung besar, asal babat sampai akarnya. Mereka kira lumut lumen itu rumput liar yang besok pagi tumbuh lagi."*
  - *"Lihat sendiri ujung kebun sebelah sana. Sejak serbuk kristal di tanah makin tipis, bunga lentera bahkan malas mekar pas senja. Sekarang bongkahan kecilnya ikut diborong orang pasar. Kalau hutan ini mati, warga yang sakit mau diobati pakai apa—koin perak?"*
- **Permukaan vs Rahasia Abu-Abu:** Menjaga ekosistem kebun & lumut lumen agar obat tetap murah bagi desa. Diam-diam **mengencerkan mutu rempah yang dijual ke makelar kota** demi menyisakan sari murni bagi desa—dan pernah **menjual sampel lumut lumen bermutasi (dekat tanah berurat ungu) ke peneliti Akademi** demi biaya botol kaca, yang justru memancing ekspedisi liar ke Hutan Dalam.
- **Jaring Relasi:** Pemasok ramuan **Bu Sari** (`village`), rekan bertukar jalur dengan **Pemburu Raka**, pemasok data ekologis bagi **Kinanti** (`kakademi`), tertekan kontrak medis barak **Panglima Gandewa** & ekspor **Duta Soraya** lewat makelar **Saudagar Prawira**.
- **Peran Alur Bab & Quest Sampingan (*"Akar yang Terlalu Cepat Dipetik"*, Bab 4–6):** Bukti empiris pertama bahwa pengambilan kristal langsung mematikan flora bercahaya. Saat buruh miskin Kota Bawah kepergok memanen paksa lumut lumen demi tebus obat ibunya: **Opsi A (Sita keras & usir)** lereng pulih cepat tapi makelar memutus suplai botol kaca; **Opsi B (Beri jatah panen bergilir & obati ibunya)** stok desa menipis sementara, tapi para buruh membocorkan gudang penimbunan Serikat di `kpasar`.

### 3.4 Juragan Mahesa — Kepala Kandang & Jalur Kafilah (`npc_mahesa`)
- **Usia / Lokasi / Faksi:** 43 tahun · `desa_ternak` (depan kandang, gudang pakan, pelataran gerobak jalur timur) · Paguyuban Peternak & Kafilah Timur.
- **Identitas Visual Khas (Rig V2):** Siluet kekar berbahu lebar; rambut cokelat tua ikal pendek dengan cambang & kumis tipis; kemeja **krem wol pucat**, rompi kulit **cokelat pekat** berkerah wol, syal leher **merah marun tua**, celana tunggang gelap & bot berlumpur; **aksesoris ikonik: gulungan tali kekang kulit & lonceng kuningan kafilah di pinggang kanan**.
- **Kepribadian & Gaya Bicara:** Hangat, santai bak pemilik pos singgah, humor kering, realistis—tidak mengintip isi peti selama ongkos sewa dibayar tunai.
  - *"Kuda nggak peduli siapa yang punya peti, Nak—mau pejabat Istana kek, pedagang garam kek, yang penting rumputnya kering dan rodanya nggak patah. Kalau cari kabar jalanan, duduk dulu. Aku ada susu hangat, cuma jangan nanya nama kusir yang lewat tengah malam."*
  - *"Hitung sendiri: pajak kandang naik, garam pakan mahal gara-gara jalur rawa kacau, pesanan wol dari kota anjlok. Kalau aku tutup pintu buat gerobak malam itu, bulan depan separuh kandang di sini gulung tikar. Enak buatmu ngomong benar-salah, kamu nggak ngasih makan dua puluh keluarga di sini."*
- **Permukaan vs Rahasia Abu-Abu:** Mempertahankan peternakan & jasa kuda angkut koridor timur. Diam-diam **menyewakan kuda cadangan, ruang gudang, dan "jalan tikus" berbatu timur** bagi gerobak tak berbendera pengangkut peti serpihan kristal gelap milik faksi keras Serikat (menghindari cukai gerbang & patroli)—namun mulai cemas karena kuda penarik peti itu pulang ketakutan dengan mata memerah.
- **Jaring Relasi:** Kontrak angkutan resmi untuk **Panglima Gandewa** & **Bendahara Dananjaya** (`ibu_kota`) serta rekan **Kapten Bratasena** (`kgate`); beli garam pakan dari **Nahkoda Pandu** (`desa_pesisir`); terikat transaksi bawah meja dengan anak buah **Saudagar Prawira** (`kpasar`).
- **Peran Alur Bab & Quest Sampingan (*"Tapal di Jalan Sunyi"*, Bab 5–6):** Kunci mengungkap bagaimana peti kristal menembus blokade cukai; jalur logistik ke Benteng Sendaru di bab akhir. Saat dua kuda beban kabur membawa peti kristal retak di jalan tikus: **Opsi A (Serahkan peti & jalur ke Kapten Bratasena)** penyelundupan terpotong tapi Desa Ternak kena audit ketat; **Opsi B (Selamatkan kuda & bantu Mahesa lepas diam-diam)** desa aman dan Mahesa serahkan peta jalan tikus, tapi peti sudah keburu diambil kurir lain; **Opsi C (Tandai peti terakhir untuk menjebak pemesan kota)** berisiko bentrok preman Serikat tapi membongkar keterlibatan oknum logistik kota.

### 3.5 Nahkoda Pandu — Kepala Dermaga Teluk (`npc_pandu`)
- **Usia / Lokasi / Faksi:** 54 tahun · `desa_pesisir` (berkeliling dua dermaga kayu, gudang jala, rak jemur ikan — melengkapi *Nelayan Tua*, *Penjemur Ikan*, *Pembetul Jala*) · Paguyuban Nelayan Pesisir.
- **Identitas Visual Khas (Rig V2):** Siluet agak gempal berbahu bidang, kulit gelap terpanggang matahari; rambut ikal pendek hitam beruban + jenggot rapi + ikat kepala **biru bahari pudar**; kemeja longgar **putih garam kusam**, rompi layar pendek biru bahari, celana kerja **cokelat jati** digulung di betis; **aksesoris ikonik: teropong kuningan tua berlilit tali rami tergantung melintang di dada**.
- **Kepribadian & Gaya Bicara:** Tenang, bersuara berat, terbiasa membaca angin dan warna air; lugas saat melihat pertanda buruk di laut.
  - *"Tiga bulan lalu, sekali tebar jala di ujung dermaga masih dapat sekeranjang Kakap Teluk. Sekarang? Air dari hulu Rawa Senja turun bawa bau besi busuk. Ikan minggir ke tengah, yang nyangkut malah bangkai berlendir ungu. Orang kota cuma nagih kiriman garam—memang garam bisa mengenyangkan perut?"*
  - *"Semalam perahu layar kecil dari jalur Teluk Karang numpang tambat buat tambal lambung. Kelasi dari Benua Timur cerita pas lagi mabuk: di negerinya, batu-batu cahaya mereka juga lagi meredup satu-satu. Katanya itu sebabnya saudagar timur rela bayar gila-gilaan buat tiap serpihan kristal dari benua kita."*
- **Permukaan vs Rahasia Abu-Abu:** Menghidupi nelayan pesisir dan mendesak pembersihan racun hulu Rawa Senja. Karena tangkapan anjlok & utang kayu perahu menumpuk, Pandu diam-diam **menerima "uang sandar" malam di dermaga selatan** dari sekoci gelap pemindah peti serpihan kristal menuju kapal jalur Teluk Karang–**Duta Soraya** (Benua Timur), tanpa sadar ekspor itu mempercepat rusaknya alam lautnya sendiri.
- **Jaring Relasi:** Mengayomi 3 warga pesisir; awalnya mencurigai hulu (**Desa Lumina / Tetua Bram**) sebelum **Morgath** dikalahkan (payoff dunia pasca Bab 2!); bertukar garam dengan **Bu Prapti** & **Juragan Mahesa**; laporannya mangkrak di meja **Wakil Dewan Widya**; menjadi pembawa kabar dini soal krisis **Benua Timur** (**Duta Soraya**).
- **Peran Alur Bab & Quest Sampingan (*"Lentera di Ujung Dermaga Selatan"*, Pasca Bab 2 / Bab 6–7):** Payoff perubahan lingkungan pasca Bab 2 (teluk jernih kembali) sekaligus pintu pelebaran misteri antarbenua. Saat sekoci gelap memindahkan 2 peti kristal sambil menurunkan kayu perahu: **Opsi A (Gagalkan pemindahan)** 2 peti tersita & jejak Teluk Karang terkuak, tapi Arka harus bantu cari kayu/beras dari desa darat; **Opsi B (Biarkan berangkat kali ini sambil salin buku manifes)** dermaga pulih & dapat bukti tujuan Benua Timur, tapi 2 peti lepas dan monster pesisir makin agresif.

---

## 4. Dossier Lengkap — Lapisan Kota Lumina (5 Tokoh Pilar)

### 4.1 Wakil Dewan Widya — Wakil Ketua Dewan Kota Lumina (`npc_dewan_widya`)
- **Usia / Lokasi / Faksi:** 46 tahun · `kpermukiman` (Pelataran & Balai Dewan; sore hari kadang mengecek daftar barang di jembatan `kgate`) · Dewan Kota Lumina.
- **Identitas Visual Khas (Rig V2):** Siluet tegak namun bahu agak letih dengan jubah pendek asimetris di bahu kiri; rambut hitam kecokelatan berhelai perak disanggul rapi dengan satu anak rambut di pipi kiri; kebaya-mantel birokrat **biru nila kusam**, dalaman **krem gading**, lis **kuningan redup**, rok panjang terbelah rapi & bot gelap; **aksesoris ikonik: tusuk sanggul gading + stempel segel kuningan berantai di sabuk pinggang**.
- **Kepribadian & Gaya Bicara:** Tenang, terukur, tajam membaca angka & watak, menyimpan lelah panjang; melontarkan keluhan kering yang realistis tentang kas kota.
  - *"Kalau kamu mau protes soal harga tepung, ambil nomor di meja juru tulis. Tapi kalau kamu bawa kabar dari selatan soal kenapa kafilah gandum telat tiga hari—nah, ikut aku ke dalam sebentar."*
  - *"Gampang bilang aku lembek di depan saudagar. Coba kamu bayar gaji tiga puluh penjaga gerbang pakai niat baik waktu kas kota tinggal receh."*
- **Permukaan vs Rahasia Abu-Abu:** Menjaga ketertiban administrasi, lentera jalan, dan harga pangan kota. Karena kas kota tekor akibat gangguan panen & tagihan penuh dari **Bendahara Dananjaya**, Widya menandatangani **nota utang lunak dari Saudagar Prawira** dengan klausul tersembunyi berupa izin *"jalur cepat tanpa bongkar"* bagi peti khusus Serikat di Gerbang Kota—yakin bila kota gagal bayar, **Panglima Gandewa** akan mengambil alih dengan hukum militer.
- **Jaring Relasi:** Rekan lama yang kini bersitegang dengan **Kapten Bratasena** (Widya diam-diam melindungi anggaran barak Bratasena, tapi Bratasena curiga pada surat jalur cepatnya); tawar-menawar tegang dengan **Saudagar Prawira**; sering mampir larut malam minum teh jahe di Penginapan Seribu Lentera milik **Bu Laras** (diakses dari `kpasar`) untuk mendengar suara warga tanpa saringan; terhimpit antara keluhan **Bu Prapti** & tuntutan **Dananjaya**.
- **Peran Alur Bab & Quest Sampingan (*"Nota di Balik Cap Kuningan"*, Bab 5–6):** Membuka sisi politik anggaran kota di Bab 5; menentukan kecepatan logistik kota menuju Benteng Sendaru. Saat kurir pembawa perpanjangan nota utang dicegat: **Opsi A (Kembalikan diam-diam ke Widya)** gaji gerbang & subsidi gandum cair, tapi satu kiriman besar kristal lolos; **Opsi B (Serahkan salinan klausul ke Bratasena)** peti gelap terbongkar, tapi Serikat membekukan pinjaman darurat sehingga harga pangan melonjak sementara.

### 4.2 Saudagar Prawira — Kepala Cabang Serikat Dagang (`npc_prawira`)
- **Usia / Lokasi / Faksi:** 43 tahun · `kpasar` (Serambi Gudang Serikat / dekat Balai Lelang Bastian; siang keliling kios Pasar Raya) · Serikat Dagang.
- **Identitas Visual Khas (Rig V2):** Siluet bahu tegap lebar berbalut *shoulder cape* pendek, gestur hangat terbuka; rambut hitam kecokelatan disisir rapi ke belakang dengan jambang tipis; kemeja **krem linen**, rompi **merah anggur hangat** berkancing **tembaga-emas**, celana gelap & bot kulit mengilap; **aksesoris ikonik: lencana timbangan emas di dada kanan + buku kas berikat sabuk kuningan**.
- **Kepribadian & Gaya Bicara:** Ramah, tulus hafal nama kuli & keluarganya, pandai mengubah dilema moral jadi hitungan praktis; paling berbahaya justru saat suaranya paling tenang.
  - *"Sepatu penuh debu selatan, tangan kapalan—kamu baru turun dari jalur tambang atau hutan, ya? Duduk dulu, teh di kios sebelah kubayari. Aku senang dengar cerita jalanan sebelum ditulis ulang sama orang Balai Dewan."*
  - *"Coba bilang ke tiga ratus penambang di Lembah Besi supaya berhenti menggali demi dongeng seribu tahun lalu. Kalau besok anak mereka nggak makan, siapa yang mau tanggung—Akademi, atau kamu?"*
- **Permukaan vs Rahasia Abu-Abu:** Menghidupkan dagang benua & membuka lapangan kerja bergaji layak (tumbuh dari anak kuli miskin di Simpang Rantau). Namun ia adalah **motor operasional rantai serpihan kristal** di Kota Lumina (menghubungkan Lembah Besi, **Juru Lelang Bastian**, jalur gelap **Juragan Mahesa**, kuota **Bendahara Dananjaya**, hingga kapal **Duta Soraya**). Ia tahu tambang makin dingin dan monster makin liar, tapi memilih menganggapnya "biaya risiko" karena berhenti berarti ratusan keluarga kelaparan & kalah dari pesaing dagang.
- **Jaring Relasi:** Mitra operasional **Juru Lelang Bastian** (`kpasar`); diam-diam menyumbang gandum layak pakai ke Dapur Umum **Guru Lestari** (`kbawah`); memandang **Wakil Dewan Widya** sebagai mitra pragmatis dan **Rektor Seno** sebagai orang tua menara gading; merekrut calon agen seperti **Galih** (`village`) dan terikat kuota dengan **Dananjaya** (`ibu_kota`).
- **Peran Alur Bab & Quest Sampingan (*"Timbangan di Belakang Balai Lelang"*, Bab 5–6):** Memberi wajah manusiawi pada rantai ekonomi kristal. Saat buruh tambang Lembah Besi menuntut uang bahaya di belakang Balai Lelang: **Opsi A (Mediasi paket kompensasi & keselamatan)** keluarga buruh aman dan upah naik, tapi penambangan kristal terus berjalan penuh; **Opsi B (Tunjukkan bukti prasasti bahaya segel ke buruh)** pengiriman kristal melambat nyata, tapi Prawira memotong rute sehingga kuli harian Pasar Raya kehilangan nafkah.

### 4.3 Rektor Seno — Kepala Akademi Cahaya (`npc_seno`)
- **Usia / Lokasi / Faksi:** 64 tahun · `kakademi` (Pelataran Kubah Kaca; malam hari di `arsip` Ruang Baca Atas) · Akademi Cahaya.
- **Identitas Visual Khas (Rig V2):** Siluet tinggi agak kurus berwibawa akademis; rambut uban **perak-putih** sebahu belahan samping + janggut pendek terpangkas bersih; jubah luar **biru dongker arsip** bertepi sulur perak dengan syal segi delapan Aurel; **aksesoris ikonik: tongkat lentera kayu gelap bermata prisma kristal teal pucat yang sesekali berkedip redup**.
- **Kepribadian & Gaya Bicara:** Teduh, lambat menimbang kata, memikul rasa bersalah panjang; saat tersudut tatapannya makin sunyi dan dingin.
  - *"Bram masih suka menyuruh orang muda berjalan jauh demi jawabannya sendiri, ya? Duduklah. Kalau kamu membawa nama Morgath ke ruang ini, artinya kabut di selatan sudah terlalu dekat untuk pura-pura tidak kulihat."*
  - *"Bayangkan aku berdiri di alun-alun besok pagi dan berteriak bahwa tanah di bawah rumah mereka bisa retak kapan saja. Sebelum makhluk di bawah bangun, warga kita sudah saling bunuh memperebutkan kapal di pelabuhan."*
- **Permukaan vs Rahasia Abu-Abu:** Merawat jaringan lentera kota & mendidik peneliti/tabib. Ia tahu kristal adalah paku segel dan pendarnya menyusut 5 tahun terakhir, namun **sengaja menyegel rak terdalam Arsip** karena trauma ganda: dulu keterbukaan riset akar menjerumuskan murid terbaiknya (**Morgath**), dan ia yakin kebocoran sebelum ada solusi akan memicu penyitaan desa kristal oleh **Panglima Gandewa** dan perang saudara.
- **Jaring Relasi:** Mantan rekan seperguruan **Tetua Bram** (beda cara melindungi dunia); bekas guru yang terpaksa mengusir **Morgath**; mentor yang menyayangi sekaligus mengkhawatirkan **Kinanti**; ditekan *Sumpah Sunyi* **Ratu Wali Nirmala** & pemangkasan anggaran **Bendahara Dananjaya**; diam-diam didekati **Duta Soraya** untuk bertukar data redupnya kristal Benua Timur.
- **Peran Alur Bab & Quest Sampingan (*"Lentera yang Tak Boleh Padam"*, Bab 5–6):** Dinding moral sekaligus gerbang menuju arsip terdalam di Bab 5. Saat peneliti senior siap membacakan data anjloknya pendar Danau Cermin di depan Balai Dewan: **Opsi A (Tahan publikasi demi riset senyap Seno)** kota tenang & riset penstabil tak disita Istana, tapi warga tetap buta bahaya; **Opsi B (Buka terbatas ke Widya & Bratasena)** persiapan evakuasi berjalan lebih awal, tapi rumor bocor ke pasar memicu penimbunan.

### 4.4 Kang Jati — Tabib Lorong & Ketua Paguyuban Kota Bawah (`npc_jati`)
- **Usia / Lokasi / Faksi:** 37 tahun · `kbawah` (dekat bengkel berat & persimpangan selatan tak jauh dari Dapur Umum Guru Lestari; malam berjaga dekat saluran air) · Paguyuban Rakyat Kota Bawah.
- **Identitas Visual Khas (Rig V2):** Siluet bahu kokoh sedikit miring oleh tas berat, lengan digulung memperlihatkan bekas luka lama buruh tambang; rambut hitam ikal pendek diikat kain **terakota kusam**; tunik kerja **hijau lumut gelap** + rompi saku herba + celana **cokelat usang** & bot berlumpur; **aksesoris ikonik: tas selempang tabib kulit penuh botol herba hijau & gulungan perban menyilang di dada**.
- **Kepribadian & Gaya Bicara:** Ceplas-ceplos, hangat ke warga kecil, sinis pada janji orang atas, humor pahit khas pekerja lapangan.
  - *"Kalau kamu nyasar dari Distrik Pasar, balik ke atas sebelum sepatu bersihmu kena lumpur selokan. Tapi kalau kamu lagi nyari barang yang nggak tertulis di papan Dewan—boleh, ngobrol di pinggir situ aja."*
  - *"Aku ngajarin mereka cara bagi beras biar nggak ada yang tidur kosong, bukan cara lempar obor ke gudang. Masalahnya, orang lapar susah disuruh sabar cuma pakai nasihat."*
- **Permukaan vs Rahasia Abu-Abu:** Mengobati warga kumuh & menjaga lorong dari preman. Memimpin **jaringan distribusi pangan gelap & mata-mata jalanan** (menerima gandum selundupan dari **Bu Prapti**). Dilemanya: faksi muda paguyubannya mulai merencanakan pembakaran gudang Serikat & perampasan kristal—menyerahkan mereka ke Garnisun membuatnya dicap pengkhianat, diam saja berarti bentrokan berdarah.
- **Jaring Relasi:** Pasangan kerja tak resmi **Guru Lestari** (Lestari jaga Dapur Umum secara terang, Jati bereskan urusan kotor di belakang); saling hormat-tegang dengan **Kapten Bratasena** (sama-sama asal bawah); bertukar kabar dengan **Bu Laras** (Penginapan Seribu Lentera di `kpasar`) & **Kinanti**; eks buruh **Lembah Besi**; menjadi kontak lapangan **Pangeran Cakra** yang menyamar.
- **Peran Alur Bab & Quest Sampingan (*"Karung di Lorong Basah"*, Bab 5–6):** Sumber intelijen jalanan paling jujur & jalur pengintaian/evakuasi menjelang perang besar. Saat tiga pemuda Kota Bawah hendak membakar gudang transit Prawira: **Opsi A (Gagalkan & alihkan gandum diam-diam ke Dapur Umum)** tak ada korban, tapi patroli diperketat di Kota Bawah; **Opsi B (Gagalkan & pakai bukti peti ilegal di gudang untuk memaksa Prawira teken jatah pangan resmi)** pasokan sah terjamin, tapi sebagian pemuda kecewa karena Jati bernegosiasi dengan saudagar.

### 4.5 Kinanti — Asisten Peneliti Arsip & Pengukur Lentera (`npc_kinanti`)
- **Usia / Lokasi / Faksi:** 23 tahun · Dinamis (`kakademi`/`arsip` pagi, `kgate`/`kpasar` siang mencatat manifes & lentera, `kbawah` sore dekat Dapur Umum) · Akademi Cahaya *(berakar dari Kota Bawah; jembatan lintas-faksi)*.
- **Identitas Visual Khas (Rig V2):** Siluet lincah praktis condong penuh rasa ingin tahu; rambut hitam kecokelatan dikuncir setengah tinggi (*half-up ponytail*) yang bergoyang saat berjalan; kemeja **krem perkamen**, rompi lapangan pendek **toska-sage**, rok-celana (*culotte*) **cokelat tembaga** selutut & bot bertali tinggi; **aksesoris ikonik: lensa pembesar kuningan berbingkai prisma di leher + buku catatan lapangan bertali kulit di pinggang kanan**.
- **Kepribadian & Gaya Bicara:** Cerdas, cepat tangkap, sedikit cerewet saat menemukan angka janggal, membumi; memperlakukan Arka sebagai rekan lapangan setara.
  - *"Tunggu, ulangi bagian Gua Batu tadi—urat kristalnya dingin pas disentuh? Klop banget! Di tabel arsipku, lentera sektor timur turun dua tingkat persis seminggu setelah tiga gerobak batu lewat gerbang ini."*
  - *"Kalau aku buka buku ini sekarang, Rektor Seno bisa langsung nyabut izin risetku—dan sumbangan gandum Serikat ke dapur Guru Lestari ikut kena imbas. Tapi kalau aku tutup mata… rasanya sama saja ikut nyabut paku di rumah sendiri."*
- **Permukaan vs Rahasia Abu-Abu:** Memetakan efisiensi lentera kota & merapikan katalog arsip. Diam-diam menyusun **buku catatan tandingan** yang menyandingkan kurva redup kristal (yang disembunyikan **Rektor Seno**), sampel lumut **Nimas**, manifes gudang **Saudagar Prawira**, dan buku pos **Kapten Bratasena**—menahan diri membukanya sebelum punya bukti utuh agar tak menghancurkan orang-orang yang membesarkannya.
- **Jaring Relasi:** Figur ibu angkat **Guru Lestari** (`kbawah`); sekutu lapangan terdekat **Kapten Bratasena** (`kgate`); murid bimbingan **Rektor Seno**; debat sehat dengan **Kang Jati**; bertukar data rahasia dengan **Nimas** (`desa_rempah`) dan **Pangeran Cakra** yang menyamar.
- **Peran Alur Bab & Quest Sampingan (*"Selisih Tiga Peti"*, Bab 5–6):** Penghubung investigasi utama Arka di Bab 5+ untuk merangkai bukti menuju Lembah Besi & Simpang Rantau. Saat menemukan selisih 3 peti kristal bermuatan tinggi: **Opsi A (Serahkan langsung ke Bratasena untuk disita malam ini)** 3 peti aman, tapi kurir putus kontak sehingga jejak pembeli besar kabur; **Opsi B (Tandai pakai serbuk lumut lumen & biarkan lolos untuk dilacak)** membuka jalur investigasi besar Bab 6 lebih awal, tapi Bratasena kecewa dan lentera Kota Bawah meredup lebih cepat.

---

## 5. Dossier Lengkap — Lapisan Ibu Kota Kerajaan (`ibu_kota`, 5 Tokoh Pilar)

### 5.1 Ratu Wali Nirmala Setyaningrum — Wali Takhta Kerajaan (`npc_wali_nirmala`)
- **Usia / Lokasi / Faksi:** 52 tahun · `ibu_kota` (Ruang Audiensi & Serambi Dalam Istana) · Takhta Kerajaan Lumina *(Pemegang Sumpah Sunyi)*.
- **Identitas Visual Khas (Rig V2):** Siluet tegap ramping formal berpotongan jatuh lurus; rambut hitam pekat disanggul tinggi dengan dua garis uban perak di pelipis; kebaya panjang + jubah wali **biru nilam gelap**, dalaman **krem gading hangat**, lis **emas pudar** bermotif sulur Aurel; **aksesoris ikonik: Sirklet Sunyi bermata serpihan kristal kecil yang pendarnya nyaris padam di dahi**.
- **Kepribadian & Gaya Bicara:** Tenang, hemat kata, wibawa keibuan yang dingin karena menanggung rahasia sendirian; tidak pernah membentak, ucapannya pelan tapi menohok.
  - *"Kamu yang datang dari Desa Lumina, ya? Duduk saja—tidak usah sekaku prajurit baru. Laporan desa selalu sampai ke mejaku sebulan terlambat, dan biasanya sudah terlalu rapi untuk dipercaya."*
  - *"Kalau besok pagi aku umumkan paku segel di bawah tanah mulai retak, menurutmu apa yang terjadi sebelum matahari terbenam? Pedagang menimbun gandum, desa saling menutup jalan, dan Kota Bawah yang paling dulu kelaparan. Kadang diam bukan karena takut—melainkan membeli waktu."*
- **Permukaan vs Rahasia Abu-Abu:** Menjaga stabilitas benua & menuntun keponakannya (**Pangeran Cakra**) menuju takhta. Mewarisi **Sumpah Sunyi** penyintas Aurel: ia tahu persis kristal adalah paku segel sejak hilangnya **Selene** 16 tahun silam, namun menyembunyikannya dari publik, Dewan, bahkan **Panglima Gandewa**—sambil menutup mata atas pajak keras Gandewa & kuota gelap **Dananjaya** demi "membeli waktu" sampai pertahanan siap.
- **Jaring Relasi:** Menerima surat peringatan terakhir **Selene** 16 tahun lalu; menghormati namun berbeda jalan dengan **Tetua Bram**; menempatkan **Kapten Bratasena** di Gerbang Kota untuk mengimbangi **Gandewa**; membatasi akses ruang terdalam **Rektor Seno**; membebaskan **Desa Lumina** dari wajib militer agar Pohon Induk tak terusik (membuat desa lain iri).
- **Peran Alur Bab & Quest Sampingan (*"Tiga Segel Kertas"*, Bab 6–7):** Bayangan kebijakan di Bab 5; ditemui langsung di `ibu_kota` Bab 6–7; poros penyatuan sekutu menuju Benteng Sendaru. Saat Arka menyelidiki laporan darurat tetua penambang Lembah Besi yang tertahan birokrasi: **Opsi A (Serahkan tertutup ke Nirmala)** pasar & pangan stabil plus akses arsip istana, tapi publik tetap gelap; **Opsi B (Bocorkan salinan ke Rektor Seno & Wakil Dewan Widya)** riset penambal segel dipercepat, tapi pasar bergejolak dan penjagaan diperketat.

### 5.2 Panglima Agung Gandewa — Panglima Angkatan Bersenjata (`npc_panglima_gandewa`)
- **Usia / Lokasi / Faksi:** 58 tahun · `ibu_kota` (Garnisun Istana & Lapangan Baris) · Angkatan Bersenjata Kerajaan.
- **Identitas Visual Khas (Rig V2):** Siluet paling kokoh berbahu lebar dengan mantel pendek asimetris hanya di bahu kiri; rambut cepak abu-abu besi + bekas goresan pendek di alis kanan; zirah dada **baja arang/abu tua**, mantel bahu **merah marun kusam**, sabuk & bot **cokelat kulit tua**; **aksesoris ikonik: pelindung bahu kiri baja besar berukir lambang matahari retak**.
- **Kepribadian & Gaya Bicara:** Tegas, blak-blakan, benci basa-basi istana; empatinya mengeras jadi pragmatisme setelah puluhan tahun menguburkan anak buah di perbatasan.
  - *"Bratasena bilang kamu yang membereskan sarang bandit di hutan selatan. Bagus—tanganmu tidak gemetar. Tapi jangan salah paham: mengayun pedang di hutan beda jauh dengan menahan tembok kalau yang di luar sana datang serombongan."*
  - *"Aku tahu petani Desa Pertanian memaki namaku tiap musim panen. Biar saja. Lebih baik mereka hidup sambil mengutukku, daripada mati sopan karena lumbungnya rata diterjang monster sementara Akademi masih sibuk berdebat di ruang baca."*
- **Permukaan vs Rahasia Abu-Abu:** Memperkuat garnisun & mengamankan Jalan Raya Lama. Ia **tidak diberi tahu isi utuh Sumpah Sunyi** oleh Nirmala—merasa Istana terlalu lamban, ia diam-diam mengirim pengintai ke **Benteng Sendaru** dan merekrut tentara bayaran di luar anggaran Dewan, dibiayai dengan menarik paksa hewan angkut **Juragan Mahesa**, ransum **Bu Prapti**, herba **Nimas**, dan wajib militer **Kota Bawah**.
- **Jaring Relasi:** Atasan sekaligus mentor **Kapten Bratasena** (kini tegang soal wajib militer); bentrok terus dengan **Rektor Seno** & menekan **Wakil Dewan Widya**; berhubungan dingin tapi saling butuh dengan **Saudagar Prawira** demi bijih besi; curiga pada kebebasan wajib militer **Desa Lumina**.
- **Peran Alur Bab & Quest Sampingan (*"Daftar Nama dari Desa Ternak"*, Bab 6):** Disebut di surat komando Bab 5; ditemui di Garnisun `ibu_kota` Bab 6; komandan lapangan saat pemulihan Benteng Sendaru. Saat surat wajib militer memanggil putra tunggal keluarga penggembala Desa Ternak & dua pemuda Kota Bawah: **Opsi A (Jalankan perintah tanpa tawar)** garnisun penuh & hadiah zirah/baja bagus, tapi Desa Ternak merugi & memusuhi tentara; **Opsi B (Kompromi sukarelawan bayaran + pasokan ekstra)** keluarga desa selamat dan Gandewa menghormati nyali Arka, tapi kesetiaan prajurit bayaran rapuh.

### 5.3 Bendahara Utama Dananjaya — Penasihat Kas Istana (`npc_bendahara_dananjaya`)
- **Usia / Lokasi / Faksi:** 47 tahun · `ibu_kota` (Balai Istana — Ruang Perbendaharaan) · Birokrasi Istana *(jembatan Takhta ↔ Serikat Dagang)*.
- **Identitas Visual Khas (Rig V2):** Siluet ramping agak condong maju seperti pemeriksa neraca; rambut hitam licin disisir ke belakang dengan uban di samping + kacamata bundar kuningan; mantel berkerah tegak **hijau zamrud gelap**, rompi berkancing **kuningan hangat**, kemeja **krem perkamen**, celana & sepatu bersih; **aksesoris ikonik: rantai kunci perbendaharaan & sempoa kuningan mini melintang di sabuk rompi**.
- **Kepribadian & Gaya Bicara:** Cerdas, dingin saat berhitung, gemar menyindir idealisme dengan nada halus menyebalkan; bukan pejabat korup bermewah-mewah—sungguh percaya tangannya yang mau "kotor" menyelamatkan negeri dari kebangkrutan.
  - *"Semua orang di ruangan ini suka bicara soal kehormatan dan sumpah kuno. Bagus sekali. Tapi coba bayar tiga ratus prajurit dan dua ribu karung gandum pakai kehormatan—lihat berapa hari benteng kita bertahan."*
  - *"Serpihan kristal itu tidak jatuh dari langit, anak muda. Setiap peti yang kita kirim ke timur pulang jadi besi tempa, garam awet, dan obat demam untuk seluruh benua. Kalau kamu punya cara lain menutup lubang kas kerajaan bulan ini, kursiku siap kamu pakai."*
- **Permukaan vs Rahasia Abu-Abu:** Menjaga kas kerajaan, gaji pasukan, dan stabilitas pangan. Diam-diam menandatangani **kuota ekspor bayangan** bersama **Saudagar Prawira** untuk menjual serpihan kristal ke **Duta Soraya** (Benua Timur) melebihi batas resmi—seluruh hasilnya benar-benar dipakai membeli besi, obat, dan gandum darurat, bukan memperkaya diri sendiri.
- **Jaring Relasi:** Sekutu senyap **Saudagar Prawira**; beradu hitung setiap pekan dengan **Wakil Dewan Widya**; memangkas dana riset **Rektor Seno**; mengunci kontrak harga **Bu Prapti**, **Juragan Mahesa**, & **Nahkoda Pandu**; dicurigai & diaudit diam-diam oleh **Pangeran Cakra**.
- **Peran Alur Bab & Quest Sampingan (*"Neraca Dua Tinta"*, Bab 6–7):** Segel gandanya jadi bukti kunci rantai kristal di Bab 6; dikonfrontasi langsung di Balai Istana. Saat Arka menemukan buku kas tinta merah (barter kristal demi obat & gandum darurat Kota Bawah/pesisir): **Opsi A (Bongkar & hentikan kapal terakhir)** kerusakan segel melambat, tapi pasokan obat/pangan Kota Bawah anjlok tajam; **Opsi B (Loloskan satu kapal terakhir dengan jaminan penutupan kuota)** warga selamat musim ini, tapi retakan kristal Lembah Besi bertambah dan Akademi mengecam.

### 5.4 Pangeran Cakra Mahendra — Pewaris Muda Lapangan (`npc_pangeran_cakra`)
- **Usia / Lokasi / Faksi:** 19 tahun (sebaya Arka) · `ibu_kota` (Teras & Ruang Peta Istana) + berpindah berkala menyamar di `kbawah`, Jalan Raya Lama, dan pinggiran desa-desa benua · Pewaris Takhta *(Independen)*.
- **Identitas Visual Khas (Rig V2):** Siluet atletis seukuran Arka (±30–31 px), gerak ringan tanpa jubah berat; rambut hitam kecokelatan agak berombak diikat pendek di tengkuk; tunik perjalanan **biru sabak**, rompi kulit **cokelat pasir** berkantong catatan, syal **gading-emas pucat**, bot bagus yang ujungnya berlumpur; **aksesoris ikonik: buku peta kulit bertali merah-emas terselip miring di pinggang kiri + syal biru-gading longgar**.
- **Kepribadian & Gaya Bicara:** Cerdas, keras kepala, penuh rasa ingin tahu, agak canggung saat menyamar sebagai "Cakra, juru ukur jalan" (terlalu sopan saat menawar); **rival intelektual sekaligus sekutu seumur Arka** yang melihat dari peta negara versus empati langsung Arka.
  - *"Eh, tunggu—kamu yang tadi beli salep luka di kios, kan? Bukan apa-apa, cuma jarang lihat pelancong yang hafal jalan pintas Padang Angin. Aku Cakra, tukang ukur jalan. Lagi mencatat harga gandum… ya, buat… peta dagang."*
  - *"Enak ya jadi kamu—lihat satu orang kesusahan, tinggal turun tangan lalu selesai. Aku juga pengin begitu, Arka. Tapi kalau aku tutup tambang hari ini tanpa punya pengganti makan buat separuh Kota Bawah, besok bukan cuma satu rumah yang kelaparan."*
- **Permukaan vs Rahasia Abu-Abu:** Muak pada laporan istana yang dipoles manis; turun langsung melihat dampak pajak & redupnya kristal. Diam-diam mencurigai bibinya (**Wali Nirmala**) menunda penyerahan takhta karena rahasia Kerajaan Aurel—sehingga ia menjalin kontak tak resmi dengan **Kang Jati** (`kbawah`), bertukar catatan dengan **Kinanti**, dan sesekali membocorkan jadwal razia pajak ke pedagang kecil.
- **Jaring Relasi:** Dikagumi & dilindungi diam-diam oleh **Kapten Bratasena**; ingin menemui **Tetua Bram** setelah menemukan nama **Selene** di catatan mendiang ayahnya; rutin berdiskusi dengan **Kang Jati** & **Kinanti**; memetakan irigasi **Bu Prapti**, kebun **Nimas**, kandang **Mahesa**, dermaga **Pandu**, dan terpukau oleh terangnya Pohon Induk **Desa Lumina**.
- **Peran Alur Bab & Quest Sampingan (*"Peta yang Tak Masuk Laporan"*, Bab 5–7):** Muncul kasual sebagai "juru ukur jalan" di Bab 5; jati diri terbuka di Bab 6; penengah penting Desa–Kota–Istana menuju perang besar. Saat melacak karung pajak hilang antara `desa_pertanian` & `kbawah` yang ternyata disisihkan mandor gudang untuk keluarga miskin: **Opsi A (Laporkan resmi demi audit istana)** sistem jangka panjang membaik, tapi mandor ditahan dan warga susah sementara; **Opsi B (Tutup mata & bantu rapikan pembukuan)** warga makan malam ini, tapi Cakra terguncang sadar mulai memakai cara abu-abu.

### 5.5 Duta Soraya Talin — Utusan Dagang Benua Timur (`npc_duta_soraya`)
- **Usia / Lokasi / Faksi:** 36 tahun · `ibu_kota` (Paviliun Utusan) + sesekali di jalur pelabuhan **Teluk Karang** & tepian `desa_pesisir` · Konsorsium Pelabuhan Benua Timur.
- **Identitas Visual Khas (Rig V2):** Siluet tinggi semampai dengan mantel maritim ramping & selendang tersampir miring (terasa "dari negeri seberang"); rambut hitam kebiruan panjang dikepang satu sisi ke bahu depan; mantel **teal laut dalam** bergaris ombak, selendang/ikat pinggang **putih pasir**, lis **tembaga/terakota hangat**; **aksesoris ikonik: lentera kaca kecil berisi serpihan kristal retak yang nyaris padam tergantung di pinggang kiri**.
- **Kepribadian & Gaya Bicara:** Sopan, tenang, puitis-membumi dengan perumpamaan laut & pelita; jauh dari citra "pembeli arogan", menyimpan kesedihan senyap tiap melihat langit terang Lumina.
  - *"Di negeri kalian, malam masih terang oleh lentera dan pohon besar di barat. Kalian belum pernah melihat kota pelabuhan yang lautnya gelap selama tiga musim. Jadi jangan buru-buru menghakimi kenapa kami membayar semahal ini untuk segenggam cahaya."*
  - *"Curiga? Tentu saja aku curiga kristal kalian ikut melemah. Tapi kalau rumahmu sedang padam di seberang lautan, dan tetanggamu mau menjual sumbu pelita dengan harga tinggi—apakah kamu berhenti bertanya dulu, atau langsung membelinya sebelum keluargamu tenggelam dalam gelap?"*
- **Permukaan vs Rahasia Abu-Abu *(Foreshadowing Lintas Benua)*:** Menukar baja halus, kain badai, garam, dan obat asing dengan serpihan kristal & rempah Lumina. Kenyataan pilunya: **kristal di Benua Timur sudah lebih dulu meredup jauh lebih parah**—kota pelabuhan mereka tenggelam dalam kabut panjang dan amukan makhluk pesisir. Serpihan kristal Lumina dibeli sebagai "sumbu darurat" agar mercusuar timur tidak padam; Soraya sadar ia mungkin memindahkan bencana antarbenua, tapi pulang dengan tangan kosong berarti keluarganya di timur takkan selamat dari musim badai.
- **Jaring Relasi:** Menyimpan kisah pelaut timur tentang seorang "Penjaga Cahaya dari barat" (**Selene**); mitra dagang terbesar **Saudagar Prawira** & **Bendahara Dananjaya**; diam-diam ingin bertukar data gejala redup kristal dengan **Rektor Seno** & **Kinanti**; sekoci perantaranya bersandar di dermaga **Nahkoda Pandu** (`desa_pesisir`) & membeli herba penangkal kabut dari **Nimas** (`desa_rempah`).
- **Peran Alur Bab & Quest Sampingan (*"Sumbu Terakhir di Seberang Laut"*, Bab 6–7):** Cap dagangnya muncul di Bab 6; ditemui di `ibu_kota` & pesisir Bab 7, memperluas skala misteri bahwa krisis kristal bersifat lintas benua. Saat satu peti serpihan kristal bekas tambang tua tertahan di pesisir sementara mercusuar kampung adiknya baru padam: **Opsi A (Loloskan peti dengan syarat seluruh catatan gejala Benua Timur diserahkan ke Akademi)** riset Akademi melesat & pasokan obat/baja terjaga, tapi warga pesisir merasa Arka membela pihak luar; **Opsi B (Sita peti untuk menstabilkan lentera lokal/Kuil)** pesisir aman dan Pendeta Elian lega, tapi pasokan baja/obat timur menyusut dan Soraya pergi dengan pesan bahwa *"gelap tidak pernah berhenti di batas pantai."*

---

## 6. Rencana Implementasi Bertahap (Setelah Disetujui Pemilik)

Begitu draf 15 tokoh ini disetujui atau direvisi oleh pemilik, eksekusi ke game Godot dapat langsung dibagi paralel via **Swarm Antigravity 1–4**:
- **Tahap 2 — Visual & Preset Rig V2 Modular:** Menambahkan 15 preset busana + palet unik di `v2_item_catalog.gd` / `outfit_presets.json` serta aksesoris ikonik / potret dialog agar tiap tokoh langsung kontras dari warga figuran.
- **Tahap 3 — Integrasi Dunia, Dialog & Jadwal:**
  - *Agen 1:* Pasang 5 tokoh Desa (`village`, `desa_pertanian`, `desa_rempah`, `desa_ternak`, `desa_pesisir`) + jadwal & dialog `.tres`.
  - *Agen 2:* Pasang 5 tokoh Kota Lumina (`kpermukiman`, `kpasar`, `kakademi`/`arsip`, `kbawah`, rotasi `kgate`–`kbawah`) + upgrade dialog & rumor lintas faksi.
  - *Agen 3:* Pasang 5 tokoh Ibu Kota Kerajaan (`ibu_kota` + kemunculan lapangan Cakra & Soraya) + dialog & papan kabar Istana.
  - *Agen 4:* Lokalisasi `lumina.csv`, entri arsip/jurnal & review integrasi lintas peta.

---

## 7. Lapisan Guild Pemburu & Ksatria Zirah Besar (8 Tokoh Pilar + Upgrade Panglima Gandewa)

> **Status:** `[Disepakati & Terpasang di Game — kgate, meadow, ibu_kota, Zirah Besar & Greatsword V2, Dialog Bercabang, & Jadwal 24 Jam]`  
> **Nama Organisasi:** **Balai Pemburu Tapak Senja** *(akrab disebut **Balai Tapak** / **Balai Pemburu**)* — bermarkas di `SouthGuildHallW`, `SouthWorkshopW`, dan papan `mercenary_bounty` di Gerbang Kota Lumina (`kgate.tscn`), dengan cabang lapangan di `meadow` & `road`.  
> **Semboyan:** *"Bukan tameng Istana, bukan anjing Saudagar—tapak kami milik jalanan yang tak berani dilalui siapa pun."*  
> **Sistem Peringkat (4 Tingkat):** **I. Besi** *(Perintis)* → **II. Perunggu** *(Perambah)* → **III. Perak** *(Pemburu Inti)* → **IV. Surya** *(Taring Surya — legenda hidup)*.

### 7.1 Peta Ringkas 8 Tokoh Pilar Guild Pemburu & Ksatria Zirah Besar

| # | ID Usulan | Node Name | Nama & Role Guild | Peringkat | Lokasi Scene | Layer Rig V2 (`hair / top / bottom / boots / held`) | Palet 3 Warna & Aksesoris Ikonik | Kompromi Abu-Abu Inti |
| :-: | :--- | :--- | :--- | :---: | :--- | :--- | :--- | :--- |
| 16 | `npc_guild_baskara` | `KetuaBaskara` | **Baskara**, Ketua Balai Pemburu *(Guildmaster)* | Surya (Purnatugas) | `kgate` (depan `SouthGuildHallW`) | `elder` / `heavy_plate` / `pants` / `greaves` / `greatsword` | `#6B747B` · `#4A3B32` · `#B86B35` — *Zirah Besar besi arang, jubah tembaga, & Greatsword legendaris* | Tolak wajib militer Gandewa di depan umum, tapi diam-diam terima 2 kontrak tambang tertutup Prawira demi sewa Balai & santunan pemburu gugur |
| 17 | `npc_guild_tantri` | `JuruKontrakTantri` | **Tantri**, Juru Kontrak & Peringkat *(Handler / Clerk)* | Pengurus | `kgate` (samping papan `mercenary_bounty`) | `ponytail` / `tunic` / `skirt` / `boots` / `none` | `#2F5D62` · `#E6D5B8` · `#9E3B33` — *Papan jepit kontrak berkait lencana & stempel lilin merah* | Sembunyikan kontrak kaya yang janggal di laci terkunci demi lindungi pemula—melanggar aturan papan & tak sengaja menguras kas Balai |
| 18 | `npc_guild_lingga` | `PerakitLingga` | **Lingga**, Perakit Senjata & Quartermaster *(Artificer)* | Pengurus | `kgate` (antara `SouthWorkshopW` & Balai) | `woodsman` / `apron` / `pants` / `boots` / `iron_spear` | `#5C3A28` · `#3A3D42` · `#D97A2B` — *Sabuk perkakas tabung Minyak Bilah Api & taring monster* | Lawan monopoli baja Dananjaya dengan membeli bijih gelap & campur serbuk kristal ilegal agar senjata 5 gaya pemburu tak patah |
| 19 | `npc_dirga` | `PemburuDirga` | **Dirga** *"Bilah Abu"*, Pemburu Peringkat Surya *(Ace Hunter / Rival Tempur)* | Surya | `kgate` (halaman Balai) · senja `road` | `woodsman` / `heavy_plate` / `pants` / `greaves` / `greatsword` | `#3B424D` · `#6B4532` · `#C99A52` — *Zirah Besar gelap arang & Greatsword raksasa berbalut 3 lencana patah* | Diam-diam ambil kontrak "pembersihan senyap" dari Prawira demi menafkahi keluarga 3 rekannya yang gugur di tambang tua |
| 20 | `npc_lintang` | `PengintaiLintang` | **Lintang**, Pengintai & Pelacak Bestiarium *(Field Scout)* | Perak | `meadow` (persimpangan Padang Angin) · senja `road` | `ponytail` / `leather_vest` / `pants` / `boots` / `none` | `#567546` · `#D4A862` · `#5C402C` — *Tabung gulungan peta migrasi & bandul kuningan arah angin* | Tahan peta sarang utuh dari papan umum demi cegah perburuan liar, namun jual "jam aman jalan raya" ke kafilah swasta tanpa cek peti |
| 21 | `npc_yuda` | `PemburuYuda` | **Yuda**, Pemburu Muda Kota Bawah *(Rookie Partner)* | Besi | `kgate` (depan papan kontrak) · sore `kpasar` | `spiky` / `tunic` / `shorts` / `boots` / `iron_sword` | `#B5563C` · `#D8C59E` · `#464B54` — *Lencana kayu Peringkat Besi retak diikat benang merah* | Ambil kerja kawal malam tanpa cap lilin dari makelar Prawira demi melunasi utang obat paru-paru ibunya di Kota Bawah |
| 22 | `npc_guild_damar` | `KsatriaDamar` | **Ksatria Damar** *"Tembok Besi"*, Vanguard Tank Balai | Perak | `kgate` (gerbang halaman Balai Guild) | `greathelm` / `heavy_plate` / `pants` / `greaves` / `greatsword` | `#525B66` · `#7A3B2E` · `#D6A449` — *Ketopong Zirah penuh berjambul merah bata, Zirah Besar, & Greatsword* | Tak pernah melepas helm sejak wajahnya terluka saat menyelamatkan pemula; diam-diam membayar utang perisai/obat pemburu muda dari tabungan pensiunnya |
| 23 | `npc_ksatria_wira` | `KsatriaWira` | **Ksatria Wira** *"Garda Surya"*, Pengawal Utama Takhta | Garda Istana | `ibu_kota` (tangga kanan Istana) | `greathelm` / `heavy_plate` / `pants` / `greaves` / `greatsword` | `#C8D4E3` · `#1F335C` · `#E3BA59` — *Ketopong Zirah perak-emas berjambul biru nilam, Zirah Besar berkilau, & Greatsword Surya* | Setia mutlak pada Ratu Wali Nirmala, tetapi diam-diam mencatat pergerakan pasukan rahasia Panglima Gandewa karena curiga Gandewa melampaui titah Takhta |

### 7.2 Dossier Singkat & Quest Moral 6 Tokoh Guild Pemburu

- **Ketua Baskara (`KetuaBaskara`, 56 thn):** Veteran kawan lama **Kapten Bratasena** & rival ideologis **Panglima Gandewa**. Mengakui cap **Arena Master** (`kbawah`) untuk naik ke Peringkat Perunggu, menghormati **Pemburu Raka**, dan menampung pemuda putus asa rekomendasi **Kang Jati**.
  - *Dialog:* *"Panglima Gandewa ingin memakaikan seragam besi ke punggung anak-anakku; Saudagar Prawira ingin menempelkan cap dagang di dahi mereka. Pemburu masih berdiri di sini justru karena kami memilih sendiri di jalan mana kami mati."*
  - *Quest Moral — "Piagam di Antara Dua Cap":* Pilih teken pengawalan terbatas Prawira, terima status milisi cadangan lewat jaminan Bratasena, atau tutup tunggakan Balai mandiri lewat 2 buruan darurat + petisi netralitas **Wakil Dewan Widya**.
- **Juru Kontrak Tantri (`JuruKontrakTantri`, 29 thn):** Pengelola papan `mercenary_bounty` yang trauma setelah sepupunya gugur di kontrak kawal peti kristal. Bertukar data amukan monster secara diam-diam dengan **Kinanti** & **Pemburu Raka**, serta mengirim rekap korban jalan raya ke **Widya**.
  - *Dialog:* *"Lembar merah di pojok kanan itu jangan disentuh dulu—upahnya memang dua kali lipat, tapi pemesannya nggak mau tulis jenis makhluknya. Kalau ada orang kaya bayar mahal tanpa sebut nama buruannya, biasanya yang dibeli nyawamu."*
  - *Quest Moral — "Lembar di Laci Terkunci":* Bela penyaringan Tantri, ambil kontrak Gua Batu atas nama Arka & bagi upah untuk keluarga pemburu muda, atau serahkan kontrak jebakan itu ke Bratasena & Kinanti.
- **Perakit Lingga (`PerakitLingga`, 42 thn):** Senior sejalur tempa dengan **Pak Besi** (`village`) dan pemasok bilah/perkakas untuk **Kang Jati** & **Arena Master**; menopang langsung **5 gaya tempur Arka** (Pedang, Kapak, Tombak, Palu Perang, Tangan Kosong), Minyak Bilah Api, dan jebakan buruan.
  - *Dialog:* *"Bawa ke sini Palu Perangmu—pantas hantaman ketiganya agak meleset, pasak kepalanya kendor dua milimeter! Ketemu cangkang batu di Gua Batu, gagang kayak gini bisa patah duluan sebelum musuhnya jatuh."*
  - *Quest Moral — "Baja Bertanda Palu Retak":* Amankan 3 batang baja murni dari gerobak **Bendahara Dananjaya** yang terguling & musnahkan serbuk kristal gelapnya, laporkan resmi ke Bratasena/Widya, atau bagi dua dengan bengkel warga Kota Bawah.
- **Dirga "Bilah Abu" (`PemburuDirga`, 34 thn):** Pemburu Peringkat Surya (Ace Hunter) & **tolok ukur tempur (*sparring rival*)** Arka. Menyalurkan santunan rahasia ke keluarga 3 rekannya yang gugur lewat **Kang Jati**, menyisihkan sisik monster anomali untuk **Kinanti**, dan membeli salep asli hanya dari **Nimas**.
  - *Dialog:* *"Kuda-kudamu waktu narik napas masih kebaca setengah detik terlalu lambat. Kalau kebiasaan itu kamu bawa masuk Gua Batu atau ketemu monster bermata kristal, nggak ada yang sempat narik kamu keluar."*
  - *Quest Moral — "Tiga Lencana di Lorong Dingin":* Bersama Dirga menumbangkan Golem Anomali di `cave` lalu menemukan berkas percepatan tambang 4 tahun lalu—bongkar ke Kinanti/Bratasena (santunan gelap Prawira terputus) atau simpan demi keluarga korban sambil menyalin data retakan kristal.
- **Lintang (`PengintaiLintang`, 29 thn):** Kurator lapangan **Bestiarium** & pelacak migrasi monster di `meadow`/`road`. Bertukar kode torehan kayu dengan **Pemburu Raka**, mencocokkan layunya lumut lumen dengan **Nimas**, mengirim sketsa ke **Kinanti**, dan mengajari **Pangeran Cakra** membaca jejak roda gerobak gelap.
  - *Dialog:* *"Jangan injak lumpur di kirimu—itu bekas cakar serigala yang lari ke selatan subuh tadi. Anehnya, mereka bukan ngejar mangsa, tapi kabur dari arah timur laut."*
  - *Quest Moral — "Jejak di Luar Peta":* Buka peta migrasi penuh ke Balai & Bratasena (risiko pemburu liar menjarah habitat) atau simpan di lingkaran senyap Lintang–Kinanti–Nimas sambil pasang peringatan umum.
- **Yuda (`PemburuYuda`, 19 thn):** Pemburu muda Peringkat Besi dari `kbawah`, sebaya & saingan sehat Arka, mengidolakan **Dirga** setengah mati dan berutang budi pada perawatan **Kang Jati** untuk ibunya.
  - *Dialog:* *"Gampang buat orang yang nggak ditagih bunga obat tiap awal bulan buat bilang 'sabar, naik pelan-pelan'. Kalau kontrak biasa cuma cukup buat beli roti, terus ibuku mau berobat pakai apa?"*
  - *Quest Moral — "Kontrak Tanpa Cap Lilin":* Selamatkan Yuda yang dijebak jadi umpan pengalih peti kristal makelar Prawira—paksa ia merobek kontrak gelap & lunasi utang ibunya lewat jalur sah bersama Nimas, atau tutup mata demi upah terakhirnya (membuat Jati & Dirga lebih dingin pada Arka).

---

## 8. Indeks Referensi Langsung `.dialogue` & Hepta-Quest 7/7 `.quest` (Godot 4.7.2)

Seluruh 15 Tokoh Pilar (dan seluruh **76/76 NPC** di `godot/data/dialogues/dm/`, total **83 berkas `.dialogue`** bersama 7 misi Quest Weaver) telah memiliki berkas dialog bercabang (`DMCompiler 0 error`, bebas shadowing Bab 4–5, dilengkapi blok `~ dampak_pilihan` reaktif **16 flag** dengan **488 cabang reaksi**) serta terhubung ke **Hepta-Quest 7/7 Quest Weaver v1.5.0** (`295` node / `318` koneksi · [`PETA_JALAN_BAB5_BENANG_MERAH.md`](PETA_JALAN_BAB5_BENANG_MERAH.md) · [`PETA_REAKSI_DIALOG_14_FLAG.md`](PETA_REAKSI_DIALOG_14_FLAG.md)):

| # | Tokoh Pilar | ID Kanon | Berkas `.dialogue` (`godot/data/dialogues/dm/`) | Keterlibatan Misi `.quest` (`godot/data/quests_weaver/`) |
| :-: | :--- | :--- | :--- | :--- |
| 1 | **Galih** | `npc_galih` | `galih_greet.dialogue` | **BM2** (`tapal_jalan_sunyi.quest` + `dm/quests/bm2_tapal_jalan_sunyi.dialogue`) |
| 2 | **Bu Prapti** | `npc_prapti` | `prapti_greet.dialogue` | **BM1** (`karung_tak_bernomor.quest` + `dm/quests/bm1_karung_tak_bernomor.dialogue`) |
| 3 | **Nimas** | `npc_nimas` | `nimas_greet.dialogue` | **BM3** (`akar_dan_dermaga.quest` + `dm/quests/bm3_akar_dan_dermaga.dialogue`) |
| 4 | **Juragan Mahesa** | `npc_mahesa` | `mahesa_greet.dialogue` | **BM2** (`tapal_jalan_sunyi.quest`) |
| 5 | **Nahkoda Pandu** | `npc_pandu` | `pandu_greet.dialogue` | **BM3** (`akar_dan_dermaga.quest`) |
| 6 | **Wakil Dewan Widya** | `npc_dewan_widya` | `dewan_widya_greet.dialogue` | **BM1** (`karung_tak_bernomor.quest`) & **Misi #4** (`nota_cap_kuningan.quest`) |
| 7 | **Saudagar Prawira** | `npc_prawira` | `prawira_greet.dialogue` | **BM1**, **BM2**, & **Misi #4** (`nota_cap_kuningan.quest`) |
| 8 | **Rektor Seno** | `npc_seno` | `seno_greet.dialogue` | **BM3** (`akar_dan_dermaga.quest`) & **Misi #5** (`buku_tandingan.quest`) |
| 9 | **Kang Jati** | `npc_jati` | `jati_greet.dialogue` | **BM1** (`karung_tak_bernomor.quest`) |
| 10 | **Kinanti** | `npc_kinanti` | `kinanti_greet.dialogue` | **BM2**, **BM3**, & **Misi #5** (`buku_tandingan.quest` + `dm/quests/bm_buku_tandingan.dialogue`) |
| 11 | **Ratu Wali Nirmala** | `npc_wali_nirmala` | `wali_nirmala_greet.dialogue` | **Misi #5** (`buku_tandingan.quest`) & audit BM1 (`ibu_kota`) |
| 12 | **Panglima Gandewa** | `npc_panglima_gandewa` | `panglima_gandewa_greet.dialogue` | **Misi #6** (`gerbang_sendaru.quest` + `dm/quests/bm_gerbang_sendaru.dialogue`) |
| 13 | **Bendahara Dananjaya** | `npc_bendahara_dananjaya` | `bendahara_dananjaya_greet.dialogue` | **BM1**, **BM2** (`bm2_dananjaya_evidence`), & **Misi #6** (`gerbang_sendaru.quest`) |
| 14 | **Pangeran Cakra** | `npc_pangeran_cakra` | `pangeran_cakra_greet.dialogue` | **Misi #5** (`buku_tandingan.quest`) & **Misi #6** (`gerbang_sendaru.quest`) |
| 15 | **Duta Soraya** | `npc_duta_soraya` | `duta_soraya_greet.dialogue` | **BM3** (`akar_dan_dermaga.quest`) & **Misi #5** (`buku_tandingan.quest`) |

*(Catatan: 8 tokoh Balai Pemburu Tapak Senja & Garda Istana — **Ketua Baskara**, **Juru Kontrak Tantri**, **Perakit Lingga**, **Pemburu Dirga**, **Pengintai Lintang**, **Pemburu Yuda**, **Ksatria Damar**, **Kapten Bratasena** pada Misi #2, #4 `nota_cap_kuningan.quest`, & #7 **`balai_tapak_senja.quest`**, serta **Ksatria Wira** pada Misi #6 `gerbang_sendaru.quest` — masing-masing juga memiliki berkas `.dialogue` aktif & reaktif **16 flag** di `godot/data/dialogues/dm/`.)*
