# Riset Mendalam Quest Weaver v1.5.0 & Cetak Biru Integrasi Narasi Bercabang — Legenda Lumina

> **Status Dokumen:** Cetak Biru Riset & Arsitektur (Siklus 1 — *Read-Only Codebase Audit*, tanpa mengubah `godot/project.godot`, skrip game, atau status plugin)  
> **Target Engine:** Godot 4.7.2 (`GL Compatibility`, `480×270`, PC/Mac & Android)  
> **Addon yang Dibedah:** `godot/addons/quest_weaver/` (**Quest Weaver v1.5.0** oleh Michael Kulzer)  
> **Acuan Kanon & Sistem:** `docs/CHARACTER_BIBLE.md`, `godot/core/quest_database.gd`, `godot/autoload/game_state.gd`, `godot/autoload/save_manager.gd`, `godot/autoload/events.gd`, `godot/systems/dialogue/dialogue_box.gd`, `godot/ui/journal_menu.gd`

---

## Ringkasan Eksekutif

**Quest Weaver v1.5.0** sudah terpasang di `godot/addons/quest_weaver/` dengan **104 `class_name` terdaftar** dan **0 konflik nama kelas** terhadap seluruh kode Legenda Lumina maupun addon aktif lain (`dialogue_manager`, `beehave`, `phantom_camera`, `better-terrain`, `gdUnit4`). Namun plugin ini **belum diaktifkan** di `godot/project.godot` dan berkas `quest_weaver_settings.tres` masih menunjuk ke data contoh bawaan addon (`examples/quests/main/questline.quest`).

Hasil bedah kode menunjukkan bahwa **tidak perlu dan tidak bijak mengganti `QuestDatabase` eksisting** (19 misi linier/sampingan + 6 pencapaian yang sudah stabil, ringan, dan terhubung erat ke Papan Pengumuman, NPC giver, serta Jurnal 3 Lapis). Sebaliknya, arsitektur terbaik untuk Legenda Lumina adalah **Model Coexistence Hibrida (*Non-Breaking*)**:

1. **`QuestDatabase` tetap memegang** 19 misi linier, buruan bos, tugas warga, dan 6 pencapaian (Bab 1–4 & aktivitas harian).
2. **`Quest Weaver v1.5.0` dipakai khusus untuk misi naratif bercabang multiefek** mulai **Bab 5 ke atas** — terutama **3 Benang Merah Politik** (*Pangan & Pajak*, *Rantai Serpihan Kristal*, *Rahasia Segel & Ilmu*) dan misi faksi 15 Tokoh Pilar yang memiliki percabangan pilihan, timer/scope paralel, konsekuensi lintas wilayah, serta log dinamis per tahap.
3. **Keduanya disatukan lewat satu jembatan tipis `LuminaQuestBridge`** yang menyinkronkan sinyal `EventsBus.ref`, flag dunia `GameStateStore.ref.flags`, dialog `.dialogue` (`DialogueManager` + `DialogueBox`), `JournalMenu` 3 Lapis, dan menyimpan data Quest Weaver sebagai *sub-dictionary opsional* di `SaveService` (saat ini sudah **Save v5**, kompatibel penuh dengan migrasi v1–v5).

---

## 1. Bedah Mendalam `godot/addons/quest_weaver/` (v1.5.0)

### 1.1 Struktur Direktori & Tanggung Jawab Modul

```text
godot/addons/quest_weaver/
├── plugin.cfg / plugin.gd              # EditorPlugin: registrasi 3 Autoload, Importer, Saver, Validator Dock, Debugger, TranslationParser
├── quest_weaver_settings.tres          # Konfigurasi global (adapter, registry, scan folder, auto_start_quests, custom pools)
├── core/                               # Runtime inti (non-editor)
│   ├── quest_weaver_global.gd          # Autoload "QuestWeaverGlobal" — Event bus & Facade API publik
│   ├── quest_weaver_services.gd        # Autoload "QuestWeaverServices" — Service locator (controller, presentation, logger, game_state)
│   ├── quest_weaver_game_state.gd      # Autoload "QuestWeaverGameState" (class_name QWGameState) — Variabel, status, kill count
│   ├── quest_controller.gd             # Mesin eksekusi graf utama (BUKAN autoload otomatis; harus dipasang di SceneTree)
│   ├── quest_graph_resource.gd         # Resource definisi statis graf (.quest): nodes + connections
│   ├── quest_instance.gd               # State runtime per quest (active_node_ids, node_states, objective_states, variables, resolve_text)
│   ├── execution_context.gd            # Konteks runtime bersama (listener item/kill/interact/location + referensi manager)
│   ├── quest_registry.gd               # Peta O(1) logical quest_id -> res://.../file.quest
│   ├── quest_proxy.gd / quest_debug_proxy.gd / quest_controller_debug.gd
│   ├── qw_enums.gd                     # QWEnums.QuestState { UNAVAILABLE, AVAILABLE, ACTIVE, COMPLETED, FAILED, CUSTOM }
│   ├── qw_constants.gd                 # Konstanta, preload scene editor, static settings cache
│   ├── qw_condition_logic.gd / qw_text_context.gd / qw_logger.gd / qw_graph_data.gd / qw_node_sizes.gd
│   └── pools/                          # Pola Pool v1.5 (BaseQuestPool, QuestPoolRegistry)
├── systems/
│   ├── adapters/
│   │   ├── quest_inventory_adapter_base.gd   # Kontrak abstrak inventaris (count/check/give/take + signal inventory_updated)
│   │   ├── quest_kill_adapter_base.gd        # Kontrak abstrak kill tracking (count_kill + signal kills_updated)
│   │   ├── simple_inventory_adapter.gd       # Implementasi contoh (cari node grup "inventory_controller")
│   │   └── simple_kill_adapter.gd            # Implementasi contoh (cari "kill_controller" atau fallback QWGameState)
│   └── managers/                       # 9 Manager terpecah dari QuestController
│       ├── quest_data_manager.gd             # Query judul/deskripsi/log/_description_override/_logs
│       ├── quest_objective_manager.gd        # Query objektif aktif & map marker (location/interact)
│       ├── quest_pool_manager.gd             # Status pool (AVAILABLE/ACTIVE/COMPLETED/FAILED/custom pool)
│       ├── quest_state_persistence_manager.gd# Serialisasi v1.5 + sanitasi node usang + restore timer/listener
│       ├── quest_event_manager.gd            # EventListenerNode dispatch & evaluasi kondisi payload
│       ├── quest_timer_manager.gd            # TimerNode & WaitNode persisten
│       ├── quest_sync_manager.gd             # Batch evaluasi SynchronizeNode via call_deferred
│       ├── quest_scope_manager.gd            # Manajemen StartScope / EndScope / CancelScope
│       └── presentation_manager.gd           # Antrean popup UI berbasis PresentationRegistry
├── nodes/                              # 31 tipe node grafis (Resource + Executor + Editor)
│   ├── base/                           # GraphNodeResource, NodeExecutor, NodePropertyEditorBase
│   ├── common/                         # 4 node: Start, End, Backdrop, Comment
│   ├── action/                         # 5 node: Event, GiveTakeItem, PlayCutscene, Task, ShowUIMessage
│   ├── flow/                           # 12 node: Anchor, AllComplete, AnyComplete, Branch, EventListener, Jump, Parallel, Random, Synchronize, Switch, Timer, Wait
│   └── logic/                          # 10 node: CancelScope, EndScope, Objective, QuestContext, Quest, ResetProgress, SetVariable, StartScope, SubGraph, Text
├── editor/                             # UI Editor GraphEdit, Undo/Redo Commands, Validator, Debugger, I/O (.quest), TranslationParser, Runtime UI contoh
└── examples/                           # Contoh questline, daily_pool, dan item_registry (JANGAN dipakai di produksi)
```

### 1.2 Katalog Lengkap 31 Node Grafis (`NodeTypeRegistry.DEFINITIONS`)

Seluruh node terdaftar secara statis memakai `preload()` di `editor/node_type_registry.gd` (aman untuk binary export Android/PC):

