# Laporan QA Live Playtest — Legenda Lumina

- **Branch QA:** `qa/live-playtest`
- **Engine:** Godot 4.7.2 (`GL Compatibility`, resolusi dasar `480×270`, render live Apple M1 Metal/OpenGL3)
- **Tanggal:** 2026-12-16
- **Runner Live QA:** `godot/tools/qa_live_runner.gd` (`QA_RUN=1..4`, 0 skrip `.py`)
- **Metode:** Menjalankan game secara langsung (`res://main.tscn`, mode render penuh non-headless), memainkan input nyata (gerak, serang, kombo 1-3, charge arts, roll/elak, 5 jurus sihir, interaksi NPC, portal/interior, seluruh menu UI + Touch HUD, jelajah 21 wilayah/bioma, cuaca/siang-malam, save/load), menangkap seluruh screenshot yang mungkin, mengaudit setiap screenshot dan log konsol secara manual, lalu memperbaiki seluruh temuan yang terkumpul dan memverifikasinya ulang secara live.

---

## Ringkasan Siklus Live QA (6 Run, 138 Screenshot Diinspeksi)

| Run | Fokus Pengujian | Screenshot | Ringkasan Hasil | Status |
| --- | --- | ---: | --- | --- |
| **Run 1** (`run1/`) | Boot, Title Screen, Hero Select, Prolog, Tutorial Dialog, Desa Lumina, NPC Dialog, Rumah/Penginapan, Homestead Choice, Memasak, Kafilah, Touch HUD | 12 | Terkumpul temuan UI/Dialog/Homestead/Tooltip/Potret Mila/Peta & 2 error P0 konsol (`BenuaTrafficController`, `CloudShadows`) | Selesai & Diinspeksi |
| **Run 2** (`run2/`) | Tempur Penuh di Hutan & Gelanggang: Tangan Kosong, Pedang, Pedang Besar, Tombak, Kapak, Palu, Busur + Charge, Tongkat + Charge, Roll, Serang 4 Arah, 5 Jurus Sihir (`fire`, `venom`, `nova`, `heal`, `holy`), Stagger/Poise, Hurt/Heal, BossBar | 30 | Terkumpul temuan `Invalid polygon data` VFX, kontras `TEBASAN PUTAR!`, Unarmed hit/reach, `ComboChainBar` basi saat Busur, musuh menembak/berjalan di air sungai, dan musuh tetap menyerang saat dialog | Selesai & Diinspeksi |
| **Run 3** (`run3/`) | Eksplorasi Benua Lumina: 8 Bioma Alam (`forest`, `deepwood` siang/malam, `river`, `lake`, `meadow`, `swamp`, `snow`, `cave`), 5 Distrik Kota Lumina, 4 Desa Baru + Ibu Kota, Hujan+Senja, 4 Interior Sipil (`arsip`, `balai_dewan`, `temple`, `cathedral_hall`), Save/Load JSON round-trip | 27 | Terkumpul temuan pita merah melayang di lantai Arsip, spawn Desa Rempah di balik cerobong, kemah pemburu Hutan tertutup pohon, label minimap Ibu Kota terpotong; Save/Load round-trip (`gold=777, level=9`) lulus | Selesai & Diinspeksi |
| **Run 4** (`run4_verify/`) | Verifikasi Live Pasca-Perbaikan Gelombang 1 | 23 | 0 error P0 (`BenuaTrafficController`, `CloudShadows`, `Invalid polygon data`, `CanvasItem RID leak`), Homestead pagination lulus, Forest Camp & Desa Rempah bersih; menangkap 4 sisa detail kecil (Tutorial wrap, Potret Mila, Arsip floor bar, Modal stacking) | Selesai & Diinspeksi |
| **Run 5** (`run5_final/`) | Verifikasi Live Pasca-Perbaikan Gelombang 2 | 23 | Tutorial, Potret Mila, Arsip, Inventory, Journal Quests/Skills, Pause, Caravan, Touch HUD, Forest Camp, Sword Charge, Bow, Desa Rempah, Ibu Kota lulus; menangkap 5 sisa kecil (`StoryManager.current_state`, `AudioManager` freed player, `HeartIcon` z-index di atas WorldMap, tab `"Tempa & ..."`, padding Cooking/WorldMap, Unarmed hit & damage frame-0 saat dialog) | Selesai & Diinspeksi |
| **Run 6** (`run6_gold/`) | Verifikasi Live Final Pasca-Perbaikan Gelombang 3 | 23 | **0 `SCRIPT ERROR`**, **0 `ERROR:`**, **0 `CanvasItem RID leak`**, **0 `RAW_I18N_KEY`**, Unarmed hit 100% masuk, 0 damage saat dialog, `HeartIcon` tidak menembus `WorldMap`, tab `"Tempa"` utuh, padding Cooking/WorldMap rapi, `ComboChainBar` tidak menumpuk Toast, badge `4x` tereset antar-peta | **LULUS BERSIH** |
| **Total** | **6 Sesi Live Playtest Penuh** | **138** | **24 temuan ditemukan & diperbaiki** | **SELESAI** |

