# Laporan Final Ekosistem Narasi, Dialog, & Misi Bercabang — Legenda Lumina

> **Siklus Penyelesaian:** Siklus 6 (`final-dialogue-sweep-and-quest-sync`)  
> **Target Engine:** Godot 4.7.2 (`GL Compatibility`, `480×270`, PC/Mac & Android)  
> **Status Verifikasi:** Lulus Penuh (`VERIFY_76_DM` = `0` error, `VERIFY_QUEST_SYNC_TOTAL` = `132` node / `0` mismatch)  
> **Kebijakan Konten:** Bahasa Indonesia penuh, **0 spoiler** `docs/SPOILER_ENDING.md`

---

## 1. Ringkasan Eksekutif

Seluruh infrastruktur narasi, dialog interaktif, misi bercabang, lokalisasi, serta perangkat bantu desain cerita untuk **Legenda Lumina** telah diselaraskan, dibersihkan dari sisa penamaan lama, dan diverifikasi secara *headless* pada Godot 4.7.2:

| Pilar Ekosistem | Cakupan Final | Lokasi Utama | Status |
| :--- | :--- | :--- | :---: |
| **Dialog Interaktif (`.dialogue`)** | **76 berkas** (`73` NPC + `3` Trilogi Benang Merah), 100% terkompilasi `DMCompiler` & termuat `ResourceLoader` | `godot/data/dialogues/dm/` & `dm/quests/` | **TERVERIFIKASI** |
| **Trilogi Misi Bercabang (`.quest`)** | **3 graf biner Quest Weaver v1.5.0**, total **132 node** & **147 koneksi**, 8 cabang keputusan | `godot/data/quests_weaver/` & `godot/tools/build_quest_*.gd` | **TERVERIFIKASI** |
| **Adapter & Bridge Quest Weaver** | **3 skrip adapter/bridge** *non-breaking* (standby 0 overhead saat plugin belum aktif) | `godot/systems/quest_weaver_bridge/` | **SIAP PAKAI** |
| **Lokalisasi Bahasa Indonesia** | **1.741 baris** `lumina.csv` selaras kanon 5 Desa, 21 wilayah aktif, & `docs/NPC_ROSTER.md` | `godot/localization/lumina.csv` | **TERVERIFIKASI** |
| **2 MCP Server Narasi & Worldbuilding** | `ai-writers-workshop` (28+ tools, 44 berkas karakter) & `vibe-worldbuilding` (11 tools, 20 entri lore) | `.mcp_tools/` (terdaftar di T3 Code) | **AKTIF** |
| **Prototyping Flowchart Twine 2** | **Twine 2.12.1** lokal + berkas impor resmi alur utama & percabangan | `/Applications/Twine.app` & `eksperimen/Alur_Legenda_Lumina_Twine.html` | **TERPASANG** |
| **5 Alat Visual HTML Narasi** | 5 dasbor/ensiklopedia/simulator mandiri *offline* untuk tinjauan cepat tanpa membuka editor | `eksperimen/` | **SIAP BUKA** |

---

## 2. Sapu Bersih Penamaan Lama Siklus 6 (`.dialogue`)

Seluruh 76 berkas `.dialogue` dipindai ulang terhadap penamaan lama, konflik nama tokoh, serta tanda baca non-standar (*em-dash* `—` / *en-dash* `–`). Tiga berkas yang masih menyimpan sisa penamaan lama telah dibersihkan 100%:

