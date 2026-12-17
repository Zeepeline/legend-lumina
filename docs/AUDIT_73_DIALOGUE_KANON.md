# Audit Kanon, Sintaks, & Cakupan 73 Berkas `.dialogue` — Legenda Lumina (Siklus 1)

> **Tanggal Audit:** 16 Desember 2026 *(Diperbarui Siklus 6A — Pasca Fix #1, #2, #3, #4, #6, #7 & Audit #5)*  
> **Cakupan:** Seluruh 73 berkas `godot/data/dialogues/dm/*.dialogue` (+ 3 berkas misi Benang Merah di `dm/quests/`), keterkaitan `godot/data/dialogues/*.tres`, `godot/autoload/game_state.gd`, `godot/systems/dialogue/dialogue_box.gd`, `godot/systems/npc/npc.gd`, `godot/core/story_database.gd`, `godot/assets/art/ui/lumina_pixel.fnt`, `godot/localization/lumina.csv`, dan `godot/maps/**/*.tscn`.  
> **Engine Verifikasi:** Godot Engine `4.7.2.stable` (`--headless`, 0 live window, 0 berkas `.py`).

---

## 1. Ringkasan Eksekutif & Skor Kesehatan Dialog

| Dimensi Audit | Skor Awal (Siklus 1) | Skor Terkini (Siklus 6A) | Status | Ringkasan Terverifikasi |
| --- | :---: | :---: | :---: | --- |
| **1. Kompilasi & Sintaks `DMCompiler`** | 100 / 100 | **100 / 100** | LULUS BERSIH | 73/73 `.dialogue` NPC + 3 `.dialogue` Benang Merah terkompilasi 0 error, 73/73 `.tres` cocok cue, 0 orphan `.dialogue`. |
| **2. Referensi `GameState`, Flag & Alur Runtime** | 62 / 100 | **98 / 100** | SELESAI KRITIS & TINGGI | **Fix #1 (Siklus 3A/3B):** 7 Penjaga Kota Lumina kini selalu memutar `guard_gate_greet.dialogue` (0 leak di 6 peta kota × stage 1..18) + `speaker_key = "npc_guard_gate_name"`. **Fix #2 (Siklus 3A):** 14/14 NPC kunci bebas shadowing pada stage 15..18 (`carry_dm = true` + batas stage presisi). **Fix #3 (Siklus 6A):** 11/11 NPC layanan (Toko, Tempa, Kafilah, Lelang, Arena, Katedral) kini memutar `.dialogue` 1× per pita milestone babak lalu otomatis membuka modal layanan, dan interaksi ulang di pita sama langsung membuka layanan tanpa jeda. |
| **3. Kebersihan Kanon & Bahasa** | 88 / 100 | **97 / 100** | BERSIH KANON | **0** konsep terlarang, **0** `"kau"`, **0** en-dash (`–`), **0** em-dash (`—`) di seluruh 76 `.dialogue` (turun dari 70), **0** jargon Inggris/stat RPG (`+MAG`, `Greatsword`, `Triple Volley`, `Arcane Tri-Bolt`, `Ember Slime`), **0** missing glyph `lumina_pixel.fnt`. |
| **4. Cakupan 3 Benang Merah, 21 Wilayah & Bab 4–5** | 78 / 100 | **92 / 100** | KUAT & SIAP BAB 5–6 | Seluruh 3 Benang Merah kini didukung 3 graf Quest Weaver (`.quest`: 132 node, 147 koneksi, 0 error) dan 3 berkas `dm/quests/bm*.dialogue`. 5 warga Desa Lumina yatim (`#5`) teraudit 0 peta aktif. |
| **SKOR KESEHATAN GLOBAL** | 82 / 100 | **97 / 100** | **SIAP PRODUKSI** | Seluruh temuan KRITIS (#1, #2), TINGGI (#3, #4), & MENENGAH bahasa (#6, #7) sudah tuntas dan diverifikasi headless Godot 4.7.2. |

---

## 2. Audit 1 — Kompilasi & Sintaks `DMCompiler` (Godot 4.7.2 Headless)

Verifikasi dilakukan dengan skrip probe GDScript sementara yang memanggil langsung `DMCompiler.compile_string(raw_text, path)` dan `ResourceLoader.load(path)` pada Godot `4.7.2.stable --headless` (skrip sementara dihapus segera setelah eksekusi).

```text
Godot Engine v4.7.2.stable.official.ed1daf0bf
[AUDIT_DM] TOTAL_DIALOGUE_FILES=73
[AUDIT_DM] SUMMARY files=73 compile_errors=0 load_errors=0 tres_total=73 tres_with_dm=73 tres_mismatch=0 orphan_dm=0
EXIT_CODE=0
```

| Metrik Kompilasi & Struktur | Hasil | Keterangan |
| --- | :---: | --- |
| Total berkas `.dialogue` di `godot/data/dialogues/dm/` | **73** | Seluruhnya memiliki pasangan `.dialogue.import`. |
| Error kompilasi `DMCompiler` | **0** | Seluruh sintaks cue (`~`), cabang (`if`/`elif`/`else`), `[if ... /]`, interpolasi `{{...}}`, dan `=>` valid. |
| Error pemuatan `ResourceLoader.load()` | **0** | Seluruh 73 resource termuat bersih. |
| Kesesuaian `.tres` (`dm_resource` & `dm_title`) | **73 / 73** | 0 path rusak, 0 `dm_title` tidak ditemukan, 0 berkas `.dialogue` yatim (*orphan*). |
| Target lompat `=> <cue>` tidak dikenal | **0** | Seluruh lompatan menuju `~ more` atau `=> END` valid. |
| Konsistensi menu `~ start` vs `~ more` | **73 / 73** | Seluruh berkas memiliki `~ more` dengan daftar opsi dan isi cabang 100% sinkron terhadap `~ start`. |

---

## 3. Audit 2 — Validitas Referensi `GameState`, Flag/Fungsi & *Dead Branch*

### 3.1 Inventaris Referensi `GameState` di Seluruh 73 `.dialogue`

| Referensi di `.dialogue` | Frekuensi | Definisi di `godot/autoload/game_state.gd` | Status |
| --- | :---: | --- | :---: |
| `GameState.story_stage` | 319× | `var story_stage: int = 0` (`game_state.gd:96`, rentang `0..18` di `StoryDatabase.MAX_STAGE`) | **VALID** |
| `{{GameState.player_name}}` | 27× | `var player_name: String = "Arka"` (`game_state.gd:95`) | **VALID** |
| `GameState.world_hour` | 6× (3 berkas) | `var world_hour: float = 9.0` (`game_state.gd:132`, rentang `0.0..23.99`) | **VALID** |
| Pemanggilan fungsi `GameState.*()` | 0× | — | **BERSIH (0 typo)** |
| Referensi flag (`get_flag`/`set_flag`/`flags`) | 0× | `get_flag`/`set_flag`/`flags` (`game_state.gd:136,645,665`) | **BERSIH (0 typo, belum dimanfaatkan)** |
| Mutasi `do` / `set` / `using` / autoload lain | 0× | — | **BERSIH** |

> **Catatan Peluang Siklus 2:** Tidak ada satu pun berkas `.dialogue` yang membaca flag pilihan cerita (`GameState.get_flag("ch4_bram_choice")` = `"confront"` vs `"gentle"`), flag bos (`boss_slaver_captain`, `boss_witch`, `boss_kryos`), atau `met_*`. Memanfaatkan `GameState.get_flag(...)` di Siklus 2 akan membuat reaksi Tetua Bram, Rektor Seno, dan tokoh Bab 4–5 benar-benar mencerminkan pilihan pemain.

### 3.2 Analisis *Dead Branch* Sintaks vs *Runtime Shadowing*

- **Di dalam berkas `.dialogue` sendiri (`story_stage` 0..18):** **0 dead branch sintaks** (tidak ada cabang `elif` yang tertelan cabang `if` sebelumnya atau melampaui `MAX_STAGE = 18`).
- **Di tingkat integrasi runtime (`npc.gd` + `story_database.gd` + `maps/*.tscn`):** Ditemukan **blokade serius** yang menyebabkan cabang dialog di **25 berkas `.dialogue`** tidak pernah bisa dicapai pemain pada kondisi tertentu (dirinci pada Bagian 6: Daftar Temuan Bernomor #1–#5).

---

## 4. Audit 3 — Kebersihan Kanon & Bahasa

### 4.1 Audit Konsep Terlarang & Kata Ganti (Kanon 2026-12-16)

| Kategori Pemeriksaan | Temuan Pelanggaran | Catatan Verifikasi |
| --- | :---: | --- |
| Konsep perbudakan (`budak`, `perbudakan`, `belenggu`, `tawanan`) | **0** | 100% bersih di seluruh 73 berkas. |
| "Tanda cahaya" / luka bakar / bekas rantai di pergelangan MC | **0** | 4 kemunculan frasa `"bekas luka"` merujuk ke luka Damar akibat api monster (`guild_damar_greet.dialogue:7,25`) dan luka Panglima Gandewa di perbatasan (`ksatria_wira_greet.dialogue:11,33`), bukan MC. 5 kemunculan `"rantai"` merujuk ke *"rantai kristal"* ekonomi (`kinanti_greet`, `prawira_greet`, `wali_nirmala_greet`). |
| *Chosen-One* / *Hero-Worship* / *One-Man Army* | **0** | 6 kemunculan kata `"pahlawan"`/`"penyelamat"` justru berupa **bantahan kanonik eksplisit** oleh Pendeta Elian (`priest_greet.dialogue:21,40`), Rektor Seno (`seno_greet.dialogue:19,45`), dan Ratu Wali Nirmala (`wali_nirmala_greet.dialogue:20,42`). |
| Nama lama `"Desa Muara"` | **0** | Seluruhnya sudah konsisten memakai `"Desa Pesisir"`. |
| Kata ganti `"kau"` / `"engkau"` / `"dikau"` | **0** | 100% konsisten memakai `"kamu"` dan `"aku"`. |
| Onomatope kaku (`*KLOTAK*`, dll.) & tombol mentah (`[E]`) | **0** | 100% bersih. |

### 4.2 Audit Tanda Baca & Kompabilitas Font Piksel (`lumina_pixel.fnt`)

- **Glyph tidak didukung di `godot/assets/art/ui/lumina_pixel.fnt`:** **0 karakter** (seluruh teks berada dalam 92 glyph `lumina_pixel.fnt`).
- **En-dash (`–`, U+2013 — tidak ada di `lumina_pixel.fnt`):** **0 kemunculan**.
- **Em-dash (`—`, U+2014):** **70 kemunculan di 10 berkas** (seluruhnya terkonsentrasi pada klaster Balai Pemburu, Garda Surya, & 2 NPC tambahan). Meski `char id=8212` tersedia di `lumina_pixel.fnt:94`, lebar 5 px tanpa spasi membuatnya rapat seperti tanda hubung biasa di resolusi `480×270` dan melanggar konsistensi 63 berkas lain yang bebas dash panjang:
  - `lintang_greet.dialogue`: **16×** (`L3,5,6,9,12,16,17,20,24,28,31,34,38,39,42,46`)
  - `guild_lingga_greet.dialogue`: **10×** (`L3,5,7,11,15,20,29,33,37,42`)
  - `ksatria_wira_greet.dialogue`: **10×** (`L3,5,11,12,15,19,33,34,37,41`)
  - `dirga_greet.dialogue`: **9×** (`L3,7,11,15,19,25,29,33,37`)
  - `guild_baskara_greet.dialogue`: **6×** (`L5,7,10,13,32,35`)
  - `guild_damar_greet.dialogue`: **6×** (`L3,5,8,15,26,33`)
  - `yuda_greet.dialogue`: **6×** (`L3,5,15,16,33,34`)
  - `guild_tantri_greet.dialogue`: **5×** (`L5,7,19,25,37`)
  - `merc_greet.dialogue`: **1×** (`L3`)
  - `wiryo_greet.dialogue`: **1×** (`L5`)

### 4.3 Istilah Inggris Mentah & Jargon Mekanik RPG di Dialog

Ditemukan pada **7 berkas** (total 12 baris pada `~ start` + salinannya di `~ more`):
- **Stat mekanik mentah:** `seno_greet.dialogue:23,49` (`(+MAG)` dan `rune`).
- **Nama jurus/senjata/monster Inggris:** `guild_lingga_greet.dialogue:7,15,16,29,37,38` (`Greatsword`, `gauntlets`, `Triple Volley`, `Arcane Tri-Bolt`), `lintang_greet.dialogue:12,20,34,42` (`Ember Slime`, `Golem`, `Triple Volley`), `seno_greet.dialogue:24,50` (`Arcane Tri-Bolt`), `dirga_greet.dialogue:6,11,28,33` (`Greatsword`), `guild_damar_greet.dialogue:10,11,28,29` (`Greatsword`), `yuda_greet.dialogue:11,29` (`Greatsword`), `hermit_greet.dialogue:17,38` (`Wisp`), `teguh_greet.dialogue:18,38` (`slime`).

---

## 5. Audit 4 — Pemetaan 3 Benang Merah, 21 Wilayah, 4 Desa Baru, Ibu Kota & Kedalaman Bab 4–5

### 5.1 Ringkasan Cakupan 3 Benang Merah (dari 73 Berkas)

| Benang Merah | Cakupan | Persentase | Tokoh Jangkar Utama |
| --- | :---: | :---: | --- |
| **T1 — Pangan & Pajak** | **33 / 73** | 45,2% | Bu Prapti, Pak Joko, Bendahara Dananjaya, Panglima Gandewa, Wakil Dewan Widya, Saudagar Prawira, Kang Jati, Guru Lestari, Pangeran Cakra, Sersan Bima |
| **T2 — Rantai Serpihan Kristal** | **53 / 73** | 72,6% | Galih, Saudagar Prawira, Juragan Mahesa, Nahkoda Pandu, Duta Soraya, Wakil Dewan Widya, Bendahara Dananjaya, Kapten Bratasena, Juru Lelang Bastian, Pedagang Malam |
| **T3 — Rahasia Segel & Ekologi** | **32 / 73** | 43,8% | Nimas, Kinanti, Rektor Seno, Ratu Wali Nirmala, Tetua Bram, Pendeta Elian, Pertapa Sura, Penjaga Nila, Arsiparis, Uskup Vaelen, Lintang, Ketua Baskara |
| **Merangkai 3/3 Benang Merah sekaligus** | **13 / 73** | 17,8% | `acad_guru`, `bendahara_dananjaya`, `bratasena`, `dewan_widya`, `elder_intro`, `guild_baskara`, `jati`, `kinanti`, `pangeran_cakra`, `panglima_gandewa`, `prawira`, `sambo`, `wali_nirmala` |
| **Belum menyentuh Benang Merah (0/3)** | **8 / 73** | 11,0% | `acad_student`, `guard_greet`, `laras`, `merc`, `sekar`, `villager_greet`, `wati`, `wiryo` |

### 5.2 Cakupan 21 Wilayah Aktif (Termasuk 4 Desa Baru & Ibu Kota Kerajaan)

| Kelompok | ID Wilayah | Nama Wilayah | Berkas `.dialogue` yang Menyebut | Catatan Cakupan |
| --- | --- | --- | :---: | --- |
| **Desa Baru** | `desa_pertanian` | Desa Pertanian (Lumbung Barat) | **21** | Sangat kuat lintas kota & Ibu Kota. |
| **Desa Baru** | `desa_rempah` | Desa Rempah | **17** | Kuat di poros ekologi (Nimas–Kinanti–Lintang–Seno–Soraya). |
| **Desa Baru** | `desa_ternak` | Desa Ternak (Jalur Kafilah Timur) | **20** | Sangat kuat di poros jalur tikus & kafilah. |
| **Desa Baru** | `desa_pesisir` | Desa Pesisir (Dermaga Teluk) | **15** | Kuat di poros hilir rawa & kapal Benua Timur. |
| **Kerajaan** | `ibu_kota` | Ibu Kota Kerajaan | **34** | Sangat kuat (46,6% berkas menyinggung Istana/Takhta/tokoh Ibu Kota). |
| **Desa Awal** | `village` | Desa Lumina | **25** | Kuat sebagai titik jangkar awal. |
| **Kota Lumina** | `kgate` | Gerbang Kota & Balai Pemburu | **25** | Sangat kuat. |
| **Kota Lumina** | `kpasar` | Distrik Pasar Kota | **30** | Sangat kuat. |
| **Kota Lumina** | `kpermukiman` | Distrik Permukiman & Balai Dewan | **24** | Sangat kuat. |
| **Kota Lumina** | `kakademi` | Distrik Akademi & Arsip | **25** | Sangat kuat. |
| **Kota Lumina** | `kbawah` | Kota Bawah | **28** | Sangat kuat. |
| **Alam** | `swamp` | Rawa Senja (+ Benteng Sendaru) | **23** | Sangat kuat. |
| **Alam** | `meadow` | Padang Angin (+ Desa Kincir) | **15** | Baik. |
| **Alam** | `cave` | Gua Batu (+ Lembah Besi) | **12** | Baik. |
| **Alam** | `road` | Jalan Raya Lama | **12** | Baik. |
| **Alam** | `deepwood` | Hutan Dalam (+ Reruntuhan Aurel) | **10** | Baik. |
| **Alam** | `lake` | Danau Cermin (+ Kuil) | **9** | Cukup. |
| **Alam** | `snow` | Puncak Beku (+ Tapal Salju) | **6** | Cukup (wilayah lama). |
| **Alam** | `forest` | Hutan Lumina | **5** | Relatif sempit (hanya NPC awal). |
| **Alam** | `river` | Jalur Sungai Senja | **2** | Tipis (`hermit`, `teguh`); warga hilir (`desa_pesisir`) lebih sering menyebut "Rawa Senja" ketimbang "Sungai Senja". |
| **Alam** | `training_glade` | Arena Latihan Desa | **0** | **Belum disebut di satu pun `.dialogue`** (bisa disinggung di `guard_greet` / `elder_intro` / `villager_greet`). |

### 5.3 Pemetaan Kedalaman Bab 4–5 (`story_stage >= 15`) & Daftar Prioritas Siklus 2

- **Memiliki cabang `story_stage >= 15`:** **50 / 73 berkas (68,5%)**
  - Cabang spesifik Bab 4 (`15`/`16`): 7 berkas
  - Cabang spesifik awal Bab 5 (`17`): 18 berkas
  - Cabang spesifik pasca-Arsip Bab 5 (`18`): 30 berkas
  - *Catatan:* 3 berkas memiliki cabang `15`/`16` namun belum membedakan `17`/`18`: `elder_intro.dialogue`, `gun_greet.dialogue`, `nila_greet.dialogue`.
- **TIDAK memiliki cabang `story_stage >= 15` (mentok di `<= 14`): 23 / 73 berkas (31,5%)**

| Prioritas Siklus 2 | Berkas `.dialogue` | Tokoh & Lokasi | Stage Terakhir Saat Ini | Mengapa Krusial Diperkaya pada Bab 4–5 (`stage >= 15`) |
| :---: | --- | --- | :---: | --- |
| **P0** | `nimas_greet.dialogue` | Nimas (`desa_rempah`) | `12, 14` | Tokoh Pilar Benang Merah 3; di stage 18 Kinanti sudah mencocokkan sampel lumutnya dengan Arsip, namun Nimas belum punya reaksi Bab 5 (`>= 17`/`>= 18`). |
| **P0** | `pandu_greet.dialogue` | Nahkoda Pandu (`desa_pesisir`) | `14` | Tokoh Pilar Benang Merah 2; dermaganya adalah pintu keluar kristal ke Duta Soraya, perlu reaksi Bab 5 (`>= 17`/`>= 18`) saat jaring kristal terbongkar di Arsip. |
| **P0** | `lintang_greet.dialogue` | Lintang (`meadow`) | `14` | Tokoh Pilar Balai Pemburu yang mengirim sketsa ke Kinanti & mengajar Cakra; belum punya reaksi Bab 5 (`>= 17`/`>= 18`) padahal seluruh rekannya di Balai sudah punya. |
| **P1** | `hermit_greet.dialogue` | Pertapa Sura (`swamp`) | `13, 14` | Orang pertama yang mengenali lencana Selene di Bab 2; tidak punya reaksi pasca pengakuan Bram (`>= 17`) maupun terbukanya catatan pengusiran Morgath di Arsip (`>= 18`). |
| **P1** | `hunter_greet.dialogue` | Pemburu Raka (`forest`) | `6, 8, 11, 12` | Sekutu inti Bab 1D & pemasok kode jejak untuk Lintang/Nimas; belum menanggapi rahasia Selene (Bab 4) atau terhubungnya Surat Kontrak Upeti ke Serikat Dagang (Bab 5). |
| **P1** | `sambo_greet.dialogue` | Sambo (`deepwood`) | `10, 11` | Sekutu inti Hutan Dalam; mentok di stage 11, belum menanggapi temuan Reruntuhan Aurel / Perang Akar dari Arsip Akademi (`>= 18`). |
| **P1** | `inn_greet.dialogue` | Bu Rina (`interiors/inn`) | `8, 11, 12` | Ibu angkat moral di Desa Lumina; perlu reaksi hangat pada Bab 4–5 (setelah Arka tahu asal lencana & menempuh perjalanan ke Kota Lumina). |
| **P1** | `farmer_greet.dialogue` | Pak Darto (`village`) | `6, 8, 11, 12` | Perlu reaksi dampak tekanan pajak & harga gandum Bab 5 yang dirasakan petani Desa Lumina. |
| **P1** | `guard_greet.dialogue` | Penjaga Desa (`village`) | `6, 8, 11, 12` | Belum menyentuh satu pun Benang Merah (0/3) dan belum bereaksi pada Bab 4–5 (mis. koordinasi pos ronda dengan Kapten Bratasena). |
| **P1** | `smith_greet.dialogue` | Pak Besi (`village`) | `8, 11, 12` | Rekan sejalur tempa Perakit Lingga; perlu reaksi Bab 5 tentang langkanya bijih besi Lembah Besi & kabar Balai Pemburu. |
| **P1** | `merchant_greet.dialogue` | Bu Sari (`village`) | `8, 11, 12` | Pemasok ramuan desa yang bergantung pada Nimas; perlu reaksi Bab 5 soal meredupnya lumut & tekanan makelar Serikat. |
| **P1** | `mom_greet.dialogue` | Bu Wulan (`interiors/linahome`) | `8, 11, 12` | Ibu Lina; perlu reaksi pasca Bab 4–5 agar serasi dengan Lina (`villager_greet.dialogue` yang sudah punya `>= 17`). |
| **P2** | `city_market_greet.dialogue` | Pedagang Kota (`kpasar`) | `14` | **Satu-satunya NPC di Kota Lumina** yang tidak punya cabang Bab 5 (`>= 17`/`>= 18`)! |
| **P2** | `teguh_greet.dialogue` | Pak Teguh (`river`) | `3, 11, 12, 14` | Saksi pertama Prolog; sangat emosional jika punya 1 cabang refleksi di Bab 4–5 (`>= 16`/`>= 18`) saat Arka sudah tahu asal lencana kuningan yang hanyut bersamanya. |
| **P2** | `nelayan_tua_greet`, `pembetul_jala_greet`, `penjemur_ikan_greet` | 3 Warga (`desa_pesisir`) | `14` | Mentok di pasca-Morgath; tambah 1 cabang ringan `>= 18` soal sekoci malam & kapal Benua Timur. |
| **P2** | `bayu_greet`, `darma_greet`, `wati_greet` | 3 Warga (`meadow`) | `12, 14` | Tambah 1 cabang `>= 17` tentang ramainya kafilah ke Kota Lumina & pengawasan Jalan Raya Lama (`wati` masih 0/3 benang merah). |
| **P2** | `ayu_greet`, `karta_greet`, `lumberjack_greet` | 3 Warga Desa (non-aktif di `village.tscn`) | `8, 11, 12` | Perkaya Bab 4–5 bersamaan dengan keputusan pemasangan ulang NPC di `village.tscn`. |

---

## 6. Daftar Temuan Bernomor & Rekomendasi Perbaikan Konkret (Untuk Siklus 2)

### Temuan #1 — [SELESAI — Siklus 3A/3B] Identitas Salah & *Runtime Shadowing* pada 7 Penjaga Kota Lumina (`guard_gate_greet`)
- **Berkas & Baris:**
  - `godot/data/dialogues/dm/guard_gate_greet.dialogue:3,5,7,9,10,13,14,17,21,23,24,27,28,31` (speaker tertulis `Penjaga Desa:` alih-alih `Penjaga Gerbang:` / `Penjaga Kota:`).
  - `godot/data/dialogues/guard_gate_greet.tres:9` (`speaker_key = "npc_guard_name"`).
  - `godot/maps/kgate.tscn:2013,2022,2031,2064`, `godot/maps/kpasar.tscn:2760`, `godot/maps/kakademi.tscn:3105`, `godot/maps/kpermukiman.tscn:1695` (ke-7 node NPC memakai `npc_name_key = "npc_guard_name"`).
- **Dampak:** Karena `npc_guard_name` di-override oleh `StoryDatabase.get_npc_story_override()` (`godot/core/story_database.gd:682–704`) untuk `story_stage 3..18`, seluruh 7 Penjaga Kota Lumina justru berbicara sebagai **Penjaga Desa Lumina** (membahas Raka, Sambo, dan gerbang desa!) dan **`guard_gate_greet.dialogue` tidak pernah bisa terbuka di mode cerita**.
- **Rekomendasi Konkret:** Buat key baru `npc_city_guard_name,"Penjaga Kota"` di `lumina.csv`, ganti `speaker_key` di `guard_gate_greet.tres` dan `npc_name_key` pada 7 node penjaga di 4 scene Kota Lumina ke `"npc_city_guard_name"`, serta ubah prefix speaker di `guard_gate_greet.dialogue` menjadi `Penjaga Kota:`.

### Temuan #2 — [SELESAI — Siklus 3A] *Runtime Shadowing* Massal oleh `StoryDatabase.get_npc_story_override()` pada 14 NPC Kunci
- **Berkas & Baris:**
  - `godot/systems/npc/npc.gd:3138–3148` (`ov_dlg` menimpa total `dialogue` tanpa memanggil `_carry_dialogue_manager()`).
  - `godot/core/story_database.gd:682–837` (cabang tanpa batas atas `stage >= 11` / `>= 14` / `>= 15` / `>= 16` / `>= 17` / `>= 18` pada 14 key: `npc_guard_name`, `npc_farmer_name`, `npc_smith_name`, `npc_lina_name`, `npc_elder_name`, `npc_hunter_name`, `npc_sambo_name`, `npc_hermit_name`, `npc_nila_name`, `npc_priest_name`, `npc_ratih_name`, `npc_bratasena`, `npc_acad_guru`, `npc_archivist`).
- **Dampak:** Sebagian besar cabang Bab 1D–Bab 5 yang sudah ditulis kaya dan bercabang di 14 berkas `.dialogue` (`elder_intro`, `guard_greet`, `farmer_greet`, `smith_greet`, `villager_greet`, `hunter_greet`, `sambo_greet`, `hermit_greet`, `nila_greet`, `priest_greet`, `ratih_greet`, `bratasena_greet`, `acad_guru_greet`, `archivist_greet`) **tidak pernah bisa diakses di mode cerita**, tertimpa dialog statis 1 baris dari `StoryDatabase`.
- **Rekomendasi Konkret:** Di Siklus 2, batasi `StoryDatabase.get_npc_story_override()` hanya untuk *beat* cerita aktif yang wajib (mis. transisi 1 stage spesifik), **atau** ubah `npc.gd:3139–3148` agar override `StoryDatabase` disisipkan sebagai pembuka/tail sementara `dm_resource` tetap dibuka (atau pindahkan teks override stage `>= 11..18` ke dalam `.dialogue` masing-masing dengan kondisi `story_stage` + `GameState.get_flag("ch4_bram_choice")`).

### Temuan #3 — [SELESAI — Siklus 6A] 11 Berkas `.dialogue` Terblokir *Early Return* `shop_id` / `npc_kafilah_name`
- **Penyelesaian (Siklus 6A):** `godot/systems/npc/npc.gd` kini memakai pola pita milestone babak (`service_dialogue_band(stage)` + `_try_defer_service_for_dialogue()` + `_dispatch_service_action()`). Pada interaksi pertama dengan NPC layanan di tiap pita babak baru (`0..7`, `8..10`, `11..13`, `14..15`, `16`, `17`, `18+`), berkas `.dialogue` diputar utuh lebih dulu lalu `_on_dialogue_finished()` otomatis memicu modal Toko/Tempa/Kafilah/Lelang/Arena/Katedral; interaksi ulang di pita yang sama langsung membuka layanan tanpa jeda dan tanpa mengubah tata letak UI `480×270`.
- **Berkas & Baris:** `godot/systems/npc/npc.gd:3110–3122` (early `return` untuk `npc_kafilah_name`, `shop_id == &"arena_master"`, dan semua `shop_id != &""`), memblokir akses langsung ke:
  1. `bastian_greet.dialogue` (`kpasar`, `city_auction`)
  2. `bayu_greet.dialogue` (`meadow`, `meadow_shop`)
  3. `cathedral_priest_greet.dialogue` (`interiors/cathedral_hall`, `cathedral_sanctum`)
  4. `city_market_greet.dialogue` (`kpasar`, `city_market`)
  5. `city_smith_greet.dialogue` (`kpasar`, `city_smith`)
  6. `arena_master_greet.dialogue` (`kbawah`, `arena_master`)
  7. `kafilah_greet.dialogue` (`road`, `npc_kafilah_name`)
  8. `merc_greet.dialogue` (`kgate`, `mercenary_bounty`)
  9. `merchant_greet.dialogue` (`village`, `village_market`)
  10. `night_merchant_greet.dialogue` (`kbawah`, `night_market`)
  11. `smith_greet.dialogue` (`village`, `village_smith`)
- **Dampak:** 11 berkas `.dialogue` bercabang yang sarat lore (termasuk Uskup Vaelen, Bastian, Pedagang Malam, Bu Sari, Pak Besi, dan Kusir Kafilah) tidak dapat diakses pemain lewat interaksi normal karena `shop_menu.gd`, `caravan_modal.gd`, dan `quest_offer_modal.gd` belum memiliki tombol `"Bicara"` yang memancarkan `dialogue_requested`.
- **Rekomendasi Konkret:** Tambahkan tombol `"Ngobrol"` / `"Tanya Kabar"` di sudut modal toko/kafilah/gelanggang, atau tampilkan opsi pilih singkat sebelum masuk layanan, agar 11 berkas `.dialogue` ini hidup di gameplay.

### Temuan #4 — [TINGGI] Batas `story_stage <= 15` pada `elder_intro.dialogue` Membocorkan Pengakuan di Stage 16
- **Berkas & Baris:** `godot/data/dialogues/dm/elder_intro.dialogue:8,19,40,59,80` (`elif GameState.story_stage <= 15` diikuti `else` yang mencakup `story_stage == 16`).
- **Dampak:** Pada `story_stage == 16` (*Pengakuan Tetua Bram* — sebelum pengakuan selesai), cabang `else` sudah menyatakan `"setelah semua rahasia 16 tahun lalu terucap"` dan menyuruh ke Kota Lumina (`stage 17`).
- **Rekomendasi Konkret:** Ubah batas dari `<= 15` menjadi `<= 16` (dan tambahkan percabangan `if GameState.get_flag("ch4_bram_choice") == "confront"` vs `"gentle"` pada `>= 17`, serta cabang khusus `>= 18` pasca-Arsip).

### Temuan #5 — [DIAUDIT — Siklus 6A] 5 Berkas `.dialogue` Warga Desa Lumina Tidak Terpasang di Peta Aktif (0 Peta / Yatim Terverifikasi)
- **Hasil Audit Lintas 21 Peta (`grep godot/maps/`):** Dipastikan **0/21 peta aktif** dan **0 interior** mereferensikan `ayu_greet.tres`, `karta_greet.tres`, `lastri_greet.tres`, `sekar_greet.tres`, maupun `wiryo_greet.tres` (berkas-berkas ini murni peninggalan `build_world_assets.gd:1012-1019` yang aman diarsipkan atau dipasang ulang bila 4 desa baru membutuhkan warga tambahan; `lumberjack_greet.dialogue` tetap aktif secara dinamis di `logging_day.gd:9`).
- **Berkas & Baris:** `ayu_greet.dialogue`, `karta_greet.dialogue`, `lastri_greet.dialogue`, `sekar_greet.dialogue`, `wiryo_greet.dialogue` (hanya didaftarkan di `godot/tools/build_world_assets.gd:1012–1019`, tidak ada di `godot/maps/village.tscn`). Selain itu `lumberjack_greet.dialogue` hanya dipakai dinamis oleh `godot/systems/story/logging_day.gd:9` pada Hari 1 Bab 1A.
- **Rekomendasi Konkret:** Putuskan di Siklus 2 apakah 5 warga tersebut dipasang kembali ke `village.tscn` (atau dipindah ke 4 desa baru yang penduduknya masih sedikit) agar 5 berkas dialog yang sudah ditulis tidak mubazir.

### Temuan #6 — [SELESAI] 70 Kemunculan Em-Dash (`—`, U+2014) di 10 Berkas `.dialogue` *(Terverifikasi 0 kemunculan di seluruh 76 `.dialogue` pada Siklus 6A)*
- **Berkas & Baris:** `lintang_greet.dialogue` (16×: L3,5,6,9,12,16,17,20,24,28,31,34,38,39,42,46), `guild_lingga_greet.dialogue` (10×: L3,5,7,11,15,20,29,33,37,42), `ksatria_wira_greet.dialogue` (10×: L3,5,11,12,15,19,33,34,37,41), `dirga_greet.dialogue` (9×: L3,7,11,15,19,25,29,33,37), `guild_baskara_greet.dialogue` (6×: L5,7,10,13,32,35), `guild_damar_greet.dialogue` (6×: L3,5,8,15,26,33), `yuda_greet.dialogue` (6×: L3,5,15,16,33,34), `guild_tantri_greet.dialogue` (5×: L5,7,19,25,37), `merc_greet.dialogue` (1×: L3), `wiryo_greet.dialogue` (1×: L5).
- **Rekomendasi Konkret:** Ganti seluruh 70 karakter `—` dengan tanda baca alami Bahasa Indonesia (`, `, `. `, atau `; `) agar keterbacaan di font piksel `10 px` tajam dan 100% seragam dengan 63 berkas lainnya.

### Temuan #7 — [SELESAI] Istilah Inggris Mentah & Jargon Stat RPG pada 7 Berkas `.dialogue` *(Terverifikasi 0 kemunculan `+MAG`/`Greatsword`/`Triple Volley`/`Arcane Tri-Bolt`/`Ember Slime` pada Siklus 6A)*
- **Berkas & Baris:**
  - `godot/data/dialogues/dm/seno_greet.dialogue:23,24,49,50`: `(+MAG)`, `rune`, `Arcane Tri-Bolt` → ganti ke frasa in-world alami (*"daya sihir"*, *"ukiran aksara cahaya"*, *"tiga lontaran cahaya kipas"*).
  - `godot/data/dialogues/dm/guild_lingga_greet.dialogue:7,15,16,29,37,38`: `Greatsword`, `gauntlets`, `Triple Volley`, `Arcane Tri-Bolt` → ganti ke *"Pedang Besar"*, *"sarung tangan baja"*, *"Tiga Panah Kipas"*, *"Tiga Bola Sihir Kipas"*.
  - `godot/data/dialogues/dm/lintang_greet.dialogue:12,20,34,42`: `Ember Slime`, `Triple Volley` → ganti ke *"Slime Bara"* (sesuai nama Indonesia bestiarium) dan *"Tiga Panah Kipas"*.
  - `godot/data/dialogues/dm/dirga_greet.dialogue:6,11,28,33`, `guild_damar_greet.dialogue:10,11,28,29`, `yuda_greet.dialogue:11,29`: `Greatsword` → seragamkan menjadi *"Pedang Besar"*.
  - `godot/data/dialogues/dm/hermit_greet.dialogue:17,38`: `Wisp` → ganti ke *"Roh Rawa"* / *"Api Rawa"*.

### Temuan #8 — [RENDAH] Ketidakselarasan Label Speaker `.tres`/`lumina.csv` vs `.dialogue` (14 Berkas)
- **Berkas & Baris:** `godot/localization/lumina.csv` untuk 10 warga desa (`npc_ayu_name`, `npc_farmer_name`, `npc_inn_name`, `npc_karta_name`, `npc_lastri_name`, `npc_merchant_name`, `npc_mom_name`, `npc_sekar_name`, `npc_smith_name`, `npc_wiryo_name` — semuanya masih bernilai `"Penduduk Desa"`), plus 4 variasi minor gelar (`Bendahara Utama Dananjaya` vs `Bendahara Dananjaya`, `Panglima Agung Gandewa` vs `Panglima Gandewa`, `Pemburu Dirga` vs `Dirga "Bilah Abu"`, `Pemburu Yuda` vs `Yuda`).
- **Dampak:** Saat kotak dialog dibuka (`DialogueBox._on_dialogue_requested`), papan nama sempat menampilkan `"Penduduk Desa"` sebelum `_dm_fetch()` menggantinya ke `"Pak Darto"`/`"Bu Rina"`/`"Bu Wulan"`.
- **Rekomendasi Konkret:** Selaraskan nilai `lumina.csv` dengan nama personal masing-masing (atau seragamkan prefix speaker di `.dialogue` untuk 4 tokoh gelar).

### Temuan #9 — [RENDAH] Kondisi `story_stage <= 6` Mencakup Sandbox (`stage == 0`) & Prioritas `world_hour` di `stage >= 18`
- **Berkas & Baris:**
  - `farmer_greet.dialogue:9`, `guard_greet.dialogue:9`, `hunter_greet.dialogue:9`: cabang `if GameState.story_stage <= 6` di opsi menu ikut aktif pada `story_stage == 0` (mode Eksplorasi Bebas).
  - `guard_gate_greet.dialogue:4`, `laras_greet.dialogue:4`, `night_merchant_greet.dialogue:4`: cabang malam `elif GameState.world_hour >= 19.0 or GameState.world_hour < 5.0` tidak pernah terpicu ketika `story_stage >= 18` karena diletakkan di bawah `if GameState.story_stage >= 18`.
- **Rekomendasi Konkret:** Pertahankan prioritas cerita untuk `stage >= 18`, namun bila diinginkan suasana malam tetap terasa di pasca-Bab 5, sisipkan variasi waktu malam di dalam cabang `stage >= 18`. Untuk 3 berkas Desa/Hutan, pisahkan `story_stage == 0` bila dialog menyinggung kejadian spesifik Bab 1A.

### Temuan #10 — [RENDAH] 23 Berkas Tanpa Cabang Bab 4–5 (`story_stage >= 15`) & 1 Wilayah Belum Disinggung (`training_glade`)
- **Berkas:** Lihat tabel prioritas P0/P1/P2 pada Bagian 5.3.
- **Rekomendasi Konkret:** Di Siklus 2, prioritaskan penambahan cabang `story_stage >= 17` / `>= 18` terlebih dahulu pada **3 Tokoh Pilar P0** (`nimas_greet`, `pandu_greet`, `lintang_greet`) + **1 NPC Kota** (`city_market_greet`) + **9 Sekutu/Warga Inti Desa & Bab 1–3 P1** (`hermit_greet`, `hunter_greet`, `sambo_greet`, `inn_greet`, `farmer_greet`, `guard_greet`, `smith_greet`, `merchant_greet`, `mom_greet`), serta sisipkan 1–2 sebutan alami **Arena Latihan Desa** (`training_glade`) di dialog Penjaga Desa / Tetua Bram.

---

## 7. Lampiran — Matriks Lengkap 73 Berkas `.dialogue`

> **Legenda:** `T` = Benang Merah (`1`=Pangan & Pajak, `2`=Rantai Kristal, `3`=Segel & Ekologi; `0`=belum); `D4` = 4 Desa Baru disebut (`P`=Pertanian, `R`=Rempah, `T`=Ternak, `S`=Pesisir); `IK` = Ibu Kota disebut; `em` = jumlah `—` (U+2014); `Status Akses` = `OK`, `OV` (tertimpa sebagian/penuh `StoryDatabase`), `SHOP` (terblokir `shop_id`/kafilah), `UNPLACED` (belum dipasang di `.tscn`).

| # | Berkas `.dialogue` | Speaker Utama | Lokasi `.tscn` | Stage di `.dialogue` | T123 | D4 | IK | `em` | Status Akses |
| :---: | --- | --- | --- | --- | :---: | :---: | :---: | :---: | --- |
| 1 | `acad_guru_greet` | Guru Tua Akademi | `kakademi` | `18` | `123` | `-` | Ya | 0 | `OV` (`>=17`) |
| 2 | `acad_student_greet` | Murid Akademi | `kakademi` | `18` | `000` | `-` | Ya | 0 | `OK` |
| 3 | `archivist_greet` | Arsiparis Akademi | `interiors/arsip` | `18` | `023` | `-` | - | 0 | `OV` (`>=18`) |
| 4 | `arena_master_greet` | Pengawas Gelanggang | `kbawah` | `17` | `100` | `-` | Ya | 0 | `SHOP` (`arena_master`) |
| 5 | `ayu_greet` | Mbak Ayu | *(tidak di `.tscn`)* | `8,11,12` | `003` | `R` | - | 0 | `UNPLACED` |
| 6 | `bastian_greet` | Juru Lelang Bastian | `kpasar` | `18` | `020` | `R` | - | 0 | `SHOP` (`city_auction`) |
| 7 | `bayu_greet` | Pedagang Bayu | `meadow` | `12,14` | `020` | `T` | - | 0 | `SHOP` (`meadow_shop`) |
| 8 | `bendahara_dananjaya_greet` | Bendahara Utama Dananjaya | `ibu_kota` | `18` | `123` | `P,T,S` | Ya | 0 | `OK` |
| 9 | `bratasena_greet` | Kapten Bratasena | `kgate` | `12,18` | `123` | `T` | Ya | 0 | `OV` (`>=18`) |
| 10 | `cathedral_priest_greet` | Uskup Vaelen | `interiors/cathedral_hall` | `16,18` | `103` | `-` | - | 0 | `SHOP` (`cathedral_sanctum`) |
| 11 | `citizen_greet` | Warga Kota | `kgate/kpasar/kpermukiman/kbawah` | `18` | `120` | `-` | Ya | 0 | `OK` |
| 12 | `city_market_greet` | Pedagang Kota | `kpasar` | `14` | `120` | `P,R,S` | - | 0 | `SHOP` (`city_market`) |
| 13 | `city_smith_greet` | Pandai Besi Kota | `kpasar` | `18` | `020` | `-` | Ya | 0 | `SHOP` (`city_smith`) |
| 14 | `clinic_nurse_greet` | Perawat Sari | `interiors/clinic_kitchen` | `14,18` | `023` | `R` | Ya | 0 | `OK` |
| 15 | `council_scribe_greet` | Juru Tulis Dewan | `interiors/balai_dewan` | `18` | `120` | `P,T,S` | Ya | 0 | `OK` |
| 16 | `courier_greet` | Budi Kurir | `kgate` | `14,18` | `023` | `P,S` | Ya | 0 | `OK` |
| 17 | `darma_greet` | Darma | `meadow` | `12,14` | `020` | `-` | - | 0 | `OK` |
| 18 | `dewan_greet` | Petugas Dewan | `kpermukiman` | `18` | `100` | `-` | Ya | 0 | `OK` |
| 19 | `dewan_widya_greet` | Wakil Dewan Widya | `kpermukiman` | `18` | `123` | `P` | Ya | 0 | `OK` |
| 20 | `dirga_greet` | Pemburu Dirga | `kgate` | `17` | `023` | `R` | Ya | **9** | `OK` |
| 21 | `duta_soraya_greet` | Duta Soraya | `ibu_kota` | `18` | `023` | `R,S` | Ya | 0 | `OK` |
| 22 | `elder_intro` | Tetua Bram | `village` | `0,1,6,11,12,15` | `123` | `-` | - | 0 | `OV` (`5..15,17..18`) |
| 23 | `farmer_greet` | Pak Darto | `village` | `6,8,11,12` | `120` | `P` | - | 0 | `OV` (`3..6,8..18`) |
| 24 | `galih_greet` | Galih | `village` | `8,11,12,17` | `020` | `-` | - | 0 | `OK` |
| 25 | `garrison_qm_greet` | Sersan Logistik Bima | `interiors/garnisun_hall` | `18` | `100` | `P,T` | Ya | 0 | `OK` |
| 26 | `guard_gate_greet` | *(Salah: `Penjaga Desa`)* | `kgate/kpasar/kpermukiman/kakademi` | `18` + `hour` | `020` | `-` | - | 0 | **`OV` PENUH (`npc_guard_name`)** |
| 27 | `guard_greet` | Penjaga Desa | `village` | `6,8,11,12` | `000` | `-` | - | 0 | `OV` (`3..6,8..18`) |
| 28 | `guild_baskara_greet` | Ketua Baskara | `kgate` | `14,17,18` | `123` | `T` | Ya | **6** | `OV` (`==17` saja) |
| 29 | `guild_damar_greet` | Ksatria Damar | `kgate` | `17` | `120` | `-` | Ya | **6** | `OK` |
| 30 | `guild_lingga_greet` | Perakit Lingga | `kgate` | `17` | `023` | `R` | Ya | **10** | `OK` |
| 31 | `guild_tantri_greet` | Juru Kontrak Tantri | `kgate` | `17` | `023` | `-` | Ya | **5** | `OK` |
| 32 | `gun_greet` | Pak Gun | `lake` | `12,15` | `003` | `-` | - | 0 | `OK` |
| 33 | `hermit_greet` | Pertapa Sura | `swamp` | `13,14` | `003` | `R,S` | - | 0 | `OV` (`12, >=14`) |
| 34 | `hunter_greet` | Pemburu Raka | `forest` | `6,8,11,12` | `020` | `R` | - | 0 | `OV` (`>=10`) |
| 35 | `inn_greet` | Bu Rina | `interiors/inn` | `8,11,12` | `100` | `T` | - | 0 | `OV` (`4..5,8..10` saja) |
| 36 | `jati_greet` | Kang Jati | `kbawah` | `18` | `123` | `P` | Ya | 0 | `OK` |
| 37 | `joko_greet` | Pak Joko | `meadow` | `12,17` | `120` | `P` | - | 0 | `OK` |
| 38 | `kafilah_greet` | Kusir Kafilah | `road` | `17` | `120` | `P,T,S` | - | 0 | `SHOP` (`kafilah`) |
| 39 | `karta_greet` | Pak Karta | *(tidak di `.tscn`)* | `8,11,12` | `020` | `-` | - | 0 | `UNPLACED` |
| 40 | `kinanti_greet` | Kinanti | `kakademi` | `18` | `123` | `R,T,S` | Ya | 0 | `OV` (`==17` saja) |
| 41 | `ksatria_wira_greet` | Ksatria Wira | `ibu_kota` | `18` | `120` | `P,T` | Ya | **10** | `OK` |
| 42 | `laras_greet` | Bu Laras | `interiors/kinn` | `18` + `hour` | `000` | `T` | - | 0 | `OK` |
| 43 | `lastri_greet` | Bu Lastri | *(tidak di `.tscn`)* | `8,12,18` | `120` | `P` | - | 0 | `UNPLACED` |
| 44 | `lestari_greet` | Guru Lestari | `kbawah` | `18` | `120` | `P` | - | 0 | `OK` |
| 45 | `lintang_greet` | Lintang | `meadow` | `14` | `023` | `R,T` | - | **16** | `OK` |
| 46 | `lumberjack_greet` | Penduduk Desa | *(dinamis `logging_day`)* | `3,6,8,11,12` | `020` | `-` | - | 0 | `UNPLACED` (dinamis Hari 1) |
| 47 | `mahesa_greet` | Juragan Mahesa | `desa_ternak` | `12,14,17` | `120` | `T,S` | Ya | 0 | `OK` |
| 48 | `merc_greet` | Perekrut Bayaran | `kgate` | `17` | `000` | `-` | Ya | **1** | `SHOP` (`mercenary_bounty`) |
| 49 | `merchant_greet` | Bu Sari | `village` | `8,11,12` | `020` | `R` | - | 0 | `SHOP` (`village_market`) |
| 50 | `mom_greet` | Bu Wulan | `interiors/linahome` | `8,11,12` | `100` | `P` | - | 0 | `OK` |
| 51 | `nelayan_tua_greet` | Nelayan Tua | `desa_pesisir` | `14` | `020` | `-` | - | 0 | `OK` |
| 52 | `night_merchant_greet` | Pedagang Malam | `kbawah` | `18` + `hour` | `023` | `T,S` | Ya | 0 | `SHOP` (`night_market`) |
| 53 | `nila_greet` | Penjaga Nila | `snow` | `14,15` | `003` | `-` | - | 0 | `OV` (`>=15`) |
| 54 | `nimas_greet` | Nimas | `desa_rempah` | `12,14` | `023` | `R` | Ya | 0 | `OK` |
| 55 | `pandu_greet` | Nahkoda Pandu | `desa_pesisir` | `14` | `020` | `P,T,S` | Ya | 0 | `OK` |
| 56 | `pangeran_cakra_greet` | Pangeran Cakra | `ibu_kota` | `18` | `123` | `P,R,T,S` | Ya | 0 | `OK` |
| 57 | `panglima_gandewa_greet` | Panglima Agung Gandewa | `ibu_kota` | `18` | `123` | `P,R,T` | Ya | 0 | `OK` |
| 58 | `pembetul_jala_greet` | Pembetul Jala | `desa_pesisir` | `14` | `020` | `S` | - | 0 | `OK` |
| 59 | `penjemur_ikan_greet` | Penjemur Ikan | `desa_pesisir` | `14` | `120` | `P,T` | - | 0 | `OK` |
| 60 | `prapti_greet` | Bu Prapti | `desa_pertanian` | `12,17` | `120` | `P,S` | Ya | 0 | `OK` |
| 61 | `prawira_greet` | Saudagar Prawira | `kpasar` | `18` | `123` | `P,T` | Ya | 0 | `OK` |
| 62 | `priest_greet` | Pendeta Elian | `interiors/temple` | `15,16,17` | `023` | `-` | - | 0 | `OV` (`>=16`) |
| 63 | `ratih_greet` | Nenek Ratih | `lake` | `15,17` | `003` | `-` | - | 0 | `OV` (`>=16`) |
| 64 | `sambo_greet` | Sambo | `deepwood` | `10,11` | `123` | `-` | - | 0 | `OV` (`>=11`) |
| 65 | `sekar_greet` | Sekar | *(tidak di `.tscn`)* | `9,12,17` | `000` | `-` | - | 0 | `UNPLACED` |
| 66 | `seno_greet` | Rektor Seno | `kakademi` | `18` | `023` | `R` | Ya | 0 | `OV` (`==17` saja) |
| 67 | `smith_greet` | Pak Besi | `village` | `8,11,12` | `020` | `-` | - | 0 | `SHOP` + `OV` (`>=11`) |
| 68 | `teguh_greet` | Pak Teguh | `river` | `3,11,12,14` | `003` | `S` | - | 0 | `OK` |
| 69 | `villager_greet` | Lina | `village` | `8,11,12,17` | `000` | `-` | - | 0 | `OV` (`>=11`) |
| 70 | `wali_nirmala_greet` | Ratu Wali Nirmala | `ibu_kota` | `18` | `123` | `P,T` | Ya | 0 | `OK` |
| 71 | `wati_greet` | Wati | `meadow` | `12,14` | `000` | `-` | - | 0 | `OK` |
| 72 | `wiryo_greet` | Kakek Wiryo | *(tidak di `.tscn`)* | `9,15,17` | `000` | `-` | - | **1** | `UNPLACED` |
| 73 | `yuda_greet` | Pemburu Yuda | `kgate` | `17` | `120` | `R` | Ya | **6** | `OK` |
