# Audit Keutuhan Data Narasi Okta-Quest (8/8 Graf Quest Weaver)

**Tanggal:** 2026-12-17 (awal Siklus 31B, diperbarui Siklus 53B ke 8/8 graf) · **Penulis:** `quest-weaver-research` · **Metode:** probe Godot 4.7.2 `--headless` sementara (sudah dihapus), 0 `.py`, 0 jendela Godot, tanpa menyentuh `project.godot`.

## 1. Ringkasan (Pembaruan Siklus 53B — Okta-Quest 8/8)

| Pemeriksaan | Hasil (8/8 Graf Okta-Quest) |
|---|---|
| Graf `.quest` yang diperiksa | **8** (BM1, BM2, BM3, Nota, Buku, Sendaru, Balai, Kuil — total `336` node, `361` koneksi, `85` objektif unik 0 duplikat) |
| Referensi item (reward & GiveTake) vs `ItemDatabase` + `gold`/`exp` | **85** dicek, **0 ID yatim** |
| Referensi musuh (objektif `KILL`) vs `res://data/enemies/*.tres` | **2** dicek, **0 hilang** |
| `location_id` objektif vs `RegionCodexDatabase` & `WorldLayout` | **15** dicek, **0 tak dikenal** |
| Event `lumina_set_flag` pada 8 graf | **72** flag dicek, **100%** tercakup `SYNCED_FLAG_PREFIXES` |
| Event `lumina_add_bond` pada 8 graf vs `BondDatabase.ALLIES` + `JournalMenu.PILLAR_BOND_META` (`22` tokoh) | **42** dicek, **0 ID yatim** (termasuk `PendetaElian`, `PertapaSura`, `npc_uskup_vaelen`, `npc_seno` pada Misi #8) |
| `SwitchNode` & `EventListenerNode` vs `VERDICT_EVENT_MAP` | **8/8** cocok 1:1 |
| Panggilan `GameState.*` di 8 `dm/quests/*.dialogue` | **311** panggilan, **0** fungsi tak terdefinisi (`get_flag`, `set_flag`, `player_name`, `story_stage`) |
| Variabel switch disetel oleh dialog misi | **8/8** |
| Kunci lokalisasi (`lumina.csv`: **1.748** kunci, **0** em/en-dash / glyph-safe) vs `data/dialogues/*.tres`, `QuestDatabase` (misi & pencapaian), & `RegionCodexDatabase` (wilayah & tonggak) | **146** kunci referensi inti dicek (dan 404 kunci penuh di audit 31B), **0 hilang**, **`csv_bad_dash=0`** |

Hasil akhir probe 53B: **`PROBE_53B quests=8 nodes=336 conns=361 objs=85 items=85 enemies=2 locs=15 flags=72 bonds=42 switch=8/8 gs_calls=311 csv_total=1748 csv_checked=146 csv_missing=0 csv_bad_dash=0 failures=0`** (audit awal 6 graf di 31B: `PROBE_SIKLUS31B_DONE checks=491 warnings=15 failures=0`).

## 2. Temuan

### 2.1 Diperbaiki

1. **ID bond salah di BM2 (`tapal_jalan_sunyi.quest`).** Cabang B (segel jalan tikus) memberi bond ke `npc_elder_name`. Itu kunci lokalisasi nama Tetua Bram, bukan ID sekutu. Akibatnya `GameStateStore.add_bond_points` mengabaikannya dan hanya tercatat sebagai `qw_bond_npc_elder_name`, tidak sebagai ikatan Tetua Bram. Perbaikan di `godot/tools/build_quest_tapal_jalan_sunyi.gd`: ID menjadi `TetuaBram` (ID sekutu klasik `BondDatabase`). Graf dibangun ulang: 49 node, 55 koneksi, `validation_errors=0`.
2. **Event verdict tidak pernah terkirim ke graf.** Semua `EventListenerNode` menunggu `ktb_choice_selected`, `bm2_verdict_selected`, `bm3_verdict_selected`, `nota_verdict_selected`, `buku_verdict_selected`, atau `sendaru_verdict_selected`. Tidak ada `.dialogue` atau skrip yang memicu event itu (dialog hanya menyetel flag `<misi>_branch_choice`). Setelah plugin diaktifkan, graf akan berhenti di listener. Perbaikan di `godot/systems/quest_weaver_bridge/lumina_quest_bridge.gd`:
   - `VERDICT_EVENT_MAP` memetakan variabel pilihan ke event listener dan `quest_id`.
   - `_emit_pending_verdict_events` dipanggil di akhir `sync_core_vars_to_qw`. Ia mengirim event dengan payload `{"choice": ...}` satu kali per pilihan, hanya bila quest terkait sedang aktif. Catatan `_fired_verdicts` dibersihkan saat `import_save_dict` dan `reset_all_quests`.
   - Mode standby tidak berubah (`is_available()` false berarti tidak ada efek).

### 2.2 Peringatan (bukan cacat, 15)

Flag yang disetel dialog tetapi tidak disetel graf: `*_clue_*` (7 flag petunjuk percakapan) dan `*_outcome` (6 flag). Flag `*_outcome` di graf berupa `SetVariableNode` (variabel `bm_<misi>_outcome`), bukan event `lumina_set_flag`, jadi probe tidak menghitungnya. Flag `*_clue_*` hanya mengendalikan alur dialog. Keduanya sengaja dipertahankan.

### 2.3 Catatan penjaga regresi (Pembaruan Siklus 53B)

`verify_narrative_and_buildings.gd` kini mengunci penuh **8/8 graf `.quest`** (`336` node / `361` koneksi, `bridge_switch=8/8`), **84 berkas `.dialogue`** (`76/76` NPC reaktif + `8` misi), **16/16 flag ekonomi (`6.664` cek nol-flip)**, **17 DB reaktif (`272/272` slot)**, **55/55 aset PNG Anti-Blur Guard** (`ui_semi_bad=0`), serta **3 UI utama (`JournalMenu` 18/18 + 22/22 sikap, `ShopMenu` 18/18, `WorldMapMenu` 18/18)** dengan hasil `VERIFY_ALL_PASS (failures=0)`.
