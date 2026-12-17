# Deep-Audit Sub-Kit Pesisir/Pasar, Interior Tambahan, `fx/building_life/`, & Hewan Desa (Siklus 42B)

**Tanggal:** 2026-12-17  
**Pelaksana:** `building-batch3b-city` (Aseprite Lua read-only, **0 `.py`**, **0 live Godot**, **0 modifikasi aset**)  
**Cakupan:** Seluruh **197 berkas PNG** pada 12 subfolder pendukung lingkungan 50° di `godot/assets/art/`, disilang-referensikan dengan **34 scene aktif** (`21` peta + `13` interior) serta seluruh skrip di `godot/systems/`, `godot/core/`, `godot/data/`, dan `godot/ui/`.

---

## 1. Ringkasan Eksekutif

| Metrik Audit | Hasil |
|---|---|
| Total PNG dipindai (12 subfolder) | **197 berkas** |
| Tajam `<= 64` warna | **197 / 197 (100,0%)** |
| Sedang `65..100` warna | **0** |
| Blur `> 100` warna | **0** |
| Berkas dengan `#000000` murni | **0** |
| Berkas dengan semi-alpha (`0 < a < 255`) | **0** |
| Warna tertinggi lintas 197 berkas | **`35` warna** (`interior/tavern/tavern_imagen_bg.png`) |
| Berkas aktif dimuat 34 scene / `systems/` | **86 / 197** (`111` berkas kit/cadangan non-aktif, seluruhnya tajam) |
| **Kandidat Batch 9B (blur / semi-alpha kotor)** | **0 berkas — SEMUA BERSIH 100%!** |

---

## 2. Tabel Audit per Subfolder (12 Subfolder)

| Subfolder (`godot/assets/art/...`) | Total PNG | Aktif | Dimensi (Min..Maks) | Warna (Min..Maks) | `#000000` | Semi-Alpha | Pemanggil Aktif di 34 Scene / `systems/` | Status |
|---|---:|---:|---|---:|---:|---:|---|---|
| `buildings/bandit_camp/` | 3 | 3 | `18×30 .. 64×72` | `29 .. 30` (`bandit_campfire.png`) | 0 | 0 | `deepwood.tscn`, `benua_world.gd`, `world_encounter_spawner.gd`, `continent_sites.gd`, `world_micro_poi_spawner.gd` | **LULUS 100%** |
| `buildings/fisher/` | 11 | 10 | `704×448` | `5 .. 22` (`fisher.png`) | 0 | 0 | `desa_pesisir.tscn` (`fisher.tscn`), `fishing_spot.gd` | **LULUS 100%** |
| `buildings/fishing_dock/` | 11 | 10 | `832×544` | `5 .. 23` (`fishing_dock.png`) | 0 | 0 | `desa_pesisir.tscn` (`fishing_dock{,_left}.tscn`) | **LULUS 100%** |
| `buildings/pesisir_b/` | 13 | 12 | `320×288` | `4 .. 19` (`pesisir_b.png`) | 0 | 0 | `desa_pesisir.tscn` (`pesisir_b.tscn`) | **LULUS 100%** |
| `buildings/rumah_pesisir/` | 12 | 11 | `320×288` | `3 .. 19` (`rumah_pesisir.png`) | 0 | 0 | `desa_pesisir.tscn` (`rumah_pesisir.tscn`) | **LULUS 100%** |
| `buildings/village_market/` | 44 | 14 | `26×31 .. 112×112` | `5 .. 18` (`fruit.png`) | 0 | 0 | `village.tscn` (`village_market/*.tscn`: 6 lapak pasar) | **LULUS 100%** |
| `interior/layered/` | 12 | 12 | `240×176 .. 448×352` | `25 .. 32` (`arsip_bg.png`) | 0 | 0 | 12/13 scene interior (`arena`, `arsip`, `balai_dewan`, `cathedral_hall`, `clinic_kitchen`, `elderhome`, `garnisun_hall`, `home`, `home_gallery`, `kinn`, `linahome`, `temple`) | **LULUS 100%** |
| `interior/modular_props/` | 17 | 1 | `24×35 .. 119×125` | `5 .. 15` (`mod_stool.png`) | 0 | 0 | `homestead_controller.gd` (`mod_plant.png`) | **LULUS 100%** |
| `interior/prop_kit/` | 45 | 1 | `9×11 .. 144×76` | `3 .. 17` (`gen_display_cabinet.png`) | 0 | 0 | `village_week.gd` (`tav_table_h_set.png`) | **LULUS 100%** |
| `interior/tavern/` | 20 | 2 | `14×18 .. 480×320` | `4 .. 35` (`tavern_imagen_bg.png`) | 0 | 0 | `maps/interiors/inn.tscn` (`tavern_imagen_bg.png` & `tavern_imagen_counter_overlay.png`) | **LULUS 100%** |
| `fx/building_life/` | 7 | 7 | `48×12 .. 64×28` | `3 .. 8` (`fx_citywall_banner_4f.png`) | 0 | 0 | `systems/world/building_ground_polish.gd` (7/7 aktif: bendera, asap cerobong, kilau jendela) | **LULUS 100%** |
| `animals/` | 2 | 2 | `48×96` | `4 .. 4` (`ikan_pasir.png`, `ikan_perak.png`) | 0 | 0 | `systems/world/ambient_fish.gd` (2/2 aktif) | **LULUS 100%** |
| **Total** | **197** | **86** | — | **`3 .. 35` warna** | **0** | **0** | — | **100% TAJAM** |

---

## 3. Catatan Temuan & Rekomendasi

1. **Tidak Ada Kandidat Batch 9B (0 Aset Blur / 0 Semi-Alpha Kotor):**
   - Seluruh 197 berkas lintas sub-kit pesisir (`desa_pesisir`), lapak pasar (`village_market`), perkemahan bandit (`bandit_camp`), 13 latar & prop interior (`interior/*`), animasi kehidupan bangunan (`fx/building_life`), dan satwa air (`animals/`) telah dibangun dengan palet diskrit murni (`3–35` warna, `0` `#000000`, `0` semi-alpha).
   - Catatan jujur tentang hewan darat desa (`ambient_animal.gd`): sprite hewan darat seperti ayam/kucing/anjing/domba tidak disimpan di `assets/art/animals/` (folder ini hanya berisi 2 sheet ikan `ikan_pasir.png` & `ikan_perak.png` untuk `ambient_fish.gd`), melainkan pada rig/spritesheet terpisah di luar cakupan folder lingkungan ini.
2. **Peluang Kebersihan `.pck` Opsional (Fase Rilis):**
   - Terdapat **111 berkas PNG kit/cadangan** yang sudah tajam tetapi belum dimuat langsung di 34 scene/skrip (`village_market` 30 file ekstra, `interior/prop_kit` 44 file, `interior/tavern` 18 file, `interior/modular_props` 16 file, serta 4 gambar preview komposit di `fisher`/`fishing_dock`/`pesisir_b`/`rumah_pesisir`). Sebagian merupakan kit dekorasi masa depan (misalnya ekspansi perabotan Rumah Arka / kedai), sehingga tidak perlu dihapus tergesa-gesa; cukup dicatat untuk audit `.pck` rilis akhir.