| Kategori | Jumlah | Daftar Node (`*NodeResource`) | Port & Fungsi Utama |
| :--- | :---: | :--- | :--- |
| **Common** | 4 | `Start`, `End`, `Backdrop`, `Comment` | Titik masuk/akhir graf (saat `End` dicapai, instance dibersihkan atau dipertahankan jika punya `quest_id`/status), serta anotasi visual editor (`Backdrop`/`Comment` tanpa executor). |
| **Action** | 5 | `Task`, `GiveTakeItem`, `Event`, `ShowUIMessage`, `PlayCutscene` | • `Task`: kontainer array `ObjectiveResource` (`MANUAL`, `ITEM_COLLECT`, `LOCATION_ENTER`, `INTERACT`, `KILL`, dukung `track_progress_since_activation`, `complete_on_delivery`, `is_optional`, `is_hidden`).<br>• `GiveTakeItem`: `GIVE`, `TAKE`, `REWARD_FROM_QUEST`, `ITEMS_FROM_OBJECTIVE` + *partial deposit* (port `Success` / `Partial` / `Failure`).<br>• `Event`: memancarkan `QuestWeaverGlobal.quest_event_fired(event_name, payload)` (`STRING`/`INT`/`FLOAT`/`BOOL`).<br>• `ShowUIMessage`: antre popup via `PresentationManager`.<br>• `PlayCutscene`: jalankan `AnimationPlayer` via root `NodePath` (port `On Start` / `On Finish`) + opsional `lock_interaction`. |
| **Flow** | 12 | `Branch`, `Switch`, `Parallel`, `Synchronize`, `AllComplete`, `AnyComplete`, `EventListener`, `Wait`, `Timer`, `Random`, `Jump`, `Anchor` | • `Branch`: evaluasi `AND`/`OR`/`NAND`/`NOR` atas 9 tipe `ConditionResource` (`BOOL`, `CHANCE`, `CHECK_ITEM`, `CHECK_QUEST_STATUS`, `CHECK_VARIABLE`, `CHECK_SYNCHRONIZER`, `CHECK_OBJECTIVE_REQUIREMENT`, `CHECK_OBJECTIVE_STATUS`, `COMPOUND`) → port `True`/`False`.<br>• `Switch`: cabang multi-arah berbasis nilai variabel (`cases[]` + `Default`).<br>• `Parallel` + `Synchronize` / `AllComplete` / `AnyComplete`: jalur paralel & sinkronisasi.<br>• `EventListener`: menunggu event global dengan `simple_conditions` (`==, !=, >, <, >=, <=, HAS`) atau `payload_condition`, dukung `keep_listening` (loop) dan port `In`/`Cancel` → `On Event`/`On Cancel`.<br>• `Wait`/`Timer`: jeda/batas waktu persisten; `Random`: bobot acak; `Jump`/`Anchor`: lompatan rapi dalam satu graf. |
| **Logic** | 10 | `QuestContext`, `Quest`, `Objective`, `SetVariable`, `Text`, `SubGraph`, `StartScope`, `EndScope`, `CancelScope`, `ResetProgress` | • `QuestContext`: identitas utama quest (`MAIN`/`SIDE`, `quest_id`, `quest_title`, `quest_description`, `log_on_start`, `rewards[]` dengan opsional `linked_objective_id`). **Catatan penting:** satu berkas `.quest` hanya memetakan *satu* `QuestContextNode` pertama.<br>• `Quest` (*Set Quest Node*): `START`, `COMPLETE`, `FAIL`, `MARK_AVAILABLE`, `MOVE_TO_CUSTOM_POOL`.<br>• `Objective` (*Set Objective Node*): `COMPLETE`, `FAIL`, `RESET` untuk objektif manual.<br>• `SetVariable`: `SET`, `ADD`, `SUBTRACT`, `MULTIPLY`, `DIVIDE`, `TOGGLE` pada `QWGameState` (mendukung interpolasi `$var`).<br>• `Text`: `ADD_TO_QUEST_LOG` (menambah array `_logs`) atau `SET_QUEST_DESCRIPTION` (menimpa `_description_override`).<br>• `SubGraph`: memanggil graf anak dengan `_call_stack`.<br>• `StartScope`/`EndScope`/`CancelScope`: membatalkan cabang aktif secara bersih saat pemain memilih rute lain.<br>• `ResetProgress`: mengulang progres node/quest. |

### 1.3 Mekanisme Runtime: `QuestGraphResource`, `QuestController`, Adapter, & Serialisasi

1. **Pemisahan Blueprint Statis vs Instance Runtime:**
   - `QuestGraphResource` (berkas `.quest`) menyimpan struktur statis (`nodes: Dictionary`, `connections: Array[Dictionary]`).
   - Format simpan editor (`QWFormat.QuestGraphFormatSaver`) memakai **`FileAccess.store_var(data_to_save, true)`** (format biner Godot Variant), lalu `QuestWeaverImportPlugin` mengonversinya menjadi `.tres` di `.godot/imported/` saat impor.
   - Saat game berjalan, `QuestController` memuat definisi sekali dan membuat `QuestInstance` per quest yang ditempatkan ke salah satu dari 5 pool bawaan (`QuestPoolRegistry`: `UNAVAILABLE`, `AVAILABLE`, `ACTIVE`, `COMPLETED`, `FAILED`) atau *custom pool*.
2. **Sistem Adapter (2 Kontrak Abstrak):**
   - `QuestInventoryAdapterBase` (`RefCounted`, `@tool`): mengabstraksikan `count_item`, `check_item`, `give_item`, `take_item`, dan sinyal `inventory_updated`. `QuestController._initialize_inventory_adapter()` memuat skrip dari `QuestWeaverSettings.inventory_adapter_script`, memanggil `initialize()`, dan menyambungkan `inventory_updated -> _check_item_collect_objectives`.
   - `QuestKillAdapterBase` (`RefCounted`, `@tool`): mengabstraksikan `count_kill` dan sinyal `kills_updated`. Jika tidak dipasang, `QuestController` otomatis jatuh balik ke mode *event-based* via `QuestWeaverGlobal.enemy_was_killed`.
3. **Serialisasi & Persistensi (`QuestStatePersistenceManager` v1.5):**
   - Panggilan tunggal `QuestWeaverGlobal.get_quest_save_data() -> Dictionary` mengembalikan paket lengkap:
     ```json
     {
       "version": "1.5",
       "instances": [ { "file_id": "...", "quest_id": "...", "status": 2, "variables": {}, "active_node_ids": {}, "node_states": {}, "objective_states": {} } ],
       "pool_state": { "active": ["karung_tak_bernomor"], "completed": [] },
       "variables": { "ktb_choice": "opsi_a" },
       "quest_states": { "karung_tak_bernomor": 2 },
       "kill_counts": {}
     }
     ```
   - Saat `load_quest_data(dict)` dipanggil: `QuestStatePersistenceManager.load_state()` memvalidasi apakah berkas `.quest` dan ID node masih ada (*update protection* — node yang dihapus di patch baru dibersihkan otomatis tanpa crash), mengembalikan instance ke pool masing-masing, lalu me-restore `TimerManager` dan `EventManager`/`TaskNodeExecutor` listeners.
4. **Integrasi Dialog & Cutscene Bawaan Quest Weaver:**
   - Quest Weaver **sengaja tidak menyertakan sistem dialog bercabang**. `ShowUIMessageNode` hanya untuk banner/toast singkat lewat `PresentationManager`, sementara `PlayCutsceneNode` hanya memutar `AnimationPlayer` di scene tree aktif lewat `NodePath` absolut dari `root` (rapuh jika dipakai lintas perpindahan peta `SceneService.ref.change_map()`).
   - Cara resmi dan paling kokoh menghubungkan dialog/cutscene adalah melalui pasangan **`EventNode` (keluar dari graf) ↔ `EventListenerNode` (masuk ke graf)** + `QuestWeaverGlobal.quest_event_fired`.

### 1.4 Daftar Autoload & `class_name` yang Dibutuhkan Bila Diaktifkan

- **3 Autoload yang otomatis ditambahkan `plugin.gd` (`_enable_plugin()`):**
  1. `QuestWeaverGlobal` → `res://addons/quest_weaver/core/quest_weaver_global.gd` *(tidak memiliki `class_name`)*
  2. `QuestWeaverServices` → `res://addons/quest_weaver/core/quest_weaver_services.gd` *(tidak memiliki `class_name`)*
  3. `QuestWeaverGameState` → `res://addons/quest_weaver/core/quest_weaver_game_state.gd` (`class_name QWGameState`)
- **1 Node Runtime Wajib di Scene Tree (tidak otomatis oleh plugin):**
  - `QuestController` (`res://addons/quest_weaver/core/quest_controller.gd`, `class_name QuestController`) — **wajib** dipasang sebagai anak node persisten (di `LuminaQuestBridge` autoload atau `MainRoot`), agar `_ready()`-nya mendaftar ke `QuestWeaverGlobal` dan `QuestWeaverServices`.
- **Audit `class_name` (dari `godot/.godot/global_script_class_cache.cfg`):**
  - Total kelas di `addons/quest_weaver/`: **104 `class_name`** (termasuk `QuestController`, `QuestGraphResource`, `QuestInstance`, `QuestRegistry`, `QuestWeaverSettings`, `QWGameState`, `QWEnums`, `QWConstants`, `ConditionResource`, `ObjectiveResource`, `QuestInventoryAdapterBase`, `QuestKillAdapterBase`, 31 node resource/executor/editor, 9 manager, dan 24 editor command).
  - **Hasil pemeriksaan konflik:** **0 tabrakan nama** dengan kelas proyek (`QuestDatabase`, `GameStateStore`, `SaveService`, `EventsBus`, `DialogueBox`, `DialogueData`, `JournalMenu`, `QuestOfferModal`, `StoryDatabase`, `StoryManager`) maupun addon lain (`DialogueManager`, `Beehave*`, `PhantomCamera*`, `GdUnit*`).

---

## 2. Perbandingan dengan Sistem Eksisting Legenda Lumina

### 2.1 Kondisi Aktual Sistem Game Saat Ini

Hasil pembacaan langsung kode proyek menunjukkan beberapa fakta penting yang harus dihormati:

