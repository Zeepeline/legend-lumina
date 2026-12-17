# Ikan perairan benua

Dua varian ikan ambient dipasang melalui `godot/systems/world/ambient_fish.gd` pada `BenuaWorld`. Ikan muncul berkelompok dekat kamera pada ubin air yang sudah tampil, berbalik di pantai, dan menghindari jembatan serta dermaga. Jumlah maksimal 24 ikan, atau 12 pada kualitas rendah. Satu pengendali memperbarui gerak 10 kali per detik tanpa node atau collider per ikan.

Sumber dibuat langsung melalui Aseprite MCP: `ikan_perak.aseprite` dan `ikan_pasir.aseprite`. Setiap lembar 48×96 px memuat sel 16×12 px, delapan arah dan tiga pose ekor. Loop ekor 0–1–2–1 pada 6 fps. Masing-masing memakai empat warna dan grid 1 px; bidang horizontal diproyeksikan pada elevasi 50°. Rincian palet dan hash PNG tersimpan dalam `manifest.json`.

Self-review offline memperbaiki ekor yang mendekati batas sel dan pembulatan koordinat yang sempat menggeser badan satu piksel. Seluruh 48 pose memiliki satu siluet tersambung, tepi sel transparan, alpha 0/255, dan kepala/badan stabil antarpose ekor. PNG produksi identik dengan salinan `docs/previews/ikan_perairan/`; hasil impor Godot identik piksel dengan PNG sumber.

Verifikasi ringan headless pada 11 Desember 2026:

- `--check-only` untuk helper ikan dan `benua_world.gd` lulus; impor headless lulus.
- Inspektor sementara: 600 langkah danau, 13.455 sampel posisi aman, batas 24/12 ikan sesuai kualitas, pantai/sudut darat/jembatan ditolak.
- Perpindahan individu maksimum teramati 1,983 px per 100 ms; tidak teleport.
- Air laut streaming hanya menerima ikan ketika petak sudah tampil; dek dan petak tersembunyi ditolak, pembongkaran petak membersihkan ikan.
- Scene Desa Pesisir aktual: 12 ikan berenang pada teluk selama 180 langkah tanpa keluar air.

Pemeriksaan ini tidak mengukur FPS/GPU perangkat. Tidak menjalankan suite atau Godot berjendela. Mekanisme memancing dan data simpan tidak diubah.
