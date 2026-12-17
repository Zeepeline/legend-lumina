# Bola Lumut

Enemy sederhana berbentuk bola hijau dengan dua mata dan dua daun mungil. Konsep dibuat memakai built-in imagegen (`konsep_imagegen.png`); sumber produksi digambar langsung melalui Aseprite MCP pada grid 1 px. Prompt lengkap, palet, batas pose dan hash terdapat pada `manifest.json`.

## Sumber dan aset

- `bola_lumut.aseprite`: lembar produksi 96×144, sel 24×24, enam warna datar, alpha 0/255.
- `animasi.aseprite`: 22 frame dan enam tag/durasi yang sesuai EnemyBase.
- `animasi.gif`: urutan animasi offline. `pratinjau.png`: idle nearest 8×.
- PNG game: `godot/assets/art/monsters/bola_lumut.png`.
- EnemyData: `godot/data/enemies/moss_ball.tres`; nama Indonesia dari `enemy_moss_ball_name` pada CSV lokalisasi.

Self-review dilakukan pada lembar 4×, strip semua frame 1×, dan idle 8×. Bentuk daun dirapikan agar terbaca pada ukuran asli. Seluruh 22 pose memiliki satu siluet tersambung empat arah dan tepi transparan minimal 1 px. Sprite dipakai pada skala runtime 1; putaran sudah digambar pada sel, tanpa rotasi pecahan runtime.

## Perilaku dan spawn

Animasi diam, bergerak, ancang-ancang, menggelinding, terluka dan siaga. Serangan bergulir memakai windup 0,65 detik, lunge 130 px/detik selama fase 0,36 detik, lalu berhenti pada recovery 1,05 detik. Daun dan mata ikut berputar bersama tubuh. Kematian memakai dissolve dan efek hijau kategori slime yang sudah tersedia, mengikuti panduan `pixel-combat-vfx`; tidak membuat VFX baru.

HP 44, serangan 10, pertahanan 3, kecepatan 36, hadiah 17 EXP dan 3–5 koin. Maksimal mob dinamis tetap 6, atau 3 pada kualitas rendah, dan cooldown slot tetap 120 detik. Pada woodland, kandidat non-pasir memakai Bola Lumut; pada grassland, dua dari tiga kelas hash slot memakai Bola Lumut dan sisanya Slime Bara. Ini pembagian jenis slot, bukan jaminan rasio per jendela kamera. Pasir tetap memilih Gumpal Pasir terlebih dahulu. Semua pemeriksaan lokasi, permukiman, air, penghalang, situs dan jarak pemain tetap berlaku.

## Verifikasi ringan

Inspektor sementara headless memuat medan asli (13008, 24182), lalu menghasilkan pool 3 Bola Lumut + 3 Slime Bara. Nama Indonesia, HP, enam animasi/22 pose, skala 1, windup→roll→recovery, tekstur impor enam warna identik piksel, dan klasifikasi VFX hijau lulus. Damage mematikan mencatat satu kill melalui jalur reward asli dan cooldown 120 detik; tubuh terhapus. Penolakan air/hidden/collider/permukiman, cooldown yang dapat dibaca spawner baru, kualitas rendah ≤3, despawn jauh tanpa reward/cooldown palsu dan cleanup lulus. Pemilihan efek Slime Bara tetap ember.

Check-only helper/integrasi dan impor akhir lulus. Impor pertama sempat membaca referensi sebelum PNG baru diimpor; pemeriksaan sesudah impor bersih. Tidak menjalankan suite atau Godot berjendela, tidak membuat test repo atau generator Python, dan tidak menulis save saat inspeksi. FPS/GPU serta rasa pertarungan di perangkat belum diukur. Game yang masih terbuka perlu dimuat ulang.
