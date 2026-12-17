# Puding Awan

Musuh mungil putih kebiruan dengan dua mata dan bentuk gumpalan awan yang sederhana. Aset digambar langsung di grid 1 piksel melalui Aseprite MCP. Lembar `puding_awan.aseprite` berukuran 96×144 dengan sel 24×24, enam warna datar, alpha 0/255, dan seluruh 22 pose tersambung empat arah dengan tepi transparan minimal satu piksel.

Baris lembar: diam (4), bergerak (4), mengembang sebagai ancang-ancang (4), menyentak (4), terluka (2), dan siaga (4). `animasi.aseprite` menyimpan 22 frame, enam tag dan durasinya; `animasi.gif` serta tiga pratinjau PNG digunakan untuk pemeriksaan offline. PNG game: `godot/assets/art/monsters/puding_awan.png`.

Data `cloud_pudding.tres`: 28 HP, serangan 7, pertahanan 0, laju 38, ancang-ancang 0,75 detik, sentakan 125 px/detik selama 0,32 detik, pulih 1 detik. Hadiah 12 EXP dan 2–4 koin. Efek kematian memakai geometri buih yang telah ada dengan warna putih kebiruan.

Spawner medan penghubung memilihnya pada slot aman sampai 1800 px dari Padang Angin; di padang rumput lain, satu dari sebelas kelas slot. Pasir, tepian air tawar, dan slot berbatu tetap memakai prioritas yang sudah ada. Pemeriksaan tanah terlihat, jalan, air, permukiman, situs, collider, jarak pemain, cap 6/3 musuh, dan cooldown 120 detik tetap berbagi spawner yang sama.

Self-review visual offline pada lembar 4×, strip animasi 3×, dan pose diam 8× lulus. Inspektor Godot headless menemukan slot aman `(18021, 22346)` dekat Padang Angin dan menghasilkan musuh melalui `_update_at`; nama Indonesia, enam animasi, transisi ancang-ancang→sentakan→pulih, efek kematian putih, hadiah, cooldown, cap 6/3, dan kesamaan piksel impor lulus. `--check-only` spawner/SlashVfx/BenuaWorld dan impor akhir bersih. Tidak menjalankan suite test atau Godot berjendela; rasa tempur dan FPS perangkat belum diukur.