| Berkas Target | Perubahan yang Diterapkan | Jumlah Penggantian | Acuan Kanon |
| :--- | :--- | :---: | :--- |
| `godot/data/dialogues/dm/clinic_nurse_greet.dialogue` | Speaker `Perawat Sari:` -> `Perawat Kenanga:` | 14 baris | `lumina.csv` & `docs/NPC_ROSTER.md` (menghindari tabrakan dengan Bu Sari pemilik kios Desa Lumina) |
| `godot/data/dialogues/dm/night_merchant_greet.dialogue` | Sebutan `Perawat Sari` -> `Perawat Kenanga` | 2 baris | Sinkron dengan Klinik Timur di Distrik Permukiman |
| `godot/data/dialogues/dm/joko_greet.dialogue` | `Desa Kincir` -> `kincir angin Padang Angin` / `Kincir angin Padang Angin` | 3 baris | Kanon 5 Desa (`Desa Lumina`, `Desa Pertanian`, `Desa Rempah`, `Desa Ternak`, `Desa Pesisir`) + `Padang Angin` |

Setelah pembersihan dan impor ulang (`Godot --headless --import --quit`), seluruh 76 berkas lolos verifikasi penuh tanpa satu pun *compile error*, *load error*, *em-dash*, *en-dash*, ataupun istilah lama.

---

## 3. Matriks Cross-Check 1:1 Trilogi `.dialogue` vs `.quest` (132 Node)

Audit silang dilakukan secara manual dan otomatis (memuat langsung berkas biner `.quest` via `QuestGraphResource.from_dictionary()`) terhadap ketiga misi **Benang Merah Bab 5**. Hasil: **0 mismatch** di seluruh nama flag, variabel `SwitchNode`, nilai cabang, dan flag hasil dunia.

### 3.1 Ringkasan Struktur Trilogi Graf `.quest`

| Benang Merah | Berkas `.quest` & Builder | Berkas `.dialogue` | `quest_id` | Prasyarat `story_stage` | Node | Koneksi | Cabang |
| :--- | :--- | :--- | :--- | :---: | :---: | :---: | :---: |
| **BM1: Pangan & Pajak** | `karung_tak_bernomor.quest`<br>(`build_quest_karung_tak_bernomor.gd`) | `dm/quests/bm1_karung_tak_bernomor.dialogue` | `bm1_karung_tak_bernomor` | `>= 17` | 42 | 48 | 3 (`opsi_a`, `opsi_b`, `opsi_c`) |
| **BM2: Rantai Serpihan Kristal** | `tapal_jalan_sunyi.quest`<br>(`build_quest_tapal_jalan_sunyi.gd`) | `dm/quests/bm2_tapal_jalan_sunyi.dialogue` | `bm2_rantai_kristal` | `>= 17` | 49 | 55 | 3 (`opsi_a`, `opsi_b`, `opsi_c`) |
| **BM3: Rahasia Segel & Ekologi** | `akar_dan_dermaga.quest`<br>(`build_quest_akar_dan_dermaga.gd`) | `dm/quests/bm3_akar_dan_dermaga.dialogue` | `bm3_segel_ekologi` | `>= 15` | 41 | 44 | 2 (`opsi_a`, `opsi_b`) |
| **Total Trilogi** | **3 graf biner tervalidasi** | **3 skrip dialog misi** | — | — | **132** | **147** | **8 cabang** |

### 3.2 Matriks Sinkronisasi Flag, Variabel, & Event 1:1

