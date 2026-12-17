# Audit Migrasi Save v1-v4 ke v5 & Keutuhan Alur Story Stage 0-18 terhadap Hepta-Quest 7/7

**Tanggal:** 2026-12-17  
**Auditor:** `quest-weaver-research` (Continuous Research & Execution Swarm, Siklus 44C)  
**Cakupan:** `godot/autoload/save_manager.gd` (`SaveService` v5), `godot/core/story_database.gd` (`StoryDatabase` Stage 0-18, 11 Lore Utama, 18 Lore Eksplorasi, 16 Override Dialog NPC), transisi `story_stage` di `story_manager.gd`/`logging_day.gd`/`village_week.gd`, serta keselarasan gerbang 7 graf Hepta-Quest `.quest` *(0 spoiler ending)*.

---

## 1. Ringkasan Eksekutif & Temuan yang Diperbaiki

Probe headless `644` pengecekan (`PROBE_44C_PASS checks=644 failures=0`) dan pemeriksaan `--check-only` (`save_manager.gd` exit `0`, `story_database.gd` exit `0`) lulus 100% setelah seluruh temuan nyata berikut diperbaiki secara terisolasi dan non-breaking:

| # | Berkas | Temuan Nyata Saat Audit | Perbaikan Non-Breaking |
|---|---|---|---|
| **1** | `godot/autoload/save_manager.gd` (`_read_valid_payload`) | **Bypass recovery cadangan `.bak` pada JSON korup tanpa key `"state"`:** `_read_valid_payload()` memanggil `migrate(parsed)` sebelum memastikan `parsed["state"]` berupa `Dictionary`. Akibatnya JSON rusak seperti `{"version": 1, "corrupted": true}` justru dibuatkan `"state": {}` baru oleh `_migrate_1_to_2()` dan diterima sebagai save valid level 1, tanpa pernah memulihkan berkas `.bak` yang sehat. | Ditambahkan validasi `if not ((parsed as Dictionary).get("state", null) is Dictionary): return {}` sebelum `migrate()`. Terbukti langsung di probe: JSON korup tanpa `"state"` ditolak dan `load_slot()` otomatis memulihkan slot dari `.bak` (`last_load_recovered_from_backup == true`). |
| **2** | `godot/core/story_database.gd` (`STAGES` & `DISCOVERY_LORE_ENTRIES`) | **21 em-dash (`—`)** pada teks player-facing: 18 pada `STAGES[*].chapter_title` (Stage 1-18) dan 3 pada `DISCOVERY_LORE_ENTRIES[*].title` (`disc_aurel_ruins`, `disc_dapur_bawah`, `disc_rantai_kristal`). | Seluruh 21 em-dash diganti tanda baca bersih (`: ` / ` ke `) tanpa mengubah satu pun ID stage, ID lore, maupun `req_flag`. |
| **3** | `godot/core/story_database.gd` (`DISCOVERY_LORE_ENTRIES`) | **5 drift istilah lama `Desa Kincir`** pada judul dan isi `disc_batas_ladang`, `disc_dapur_bawah`, dan `disc_meadow_wind_chimes`. | Seluruh 5 kemunculan diselaraskan ke nama kanonik **`Desa Pertanian`** (ID & `req_flag` tetap utuh demi save lama). |
| **4** | `godot/core/story_database.gd` (`get_stage_for`) | **2 petunjuk tombol `[E]` hardcoded** pada teks objektif `immediate` Bab 1A Hari 1 & Hari 2 (baris 392 & 415) yang tidak ramah pengguna controller/sentuh. | Dihapus `[E]` agar teks objektif bersih lintas perangkat (keyboard, gamepad, dan Android/sentuh). |

> **Catatan kompatibilitas save lama:** ID internal `skin_id = "mc2_slave"` di `save_manager.gd` & `game_state.gd` serta ID internal `&"lore_bekas_belenggu"` di `story_database.gd` sengaja tidak diubah agar save v1-v4 tetap memuat mulus tanpa kehilangan data (tidak pernah tampil sebagai teks ke pemain).

