# Legenda Lumina — Game Design Direction

> **Wajib dibaca sebelum menambah cerita, misi, bab, NPC, atau boss.**
> Bagian 1 adalah arahan dari pemilik proyek (jangan diubah tanpa izin).
> Aturan dunia, wilayah, dan lokasi ada di `docs/WORLD_DESIGN.md`.
> Bagian 2 adalah story bible yang menerjemahkan arahan itu ke cerita Legenda Lumina.

---

# Bagian 1 — Arahan pemilik proyek

## Visi

**Identitas Inti (Keputusan Pemilik — 14 Desember 2026):**
> **Action-RPG Souls-lite yang punya Rumah Cozy** *(ala Valheim × Rune Factory — cepat main, minim teks).*

Siklus Utama (*Core Loop*):
1. **Action-RPG Souls-lite (Tulang Punggung):** pertarungan stamina, *dodge/roll*, kombo & jurus elemen, eksplorasi benua, dan bos menantang untuk membawa pulang material tempa, benih langka, bahan dekorasi, dan jurus baru.
2. **Cozy, Farming, & Building (Markas / "Bonfire" Hangat):** bertani & memasak memberi *buff* kuat sebelum ekspedisi; membangun & menghias Rumah Arka meningkatkan **Level Kenyamanan (*Comfort*)** yang memperpanjang & memperkuat **Rested Buff** (regenerasi stamina, HP maks, serangan) setiap kali tidur.
3. **RPG & Role Karakter:** NPC/rekan punya fungsi gameplay nyata (Pandai Besi, Koki/Peramu, Guru Jurus, Pemburu).
4. **Prolog & Cerita Action-First (Minim Teks):** pemain langsung memegang kontrol dalam hitungan detik; cerita berjalan lewat aksi di layar, gelembung bicara singkat, dan eksplorasi lingkungan (lore mendalam bersifat opsional).

Legenda Lumina adalah action RPG pixel-art yang berfokus pada:
- eksplorasi
- misteri
- perkembangan karakter
- hubungan dengan NPC
- dunia yang bereaksi terhadap tindakan pemain
- cerita panjang yang berkembang secara bertahap

Game TIDAK boleh terasa seperti:
Map → Dungeon → Boss → Reward → Next Map.

Boss adalah bagian dari cerita, bukan tujuan akhir cerita.

## Prinsip Storytelling

Cerita harus:
1. Memberikan tujuan jangka pendek.
2. Menanam misteri jangka menengah.
3. Memiliki misteri utama jangka panjang.
4. Memberikan alasan emosional kepada pemain untuk peduli.
5. Mengungkap informasi secara bertahap.

Setiap chapter idealnya:
- menjawab beberapa pertanyaan lama
- membuka pertanyaan baru
- memperkenalkan konflik
- mengembangkan karakter atau dunia
- memberikan payoff terhadap foreshadowing sebelumnya

Jangan menyelesaikan misteri utama terlalu cepat.

## Pacing

Jangan memaksa setiap chapter memiliki boss.

Tidak semua konflik harus diselesaikan dengan pertarungan.

Gunakan:
- eksplorasi
- NPC
- puzzle
- investigasi
- perjalanan
- environmental storytelling
- pilihan pemain
- event dunia
- dungeon
- boss

sebagai variasi ritme.

## Tujuan Pemain

Pemain harus memiliki beberapa lapisan tujuan:

### Immediate Goal
Apa yang harus dilakukan sekarang?

### Mid-term Goal
Apa masalah yang sedang diselidiki?

### Long-term Goal
Apa misteri besar yang perlahan terungkap?

Jangan menjadikan "kalahkan boss" sebagai satu-satunya tujuan.

---

# Bagian 2 — Story bible & Sistem Narasi Kanon (Godot 4.7.2)

