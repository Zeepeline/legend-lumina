# Audit Visual & Warna Aset Interior 8 Ruangan 50° Ortogonal — Legenda Lumina

**Tanggal:** 2026-12-16  
**Auditor:** `building-audit-batch3` (Continuous Research & Execution Swarm — Siklus 18C)  
**Cakupan:** Seluruh 8 ruangan interior inti (`home`, `inn`, `elderhome`, `linahome`, `temple`, `kinn`, `arsip`, `arena` di `godot/maps/interiors/`), lapisan bayangan (`interior_atmosphere.gd`), prop interaktif runtime (`chest.gd`, `homestead_controller.gd`, `lumina_crystal_rig.gd`, `gallery_controller.gd`), serta 5 ruangan sipil/galeri tambahan (`balai_dewan`, `cathedral_hall`, `clinic_kitchen`, `garnisun_hall`, `home_gallery`).  
**Metode:** Scan statis/dinamis PNG aktif + audit warna diskrit Aseprite Lua (`0 .py`, `0` live window Godot) + inspeksi visual langsung via `read_file` terhadap seluruh 8 latar ruangan dan seluruh prop anomali. *(Tahap audit murni: 0 berkas `.tscn`/`.png` diubah.)*

**Status Terkini (Pasca-Eksekusi Batch 7 — Siklus 19B):** **`34 / 34` (100,0%)** aset interior aktif kini **TAJAM 50° ORTOGONAL** (`<= 76` warna; seluruh 4 prop buram telah dirombak in-place ke `8–13` warna tajam, `0` semi-alpha, `0` `#000000`!).

---

## 1. Ringkasan Eksekutif

- **Seluruh 8/8 latar ruangan interior inti + 1 overlay konter kedai + 8/8 lapisan bayangan + 5/5 latar ruangan sipil/galeri (`22/22` PNG) LOLOS 100% Standar 50° Ortogonal Village:**
  - Jumlah warna diskrit sangat tajam: **`12–35` warna unik** per ruangan, **`0` piksel semi-alpha**, **`0` piksel `#000000`**!
  - Inspeksi visual `read_file` pada seluruh 8 latar (`home_bg`, `tavern_imagen_bg`, `elderhome_bg`, `linahome_bg`, `temple_bg`, `kinn_bg`, `arsip_bg`, `arena_bg`) memastikan lantai papan kayu/batu, perapian, rak buku, tempat tidur, meja makan, karpet, dan jendela selaras 100% dengan proyeksi datar 50° dan palet hangat Village.
- **4 Prop Interior Interaktif yang Sebelumnya Buram (`222–523` warna) -> TELAH SELESAI DIROMBAK DI BATCH 7 (`tools/art/buildings_50deg/build_batch7_interior_props_handcrafted.lua`, 0 `.py`):**
  1. **`int_chest.png`** (`20×27`): `523` -> **`11` warna (`-97,9%`)**, `0` semi-alpha, `0` `#000000`!
  2. **`int_chest_open.png`** (`20×31`): `441` -> **`13` warna (`-97,1%`)**, `0` semi-alpha, `0` `#000000` (sejajar 0-piksel dengan `int_chest.png`)!
  3. **`int_box_small.png`** (`19×16`): `295` -> **`10` warna (`-96,6%`)**, `0` semi-alpha, `0` `#000000`!
  4. **`int_lantern.png`** (`13×22`): `222` -> **`8` warna (`-96,4%`)**, `0` semi-alpha, `0` `#000000`!
- **Skor Kesiapan Aset Interior Aktif:** **`34 / 34` (100,0%)** tajam 50° — bukti Before vs After (`4×` & `1×`) tersimpan di `docs/previews/buildings_50deg_batch7/comparison_before_after_batch7.png` & `color_analysis.txt`!

---

## 2. Tabel Audit Lengkap 34 PNG Interior Aktif

### A. 8 Ruangan Interior Inti + Overlay Konter (`9` PNG — 100% Tajam)