---

## 2. Hasil Uji Migrasi Save v1, v2, v3, v4 -> v5

Pengujian dijalankan secara headless pada direktori sementara `user://_audit_mig_tmp` (dibersihkan otomatis setelah selesai; `user://saves` pemain tidak tersentuh):

| Skenario Uji | Masukan Sintetis | Hasil Migrasi & Muat (`SaveService` v5) | Status |
|---|---|---|---|
| **v1 -> v5** | `version: 1`, `story_stage: 10`, `gold: 185`, `flags` (`mila_buried`, `ch1d_raka_met`), `inventory` (`potion: 4`, `herb: 2`), `npc_bonds` (`Lina: 25`, `TetuaBram: 15`) | Rantai `1->2->3->4->5` mengisi default (`flask_max: 3`, `max_mp: 30`, `equipped_weapon_id`, `learned_skills`, `accepted_quests`, `appearance`) sambil mempertahankan 100% `player_name`, `story_stage`, `gold`, `flags`, `inventory`, `npc_bonds`, dan `get_slot_summary()`. | **LULUS** |
| **v2 -> v5** | `version: 2`, `story_stage: 12`, `flask_max: 4`, `flask_charges: 2`, `npc_bonds` (`PemburuRaka: 40`), `inventory` (`hi_potion: 2`, `wood: 5`) | Nilai `flask_max: 4` & `flask_charges: 2` tidak tertimpa default v2; default v3-v5 terisi; seluruh data lama utuh. | **LULUS** |
| **v3 -> v5** | `version: 3`, `story_stage: 15`, `equipped_weapon_id: "iron_sword"`, `max_mp: 45`, `npc_bonds` (`PendetaElian: 55`, `PenjagaNila: 30`), `inventory` (`ether: 3`, `ore: 6`) | Senjata, MP, peta kunjungan, ikatan, dan inventaris utuh; default v4 (`learned_skills` memuat `&"fire"`) dan `appearance` v5 terisi. | **LULUS** |
| **v4 -> v5** | `version: 4`, `story_stage: 17`, `accepted_quests: ["q_herb_gather", "q_wolf_hunt"]`, `claimed_quests: ["q_herb_gather"]`, `learned_skills: ["fire", "ice", "heal"]`, `npc_bonds` (`Lina: 80`, `GuruLestari: 45`) | Quest klasik (`accepted_quests` & `claimed_quests`), jurus, inventaris, dan ikatan utuh 100%; `appearance` preset hero terpasang otomatis. | **LULUS** |
| **v4 + 16 Flag Hepta-Quest (Standby)** | Save v4 yang dimuat + seluruh 16 flag Hepta-Quest + `qw_bond_npc_ketua_baskara: 20`, `qw_bond_npc_juru_tantri: -10` -> `save_slot()` | Tersimpan sebagai `version: 5`, berkas `.bak` terbentuk dari save valid sebelumnya, **0 kebocoran key `"quest_weaver"`** pada mode standby. | **LULUS** |
| **Recovery `.bak` dari JSON Korup** | Slot utama ditimpa `{"version": 1, "corrupted": true}` (tanpa `"state"`) | `_read_valid_payload()` menolak payload cacat dan `load_slot()` otomatis memulihkan slot dari `.bak` (`last_load_recovered_from_backup == true`, `ArkaV4` & `story_stage == 17` utuh). | **LULUS** |
| **v4 -> Bridge Aktif (Test Double)** | Muat v4 tanpa `"quest_weaver"` saat bridge aktif -> tambahkan 16 flag + `qw_bond_*` +/- + quest aktif -> simpan v5 -> muat ulang | Muat v4 memicu soft-reset aman (`import_save_dict({})`, `resets +1`); simpan aktif menulis `"quest_weaver"`; muat ulang memanggil `load_quest_data()` dan memulihkan 16/16 flag serta `qw_bond_*` (+/-) utuh 100%. | **LULUS** |

---

## 3. Audit Alur `StoryDatabase` (Stage 0-18) & Keselarasan Hepta-Quest 7/7