> **Catatan Kanon Aktif:** Detail lengkap 15 Tokoh Pilar, Balai Pemburu Tapak Senja, 21 wilayah aktif, dan 3 Benang Merah dunia ada di `docs/CHARACTER_BIBLE.md`, `docs/BENUA_LUMINA.md`, dan `docs/STORY_JOURNAL.md`. Arka adalah **pemuda desa biasa** yang bertumbuh lewat latihan, pilihan sosial-ekologi, dan ikatan dengan warga — **bukan** pahlawan terpilih yang mengandalkan mukjizat atau garis keturunan sakti.

## Misteri utama & 3 Benang Merah (jangka panjang)

**Kerangka rahasia bertahap (JANGAN diungkap sekaligus):**
- Arka dibesarkan di Desa Lumina oleh **Tetua Bram** setelah kehilangan orang tuanya dalam tragedi masa lalu dekat Kristal Lumina.
- Ibunya, **Selene**, adalah mantan penjaga dan peneliti segel tua yang bertahun-tahun lalu memperkuat segel di bawah pohon besar desa agar makhluk purba yang memakan cahaya tetap tertidur, lalu menghilang. Kini segel itu melemah.
- Makhluk di bawah akar tidak bisa bergerak bebas, sehingga ia **berbisik** kepada mereka yang terluka atau putus asa. Raja Goblin, Morgath, dan Kryos terpengaruh oleh bisikan tersebut — konflik mereka bukan hitam-putih.
- **Tetua Bram** menyimpan catatan lama tentang Selene dan segel desa karena takut krisis yang sama terulang bila rahasia itu jatuh ke tangan pihak yang serakah di ibu kota.
- Selain ancaman segel purba, Benua Lumina diguncang oleh **3 Benang Merah Politik-Ekonomi & Ekologi** (terbuka penuh pada Bab 4–5):
  1. **BM1 — Pajak & Pangan (*Karung Tak Bernomor*):** Ketimpangan kuota gandum antara **Desa Pertanian** (Bu Prapti), **Serikat Dagang** (Saudagar Prawira), **Istana** (Bendahara Dananjaya), dan warga **Kota Bawah**.
  2. **BM2 — Rantai Serpihan Kristal (*Tapal di Jalan Sunyi & Tinta di Atas Kontrak*):** Penyelundupan serpihan kristal lewat **Desa Ternak** (Galih), jaringan jalan tikus (Juragan Mahesa), dan buku catatan gerbang (Kapten Bratasena).
  3. **BM3 — Rahasia Segel & Ekologi (*Akar yang Terlalu Cepat Dipetik & Lentera di Ujung Dermaga*):** Eksploitasi akar rempah di **Desa Rempah** (Nimas), pengujian sampel di **Akademi Cahaya** (Kinanti), dan manifes kapal di **Desa Pesisir** (Nahkoda Pandu & Duta Soraya).

**Pertanyaan yang dibuka ke pemain (bertahap):**
1. Kenapa kristal-kristal meredup bersamaan? (Bab 1)
2. Siapa "suara" yang disebut para pemimpin monster? (Bab 1–3, makin jelas)
3. Siapa yang diuntungkan oleh kekacauan pasokan pangan, serpihan kristal, dan rempah di seluruh benua? (Bab 3–5)
4. Apa yang disembunyikan Tetua Bram tentang tragedi lama desa? (Bab 4+)
5. Siapa ibu Arka (Selene), ke mana jejaknya mengarah, dan bagaimana menjaga keseimbangan segel? (bab tengah hingga akhir)

## Peta pengungkapan per bab