1. **`QuestDatabase` (`godot/core/quest_database.gd`):**
   - Menyimpan **19 misi** statis (`Array[Dictionary]`: 5 misi utama/bos + 2 sampingan lama + 6 misi interaksi lingkungan/kota + 4 misi naratif menuju Bab 6 + 2 misi eksplorasi) serta **6 pencapaian** (`ACHIEVEMENTS`).
   - Evaluasi bersifat **stateless / deklaratif** lewat `quest_snapshot()` (`flags`, `visited_maps`, `learned_skills`, `kill_count`, `craft_count`, `fish_count`, `env_*`, `bandit_kills`) dengan 7 tipe kondisi (`flag_any`, `flag_all`, `flag_count`, `visited_any`, `visited_all`, `count`, `count_or_visited`).
   - Terhubung langsung ke: `quests_for_giver()` (ikon `!`/`?` NPC), `quests_for_board()` (Papan Pengumuman `board_village`, `board_city`, `board_market`, `board_dewan`), `active_quest_for()` (pelacak HUD kanan atas), `target_regions_for_quest()` (penanda Peta Benua), dan `quests_for_layer()` (Jurnal 3 Lapis).
2. **`GameStateStore` (`godot/autoload/game_state.gd`, singleton `GameStateStore.ref`):**
   - Sumber kebenaran tunggal untuk `story_stage` (0–18), `flags: Dictionary`, `accepted_quests: Array[StringName]`, `claimed_quests: Array[StringName]`, `inventory: Dictionary`, `owned_weapons` / `owned_armors` / `owned_charms`, `gold`, `exp`, `defeated_enemies: Dictionary`, `npc_bonds: Dictionary`, serta `economy_sim` & `transport_sim`.
   - Setiap mutasi penting memancarkan `EventsBus.ref.quest_updated`, `inventory_changed`, `player_stats_changed`, atau `notification_requested`.
3. **`SaveService` (`godot/autoload/save_manager.gd`, singleton `SaveService.ref`):**
   - **Penting:** Versi save aktual saat ini sudah **`SAVE_VERSION = 5`** (bukan v4; migrasi `_migrate_4_to_5` menambahkan `appearance`).
   - Menyimpan JSON ke `user://saves/slot_1..3.json` secara atomik (`.tmp` → rename, dengan cadangan `.bak` yang hanya ditimpa bila berkas lama valid) dan auto-save pada sinyal `EventsBus.ref.map_changed`.
4. **`DialogueBox` (`godot/systems/dialogue/dialogue_box.gd`) + `DialogueManager` (`project.godot` autoload):**
   - `DialogueManager` **sudah aktif** di proyek beserta **73 berkas `.dialogue`** di `godot/data/dialogues/dm/` (termasuk `prapti_greet.dialogue`, `prawira_greet.dialogue`, `dewan_widya_greet.dialogue`, `wali_nirmala_greet.dialogue`, `jati_greet.dialogue`, `lestari_greet.dialogue`, `pangeran_cakra_greet.dialogue`).
   - `DialogueBox` sudah mendukung pilihan bercabang (`_show_choices`, fokus keyboard/gamepad/sentuh, `DialogueData.dm_resource` + `dm_title` + `tail_keys`) dan memancarkan `EventsBus.ref.dialogue_finished(id)` saat dialog ditutup.
5. **`JournalMenu` (`godot/ui/journal_menu.gd`):**
   - Tab `quests` menggunakan desain **Jurnal 3 Lapis** (`_build_quests_three_layer_tab`) dengan 4 filter (`all`, `non_boss`, `bounty`, `mystery`), Lapis 1 (Fokus Cerita + 1 Misi Prioritas), Lapis 2 (Misi Non-Bos), Lapis 3 (Buruan & Misteri), plus kartu `GrimoireCard` ber-padding integer ketat untuk resolusi `480×270`.

### 2.2 Matrix Perbandingan: Kapan Pakai `QuestDatabase` vs `Quest Weaver`

| Dimensi Evaluasi | `QuestDatabase` (Eksisting) | `Quest Weaver v1.5.0` | Rekomendasi Legenda Lumina |
| :--- | :--- | :--- | :--- |
| **Model Alur** | Deklaratif 1-tahap (*accept → syarat terpenuhi → claim*) | Graf berarah multi-tahap (*FSM / DAG + Scope + SubGraph + Parallel*) | `QuestDatabase` untuk misi sederhana; **Quest Weaver** untuk alur >2 tahap atau bercabang. |
| **Percabangan Pilihan & Konsekuensi** | Tidak ada konsep rute eksklusif atau `FAILED` per cabang; hanya cek flag datar | Native via `SwitchNode`, `BranchNode`, `CancelScopeNode`, `SetVariableNode` | **Wajib Quest Weaver** untuk dilema politik abu-abu (Opsi A/B/C) yang saling membatalkan cabang lain. |
| **Objektif Berurutan & Dinamis** | Semua syarat dicek sekaligus; deskripsi statis | `TaskNode` berurutan, `TextNode` menambah entri log kronologis (`_logs`) & menimpa deskripsi aktif | **Quest Weaver** untuk misi investigasi/diplomasi di mana tujuan berubah sesuai temuan pemain. |
| **Klaim Otomatis vs Terpandu** | Mendukung penyelesaian organik sebelum bicara NPC (`ready` langsung) | Mendukung `track_progress_since_activation` & `complete_on_delivery` (penyerahan item bertahap) | Pertahankan `QuestDatabase` untuk bounty/forage organik; pakai **Quest Weaver** untuk penyerahan bukti/karung terukur. |
| **Beban Memori & CPU (Android)** | Nyaris 0 (konstanta `Array[Dictionary]`, cek O(N) untuk N=19) | Ringan (O(1) lookup via Registry & Pool), tapi menyimpan node/instance di memori | Batasi graf Quest Weaver aktif simultan (<15 quest paralel); lazy-load via `QuestRegistry`. |
| **Kompatibilitas UI & Save** | 100% terpasang di HUD, Peta, Papan Misi, Jurnal, Save v5 | Butuh adapter inventaris/kill & bridge ke `JournalMenu`/Save | Gunakan **`LuminaQuestBridge`** agar UI & Save tidak perlu tahu detail internal Quest Weaver. |
| **Cakupan Konten Ideal** | 19 misi Bab 1–4, bounty papan, tugas harian, 6 pencapaian | **Bab 5–7**, 3 Benang Merah Politik (*Pangan & Pajak*, *Rantai Kristal*, *Rahasia Segel*), & 15 quest Tokoh Pilar (`Karung Tak Bernomor`, `Nota di Balik Cap Kuningan`, `Selisih Tiga Peti`, dll.) | **Coexistence Hibrida** — nol migrasi paksa untuk 19 misi lama. |

---

## 3. Arsitektur Coexistence Non-Breaking

Prinsip kunci: **tidak ada satu pun dari 19 misi `QuestDatabase`, sinyal lama `EventsBus.ref`, ataupun struktur Save v5 yang dirusak.** Semua integrasi Quest Weaver berjalan melalui satu *Facade* proyek bernama **`LuminaQuestBridge`**.

```mermaid
flowchart LR
  subgraph GAME["Sistem Eksisting Legenda Lumina (Utuh)"]
    GS["GameStateStore.ref\n(flags, inventory, gold, exp, bonds)"]
    EV["EventsBus.ref\n(quest_updated, enemy_defeated, map_changed)"]
    SV["SaveService.ref\n(JSON Save v5 + slot.bak)"]
    DM["DialogueManager + DialogueBox\n(73+ berkas .dialogue)"]
    QDB["QuestDatabase\n(19 misi linier + 6 ach)"]
    UI["JournalMenu & HudOverlay\n(Jurnal 3 Lapis + Tracker)"]
  end

  subgraph BRIDGE["Lapisan Jembatan (Baru, 100% Typed)"]
    LQB["LuminaQuestBridge\n(Autoload tunggal baru)"]
    INV["LuminaQuestInventoryAdapter\n(QuestInventoryAdapterBase)"]
    KILL["LuminaQuestKillAdapter\n(QuestKillAdapterBase)"]
  end

  subgraph QW["Quest Weaver v1.5.0 (Addon)"]
    QWG["QuestWeaverGlobal"]
    QWS["QuestWeaverServices"]
    QWGS["QWGameState"]
    QWC["QuestController\n(Child dari LuminaQuestBridge)"]
    QRES[".quest Graphs\n(Bab 5+ & 3 Benang Merah)"]
  end

  QDB --> UI
  GS <--> LQB
  EV <--> LQB
  SV <-->|"state['quest_weaver'] opsional"| LQB
  DM <-->|"do / event"| LQB
  LQB -->|"Unified Quest Cards"| UI

  LQB <--> QWG
  LQB --> QWC
  QWC <--> QWS
  QWC <--> QWGS
  QWC --> QRES
  QWC --> INV
  QWC --> KILL
  INV <--> GS
  KILL <--> GS
```

### 3.1 Kontrak Non-Breaking per Subsistem

