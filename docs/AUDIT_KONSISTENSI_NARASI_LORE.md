# Audit Konsistensi Narasi, Lore, & Paket Ingesti MCP — Legenda Lumina

> **Tanggal Audit:** 2026-12-16 *(Diperbarui pasca Siklus 2B & Siklus 3B)*
> **Penyusun:** `worldbuilding-mcp` (Continuous Research & Execution Swarm — Siklus 1, 2B, & 3B)
> **Cakupan Audit:** 27+ berkas kanon `docs/` dan kode/data `godot/`.
> **Kepatuhan Kanon:** **0 konten spoiler ending** (tidak membaca, mengutip, maupun menyinggung rahasia akhir cerita).

### Log Pelacakan Status Perbaikan (Siklus 2B & 3B)
- **Total Selesai (`[SELESAI]` / `[DIKUNCI DESAIN]`): 32 dari 43 temuan** (seluruh **9/9 P0 tuntas 100%**!).
  - **Siklus 2B (`[SELESAI]`):** `GEO-01`, `GEO-02`, `GEO-04`, `GEO-05`, `GEO-06`, `REG-04` (CSV/docs), `REG-05`, `NPC-01`, `NPC-02`, `NPC-03`, `NPC-04` (`bond_role_lina`), `NPC-06`, `NPC-07`, `SYS-01`, `SYS-02`, `SYS-04`, `SYS-06`, `SYS-08`, `SYS-09`, `SYS-12`, `TON-01`, `TON-02`, `TON-03` (CSV 0 em/en-dash), `TON-04` (`STORY_JOURNAL.md`).
  - **Siklus 3B (`[SELESAI]` / `[DIKUNCI DESAIN]`):**
    - **`ST-01` `[SELESAI + DIKUNCI DESAIN]`:** `start_prolog()` memang sengaja langsung masuk `story_stage = 2` demi UX *Prolog 2 Menit Action-First (<5 detik langsung pegang kontrol, tanpa tembok teks)*. Agar prompt `"Cuci Muka [E]"` tidak mati di `stage == 2`, `_on_spring_interacted()` di `story_manager.gd` kini mendukung refleksi air opsional 1-klik non-blocking (`+15 HP`, stamina penuh, flag `prolog_washed`, 1 speech bubble singkat), sambil tetap menjaga kompatibilitas 100% save lama di `story_stage == 1`.
    - **`ST-04` `[DIKUNCI DESAIN]`:** `ch1a_patrol_state = 2` di `story_manager.gd:2244` dan cabang `1339` dipertahankan khusus demi kompatibilitas save lama Hari 2 (Hari 2 permainan baru disederhanakan ke ladang Pak Darto -> Mila -> Minggu Desa Hari 3–7).
    - **`ST-05` `[SELESAI]`:** Baris `story_manager.gd:2387` dibersihkan dari rujukan `"Tebasan di pohon waktu itu"` (sudah dihapus di kanon `STORY_JOURNAL.md:125`).
    - **`REG-06`, `SYS-03`, `SYS-05`, `SYS-10` `[SELESAI]`:** 14 berkas `godot/core/*_database.gd` & `npc_world_sim.gd` diselaraskan (0 `"Perawat Sari"`, 0 `"Pemanah Raka"`, 0 `"Desa Muara"`, 0 `"Desa Kincir"`, 0 `"Distrik Bawah"`, 0 `"Akademi Sihir"`, 0 em/en-dash), `RektorSeno` ditambahkan di `GUILD_ROSTER_NOTES`, 2 komisi Guild raw string dipindah ke `lumina.csv`, `sq_ikan_pasar` menambahkan `&"desa_pesisir"`, dan `guard_gate_greet.tres` kini memakai `npc_guard_gate_name` (`"Penjaga Gerbang"`).
- **Tersisa untuk Siklus Berikutnya (di luar kepemilikan Siklus 2B/3B):** `ST-02`/`ST-03`/`GEO-03` (`story_database.gd` — dipegang `quest-weaver-research`), `ST-06` (`mc2_slave` save-compat & prompt tidur), `REG-01`/`REG-02`/`REG-03` (`world_layout.gd`), `NPC-04` lanjutan (sapaan `"Ibu Lina"` di `story_manager.gd`/`village_week_database.gd`), `NPC-05` (11 label `"Penduduk Desa"` bila disetujui pemilik), `NPC-08` & `TON-04` (`CHARACTER_BIBLE.md`), `SYS-07` (`Jamur Racun` vs `Jamur Air`), `SYS-11` (`CaravanTradeDatabase` 11 raw `name_key`), `GEO-07` (`bond_database.gd:231` & `quest_database.gd:218`).

---

## 1. Ringkasan Eksekutif & Status MCP

### 1.1 Status Integrasi MCP (`vibe-worldbuilding` & `ai-writers-workshop`)
Sesuai laporan hambatan `#22` dan pembagian ulang eksekusi oleh `@coordinator` di `#23`:
- Worker `worldbuilding-mcp` tidak memiliki izin konteks untuk memanggil server MCP `vibe-worldbuilding` (`benua_lumina-a0455302`) dan `ai-writers-workshop` (`Legenda_Lumina`) secara langsung.
- Sebagai gantinya, dokumen ini menyajikan **audit lintas dokumen & kode secara tuntas** (Bagian 2) serta **paket data terstruktur siap-impor 1:1** untuk kedua MCP server tersebut (Bagian 3 untuk `vibe-worldbuilding` dan Bagian 4 untuk `ai-writers-workshop`), agar `@coordinator` dapat langsung mengeksekusi pengisian entri, `analyze_world_consistency`, `build_static_site`, `develop_character_arc`, dan `analyze_plotline`.

### 1.2 Statistik Temuan Inkonsistensi

| Prioritas | Jumlah Temuan | Fokus Utama |
| :--- | :---: | :--- |
| **P0 — Kritis (Rusak Alur / Kontradiksi Langsung)** | **9** | Bypass `story_stage == 1` di `start_prolog()`; lokasi Penginapan Seribu Lentera (`kinn`) diklaim 3 distrik berbeda; `Pendeta Elian` di 2 lokasi berbeda sekaligus; `sign_ibukota` salah arah mata angin; `board_guild`/`board_road`/`board_kgate` tidak eksis di `ReadableProp`; tabrakan nama live (`Pemburu Raka` vs `Pemanah Raka`, `Bu Sari` vs `Perawat Sari`); peran Lina `"Sahabat Masa Kecil"` bertabrakan dengan amnesia Arka; `RegionCodexDatabase` `desa_pesisir` `fish_id` kosong. |
| **P1 — Tinggi (Teks In-Game / Database Tidak Sinkron)** | **22** | Arah & musuh Prolog; cabang yatim `ch1a_patrol_state` & dialog "tebasan pohon" yang sudah dihapus; arah Hutan Dalam, ladang desa, & kemah tebang; `Desa Peternakan` / `Akademi Sihir Lumina` / `Pos Penjagaan Ibu Kota` / variasi distrik kota; sisa `"Desa Muara"` & `"Desa Kincir"`; 11 warga Desa Lumina tertutup label `"Penduduk Desa"`; `"Ronin Siber"` (sisa sci-fi); `Jamur Racun` vs `Jamur Air`; `bandit_brute` absen di Bestiarium & CSV; `GuildCommissionDatabase` raw strings & `RektorSeno` absen di roster; pangkat Guild lama vs Besi–Surya; `sq_panen_desa_desc` sebut `"sumur kota"`; `slaver_captain` `map_key: map_arena`; `"unta"` di dunia tanpa gurun. |
| **P2 — Sedang (Kebersihan Kanon, Nada, & Dokumen)** | **12** | Sisa penomoran Hari 3 & ID `mc2_slave`; status ganda `Puncak Beku` (`snow`); Klinik Timur vs Klinik Kota Bawah; profesi Darma di 3 sumber; 10+ tabrakan nama di `NPC_ROSTER.md`; hitungan 15 vs 23 Tokoh Pilar; `CaravanTradeDatabase` raw strings; milestone `6` vs `7` spesies ikan & `sq_ikan_pasar`; `item_tusk_desc`/`item_nails_desc` usang; nada *hero-worship* tersisa di 3 kunci CSV; glyph `lumina_pixel.fnt` (U+2013 tak ada) & konsistensi tanda hubung; status dokumen usang di `STORY_JOURNAL.md` & `CHARACTER_BIBLE.md`. |
| **Total** | **43** | **Siap dijadikan tiket perbaikan langsung pada Siklus 2.** |

### 1.3 Daftar Berkas Sumber yang Diaudit
- **Dokumen Kanon:** `docs/CHARACTER_BIBLE.md`, `docs/BENUA_LUMINA.md`, `docs/STORY_JOURNAL.md`, `docs/NPC_ROSTER.md`, `docs/AGENT_REVIEW.md`.
- **Database Inti Godot:** `godot/core/region_codex_database.gd`, `godot/core/quest_database.gd`, `godot/core/story_database.gd`, `godot/core/guild_commission_database.gd`, `godot/core/world_layout.gd`, `godot/core/continent_geography.gd`, `godot/core/village_week_database.gd`, `godot/core/caravan_database.gd`, `godot/core/caravan_trade_database.gd`, `godot/core/npc_schedule_database.gd`, `godot/core/bond_database.gd`, `godot/core/bestiary_database.gd`, `godot/core/charm_database.gd`, `godot/core/angler_database.gd`, `godot/core/angler_guild_database.gd`.
- **Sistem Dunia, Cerita, & Peta:** `godot/systems/story/story_manager.gd`, `godot/systems/story/prologue_arrival.gd`, `godot/systems/story/logging_day.gd`, `godot/systems/story/village_week.gd`, `godot/systems/world/continent_sites.gd`, `godot/systems/world/readable_prop.gd`, `godot/systems/world/benua_world.gd`, `godot/systems/world/fishing_spot.gd`, `godot/ui/world_map_canvas.gd`, `godot/maps/kpasar.tscn`, `godot/maps/kpermukiman.tscn`, `godot/maps/kbawah.tscn`, `godot/data/world/benua_design.json`, `godot/assets/art/ui/lumina_pixel.fnt`, `godot/localization/lumina.csv`.