#### BM1 — *Karung Tak Bernomor* (`ktb_*` & `bm1_*`)
| Tahap / Cabang | Kunci di `karung_tak_bernomor.quest` | Kunci di `bm1_karung_tak_bernomor.dialogue` | Sinkron |
| :--- | :--- | :--- | :---: |
| Mulai Misi | `lumina_set_flag` -> `ktb_started = true` | `GameState.set_flag("ktb_started", true)` | 100% |
| Petunjuk Investigasi | `obj_hear_prapti`, `obj_check_gudang`, `obj_check_kbawah` (`Synchronize` 2 jalur) | `ktb_clue_prapti`, `ktb_clue_joko`, `ktb_clue_jati`, `ktb_clue_cakra` | 100% |
| Siap Keputusan | `lumina_set_flag` -> `ktb_ready_for_verdict = true` | `GameState.set_flag("ktb_ready_for_verdict", true)` | 100% |
| Event Listener & Switch | `ktb_choice_selected` (`choice`) -> `Switch(ktb_branch_choice)`: `opsi_a`, `opsi_b`, `opsi_c` | `ktb_branch_choice` = `"opsi_a"` / `"opsi_b"` / `"opsi_c"` | 100% |
| Opsi A (Istana) | `ktb_outcome = "bela_petani_istana"`, `bm1_pajak_ditinjau_istana = true`, bond `npc_prapti +20` | `ktb_outcome = "bela_petani_istana"`, `bm1_pajak_ditinjau_istana = true` | 100% |
| Opsi B (Serikat/Dewan) | `ktb_outcome = "negosiasi_serikat_dewan"`, `bm1_kuota_kompromi_aktif = true`, bond `npc_dewan_widya +15` | `ktb_outcome = "negosiasi_serikat_dewan"`, `bm1_kuota_kompromi_aktif = true` | 100% |
| Opsi C (Kota Bawah) | `ktb_outcome = "jalur_gelap_kota_bawah"`, `bm1_jalur_pangan_terbuka = true`, bond `npc_jati +20` | `ktb_outcome = "jalur_gelap_kota_bawah"`, `bm1_jalur_pangan_terbuka = true` | 100% |
| Selesai | `lumina_set_flag` -> `ktb_done = true` | `GameState.set_flag("ktb_done", true)` | 100% |

#### BM2 — *Tapal di Jalan Sunyi* (`bm2_*`)
| Tahap / Cabang | Kunci di `tapal_jalan_sunyi.quest` | Kunci di `bm2_tapal_jalan_sunyi.dialogue` | Sinkron |
| :--- | :--- | :--- | :---: |
| Mulai Misi | `lumina_set_flag` -> `bm2_started = true` | `GameState.set_flag("bm2_started", true)` | 100% |
| Petunjuk Investigasi | `bm2_clue_klausul`, `bm2_clue_jalan_tikus`, `bm2_clue_manifes` (`Synchronize` 2 dari 3) | `bm2_clue_klausul`, `bm2_clue_jalan_tikus`, `bm2_clue_manifes` (+ opsional `bm2_clue_prawira`) | 100% |
| Siap Keputusan | `lumina_set_flag` -> `bm2_ready_for_verdict = true` | `GameState.set_flag("bm2_ready_for_verdict", true)` | 100% |
| Event Listener & Switch | `bm2_verdict_selected` (`choice`) -> `Switch(bm2_branch_choice)`: `opsi_a`, `opsi_b`, `opsi_c` | `bm2_branch_choice` = `"opsi_a"` / `"opsi_b"` / `"opsi_c"` | 100% |
| Opsi A (Kontrak Terbatas) | `bm2_outcome = "kontrak_galih_aktif"`, `bm2_kontrak_galih_aktif`, `bm2_forest_scavengers_spawn`, bond `npc_galih +15`, `npc_mahesa +15` | `bm2_outcome = "kontrak_galih_aktif"`, `bm2_kontrak_galih_aktif`, `bm2_forest_scavengers_spawn` | 100% |
| Opsi B (Bongkar & Sita) | `bm2_outcome = "jalur_tikus_disegel"`, `bm2_jalur_tikus_disegel`, `bm2_galih_fined`, bond `npc_elder_name +15`, `npc_bratasena +15` | `bm2_outcome = "jalur_tikus_disegel"`, `bm2_jalur_tikus_disegel`, `bm2_galih_fined` | 100% |
| Opsi C (Tandai Peti) | `bm2_outcome = "peti_bertanda_dilacak"`, `bm2_peti_bertanda_dilacak`, `bm2_dananjaya_evidence`, bond `npc_kinanti +20` | `bm2_outcome = "peti_bertanda_dilacak"`, `bm2_peti_bertanda_dilacak`, `bm2_dananjaya_evidence` | 100% |
| Selesai | `lumina_set_flag` -> `bm2_done = true` | `GameState.set_flag("bm2_done", true)` | 100% |

