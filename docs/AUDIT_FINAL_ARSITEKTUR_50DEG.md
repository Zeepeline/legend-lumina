# Audit Final Arsitektur 50° Ortogonal — 21 Peta Aktif & Batch 5 Sapu Bersih Benteng Kota

**Tanggal:** 2026-12-16  
**Auditor & Eksekutor Batch 5:** `building-batch3b-city` (Continuous Research & Execution Swarm — Siklus 5E)  
**Cakupan:** Pemindaian tuntas seluruh **21 peta luar ruangan aktif** (`godot/maps/*.tscn`), seluruh pemuatan bangunan runtime (`godot/systems/world/continent_sites.gd`, `modular_house.gd`), serta seluruh `.tscn` di `godot/maps/buildings/`.

---

## 1. Ringkasan Eksekutif (100% Cakupan 21 Peta Aktif)

Hasil sapu bersih menyeluruh terhadap seluruh referensi `res://maps/buildings/*.tscn` dan `res://assets/art/buildings/*.png` di 21 peta luar ruangan aktif + `continent_sites.gd`:

1. **Temuan Terakhir yang Masih Off-Angle / Blur di Peta Aktif -> Dieksekusi di Batch 5 (`tools/art/buildings_50deg/build_batch5_final_sweep.lua`, 0 `.py`):**
   - Seluruh **5 aset sistem benteng & menara tembok Kota Lumina** yang dipakai di **5/5 distrik kota** (`kgate`, `kpasar`, `kpermukiman`, `kbawah`, `kakademi`) sebelumnya masih memakai sprite AI lama (`sp_b_citywall_tower.png` memiliki alas heksagon miring *off-angle* & piksel pagar rusak; `sp_b_citywall_{h,v,l,r}.png` buram berbintik dan bentrok gaya dengan `gatehouse` Batch 1 V2).
   - Kelima aset tersebut telah **dirombak 100% in-place pada dimensi persis** menggunakan 1:1 kitbash komponen batu kapur `perm_cathedral`, `acad_main`, & atap piramida `perm_manor` (persis saudara kembar `gatehouse` Batch 1 V2!), lolos Self-Review Gate Visual 3 putaran, dan memiliki **28–66 warna diskrit tajam**.
2. **Aset Struktural Lain yang Terverifikasi Sudah Tajam 50°:**
   - `swamp_ruin_arch.tscn` (dipakai `continent_sites.gd` di landmark `ruins` & `fort`): 3-layer 50° tajam (`38` warna Body, `25` warna TopFade).
   - `sp_b_grand_stairs.png` (`kakademi.tscn`): 50° ortogonal tajam (`13` warna).
   - `bandit_palisade_h.png`, `bandit_palisade_v.png`, `bandit_campfire.png` (`deepwood.tscn` & `continent_sites.gd`): tajam (`29–30` warna).
   - `rumah_pesisir.tscn`, `pesisir_b.tscn`, `fisher.tscn`, `fishing_dock_left.tscn` (`desa_pesisir.tscn`): multi-layer 50° panggung pesisir tajam.
   - `city_founder_statue.tscn` (`kpasar.tscn`): rig patung khusus tajam.
3. **47 berkas `.tscn` di `godot/maps/buildings/` terverifikasi ORPHAN (`0 peta` & `0 skrip`)** — tercatat lengkap di Bagian 4 sebagai kandidat arsip/pembersihan aman di masa depan.

---

## 2. Hasil Eksekusi Batch 5 — Set Benteng & Menara Kota 50° Ortogonal

Skrip Aseprite Lua: `tools/art/buildings_50deg/build_batch5_final_sweep.lua`  
Master `.aseprite`: `tools/art/buildings_50deg/sp_b_citywall_{tower,h,v,l,r}.aseprite`  
Bukti Visual & Warna: `docs/previews/buildings_50deg_batch5/` (`comparison_1to1_fortifications_vs_gatehouse.png`, `*_new.png`, `color_analysis.txt`).