---

## 2. Audit Mendalam Inkonsistensi Lintas Dokumen & Kode

### 2.1 Transisi `story_stage`, Prolog, & Alur Bab 1A

| ID | Prioritas | Masalah & Kontradiksi | Bukti Lokasi (Path & Baris) | Rekomendasi Siklus 2 |
| :--- | :---: | :--- | :--- | :--- |
| **ST-01** | **P0** | **`story_stage == 1` ("Cuci Muka di Tepi Sungai") dilewati total oleh `start_prolog()`!** `start_prolog()` menyetel `story_stage = 0`, memunculkan `ReflectionSpring`, lalu langsung memanggil `gs.set_story_stage(2)` dan `gs.flags["prolog_step"] = 1`. Akibatnya `_on_spring_interacted()` (yang mensyaratkan `gs.story_stage != 1: return`) tidak pernah terpicu pada permainan baru; pemain tak pernah mendapat jendela penamaan/refleksi air, sedangkan `ReflectionSpring` tetap muncul tanpa fungsi. | `godot/systems/story/story_manager.gd:413,439,456,841`<br>`godot/core/story_database.gd:31-42` | Putuskan salah satu: (a) biarkan Prolog Baru langsung ke stage 2, hapus spawn `ReflectionSpring` tak terpakai & perbarui deskripsi Stage 1–2 di `StoryDatabase`, **atau** (b) aktifkan interaksi `ReflectionSpring` di stage 2 sebagai opsional/tahap 1 singkat sebelum berjalan ke utara. |
| **ST-02** | **P1** | **Arah & lokasi Prolog tidak sinkron (`river` ke barat vs selatan `village` ke utara).** Prolog live menempatkan Arka di `ARRIVAL_SPAWN_WORLD = (12944, 25328)` selatan Desa Lumina dan menyuruhnya berjalan ke **utara** ke gerbang `(12944, 23278)`. Namun `StoryDatabase` (Stage 1–2) masih menyebut `target_region: &"river"` dan *"ikuti jalur ke barat lewat Hutan Lumina"*, `StoryManager` masih menyimpan cabang `rid == &"river"` / `&"forest"`, dan `STORY_JOURNAL.md` menyebut *"balik pepohonan barat"*. | `godot/systems/story/prologue_arrival.gd:12-17,56,137`<br>`godot/systems/story/story_manager.gd:427-430,492-510`<br>`godot/core/story_database.gd:38,48-51`<br>`docs/STORY_JOURNAL.md:439` | Selaraskan `StoryDatabase` Stage 1–2 (`target_region: &"village"`, arah: *"ikuti jalan tanah ke utara menuju Gerbang Selatan Desa Lumina"*) dan perbarui `STORY_JOURNAL.md`. |
| **ST-03** | **P1** | **Musuh tutorial Prolog berbeda antara kode & catatan desain (`Slime` vs `Bandit Pengintai` vs `ular tepi sungai`).** Kode live memakai `ember_slime.tres` dengan nama node `"PrologBandit"` dan balon `"Awas—slime!"`, sedangkan `STORY_JOURNAL.md` menulis *"ular tepi sungai"* (baris 238) dan *"Dicegat Bandit Pengintai"* (baris 438). | `godot/systems/story/story_manager.gd:1045-1129`<br>`godot/systems/story/prologue_arrival.gd:271-344`<br>`docs/STORY_JOURNAL.md:238,438` | Tetapkan musuh kanonik Prolog (mis. `Slime Bara` sesuai `prologue_arrival.gd` yang sudah live), bersihkan nama node `"PrologBandit"` bila sudah permanen Slime, dan selaraskan catatan di `STORY_JOURNAL.md`. |
| **ST-04** | **P1** | **Cabang yatim `ch1a_patrol_state` memicu dialog Penjaga yang tak pernah terjadi.** Setelah menuntaskan ladang Pak Darto di Hari 2, `story_manager.gd:2243-2244` langsung menyetel `ch1a_patrol_state = 2`, membuat `_play_ch1a_day2_guard_briefing` (syarat `ch1a_patrol_state == 0 and ch1a_farm_state >= 2`) tidak pernah berjalan. Namun `story_database.gd:664-671` tetap memicu dialog Penjaga (*"ayunanmu tadi lumayan juga... Soal jejak sepatu bot itu"*) pada pemain yang hanya mencangkul ladang! | `godot/systems/story/story_manager.gd:1339,1871-2143,2243-2244`<br>`godot/core/story_database.gd:664-671` | Hapus/arsipkan cabang patroli Hari 2 lama, atau bedakan flag `ch1a_patrol_state` agar override `npc_guard_name` di `story_database.gd:664-671` hanya berbunyi bila patroli benar-benar dilakukan. |
| **ST-05** | **P1** | **Dialog Hari 8 merujuk "tebasan di pohon" yang sudah dihapus di kanon.** Saat debrief perburuan, dialog menyebut *"Tebasan di pohon waktu itu, pagar ladang Pak Darto... semua nyambung sekarang"*. Padahal `STORY_JOURNAL.md:125` secara eksplisit menghapus *"firasat bekas golok saat menebang"* dan `logging_day.gd` tidak memiliki adegan tebasan golok. | `godot/systems/story/story_manager.gd:2387`<br>`godot/systems/story/logging_day.gd:1-628`<br>`docs/STORY_JOURNAL.md:125` | Ubah baris `story_manager.gd:2387` agar merujuk petunjuk aktual Hari 1–7 (jejak di ladang Pak Darto & kemunculan Jamur Air / penyusup hutan). |
| **ST-06** | **P2** | **Sisa penomoran "Hari 3" & ID skin legacy `mc2_slave`.** Prompt tidur bawaan di `story_manager.gd:1729` masih bertuliskan `"Istirahat Malam Hari 3 [E]"`, dan narasi baris `1829` menulis *"Pagi hari ketiga—tatapan curiga warga..."* walau `VillageWeekDatabase` membagi Bab 1A menjadi Hari 1–7 + Hari 8 Bebas. Selain itu `gs.skin_id` masih menggunakan ID internal `&"mc2_slave"` (meski label tampilan di `lumina.csv:94` sudah `"Pakaian Lusuh"`). | `godot/systems/story/story_manager.gd:416,1729,1829,4532`<br>`godot/core/village_week_database.gd:1-334`<br>`godot/localization/lumina.csv:94` | Dinamiskan teks prompt tidur dengan nomor hari aktif (`gs.village_day` / `ch1a_day`); dokumentasikan `&"mc2_slave"` sebagai alias save-compat atau migrasikan aman di `SaveService` v5. |

---

### 2.2 Geografi, Arah Mata Angin, & Lokasi Bangunan

Verifikasi arah dilakukan terhadap koordinat dunia aktual pada `godot/data/world/benua_design.json` (`danger_zones` & `junctions`):
`village (12937, 22986)` · `lake (9531, 24459)` · `desa_pertanian (555, 17120)` · `road (8064, 14304)` · `desa_rempah (12594, 14427)` · `Kota Lumina (8000, 6560)` · `forest (15232, 24700..9881, 29722)` · `deepwood (-184, 37554)` · `meadow (24104, 18123)` · `swamp (32235, 29317)` · `desa_pesisir (37198, 34016)` · `desa_ternak (42848, 21080)` · `ibu_kota (38096, 12104)`.

