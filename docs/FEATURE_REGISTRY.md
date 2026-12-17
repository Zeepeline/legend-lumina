# Peta Fitur & Progres Pengembangan — Legenda Lumina (`FEATURE_REGISTRY.md`)

> **Sumber kebenaran tunggal (*Single Source of Truth*)** untuk seluruh fitur yang sudah dibangun di `godot/`, status kematangannya, serta pemetaan target rilis.
>
> - **Papan Kanban & Backlog Aktif (GitHub Project #2):** https://github.com/users/Zeepeline/projects/2
> - **Milestone Resmi:** `Demo` → `Alpha` → `Beta` → `Kandidat Rilis`
> - **Panduan Siklus Kerja:** [DEVELOPMENT_TRACKER.md](DEVELOPMENT_TRACKER.md)
> - **Aturan Agen:** [AGENTS.md](../AGENTS.md) (Aturan #12)

**Legenda Status:**
- `✅ Terbangun` — Fitur sudah aktif di kode & bisa dijalankan.
- `🎨 Perlu Review Visual` — Logika/aset sudah ada, menunggu pemeriksaan/persetujuan visual pemilik.
- `🧪 Perlu QA/Playtest` — Fitur sudah jalan, perlu uji main menyeluruh atau perbaikan bug terkait.
- `📋 Direncanakan` — Tercatat di backlog GitHub Project #2, belum dikerjakan.

---

## Ringkasan Inventaris Proyek Saat Ini (Audit `godot/`)

| Kategori | Jumlah Aktual | Lokasi Utama |
| :--- | :---: | :--- |
| **Autoload / Layanan Inti** | 5 | `godot/autoload/` |
| **Database & Simulator Inti** | 47 | `godot/core/` |
| **Peta Dunia Luar (Overworld)** | 22 | `godot/maps/*.tscn` |
| **Peta Interior / Gelanggang** | 13 | `godot/maps/interiors/*.tscn` |
| **Skrip Sistem Gameplay & Dunia** | 145+ | `godot/systems/` |
| **Scene & Modul UI** | 8 scene / 33 skrip | `godot/ui/` |
| **Data Senjata / Zirah / Item** | 14 / 10 / 35 | `godot/data/weapons`, `armors`, `items` |
| **Data Musuh** | 25 | `godot/data/enemies/` |
| **Berkas Dialog & Quest Weaver** | 160 / 8 | `godot/data/dialogues/`, `quests_weaver/` |
| **Audio (BGM / SFX / Ambience)** | 10 / 9 / 1 | `godot/assets/audio/` |

---

## 1. Inti Mesin, Data, & Platform (`area:save-data`, `area:tooling`)

| Fitur | Status | Target | Lokasi Kode | Catatan / Tiket |
| :--- | :---: | :---: | :--- | :--- |
| Autoload inti (`EventsBus`, `GameStateStore`, `AudioService`, `SaveService`, `SceneService`) | ✅ Terbangun | Demo | `godot/autoload/` | Semua memakai pola `*.ref` |
| Sistem Save/Load v4–v5 + migrasi save lama | ✅ Terbangun | Demo | `godot/autoload/save_manager.gd` | Mendukung progres cerita & dunia |
| Lokalisasi Bahasa Indonesia penuh (`lumina.csv`) | ✅ Terbangun | Demo | `godot/localization/lumina.csv` | Wajib nol *hardcoded string* |
| Pipeline eksekusi 2-Host (Windows `LAPTOP-SDND8B4S` prioritas + MacBook Pro) | ✅ Terbangun | Demo | `AGENTS.md` (Aturan #11) | Godot 4.7.2 + GTX 1050 + SSD NVMe |
| Packaging, kontrol sentuh, & audit VRAM Android | 📋 Direncanakan | Beta | `godot/export_presets.cfg` | Issue `#15` |

---

## 2. Karakter, Rig, & Sistem Tempur (`area:combat`, `area:rig`)

| Fitur | Status | Target | Lokasi Kode | Catatan / Tiket |
| :--- | :---: | :---: | :--- | :--- |
| Kontrol Pemain, Traversal, & Navigasi Air/Berenang | ✅ Terbangun | Demo | `godot/systems/player/player.gd`, `player_traversal.gd`, `player_water_nav.gd` | Termasuk `swim_water_fx.gd` & kamera rig |
| Sistem Rig Karakter (`PixelKitRig` & `PlayerRig`) + Animasi 8 Arah | 🧪 Perlu QA/Playtest | Demo | `godot/systems/player/pixel_kit_rig.gd`, `player_rig.gd` | Cek konsistensi serangan Arka II (Issue `#16`) |
| Mesin Kombo, Profil Senjata, & VFX Tebasan/Status | 🎨 Perlu Review Visual | Alpha | `godot/systems/combat/mesin_kombo.gd`, `weapon_combo_profile.gd`, `weapon_combo_vfx.gd` | Integrasi 4 kelas senjata di Issue `#10` |
| Hitbox, Hurtbox, Hit-Stop, Damage Number, & Reaksi Musuh | ✅ Terbangun | Demo | `godot/systems/combat/hitbox.gd`, `hit_stop.gd`, `enemy_hit_reaction.gd` | — |
| AI Musuh (Context Steering, Combat Director, Bandit/Ember/Pack Brain) | 🧪 Perlu QA/Playtest | Demo | `godot/systems/enemies/` | Ada regresi `slaver_captain` di Issue `#12` |
| Sistem Sihir / Jurus, Proyektil, & Status Effect | ✅ Terbangun | Alpha | `godot/core/skill_database.gd`, `status_effects.gd`, `systems/combat/projectile.gd` | — |
| Sistem Kostum Modular / Wardrobe & Pewarna (Transmog/Dye) | 🎨 Perlu Review Visual | Beta | `godot/ui/wardrobe.gd` | Issue `#14` |
| Arena Trial / Gelanggang Latihan | ✅ Terbangun | Alpha | `godot/systems/world/arena_trial_controller.gd`, `maps/interiors/arena.tscn` | — |

---

## 3. Dunia, Peta, & Arsitektur (`area:world`)

| Fitur | Status | Target | Lokasi Kode | Catatan / Tiket |
| :--- | :---: | :---: | :--- | :--- |
| Streaming Dunia Terbuka Benua (`BenuaWorld` & `WorldLayout`) | ✅ Terbangun | Demo | `godot/systems/world/benua_world.gd`, `core/world_layout.gd` | 22 peta luar saling sambung |
| Desa Lumina & 4 Desa Regional (`pertanian`, `pesisir`, `rempah`, `ternak`) | 🎨 Perlu Review Visual | Demo / Alpha | `godot/maps/village.tscn`, `desa_*.tscn` | Integrasi rumah 4-layer di Issue `#8`, Windmill di Issue `#7` |
| 5 Distrik Kota Lumina (`kgate`, `kpasar`, `kpermukiman`, `kakademi`, `kbawah`) + `ibu_kota` | 🎨 Perlu Review Visual | Alpha | `godot/maps/k*.tscn`, `ibu_kota.tscn` | Integrasi bangunan kampus 4-layer di Issue `#11` |
| Bioma Liar (`forest`, `deepwood`, `river`, `meadow`, `cave`, `swamp`, `snow`, `lake`, `road`, `training_glade`) | ✅ Terbangun | Alpha | `godot/maps/*.tscn`, `systems/world/*_biome_kit_spawner.gd` | Termasuk 3 jembatan kayu horizontal & flora |
| 13 Interior & Gedung Sipil (`home`, `inn`, `elderhome`, `linahome`, `temple`, `kinn`, `arsip`, `arena`, `balai_dewan`, `cathedral_hall`, `clinic_kitchen`, `garnisun_hall`, `home_gallery`) | ✅ Terbangun | Alpha | `godot/maps/interiors/*.tscn`, `systems/world/civic_interior_rig.gd` | Portal masuk-keluar & interior story |
| Siklus Siang-Malam, Cuaca, Hujan/Genangan, Bayangan Awan, & Cahaya Malam | ✅ Terbangun | Alpha | `godot/systems/world/day_night.gd`, `weather_overlay.gd`, `rain_puddles.gd`, `night_light_fx.gd` | Termasuk deteksi teduh hujan & kunang-kunang |
| Perahu, Kereta Kuda, Lalu Lintas Benua, & Satwa/Burung Liar | ✅ Terbangun | Alpha | `godot/systems/animals/horse_cart.gd`, `systems/world/boat_actor.gd`, `benua_traffic_controller.gd`, `wild_birds.gd` | — |
| Peti Harta, Shrine Cahaya, Rahasia Dunia, & Micro-POI | ✅ Terbangun | Alpha | `godot/systems/world/chest.gd`, `light_shrine.gd`, `world_secrets_spawner.gd`, `world_micro_poi_spawner.gd` | — |

---

## 4. Simulasi Hidup, Aktivitas, & Ekonomi (`area:world`, `area:save-data`)

| Fitur | Status | Target | Lokasi Kode | Catatan / Tiket |
| :--- | :---: | :---: | :--- | :--- |
| Simulasi Jadwal & Kehidupan NPC (`npc_world_sim`, `npc_life`, `npc_errand`, payung hujan, gelembung obrolan) | 🎨 Perlu Review Visual | Alpha | `godot/core/npc_world_sim.gd`, `systems/npc/` | Integrasi redesign 31 NPC ramah di Issue `#9` |
| Kebun Rumah & Homestead (`home_farm`, `homestead_controller`, `farm_work`) | ✅ Terbangun | Alpha | `godot/systems/world/home_farm.gd`, `homestead_controller.gd`, `systems/player/farm_work.gd` | Tanam, siram, panen |
| Memasak, Memancing (Angler Guild), Menambang, & Menebang/Foraging | ✅ Terbangun | Alpha | `godot/core/cooking_database.gd`, `angler_guild_database.gd`, `systems/world/fishing_spot.gd`, `mining_node.gd` | — |
| Tempa Senjata, Rune Forge, & Kerajinan (`craft_logic`, `forge_rune_database`, `charm_database`) | ✅ Terbangun | Alpha | `godot/core/craft_logic.gd`, `forge_rune_database.gd`, `charm_database.gd` | — |
| Simulasi Ekonomi Dunia, Kafilah Dagang, Festival Pasar, & Komisi Guild | ✅ Terbangun | Alpha | `godot/core/world_economy_sim.gd`, `caravan_trade_database.gd`, `market_festival_database.gd`, `guild_commission_database.gd` | — |
| Aktivitas Akademi, Perpustakaan Arsip, Warta Lumina, Bestiary, & Codex Wilayah | ✅ Terbangun | Alpha | `godot/core/academy_activities_database.gd`, `archive_library_database.gd`, `warta_lumina_database.gd`, `bestiary_database.gd` | — |

---

## 5. Cerita, Dialog, & Misi (`area:story`)

| Fitur | Status | Target | Lokasi Kode | Catatan / Tiket |
| :--- | :---: | :---: | :--- | :--- |
| Story Manager & Bab Awal (`prologue_arrival`, `village_week`, `logging_day`) | ✅ Terbangun | Demo | `godot/systems/story/`, `core/story_database.gd` | — |
| Kotak Dialog & 160 Berkas Dialog NPC (Dialogue Manager) | ✅ Terbangun | Demo / Alpha | `godot/systems/dialogue/dialogue_box.gd`, `data/dialogues/` | Potret kepala NPC + teks mengetik |
| Sistem Misi & Quest Weaver Bridge + Ikatan Karakter (`BondDatabase`) | ✅ Terbangun | Alpha | `godot/core/quest_database.gd`, `bond_database.gd`, `systems/quest_weaver_bridge/` | 8 alur di `data/quests_weaver/` |

---

## 6. UI, HUD, & Kontrol (`area:ui-ux`)

| Fitur | Status | Target | Lokasi Kode | Catatan / Tiket |
| :--- | :---: | :---: | :--- | :--- |
| Layar Judul (`TitleScreen`) & Menu Jeda (`PauseMenu`) | ✅ Terbangun | Demo | `godot/ui/title_screen.tscn`, `pause_menu.tscn` | — |
| HUD Utama (Tema Ivory/Storybook + Minimap + Spellbar + Combo Chain Bar) | 🧪 Perlu QA/Playtest | Demo | `godot/ui/hud.tscn`, `hud.gd`, `minimap_hud.gd`, `spellbar.gd`, `combo_chain_bar.gd` | Perlu cek judul misi terpotong (Issue `#17`) |
| Menu Tas/Perlengkapan, Toko, Jurnal, Memasak, Aktivitas, Kafilah, & Grimoire Card | ✅ Terbangun | Alpha | `godot/ui/inventory_menu.tscn`, `shop_menu.tscn`, `journal_menu.tscn`, `cooking_menu.gd`, `caravan_modal.gd`, `grimoire_card.gd` | QA-UI-29 sudah lolos padding |
| Peta Benua Interaktif (`WorldMap` + `MapTerrainCache`) | ✅ Terbangun | Alpha | `godot/ui/world_map.tscn`, `world_map_canvas.gd` | — |
| Kontrol Sentuh Mobile (`TouchControls` + `JoystickDrawer`) & Dukungan Controller | 🧪 Perlu QA/Playtest | Beta | `godot/ui/touch_controls.tscn`, `joystick_drawer.gd` | Masuk audit Android Issue `#15` |
| Dialog Tutorial Interaktif & Feature Tooltip | ✅ Terbangun | Demo | `godot/ui/tutorial_dialog.gd`, `feature_tooltip.gd` | — |

---

## 7. Audio & Atmosfer (`area:audio`)

| Fitur | Status | Target | Lokasi Kode | Catatan / Tiket |
| :--- | :---: | :---: | :--- | :--- |
| AudioManager (Bus BGM/SFX/Ambience, aman di mode headless) | ✅ Terbangun | Demo | `godot/autoload/audio_manager.gd` | — |
| 10 Trek BGM, 9 SFX, 1 Ambience | ✅ Terbangun | Alpha | `godot/assets/audio/` | Perlu tambahan SFX tempur/UI untuk Beta |

---

## Cara Memperbarui Dokumen Ini
Setiap kali agen atau pemilik menyelesaikan tiket di [GitHub Project #2](https://github.com/users/Zeepeline/projects/2) yang menambah fitur baru atau menaikkan status fitur (`📋 → ✅ / 🎨 / 🧪`), **perbarui baris terkait di tabel ini** sebelum menutup tiket agar peta fitur selalu akurat 100%.