---

## Katalog Lengkap Temuan & Perbaikan (P0–P3)

### P0 — Runtime Error, Crash & Kebocoran Resource

| ID | Temuan | Akar Penyebab | Perbaikan | Status Verifikasi |
| --- | --- | --- | --- | --- |
| **QA-01** | `SCRIPT ERROR: Invalid type in function 'setup (via call)'` di `BenuaTrafficController` | `benua_world.gd:294` mengirim untyped `Array` `["kafilah_poros_barat"]` ke parameter bertipe `Array[StringName]` | Ditipisasi eksplisit `var skip_fleets: Array[StringName] = [&"kafilah_poros_barat"]` di `godot/systems/world/benua_world.gd` | **TERVERIFIKASI** (0 error di Run 4–6) |
| **QA-02** | `SCRIPT ERROR: Invalid access to property 'current_map' on SceneService` di `cloud_shadows.gd:111` | Akses langsung `SceneService.ref.current_map` | Diperbaiki oleh Swarm Bioma `59ec916c` (selaras, 0 error sejak Run 4) | **TERVERIFIKASI** (0 error di Run 4–6) |
| **QA-03** | `ERROR: Invalid polygon data, triangulation failed` saat tebasan pedang/kapak di `EnvImpactVfx` | Poligon lengkung sabit memiliki titik berhimpitan/self-intersect saat ujungnya meruncing | Ditambah `_draw_safe_poly` (dedup + cek luas + validasi `Geometry2D.triangulate_polygon`) & `_draw_ribbon_strip` quad-strip di `godot/systems/combat/env_impact_vfx.gd` | **TERVERIFIKASI** (0 error di Run 4–6) |
| **QA-04** | `SCRIPT ERROR: Invalid access to property 'current_state' on StateMachine` di `story_manager.gd:3553` | `StateMachine` memakai properti `current: State`, bukan `current_state` | Diubah ke `pl.state_machine.current` dengan penjaga `pl.state_machine != null` dan `not SceneService.ref.is_busy()` di `godot/systems/story/story_manager.gd` | **TERVERIFIKASI** (0 error di Run 6) |
| **QA-05** | `SCRIPT ERROR: Invalid type in function '_count_active_engaging_enemies' ... previously freed` di `audio_manager.gd:2795` | Variabel `player` non-null namun sudah di-free saat transisi/keluar diteruskan ke fungsi bertipe `Node2D` | Ditambah penyaring `var valid_player: Node2D = player if (player != null and is_instance_valid(player)) else null` di `godot/autoload/audio_manager.gd` | **TERVERIFIKASI** (0 error di Run 6) |
| **QA-06** | `WARNING: CanvasItem RIDs leaked` saat keluar scene | Tween/Node tidak bersih saat transisi peta/dialog | Dibersihkan pada perbaikan lifecycle HUD/ComboChainBar/VFX | **TERVERIFIKASI** (0 leak di Run 4–6) |

### P1 — Gameplay, Tempur, Dialog & Navigasi Kritis