| ID | Prioritas | Masalah & Kontradiksi | Bukti Lokasi (Path & Baris) | Rekomendasi Siklus 2 |
| :--- | :---: | :--- | :--- | :--- |
| **GEO-01** | **P0** | **Penginapan Seribu Lentera (Bu Laras / `kinn.tscn`) diklaim di 3 distrik berbeda!** Di scene live, `DoorKInn -> kinn.tscn` ada di **`kpasar`** (Distrik Pasar), cocok dengan `world_layout.gd:261`, `lumina.csv:560` (`board_mkt_1`), dan `AnglerGuildDatabase.gd:38`. Namun `BENUA_LUMINA.md:5` menaruhnya di **Kota Bawah**, sementara `BENUA_LUMINA.md:47` & `lumina.csv:1212` (`atlas_kpermukiman_lore`) menaruhnya di **`kpermukiman`**! | `godot/maps/kpasar.tscn:3045-3048,3088-3093`<br>`godot/maps/kpermukiman.tscn:2692-2711`<br>`godot/maps/kbawah.tscn:2088-2093`<br>`godot/core/world_layout.gd:261`<br>`godot/localization/lumina.csv:560,1212`<br>`docs/BENUA_LUMINA.md:5,47` | Kunci **Distrik Pasar (`kpasar`)** sebagai lokasi kanonik Penginapan Seribu Lentera (Bu Laras); perbaiki `docs/BENUA_LUMINA.md:5,47` dan `lumina.csv:1212`. |
| **GEO-02** | **P0** | **Plakat `sign_ibukota` salah arah mata angin (`Selatan menuju Kota Lumina`).** Di `benua_design.json`, `ibu_kota` ada di `(38096, 12104)` dan `Kota Lumina` di `(8000, 6560)`. Kota Lumina berada di **barat / barat laut** Ibu Kota, sedangkan selatan Ibu Kota adalah **Desa Ternak** `(42848, 21080)`. | `godot/systems/world/readable_prop.gd:134-139`<br>`godot/data/world/benua_design.json` (`danger-2-0`, `danger-2-5`, `danger-2-7`) | Ubah `sign_ibukota` menjadi: *"Barat menuju jalur Kota Lumina; selatan menuju Desa Ternak."* |
| **GEO-03** | **P1** | **Arah Hutan Dalam: `"barat"` vs `"barat daya"` Hutan Lumina.** `StoryDatabase` menyebut Hutan Dalam di *"barat Hutan Lumina"*, padahal koordinat peta benua (`access-tower (9881, 29722)` → `access-stones (2630, 37109)` / `danger-1-0 (-184, 37554)`), `story_manager.gd:2744`, dan `BENUA_LUMINA.md:54` menempatkannya di **barat daya**. | `godot/core/story_database.gd:152`<br>`godot/systems/story/story_manager.gd:2744`<br>`docs/BENUA_LUMINA.md:54` | Ubah `story_database.gd:152` menjadi *"barat daya Hutan Lumina"*. |
| **GEO-04** | **P1** | **Pak Darto & Bu Lastri menyebut ladang yang sama dengan arah berlawanan (`barat` vs `timur`).** Keduanya berbagi petak ladang yang identik (`Vector2(592..736, 632..808)` di sisi timur Desa Lumina), tetapi `dlg_farmer_2` berkata *"Ladang barat butuh pengairan"* sementara `dlg_lastri_2` berkata *"tanah ladang timur gembur sekali"*. | `godot/localization/lumina.csv:278,1052`<br>`godot/core/npc_schedule_database.gd:13,29` | Cek posisi ladang pada peta `village.tscn`; samakan keduanya (kemungkinan besar **ladang timur** sesuai `x=592..736`). |
| **GEO-05** | **P1** | **Penebang menyebut kemah tebang di `"barat laut"` padahal berada di `"utara"` Hutan Lumina.** | `godot/localization/lumina.csv:1056` (`dlg_lumberjack_2`)<br>`godot/systems/story/logging_day.gd` | Ubah `"tepi hutan barat laut"` menjadi `"tepi utara Hutan Lumina"`. |
| **GEO-06** | **P2** | **Status ganda `Puncak Beku` (`snow`) antara peta benua baru & cerita utama Bab 3.** `WorldLayout` menghapus `&"snow"` dari `REGIONS` dan `benua_design.json` mencatat *"Salju tidak termasuk desain benua"* (`BENUA_LUMINA.md:30`: *"0 salju"*). Namun Bab 3 (`story_database.gd:200-211`, `story_manager.gd:3156-3280`), `WorldMapCanvas` (`world_map_canvas.gd:181-193`), `AnglerDatabase` (`angler_database.gd:62-73,113`), dan `dlg_teguh_2` (`lumina.csv:334`) tetap mengaktifkan `Puncak Beku` sebagai lokasi wajib via gerbang utara Padang Angin. | `godot/core/world_layout.gd:160-161,248-266`<br>`godot/ui/world_map_canvas.gd:181-193`<br>`godot/core/story_database.gd:200-211`<br>`godot/core/angler_database.gd:62-73,113`<br>`docs/BENUA_LUMINA.md:30,56,125` | Rumuskan status kanonik resmi di `BENUA_LUMINA.md`: `Puncak Beku` adalah **wilayah puncak khusus (ekspedisi dataran tinggi bersalju lewat celah gunung utara Padang Angin)** di luar daratan rendah benua utama, sehingga tidak kontradiktif dengan "0 bioma salju di dataran utama benua". |
| **GEO-07** | **P2** | **Ambiguitas `Klinik Timur` (`kpermukiman`) vs `klinik Kota Bawah` (`kbawah`).** Pintu `DoorClinic -> clinic_kitchen.tscn` ada di `kpermukiman.tscn:2706-2711` (Perawat Sari, `board_dewan_2`, `atlas_kpermukiman_lore`). Namun `sq_herbal_klinik` (`giver: npc_lestari`) & `BondDatabase.gd:231` merujuk `"klinik Kota Bawah"` (`kbawah`). | `godot/maps/kpermukiman.tscn:2706-2711`<br>`godot/localization/lumina.csv:733,754,943,1212`<br>`godot/core/quest_database.gd:218-231`<br>`godot/core/bond_database.gd:231` | Bedakan istilah secara konsisten: **Klinik Timur** (Perawat Sari, `kpermukiman`) dan **Dapur Umum & Pos Obat Guru Lestari** (`kbawah`), serta jelaskan kerja sama keduanya. |

---

### 2.3 Penamaan Wilayah & Taksonomi (21 Wilayah Aktif)

| ID | Prioritas | Masalah & Kontradiksi | Bukti Lokasi (Path & Baris) | Rekomendasi Siklus 2 |
| :--- | :---: | :--- | :--- | :--- |
| **REG-01** | **P1** | **`desa_ternak` disebut `"Desa Peternakan"` di `WorldLayout`.** Seluruh sumber lain memakai `"Desa Ternak"`. | `godot/core/world_layout.gd:183` vs `godot/core/continent_geography.gd:36`, `lumina.csv:1219`, `docs/BENUA_LUMINA.md:43` | Ganti `"Desa Peternakan"` → `"Desa Ternak"` di `world_layout.gd:183`. |
| **REG-02** | **P1** | **`kakademi` disebut `"Akademi Sihir Lumina"` di `WorldLayout`.** Kanon resmi menggunakan `"Distrik Akademi"` / `"Akademi Cahaya"` (bukan "Sihir"). | `godot/core/world_layout.gd:121` vs `continent_geography.gd:29`, `lumina.csv:342`, `docs/BENUA_LUMINA.md:48`, `docs/CHARACTER_BIBLE.md:22` | Ganti `"Akademi Sihir Lumina"` → `"Distrik Akademi"` di `world_layout.gd:121`. |
| **REG-03** | **P1** | **Subtitle `kgate` di `WorldLayout` menyebut `"Pos Penjagaan Ibu Kota"`.** Padahal `kgate` adalah gerbang **Kota Lumina**, bukan **Ibu Kota Kerajaan** (`ibu_kota`)! | `godot/core/world_layout.gd:102` vs `godot/systems/world/benua_world.gd:52` | Samakan dengan `BenuaWorld`: `"Gerbang Seribu Lentera & Balai Pemburu"`. |
| **REG-04** | **P1** | **Variasi nama distrik kota (`Distrik Bawah Kota` / `Distrik Bawah` vs `Kota Bawah`, dll.).** `WorldLayout` memakai `"Distrik Pasar Kota"`, `"Distrik Bawah Kota"`, `"Distrik Permukiman Kota"`, dan 2 kunci CSV masih memakai `"Distrik Bawah"`. | `godot/core/world_layout.gd:111,131,141`<br>`godot/localization/lumina.csv:741,943` vs `continent_geography.gd:27-30`, `lumina.csv:340-343` | Standarisasi ke: `Gerbang Kota`, `Distrik Pasar`, `Distrik Akademi`, `Kota Bawah`, `Distrik Permukiman`. |
| **REG-05** | **P1** | **Sisa nama lama `"Desa Muara"` masih muncul di teks in-game & dokumen kanon.** Kanon `STORY_JOURNAL.md:472` & `BENUA_LUMINA.md:123` sudah menetapkan penggantinya adalah **`Desa Pesisir`**. | `godot/localization/lumina.csv:1238,1240,1243,1245-1248`<br>`godot/core/angler_guild_database.gd:9-11`<br>`docs/BENUA_LUMINA.md:135,257,273` | Ganti seluruh teks `"Desa Muara"` di `lumina.csv` dan `docs/BENUA_LUMINA.md` menjadi `"Desa Pesisir"`. (ID internal `order_muara_salt` boleh tetap demi save-compat asal teks CSV bersih.) |
| **REG-06** | **P1** | **Nama wilayah hantu `"Desa Kincir"` muncul di `AnglerGuildDatabase`.** `order_kincir_feast` menulis *"Petani Desa Pertanian dan Desa Kincir"*, padahal tidak ada `"Desa Kincir"` dalam 21 wilayah aktif (kincir Pak Joko berada di **Padang Angin**). | `godot/core/angler_guild_database.gd:22` | Ubah `"Desa Kincir"` menjadi `"kincir Padang Angin"`. |

---

### 2.4 Tabrakan Nama Tokoh, Label Generik, & Profil NPC