#### BM3 — *Akar yang Terlalu Cepat Dipetik* (`bm3_*`)
| Tahap / Cabang | Kunci di `akar_dan_dermaga.quest` | Kunci di `bm3_akar_dan_dermaga.dialogue` | Sinkron |
| :--- | :--- | :--- | :---: |
| Mulai Misi | `lumina_set_flag` -> `bm3_started = true` | `GameState.set_flag("bm3_started", true)` | 100% |
| Petunjuk Investigasi | `bm3_clue_akademi`, `bm3_clue_timur` (`Synchronize` wajib 2/2) | `bm3_clue_akademi` & `bm3_clue_timur` (syarat `and` di hub) + pelengkap `bm3_clue_nimas`, `bm3_clue_pandu` | 100% |
| Siap Keputusan | `lumina_set_flag` -> `bm3_ready_for_verdict = true` | `GameState.set_flag("bm3_ready_for_verdict", true)` | 100% |
| Event Listener & Switch | `bm3_verdict_selected` (`choice`) -> `Switch(bm3_branch_choice)`: `opsi_a`, `opsi_b` | `bm3_branch_choice` = `"opsi_a"` / `"opsi_b"` | 100% |
| Opsi A (Sita Keras) | `bm3_outcome = "ekologi_pulih_keras"`, `bm3_ekologi_pulih_keras`, `bm3_glass_supply_cut`, bond `npc_nimas +15`, `npc_seno +10` | `bm3_outcome = "ekologi_pulih_keras"`, `bm3_ekologi_pulih_keras`, `bm3_glass_supply_cut` | 100% |
| Opsi B (Bergilir & Manifes) | `bm3_outcome = "manifes_timur_terbuka"`, `bm3_manifes_timur_terbuka`, `bm3_serikat_warehouse_leaked`, bond `npc_kinanti +20`, `npc_pandu +15`, `npc_duta_soraya +15` | `bm3_outcome = "manifes_timur_terbuka"`, `bm3_manifes_timur_terbuka`, `bm3_serikat_warehouse_leaked` | 100% |
| Selesai | `lumina_set_flag` -> `bm3_done = true` | `GameState.set_flag("bm3_done", true)` | 100% |

> **Catatan Integrasi Runtime Sinyal (`EventListenerNode`):**  
> Saat ini plugin **Quest Weaver v1.5.0** berada dalam mode *standby* (belum diaktifkan di `godot/project.godot`) sehingga ketiga berkas `bm1..3.dialogue` sengaja hanya memanggil `GameState.set_flag(...)` agar 100% aman dijalankan tanpa ketergantungan autoload baru. Begitu plugin Quest Weaver & autoload `LuminaQuestBridge` diaktifkan, pemicuan ketiga `EventListenerNode` (`ktb_choice_selected`, `bm2_verdict_selected`, `bm3_verdict_selected`) cukup disambungkan lewat `LuminaQuestBridge.fire_story_event(...)` atau penerusan otomatis saat flag `*_branch_choice` berubah.

---

## 4. Tiga Adapter & Jembatan Quest Weaver (`godot/systems/quest_weaver_bridge/`)

Seluruh jembatan dibangun mengikuti prinsip **Coexistence Hibrida (*Non-Breaking*)** sehingga 19 misi linier & 6 pencapaian di `QuestDatabase` tetap berjalan utuh tanpa gangguan:

1. **`LuminaQuestBridge`** (`godot/systems/quest_weaver_bridge/lumina_quest_bridge.gd`):
   - Mendeteksi `QuestWeaverGlobal` saat `_ready()`; berjalan dengan 0 overhead ketika plugin belum aktif.
   - Menyinkronkan variabel inti (`story_stage`, `world_day`, `player_level`) dan seluruh flag berprefiks `ktb_`, `bm1_`, `bm2_`, `bm3_`, `qw_` satu arah ke `QWGameState`.
   - Meneruskan event game (`map_changed`, `enemy_defeated`, `dialogue_finished`, `quest_updated`) ke Quest Weaver, serta menangani event balik `lumina_set_flag`, `lumina_add_bond`, `lumina_notify`, dan `lumina_play_dialogue`.
   - Menyediakan `export_save_dict()` / `import_save_dict()` untuk Save v5+ dan `get_journal_entries()` / `get_primary_tracker_text()` untuk `JournalMenu` & `HudOverlay`.
2. **`LuminaQuestInventoryAdapter`** (`godot/systems/quest_weaver_bridge/lumina_quest_inventory_adapter.gd`):
   - Implementasi `QuestInventoryAdapterBase` yang menghubungkan `count_item`, `check_item`, `give_item`, dan `take_item` ke `GameStateStore.ref`.
   - Mendukung item reguler (`wheat_sack`, `herb`, `bread_mila`, `sea_salt`, `ore`, `shard`, `hi_potion`, `ether`, `dew_moss_tonic`), perlengkapan unik (`ItemDatabase`, `CharmDatabase`, dengan proteksi anti-hapus pada node `TAKE`), serta mata uang virtual `&"gold"` dan `&"exp"`.
3. **`LuminaQuestKillAdapter`** (`godot/systems/quest_weaver_bridge/lumina_quest_kill_adapter.gd`):
   - Implementasi `QuestKillAdapterBase` yang membaca `GameStateStore.ref.defeated_enemies` secara deterministik dan merespons `EventsBus.ref.enemy_defeated`.
   - Mendukung ID musuh spesifik (mis. `&"slaver"`), `&"any"`, serta grup `&"any_bandit"` (`slaver`, `bandit_archer`, `bandit_brute`).

---

## 5. Lokalisasi, Perangkat MCP, Twine 2, & 5 Alat Visual HTML

### 5.1 Lokalisasi Bahasa Indonesia
- **`godot/localization/lumina.csv`**: **1.741 baris** (header + seluruh kunci UI, wilayah, NPC, komoditas, misi, dan dialog).
- Seluruh penamaan wilayah (`Desa Lumina`, `Desa Pertanian`, `Desa Rempah`, `Desa Ternak`, `Desa Pesisir`, `Padang Angin`, `Kota Lumina` 5 distrik, `Ibu Kota Kerajaan`) dan tokoh (`Perawat Kenanga`, `Bu Sari`, `Bu Prapti`, `Pak Joko`, dll.) telah disinkronkan antara CSV, 76 berkas `.dialogue`, dan `docs/NPC_ROSTER.md`.

### 5.2 Dua MCP Server Narasi & Worldbuilding (`.mcp_tools/`)
| Server MCP | Lokasi & Basis Data | Kapabilitas & Artefak Terbangun |
| :--- | :--- | :--- |
| **`ai-writers-workshop`** | `.mcp_tools/ai_writers_workshop/output/` | 28+ tools manajemen cerita: proyek narasi, **44 berkas profil karakter & arc**, plotline, simbolik, analisis narasi, dan *knowledge graph* berbasis berkas. |
| **`vibe-worldbuilding`** | `.mcp_tools/worlds/benua_lumina-a0455302/` | 11 tools worldbuilding: taksonomi dunia, **20 entri lore Markdown** Benua Lumina, audit konsistensi dunia (`analyze_world_consistency`), dan generator situs statis lore. |

### 5.3 Twine 2.12.1
- Terpasang lokal di `/Applications/Twine.app` untuk penyuntingan visual graf percabangan.
- Berkas impor resmi tersedia di **`eksperimen/Alur_Legenda_Lumina_Twine.html`** (`17 KB`) sehingga seluruh percabangan cerita utama & 3 Benang Merah bisa langsung dibuka dan diuji di Twine 2.