| Bab | Tujuan langsung | Misteri tengah | Yang ditanam / dijawab |
| --- | --- | --- | --- |
| 1 (aktif) | Pulihkan Kristal Lumina | Kenapa monster mengamuk? | Tanam: Raja Goblin bergumam "Suara itu berjanji..." saat kalah. Kristal meredup serentak di beberapa wilayah. |
| 2 (aktif) | Hentikan Morgath di Rawa Senja | Siapa Morgath, kenapa benci desa? | Jawab: Morgath mantan murid yang terusir. Tanam: Morgath menyebut bisikan dari bawah akar; Pertapa Sura mengenal nama **Selene**. |
| 3 (aktif) | Nyalakan obor, hadapi Kryos di Puncak Beku | Siapa yang membangunkan naga? | Jawab: Morgath membangunkan Kryos. Tanam: Kryos terbangun karena bisikan dan terganggunya keseimbangan kristal; relief tua menggambarkan peneliti segel (Selene). |
| 4 (aktif — stage 15–16) | Selidiki mimpi buruk & ketegangan desa-kota | Ada apa di bawah pohon desa & siapa di balik krisis pasokan? | **Tanpa boss wajib.** Investigasi: kesaksian warga, petunjuk lingkungan, dan pilihan konfrontasi Tetua Bram. Mulai membuka BM3 (*Segel & Ekologi*). |
| 5 (aktif — stage 17–18) | Telusuri jejak Selene & selesaikan 3 Benang Merah | Bagaimana keputusan pemain membentuk koalisi Benua Lumina? | 5 Desa, 5 Distrik Kota Lumina, Ibu Kota Kerajaan, serta 3 misi investigasi bercabang BM1/BM2/BM3 yang menggeser flag dunia & ikatan NPC. |
| Akhir | **Perang besar** (dikunci pemilik) | — | Segel retak dan pasukan bayangan muncul dari titik-titik kristal yang pernah meredup. Seluruh pilihan sekutu & 3 Benang Merah memberi dampak nyata pada pertahanan benua. |

## Ending: perang besar (keputusan pemilik, dikunci)

- **Pemicu:** segel di bawah akar melemah drastis sehingga pasukan bayangan menyerbu dari wilayah-wilayah kristal (hutan, rawa, puncak).
- **Sekutu = hasil pilihan & hubungan pemain** (payoff sistem hubungan NPC dan 3 Benang Merah sepanjang cerita). Keputusan pemain di Desa Pertanian, Desa Ternak, Desa Rempah, Desa Pesisir, Balai Pemburu Tapak Senja, Akademi Cahaya, dan Kota Lumina menentukan siapa yang berdiri di garis depan.
- **Bentuk main (rencana):** bertahan bersama sekutu terpilih, memilih front yang diprioritaskan, lalu turun menghadapi krisis inti di bawah akar bersama para sekutu yang percaya pada Arka.
- **Pacing:** bab-bab menjelang akhir memberi ruang investigasi, perjalanan, dan pembangunan hubungan agar puncak konflik terasa berdampak emosional.

## Aturan penerapan untuk agent

- **Jangan ubah alur Bab 1–3 secara besar** tanpa izin pemilik. Penambahan foreshadowing kecil (1–2 baris dialog, prasasti) diperbolehkan bila selaras kanon.
- **Setiap bab baru:** selaraskan dulu dengan `docs/CHARACTER_BIBLE.md` dan `docs/STORY_JOURNAL.md`, lalu pastikan variasi ritme (investigasi/perjalanan bergantian dengan dungeon/boss).
- **Tidak semua bab punya boss.**
- **Tiga lapis tujuan** selalu terlihat oleh pemain melalui Jurnal Misi & catatan progres.
- **Dunia bereaksi:** peristiwa besar mengubah dialog NPC, kondisi lingkungan (contoh: kabut Rawa Senja mereda pasca Morgath, pemulihan ekologi pasca BM3), dan reaksi 11 NPC layanan pada tiap pita babak baru.
- **Pengungkapan bertahap:** satu bab maksimal menjawab 1–2 pertanyaan besar dan membuka 1–2 pertanyaan baru.
- Semua teks game dan dokumentasi dalam **Bahasa Indonesia** yang natural (0 em-dash, 0 jargon Inggris di dialog).

## Ekosistem Alat Narasi, Percabangan & Visualisasi (Godot 4.7.2)

Seluruh narasi Legenda Lumina dikelola secara terstruktur dan dapat diverifikasi otomatis (tanpa spoiler ending):