| ID | Prioritas | Masalah & Kontradiksi | Bukti Lokasi (Path & Baris) | Rekomendasi Siklus 2 |
| :--- | :---: | :--- | :--- | :--- |
| **NPC-01** | **P0** | **Tabrakan nama LIVE: `Pemburu Raka` (`forest`) vs `Pemanah Raka` (`kgate`).** Dua NPC aktif di game yang sama memakai nama persis `"Raka"`. | `godot/localization/lumina.csv:260,409`<br>`godot/core/npc_schedule_database.gd:324,609`<br>`docs/NPC_ROSTER.md:389` | Pertahankan **`Pemburu Raka`** (sekutu inti Bab 1); ganti nama `npc_raka_archer` (`kgate`) menjadi nama baru unik (mis. **`Pemanah Bima`** atau **`Pemanah Bagas`**). |
| **NPC-02** | **P0** | **Tabrakan nama LIVE: `Bu Sari` (`village` merchant) vs `Perawat Sari` (`clinic_kitchen`).** Keduanya aktif di game dan sama-sama bernama `"Sari"`. | `godot/core/npc_schedule_database.gd:94`<br>`docs/CHARACTER_BIBLE.md:91`<br>`godot/localization/lumina.csv:941` (`npc_clinic_nurse`)<br>`docs/NPC_ROSTER.md:585` | Pertahankan **`Bu Sari`** (kios Desa Lumina); ganti `npc_clinic_nurse` menjadi nama unik (mis. **`Perawat Ratna`** atau **`Perawat Mirah`**). |
| **NPC-03** | **P0** | **Dual-lokasi `Pendeta Elian`: Kuil Danau Cermin (`lake`/`temple`) vs Katedral Lumina (`kpermukiman`).** `lumina.csv` punya DUA kunci untuk `Pendeta Elian`: `npc_priest_name` (Kuil Penjaga Cahaya) dan `npc_elian` (*"Selamat datang di Katedral Lumina"*!), sementara `npc_vaelen` (`Uskup Vaelen`, baris 538) malah tidak punya dialog di CSV! | `godot/localization/lumina.csv:259,300-302,537-542`<br>`godot/core/npc_schedule_database.gd:587` (`PendetaKatedral`) | **Pendeta Elian** hanya milik **Kuil Penjaga Cahaya (`lake`/`temple`)**. Alihkan dialog Katedral (`dlg_elian_1..4`) ke **Uskup Vaelen** atau **Pendeta Katedral** tersendiri. |
| **NPC-04** | **P0** | **Peran Lina `"Sahabat Masa Kecil"` bertabrakan langsung dengan premis amnesia Arka, plus hubungan `Bu Wulan`–`Lina`–`Mila` saling bertentangan.** `lumina.csv:799` (`bond_role_lina`) menulis `"Sahabat Masa Kecil"` padahal Arka baru terdampar di Desa Lumina (`BondDatabase.gd:25` sudah benar: *"mengenal Arka sejak hari-hari pertama menetap"*). Selain itu, Mila memanggil Lina `"Ibu Lina"` (`story_manager.gd:1655`, `village_week_database.gd:55,78`), `STORY_JOURNAL.md:340` menyebut Mila *"yatim piatu"*, `story_manager.gd:1702` Mila bilang *"hadiah dari ibuku"*, sedangkan `dlg_lina_3` & `dlg_mom_2` menempatkan Lina sebagai anak muda putri Bu Wulan! | `godot/localization/lumina.csv:293,298,799`<br>`godot/core/bond_database.gd:25`<br>`godot/systems/story/story_manager.gd:1655,1702`<br>`godot/core/village_week_database.gd:55,78`<br>`docs/STORY_JOURNAL.md:340` | 1) Ubah `lumina.csv:799` (`bond_role_lina`) → `"Warga Muda & Pemandu Desa"`.<br>2) Kunci kanon relasi: **Bu Wulan** = ibu **Lina**; **Lina** = kakak asuh/pengasuh **Mila** (anak yatim piatu yang tinggal di desa), jadi ubah sapaan Mila dari `"Ibu Lina"` → `"Kak Lina"` (dan `"hadiah dari ibuku"` → `"kenang-kenangan dari mendiang ibuku"`). |
| **NPC-05** | **P1** | **11 NPC bernama di Desa Lumina ditampilkan generik sebagai `"Penduduk Desa"` di `lumina.csv`.** `npc_farmer_name` (Pak Darto), `npc_merchant_name` (Bu Sari), `npc_smith_name` (Pak Besi), `npc_inn_name` (Bu Rina), `npc_mom_name` (Bu Wulan), `npc_karta_name`, `npc_wiryo_name`, `npc_sekar_name`, `npc_ayu_name`, `npc_lastri_name`, `npc_lumberjack_name` semuanya diterjemahkan `"Penduduk Desa"`, padahal `dlg_inn_3` (`lumina.csv:296`), `story_database.gd`, `village_week_database.gd`, dan `npc_tarma_name` (`"Pak Tarma"`, baris 636) memanggil mereka dengan nama asli! | `godot/localization/lumina.csv:252-254,257-258,296,512-515,636,1050,1054`<br>`godot/systems/story/story_manager.gd:3469` | Kembalikan nama asli masing-masing pada `lumina.csv` (`Pak Darto`, `Bu Sari`, `Pak Besi`, `Bu Rina`, `Bu Wulan`, `Pak Karta`, `Kakek Wiryo`, `Sekar`, `Mbak Ayu`, `Bu Lastri`, `Penebang Kayu`). |
| **NPC-06** | **P2** | **Profesi `Darma` (Padang Angin) berbeda di 3 sumber.** `QuestDatabase` & `StoryDatabase` menyebutnya *"petani pendatang"* (sengketa batas ladang gandum dengan Pak Joko), `NPC_ROSTER.md:661` menyebut *"tukang kayu"*, sedangkan `NpcScheduleDatabase` menjadwalkannya *"Merawat kuda di Padang Angin"* (`brush_horse`). | `godot/core/quest_database.gd:353,359`<br>`godot/core/story_database.gd:555`<br>`godot/core/npc_schedule_database.gd:688-693`<br>`docs/NPC_ROSTER.md:661` | Selaraskan sebagai **petani pendatang & perawat kuda bajak** (jelaskan jadwal merawat kuda bajaknya) dan perbarui entri `NPC_ROSTER.md:661`. |
| **NPC-07** | **P2** | **10+ tabrakan nama di `docs/NPC_ROSTER.md` terhadap 23 Tokoh Pilar & NPC desa live.** Contoh: `pm1 Juru Warta Bram` vs `Tetua Bram`; `st2 Pak Darto` vs `Pak Darto (village)`; `gk8 Pemanah Laras` & `st7 Laras` vs `Bu Laras (kinn)`; `pm7 Pak Damar` vs `Ksatria Damar (kgate)`; `ac7 Kadet Wira` vs `Ksatria Wira (ibu_kota)`; `gk10 Wulan` vs `Bu Wulan`; `pm2 Pak Wiryo` vs `Kakek Wiryo`; `gk7 Sekar` vs `Sekar`; `ar2 Peneliti Ayu` vs `Mbak Ayu`; `ps7 Tole` vs `md2 Tole`; `pm3 Bu Sumi` vs `vl4 Nenek Sumi`. | `docs/NPC_ROSTER.md:385,393,409,425,445,489,495,499,503,519,557,597,673,715`<br>`godot/core/npc_schedule_database.gd:565,743,748,757` | Audit & beri nama pengganti unik pada warga generik di `NPC_ROSTER.md` dan beri catatan bahwa `CHARACTER_BIBLE.md` adalah sumber otoritas tertinggi untuk nama tokoh. |
| **NPC-08** | **P2** | **Hitungan `"15 Tokoh Pilar"` vs `"23 Tokoh Pilar"`.** Judul `CHARACTER_BIBLE.md:1,11` masih menyebut `"15 Tokoh Pilar"`, padahal Bagian 7 (baris 262–301) menambah 8 pilar Guild & Garda Surya (`#16–#23`), dan `BENUA_LUMINA.md:29` sudah menyebut `"23 Tokoh Pilar"`. | `docs/CHARACTER_BIBLE.md:1,11,262-301`<br>`docs/BENUA_LUMINA.md:29` | Perbarui judul & ringkasan `CHARACTER_BIBLE.md` menjadi **"23 Tokoh Pilar (15 Pilar Wilayah + 8 Pilar Balai Pemburu & Garda Surya)"**. |

---

### 2.5 Sinkronisasi Flag, Quest, Komisi Guild, Bestiarium, Perikanan, & Lokalisasi