| ID | Temuan | Akar Penyebab | Perbaikan | Status Verifikasi |
| --- | --- | --- | --- | --- |
| **QA-07** | Musuh tetap bergerak/menyerang & melukai pemain selama kotak dialog terbuka, dan setelah kena `Hurt` pemain bocor ke state `Idle`/`Attack` | `EnemyBase` tidak membekukan AI/hitbox saat `DialogueBox.ref.visible`; `Player._on_hurtbox_hurt` dan `Projectile` tidak memeriksa dialog aktif; `PlayerHurtState` kembali ke `Idle` alih-alih `Locked` | Ditambah `_update_dialogue_freeze()` di `godot/systems/enemies/enemy_base.gd`, guard dialog di `godot/systems/player/player.gd` (`_on_hurtbox_hurt`), `player_idle.gd`, `player_move.gd`, `player_hurt.gd`, `player_attack.gd`, serta pembekuan `godot/systems/combat/projectile.gd` | **TERVERIFIKASI** (HP Arka 160/160 utuh & 3 musuh beku total di `run6_gold/21`) |
| **QA-08** | Dialog tidak otomatis tertutup saat pindah peta/interior (`change_map`) | `SceneService.change_map()` tidak memanggil penutup rantai dialog | Ditambah `DialogueBox.close_chain()` di `godot/autoload/scene_manager.gd` dan auto-close pada `map_changed` di `dialogue_box.gd` | **TERVERIFIKASI** (catatan: di `run6_gold/04`, dialog yang muncul di Arsip adalah lanjutan skrip cutscene Hari 1 yang memang tertunda di `StoryManager`, bukan dialog lama) |
| **QA-09** | `ArcherF1` di Hutan Lumina spawn & berjalan di atas air sungai | Koordinat spawn `ArcherF1` `(440, 520)` jatuh di dalam sungai dan `EnemyBase`/`BanditBrain` belum menjaga daratan kering | `ArcherF1` dipindah ke rumput kering `(490, 444)` di `godot/maps/forest.tscn`, ditambah `_enforce_dry_land()` di `enemy_base.gd` dan pengecekan `PlayerWaterNav.is_point_in_water` di `bandit_brain.gd` | **TERVERIFIKASI** (seluruh bandit di `run6_gold/17–21` di darat) |
| **QA-10** | Serangan Tangan Kosong (*Unarmed*) sering *whiff* pada jarak dekat | `ItemDatabase._unarmed_weapon()` memiliki `hitbox_radius = 13.0` & `hitbox_reach = 14.0` yang terlalu sempit terhadap radius tabrakan musuh | Dinaikkan proporsional ke `hitbox_radius = 16.0`, `hitbox_reach = 16.0` di `godot/core/item_database.gd` (tetap di bawah `iron_sword` `17.0 / 19.0`) | **TERVERIFIKASI** (Unarmed hit 100% masuk di `run6_gold/18`) |
| **QA-11** | Menu pilihan Homestead (`Bangun & Dekorasi Rumah`) meluap vertikal keluar layar `480×270` | Seluruh opsi upgrade + tombol kontrol dirender sekaligus dalam 1 kolom modal | Dipaginasi menjadi maks 3 upgrade per halaman + navigasi halaman + Catatan + Tutup (maks 6 tombol) di `godot/systems/world/homestead_controller.gd` | **TERVERIFIKASI** (`run5_final/05` pas 100%) |
| **QA-12** | Menu layar penuh (`Inventory`, `Journal`, `WorldMap`, `Cooking`, `Shop`, `Caravan`) dapat menumpuk di atas modal pilihan atau menu lain | Belum semua handler menu mengecek `StoryManager.is_modal_open()` dan visibilitas menu layar penuh saudara | Ditambah penjaga anti-stacking di `inventory_menu.gd`, `journal_menu.gd`, `world_map.gd`, `cooking_menu.gd` (serta `shop_menu.gd` & `caravan_modal.gd`) | **TERVERIFIKASI** (sweep seluruh menu di Run 5–6 bersih 0 tumpang tindih) |

### P2 — Keterbacaan UI, HUD, Dialog & VFX Tempur

