# Tetes Air

Mob kecil berbentuk tetesan biru, dua mata dan ujung melengkung pendek di kepala. Konsep memakai built-in imagegen (`konsep_imagegen.png`); sprite produksi digambar langsung melalui Aseprite MCP, bukan mengecilkan konsep. Prompt lengkap, palet, batas setiap pose dan hash PNG tersimpan pada `manifest.json`.

## Berkas dan animasi

- `tetes_air.aseprite`: sumber lembar produksi 96×144 px, sel 24×24 px.
- `animasi.aseprite`: 22 pose dengan enam tag dan durasi sesuai EnemyBase.
- `animasi.gif`: urutan semua gerakan. `pratinjau.png`: idle nearest 8×.
- PNG game: `godot/assets/art/monsters/tetes_air.png`.
- EnemyData: `godot/data/enemies/water_drop.tres`; nama Indonesia dari `enemy_water_drop_name` pada CSV lokalisasi.

Enam warna datar, alpha 0/255, skala runtime 1. Diam/gerak/windup/serang/terluka/siaga memakai 4/4/4/4/2/4 pose. Tubuh memipih sebelum meloncat dan mendarat dalam bentuk gepeng. Seluruh pose ditinjau offline pada lembar 4×, strip 1× dan idle 8×; 22 siluet tersambung empat arah dan memiliki margin transparan minimal 1 px. Warna cerah memberi kesan air tanpa semi-alpha atau tepi kabur.

## Gameplay dan habitat

HP 34, serangan 8, pertahanan 1, kecepatan 34. Windup 0,55 detik, serangan 0,36 detik dengan lunge 95 px/detik, recovery 0,9 detik. Hadiah 13 EXP dan 2–4 koin. Memakai jalur melee, hitbox, hadiah, dissolve dan cooldown dunia yang sudah ada. Efek mati memakai pola percikan slime yang tersedia dengan palet biru (`water`); pemetaan efek hijau/ember tetap sama, mengikuti panduan pixel-combat-vfx.

Spawner memilih Tetes Air pada kandidat rumput dekat air tawar. Delapan arah pada radius 64/128 px diperiksa: hanya ubin air aktual yang sudah tampil dan berada di dalam siluet daratan diterima sebagai habitat. Ini mencakup medan penghubung tepian sungai/danau; bukan penambahan musuh pada seluruh scene wilayah rinci. Lokasi tubuh tetap wajib tanah aman, di luar jalan, permukiman, situs dan collider. Pasir mendapat prioritas Gumpal Pasir. Kandidat rumput lainnya tetap Bola Lumut/Slime Bara. Total bersama maksimal 6, atau 3 pada kualitas rendah; cooldown slot tetap 120 detik.

## Verifikasi ringan

Inspektor sementara headless menemukan 213 kandidat geografi di sekitar sungai asli dan berhasil memunculkan Tetes Air melalui pemilihan spawn otomatis. Nama Indonesia, HP34, enam animasi/22pose, skala1, windup→loncat→recovery, kematian dengan percikan biru, kill/reward asli, cooldown120 dan cap6/low3 lulus. PNG impor identik piksel dengan sumber, enam warna dan alpha biner. Cleanup tidak menyisakan musuh.

Check-only spawner dan SlashVfx lulus; impor akhir bersih. Tidak menjalankan suite atau Godot berjendela, tidak membuat test repo/generator Python dan tidak menulis save selama inspeksi. FPS/GPU dan rasa pertarungan perangkat belum diperiksa. Muat ulang game untuk memakai mob ini.