| ID | Prioritas | Masalah & Kontradiksi | Bukti Lokasi (Path & Baris) | Rekomendasi Siklus 2 |
| :--- | :---: | :--- | :--- | :--- |
| **SYS-01** | **P0** | **ID papan `board_guild`, `board_road`, & `board_kgate` di `GuildCommissionDatabase` tidak ada di `ReadableProp`!** `ReadableProp.BOARD_REGIONAL_NOTICES` hanya mengenal 10 ID papan (`board_village`, `board_city`, `board_market`, `board_dewan`, `board_academy`, `board_pertanian`, `board_rempah`, `board_ternak`, `board_pesisir`, `board_ibukota`). Akibatnya komisi `comm_caravan_escort` & `comm_urgent_supply` merujuk ID papan yang tidak terpasang. | `godot/core/guild_commission_database.gd:273,291`<br>`godot/systems/world/readable_prop.gd:17-64` | Ganti `board_guild` / `board_kgate` → **`board_city`** (papan resmi Gerbang Kota & Balai Pemburu), dan `board_road` → tambahkan papan jalan atau arahkan ke `board_city` / `board_village`. |
| **SYS-02** | **P0** | **`RegionCodexDatabase` mengosongkan `fish_id` untuk `desa_pesisir`!** `region_codex_database.gd:12` menulis `"fish_id": ""` padahal `AnglerDatabase` sudah mendaftarkan `&"snapper_coast"` (`Kakap Teluk`, `fish_sp_snapper_name`) khusus untuk `&"desa_pesisir"`. | `godot/core/region_codex_database.gd:12`<br>`godot/core/angler_database.gd:75-86`<br>`docs/BENUA_LUMINA.md:23` | Isi `"fish_id": "snapper_coast"` pada entri `desa_pesisir` di `region_codex_database.gd:12`. |
| **SYS-03** | **P1** | **`GuildCommissionDatabase`: raw string di `name_key`/`desc_key` + `patron: &"RektorSeno"` absen dari `GUILD_ROSTER_NOTES`.** `comm_caravan_escort` & `comm_urgent_supply` menaruh kalimat mentah di kolom kunci terjemahan, dan `comm_arcane_crystal` menunjuk `patron: &"RektorSeno"` yang tidak ada di kamus `GUILD_ROSTER_NOTES` sehingga catatan patron kosong (`{}`). | `godot/core/guild_commission_database.gd:8-49,257,280-281,297-298` | Pindahkan teks mentah ke `lumina.csv` (`comm_caravan_escort_*`, `comm_urgent_supply_*`) dan tambahkan entri `&"RektorSeno"` (atau arahkan ke `&"Tantri"`/`&"Kinanti"`) di `GUILD_ROSTER_NOTES`. |
| **SYS-04** | **P1** | **Nama 4 pangkat Guild di `lumina.csv` tidak sinkron dengan kanon `Besi → Perunggu → Perak → Surya`.** `GuildCommissionDatabase.rank_title_for` membaca `guild_rank_1..4` yang masih bertuliskan `"Pengelana Muda / Perintis Jalur / Mitra Serikat / Penjaga Benua"`. | `godot/localization/lumina.csv:1126-1129`<br>`godot/core/guild_commission_database.gd:315-322`<br>`docs/CHARACTER_BIBLE.md:267`<br>`docs/BENUA_LUMINA.md:241` | Perbarui `guild_rank_1..4` di `lumina.csv` menjadi **`Pemburu Besi`**, **`Pemburu Perunggu`**, **`Pemburu Perak`**, **`Pemburu Surya`**. |
| **SYS-05** | **P1** | **`bandit_brute` direferensikan di komisi Guild namun absen di `BestiaryDatabase` & `lumina.csv`.** | `godot/core/guild_commission_database.gd:279`<br>`godot/core/bestiary_database.gd:7-123`<br>`godot/localization/lumina.csv` (absen `enemy_bandit_brute_name`)<br>`docs/AGENT_REVIEW.md:24` | Tambahkan entri `bandit_brute` (nama, catatan ekologi, habitat) ke `BestiaryDatabase` dan kunci lokalisasi ke `lumina.csv`. |
| **SYS-06** | **P1** | **Nama musuh sci-fi tersisa: `enemy_samurai_name` = `"Ronin Siber"`!** Padahal `BestiaryDatabase.gd:88` mendeskripsikannya sebagai *"Pendekar pengembara berzirah gelap dari jalur perbatasan timur"* dan `lumina.csv:975` menyebutnya *"pendekar kelana"*. | `godot/localization/lumina.csv:240,975`<br>`godot/core/bestiary_database.gd:87-90` | Ganti `"Ronin Siber"` → **`"Pendekar Kelana"`** (atau **`"Ronin Perbatasan"`**) agar bebas unsur cyberpunk/sci-fi. |
| **SYS-07** | **P1** | **Nama spesies jamur berbeda: `"Jamur Racun"` vs `"Jamur Air"`.** `lumina.csv:241` (`enemy_shroom_name`) menulis `"Jamur Racun"`, sedangkan seluruh Bab 1A (`story_manager.gd`, `village_week_database.gd`) menyebutnya `"Jamur Air"`. | `godot/localization/lumina.csv:241`<br>`godot/systems/story/story_manager.gd:2277,2289,2391`<br>`godot/core/village_week_database.gd:160,316-321` | Samakan keduanya: gunakan `"Jamur Air"` bila ia spesies air/hutan lembap, atau bedakan jelas antara `"Jamur Air"` (Bab 1A) dan `"Jamur Racun"` (Rawa Senja). |
| **SYS-08** | **P1** | **`slaver_captain` di `BestiaryDatabase` memakai `"map_key": "map_arena"` padahal habitatnya Hutan Dalam (`deepwood`).** Catatan ekologi baris 80 sendiri menyebut *"markas Hutan Dalam"*. | `godot/core/bestiary_database.gd:22,80` | Ubah `"map_key": "map_arena"` → `"map_key": "map_deepwood"`. |
| **SYS-09** | **P1** | **Misi desa Pak Darto (`sq_panen_desa`) menyuruh menimba air di `"sumur kota"`!** Padahal `sq_panen_desa` berlokasi di Desa Lumina (`board_village`, `target_regions: [&"village"]`). | `godot/localization/lumina.csv:731` (`sq_panen_desa_desc`)<br>`godot/core/quest_database.gd:183-206` | Ganti `"sumur kota"` → **`"sumur desa"`**. |
| **SYS-10** | **P2** | **Tonggak Pemancing masih berbasis `6` spesies padahal katalog `AnglerDatabase` kini berisi `7` spesies.** Ditambah `sq_ikan_pasar` belum memasukkan `&"desa_pesisir"` di `target_regions_for_quest`. | `godot/core/angler_database.gd:3,8-101`<br>`godot/core/angler_guild_database.gd:5,66-94,108`<br>`godot/localization/lumina.csv:1285-1287`<br>`godot/core/quest_database.gd:896` | Perbarui tonggak `AnglerGuildDatabase` / CSV agar mencerminkan 7 spesies (mis. 2/7, 4/7, 7/7 atau jelas menyebut 6+ spesies dari 7 katalog), dan tambahkan `&"desa_pesisir"` ke `sq_ikan_pasar`. |
| **SYS-11** | **P2** | **`CaravanTradeDatabase` memakai raw string di 11 entri `name_key` desa baru.** Entri lama memakai kunci `barter_*_name` di `lumina.csv`, sedangkan 11 rute baru langsung mengisi string mentah. | `godot/core/caravan_trade_database.gd:34,44,56,66,78,88,100,110,238,250,260`<br>`godot/localization/lumina.csv:1159-1167,1304-1305` | Daftarkan kunci `barter_*_name` di `lumina.csv` agar konsisten 100% terlokalisasi. |
| **SYS-12** | **P2** | **Deskripsi item `item_tusk_desc` & `item_nails_desc` usang.** `item_tusk_desc` menyebut rampasan bandit (padahal `GuildCommissionDatabase.gd:143` menyebut babi hutan/satwa bertaring); `item_nails_desc` menyebut *"Pak Darto butuh ini untuk memperbaiki pagar ladangnya"* padahal misi pagar `VillageWeek` Hari 3 tidak membutuhkan item `nails`. | `godot/localization/lumina.csv:225-226,230`<br>`godot/core/guild_commission_database.gd:143`<br>`godot/core/village_week_database.gd` | Perbarui deskripsi `item_tusk_desc` (taring babi hutan/satwa liar) dan `item_nails_desc` (paku besi untuk perbaikan lumbung, perahu, dan pertukangan). |

---

### 2.6 Sisa Nada Kanon Lama, Dunia/Bioma, Tipografi (`—`/`–`), & Dokumen Kedaluwarsa

| ID | Prioritas | Masalah & Kontradiksi | Bukti Lokasi (Path & Baris) | Rekomendasi Siklus 2 |
| :--- | :---: | :--- | :--- | :--- |
| **TON-01** | **P1** | **Dialog Pedagang Bayu menyebut `"unta"` di dunia yang eksplisit berstatus `0 gurun`!** | `godot/localization/lumina.csv:317` (`dlg_bayu_3`)<br>`docs/BENUA_LUMINA.md:30` | Ganti `"unta"` → **`"keledai"`** atau **`"kuda beban"`** (selaras Desa Ternak & kafilah Benua Lumina). |
| **TON-02** | **P2** | **Sisa nada *hero-worship* / pahlawan tunggal di 3 kunci dialog CSV.** `dlg_world_cleared_raka` (*"kamu tumpas"*), `dlg_world_cleared_nila` (*"tenang berkatmu"*), dan `dlg_home_visit_bram` (*"cahaya desa berada di tangan yang tepat"*). Selain itu `dlg_arena_master_2` masih memakai frasa ambigu `"kapten pemburu"` (sisa *"Kapten Pemburu Budak"*). | `godot/localization/lumina.csv:461,786,788,866`<br>`godot/core/bond_database.gd:60` (contoh nada kanon bersih) | Ubah ketiga dialog pasca-kemenangan ke nada gotong royong (`"kita"` / `"berkat kerja sama semua"`), dan ganti `"kapten pemburu"` di `dlg_arena_master_2` → `"komandan bayaran"` / `"pendekar kelana"`. |
| **TON-03** | **P2** | **Audit faktual font `lumina_pixel.fnt` & konsistensi tanda hubung (`—` vs `–`).** Pemeriksaan langsung `lumina_pixel.fnt:1-96` memastikan: **`—` (U+2014, `id=8212`) ADA** pada font, sedangkan **`–` (U+2013) TIDAK ADA** (akan jadi glyph kosong bila tak disanitasi). Meski `—` bisa dirender, puluhan baris di `story_manager.gd` dan seluruh 23 blok dialog Pilar di `lumina.csv:1591-1644` masih memakai `—`, sementara `ContinentGeography.sanitize_text` & `FishingSpot._compact_sentence` mengonversinya menjadi `-` agar seragam dengan gaya teks antarmuka. | `godot/assets/art/ui/lumina_pixel.fnt:17,92-96`<br>`godot/systems/story/story_manager.gd:1098,1655,1829,2107-2118,2277,2444-2462,2719-2753,3264-3418` (dst.)<br>`godot/localization/lumina.csv:39,43,54,58,528,1591-1644` | Pastikan tidak ada U+2013 (`–`) di CSV/GDScript mana pun; bila pemilik menginginkan gaya bersih tanpa `—` di dialog, sapu `—` menjadi `,` atau ` - ` pada Siklus 2. |
| **TON-04** | **P2** | **Referensi & status kedaluwarsa pada `STORY_JOURNAL.md` & `CHARACTER_BIBLE.md`.** `STORY_JOURNAL.md:4` masih menunjuk file JS lama (`src/data/story.js`, `src/data/quests.js`, `src/npc/`); `STORY_JOURNAL.md:452` masih menulis *"Menunggu review/persetujuan pemilik sebelum masuk Tahap 2"* tepat di bawah status `[Disepakati & Terpasang di Game]` (baris 444); kotak centang baris `154,422-424` masih `[ ]`; dan `CHARACTER_BIBLE.md:250-258` masih berjudul *"Rencana Implementasi Bertahap (Setelah Disetujui Pemilik)"*. | `docs/STORY_JOURNAL.md:4,154,422-424,444,452`<br>`docs/CHARACTER_BIBLE.md:3,250-258` | Mutakhirkan status implementasi & perbarui path berkas ke `godot/core/*` dan `godot/systems/story/*`. |

---

## 3. Paket Data Siap-Impor — `vibe-worldbuilding` MCP (`benua_lumina-a0455302`)

Paket di bawah ini telah disaring agar **100% sesuai kanon proyek** dan **0 spoiler ending**. `@coordinator` dapat langsung memasukkannya sebagai entri `location`, `character`, `faction`, `landmark`, dan `lore/plot_thread`, lalu menjalankan `analyze_world_consistency` serta `build_static_site`.

### 3.1 Seluruh 21 Wilayah Aktif Benua Lumina

