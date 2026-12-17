# Audit Prop Struktur & Dekorasi Kota/Desa 50° — 127 / 127 (100% Tajam 50°)

**Tanggal Audit & Eksekusi:** 2026-12-16  
**Pelaksana:** `building-batch3b-city` (Continuous Research & Execution Swarm — Siklus 8E & 11A)  
**Cakupan:** Pemindaian otomatis jumlah warna diskrit (via Aseprite Lua, **0 `.py`**) terhadap seluruh **127 aset PNG prop struktur & dekorasi buatan manusia aktif** di 15 peta utama (`village`, `desa_pertanian`, `desa_rempah`, `desa_ternak`, `desa_pesisir`, `kgate`, `kpasar`, `kpermukiman`, `kbawah`, `kakademi`, `ibu_kota`, `meadow`, `river`, `road`, `lake`).

---

## 1. Status Akhir Audit — 127 / 127 (100,0%) Tajam 50° (`<= 40` Warna!)

| Tahap | Tajam `<= 40` warna | Blur `> 100` warna | Persentase Tajam |
|---|---|---|---|
| **Sebelum Batch 6** | `113 / 127` | `14` (`187–1.914` warna) | `89,0%` |
| **Pasca Batch 6 (5 prop terburuk)** | `118 / 127` | `9` (`187–756` warna) | `92,9%` |
| **Pasca Batch 6B (9 prop terakhir)** | **`127 / 127`** | **`0`** | **`100,0%`** |

---

## 2. Batch 6 — 5 Prop Struktur Garnisun & Akademi Terburuk (`tools/art/buildings_50deg/build_batch6_props_handcrafted.lua`)

Bukti Visual & Warna: `docs/previews/buildings_50deg_batch6/` (`comparison_before_after_batch6.png`, `color_analysis.txt`).

| Aset PNG (In-Place) | Dimensi | Peta Pemakai | Sebelum | Sesudah | Reduksi | Ringkasan Perbaikan 50° |
|---|---|---|---|---|---|---|
| `sp_b_gar_supply.png` | `64×61` | `kgate`, `kbawah` | `1.914` | **23** | **-98,8%** | Peti X-brace, 2 karung goni, tong cincin besi, & panji Garnisun merah-biru. |
| `sp_b_gar_rack.png` | `64×56` | `kgate` | `1.755` | **13** | **-99,3%** | Rak kayu 50° berisi 3 tombak, 1 halberd, & 2 pedang bergagang emas rapi. |
| `sp_b_gar_barricade.png` | `72×48` | `kgate` | `1.613` | **10** | **-99,4%** | Barikade 5 patok kayu runcing datar 50° (0 miring off-angle), 5 karung pasir, & tiang gantung. |
| `sp_b_gar_hayrack.png` | `76×45` | `kgate` | `1.137` | **18** | **-98,4%** | Naungan kayu bakar + jerami beratap terakota datar 50° + rak tombak & pedang rapi. |
| `sp_b_acad_crates.png` | `46×30` | `kgate`, `kbawah` | `927` | **12** | **-98,7%** | Keranjang 2 gulungan perkamen bersegel, 2 peti + catatan terbuka, & tong besi. |

---

## 3. Batch 6B — Sapu Bersih 9 Prop Struktur & Pelatihan Terakhir (`tools/art/buildings_50deg/build_batch6b_final_props_handcrafted.lua`)

Bukti Visual & Warna: `docs/previews/buildings_50deg_batch6b/` (`comparison_before_after_batch6b.png`, `color_analysis.txt`).

| Aset PNG (In-Place) | Dimensi | Peta Pemakai | Sebelum | Sesudah | Reduksi | Ringkasan Perbaikan 50° |
|---|---|---|---|---|---|---|
| `sp_b_gar_target.png` | `27×42` | `kgate` | `756` | **10** | **-98,7%** | Sasaran panah jerami bullseye merah-krem tajam + tripod kayu oak 50° + palang belakang. |
| `sp_b_gar_target3.png` | `32×42` | `kgate` | `734` | **10** | **-98,6%** | Sasaran panah 50° + 3 anak panah berbulu merah tertancap rapi (varian B). |
| `sp_b_gar_target2.png` | `30×43` | `kgate` | `715` | **10** | **-98,6%** | Sasaran panah 50° + 3 anak panah berbulu merah tertancap rapi (varian A). |
| `sp_b_gar_dummy.png` | `30×45` | `kgate` | `641` | **9** | **-98,6%** | Boneka latihan goni membulat organik, jahitan X, tali pinggang, & alas silang kayu. |
| `sp_b_gar_shields.png` | `22×31` | `kgate` | `542` | **8** | **-98,5%** | Rak kayu berisi 2 perisai bundar papan oak berbingkai & tonjolan baja tengah. |
| `sp_b_acad_lamp.png` | `13×65` | `kakademi` | `416` | **7** | **-98,3%** | Lampu jalan besi tempa Akademi 50° dengan sangkar lentera berpendar emas hangat. |
| `sp_b_gar_bag.png` | `18×38` | `kgate` | `389` | **8** | **-97,9%** | Tiang kayu latihan dengan palang gantung & karung tinju goni gembung 50°. |
| `sp_b_acad_cypress.png` | `14×35` | `kpermukiman` | `343` | **8** | **-97,7%** | Pot terakota Village + tajuk cemara hias hijau berklaster organik rimbun. |
| `academy/terrace_front.png` | `346×52` | `kakademi` | `187` | **9** | **-95,2%** | Teras batu kapur & balustrade Akademi dikuantisasi tajam 9 warna Village (geometri bukaan tangga 100% utuh). |

---

## 4. Verifikasi Akhir

- **Scan ulang 127 prop aktif (Aseprite Lua):** `total=127 gt100=0 (65..100)=0 le64=127` (**max = 40 warna**, **0 prop blur tersisa di seluruh 21 peta aktif!**).
- **Godot Headless Import & Probe:** `--headless --path godot --import --quit` + `probe_batch6b.gd` memuat seluruh 9 prop Batch 6B + `kgate.tscn`, `kpermukiman.tscn`, & `kakademi.tscn` dengan **`BATCH6B_PROBE_DONE failures=0`**.