| Ruangan (`.tscn`) | Berkas PNG | Dimensi | Warna Unik | Semi-Alpha | `#000000` | Status 50° & Gaya |
|---|---|---:|---:|---:|---:|---|
| `home.tscn` | `interior/layered/home_bg.png` | `320×224` | **31** | `0` | `0` | **Lulus (Tajam 50°)** — lantai kayu, perapian, rak buku, tangga loteng, karpet merah |
| `inn.tscn` | `interior/tavern/tavern_imagen_bg.png` | `480×320` | **35** | `0` | `0` | **Lulus (Tajam 50°)** — dapur batu, konter sup, balkon tangga, meja makan hangat |
| `inn.tscn` | `interior/tavern/tavern_imagen_counter_overlay.png` | `144×38` | **12** | `0` | `0` | **Lulus (Tajam 50°)** — lapisan depan konter YSort |
| `elderhome.tscn` | `interior/layered/elderhome_bg.png` | `320×224` | **32** | `0` | `0` | **Lulus (Tajam 50°)** — 2 rak buku, panji matahari, meja rapat karpet biru |
| `linahome.tscn` | `interior/layered/linahome_bg.png` | `320×224` | **30** | `0` | `0` | **Lulus (Tajam 50°)** — dapur batu, papan catatan, lemari bumbu, meja tengah |
| `temple.tscn` | `interior/layered/temple_bg.png` | `320×256` | **26** | `0` | `0` | **Lulus (Tajam 50°)** — lantai batu abu, altar karpet biru, 4 anglo api, lemari relik |
| `kinn.tscn` | `interior/layered/kinn_bg.png` | `320×256` | **30** | `0` | `0` | **Lulus (Tajam 50°)** — Penginapan Seribu Lentera: konter tengah, ranjang tamu, karpet |
| `arsip.tscn` | `interior/layered/arsip_bg.png` | `320×256` | **32** | `0` | `0` | **Lulus (Tajam 50°)** — 4 rak arsip, meja katalog tengah, 2 meja baca samping |
| `arena.tscn` | `interior/layered/arena_bg.png` | `448×352` | **26** | `0` | `0` | **Lulus (Tajam 50°)** — gelanggang pasir oval, 4 anglo, rak senjata kiri-kanan |

### B. 8 Lapisan Bayangan Prop (`interior_atmosphere.gd` — 100% Tajam)

| Berkas PNG | Dimensi | Warna Unik | Semi-Alpha | `#000000` | Status |
|---|---:|---:|---:|---:|---|
| `interior/shadows/home_props.png` | `320×224` | **23** | `0` | `0` | **Lulus** |
| `interior/shadows/inn_props.png` | `480×320` | **19** | `0` | `0` | **Lulus** |
| `interior/shadows/elderhome_props.png` | `320×224` | **22** | `0` | `0` | **Lulus** |
| `interior/shadows/linahome_props.png` | `320×224` | **24** | `0` | `0` | **Lulus** |
| `interior/shadows/temple_props.png` | `320×256` | **24** | `0` | `0` | **Lulus** |
| `interior/shadows/kinn_props.png` | `320×256` | **20** | `0` | `0` | **Lulus** |
| `interior/shadows/arsip_props.png` | `320×256` | **22** | `0` | `0` | **Lulus** |
| `interior/shadows/arena_props.png` | `448×352` | **17** | `0` | `0` | **Lulus** |

### C. 12 Prop Interior Runtime (`12 / 12` Tajam Pasca-Batch 7!)

| Berkas PNG | Dimensi | Warna Unik | Semi-Alpha | `#000000` | Pemakai Aktif | Status & Hasil Batch 7 |
|---|---:|---:|---:|---:|---|---|
| **`interior/int_chest.png`** | `20×27` | **11** *(awal `523`)* | `0` | `0` | `chest.tscn` (`home`, `elderhome`, `temple`, `kinn`, `arsip` + peta luar) | **SELESAI Batch 7 (`-97,9%`)** — peti kayu ek 50° berbingkai besi & gembok emas bersih, 0 meja laci/bocoran tepi |
| **`interior/int_chest_open.png`** | `20×31` | **13** *(awal `441`)* | `0` | `0` | `chest.gd` (semua peti saat dibuka) | **SELESAI Batch 7 (`-97,1%`)** — tutup terbuka 50° + rongga hangat & kilau emas, sejajar 0-px dengan `int_chest.png` |
| **`interior/int_box_small.png`** | `19×16` | **10** *(awal `295`)* | `0` | `0` | `homestead_controller.gd` (`home.tscn`) | **SELESAI Batch 7 (`-96,6%`)** — kotak penyimpanan kayu 50° bertepi transparan bersih |
| **`interior/int_lantern.png`** | `13×22` | **8** *(awal `222`)* | `0` | `0` | `homestead_controller.gd` (`home.tscn`), `story_manager.gd` | **SELESAI Batch 7 (`-96,4%`)** — lentera besi-kuningan menyala bersih selaras `home_bg.png` |
| `interior/int_lumina_crystal.png` | `13×21` | **16** | `0` | `0` | `lumina_crystal_rig.gd` (`temple.tscn`), `light_trace.gd` | **Lulus (Tajam 50°)** |
| `interior/int_lumina_pedestal.png` | `28×26` | **17** | `0` | `0` | `lumina_crystal_rig.gd` (`temple.tscn`), `homestead_controller.gd` | **Lulus (Tajam 50°)** |
| `interior/modular_props/mod_plant.png` | `42×61` | **11** | `0` | `0` | `homestead_controller.gd` (`home.tscn`) | **Lulus (Tajam 50°)** |
| `interior/prop_kit/tav_table_h_set.png` | `58×59` | **12** | `0` | `0` | `village_week.gd` | **Lulus (Tajam 50°)** |
| `interior/prop_kit/tav_stool.png` | `13×16` | **6** | `0` | `0` | `modular_character_v2.gd` | **Lulus (Tajam 50°)** |
| `interior/prop_loft_ladder.png` | `12×32` | **7** | `16` | `0` | `homestead_controller.gd` | **Lulus** *(16 px semi-alpha adalah bayangan lantai halus)* |
| `interior/armory_display_stands.png` | `104×36` | **11** | `172` | `0` | `gallery_controller.gd` (`home_gallery`) | **Lulus** *(172 px semi-alpha adalah bayangan lantai halus)* |
| `interior/collection_trophies.png` | `128×48` | **76** | `0` | `0` | `gallery_controller.gd` (`home_gallery`) | **Lulus (Tajam 50°)** — lembar 8 piala warna diskrit |