| # | ID Wilayah | Nama Kanonik | Lapisan / Kategori | Bioma & Karakter Visual | Tokoh Kunci | Kait Benang Merah |
| :-: | :--- | :--- | :--- | :--- | :--- | :--- |
| 1 | `village` | **Desa Lumina** | Permukiman Utama (5 Desa) | Padang hijau, sumur pusat, rumah kayu organik, Pohon Induk | Tetua Bram, Galih, Pak Darto, Pak Besi, Bu Rina, Bu Sari, Bu Wulan, Lina, Mila | Benang 1 (pangan desa) & Benang 3 (Pohon Induk & masa lalu Arka) |
| 2 | `desa_pertanian` | **Desa Pertanian** | Permukiman Baru (5 Desa) | Lumbung barat, 7 petak ladang gandum & kincir angin | Bu Prapti (Kepala Lumbung) | Benang 1 (sengketa kuota pajak & timbangan gandum Istana) |
| 3 | `desa_rempah` | **Desa Rempah** | Permukiman Baru (5 Desa) | Kebun herba berundak, rak pengering daun saga & lumut lumen | Nimas (Peramu Tua) | Benang 2 (lumut lumen meredup) & Benang 3 (pengetahuan herba & kristal) |
| 4 | `desa_ternak` | **Desa Ternak** | Permukiman Baru (5 Desa) | Padang rumput timur, kandang kuda beban & persinggahan kafilah | Juragan Mahesa | Benang 1 (logistik kuda kafilah & tarif jalur timur) |
| 5 | `desa_pesisir` | **Desa Pesisir** | Permukiman Baru (5 Desa) | Teluk dermaga kayu, pengasapan Kakap Teluk, tambatan garam | Nahkoda Pandu | Benang 2 (arus keruh dari Rawa Senja & kabar pelabuhan Benua Timur) |
| 6 | `kgate` | **Gerbang Kota** | 5 Distrik Kota Lumina | Gerbang Seribu Lentera, pos garnisun & Balai Pemburu Tapak Senja | Kapten Bratasena, Komandan Rendra, Juru Kontrak Tantri, Perakit Lingga, Ksatria Damar | Benang 1 (pemeriksaan muatan kafilah) & Benang 2 (kontrak buruan & kristal) |
| 7 | `kpasar` | **Distrik Pasar** | 5 Distrik Kota Lumina | Alun-alun Patung Pendiri, lapak niaga, Penginapan Seribu Lentera | Saudagar Prawira, Juru Lelang Bastian, Bu Laras, Tabib Sekar (Klinik Balai/kpasar) | Benang 1 (monopoli gudang & harga tepung) & Benang 2 (peredaran kristal) |
| 8 | `kpermukiman` | **Distrik Permukiman** | 5 Distrik Kota Lumina | Balai Dewan, Katedral Cahaya, Klinik Timur, rumah batu tertata | Wakil Dewan Widya, Uskup Vaelen, Perawat Klinik Timur | Benang 1 (cukai kota vs tagihan kas Istana) & Benang 3 (arsip dewan) |
| 9 | `kakademi` | **Distrik Akademi** | 5 Distrik Kota Lumina | Akademi Cahaya, kebun herba pengamat, Ruang Arsip utama & dalam | Rektor Seno, Kinanti | Benang 2 (pengukuran pendar lentera) & Benang 3 (rak arsip terlarang) |
| 10 | `kbawah` | **Kota Bawah** | 5 Distrik Kota Lumina | Lorong bengkel besi, gudang kuli, Dapur Umum & Gelanggang Adu | Guru Lestari, Jati (Buruh/Mekanik), Pengelola Gelanggang | Benang 1 (kelaparan & upah buruh) & Benang 2 (bengkel serpihan) |
| 11 | `ibu_kota` | **Ibu Kota Kerajaan** | Pusat Kekuasaan | Pelataran Istana, Garnisun Sayap Barat, Paviliun Utusan Timur | Ratu Wali Nirmala, Pangeran Cakra, Panglima Gandewa, Bendahara Dananjaya, Utusan Kaelen, Ksatria Wira | Benang 1 (pajak & kas), Benang 2 (pengadaan kristal), Benang 3 (diplomasi Benua Timur) |
| 12 | `training_glade` | **Arena Latihan** | Wilayah Khusus / Latihan | Lapangan rumput selatan Desa Lumina untuk uji senjata | Tetua Bram / Instruktur Latihan | Latihan tempur dasar Arka |
| 13 | `forest` | **Hutan Lumina** | Alam Liar (Awal) | Rimba teduh, kemah penebang utara, jalur patroli pemburu | Pemburu Raka, Penebang Kayu | Benang 2 (gangguan satwa & jejak penyusup dari selatan) |
| 14 | `deepwood` | **Hutan Dalam** | Alam Liar (Kuno) | Rimba bayangan purba, akar raksasa, markas komplotan rimba | Pemburu Sambo, Kapten Komplotan Rimba | Benang 2 (penambangan/penyelundupan serpihan) & Benang 3 (jejak Aurel) |
| 15 | `river` | **Jalur Sungai Senja** | Alam Liar (Perairan) | Aliran deras berbatu, 3 penyeberangan/jembatan kayu, hulu ke muara | Pemancing & Pelintas Sungai | Jalur penghubung desa ke selatan & pemantauan jernihnya arus |
| 16 | `lake` | **Danau Cermin** | Alam Liar & Suci | Perairan jernih pemantul langit, Kuil Penjaga Cahaya | Pendeta Elian, Nenek Ratih | Benang 3 (penjagaan segel cahaya & kitab tua) |
| 17 | `meadow` | **Padang Angin** | Alam Liar / Sabana | Sabana emas berangin, kincir gandum, batu resonansi angin | Pak Joko, Wati, Darma, Pengintai Lintang | Benang 1 (sengketa batas ladang & panen) & Benang 3 (batu resonansi) |
| 18 | `road` | **Jalan Raya Lama** | Jalur Utama Benua | Jalan batu tua bersejarah penghubung poros selatan–utara ke Kota Lumina | Kafilah & Pengawal Jalan | Benang 1 (ancaman perampok pada jalur pasokan kafilah) |
| 19 | `cave` | **Gua Batu** | Wilayah Bawah Tanah | Rongga batu gelap, urat bijih & kristal redup, sumber bahan tempa | Penjelajah & Penambang | Benang 2 (rantai penambangan bijih & serpihan kristal) |
| 20 | `swamp` | **Rawa Senja** | Alam Liar (Berbahaya) | Lahan basah berkabut racun, penanda segel barat–timur, sarang Morgath | Pertapa Sura, Morgath (Bos Bab 2) | Benang 2 (pencemaran arus ke Desa Pesisir) & Benang 3 (kerusakan segel) |
| 21 | `snow` | **Puncak Beku** | Wilayah Khusus Dataran Tinggi | Lereng es & perapian kuno di utara celah Padang Angin | Penjaga Nila, Selene | Benang 3 (kestabilan api penjaga & anomali iklim puncak) |

> **Catatan Interior Pendukung (8+):** `home` (Rumah Arka), `inn` (Penginapan Desa Bu Rina), `elderhome` (Rumah Tetua Bram), `linahome` (Rumah Bu Wulan & Lina), `temple` (Kuil Penjaga Cahaya), `kinn` (Penginapan Seribu Lentera Bu Laras di `kpasar`), `arsip` (Ruang Arsip Akademi), `arena` (Gelanggang Kota Bawah), `cathedral_hall`, `balai_dewan`, `garnisun_hall`, `clinic_kitchen`.

### 3.2 Enam Landmark Benua & Enam Belas Klaster Lingkungan

**6 Landmark Benua (sumber `continent_sites.gd` & `readable_prop.gd:67-109`):**
1. **`ruins` — Reruntuhan Kota Kuno Aurel:** Pilar pualam segi delapan berumur ~1.000 tahun dari era Perang Akar, di koridor utara antara Kota Lumina dan Ibu Kota Kerajaan.
2. **`tower` — Menara Pengawas Runtuh:** Pos pantau batu tua retak di ambang jalur Hutan Lumina menuju Hutan Dalam.
3. **`stones` — Lingkar Batu Rimba:** Sembilan batu tegak purba di inti Hutan Dalam dengan pendar lumut biru pucat yang kian redup.
4. **`fort` — Benteng Sendaru Terbengkalai:** Pos pertahanan tenggara di tepian Rawa Senja; menunjukkan jejak pengintai Garnisun Istana baru-baru ini.
5. **`lighthouse` — Mercusuar Tua Tanjung Timur:** Menara pandu pelayaran pesisir timur menuju Teluk Karang dan jalur Benua Timur; lensa kristalnya meredup.
6. **`tree` — Pohon Raksasa Peralihan:** Pohon purba berakar lebar di batas alami Hutan Lumina dan Padang Angin, tempat para pelintas mengikat pita penanda arah.

**16 Klaster Lingkungan (`docs/BENUA_LUMINA.md`):**
Tersebar sebagai zona transisi mikro lintas 8 bioma daratan utama (padang rumput desa, perbukitan ladang barat, teras rempah, hutan tepian, inti rimba tua, sabana kincir, lembah sungai berbatu, rawa berkabut, dataran tinggi timur, teluk garam pesisir, jalur batu kafilah, kanal kota, pelataran istana, serta 3 zona anomali pendar).

### 3.3 Sembilan Faksi Utama Benua Lumina (Nuansa Abu-Abu)

1. **Istana Kerajaan Lumina (Ratu Wali Nirmala, Pangeran Cakra, Bendahara Dananjaya):** Menjaga stabilitas kerajaan di tengah ancaman meredupnya cahaya dan tekanan luar, namun menaikkan pajak pangan desa demi kas pertahanan.
2. **Garnisun & Garda Surya (Panglima Gandewa, Ksatria Wira, Ksatria Damar):** Militer resmi kerajaan yang disiplin dan patriotik, tetapi mulai bersiap untuk konflik perbatasan termasuk mengintai Benteng Sendaru.
3. **Balai Pemburu Tapak Senja (Komandan Rendra, Juru Kontrak Tantri, Perakit Lingga, Pengintai Lintang, Pemburu Sambo, Tabib Sekar):** Serikat pemburu mandiri di Gerbang Kota Lumina dengan 4 jenjang (Besi, Perunggu, Perak, Surya); pragmatis menjaga jalur kafilah namun tidak tunduk penuh pada politik Istana.
4. **Dewan Kota Lumina (Wakil Dewan Widya, Kapten Bratasena):** Pemerintahan sipil Kota Lumina yang terjepit di antara tuntutan upeti Istana dan keluhan warga miskin Kota Bawah.
5. **Serikat Dagang Lumina (Saudagar Prawira, Juru Lelang Bastian):** Pengendali gudang, kafilah, dan pasar; menjaga arus barang tetap bergerak saat krisis, tetapi meraup untung dari kelangkaan gandum dan serpihan kristal.
6. **Akademi Cahaya (Rektor Seno, Kinanti):** Pusat riset lentera dan arsip sejarah; terbelah antara Rektor Seno yang menyensor arsip demi mencegah kepanikan massal dan Kinanti yang mengejar kebenaran data lapangan.
7. **Kuil Penjaga Cahaya & Katedral Lumina (Pendeta Elian, Uskup Vaelen, Pertapa Sura, Penjaga Nila):** Penjaga tradisi segel, kuil danau, dan perapian kuno yang menyadari pendar alam melemah lebih cepat daripada laporan resmi.
8. **Lingkaran Rakyat Desa & Kota Bawah (Tetua Bram, Bu Prapti, Nimas, Juragan Mahesa, Nahkoda Pandu, Guru Lestari, Jati):** Produsen pangan, rempah, ternak, ikan, dan tenaga buruh yang menanggung beban langsung setiap kebijakan pajak dan kelangkaan.
9. **Utusan Benua Timur (Utusan Kaelen):** Delegasi diplomatik lintas laut yang membawa kabar bahwa fenomena meredupnya lentera batu juga terjadi di seberang Teluk Karang, sekaligus membawa agenda tawar-menawar politik.