1. **Save v5 (Kompatibel Mundur & Maju 100%):**
   - Di `GameStateStore.to_dict()`, tambahkan 1 kunci opsional:
     ```gdscript
     "quest_weaver": LuminaQuestBridge.ref.export_save_dict() if LuminaQuestBridge.ref != null else {},
     ```
   - Di `GameStateStore.from_dict(d)`, baca dengan fallback aman:
     ```gdscript
     var qw_raw: Variant = d.get("quest_weaver", {})
     if LuminaQuestBridge.ref != null:
         LuminaQuestBridge.ref.import_save_dict(qw_raw as Dictionary if qw_raw is Dictionary else {})
     ```
   - **Dampaknya:** Save lama (v1–v5 tanpa kunci `"quest_weaver"`) tetap termuat mulus (`{}` → semua quest Weaver mulai di status awal tanpa error), dan tidak memaksa reset slot pemain. Bila ingin eksplisit, `SAVE_VERSION` boleh tetap `5` (karena field bersifat aditif) atau dinaikkan ke `6` dengan `_migrate_5_to_6` menyisipkan `"quest_weaver": {}`.
   - **Catatan Penting `StringName` vs JSON:** `SaveService` memakai `JSON.stringify()`. Semua nilai `file_id`, `quest_id`, dan key `objective_states` di `QuestInstance.load_save_data()` serta `QWGameState.load_from_data()` **sudah** melakukan konversi `String` → `StringName`. Namun `QuestInstance.variables` dan `QWGameState.variables` sebaiknya hanya menyimpan tipe JSON-primitif (`String`, `int`, `float`, `bool`, `Array`, `Dictionary`) — jangan simpan `Vector2` atau `Object` di variabel graf.
2. **Sinkronisasi `GameStateStore.ref.flags` ↔ `QWGameState.variables` (Single Source of Truth):**
   - **Aturan emas:** **`GameStateStore.ref.flags` adalah sumber kebenaran utama untuk dunia** (karena dibaca oleh `StoryDatabase`, `NpcActor`, `BenuaWorld`, `WorldEconomySim`, dan `.dialogue`).
   - Saat graf Quest Weaver mengeksekusi `EventNode` dengan `event_name = &"lumina_set_flag"` (atau `SetVariableNode` untuk variabel berawalan `flag_`), `LuminaQuestBridge` menyalinnya ke `GameStateStore.ref.set_flag(...)`.
   - Sebaliknya, setiap `GameStateStore.ref.set_flag()` / `EventsBus.ref.quest_updated` memicu sinkronisasi variabel kunci (`story_stage`, `ktb_*`, `bond_*`) ke `QWGameState` secara ringan (hanya key ber-prefix whitelist `qw_`/`ktb_`/`bm1_`/`bm2_`/`bm3_` + `story_stage`), menghindari *copy* ratusan flag lama tiap frame.
3. **Integrasi `JournalMenu` (Jurnal 3 Lapis) & `HudOverlay`:**
   - Tambahkan **1 helper statis/bridge** `LuminaQuestBridge.ref.get_journal_entries() -> Array[Dictionary]` yang mengembalikan format kartu seragam dengan `JournalMenu._add_card_row()`:
     - `id`, `title`, `description`, `status` (`"active"`, `"completed"`, `"failed"`, `"available"`), `category` (`&"political_branch"`), `objectives: Array[Dictionary]` (`desc`, `done`, `progress_text`), `log_entries: Array[String]` (kronologi pilihan dari `TextNode`), `target_regions: Array[StringName]` (dari `get_active_objective_markers()`), dan `branch_badge: String` (mis. `"Benang Merah 1 · Pangan & Pajak"`).
   - Di `JournalMenu._build_quests_three_layer_tab()`:
     - **Lapis 1 (Langkah Terdekat):** Jika ada quest Quest Weaver berstatus `ACTIVE` dengan tipe `MAIN`, tampilkan tepat di bawah kartu Fokus Cerita (sebelum fallback `QuestDatabase.active_quest_for()`).
     - **Lapis 2 (Misi Non-Bos & Cabang Benua):** Tampilkan bagian **"Kisah Bercabang & Politik Benua"** untuk quest Quest Weaver aktif/selesai (termasuk riwayat `log_entries` pilihan yang sudah diambil pemain), lalu diikuti daftar 14 misi Non-Bos `QuestDatabase` eksisting.
     - **Lapis 3 & Pencapaian:** Tetap tidak tersentuh.
   - Di `HudOverlay`: Saat `EventsBus.ref.quest_updated` terpancar, tracker kanan atas mengecek `LuminaQuestBridge.ref.get_primary_tracker_text()` terlebih dahulu bila ada quest bercabang yang sedang aktif & di-pin, dan otomatis jatuh balik ke `QuestDatabase.active_quest_for()` bila tidak ada.
4. **Penghubungan `EventsBus.ref` Tanpa Mengubah Kontrak Sinyal Lama:**
   - `LuminaQuestBridge` hanya **berlangganan** sinyal yang sudah ada di `EventsBus.ref` (`enemy_defeated`, `map_changed`, `inventory_changed`, `dialogue_finished`, `quest_updated`) dan meneruskannya ke `QuestWeaverGlobal` (`enemy_was_killed`, `entered_location`, `quest_event_fired`).
   - Saat Quest Weaver mengubah status quest/objektif (`quest_started`, `quest_completed`, `quest_failed`, `quest_data_changed`), `LuminaQuestBridge` memancarkan `EventsBus.ref.quest_updated.emit()` dan `EventsBus.ref.notification_requested.emit(...)` agar seluruh UI Legenda Lumina langsung segar secara otomatis.

---

## 4. Desain Adapter Konkret Godot 4.7.2

Seluruh skrip baru di bawah ini mengikuti aturan wajib proyek: **100% static typing**, referensi autoload lewat `*.ref`, **tanpa `print(` mentah**, serta aman dijalankan pada mode `--headless` (`AudioServer.get_driver_name() == "Dummy"`).

### 4.1 `LuminaQuestInventoryAdapter`

**Lokasi file rencana:** `godot/systems/quest/lumina_quest_inventory_adapter.gd`  
**Didaftarkan di:** `quest_weaver_settings.tres` → `inventory_adapter_script`

**Keunggulan desain:** Selain item reguler di `GameStateStore.ref.inventory` (`wheat_sack`, `potion`, `bread_mila`, `shard`, dll.), adapter ini juga mendukung **mata uang virtual khusus** `&"gold"` dan `&"exp"` serta senjata/zirah/jimat (`ItemDatabase` & `CharmDatabase`), sehingga node `GiveTakeItem (Action.REWARD_FROM_QUEST)` dan `QuestContext.rewards` dapat langsung memberi emas, EXP, dan item sekaligus tanpa node tambahan!

```gdscript
@tool
class_name LuminaQuestInventoryAdapter
extends QuestInventoryAdapterBase
## Menghubungkan Quest Weaver (Give/Take/Check Item & Rewards) langsung ke GameStateStore.ref.

var _connected: bool = false


func initialize() -> void:
	if Engine.is_editor_hint():
		return
	if EventsBus.ref != null and not EventsBus.ref.inventory_changed.is_connected(_on_lumina_inventory_changed):
		EventsBus.ref.inventory_changed.connect(_on_lumina_inventory_changed)
		_connected = true


func _on_lumina_inventory_changed() -> void:
	inventory_updated.emit()


func count_item(item_id: StringName) -> int:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or item_id == &"":
		return 0
	if item_id == &"gold":
		return gs.gold
	if ItemDatabase.has_weapon(item_id):
		return 1 if gs.owned_weapons.has(item_id) else 0
	if ItemDatabase.has_armor(item_id):
		return 1 if gs.owned_armors.has(item_id) else 0
	if CharmDatabase.has_charm(item_id):
		return 1 if gs.owned_charms.has(item_id) else 0
	return gs.get_item_count(item_id)


func check_item(item_id: StringName, amount: int) -> bool:
	return count_item(item_id) >= maxi(1, amount)


func give_item(item_id: StringName, amount: int) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or item_id == &"" or amount <= 0:
		return
	if item_id == &"gold":
		gs.grant_rewards(0, amount)
		return
	if item_id == &"exp":
		gs.grant_rewards(amount, 0)
		return
	gs.add_item(item_id, amount)


func take_item(item_id: StringName, amount: int) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or item_id == &"" or amount <= 0:
		return false
	if item_id == &"gold":
		if gs.gold < amount:
			return false
		gs.gold -= amount
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
		return true
	return gs.remove_item(item_id, amount)
```

### 4.2 `LuminaQuestKillAdapter`

**Lokasi file rencana:** `godot/systems/quest/lumina_quest_kill_adapter.gd`  
**Didaftarkan di:** `quest_weaver_settings.tres` → `kill_adapter_script`

Membaca statistik `GameStateStore.ref.get_enemy_kills(enemy_id)` sehingga objektif `KILL` dengan `track_progress_since_activation = true` maupun `false` sinkron 100% dengan Bestiarium dan `defeated_enemies` di Save v5.

```gdscript
@tool
class_name LuminaQuestKillAdapter
extends QuestKillAdapterBase
## Menghubungkan objektif KILL Quest Weaver ke GameStateStore.ref.defeated_enemies.


func initialize() -> void:
	if Engine.is_editor_hint():
		return
	if EventsBus.ref != null and not EventsBus.ref.enemy_defeated.is_connected(_on_enemy_defeated):
		EventsBus.ref.enemy_defeated.connect(_on_enemy_defeated)


func _on_enemy_defeated(_enemy_id: StringName, _exp_gain: int, _gold_gain: int) -> void:
	kills_updated.emit()


func count_kill(enemy_id: StringName) -> int:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or enemy_id == &"":
		return 0
	return gs.get_enemy_kills(enemy_id)
```