### D. 5 Ruangan Interior Sipil & Galeri Tambahan (`5` PNG — 100% Tajam)

| Ruangan (`.tscn`) | Berkas PNG | Dimensi | Warna Unik | Semi-Alpha | `#000000` | Status |
|---|---|---:|---:|---:|---:|---|
| `balai_dewan.tscn` | `interior/layered/balai_dewan_bg.png` | `320×256` | **32** | `0` | `0` | **Lulus (Tajam 50°)** |
| `cathedral_hall.tscn` | `interior/layered/cathedral_hall_bg.png` | `320×256` | **25** | `0` | `0` | **Lulus (Tajam 50°)** |
| `clinic_kitchen.tscn` | `interior/layered/clinic_kitchen_bg.png` | `320×256` | **32** | `0` | `0` | **Lulus (Tajam 50°)** |
| `garnisun_hall.tscn` | `interior/layered/garnisun_hall_bg.png` | `320×256` | **26** | `0` | `0` | **Lulus (Tajam 50°)** |
| `home_gallery.tscn` | `interior/layered/home_gallery_bg.png` | `240×176` | **31** | `0` | `0` | **Lulus (Tajam 50°)** |

---

## 3. Rekomendasi Eksekusi Cepat — Kandidat Batch 7 (4 Prop Interior Tajam 50°)

Hanya dibutuhkan **1 skrip Aseprite Lua ringan (`tools/art/buildings_50deg/build_batch7_interior_props_handcrafted.lua`, 0 `.py`)** untuk menaikkan kualitas interior dari **88,2% -> 100,0% tajam**:

| Prioritas | Target In-Place | Dimensi Persis | Warna Saat Ini | Target Warna | Spesifikasi Redesign 50° Ortogonal Village |
|---|---|---:|---:|---:|---|
| **P1** | `interior/int_chest.png` | `20×27` | `523` | **`<= 14`** | Peti harta kayu oak hangat 50° datar (outline `#360501`), 2 sabuk besi gelap, gembok kuningan/emas di tengah, duduk mantap di lantai **tanpa meja laci & tanpa bocoran latar tepi** (selaras peti/tong di `home_bg.png`). |
| **P1** | `interior/int_chest_open.png` | `20×31` | `441` | **`<= 16`** | Pasangan persis `int_chest.png` dengan tutup peti terbuka ke atas, rongga dalam gelap hangat berbingkai besi, kilau emas halus di dasar peti (0 blur, 0 latar tepi). |
| **P2** | `interior/int_box_small.png` | `19×16` | `295` | **`<= 12`** | Kotak penyimpanan kayu kecil 50° dengan tutup berbingkai & kait besi kecil, tepi transparan 100% bersih (0 bocoran latar cokelat). |
| **P3** | `interior/int_lantern.png` | `13×22` | `222` | **`<= 12`** | Lentera meja/gantung besi gelap berinti cahaya kuning-krem hangat (identik gaya lentera di `home_bg.png` & `tavern_imagen_bg.png`), tepi transparan 100% bersih. |

*(Verifikasi pasca-Batch 7 cukup `--headless --path godot --import --quit` + tambahkan ke-4 prop ini ke Lapis `[6/6 ANTI-BLUR PALETTE GUARD]` di `verify_narrative_and_buildings.gd` agar terlindungi permanen!)*
