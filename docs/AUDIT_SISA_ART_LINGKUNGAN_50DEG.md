# Audit Sisa Art Lingkungan Non-Karakter — 50° Ortogonal (Siklus 23A → Tuntas Siklus 31C)

**Tanggal Audit Awal:** 2026-12-16 | **Pembaruan Final (Batch 8A & 8B):** 2026-12-17  
**Pelaksana:** `building-batch3b-city` (Aseprite Lua + `grep` referensi, **0 `.py`**, 0 live `opengl3`)  
**Status Mutakhir:** **0 aset lingkungan aktif blur tersisa** — seluruh 5 sheet pohon rawa (Batch 8A, `453–515 -> 19` warna) dan lantai distrik Akademi `gnd_kakademi_custom.png` (Batch 8B, `1.189 -> 28` warna) sudah selesai dipoles, lolos Self-Review Gate Visual, dan lolos impor + probe headless Godot 4.7.2 (`failures=0`).  
**Cakupan:** 938 PNG di `godot/assets/art/{academy,bridges,buildings,ground,interior,nature,props,swamp,transport,world}` (sprite karakter/musuh/NPC/UI/ikon/VFX/hero/monsters/animals/fx dikecualikan).  
**Metode:** (1) kumpulkan semua path `assets/art/*.png` dari 21+ peta `godot/maps/*.tscn`, seluruh `maps/buildings/*.tscn`, & `godot/systems/world/*.gd` + `godot/core/*.gd` (path penuh + path relatif `props/…`, `nature/…`, dst.); (2) hitung warna unik (`alpha > 0`) tiap PNG yang "aktif"; (3) **verifikasi silang pemanggil sebenarnya** untuk setiap kandidat blur (`grep -F` di seluruh `godot/`), karena pemindaian awal juga menangkap 47 scene orphan.

> [!NOTE]
> Angka "aktif" di tabel §1 bersifat **batas atas** (memasukkan referensi dari 47 scene orphan di `maps/buildings/` & `tools/build_world_assets.gd`). Koreksi pemanggil sebenarnya ada di §2.

---

## 1. Tabel per Folder (PNG Dipindai)

| Folder | Total PNG | "Aktif" (batas atas) | Tajam `<=64` w | Sedang `65..100` w | Blur `>100` w (mentah) |
|---|---|---|---|---|---|
| `academy/` (+`student_center`) | 43 | 31 | 30 | 0 | 1 (`bld_lab` 110 — komposit Batch 2, lolos) |
| `bridges/` | 2 | 2 | 2 | 0 | 0 |
| `buildings/` (root) | 83 | 69 | 45 | 2 | 22 (lihat §2) |
| `buildings/layered/` | 224 | 224 | 219 | 5 (`65..76`) | **0** |
| `buildings/{bandit_camp,fisher,fishing_dock,pesisir_b,rumah_pesisir,village_utilities}` | 69 | 54 | 54 | 0 | 0 |
| `buildings/{prototypes,village_market,watermill}` | 63 | 0 | 0 | 0 | 0 (tidak dipakai) |
| `ground/` | 30 | 5 | 2 (`gnd_kakademi_custom` 28 w) | 2 | 1 (`lumina_tileset` — tileset dasar Sprout, jangan disentuh) |
| `interior/**` | 118 | 23 | 22 | 1 | 0 |
| `nature/` | 134 | 122 | 122 (5 sheet rawa 19 w) | 0 | **0** |
| `props/**` | 120 | 105 | 105 | 0 | 0 |
| `swamp/` | 47 | 11 | 11 | 0 | 0 |
| `transport/`, `world/encounters/` | 12 | 9 | 9 | 0 | 0 |
| **Total** | **938** | **655** | **621** | **10** | **0 aset aktif blur tersisa** (21 orphan + 2 komposit lolos + 1 tileset dasar) |

---

## 2. Koreksi Pemanggil Nyata atas 30 Kandidat "Blur"