### 4.3 `LuminaQuestBridge` (Koordinator, Pemetaan Sinyal, & Jembatan `.dialogue`)

**Lokasi file rencana:** `godot/autoload/lumina_quest_bridge.gd` (Autoload `LuminaQuestBridge`, diakses via `LuminaQuestBridge.ref`)

| Sumber Sinyal / Aksi | Arah | Tujuan & Perilaku |
| :--- | :---: | :--- |
| `EventsBus.ref.map_changed(map_path, _spawn)` | Game → QW | Konversi `WorldLayout.id_from_path(map_path)` (mis. `&"desa_pertanian"`, `&"kpasar"`, `&"kbawah"`, `&"ibu_kota"`) → `QuestWeaverGlobal.entered_location.emit(region_id)` |
| `EventsBus.ref.enemy_defeated(enemy_id, ...)` | Game → QW | `LuminaQuestKillAdapter` emit `kills_updated` (dan fallback `QuestWeaverGlobal.enemy_was_killed.emit(enemy_id)` jika adapter null) |
| `EventsBus.ref.dialogue_finished(dlg_id)` | Game → QW | `QuestWeaverGlobal.quest_event_fired.emit(&"lumina_dialogue_finished", {"id": String(dlg_id)})` |
| `.dialogue`: `do LuminaQuestBridge.fire_story_event("ktb_choice_made", {"choice": "opsi_a"})` | DM → QW | Menyetel flag dunia bila perlu, lalu `QuestWeaverGlobal.quest_event_fired.emit(StringName(ev), payload)` |
| `NpcActor` / `Interactable` berinteraksi | Game → QW | Panggil `LuminaQuestBridge.ref.notify_interact(node_or_id)` → `interacted_with_object.emit(node)` + `quest_event_fired.emit(&"lumina_interact", {"target": id})` |
| `EventNode` (`&"lumina_set_flag"`) | QW → Game | Menulis `GameStateStore.ref.set_flag(StringName(payload["flag"]), payload.get("value", true))` |
| `EventNode` (`&"lumina_add_bond"`) | QW → Game | Memanggil `GameStateStore.ref.add_bond_points(StringName(payload["npc_id"]), int(payload["delta"]))` |
| `EventNode` (`&"lumina_economy_shift"`) | QW → Game | Mengubah flag tekanan/pasokan agar `WorldEconomySim` menyesuaikan harga regional & notifikasi |
| `EventNode` (`&"lumina_play_dialogue"`) | QW → DM/Box | Memuat `DialogueResource` via `ResourceLoader.load(path)` → membungkus ke `DialogueData` → `EventsBus.ref.dialogue_requested.emit(data)` |
| `QuestController.quest_started/completed/failed/data_changed` | QW → UI | `EventsBus.ref.quest_updated.emit()` + toast `EventsBus.ref.notification_requested.emit(...)` + SFX aman non-headless |

```gdscript
class_name LuminaQuestBridge
extends Node
## Jembatan coexistence non-breaking antara sistem Legenda Lumina dan Quest Weaver v1.5.0.

static var ref: LuminaQuestBridge = null

const SYNCED_VAR_PREFIXES: PackedStringArray = PackedStringArray([
	"ktb_", "bm1_", "bm2_", "bm3_", "qw_",
])

var _controller: QuestController = null
var _qw_global: Node = null
var _qw_enabled: bool = false


func _enter_tree() -> void:
	ref = self


func _ready() -> void:
	_qw_global = get_tree().root.get_node_or_null(^"QuestWeaverGlobal")
	if _qw_global == null:
		# Plugin Quest Weaver belum aktif — mode standby 0-overhead tanpa crash.
		return
	_qw_enabled = true
	_controller = QuestController.new()
	_controller.name = "QuestController"
	add_child(_controller)

	_connect_game_signals()
	_connect_qw_signals()
	sync_core_vars_to_qw()


func is_available() -> bool:
	return _qw_enabled and is_instance_valid(_controller) and is_instance_valid(_qw_global)


func _connect_game_signals() -> void:
	if EventsBus.ref == null:
		return
	if not EventsBus.ref.map_changed.is_connected(_on_map_changed):
		EventsBus.ref.map_changed.connect(_on_map_changed)
	if not EventsBus.ref.dialogue_finished.is_connected(_on_dialogue_finished):
		EventsBus.ref.dialogue_finished.connect(_on_dialogue_finished)
	if not EventsBus.ref.quest_updated.is_connected(sync_core_vars_to_qw):
		EventsBus.ref.quest_updated.connect(sync_core_vars_to_qw)


func _connect_qw_signals() -> void:
	if not is_available():
		return
	if not _qw_global.is_connected(&"quest_event_fired", _on_qw_event_fired):
		_qw_global.connect(&"quest_event_fired", _on_qw_event_fired)
	if not _controller.quest_started.is_connected(_on_qw_quest_started):
		_controller.quest_started.connect(_on_qw_quest_started)
	if not _controller.quest_completed.is_connected(_on_qw_quest_completed):
		_controller.quest_completed.connect(_on_qw_quest_completed)
	if not _controller.quest_failed.is_connected(_on_qw_quest_failed):
		_controller.quest_failed.connect(_on_qw_quest_failed)
	if not _controller.quest_data_changed.is_connected(_on_qw_data_changed):
		_controller.quest_data_changed.connect(_on_qw_data_changed)


# --- API untuk .dialogue (DialogueManager) & NPC ---

func start_quest(quest_id: StringName) -> void:
	if is_available():
		sync_core_vars_to_qw()
		_qw_global.call(&"start_quest_id", quest_id)


func is_quest_active(quest_id: StringName) -> bool:
	return is_available() and bool(_qw_global.call(&"is_quest_active", quest_id))


func is_quest_completed(quest_id: StringName) -> bool:
	return is_available() and bool(_qw_global.call(&"is_quest_completed", quest_id))


func fire_story_event(event_name: String, payload: Dictionary = {}) -> void:
	if not is_available() or event_name.is_empty():
		return
	sync_core_vars_to_qw()
	_qw_global.emit_signal(&"quest_event_fired", StringName(event_name), payload)


func notify_interact(target_node: Node, target_id: StringName = &"") -> void:
	if not is_available():
		return
	if is_instance_valid(target_node):
		_qw_global.emit_signal(&"interacted_with_object", target_node)
	if target_id != &"":
		_qw_global.emit_signal(&"quest_event_fired", &"lumina_interact", {"target": String(target_id)})


# --- Sinkronisasi Variabel & Event ---

func sync_core_vars_to_qw() -> void:
	if not is_available() or GameStateStore.ref == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	_qw_global.call(&"set_variable", &"story_stage", gs.story_stage)
	_qw_global.call(&"set_variable", &"world_day", gs.world_day)
	for k: Variant in gs.flags.keys():
		var ks: String = str(k)
		for pref: String in SYNCED_VAR_PREFIXES:
			if ks.begins_with(pref):
				_qw_global.call(&"set_variable", StringName(ks), gs.flags[k])
				break


func _on_map_changed(map_path: String, _spawn_id: StringName) -> void:
	if not is_available():
		return
	var rid: StringName = WorldLayout.id_from_path(map_path)
	if rid != &"":
		_qw_global.emit_signal(&"entered_location", rid)


func _on_dialogue_finished(dlg_id: StringName) -> void:
	if is_available() and dlg_id != &"":
		_qw_global.emit_signal(&"quest_event_fired", &"lumina_dialogue_finished", {"id": String(dlg_id)})


func _on_qw_event_fired(event_name: StringName, payload: Dictionary) -> void:
	var gs: GameStateStore = GameStateStore.ref
	match event_name:
		&"lumina_set_flag":
			if gs != null and payload.has("flag"):
				gs.set_flag(StringName(str(payload["flag"])), payload.get("value", true))
		&"lumina_add_bond":
			if gs != null and payload.has("npc_id"):
				gs.add_bond_points(StringName(str(payload["npc_id"])), int(payload.get("delta", 5)))
		&"lumina_notify":
			if EventsBus.ref != null and payload.has("text"):
				EventsBus.ref.notification_requested.emit(str(payload["text"]))
		&"lumina_play_dialogue":
			_trigger_dm_dialogue(payload)


func _trigger_dm_dialogue(payload: Dictionary) -> void:
	var path: String = str(payload.get("dialogue_path", ""))
	if path.is_empty() or not ResourceLoader.exists(path) or EventsBus.ref == null:
		return
	var res: Resource = ResourceLoader.load(path)
	if res == null:
		return
	var d: DialogueData = DialogueData.new()
	d.id = StringName(str(payload.get("dialogue_id", "qw_dlg")))
	d.speaker_key = str(payload.get("speaker_key", ""))
	d.dm_resource = res
	d.dm_title = str(payload.get("title", "start"))
	EventsBus.ref.dialogue_requested.emit(d)


# --- Sinyal Balik ke UI & Audio ---

func _on_qw_quest_started(quest_id: StringName) -> void:
	var qd: Dictionary = _controller.get_quest_data_manager().get_quest_data(quest_id)
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Misi Baru: %s" % str(qd.get("title", String(quest_id))))


func _on_qw_quest_completed(quest_id: StringName) -> void:
	var qd: Dictionary = _controller.get_quest_data_manager().get_quest_data(quest_id)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()
		EventsBus.ref.notification_requested.emit("Misi Selesai: %s" % str(qd.get("title", String(quest_id))))


func _on_qw_quest_failed(quest_id: StringName) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()


func _on_qw_data_changed(_quest_id: StringName) -> void:
	if EventsBus.ref != null:
		EventsBus.ref.quest_updated.emit()


# --- Persistensi & Query Jurnal ---

func export_save_dict() -> Dictionary:
	if not is_available():
		return {}
	return _qw_global.call(&"get_quest_save_data") as Dictionary


func import_save_dict(data: Dictionary) -> void:
	if not is_available():
		return
	if data.is_empty():
		_controller.reset_all_graphs_and_quests()
		sync_core_vars_to_qw()
		return
	_qw_global.call(&"load_quest_data", data)
	sync_core_vars_to_qw()


func get_journal_entries() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not is_available():
		return out
	var dm: QuestDataManager = _controller.get_quest_data_manager()
	var om: QuestObjectiveManager = _controller.get_objective_manager()
	for qd: Dictionary in dm.get_all_managed_quests_data():
		var st: int = int(qd.get("status", QWEnums.QuestState.UNAVAILABLE))
		if st == QWEnums.QuestState.UNAVAILABLE:
			continue
		var qid: StringName = qd.get("id", &"") as StringName
		var objs: Array[Dictionary] = []
		for o: ObjectiveResource in om.get_active_objectives_for_quest(qid):
			if o.is_hidden:
				continue
			objs.append({
				"id": o.id,
				"description": o.description,
				"optional": o.is_optional,
				"progress": int(o.current_progress) if (o.current_progress is int) else 0,
			})
		out.append({
			"id": qid,
			"title": str(qd.get("title", String(qid))),
			"description": str(qd.get("description", "")),
			"status": st,
			"is_main": int(qd.get("quest_type", 1)) == QuestContextNodeResource.QuestType.MAIN,
			"log_entries": qd.get("log_entries", []) as Array,
			"objectives": objs,
		})
	return out
```