| Aset PNG (In-Place) | Dimensi (px) | Peta Pemakai | Perubahan Utama 50° Ortogonal | Warna Diskrit |
|---|---|---|---|---|
| `sp_b_citywall_tower.png` | `108×176` | `kgate`, `kpasar`, `kpermukiman`, `kbawah`, `kakademi` (**5/5 distrik**) | Hapus alas heksagon miring & pagar rusak -> menara batu kapur datar 50° + pilaster `perm_cathedral` + fondasi batu lumut + 2 celah panah + galeri kayu tajam + jendela gotik biru langit simetris + atap piramida biru-sabak berfinial emas tunggal (`perm_manor`). | **66** |
| `sp_b_citywall_h.png` | `112×116` | `kpasar`, `kpermukiman`, `kbawah`, `kakademi` | Tembok benteng horizontal *seamless-tiling* 112 px: merlon kapur tajam, jalur ronda papan oak, sabuk machicolation kayu, dinding kapur & pilaster simetris (periode 56 px), fondasi batu lumut padat. | **34** |
| `sp_b_citywall_v.png` | `56×140` | `kgate`, `kpasar`, `kpermukiman`, `kbawah`, `kakademi` (**5/5 distrik**) | Tembok samping vertikal *seamless-tiling*: parapet merlon batu kiri-kanan, jalur papan kayu 32 px berdetail paku, penutup muka batu kapur & lumut selatan. | **28** |
| `sp_b_citywall_l.png` | `488×116` | `kgate` (`citywall_l.tscn`) | Tembok sayap kiri Gerbang Selatan menyatu 1:1 dengan `gatehouse.tscn`. | **34** |
| `sp_b_citywall_r.png` | `486×116` | `kgate` (`citywall_r.tscn`) | Tembok sayap kanan Gerbang Selatan menyatu 1:1 dengan `gatehouse.tscn`. | **34** |

---

## 3. Matriks Status Lengkap Seluruh Bangunan Aktif di 21 Peta Luar Ruangan

| Kelompok / Batch | Jumlah Aset / Scene Aktif | Daftar Bangunan / Struktur | Peta Pemakai | Status 50° |
|---|---|---|---|---|
| **Patokan Asli `layered/` & Khusus** | 30+ | `layered_house_arka{,_flip}`, `layered_house_cottage{,_flip}`, `layered_city_inn`, `layered_acad_main_hall`, `layered_noble_manor`, `layered_balai_dewan`, `layered_cathedral`, `layered_mausoleum`, `layered_caravan_station`, `layered_village_{ranch,barn,well}`, `layered_market_pavilion`, `layered_stall_{food,weapon,butcher,scroll,potion}`, `layered_kbw_{blacksmith,carpenter,warehouse,arena,mine}`, `layered_lake_temple_shrine`, `layered_meadow_cave_entrance`, `layered_bandit_{leader_tent,hut,tower}`, `rumah_pesisir`, `pesisir_b`, `fisher`, `fishing_dock_left`, `swamp_ruin_arch`, `city_founder_statue`, `sp_b_grand_stairs`, `bandit_palisade_{h,v}` | Seluruh 21 peta + `continent_sites.gd` | **Lulus (Patokan)** |
| **Batch 1 V2** (`build_batch1_v2_handcrafted.lua`) | 8 | `gatehouse` (+ `sp_b_gatehouse.png`), `gar_hall`, `gar_barracks`, `gar_barracks2`, `barak_bayaran`, `garden_shed`, `well`, `covered_well` | `kgate`, `kpermukiman`, `kbawah`, `river`, `ibu_kota` | **Lulus** |
| **Batch 2 V2 Akademi** (`build_batch2_v2_handcrafted.lua`) | 10 | `bld_{main,library,canteen,clinic,forge,house,lab,greenhouse,lab_glass}`, `student_center` | `kakademi` | **Lulus** |
| **Batch 3A Pedesaan** (`building-audit-batch3`) | 5 scene (4 desain) | `windmill`, `layered_village_mill` (rotor di bawah `Roof`), `house_a`, `house_b`, `house_c` | `village`, `meadow`, `river`, `lake`, `desa_pertanian`, `continent_sites.gd` | **Lulus** |
| **Batch 3B Kota** (`build_batch3b_city_handcrafted.lua`) | 9 scene (6 desain) | `wide_townhouse{,_flip}`, `corner_l_house{,_flip}`, `industrial_row{,_flip}`, `city_service_inn`, `city_service_bakery`, `city_service_apothecary` | `kgate`, `kpasar`, `kpermukiman`, `kbawah` | **Lulus** |
| **Batch 4A Bangunan Kota Sisa** (`building-audit-batch3`) | 3+ | `city_basic_shop`, `city_basic_townhouse`, `city_service_carpenter` | `kgate`, `kpasar`, `kpermukiman` | **Tercakup Batch 4A** |
| **Batch 4B-1 `ModularHouse`** (`flowchart-interaktif`) | 62 instansi (`5` varian) | `modular_house.tscn` / `modular_house.gd` (`city_row_1..5` + kanopi/papan toko 50°) | `kpasar` (26), `kbawah` (19), `kpermukiman` (13), `kgate` (4) | **Tercakup Batch 4B-1** |
| **Batch 4B-2 Ornamen & Tenda** (`worldbuilding-mcp`) | 5 | `fountain` (+ `ibu_kota` `fountain.png`), `acad_fountain`, `star_pond`, `yard_pergola` (2-layer), `camp_tent` | `ibu_kota`, `road`, `kgate`, `kpermukiman`, `kbawah`, `river` | **Tercakup Batch 4B-2** |
| **Batch 5 Sapu Bersih Benteng Kota** (`build_batch5_final_sweep.lua`) | 5 aset (`citywall_l/r` + 3 tekstur peta) | `sp_b_citywall_tower`, `sp_b_citywall_h`, `sp_b_citywall_v`, `sp_b_citywall_l`, `sp_b_citywall_r` | `kgate`, `kpasar`, `kpermukiman`, `kbawah`, `kakademi` | **Lulus (Batch 5)** |