### 3.1 Verifikasi Rantai Transisi Stage 0-18 (0 Deadlock)

Seluruh 19 tahap (`STAGES` 0..18) memiliki transisi progresi jelas di `systems/story/` tanpa celah buntu:

| Stage | Bab & Judul | Sumber Transisi Masuk | Pemicu Lanjut & Catatan Keutuhan |
|---:|---|---|---|
| `0` | Eksplorasi Bebas | Awal permainan / `story_manager.gd:420` | Sandbox bebas; mulai Prolog lewat Pak Teguh / Menu (`prolog_started = true`). |
| `1` | Prolog: Cuci Muka di Tepi Sungai | Save lama di Stage 1 (kompatibel penuh) | Alur baru langsung ke Stage 2 (`story_manager.gd:463`), sementara save lama di Stage 1 tetap punya pemicu `_spawn_reflection_spring()` -> Stage 2 (`:899`). |
| `2` | Prolog: Bertahan Hidup & Menuju Desa | `story_manager.gd:463` / `:899` | Beri + ranting + tiba di Gerbang Selatan Desa Lumina -> Stage 3 (`:1324`). |
| `3` | Bab 1A: Cari Rumah Makan | `story_manager.gd:1324` | Makan di Kedai Daun Emas & bicara Bu Rina -> Stage 4 (`logging_day.gd:279`). |
| `4` | Bab 1A: Hari 1 Bantu Tebang Pohon | `logging_day.gd:279` | Isi 3 kayu di gerobak & lapor Tetua Bram -> Stage 5 (`logging_day.gd:483`). |
| `5` | Bab 1A: Hari 1-2 Adaptasi & Bertani | `logging_day.gd:483` | Sapa Mila, tidur malam 1, garap ladang Pak Darto, patroli, tidur malam 2 -> Stage 6 (`village_week.gd:208`). |
| `6` | Bab 1A: Hari 3-7 Membantu Warga | `village_week.gd:208` | Rangkaian `VillageWeekDatabase` (Hari 3-7) selesai -> Stage 7 (`story_manager.gd:2529`). |
| `7` | Bab 1B: Lawan Serbuan Bandit Penjarah | `story_manager.gd:2529` | Kalahkan 2 Bandit Penjarah (`slaver`) di alun-alun -> Stage 8 (`:2568`). |
| `8` | Bab 1C: Pemakaman Mila | `story_manager.gd:2568` | Makamkan Mila di pohon timur laut desa -> Stage 9 (`:2735`). |
| `9` | Bab 1D: Lacak Jejak di Hutan Lumina | `story_manager.gd:2735` | Periksa 2 jejak gerobak & temui Pemburu Raka -> Stage 10 (`:2872`). |
| `10` | Bab 1D: Serbu Markas Kapten Bandit | `story_manager.gd:2872` | Temui Sambo, kalahkan `slaver_captain`, baca surat kontrak -> Stage 11 (`:3011`). |
| `11` | Bab 1D: Bawa Kontrak ke Tetua Bram | `story_manager.gd:3011` | Tunjukkan Surat Kontrak Upeti ke Tetua Bram -> Stage 12 (`:3050`). |
| `12` | Bab 2: Urat Kristal Gua Batu | `story_manager.gd:3050` | Tundukkan Golem Purba (`golemk`) & baca prasasti tambang -> Stage 13 (`:3149`). |
| `13` | Bab 2: Kabut Rawa Senja & Morgath | `story_manager.gd:3149` | Temui Pertapa Sura & hentikan Morgath (`witch`) -> Stage 14 (`:3205`). |
| `14` | Bab 3: Naga Es Kryos & Relief Kuno | `story_manager.gd:3205` | Bersama Penjaga Nila tenangkan `kryos`, nyalakan obor, baca relief -> Stage 15 (`:3314`). |
| `15` | Bab 4: Investigasi Danau Cermin & Kuil | `story_manager.gd:3314` | Tanpa bos: petunjuk Pendeta Elian (`ch4_clue_temple`) & Nenek Ratih (`ch4_clue_ratih`) -> Stage 16 (`:3373`). **Membuka Misi #3 BM3 (`story_stage >= 15`).** |
| `16` | Bab 4: Pengakuan Tetua Bram | `story_manager.gd:3373` | Pilihan sikap (`confront` / `gentle`) & pengakuan Tetua Bram -> Stage 17 (`:3422`). |
| `17` | Bab 5: Menuju Arsip Akademi Cahaya | `story_manager.gd:3422` | Tanpa bos: lapor Kapten Bratasena di Gerbang & baca 3 gulungan Arsip Akademi -> Stage 18 (`:3477`). **Membuka 6 graf Hepta-Quest lainnya (`story_stage >= 17`).** |
| `18` | Bab 5 Selesai: Jejak Menuju Timur | `story_manager.gd:3477` | Seluruh 11 Lore Utama terbuka; 7/7 graf Hepta-Quest tetap terbuka penuh (`18 >= 17`). |

