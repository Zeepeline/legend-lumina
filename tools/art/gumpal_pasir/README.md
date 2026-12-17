# Gumpal Pasir

Mob pantai berbentuk gundukan krem kecil, dua mata gelap dan satu tonjolan di kepala. Tidak memiliki anggota tubuh atau aksesori. Konsep dibuat dengan built-in imagegen (`konsep_imagegen.png`); sprite produksi digambar langsung melalui Aseprite MCP pada grid 1 px dengan enam warna datar. Gambar konsep tidak dipakai sebagai tekstur runtime.

## Berkas

- `gumpal_pasir.aseprite`: sumber lembar produksi 96×144 px, sel 24×24 px. Ekspor ke `godot/assets/art/monsters/gumpal_pasir.png`.
- `animasi.aseprite`: 22 frame dengan enam tag dan durasi sesuai EnemyBase. Dua sel kosong pada baris hurt sengaja tidak disertakan dalam timeline.
- `animasi.gif`: urutan seluruh animasi untuk diperiksa offline. `pratinjau.png`: idle diperbesar nearest 8×.
- `manifest.json`: palet, animasi, batas setiap pose, hash PNG dan catatan teknik.
- `godot/data/enemies/sand_blob.tres`: data musuh; nama Indonesia dari `enemy_sand_blob_name` pada CSV lokalisasi.

## Gerak dan gameplay

Diam 4 pose; bergerak 4; mengerut/ancang-ancang 4; melompat-menubruk 4; terkena pukulan 2; siaga 4. Memakai jalur melee EnemyBase: windup 0,55 detik, serangan 0,36 detik, recovery 0,85 detik. Lompatan tampak melalui perubahan posisi siluet di dalam sel; badan fisika mengikuti lunge yang sudah ada. HP 38, serang 9, pertahanan 2, kecepatan 32, reward 14 EXP dan 2–4 koin. Kematian memakai dissolve bawaan. Tidak menambah item atau efek pertarungan baru.

Spawner memilih Gumpal Pasir pada pasir dan Slime Bara pada rumput. Batas 6 mob dinamis (kualitas rendah 3) dibagi bersama, cooldown slot 120 detik tetap memakai data dunia yang sudah ada. Pantai Desa Pesisir dibuka khusus pasir dengan margin 240 px dari bangunan dan 160 px dari NPC; rumput permukiman, dermaga, air dan penghalang tetap ditolak. Kandidat pasir boleh bergeser maksimal 32 px dari jangkar slot untuk mengisi pita pasir sempit. Kandidat pencarian dilanjutkan antar-tick agar slot yang ditolak tidak terus menutup kandidat aman berikutnya.

## Self-review dan verifikasi

Strip 22 pose ditinjau offline pada skala 1×/4×, idle pada 8×. Semua pose mempunyai satu komponen siluet tersambung empat arah, batas transparan minimal 1 px, alpha 0/255, enam warna dan skala runtime 1. Tidak ada pemotongan atau rotasi sprite pecahan.

Inspektor sementara headless memuat pantai Desa Pesisir aktual. Spawn otomatis berhasil pada pasir aman; nama Indonesia, HP, enam animasi/22 pose, windup→serang→recovery dan kematian/cooldown lulus. PNG impor identik piksel dengan sumber. Pemeriksaan Slime Bara pada medan asli diulang: enam mob, low ≤3, batas air/petak tersembunyi/collider/permukiman, kematian, cooldown dan cleanup tetap lulus. Helper dan integrasi BenuaWorld lolos check-only; impor akhir bersih. Impor pertama sempat melaporkan PNG belum tersedia sebelum reimport; pemeriksaan sesudah impor tidak mereproduksi galat tersebut.

Tidak menjalankan suite, membuat test repo, membuka review Godot berjendela atau menulis save. FPS/GPU dan rasa pertarungan pada perangkat belum diukur. Game yang masih berjalan perlu dimuat ulang.

## Prompt konsep imagegen

Create a very simple original pixel-art enemy design for a top-down cozy action RPG, a tiny 'Gumpal Pasir' (sand blob). Single character, transparent background, no text or ground shadow. A low rounded mound of warm cream sand, two tiny dark brown oval eyes, no mouth, no arms or legs, one soft little dune peak on top leaning slightly right. Cute and immediately readable like a simple slime, but matte sand rather than jelly. Strict limited palette: dark warm umber silhouette outline, ochre shadow, sandy tan midtone, pale cream main color and warm ivory highlight, black-brown eyes. No accessories, shells, plants, ornaments, cheeks or eyelashes. Viewed in an orthographic game camera at 50 degree elevation; visible rounded upper surface and little front surface, no perspective convergence. Deliberately very low resolution pixel art character, approximately 20 pixels wide by 16 pixels tall on a 24x24 logical grid, presented enlarged with perfectly square hard-edged nearest-neighbor pixels, no antialiasing, no gradients or dithering, no mixed pixel sizes. One centered relaxed idle pose, eyes low on front, broad stable flat-ish bottom silhouette. This image is a design reference for a native Aseprite game sprite, not an illustration.