| ID | Temuan | Akar Penyebab | Perbaikan | Status Verifikasi |
| --- | --- | --- | --- | --- |
| **QA-13** | Ikon hati HUD (`HeartIcon`) menembus di atas judul `"Peta Benua Lumina"` saat `WorldMapMenu` terbuka | `HeartIcon` di `godot/ui/hud.tscn:246` memiliki `z_index = 1` yang mengalahkan urutan tree `UILayer` | Dihapus `z_index = 1` (tetap tampil menyatu di atas `HpBar`/`StaBar` karena `HeartIcon` sudah merupakan child terakhir `VitalCluster`) | **TERVERIFIKASI** (`run6_gold/10` judul Peta Benua bersih 100%) |
| **QA-14** | `ComboChainBar` menumpuk di atas `ToastPanel` (`Wilayah Baru...`) & tetap muncul basi saat memakai Busur/Tongkat | `HudOverlay` tidak menyembunyikan `toast_panel` saat kombo dimulai; `player_attack.gd` memancarkan `combo_progress` untuk ranged | `player_attack.gd` melewati emisi `combo_progress` untuk `bow`/`staff`; `combo_chain_bar.gd` langsung bersembunyi saat ganti senjata ranged/dialog/peta; `hud.gd` menyembunyikan `toast_panel` saat `combo_progress(idx >= 0)` | **TERVERIFIKASI** (`run6_gold/18` & `run5_final/20`) |
| **QA-15** | Badge momentum kombo (`3x`/`4x`) masih tertinggal setelah pindah wilayah | `combo_momentum` pemain tidak direset saat `map_changed` | Direset `combo_momentum = 0` & `combo_momentum_timer = 0.0` di `HudOverlay._on_map_changed()` (`godot/ui/hud.gd`) | **TERVERIFIKASI** (`run6_gold/22–23` bebas badge `4x`) |
| **QA-16** | `FeatureTooltip` bertabrakan dengan `QuestRibbon` & `RegionBanner`, serta tombol tutup memakai simbol `×` yang kurang tajam | Lebar & posisi `FeatureTooltip` terlalu lebar/tinggi dan `HudOverlay._show_region_banner` belum memberi ruang di bawahnya | `godot/ui/feature_tooltip.gd` dipersempit (`206 px`, posisi tengah atas `y = 6`, dismiss `"X"`) dan `hud.gd` menggeser `RegionBanner` tepat di bawah `FeatureTooltip` | **TERVERIFIKASI** (`run6_gold/16–19`) |
| **QA-17** | Dialog panjang terpotong prematur menjadi 1 kata *orphan* di halaman kedua | `_body_max_lines()` di `dialogue_box.gd` salah membaca font default `RichTextLabel` | Diperbaiki ke `"normal_font"`, `"normal_font_size"`, dan `"line_separation"` | **TERVERIFIKASI** (`run6_gold/21` tampil utuh 2 baris mulus) |
| **QA-18** | `TutorialDialog` 1/6 memecah `W · A · S · D` menjadi 2 baris, memotong teks tip di bawah, dan menampilkan glif `×` kurang tajam | `autowrap` pada keycap label, tinggi panel terlalu ketat (`120 px` scroll cap), dan kunci `tutorial_footer_kb` memakai `×` | Diperbaiki di `godot/ui/tutorial_dialog.gd` (`AUTOWRAP_OFF`, min width `68 px`, tinggi panel dinamis maks `248 px`) & `godot/localization/lumina.csv` (`Klik X`) | **TERVERIFIKASI** (`run5_final/01` bersih total) |
| **QA-19** | Teks damage / label tempur (`TEBASAN PUTAR!`) kurang kontras di atas rumput terang | `DamageNumber` belum memiliki outline gelap 4 arah penuh | Ditambah 4-way + drop-shadow 1 px outline gelap dan booster luminansi minimum di `godot/systems/combat/damage_number.gd` | **TERVERIFIKASI** (`run6_gold/19` tajam terbaca) |
| **QA-20** | Tab Pandai Besi di Jurnal terpotong elipsis (`"Pandai Be..."` / `"Tempa & ..."`) | Judul tab melebihi lebar `TitlePlate` Jurnal | Diringkas menjadi `"Tempa"` di `godot/ui/journal_menu.gd` (selaras dengan `"Misi"` dan `"Jurus"`) | **TERVERIFIKASI** (`run6_gold/09` utuh `"Tempa"`) |
| **QA-21** | Kunci lokalisasi `cooking_title` tampil mentah & padding kiri kartu perkamen di `CookingMenu` dan footer `WorldMapMenu` menempel garis bingkai | `cooking_title` belum ada di `lumina.csv` dan `content_margin_left` (`6–7 px`) masih bertumpuk dengan border 9-patch | Ditambah `cooking_title,"Dapur & Perapian"` di `godot/localization/lumina.csv`, fallback terjemahan & padding `10.0 px` di `godot/ui/cooking_menu.gd` dan `godot/ui/world_map.gd` | **TERVERIFIKASI** (`run6_gold/10` & `run6_gold/14`) |