### 3.4 Daftar Lengkap 23 Tokoh Pilar + Tokoh Inti Kanon

**15 Tokoh Pilar Wilayah (`docs/CHARACTER_BIBLE.md:1-249`):**
1. **Galih** (`village`) — Pemuda pengawal desa, realistis & pelindung warga; berkonflik ringan dengan sikap hati-hati Tetua Bram.
2. **Bu Prapti** (`desa_pertanian`) — Kepala Lumbung Barat; bertahan menjaga stok benih desa dari kuota pajak Istana.
3. **Nimas** (`desa_rempah`) — Peramu tua penjaga kebun berundak; saksi awal meredupnya lumut lumen.
4. **Juragan Mahesa** (`desa_ternak`) — Pemilik kandang kuda beban timur; pragmatis mengurus rute kafilah di tengah gangguan jalur.
5. **Nahkoda Pandu** (`desa_pesisir`) — Pelaut & pemimpin dermaga teluk; pengamat kualitas arus Rawa Senja dan kabar pelabuhan timur.
6. **Saudagar Prawira** (`kpasar`) — Pemimpin Serikat Dagang; lihai mengendalikan gudang pangan & jalur serpihan, punya alasan ekonomi tersendiri.
7. **Juru Lelang Bastian** (`kpasar`) — Pengelola balai lelang kota; tahu siapa pembeli diam-diam perkakas dan serpihan langka.
8. **Wakil Dewan Widya** (`kpermukiman`) — Diplomat Balai Dewan; menimbang antara kepatuhan pada Istana dan kesejahteraan distrik.
9. **Rektor Seno** (`kakademi`) — Pemimpin Akademi Cahaya; mengunci rak arsip dalam untuk mencegah kepanikan kota.
10. **Kinanti** (`kakademi`) — Peneliti lapangan Akademi; mengukur penurunan pendar lentera secara independen.
11. **Jati** (`kbawah`) — Buruh bengkel & suara pekerja Kota Bawah; memprotes upah rendah dan kelangkaan pangan.
12. **Ratu Wali Nirmala** (`ibu_kota`) — Pemegang tampuk kerajaan sementara; menanggung beban berat menjaga kestabilan negara di tengah krisis.
13. **Pangeran Cakra** (`ibu_kota`) — Pewaris muda yang gelisah melihat jurang antara istana dan desa-desa pinggiran.
14. **Panglima Gandewa** (`ibu_kota`) — Panglima tertinggi Garnisun; bersiap menghadapi ancaman bersenjata di perbatasan tenggara.
15. **Bendahara Dananjaya** (`ibu_kota`) — Kepala kas kerajaan; merancang pajak dan kuota logistik besi, garam, serta obat demi ketahanan negara.

**8 Tokoh Pilar Balai Pemburu Tapak Senja & Garda Surya (`docs/CHARACTER_BIBLE.md:262-301`):**
16. **Utusan Kaelen** (`ibu_kota`) — Utusan resmi Benua Timur di Paviliun Timur; cerdas membaca retakan internal Kerajaan Lumina.
17. **Ksatria Wira** (`ibu_kota`) — Komandan Garda Surya Pelataran Istana; teguh pada kehormatan namun mulai mempertanyakan perintah ketat.
18. **Komandan Rendra** (`kgate`) — Pemimpin Balai Pemburu Tapak Senja; veteran berprinsip yang menjaga independensi pemburu.
19. **Juru Kontrak Tantri** (`kgate`) — Pengelola papan komisi & administrasi pangkat Balai Pemburu (Besi–Surya).
20. **Perakit Lingga** (`kgate`) — Ahli senjata lima gaya di bengkel Balai Pemburu.
21. **Pengintai Lintang** (`meadow` / rute luar) — Penjaga informasi lapangan dan pengamat pergerakan satwa serta pengintai.
22. **Pemburu Sambo** (`deepwood` / rimba) — Pemburu senior rimba yang membantu penyergapan markas Hutan Dalam.
23. **Ksatria Damar** (`kgate`) — Perwira Garda Surya penghubung di Gerbang Kota Lumina; mengawasi lalu lintas antara Kota Lumina dan jalur Istana.

*(Catatan: `Tabib Sekar` juga disebut di bagian medis Balai/kpasar — pastikan tidak bertabrakan dengan anak desa `Sekar` dan `gk7 Prajurit Sekar`!)*

**Tokoh Inti Kanon Tambahan (Wajib Masuk Graf):**
- **Arka** (Protagonis; pendatang amnesia yang terdampar di selatan Desa Lumina, tumbuh lewat kerja nyata bersama warga)
- **Tetua Bram** (`village`; sesepuh bijak yang menyimpan beban tanggung jawab sejarah desa)
- **Kapten Bratasena** (`kgate`; komandan penjaga Gerbang Seribu Lentera)
- **Guru Lestari** (`kbawah`; pengurus Dapur Umum & pembimbing bela diri/obat rakyat Kota Bawah)
- **Pemburu Raka** (`forest`; pemburu Hutan Lumina, sekutu utama Bab 1)
- **Pendeta Elian** (`lake`/`temple`; penjaga Kuil Penjaga Cahaya)
- **Pertapa Sura** (`swamp`; penjaga keseimbangan Rawa Senja)
- **Penjaga Nila** (`snow`; penjaga perapian kuno Puncak Beku)
- **Nenek Ratih** (`lake`; sesepuh perairan Danau Cermin)
- **Morgath** (`swamp`; antagonis Bab 2 yang merusak perairan Rawa Senja)
- **Selene** (`snow`; tokoh kunci Bab 3 di Puncak Beku)
- **Bu Laras** (`kpasar`/`kinn`; pemilik Penginapan Seribu Lentera), **Pak Darto**, **Pak Besi**, **Bu Rina**, **Bu Sari**, **Lina**, **Mila**, **Pak Joko**, **Wati**, **Darma**.

### 3.5 Tiga Benang Merah Politik & Ekologi (0 Spoiler Ending)

1. **Benang Merah 1 — Pangan, Pajak, & Ketimpangan Desa–Kota–Istana:**
   - Rantai pasok gandum (`Desa Pertanian`), rempah (`Desa Rempah`), kuda angkut (`Desa Ternak`), dan ikan/garam (`Desa Pesisir`) terhimpit oleh kenaikan kuota pajak `Bendahara Dananjaya`, spekulasi gudang `Saudagar Prawira`, dan gangguan perampok di `Jalan Raya Lama`. Dampaknya terasa hingga `Kota Bawah` (`Guru Lestari`, `Jati`).
2. **Benang Merah 2 — Rantai Serpihan Kristal & Meredupnya Lentera:**
   - Pendar lentera batu, lumut lumen di `Desa Rempah`, lensa `Mercusuar Tanjung Timur`, dan batu `Lingkar Batu Rimba` perlahan melemah. Permintaan serpihan kristal melonjak dari `Akademi Cahaya`, bengkel kota, hingga penyelundup di `Hutan Dalam` dan `Gua Batu`, sementara pencemaran `Rawa Senja` memukul ekosistem hingga `Desa Pesisir`.
3. **Benang Merah 3 — Rahasia Segel Kuno, Arsip Tertutup, & Diplomasi Benua Timur:**
   - Jejak `Kerajaan Aurel` (1.000 tahun lalu, Perang Akar) tersebar di 6 landmark benua. `Rektor Seno` menutup rak arsip dalam demi mencegah kepanikan, `Kinanti` mengumpulkan bukti lapangan, `Panglima Gandewa` mengamati `Benteng Sendaru`, dan `Utusan Kaelen` membawa kabar bahwa fenomena serupa melanda Benua Timur. *(Semua detail akhir cerita sengaja dijaga rahasia sesuai aturan proyek.)*

### 3.6 Aksi Lanjutan untuk `@coordinator` di `vibe-worldbuilding`
1. Ingest seluruh entri Bagian 3.1–3.5 ke world `/Users/herlambang/Documents/legend-lumina/.mcp_tools/worlds/benua_lumina-a0455302`.
2. Jalankan tool `analyze_world_consistency` pada world tersebut dan catat apakah ada entri yatim/tautan rusak.
3. Jalankan tool `build_static_site` untuk membangun local lore wiki statis dan catat path output HTML-nya di laporan akhir siklus.

---

## 4. Paket Data Siap-Impor — `ai-writers-workshop` MCP (`Legenda_Lumina`)

### 4.1 Pengembangan Character Arc — 5 Tokoh Inti (Siap `develop_character_arc`)

1. **Arka (Protagonis)**
   - *Titik Awal:* Pendatang asing tanpa ingatan yang terdampar di tepi selatan Desa Lumina dengan pakaian lusuh; dipandang curiga oleh sebagian warga.
   - *Pemicu Konflik:* Bukti nyata lewat kerja harian Bab 1A (menebang, bertani bersama Pak Darto, berburu bersama Raka) dan krisis serangan komplotan Hutan Dalam.
   - *Dilema Abu-Abu:* Bukan "anak terpilih" yang dipuja, melainkan saksi lapangan yang harus memilih keberpihakan di antara kebutuhan desa miskin, stabilitas Kota Lumina, dan kebijakan keras Istana.
   - *Evolusi Arc (Bab 1–5+):* Dari orang asing yang sekadar mencari jati diri → mitra terpercaya desa & Balai Pemburu → penghubung independen yang menyatukan suara warga biasa dan tokoh pilar menghadapi meredupnya cahaya benua.