### 5.4 Lima Alat Visual HTML Narasi di `eksperimen/`
| No | Berkas HTML (`eksperimen/`) | Ukuran | Fungsi Utama |
| :---: | :--- | :---: | :--- |
| 1 | `Peta_Alur_Cerita_Legenda_Lumina.html` | 76 KB | Peta alur cerita interaktif & jaring hubungan faksi, wilayah, serta 3 Benang Merah dari Prolog hingga Bab 5. |
| 2 | `Simulasi_Cerita_Legenda_Lumina.html` | 65 KB | Simulator naratif interaktif bergaya *playable storybook* (Prolog – Bab 5) untuk menguji alur keputusan dan perubahan flag secara langsung di peramban. |
| 3 | `Wiki_Lore_Benua_Lumina.html` | 110 KB | Ensiklopedia visual & Wiki Lore terindeks untuk 21 wilayah, 15 Tokoh Pilar, faksi, sejarah, dan ekonomi Benua Lumina. |
| 4 | `Visualisasi_Quest_Weaver_Benang_Merah.html` | 58 KB | Inspektor graf node visual untuk Trilogi Quest Weaver (BM1 42 node, BM2 49 node, BM3 41 node) lengkap dengan filter cabang, flag, dan hadiah. |
| 5 | `Pusat_Visual_Narasi_dan_Dunia_Lumina.html` | 33 KB | Portal terpadu (*hub*) seluruh alat visual narasi, perangkat MCP/Twine, dan galeri arsitektur 50° Legenda Lumina. |

---

## 6. Bukti Verifikasi Headless Godot 4.7.2 (`VERIFY_76_DM`)

Verifikasi dijalankan menggunakan **Godot Engine v4.7.2** mode `--headless` penuh (tanpa membuka jendela GUI) yang mengompilasi seluruh 76 berkas `.dialogue` lewat `DMCompiler.compile_string()`, memuatnya lewat `ResourceLoader.load()`, memindai tanda baca & istilah terlarang, mengecek cakupan Bab 4/5 (`story_stage >= 15..18`), serta memvalidasi kecocokan 1:1 terhadap 3 berkas biner `.quest`:

```text
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

VERIFY_QUEST_SYNC id=bm1 nodes=42 conns=48 flags=6 vars=4 cases=3
VERIFY_QUEST_SYNC id=bm2 nodes=49 conns=55 flags=12 vars=4 cases=3
VERIFY_QUEST_SYNC id=bm3 nodes=41 conns=44 flags=9 vars=3 cases=2
VERIFY_QUEST_SYNC_TOTAL quests=3 nodes=132 conns=147 mismatches=0
VERIFY_76_DM dm_files=73 quest_files=3 total=76 compile_errors=0 load_errors=0 em_dash=0 en_dash=0 forbid_hits_all=0 dm_bab45=73/73
EXIT_CODE=0
```

---

## 7. Daftar Cek Singkat Aktivasi Quest Weaver di Masa Depan

Ketika pemilik siap mengaktifkan misi bercabang Quest Weaver di dalam game:
1. Aktifkan plugin `quest_weaver` di `Project Settings -> Plugins` (`godot/project.godot`).
2. Daftarkan `LuminaQuestBridge` (`res://systems/quest_weaver_bridge/lumina_quest_bridge.gd`) sebagai Autoload.
3. Arahkan `quest_weaver_settings.tres` ke `LuminaQuestInventoryAdapter`, `LuminaQuestKillAdapter`, dan folder pindai `res://data/quests_weaver/`.
4. Sambungkan `LuminaQuestBridge.export_save_dict()` / `import_save_dict()` ke `SaveService` serta pemicuan `fire_story_event()` untuk 3 event pilihan (`ktb_choice_selected`, `bm2_verdict_selected`, `bm3_verdict_selected`).
