# Audit Lengkap `godot/localization/lumina.csv` — Zero-Drift & Kompatibilitas Font (Siklus 50C)

Tanggal: 17 Desember 2026. Engine: Godot `4.7.2.stable --headless` (0 live window, 0 `.py`, `run_tests.gd` tidak dijalankan).
Metode: probe GDScript headless sementara (sudah dihapus) membaca 100% baris `res://localization/lumina.csv` via `FileAccess.get_csv_line()` dan mencocokkan setiap kode karakter dengan 92 glyph aktual pada `godot/assets/art/ui/lumina_pixel.fnt`.

## 1. Ringkasan Metrik Kebersihan

| Metrik Audit | Sebelum | Sesudah | Status |
| --- | :---: | :---: | :---: |
| Header & struktur kolom | `["keys", "id"]` (2 kolom) | `["keys", "id"]` (2 kolom) | BERSIH |
| Total baris data / kunci unik | `1.748` / `1.748` | `1.748` / `1.748` | 0 duplikat |
| Baris CSV rusak / kolom tak cocok | `0` | `0` | BERSIH |
| Nilai teks kosong | `0` | `0` | BERSIH |
| Spasi ganda | `0` | `0` | BERSIH |
| Em-dash (`—`) / En-dash (`–`) / Elipsis Unicode (`…`) | `0` / `0` / `0` | `0` / `0` / `0` | BERSIH |
| Kata `kau` (batas kata `\bkau\b`) | `0` | `0` | BERSIH |
| Istilah lama terlarang (`Desa Kincir`, `Desa Muara`, `Akademi Sihir`, `Distrik Bawah`, `Perawat Sari`, `Pemanah Raka`, `Ronin Siber`, `budak`, `belenggu`, `tanda cahaya`, `sang terpilih`, `juru selamat`) | `0` | `0` | BERSIH |
| Karakter di luar 92 glyph `lumina_pixel.fnt` | `1` jenis (`U+2192` `→`, 3 baris) | **`0`** | **DIPERBAIKI** |
| `[E]` pada teks | `46` (100% pada `prompt_*` & `motion_*_prompt`) | `46` (seluruhnya ditransformasi otomatis oleh `HudOverlay.device_prompt()`) | WAJAR |
| Hero-worship / spoiler ending | `0` | `0` | BERSIH |

## 2. Perbaikan Diterapkan (`godot/localization/lumina.csv`)

Hanya 3 nilai teks diubah tanpa menyentuh satu pun nama key CSV maupun jumlah kolom:

- `tutorial_touch_inventory`: `"Menu → Tas"` -> `"Menu > Tas"`
- `tutorial_touch_world_map`: `"Menu → Peta"` -> `"Menu > Peta"`
- `tutorial_touch_journal`: `"Menu → Jurnal"` -> `"Menu > Jurnal"`

Alasan: karakter panah Unicode `→` (`U+2192`, desimal `8594`) tidak tersedia dalam 92 glyph bitmap `lumina_pixel.fnt`. Penggantian ke `>` (ASCII `62`) memastikan 100% karakter di seluruh `1.748` entri `lumina.csv` didukung langsung oleh `lumina_pixel.fnt`.

## 3. Klarifikasi Pencocokan Kata Sensitif & Parsial (Semua Wajar / Kanonik)

- 5 pencocokan kata sensitif seluruhnya bukan hero-worship atau istilah terlarang: `msg_pet_rabbit/squirrel/deer` (*"saat dielus"*), `tavern_karta_e1` (*"Sup jamur buatan Bu Rina selalu jadi penyelamat setelah seharian bekerja!"*), dan `combo_hint` (*"Tekan slot terpilih sekali lagi..."*).
- Pemeriksaan parsial (`kincir`, `muara`, `sihir`, `perawat`, `pemanah`): seluruhnya sudah memakai istilah kanonik (*`Pemanah Guntur`*, *`Perawat Kenanga`*, *`Akademi Cahaya`*, *`Pasokan Pengasinan Desa Pesisir`*, *`Kiriman Lauk Lumbung Barat`*, *`Kincir Padang Angin`*).

## 4. Distribusi 58 Kategori Kunci (`1.748` Total)

| Kelompok | Kategori & Jumlah Kunci | Subtotal |
| --- | --- | ---: |
| UI, HUD, Tutorial & Kontrol | `ui_`: 269, `msg_`: 118, `tutorial_`: 51, `prompt_`: 47, `hud_`: 12, `wardrobe_`: 16, `skin_`: 2, `game_`: 1, `act_`: 1 | 517 |
| Dialog, NPC, Papan & Lokasi | `dlg_`: 241, `npc_`: 78, `tavern_`: 44, `rune_`: 41, `map_`: 34, `atlas_`: 24, `home_`: 16, `snow_`: 14, `meadow_`: 13, `board_`: 12, `river_`: 6, `lake_`: 5, `road_`: 5, `swamp_`: 5, `sign_`: 4, `curio_`: 4, `bird_`: 2, `cave_`: 1, `darto_`: 1, `ember_`: 1 | 551 |
| Barang, Perlengkapan, Kerajinan & Kuliner | `item_`: 70, `recipe_`: 35, `meal_`: 32, `wpn_`: 28, `arm_`: 20, `charm_`: 18, `buff_`: 16, `fish_`: 15, `barter_`: 11, `farm_`: 8, `cooking_`: 1 | 254 |
| Tempur, Jurus, Kombo & Musuh | `combo_`: 67, `base_`: 55, `motion_`: 54, `enemy_`: 27, `finisher_`: 22, `bandit_`: 16, `skill_`: 15, `status_`: 3 | 259 |
| Misi, Komisi, Ikatan, Koleksi & Prestasi | `col_`: 34, `comm_`: 30, `sq_`: 28, `bond_`: 16, `angler_`: 15, `arch_`: 14, `ach_`: 12, `q_`: 10, `bounty_`: 4, `guild_`: 4 | 167 |
| **Total** | **58 prefiks kategori** | **1.748** |

## 5. Verifikasi Headless Godot 4.7.2

- Probe ulang `lumina.csv`: `TOTAL_ROWS=1748 UNIQUE_KEYS=1748`, `dup=0 bad_cols=0 empty=0 em_dash=0 en_dash=0 ellipsis=0 kau=0 old_terms=0 unsupported_glyph_types=0`, `PROBE_CSV_50C_DONE`.
- `--headless --path godot --import --quit`: `exit 0` (`lumina.id.translation` tereimpor bersih).
- `verify_narrative_and_buildings.gd`: `VERIFY_ALL_PASS (failures=0)`.