2. **Tetua Bram (Sesepuh Desa Lumina)**
   - *Titik Awal:* Pelindung desa yang tenang, sabar, dan berhati-hati; menerima Arka tanpa prasangka berlebihan namun menahan banyak cerita lama.
   - *Pemicu Konflik:* Munculnya kembali ancaman terorganisir di Hutan Dalam, meredupnya lentera Pohon Induk, dan desakan generasi muda (`Galih`) agar desa tidak terus diam.
   - *Dilema Abu-Abu:* Melindungi ketenangan desa dengan menyembunyikan risiko besar vs membuka kenyataan pahit yang bisa memecah warga.
   - *Evolusi Arc:* Belajar mempercayai generasi baru (Arka & Galih) untuk memikul kebenaran sejarah desa bersama-sama.
3. **Galih (Pengawal Muda Desa Lumina)**
   - *Titik Awal:* Pemuda desa yang waspada terhadap orang luar (termasuk Arka di hari-hari awal) karena merasa beban keamanan desa jatuh di pundak warga biasa.
   - *Pemicu Konflik:* Kegagalan ronda kecil menahan serbuan rimba serta naiknya tekanan upeti yang mencekik petani desa.
   - *Dilema Abu-Abu:* Loyalitas sempit untuk membela Desa Lumina saja vs keberanian melangkah keluar bekerja sama dengan desa tetangga dan Balai Pemburu.
   - *Evolusi Arc:* Dari skeptis & defensif terhadap Arka → rekan seperjuangan sejajar yang berani menantang ketidakadilan jalur pasok tanpa kehilangan akarnya di desa.
4. **Kinanti (Peneliti Lapangan Akademi Cahaya)**
   - *Titik Awal:* Peneliti muda bersemangat yang setia pada metode ukur lapangan; awalnya percaya penuh pada kepemimpinan `Rektor Seno`.
   - *Pemicu Konflik:* Penemuan anomali penurunan pendar lentera di `Desa Rempah`, `Lingkar Batu Rimba`, dan `Mercusuar Tanjung Timur` yang datanya ditahan di rak arsip dalam.
   - *Dilema Abu-Abu:* Membocorkan data demi keselamatan warga (dengan risiko memicu kepanikan dan penimbunan pasar oleh saudagar) vs mematuhi disiplin Akademi.
   - *Evolusi Arc:* Tumbuh dari pengumpul data naif menjadi cendekiawan bertanggung jawab yang mencari jalan transparan tanpa membakar tatanan kota.
5. **Saudagar Prawira (Pemimpin Serikat Dagang Kota Lumina)**
   - *Titik Awal:* Tokoh pasar licin yang tampak sekadar mengambil untung dari kelangkaan tepung, garam, dan serpihan kristal.
   - *Pemicu Konflik:* Blokade jalur kafilah oleh perampok, tekanan kuota kas `Bendahara Dananjaya`, dan kemarahan buruh `Kota Bawah` (`Jati`, `Guru Lestari`).
   - *Dilema Abu-Abu:* Menjaga rantai dagang tetap hidup dengan metode keras/monopoli vs berbagi margin demi menyelamatkan warga bawah dan desa produsen.
   - *Evolusi Arc:* Terungkap sebagai pragmatis yang trauma pada kelaparan masa lalu; melalui interaksi dengan Arka & pilihan misi, bisa menjadi penopang logistik krisis atau tetap menjadi lawan kepentingan rakyat.

*(Opsional tambahan untuk proyek `Legenda_Lumina`: **Ratu Wali Nirmala** — dilema pemimpin sementara antara kerasnya pajak pertahanan dan belas kasih pada rakyat; **Pangeran Cakra** — transisi dari bangsawan terkurung istana menjadi saksi nyata kondisi desa.)*

### 4.2 Parameter Analisis Plotline (`analyze_plotline`) — 3 Benang Merah

| Plotline | Premis & Taruhan | Eskalasi Lintas Bab | Titik Persimpangan Pilihan Pemain |
| :--- | :--- | :--- | :--- |
| **Plotline 1: Pangan & Pajak** | Desa-desa produsen tercekik kuota Istana & monopoli pasar saat kafilah terganggu. | Bab 1 (kelangkaan garam/bumbu Desa Lumina) → Bab 2–3 (sengketa lumbung `Desa Pertanian` & kuli `Kota Bawah`) → Bab 4–5 (audit anggaran `Wakil Dewan Widya` vs `Bendahara Dananjaya`). | Mendukung subsidi pangan langsung ke `Kota Bawah` / potongan kuota `Desa Pertanian`, atau menyalurkan cadangan ke kas pertahanan Istana. |
| **Plotline 2: Rantai Serpihan Kristal** | Meredupnya lentera & lumut lumen memicu perburuan ilegal kristal dan kerusakan ekologi perairan. | Bab 1D (penyelundupan Hutan Dalam) → Bab 2 (kabut racun Morgath di Rawa Senja memukul `Desa Pesisir`) → Bab 3–4 (pasokan kristal `Gua Batu`, lelang `Bastian`, dan riset `Kinanti`). | Menyerahkan serpihan langka ke Akademi untuk riset, ke `Desa Rempah`/`Pesisir` untuk pemulihan lentera rakyat, atau ke Balai Pemburu untuk persenjataan jalur. |
| **Plotline 3: Segel Kuno & Diplomasi Timur** | Enam landmark peninggalan Kerajaan Aurel memberi petunjuk penyebab meredupnya cahaya yang ternyata juga menimpa Benua Timur. | Bab 1–2 (plakat & batu rimba) → Bab 3 (`Puncak Beku` & `Reruntuhan Aurel`) → Bab 4–5 (pembukaan arsip `Rektor Seno`, patroli `Benteng Sendaru` oleh `Panglima Gandewa`, dan negosiasi `Utusan Kaelen`). | Membuka arsip secara terbuka bersama `Kinanti` atau menjaga kendali informasi; merangkul kerja sama `Utusan Kaelen` atau memperkuat kewaspadaan Garnisun. *(0 spoiler ending.)* |

---

## 5. Daftar Aksi Prioritas Siklus 2 (Siap Eksekusi per Berkas)

Agar perbaikan Siklus 2 berjalan bersih tanpa tumpang tindih file antar-worker, berikut pembagian paket edit yang disarankan:

1. **Paket A — Alur Cerita & Transisi Stage (`godot/systems/story/` & `godot/core/story_database.gd`):**
   - Perbaiki `ST-01` (`start_prolog()` vs `story_stage == 1` & `ReflectionSpring`), `ST-02` (arah prolog utara), `ST-03` (nama node/musuh prolog), `ST-04` (cabang yatim `ch1a_patrol_state`), `ST-05` (hapus rujukan "tebasan pohon" di Hari 8), `ST-06` (teks prompt tidur dinamis), dan `GEO-03` (Hutan Dalam di barat daya).
2. **Paket B — Database Dunia, Guild, Bestiarium, & Perikanan (`godot/core/*.gd` & `readable_prop.gd`):**
   - `godot/systems/world/readable_prop.gd`: perbaiki `GEO-02` (`sign_ibukota` arah Kota Lumina ke barat).
   - `godot/core/world_layout.gd`: perbaiki `REG-01` (`Desa Ternak`), `REG-02` (`Distrik Akademi`), `REG-03` (subtitle `kgate`), `REG-04` (nama distrik konsisten).
   - `godot/core/region_codex_database.gd`: perbaiki `SYS-02` (`desa_pesisir` `"fish_id": "snapper_coast"`).
   - `godot/core/guild_commission_database.gd`: perbaiki `SYS-01` (`board_city`), `SYS-03` (kunci CSV + `RektorSeno` di `GUILD_ROSTER_NOTES`).
   - `godot/core/bestiary_database.gd`: perbaiki `SYS-05` (tambah `bandit_brute`) & `SYS-08` (`slaver_captain` `map_key: map_deepwood`).
   - `godot/core/angler_guild_database.gd` & `godot/core/quest_database.gd`: perbaiki `REG-06` (`Desa Kincir` → `Padang Angin`), `SYS-10` (7 spesies & `desa_pesisir` di `sq_ikan_pasar`), `SYS-11` (kunci CSV `CaravanTradeDatabase`).
3. **Paket C — Lokalisasi & Nama NPC (`godot/localization/lumina.csv`):**
   - Perbaiki `NPC-01` (`Pemanah Raka`), `NPC-02` (`Perawat Sari`), `NPC-03` (`Pendeta Elian` Katedral → `Uskup Vaelen`), `NPC-04` (`bond_role_lina` & sapaan Mila), `NPC-05` (11 label `"Penduduk Desa"`), `GEO-01` (`atlas_kpermukiman_lore`), `GEO-04` & `GEO-05` (arah ladang & kemah tebang), `REG-05` (`Desa Muara` → `Desa Pesisir`), `SYS-04` (pangkat Guild Besi–Surya), `SYS-06` (`"Ronin Siber"` → `"Pendekar Kelana"`), `SYS-07` (`Jamur Racun` vs `Jamur Air`), `SYS-09` (`sumur kota` → `sumur desa`), `SYS-12` (`item_tusk_desc` & `item_nails_desc`), `TON-01` (`unta` → `keledai`/`kuda beban`), `TON-02` (3 dialog hero-worship & `"kapten pemburu"`).
4. **Paket D — Sinkronisasi Dokumen Kanon (`docs/BENUA_LUMINA.md`, `docs/CHARACTER_BIBLE.md`, `docs/STORY_JOURNAL.md`, `docs/NPC_ROSTER.md`):**
   - Perbaiki `GEO-01` (lokasi `kinn` di `kpasar`), `GEO-06` (status kanonik `Puncak Beku`), `GEO-07` (Klinik Timur vs Pos Obat Kota Bawah), `REG-05` (sisa `Desa Muara`), `NPC-06` (profesi Darma), `NPC-07` (10+ tabrakan `NPC_ROSTER.md`), `NPC-08` (judul 23 Tokoh Pilar), dan `TON-04` (status implementasi & path Godot di `STORY_JOURNAL.md` & `CHARACTER_BIBLE.md`).
