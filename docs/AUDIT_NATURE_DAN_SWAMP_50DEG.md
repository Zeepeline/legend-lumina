# Audit Final `godot/assets/art/nature/` & `godot/assets/art/swamp/` (50° & Palet Diskrit)

**Tanggal:** 2026-12-16 (Siklus 44B)  
**Metode:** Pemindaian *read-only* berbasis **Aseprite CLI Lua** (`0` skrip `.py`, `0` jendela Godot *live*) terhadap seluruh berkas `.png` di `godot/assets/art/nature/` dan `godot/assets/art/swamp/`, dipadukan dengan pemindaian referensi aktif di seluruh `godot/{maps,systems,core,data,ui,tools}`.

---

## 1. Ringkasan Eksekutif

| Metrik Audit | `nature/` | `swamp/` | Total Gabungan | Status |
|---|---:|---:|---:|---|
| **Total PNG Dipindai** | 134 | 47 | **181** | 100% teraudit |
| **Aset Aktif di Game (`maps`/`systems`/`core`/`data`)** | 123 | 11 | **134** | **134/134 tajam (`100%`)** |
| **Tajam (`<= 64` warna diskrit)** | 131 | 47 | **178** | Maks tajam: `54w` (`wild_birds.png`) |
| **Menengah (`65..100` warna)** | 0 | 0 | **0** | Bersih |
| **Blur / Gradasi (`> 100` warna)** | 3 | 0 | **3** | **0 aktif** (semua salinan statis *legacy* tidak dipakai) |
| **Piksel Hitam Murni (`#000000`)** | 0 | 0 | **0** | **100% bebas `#000000`** |
| **Piksel Semi-Alpha (`0 < a < 255`)** | 38 | 0 | **38** | Semua tajam (`7–21w`, bayangan kontak tanah yang disengaja) |

> [!TIP]
> **Kesimpulan Batch 9B:** **TIDAK ADA kandidat Batch 9B untuk aset aktif!** Seluruh **134 / 134** aset alam & rawa yang dipakai di 21 peta dan skrip `systems/` sudah 100% tajam (`2–54` warna diskrit) dan `0` piksel `#000000`. Seluruh **47 / 47** aset di `godot/assets/art/swamp/` juga 100% tajam (`2–44w`, `0` `#000000`, `0` semi-alpha).

---

## 2. Rincian Per Kategori (181 PNG)

| Kategori | Total | Aktif | Tajam (`<=64w`) | `>100w` | Semi-Alpha | Rentang Warna (Puncak) |
|---|---:|---:|---:|---:|---:|---|
| `nature/tree_*` (pohon & *sheet* angin) | 56 | 52 | 53 | **3** (non-aktif) | 0 | `6..54w` aktif (`tree_stump_sheet.png`: `48w`; 3 statis non-aktif `453..1.925w`) |
| `nature/grass_*`, `clutter_*`, `reed_*` | 41 | 38 | 41 | 0 | 30 | `3..21w` (`reed_cattail_swamp.png`: `21w`) |
| `nature/rock_*` (batu & tebing kecil) | 17 | 15 | 17 | 0 | 8 | `6..11w` (`rock_grassy_crag.png`: `11w`) |
| `nature/bush_*` (semak & beri) | 14 | 12 | 14 | 0 | 0 | `5..11w` (`bush_berry.png`: `11w`) |
| `nature/forage_*` (bahan petik/jamur) | 5 | 5 | 5 | 0 | 0 | `7..10w` (`forage_forest_mushroom.png`: `10w`) |
| `nature/lainnya` (`wild_birds.png`) | 1 | 1 | 1 | 0 | 0 | `54w` (`wild_birds.png`, `96×144`) |
| `swamp/*` (reruntuhan, dermaga, lentera, gubuk) | 47 | 11 | 47 | 0 | 0 | `2..44w` (`swamp_hermit_hut.png`: `44w`) |
| **TOTAL** | **181** | **134** | **178** | **3** | **38** | **Aktif: `2..54w` (100% tajam)** |

---

## 3. Verifikasi 3 Berkas `> 100` Warna (100% Non-Aktif / *Legacy*)

Ketiga berkas di bawah ini adalah **salinan pohon statis 1-frame lama** yang sudah tidak direferensikan oleh satu pun peta, scene, atau skrip di seluruh `godot/{maps,systems,core,data,ui,tools}` (`ZERO_CALLERS_IN_GODOT`). Di dalam game, semua pohon tersebut memakai *spritesheet* animasi angin yang sudah tajam:

| Berkas Statis *Legacy* (`> 100w`) | Ukuran | Warna | Pemanggil Aktif | Pengganti Aktif di Game (Sudah Tajam) |
|---|---|---:|---|---|
| [tree_pine.png](file:///Users/herlambang/Documents/legend-lumina/godot/assets/art/nature/tree_pine.png) | `47×88` | **1.925w** | **0** (hanya `.import`/cache) | `tree_pine_sheet.png` (`512×124`, **16w**), `tree_pine_v2_sheet.png` (**17w**), `tree_pine_young_sheet.png` (**16w**) |
| [tree_tall_swamp.png](file:///Users/herlambang/Documents/legend-lumina/godot/assets/art/nature/tree_tall_swamp.png) | `64×124` | **515w** | **0** (hanya `.import`/cache) | `tree_tall_swamp_sheet.png` s.d. `v4_sheet.png` (`512×124`, **19w** — Batch 8A) |
| [tree_tall_swamp_young.png](file:///Users/herlambang/Documents/legend-lumina/godot/assets/art/nature/tree_tall_swamp_young.png) | `48×92` | **453w** | **0** (hanya `.import`/cache) | `tree_tall_swamp_young_sheet.png` (`384×92`, **19w** — Batch 8A) |

**Rekomendasi Opsional (Kebersihan Repositori, Bukan Blocker):** Bila suatu saat ingin membersihkan sisa *legacy* di `godot/assets/art/nature/`, 3 berkas statis di atas aman diganti dengan potongan frame-1 dari `*_sheet.png` tajamnya (atau dihapus bersama `.import`-nya) tanpa memengaruhi satu pun peta atau *runtime* game.

---

## 4. Verifikasi 11 Aset Aktif `swamp/*` & 38 Aset Semi-Alpha

### 4.1 Seluruh 11 Aset Aktif di `godot/assets/art/swamp/`
Semua aset rawa yang aktif dipakai peta Rawa Senja berpalet konsisten (`20–38` warna diskrit, `0` `#000000`, `0` semi-alpha):
- `swamp_ruin_arch_base.png` (`204×156`, `20w`), `swamp_ruin_arch_top_fade.png` (`25w`), `swamp_ruin_arch_body.png` (`38w`)
- `swamp_ruin_obelisk.png` (`44×76`, `38w`), `swamp_ruin_pillar_broken.png` (`46×72`, `34w`), `swamp_ruin_wall_h.png` (`92×62`, `31w`), `swamp_ruin_rubble.png` (`54×42`, `28w`)
- `swamp_lantern_post.png` (`40×58`, `34w`), `swamp_mossy_stump.png` (`46×40`, `31w`)
- `swamp_pier_dock_deck.png` (`68×58`, `29w`), `swamp_pier_dock_posts.png` (`68×58`, `28w`)

*(36 aset lain di `swamp/*`, termasuk `swamp_hermit_hut.png` `44w`, `swamp_cauldron_camp.png` `37w`, `swamp_crystal_cluster.png` `36w`, `swamp_giant_mushroom_a.png` `36w`, dll., seluruhnya juga tajam `2–44w` dan siap dipakai untuk perluasan Rawa Senja).*

### 4.2 Catatan 38 Aset `nature/` dengan Piksel Semi-Alpha
Seluruh `38` berkas dengan `semi > 0` terbagi pada dua kelompok yang **bukan** artefak *resize* atau *anti-aliasing*:
1. **30 berkas rumput/ilalang/dedaunan** (`clutter_*`, `grass_flower_*`, `grass_mid_*`, `grass_tuft_*`, `grass_tall_steppe_gold`, `reed_cattail*`, `reed_plume_*`): palet sangat ketat (`8–21` warna), `24–66` piksel semi-transparan di bagian bawah sebagai *ground contact shadow* lembut agar menyatu dengan berbagai warna tanah benua.
2. **8 berkas batu** (`rock_small`, `rock_river`, `rock_dry`, `rock_big`, `rock_boulder`, `rock_moss`, `rock_moss_big`, `rock_snow`): palet `7–11` warna, hanya `2–5` piksel semi-transparan di sisi bawah sebagai bayangan kontak batu.

---

## 5. Kesimpulan Akhir

- **Status `nature/` + `swamp/`:** **LULUS 100% untuk seluruh 134 aset aktif** (`2–54w`, `0` `#000000`, `0` blur > 100w).
- **Kebutuhan Batch 9B:** **Nihil (`0` aset aktif perlu diperbaiki).**
- **Tindak Lanjut Opsional:** Hanya pembersihan/penggantian 3 PNG statis *legacy* non-aktif (`tree_pine.png`, `tree_tall_swamp.png`, `tree_tall_swamp_young.png`) bila diinginkan untuk mencapai `181/181` bebas >100w hingga berkas cadangan sekalipun.
