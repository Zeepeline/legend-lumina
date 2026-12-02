# Modular Rig — Godot 4 (preview mandiri)

Buka `project.godot`, jalankan F6/F5 (F5 dianjurkan). Tombol 1–8 memilih S, SW, W, NW, N, SE, E, NE; Space memilih idle, walk, punch. Demo gerakan hanya untuk inspeksi pivot, bukan animasi stickman asli.

## Kontrak aset (untuk agent)
- `parts_a_original.png` adalah gambar hasil generasi awal, disalin byte-for-byte.
- `parts/` berisi 50 PNG transparan, hasil pemisahan komponen terhubung dari latar magenta. RGB foreground dipertahankan; tidak ada resize, redraw, recolor, atau trim ulang setelah ekspor. Tepi berwarna magenta dapat tersisa karena gambar awal bukan chroma-key sempurna.
- `rig.json` menyimpan path, bounding box eksklusif, pivot, end, sockets, hash PNG dan arah mirror. Semua koordinat dalam piksel gambar sumber. Scale seragam 0.125; tidak boleh fit masing-masing ruas secara independen. Ini estimasi, bukan validasi tinggi karakter 42 px.
- `main.gd` menggunakan hierarki torso → upper arm → forearm dan torso → thigh → shin. Arah kanan mirror dari arah kiri. Urutan depth awal adalah asumsi yang masih perlu dicek di animasi target.
- Jangan refactor sistem rig yang sudah ada. Jangan regenerate artwork. Tambahkan adapter kecil untuk membaca metadata dan menghubungkan animasi lama dengan pivot ini. Jika harus mengubah pivot, lakukan pada metadata saja, dokumentasikan delta dan alasan. Jangan overwrite gambar. Verifikasi hash sebelum/sesudah.

## Batasan
Ini proyek mandiri, bukan drop-in `RigLimb` atau format `parts.png`/`limbs_src.png` milik proyekmu. File `player_rig.gd`, `bake_rig_parts.py` dan import script aktual tidak ada pada chat ini. Lembar B belum tersedia (hasil generate berikutnya salah format), jadi foreshortening belum didukung. Tidak ada Godot runtime di lingkungan pembuat paket sehingga belum diuji engine. Pivots/socket dan depth merupakan perkiraan awal; tidak dijamin bebas celah pada semua pose. Aset awal memiliki proporsi yang tidak persis sesuai target dan shading yang tidak selalu simetris. Tidak dikoreksi karena prioritas mempertahankan gambar awal.

Setelah adapter dibuat, jalankan test pipeline dan cek seluruh 8 arah dengan stickman, terutama sudut siku/lutut ekstrem. Jangan menambal gambar dengan resize per bagian.
