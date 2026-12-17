# Riset & Audit Menyeluruh Ekosistem Bioma Alami Benua Lumina

> Disusun oleh Swarm Riset 4 Agen Paralel (Biome Core Auditor, Tree & Flora Researcher, Footstep & Foliage Rustle Architect, Micro-Weather & Wildlife Rhythm Architect) + Pemeriksaan Langsung Preview Idle `/tmp/lumina_idle_preview/`.
> Cakupan: 100% berfokus pada ekosistem bioma alami Benua Lumina, kunang-kunang biru `YSort`, keselarasan aset pohon/flora bergaya `tree_tall` & `tree_coconut`, Paket #1 (Langkah Adaptif & Semak Tersibak), Paket #3 (Embun Pagi, Burung Liar, & Ritme Satwa), dan penuntasan laporan preview idle.

---

## Bagian 0 — Pemeriksaan Hasil Preview Idle In-Game (`/tmp/lumina_idle_preview/`)

Tangkapan pada build saat ini sudah tersimpan di `/tmp/lumina_idle_preview/` (tanpa mengubah kode/aset saat perekaman):
- **Tangkapan Langsung (`opengl3`, `display_driver = macOS`, `audio_driver = CoreAudio`):**
  - NPC: [npc_primary_context.png](file:///tmp/lumina_idle_preview/npc_primary_context.png) (`village.tscn`, **BuSari**, `village_matron_v7`, `build_id = stout`) — memicu animasi kepribadian alami **`nod`** pada `3,58 dtk` (frame `0 → 2 → 5 → 7`, `natural_trigger = true`), tampil jelas di tengah plaza desa.
  - Musuh Humanoid: [enemy_humanoid_context.png](file:///tmp/lumina_idle_preview/enemy_humanoid_context.png) (`forest.tscn`, **SlaverF1**, `bandit_melee_v7`, `sturdy`, memegang `iron_sword`, non-aggro `sm_state = Idle`) — saat jendela tunggu 12 dtk sempat berpatroli pendek `(600, 470) → (592, 429.3)` sehingga mereset timer `v2_idle_next_timer` (`4.32 → 2.25 dtk`) dan yang terekam pada tangkapan langsung adalah siklus base `idle` (`frame 1 → 2 → 3 → 0 → 1`).
  - Catatan strip crop: `npc_primary_idle_strip.png` & `enemy_humanoid_idle_strip.png` terlalu ter-zoom pada bagian pinggang karena `crop_size = 112×112` pada framebuffer Retina 2× (56×56 px logis), sedangkan tangkapan konteks penuh (`*_context.png`) menampilkan karakter utuh dengan tajam.
- **Perbandingan Tes Headless (`/tmp/lumina_idle_preview/headless/manifest.json`, `display_driver = headless`, `audio_driver = Dummy`):**
  - **BuSari**: memicu alami **`wave`** pada `4,00 dtk` (`frame 0 → 2 → 4 → 6`).
  - **PakBesi**: memicu alami **`stretch`** pada `6,98 dtk` (`frame 0 → 2 → 4 → 5`) dengan senjata `iron_hammer` otomatis tersembunyi (`real_wpn_vis = false`).
  - **SlaverF1** (`bandit_melee_v7`): memicu alami **`tap_foot`** pada `2,64 dtk` (`frame 0 → 2 → 4 → 6`, `natural_trigger = true`, `real_wpn_vis = true`).
- **Kesimpulan perbedaan Live vs Headless:** Di headless tidak ada gambar piksel, hanya verifikasi state machine & frame (`BuSari: wave`, `PakBesi: stretch`, `SlaverF1: tap_foot`). Di tangkapan in-game langsung (`opengl3`), `BuSari` terlihat memicu `nod` secara visual di plaza desa, sementara `SlaverF1` terlihat utuh di clearing hutan namun tertangkap dalam loop base `idle` karena kebetulan masuk patroli ringan sebelum timer kepribadian selesai.

---

## Bagian 1 — Temuan Audit Inti Bioma Alami (7 Kritis, 14 Sedang, 12 Rendah)

### Temuan Kritis (Prioritas Eksekusi Gelombang 2)
1. **`[KRITIS-1]` Parse Error `cloud_shadows.gd:111`**: memanggil `SceneService.ref.current_map` (field privat `_current_map`; seharusnya `get_benua_world()` & `get_current_map()`).
2. **`[KRITIS-2]` Warp Bayangan Awan `cloud_shadows.gd` + `cloud_shadows.gdshader`**: perkalian `wind * time_s` membuat bayangan awan melompat ribuan piksel saat `_wind_cur` bertransisi antarbioma. Solusi: integrasi CPU `drift_main` & `drift_detail` dengan `posmod`.
3. **`[KRITIS-3]` Celah Mode Hemat `cloud_shadows.gd`**: `PROCESS_MODE_ALWAYS` tanpa cek `visual_quality_high` / sinyal `visual_quality_changed`, full-screen shader tetap aktif di Mode Hemat Android.
4. **`[KRITIS-4]` Celah Mode Hemat & 60 FPS CPU Leak Wildlife/Forage**: `BiomeCritterSwarm`, `AutumnLeafPile`, `SwampFrog`, dan `BiomeForageNode` tidak berlangganan `visual_quality_changed` & tetap memproses 60 FPS di Mode Hemat / malam / cooldown 150 dtk.
5. **`[KRITIS-5]` Z-Index Salah `continent_biome_signature.gd:48`**: kilau matahari air sungai & gelembung rawa digambar di `z_index = 7` (menutupi pohon, jembatan, & Arka). Solusi: pecah sub-layer `_WaterSurfaceLayer` (`z_index = -12`), `_GroundMistLayer` (`z_index = -2`), & lapis atas (`z_index = 7`).
6. **`[KRITIS-6]` Tabrakan Spawn Pohon/Batu pada 10 Micro-POI & `BiomeForageNode`**: `ContinentFlora._init()` belum mengecualikan 10 koordinat `BIOME_MICRO_POIS`, dan `_spawn_wildlife_cell()` belum mengecek `intersect_shape` (mask 1).
7. **`[KRITIS-7]` Overflow `PointLight2D` Android & 60 FPS Unculled Redraw**: `BiomeCritterSwarm` bisa menyalakan 9–25 `WoodlandBlueLight` sekaligus di luar layar tanpa culling jarak + alokasi `CanvasItemMaterial` per sel; `DeepwoodAtmosphere` memanggil `queue_redraw()` 60 FPS tanpa culling & mengalokasi Dictionary snapshot ~84×/dtk.

### Temuan Sedang Utama (Prioritas Eksekusi Gelombang 2)
- **`[SEDANG-1]`** Prioritas terbalik `wetland` vs `_beach_at` pada 217 titik pantai delta timur (ubin lumpur rawa namun terdeteksi `coastal`/pasir). Disatukan lewat `ContinentTerrain.resolved_wild_biome_at()` (`wetland` didahulukan di delta rawa).
- **`[SEDANG-2]`** Pola garis zebra diagonal pada koridor `river_valley` (`continent_geography.gd:476-479` — `edge_jitter` seharusnya memodulasi radius margin `196.0 + jitter`).
- **`[SEDANG-3]`** Teleportasi 40–50 px tiap 0,30–0,35 dtk & ghost frame membeku pada `ContinentBiomeFx` dan `ContinentBiomeSignature`, serta fade-out mati mendadak di `ContinentBiomeSignature`.
- **`[SEDANG-4]`** Kilau & burst `BiomeForageNode` tertutup di belakang `ForageSprite` (`show_behind_parent = true`), plus kurang guard dialog/pause & penanganan `levels_gained`.
- **`[SEDANG-5]`** `ContinentFlora.Carpet._draw()` memecah 50–120+ draw call per chunk (urutkan berdasarkan `Texture2D.get_rid().get_id()`) & shader `foliage_sway` belum bereaksi pada toggle Mode Hemat live.
- **`[SEDANG-6]`** Sunbeam fallthrough `grassland` di `AtmosphereController` + `_process` tidak tidur di Mode Hemat.
- **`[SEDANG-7]`** Penyuntikan marker sintetis `"snow"` ("Puncak Beku") di tengah bioma alami `flower_meadow` pada `world_map_canvas.gd:181-193`, plus poligon lubang & culling AABB.
- **`[SEDANG-8]` & `[SEDANG-9]`** `desa_pesisir` & `swamp` terlewat di `BenuaWorld` fireflies/foliage FX; `ForestFireflies` legacy (`z_index = 40`) masih aktif dobel di `DeepwoodAtmosphere` di atas tajuk bersama 44 kunang-kunang biru `YSort`.
- **`[SEDANG-10]`–`[SEDANG-14]`** `ContinentTerrain` sync `_job.free()` di `_physics_process`, `OpenWorldMobSpawner` ~1.000 alokasi RNG/String per detik, `SwampFrog` bayangan ikut melayang 14 px, `AutumnLeafPile` z-order, serta warmup wildlife & `_left_region_into_wild` di `BenuaWorld`.

---

## Bagian 2 — Temuan Riset Aset Pohon, Semak, & Flora Bioma (Gelombang 3)

1. **4 Aset Prosedural Kaku di Bagian 5 `build_biome_nature.lua` (Prioritas 1):**
   - `grass_flower_meadow_blue.png` & `grass_flower_meadow_pink.png`: batang vertikal pagar kotak tanpa bayangan dasar → rombak berbasis rumpun kipas organik `grass_flower_spring.png`.
   - `grass_tall_steppe_gold.png`: 6 helai sisir paralel kaku → rombak berbasis rumpun organik melengkung bergaya `grass_mid_spring.png` + palet sabana emas.
   - `rock_highland_granite.png`: 3 bantal superelips bergaris diagonal → rombak memakai faset organik asimetris bergaya `rock_boulder.png` / `rock_grassy_crag.png`.
   - `clutter_autumn_leaves.png`: 10 stempel identik → variasi 4 bentuk & arah daun gugur organik.
2. **Poles Pohon Bioma `build_biome_nature.lua` (Prioritas 2):**
   - **Fix bocor daun oranye/merah ke batang** pada `tree_autumn_{amber,crimson,young}_sheet.png` (batasi `isLeaf` di atas pangkal batang `gy < hTotal * 0.68` / area tajuk).
   - **Fix bug parity seed** pada `tree_pine_v2_sheet` (`207 → 208`) & `tree_savanna_oak_v2_sheet` (`509 → 508`) agar siluet & arah condong `v2` benar-benar unik dari `v1`, serta haluskan pucuk `pine` & percabangan V `savanna_oak`.
   - **Poles tirai `tree_willow{,_young}_sheet.png`**: ganti untaian tipis ber-outline gelap tebal ("mi/dreadlock") menjadi gumpalan tirai dedaunan klaster lembut menyatu dengan kubah `tree_tall`, dan haluskan lekukan batang atas.
3. **Aset Legacy & Registrasi Kode (Prioritas 2–3):**
   - Kuantisasi ulang `tree_tall_swamp{,_v2,_v3,_v4,_young}_sheet.png` dari 453–515 warna gradien ke palet piksel diskrit tajam (16–18 warna) di Aseprite.
   - Daftarkan 12 sheet pohon bioma baru (+ `"coconut"` di `@export_enum`) di `godot/systems/world/sprout_tree.gd`, ganti `tree_pine.png` (1.925 warna AI-blur) di `kgate.tscn` & `build_city_maps.gd` ke varian pinus asli, perbaiki path rusak `deepwood_moss_island_2.png` di `build_wild_maps.gd`, serta lengkapi `NatureProp.TEX_MAP` (+9 prop), `NatureProp._is_mid_grass()` (`grass_tall_steppe_gold`, `grass_tall_lean`), dan `BOTPAD` `forage_coastal_clam.png`.

---

## Bagian 3 — Cetak Biru Paket #1: Langkah Adaptif & Semak Tersibak (Gelombang 4)

- **File baru:** `godot/systems/world/foliage_rustle_system.gd` (`class_name FoliageRustleSystem`) — spatial hash `64×64`, 0 `Area2D`, 0 `_process` pada `NatureProp`, ring-buffer maks 48 partikel pixel-snapped, wobble `sprite.skew` berakar di tanah, cooldown `820 ms` jalan / `480 ms` roll, tidur 0% CPU di Mode Hemat & 0 leak sinyal.
- **Perluasan `FootstepFx` (`footstep_fx.gd`) & `AudioService` (`audio_manager.gd`):**
  - 3 `Kind` baru: `SAND_PRINT` (jejak cekung memudar di pasir), `LEAF_FLUTTER` (daun gugur/rimba zigzag), `PETAL_SCATTER` (kelopak bunga padang), plus jarum pinus & cipratan rawa.
  - 5 bank SFX sintetis baru (0 WAV eksternal, aman `Dummy`): `step_leaves`, `step_pine`, `foliage_rustle_{fresh,dry,wet}`.
- **Integrasi:** `Player.detect_biome_at()` meneruskan `biome` ke `FootstepFx` & `AudioService`; `ContinentTerrain`/`ContinentFlora`/`NatureProp`/`BenuaWorld`/`WorldEnvBinder` mendaftarkan & membersihkan spot flora secara otomatis.

---

## Bagian 4 — Cetak Biru Paket #3: Embun Pagi, Burung Liar, & Ritme Satwa (Gelombang 5)

- **File baru:** `godot/core/world_microclimate.gd` (`class_name WorldMicroclimate`) — kurva deterministik murni untuk `morning_dew_factor(05:30–08:30)`, `biome_dew_weight`, `diurnal_critter_alpha`, `nocturnal_critter_alpha`, `frog_activity_factor`, `are_wild_birds_out`, `is_night_ambience_hour`, dan `resolve_outdoor_context`.
- **Aset Aseprite (`0 .py`):** perluas `godot/assets/art/nature/wild_birds.png` dari `96×108` (6 baris) → **`96×144` (8 baris)** tanpa menggeser Row 0..5 (`PIGEON_ROW = 4`, `SHADOW_ROW = 5` utuh), menambah Row 6 = **`CAMAR`** (pesisir) dan Row 7 = **`BURUNG_RIMBA`** (`autumn_woods`/`pine_highlands`).
- **Integrasi `WildBirds` ke `BenuaWorld` (`continent_biome_wildlife.gd` + `wild_birds.gd` + `wild_bird_database.gd`):** spawn dinamis 1–3 ekor/sel per bioma, startle sadar kecepatan lari/roll + *chain-startle*, tidur 0% CPU di Mode Hemat & malam/hujan.
- **Embun Pagi & Ritme Siang–Malam/Hujan:**
  - `WeatherOverlay` mendeteksi bioma terbuka (`river_valley`, `wetland`, `pine_highlands`) + sinkron kurva `05:30–08:30`.
  - `ContinentBiomeSignature` menambah `_GroundMistLayer` (`z_index = -2`, world-anchored) merata untuk `river_valley`, `wetland`, dan `pine_highlands` (menguap saat siang terik).
  - `AtmosphereController` menerapkan tint embun pagi halus `05:30–08:30`.
  - `BiomeCritterSwarm` & `SwampFrog`: camar diam malam, rawa berganti shift siang (capung) ↔ malam (kunang-kunang), kupu-kupu tidur 0% CPU saat malam/hujan, katak rawa aktif + suara krok saat senja/malam/hujan.
  - `AudioService`: selaraskan jam malam, tambah `coastal_night`/`river_night`/`wetland_night` (0 camar jam 2 pagi), scheduler bio-ambien non-periodik (*dawn chorus*, burung hantu, katak, kepakan burung, guntur jauh), dan sinkron hujan via `is_raining_active()`.