---

## 5. Blueprint Purwarupa Misi Bercabang Pertama: *"Karung Tak Bernomor"*

**Identitas Graf:**
- **Berkas `.quest`:** `res://data/quests/bm1_karung_tak_bernomor.quest`
- **Logical `quest_id`:** `&"bm1_karung_tak_bernomor"` (`QuestType.MAIN`)
- **Benang Merah:** Benang Merah 1 — **Pangan & Pajak** (`desa_pertanian` ↔ `meadow` ↔ `kpasar` / `kpermukiman` ↔ `kbawah` ↔ `ibu_kota`)
- **Prasyarat Aktif:** `story_stage >= 17` (Arka sudah menembus Kota Lumina / pasca Bab 4–5) dan Arka pernah menyapa Bu Prapti (`prapti_greet.dialogue`).
- **Tema Politik Abu-Abu:** Bu Prapti (*Kepala Lumbung Barat*, `desa_pertanian`) tertangkap memalsukan catatan timbangan (*"susut hama"*) untuk menyisihkan 15% panen: sebagian untuk cadangan benih desa, sebagian diselundupkan malam hari ke Dapur Umum **Guru Lestari** & **Kang Jati** (`kbawah`). Di saat yang sama, **Saudagar Prawira** (`kpasar`) menahan stok di gudang demi kontrak kuota, **Wakil Dewan Widya** (`kpermukiman`) terhimpit kas kota, dan **Ratu Wali Nirmala** (`ibu_kota`) menjaga stabilitas benua. Tidak ada pilihan yang tanpa harga.

### 5.1 Diagram Alur Graf Quest Weaver (Node-demi-Node)

```mermaid
flowchart TD
  N00["N00: StartNode"] --> N01["N01: QuestContextNode\nid: bm1_karung_tak_bernomor\n'Karung Tak Bernomor'"]
  N01 --> N02["N02: BranchNode\nCHECK_VARIABLE story_stage >= 17"]
  N02 -->|False| N_END0["N_END0: EndNode"]
  N02 -->|True| N03["N03: TextNode (ADD_LOG)\n'Kabar sidak lumbung di Desa Pertanian'"]
  N03 --> N04["N04: TaskNode (Fase 1: Investigasi)\nobj_visit_pertanian (LOCATION_ENTER: desa_pertanian)\nobj_inspect_timbangan (MANUAL: buku timbangan & karung)"]
  N04 --> N05["N05: ParallelNode (3 Jalur Petunjuk)"]

  N05 -->|Port 0| N06A["N06A: TaskNode\nobj_hear_prapti (MANUAL: dengar Bu Prapti & Pak Joko)"]
  N05 -->|Port 1| N06B["N06B: TaskNode\nobj_check_gudang (MANUAL: cek nota gudang kpasar)"]
  N05 -->|Port 2| N06C["N06C: TaskNode (Opsional)\nobj_check_kbawah (MANUAL: cek stok Dapur Umum kbawah)"]

  N06A --> N07["N07: SynchronizeNode\nSyarat: RECEIVED_N_INPUTS >= 2\n(Port 0 wajib + Port 1/2)"]
  N06B --> N07
  N06C --> N07

  N07 --> N08["N08: TextNode (SET_DESC + ADD_LOG)\n'Tiga jalan terbuka sebelum sidak lumbung besok pagi'"]
  N08 --> N09["N09: EventNode\n'lumina_set_flag' -> ktb_ready_for_verdict = true"]
  N09 --> N10["N10: EventListenerNode\nevent: 'ktb_choice_selected'\n(Menunggu pilihan dari .dialogue)"]
  N10 --> N11["N11: SwitchNode\nvariable: 'ktb_branch_choice'"]

  N11 -->|"Case 'opsi_a'"| A1["N12A: StartScopeNode (scope_a)\nOPSI A: Bela Petani & Laporkan ke Ratu Wali"]
  N11 -->|"Case 'opsi_b'"| B1["N12B: StartScopeNode (scope_b)\nOPSI B: Negosiasi Prawira & Wakil Dewan Widya"]
  N11 -->|"Case 'opsi_c'"| C1["N12C: StartScopeNode (scope_c)\nOPSI C: Bongkar Jalur Pangan Gelap + Kota Bawah"]

  A1 --> A2["N13A: TaskNode\nobj_collect_bukti_tani (ITEM_COLLECT: wheat_sack x2, delivery)\nobj_report_nirmala (LOCATION_ENTER: ibu_kota + MANUAL)"]
  A2 --> A3["N14A: GiveTakeItemNode (TAKE + GIVE)\nSerahkan sampel + Hadiah 180G, 140 EXP, bread_mila x2"]
  A3 --> A4["N15A: EventNode + SetVariable\nktb_outcome = 'bela_petani_istana'\nflag: bm1_pajak_ditinjau_istana = true\nbond: prapti +20, nirmala +10, prawira -10"]
  A4 --> A5["N16A: EndScopeNode (scope_a)"]

  B1 --> B2["N13B: TaskNode\nobj_meet_prawira (MANUAL: negosiasi kpasar)\nobj_meet_widya (MANUAL: tekan cap kpermukiman)"]
  B2 --> B3["N14B: GiveTakeItemNode (GIVE)\nHadiah 210G, 130 EXP, hi_potion x1"]
  B3 --> B4["N15B: EventNode + SetVariable\nktb_outcome = 'negosiasi_serikat_dewan'\nflag: bm1_kuota_kompromi_aktif = true\nbond: widya +15, prawira +15, jati -10"]
  B4 --> B5["N16B: EndScopeNode (scope_b)"]

  C1 --> C2["N13C: TaskNode\nobj_escort_lorong (LOCATION_ENTER: kbawah)\nobj_expose_jalur (KILL: slaver x2 atau MANUAL bukti gudang)"]
  C2 --> C3["N14C: GiveTakeItemNode (GIVE)\nHadiah 160G, 160 EXP, herb x3, dew_moss_tonic x1"]
  C3 --> C4["N15C: EventNode + SetVariable\nktb_outcome = 'jalur_gelap_kota_bawah'\nflag: bm1_jalur_pangan_terbuka = true\nbond: jati +20, lestari +20, widya -10"]
  C4 --> C5["N16C: EndScopeNode (scope_c)"]

  A5 --> N17["N17: TextNode (ADD_LOG)\nRingkasan dampak politik Benua Lumina"]
  B5 --> N17
  C5 --> N17
  N17 --> N18["N18: QuestNode (Action: COMPLETE)\ntarget: bm1_karung_tak_bernomor"]
  N18 --> N19["N19: EndNode"]
```

### 5.2 Spesifikasi Detail Tiap Node, Flag Dunia, & Konsekuensi