### 3.2 Keselarasan Gerbang 7 Graf Hepta-Quest `.quest`

Seluruh 7 graf di `godot/data/quests_weaver/` telah diperiksa node `BranchNodeResource`-nya terhadap `StoryDatabase.MAX_STAGE` (`18`):

- **`akar_dan_dermaga.quest`** (`bm3_segel_ekologi`): gerbang `story_stage >= 15` (terbuka sejak Bab 4).
- **`karung_tak_bernomor.quest`** (`bm1_karung_tak_bernomor`): gerbang `story_stage >= 17` (terbuka sejak Bab 5).
- **`tapal_jalan_sunyi.quest`** (`bm2_rantai_kristal`): gerbang `story_stage >= 17` (terbuka sejak Bab 5).
- **`nota_cap_kuningan.quest`** (`bm_nota_cap_kuningan`): gerbang `story_stage >= 17` (terbuka sejak Bab 5).
- **`buku_tandingan.quest`** (`bm_buku_tandingan`): gerbang `story_stage >= 17` (terbuka sejak Bab 5).
- **`gerbang_sendaru.quest`** (`bm_gerbang_sendaru`): gerbang `story_stage >= 17` (terbuka sejak Bab 5).
- **`balai_tapak_senja.quest`** (`bm_balai_tapak_senja`): gerbang `story_stage >= 17` (terbuka sejak Bab 5).

### 3.3 Audit Mutu Teks & Integritas `StoryDatabase`

- `StoryDatabase.validate_integrity()`: **`0` error** (Bab 4 & Bab 5 terkonfirmasi tanpa bos; seluruh `target_region` valid di `WorldLayout`).
- Seluruh 19 `STAGES`, 9 varian sub-hari `get_stage_for`, 11 `LORE_ENTRIES` (+ varian `confront`/`gentle`), 18 `DISCOVERY_LORE_ENTRIES`, dan 16 NPC `get_npc_story_override` (beserta proteksi Penjaga Kota di 6 distrik kota/Ibu Kota):
  - **0 em-dash (`—`)**, **0 en-dash (`–`)**
  - **0 kata `kau`**
  - **0 istilah lama** (`Desa Kincir`, `Desa Muara`, `Akademi Sihir`, `Perawat Sari`, `Pemanah Raka`, `Ronin Siber`, `budak`, `belenggu`, `tanda cahaya`)
  - **0 `[E]` hardcoded** pada teks objektif
  - **0 hero-worship** & **0 spoiler ending**

---

## 4. Bukti Verifikasi Headless Godot 4.7.2

- `--headless --path godot --check-only --script res://autoload/save_manager.gd`: **exit `0`** (0 error).
- `--headless --path godot --check-only --script res://core/story_database.gd`: **exit `0`** (0 error).
- Probe migrasi v1-v4->v5 & audit `StoryDatabase` Stage 0-18 (skrip sementara di scratch sudah dihapus, direktori `user://_audit_mig_tmp` terhapus otomatis): **`PROBE_44C_PASS checks=644 failures=0`** (exit `0`).