**Kesimpulan Cakupan:** **0 bangunan/struktur aktif tertinggal** di luar 9 kelompok terkelola di atas across seluruh 21 peta luar ruangan + klaster `continent_sites.gd`!

---

## 4. Daftar 47 Scene Bangunan Orphan (`0 Peta` & `0 Skrip`) — Aman Diarsipkan

Scene berikut ada di `godot/maps/buildings/` tetapi **tidak direferensikan oleh satu pun peta (`godot/maps/*.tscn`) maupun skrip (`godot/systems/`, `godot/core/`)**:

- **Digantikan versi `layered_*` atau Batch 2 Akademi (22 file):**
  `acad_dorm.tscn`, `acad_gate.tscn`, `acad_greenhouse.tscn`, `academy.tscn`, `arena_hall.tscn`, `balai_dewan.tscn`, `cathedral.tscn`, `city_academy_dorm.tscn`, `city_academy_gate.tscn`, `city_academy_library.tscn`, `city_academy_main.tscn`, `market_pavilion.tscn`, `market_stall.tscn`, `mausoleum.tscn`, `mine_entrance.tscn`, `noble_manor.tscn`, `stall_butcher.tscn`, `stall_food.tscn`, `stall_potion.tscn`, `stall_scroll.tscn`, `stall_weapon.tscn`, `tavern.tscn`.
- **Digantikan `modular_house.tscn` atau prototipe lama (15 file):**
  `city_house_1.tscn`, `city_house_2.tscn`, `city_house_3.tscn`, `city_house_4.tscn`, `city_house_5.tscn`, `house_brown.tscn`, `house_proto.tscn`, `house_red.tscn`, `house_thatch.tscn`, `house_thatch_flip.tscn`, `house_thatch_l.tscn`, `house_thatch_l_flip.tscn`, `blacksmith.tscn`, `blacksmith_thatch.tscn`, `blades.tscn`.
- **Kandidat tidak terpasang di peta aktif (9 file):**
  `city_basic_stable.tscn`, `city_basic_warehouse.tscn`, `city_fountain_landmark.tscn`, `fishing_dock.tscn`, `gar_pen.tscn`, `gar_stable.tscn`, `prison_block.tscn`, `swamp_hermit_hut.tscn`, `watermill.tscn`.
- **Pertahankan sebagai sumber komponen kitbash (1 file):**
  `layered_dairy_house.tscn` (aset `dairy_house_*` dipakai aktif sebagai bahan baku 1:1 etalase toko).