| Node ID | Tipe Node Quest Weaver | Properti & Kondisi Exact | Flag Dunia / Variabel yang Ditulis |
| :--- | :--- | :--- | :--- |
| `N01` | `QuestContextNodeResource` | `quest_type = MAIN`, `quest_id = &"bm1_karung_tak_bernomor"`, `quest_title = "Karung Tak Bernomor"`, `log_on_start = "Bu Prapti di Desa Pertanian terancam sidak lumbung karena selisih timbangan gandum."` | — |
| `N02` | `BranchNodeResource` | `operator = AND`, `ConditionType.CHECK_VARIABLE`: `story_stage >= 17` | — |
| `N04` | `TaskNodeResource` | 1) `obj_visit_pertanian` (`LOCATION_ENTER`, `location_id = "desa_pertanian"`)<br>2) `obj_inspect_timbangan` (`MANUAL`, diselesaikan dari dialog `prapti_greet.dialogue` title `~ ktb_intro`) | `ktb_started = true` |
| `N05`–`N07` | `ParallelNode` + 3 `TaskNode` + `SynchronizeNode` | Mengumpulkan sudut pandang **minimal 2 pihak** sebelum memutuskan (`SynchronizeNode` pakai `CHECK_SYNCHRONIZER`: `RECEIVED_SPECIFIC_INPUT(0)` AND `RECEIVED_N_INPUTS(2)`): Bu Prapti (`desa_pertanian`), gudang Saudagar Prawira (`kpasar`), dan/atau Dapur Umum Kang Jati (`kbawah`). | `ktb_clue_prapti`, `ktb_clue_prawira`, `ktb_clue_kbawah` |
| `N10` | `EventListenerNodeResource` | `event_name = &"ktb_choice_selected"`, `use_simple_conditions = true`, `simple_conditions = [{"key": "choice", "op": HAS}]` | Menerima `choice` (`"opsi_a"` / `"opsi_b"` / `"opsi_c"`) |
| `N11` | `SwitchNodeResource` | `variable_name = &"ktb_branch_choice"`, 3 `SwitchCasePort`: `"opsi_a"`, `"opsi_b"`, `"opsi_c"` + `Default` | Rute eksklusif ke salah satu cabang |
| `N12A`–`N16A` | **Cabang Opsi A: Bela Petani & Laporkan ke Ratu Wali** | Pemain membawa bukti timbangan & 2 `wheat_sack` (`complete_on_delivery = true`) ke Ibu Kota Kerajaan (`ibu_kota`) untuk beraudiensi langsung dengan **Ratu Wali Nirmala** (didukung catatan lapangan **Pangeran Cakra**). | • `ktb_outcome = "bela_petani_istana"`<br>• `bm1_pajak_ditinjau_istana = true`<br>• **Plus:** Petani Desa Pertanian & Padang Angin bebas denda, benih 7 ladang aman, relasi `npc_prapti` & `npc_wali_nirmala` naik, Ratu Wali membuka akses audiensi lanjutan.<br>• **Harga Abu-Abu:** Penyelidikan Istana memperlambat distribusi gudang Serikat sementara → harga gandum di `kpasar` sempat naik +1 pita selama 3 hari, dan **Saudagar Prawira** lebih defensif di Benang Merah 2. |
| `N12B`–`N16B` | **Cabang Opsi B: Negosiasi dengan Saudagar Prawira & Wakil Dewan Widya** | Pemain menengahi kesepakatan tertulis di `kpasar` (**Saudagar Prawira**) lalu mengesahkan nota kuota kompromi di Balai Dewan `kpermukiman` (**Wakil Dewan Widya**): 70% stok dilepas ke pasar resmi, 15% dikunci untuk subsidi tepung Dewan, benih Bu Prapti tidak disita. | • `ktb_outcome = "negosiasi_serikat_dewan"`<br>• `bm1_kuota_kompromi_aktif = true`<br>• **Plus:** Harga pangan Kota Lumina & kas gaji Gerbang Kota (**Kapten Bratasena**) langsung stabil; tidak ada razia berdarah; upah emas terbesar (`210G`).<br>• **Harga Abu-Abu:** **Kang Jati** & faksi muda `kbawah` kecewa karena Serikat masih memegang hak timbang; izin "jalur cepat" Serikat tetap hidup (memperkuat posisi Prawira di Benang Merah 2). |
| `N12C`–`N16C` | **Cabang Opsi C: Bongkar Jalur Pangan Gelap Bersama Kota Bawah** | Pemain turun ke `kbawah` menemui **Kang Jati** & **Guru Lestari**, menghadang preman pengawal gudang gelap (`KILL: slaver x2` atau menyusup ambil buku ganda), lalu membongkar penimbunan di depan publik lorong & menyalurkan karung tak bernomor langsung ke Dapur Umum dan keluarga lapar. | • `ktb_outcome = "jalur_gelap_kota_bawah"`<br>• `bm1_jalur_pangan_terbuka = true`<br>• **Plus:** Dapur Umum Kota Bawah terselamatkan penuh, kerusuhan pembakaran gudang batal, **Kang Jati** & **Guru Lestari** membuka jaringan mata-mata jalanan untuk Bab 6 (bonus petunjuk gratis di *Selisih Tiga Peti*), hadiah EXP tertinggi (`160 EXP`).<br>• **Harga Abu-Abu:** Garnisun memperketat pemeriksaan gerbang (`kgate`), **Wakil Dewan Widya** kehilangan pinjaman darurat Serikat sementara, dan **Bu Prapti** harus menyembunyikan identitas pengirim gandumnya. |

### 5.3 Koneksi Konkret ke Berkas `.dialogue` (`DialogueManager`)

Tidak perlu membuat sistem dialog baru — cukup tambahkan **title cue khusus** (`~ ktb_*`) di berkas `.dialogue` yang sudah ada (atau satu berkas khusus `res://data/dialogues/dm/quest_karung_tak_bernomor.dialogue` agar 73 berkas `*_greet.dialogue` tetap bersih, lalu dipanggil dari `*_greet.dialogue` memakai `if GameState.story_stage >= 17`).

Contoh integrasi langsung di `godot/data/dialogues/dm/prapti_greet.dialogue` & `quest_karung_tak_bernomor.dialogue`:

```dialogue
# Cuplikan di res://data/dialogues/dm/prapti_greet.dialogue (penambahan cabang non-breaking)
- Soal selisih timbangan dan sidak lumbung besok... [if GameState.story_stage >= 17 and not GameState.get_flag("ktb_done", false) /]
	if not LuminaQuestBridge.is_quest_active("bm1_karung_tak_bernomor")
		Bu Prapti: Pelankan suaramu. Besok pagi juru ukur Dewan datang bersama pengawal Serikat untuk menghitung ulang karung di loteng.
		Bu Prapti: Kalau mereka menemukan karung tak bernomor itu, benih tujuh ladang bisa disita dan dapur Guru Lestari di Kota Bawah bakal kehabisan tepung. Kamu mau bantu mencarikan jalan keluar?
		- Aku akan menyelidiki dulu ke desa, pasar, dan Kota Bawah.
			do GameState.set_flag("ktb_started", true)
			do LuminaQuestBridge.start_quest("bm1_karung_tak_bernomor")
			do LuminaQuestBridge.fire_story_event("lumina_interact", {"target": "prapti_timbangan"})
			Bu Prapti: Terima kasih, Nak. Lihat sendiri bukunya di gudang pasar dan dengar juga suara orang Kota Bawah sebelum kamu memutuskan pihak mana yang paling masuk akal.
			=> END
		- Beri aku waktu berpikir dulu, Bu.
			=> END
	elif GameState.get_flag("ktb_ready_for_verdict", false) and GameState.get_flag("ktb_branch_choice", "") == ""
		Bu Prapti: Kamu sudah melihat catatan pasar dan keadaan orang bawah. Sidak mulai fajar besok. Jalan mana yang menurutmu harus kita ambil?
		- [Opsi A] Kita bela petani dan bawa bukti timbangan langsung ke Ratu Wali Nirmala di Ibu Kota.
			do GameState.set_flag("ktb_branch_choice", "opsi_a")
			do LuminaQuestBridge.fire_story_event("ktb_choice_selected", {"choice": "opsi_a"})
			Bu Prapti: Berani juga kamu mengetuk pintu Istana... Baik, bawa dua karung sampel dan salinan buku timbanganku ini ke hadapan Ratu Wali.
			=> END
		- [Opsi B] Aku akan menegosiasikan kuota kompromi dengan Saudagar Prawira dan Wakil Dewan Widya.
			do GameState.set_flag("ktb_branch_choice", "opsi_b")
			do LuminaQuestBridge.fire_story_event("ktb_choice_selected", {"choice": "opsi_b"})
			Bu Prapti: Huh, berunding dengan saudagar biasanya selalu ada ekornya. Tapi kalau itu menjaga benih ladang tetap utuh tanpa bentrok, cobalah bicara dengan Prawira dan Widya.
			=> END
		- [Opsi C] Kita bongkar jalur penimbunan pangan gelap bersama Kang Jati dan Kota Bawah.
			do GameState.set_flag("ktb_branch_choice", "opsi_c")
			do LuminaQuestBridge.fire_story_event("ktb_choice_selected", {"choice": "opsi_c"})
			Bu Prapti: Jalan paling berisiko... tapi memang orang lorong bawah yang paling cepat mati kelaparan kalau kita diam. Temui Kang Jati di Kota Bawah malam ini juga.
			=> END
```

