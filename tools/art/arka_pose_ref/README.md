# Sampel pose diam Arka

## Versi acuan utama — gambar Arka besar

`arka_besar_acuan.png` adalah hasil generator yang dipilih pemilik sebagai acuan
utama. `arka_besar_bersih_64.aseprite` dan `.png` adalah satu pose hasil
penurunan ke kanvas 64×64, dibersihkan pada grid piksel asli di Aseprite MCP.
`arka_besar_bersih_64_6x.png` adalah pratinjau untuk pemeriksaan offline.
Salinan PNG untuk proyek Godot berada di
`godot/assets/art/hero/arka_idle_ref64.png` dan sudah melalui impor headless.

Wajah, rambut, baju hijau, tali dada, tas pinggang, celana, sepatu, dan pedang
dipertahankan mengikuti gambar besar. Palet diringkas tanpa dithering menjadi
25 warna; semua 664 piksel isi tersambung, alpha hanya 0/255, dan siluet punya
margin kiri/kanan serta atas/bawah. Ukuran ini adalah sampel rupa baru Arka;
belum mengganti karakter pemain karena arah dan animasi lainnya belum dibuat.

## Percobaan sebelumnya — pose 48×48

Satu pose konsep 48×48 piksel, arah depan sedikit serong, digambar di Aseprite.
`arka_pose_diam.aseprite` adalah sumber; `arka_pose_diam.png` adalah hasil ekspor
ukuran asli dan `pratinjau_8x.png` adalah pratinjau 8× untuk pemeriksaan offline.

`referensi_pemilik.png` menjadi acuan proporsi, pose, dan kepadatan pixel art.
`arka_lama_crop.png` menunjukkan identitas Arka yang sudah dipakai: rambut
cokelat, baju hijau, tali kulit, celana dan sepatu cokelat. Sampel ini adalah
usulan tampilan, belum mengganti sprite pemain atau animasi permainan.

Pemeriksaan visual: kepala, tangan yang menggenggam gagang, pedang, kaki, dan
sepatu saling tersambung; ujung pedang serta kaki memiliki margin kanvas.
Ekspor 48×48 menggunakan palet 22 warna dan transparansi biner.