| Kelompok | Berkas | Warna | Pemanggil Sebenarnya | Status |
|---|---|---|---|---|
| **A. Orphan murni (21 berkas)** | `sp_b_academy`, `sp_b_tavern`, `sp_b_gar_barracks`*, `sp_b_acad_dorm`*, `sp_b_noble_manor`, `sp_b_gar_stable`, `sp_b_acad_greenhouse`, `sp_b_cathedral`, `sp_b_balaiDewan`*, `sp_b_prison_block`, `sp_b_gar_pen`, `sp_b_stall_{butcher,weapon,scroll,potion,food}`, `sp_b_mine_entrance`, `sp_b_mausoleum`, `sp_b_i_market`, `sp_b_acad_gate`, `sp_city_academy_kit` | `803 – 26.682` | Hanya scene orphan (`academy.tscn`, `tavern.tscn`, `stall_*.tscn`, `city_academy_*.tscn`, dst.) + `tools/build_world_assets.gd`. **0 peta aktif.** | Aman diarsipkan. (*) 3 berkas masih tercantum sebagai **fallback** `BASE_TEXTURES[10, 11, 13]` di `modular_house.gd`; ke-62 instansi kota memakai `base_variant 5..9` -> `city_row_1..5` (2-layer), jadi fallback tidak pernah tampil. |
| **B. Komposit hasil Batch 1–2 (lolos)** | `sp_b_gatehouse.png` (`ibu_kota`), `academy/bld_lab.png` (`kakademi`) | `103`, `110` | Komposit hand-crafted Batch 1 V2 / Batch 2 V2 (layer asalnya 38–110 w, kitbash 1:1). | Lolos (kompleksitas batu kapur/kaca, bukan blur resize). |
| **C. Aktif nyata — Batch 8A (SELESAI)** | `nature/tree_tall_swamp_sheet`, `_v2_sheet`, `_v3_sheet`, `_v4_sheet`, `_young_sheet` | `453–515 → 19` | `sprout_tree.gd` -> `swamp.tscn`, `deepwood.tscn`, `forest.tscn` (kategori pohon rawa/hutan). | **SELESAI (Siklus 30A–31C):** 5 sheet dipoles ke 19 warna diskrit tajam (`0` `#000000`, `0` semi-alpha), anatomi klaster daun `tree_tall_sheet.png` + sulur lumut sinkron 8 frame, ukuran kanvas identik (`512×124` / `384×92`). Bukti: `docs/previews/buildings_50deg_batch8a/`. Probe: `BATCH8A_PROBE_DONE failures=0`. |
| **D. Aktif nyata — Batch 8B (SELESAI)** | `ground/gnd_kakademi_custom.png` (`1408×992`) | `1.189 → 28` | `kakademi.tscn` (`GroundSprite`, lantai dasar distrik Akademi). | **SELESAI (Siklus 31C):** hijau neon `#72e521` diselaraskan ke rumput hangat Desa/Kota (`gnd_kpasar`/`gnd_kgate`), plaza oranye-persik -> batu kapur krem hangat, cobble abu hangat, bunga & medali emas kompas utuh (`28` warna, `0` `#000000`, `0` semi-alpha, geometri `1408×992` 100% utuh). Bukti: `docs/previews/buildings_50deg_batch8b/`. Probe: `BATCH8B_PROBE_DONE failures=0`. |
| **E. Tileset dasar (jangan disentuh)** | `ground/lumina_tileset.png` (`256×304`) | `386` | `lumina_overworld.tres`, `coastal_shore.gd` — fondasi tanah semua wilayah luar. | Gaya tileset Sprout asli; penurunan warna berisiko memutus 24 peta -> **tidak direkomendasikan**. |

Seluruh sisa folder (`layered/` 224 berkas, `nature/` 122 aktif, `ground/` aktif non-tileset-dasar, `props/**`, `swamp/`, `interior/**`, `transport/`, `world/encounters/`, `bridges/`, bagian `buildings/*` non-orphan) **100% tajam `<= 76` warna**; **0 aset lingkungan aktif blur tersisa**.

---

## 3. Daftar Prioritas & Status Eksekusi Batch 8

| # | Kandidat | Peta Terdampak | Eksekusi & Hasil (0 `.py`, Aseprite Lua) | Status |
|---|---|---|---|---|
| 1 | 5 sheet pohon rawa `tree_tall_swamp{,_v2,_v3,_v4,_young}_sheet.png` (`512×124` / `384×92`, 8 frame) | `swamp`, `deepwood`, `forest` | `tools/art/buildings_50deg/build_batch8a_swamp_trees_handcrafted.lua` -> 5 `.aseprite` + 5 `.png` in-place (`453–515 -> 19` warna, 0 `#000000`, 0 semi-alpha), `BATCH8A_PROBE_DONE failures=0`. | **SELESAI** |
| 2 | `ground/gnd_kakademi_custom.png` (`1408×992`) | `kakademi` | `tools/art/buildings_50deg/build_batch8b_kakademi_ground.lua` -> `.aseprite` + `.png` in-place (`1.189 -> 28` warna, 0 `#000000`, 0 semi-alpha, 100% geometri utuh), `BATCH8B_PROBE_DONE failures=0`. | **SELESAI** |
| 3 | Pembersihan fallback `modular_house.gd` `BASE_TEXTURES[10..13]` | `kpasar`, `kbawah`, `kpermukiman`, `kgate` | Opsional (kebersihan arsip): ganti 3 referensi fallback tak terpakai lalu arsipkan 21 PNG orphan di §2-A. | Opsional (0 efek visual) |

---

## 4. Polish `sp_b_gar_dummy.png` (Tugas 1)

`tools/art/buildings_50deg/build_batch6b_final_props_handcrafted.lua` diperbarui: kepala goni **oval organik** (elips `rx 4,7 / ry 5,0`), bahu melandai & pinggang ramping, ikatan tali leher, lengan goni meruncing dengan **rumbai jerami** di kedua ujung, serta rumbai jerami di tepi bawah baju — **10 warna** tajam, outline `#360501`, 0 semi-alpha. Bukti: `docs/previews/buildings_50deg_batch6b/comparison_before_after_batch6b.png` & `sp_b_gar_dummy_after.png`.