| Lapisan | Aset / Lokasi | Status Terverifikasi |
| :--- | :--- | :--- |
| **Dialog In-Game (`Dialogue Manager 3`)** | `godot/data/dialogues/dm/` (`73` berkas NPC) + `dm/quests/` (`3` berkas BM1–BM3) | **76 `.dialogue`**, `DMCompiler 0 error`, skor kesehatan **97/100**, 100% bebas shadowing Bab 4–5 & 11/11 NPC layanan dapat diakses via pita babak (`npc.gd`), `lumina.csv` **1.741 baris** (`BAD=0 EM=0 EN=0`). |
| **Graf Misi Bercabang (`Quest Weaver v1.5.0`)** | `godot/data/quests_weaver/{karung_tak_bernomor,tapal_jalan_sunyi,akar_dan_dermaga}.quest` + `godot/systems/quest_weaver_bridge/` | **Trilogi BM1–BM3 lengkap:** **132 node, 147 koneksi, `validation_errors = 0`**, terhubung ke `LuminaQuestBridge`, `LuminaQuestInventoryAdapter`, & `LuminaQuestKillAdapter` (`quest_weaver_settings.tres` & `quest_registry.tres` tersanitasi). |
| **MCP Worldbuilding & Narasi** | `.mcp_tools/worlds/benua_lumina-a0455302` (`vibe-worldbuilding`) & `.mcp_tools/ai_writers_workshop/` (`ai-writers-workshop`) | 12 entri utama + 20 halaman Static Lore Wiki (`vibe-worldbuilding`); 20 tokoh, 5 *character arcs*, & 3 *plotlines* BM1–BM3 (`ai-writers-workshop`). |
| **Twine 2 & 6+ Alat Visual HTML Mandiri** | `eksperimen/` (dapat dibuka langsung lewat *double-click* di browser) | `Pusat_Visual_Narasi_dan_Dunia_Lumina.html` (Hub terpadu), `Peta_Alur_Cerita_Legenda_Lumina.html`, `Simulasi_Cerita_Legenda_Lumina.html` (29 node), `Alur_Legenda_Lumina_Twine.html` (29 passage, 50 link siap Twine 2.12.1), `Wiki_Lore_Benua_Lumina.html` (72 entri, 805 cross-links), `Visualisasi_Quest_Weaver_Benang_Merah.html` (64 node, 71 kabel Bezier), `Galeri_Bangunan_50deg_Lumina.html` (32 bangunan), dan `Peta_Audit_21_Wilayah_Lumina.html`. |

## Arah gameplay: ala Dimraeth (disetujui pemilik 13 Nov 2026)
Target jangka panjang: action RPG pixel art dunia terbuka dengan pertarungan **Souls-lite "menantang tapi adil"**, build yang dalam, markas yang berkembang, dan ikatan dengan sekutu. Main di PC/Mac dan Android tetap prioritas: ancang-ancang musuh harus jelas, ada opsi Santai & kontrol sentuh.

| Pilar | Isi | Status (Godot 4.7.2) |
|---|---|---|
| 1. Pertarungan Souls-lite | serang & berguling memakai stamina, kombo 3 tahap, *hit-stop* & getar layar, bidik bantu opsional, Botol Cahaya isi ulang, bos 2 fase | **Aktif** (`godot/systems/player/`, `godot/systems/combat/`) |
| 2. Build, jurus & kerajinan | 5 jurus elemen + guru jurus, 6 senjata, 4 zirah, 9 resep tempa/kerajinan, sistem memancing & memasak | **Aktif** (`godot/core/`, `godot/data/`) |
| 3. Markas & 21 Wilayah | Rumah Arka & 5 Desa, 5 Distrik Kota Lumina, Ibu Kota Kerajaan, serta 10 wilayah alam liar/kuil (seluruh bangunan 50° ortogonal tajam + siang-malam & cuaca) | **Aktif** (`godot/maps/`, Save v5) |
| 4. Sekutu, ikatan & 3 Benang Merah | 15 Tokoh Pilar + Balai Pemburu Tapak Senja, sistem ikatan & 3 misi investigasi bercabang BM1–BM3 yang memengaruhi kondisi dunia | **Aktif** (Dialog DM3 + Trilogi `.quest` Quest Weaver) |
| 5. Co-op | 2 pemain opsional di masa depan setelah kampanye tunggal matang | ditunda |