Dan pada NPC tujuan masing-masing cabang (`wali_nirmala_greet.dialogue` untuk Opsi A, `prawira_greet.dialogue` + `dewan_widya_greet.dialogue` untuk Opsi B, `jati_greet.dialogue` untuk Opsi C), cukup tambahkan satu opsi bersyarat `[if GameState.get_flag("ktb_branch_choice", "") == "opsi_a" and LuminaQuestBridge.is_quest_active("bm1_karung_tak_bernomor") /]` yang memanggil `do LuminaQuestBridge.fire_story_event(...)` atau `QuestWeaverGlobal.complete_objective(...)`.

---

## 6. Daftar Risiko & Mitigasi

| # | Risiko Teknis / Desain | Dampak | Tingkat | Mitigasi Konkret |
| :---: | :--- | :--- | :---: | :--- |
| **1** | **Config contoh bawaan `quest_weaver_settings.tres` aktif saat plugin dinyalakan** | `auto_start_quests` masih memuat `examples/quests/main/questline.quest`, `daily_pool.gd`, dan `sample_item_registry.tres` — akan mengotori log & runtime game sungguhan. | **Tinggi** | Sebelum/bersamaan dengan mengaktifkan plugin di `project.godot`, kosongkan `auto_start_quests = []`, arahkan `quest_scan_folder = "res://data/quests"`, `quest_registry_path = "res://data/quests/lumina_quest_registry.tres"`, dan pasang `LuminaQuestInventoryAdapter` + `LuminaQuestKillAdapter`. |
| **2** | **Peringatan `untyped_declaration=1` di `project.godot`** | Banyak berkas di `addons/quest_weaver/` memakai `var x = ...` tanpa tipe eksplisit sehingga memunculkan ratusan warning saat `--check-only` atau impor. | **Sedang** | Jangan edit isi addon (agar mudah upgrade) dan pastikan semua skrip proyek (`lumina_quest_bridge.gd`, `lumina_quest_*_adapter.gd`) 100% typed. Untuk CI/audit, jalankan `--check-only` hanya pada direktori proyek (`res://autoload/`, `res://core/`, `res://systems/`, `res://ui/`), bukan `res://addons/`. |
| **3** | **Format biner `.quest` (`store_var`) tidak ramah Git diff & sensitif pada rename skrip** | Perubahan graf `.quest` menghasilkan diff biner di Git; pemindahan folder `addons/quest_weaver` akan memutus `@script_path` di dalam berkas `.quest`. | **Sedang** | Jangan pernah memindahkan path `res://addons/quest_weaver/`. Dokumentasikan struktur graf dalam bentuk ringkasan Markdown/Mermaid di `docs/` setiap kali graf `.quest` besar ditambah, dan pastikan `QuestWeaverImportPlugin` berjalan (`--headless --path godot --import --quit`) sebelum export Android/macOS agar `.godot/imported/*.tres` selalu ter-pack. |
| **4** | **`QWConstants._is_shutting_down` permanen + `QuestController._ready()` memakai `print()`** | Memanggil `QuestController.shutdown()` pada *soft reset* (mis. kembali ke Title Screen) mengunci `QWConstants.get_settings()` menjadi `null` selamanya; `print()` di baris 323 melanggar kebijakan log bersih jika tak terkendali. | **Tinggi** | Saat kembali ke Title Screen atau *New Game*, gunakan **`_controller.reset_all_graphs_and_quests()`** — **JANGAN** memanggil `shutdown()` kecuali saat aplikasi benar-benar keluar. Pastikan `QuestWeaverGameState` berada di atas `LuminaQuestBridge` pada urutan `[autoload]` agar `_ready()` tidak pernah menunggu `game_state_ready` (sehingga `print()` baris 323 tidak pernah tereksekusi). |
| **5** | **Performa & Memori Android + Headless** | `QuestController` mendaftarkan 6 `Performance.add_custom_monitor` di build debug dan menyimpan instance aktif di memori; `ShowUIMessageNode` mem-spawn scene `BaseUIPanel` yang tidak selaras gaya `480×270` & bisa mengganggu headless. | **Sedang** | Di produksi Android (release export), custom monitor otomatis nonaktif (`OS.is_debug_build() == false`). **Jangan pakai `ShowUIMessageNode` atau `PlayCutsceneNode` bawaan Quest Weaver** — gunakan `EventNode` (`lumina_notify`, `lumina_play_dialogue`) agar semua UI tetap memakai `HudOverlay` & `DialogueBox` bergaya Ivory `480×270` yang sudah teruji headless. |
| **6** | **Duplikasi State antara `QWGameState` dan `GameStateStore.ref`** | Jika flag diubah di dua tempat tanpa aturan, kondisi `.dialogue` (`GameState.get_flag`) dan `BranchNode` (`QWGameState.get_variable`) bisa tidak sinkron setelah Load Game. | **Tinggi** | Terapkan disiplin **Single Source of Truth**: semua kondisi dunia jangka panjang ditulis lewat `EventNode("lumina_set_flag")` ke `GameStateStore.ref.flags`, lalu `LuminaQuestBridge.sync_core_vars_to_qw()` menyalin satu arah (`GameStateStore` → `QWGameState`) setiap kali `quest_updated` atau `import_save_dict()` dijalankan. |
| **7** | **Potensi Konflik `class_name` di Masa Depan** | Saat ini **0 konflik** dari 104 kelas Quest Weaver, namun nama umum seperti `ConditionResource`, `ObjectiveResource`, `QuestNodeResource`, `QuestController`, `PresentationManager` sudah dipakai addon. | **Rendah** | Terapkan konvensi penamaan prefiks **`LuminaQuest*`** untuk semua kelas quest baru milik proyek (mis. `LuminaQuestBridge`, `LuminaQuestInventoryAdapter`, `LuminaQuestKillAdapter`, `LuminaQuestTracker`). |

---

## 7. Urutan Migrasi Bertahap (Roadmap Implementasi Aman)

Agar tidak pernah mematahkan build playable maupun Save v5 pemain, implementasi disarankan dalam **5 tahap terisolasi**:

| Tahap | Ruang Lingkup | Berkas yang Disentuh | Kriteria Lulus (Tanpa Live Window) |
| :---: | :--- | :--- | :--- |
| **Tahap 0: Sanitasi Konfigurasi** | Bersihkan `quest_weaver_settings.tres` dari referensi `examples/`; buat folder `godot/data/quests/` & `lumina_quest_registry.tres` kosong. | `godot/addons/quest_weaver/quest_weaver_settings.tres`, `godot/data/quests/` | Tidak ada referensi ke `examples/quests/` atau `daily_pool.gd`. |
| **Tahap 1: Adapter & Bridge Stand-By** | Tulis `LuminaQuestInventoryAdapter`, `LuminaQuestKillAdapter`, dan `LuminaQuestBridge` (mode aman bila plugin belum aktif). | `godot/systems/quest/lumina_quest_*_adapter.gd`, `godot/autoload/lumina_quest_bridge.gd` | `--headless --path godot --import --quit` + `--check-only` pada ketiga skrip lulus 0 error. |
| **Tahap 2: Aktivasi Plugin & Hook Save/UI** | Aktifkan `quest_weaver/plugin.cfg` di `project.godot` (urutan autoload: `QuestWeaverServices`, `QuestWeaverGlobal`, `QuestWeaverGameState` sebelum `LuminaQuestBridge`); tambahkan field opsional `"quest_weaver"` di `game_state.gd`; tambahkan blok kartu cabang di `journal_menu.gd`. | `godot/project.godot`, `godot/autoload/game_state.gd`, `godot/ui/journal_menu.gd` | Save v5 lama tetap termuat 100% utuh; 19 misi `QuestDatabase` & 6 pencapaian tidak berubah; `JournalMenu` 0 overlap di `480×270`. |
| **Tahap 3: Purwarupa Kanonik Pertama** | Bangun `bm1_karung_tak_bernomor.quest` di editor Quest Weaver sesuai Blueprint Bab 5 + kaitkan cue `.dialogue` pada `prapti_greet`, `prawira_greet`, `dewan_widya_greet`, `wali_nirmala_greet`, dan `jati_greet`. | `godot/data/quests/bm1_karung_tak_bernomor.quest`, 5 berkas `.dialogue` | Simulasi headless 3 jalur (Opsi A, B, C) menuntaskan graf hingga `COMPLETED`, menyimpan & memuat ulang save di tengah cabang tanpa hilang progres. |
| **Tahap 4: Ekspansi 3 Benang Merah (Bab 5–7)** | Replika pola purwarupa ke misi pilar berikutnya: *Nota di Balik Cap Kuningan* (Widya), *Selisih Tiga Peti* (Kinanti), *Tapal di Jalan Sunyi* (Mahesa), *Lentera di Ujung Dermaga Selatan* (Pandu), *Neraca Dua Tinta* (Dananjaya), dan *Tiga Segel Kertas* (Nirmala). | `godot/data/quests/bm{1,2,3}_*.quest`, berkas `.dialogue` terkait | Validator dock Quest Weaver 0 error pada seluruh `.quest`; reaktif lintas wilayah di `WorldEconomySim` & dialog akhir. |