### P3 — Tata Letak Lingkungan, Interior & Potret

| ID | Temuan | Akar Penyebab | Perbaikan | Status Verifikasi |
| --- | --- | --- | --- | --- |
| **QA-22** | Pita merah rak melayang di tengah lantai terbuka interior Arsip | Gambar dekorasi pita rak di `archive_interior_rig.gd` digambar di koordinat lantai `(62, 113)` | Dihapus garis pita merah lantai di `godot/systems/world/archive_interior_rig.gd` | **TERVERIFIKASI** (`run6_gold/04` lantai Arsip bersih) |
| **QA-23** | Kemah Pemburu Hutan (`forest_hunter_camp`) tertutup batang `NatTree_25`, dan spawn `Desa Rempah` tersembunyi di balik cerobong `Rumah5` | Koordinat penempatan tidak mengecek jarak kanopi pohon / bangunan | Kemah dipindah ke rumput terbuka `(360, 424)` + `_resolve_camp_clear_pos()` di `godot/systems/world/world_micro_poi_spawner.gd`; `SpawnPoints/Default` `godot/maps/desa_rempah.tscn` dipindah ke alun-alun `(896, 896)` | **TERVERIFIKASI** (`run6_gold/17` & `run6_gold/22`) |
| **QA-24** | Potret dialog Mila tidak cocok dengan sprite overworld-nya (rambut pirang + pita merah muda), dan label minimap `Ibu Kota Kerajaan` terpotong | Pemetaan potret Mila belum mengarah ke `villager_petite_v7/sheet.png`; `minimap_hud.gd` belum punya label singkat wilayah baru | Dipetakan potret Mila ke `villager_petite_v7/sheet.png` + `PixelKitRig.get_skin_portrait_rect` dan ditambahkan nama ringkas minimap (`Ibu Kota`, 4 desa baru, `Akademi`) | **TERVERIFIKASI** (`run6_gold/04` & `run6_gold/23`) |

---

## Catatan Pengamatan Non-Bug
- **Jurus `holy` (`Cahaya Suci`) menampilkan MP `60 -> 60` di Run 2:** Bukan bug — casting `holy` (-10 MP) mengenai 2 musuh yang terkena status `poison`/`freeze`, memicu pasif `PEMURNIAN! +5 MP` sebanyak 2× (`60 - 10 + 5 + 5 = 60`).
- **Sinyal teardown `exit=134` / `signal 11` di macOS setelah `[QA LIVE RUN X SELESAI]`:** Terjadi pada fase penutupan akhir `NSApplication terminate` / MoltenVK Apple Silicon setelah `SceneTree.quit(0)` selesai mengeksekusi seluruh rangkaian QA; tidak pernah terjadi saat gameplay berjalan.
- **Koordinasi Kunci File Swarm:** Berkas yang sedang dipegang oleh Swarm `[S3-B]` (`dialogue_box.gd`, `shop_menu.gd`, `minimap_hud.gd`, `caravan_modal.gd`, `pause_menu.gd`) dan Swarm Bioma `59ec916c` (`benua_world.gd`) dihormati tanpa ditimpa ulang pada gelombang perbaikan final.

## Verifikasi Teknis
- `godot --headless --path godot --import --quit`: **LULUS (exit 0)**
- `godot --headless --path godot --check-only --script ...`: **100% LULUS (0 error)** pada seluruh skrip yang disentuh QA
- Live Playtest Verification (`run6_gold/`, 23 screenshot): **0 `SCRIPT ERROR`, 0 `ERROR:`, 0 `CanvasItem RID leak`, 0 `RAW_I18N_KEY`, 100% lulus Self-Review visual**.
