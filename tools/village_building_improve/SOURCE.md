# Provenance Aset Preview Bangunan Desa Lumina

- **File sumber mentah (`Versi 2`):** `tools/village_building_improve/source/village_thatch_2x2_ai.png` (`1024×1024`, grid 2×2 latar `#FF00FF`).
- **Pembuat & Metode:** Dibuat khusus untuk proyek *Legenda Lumina* melalui sub-agen `image-generator` pada 2026-12-05 menggunakan acuan gaya internal game (`godot/assets/art/buildings/sp_city_buildings_basic.png`, `sp_b_wide_townhouse.png`) serta acuan siluet desa (`sp_house_thatch.png`, `sp_house_thatch_l.png`, `sp_blacksmith_thatch.png`).
- **Lisensi / Kepemilikan:** Aset asli internal *Legenda Lumina* (non-pihak-ketiga).
- **Proses lanjutan:** Dibersihkan & dipaketkan oleh `tools/village_building_improve/build_village_compare.py` (un-zoom skala desa ~0.74×, kuantisasi 48 warna `FASTOCTREE` tanpa dither, outline 1 px `#2E1E22` konsisten dengan bangunan Kota Lumina).

- **File sumber mentah (`Hybrid V1+Atap V2`):** `tools/village_building_improve/source/village_hybrid_2x2_ai.png` (dikonversi dari hasil sub-agen `village_cottages_2x2_orthogonal_v3_1796449712305.jpg`, `1024×1024`, grid 2×2 orthogonal lurus berlatar `#FF00FF`).
- **Pembuat & Metode (`Hybrid`):** Dibuat khusus untuk proyek *Legenda Lumina* melalui sub-agen `image-generator` pada 2026-12-05 menggunakan acuan badan orthogonal `tools/village_building_improve/source/v1_bodies_ref_2x2.png` (dari aset lama `sp_house_thatch*` / `sp_blacksmith_thatch`) serta acuan tekstur atap jerami emas & cerobong dari `Versi 2` (`village_thatch_2x2_ai_v3_1796443115964.jpg`).
- **Lisensi / Kepemilikan (`Hybrid`):** Aset asli internal *Legenda Lumina* (non-pihak-ketiga).
- **Proses lanjutan (`Hybrid`):** Dibersihkan & dipaketkan oleh `tools/village_building_improve/build_village_hybrid.py` (skala desa ~0.74×: `110×106`, `128×120`, `112×114`, & cadangan `108×112`; kuantisasi 47 warna `FASTOCTREE` tanpa dither + outline 1 px `#2E1E22`, total ≤ 48 warna, 0 `#000000`, 0 semi-alpha).
