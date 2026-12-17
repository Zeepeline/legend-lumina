# Kerikil Hidup

Musuh kecil berbentuk batu membulat dengan dua mata. Sumber produksi dibuat langsung pada grid piksel Aseprite MCP; tidak ada gambar hasil perbesaran atau rotasi pecahan saat runtime. Enam warna datar, tepi transparan sedikitnya satu piksel, dan 22 siluet tersambung empat arah.

`kerikil_hidup.aseprite` menata lembar 96×144 menjadi sel 24×24. Barisnya: diam (4), bergerak (4), bergetar sebelum serangan (4), sentakan maju (4), terluka (2), dan siaga (4). Dua sel kosong pada baris terluka dipotong dari `animasi.aseprite`, yang memuat 22 frame, enam tag dan durasinya. `animasi.gif`, `pratinjau_sheet.png`, `pratinjau_animasi.png`, dan `pratinjau.png` untuk pemeriksaan offline. PNG game ada di `godot/assets/art/monsters/kerikil_hidup.png`.

Data `living_pebble.tres`: 32 HP, serangan 8, pertahanan 2, laju 30, ancang-ancang 0,65 detik, sentakan 110 px/detik selama 0,32 detik, pemulihan 1 detik. Hadiah 14 EXP dan 2–4 koin. Efek kematian memakai kategori batu yang sudah ada.

Pada medan penghubung, jenis ini dipilih untuk slot aman dalam 1800 px dari Gua Batu; di padang rumput lain dipilih oleh satu dari sembilan kelas slot. Pasir pesisir dan air tawar tetap memprioritaskan musuh sebelumnya. Semua pemeriksaan tanah terlihat, jalan, air, permukiman, situs, collider, jarak pemain, batas 6/3 musuh, dan jeda 120 detik memakai spawner yang sama. Penanda dekoratif `stones` di data benua ternyata di luar daratan yang bisa dilalui, sehingga tidak dipakai untuk spawn.

Self-review visual offline pada lembar 4×, strip animasi 3×, dan diam 8× lulus; semua pose muat di sel dan tersambung. Inspektor Godot headless menemukan slot aman di `(20046, 20898)` dekat Gua Batu, menghasilkan musuh melalui `_update_at`, dan memeriksa nama Indonesia, enam animasi, transisi serang/pulih, hadiah, cooldown, batas 6/3, serta piksel tekstur impor identik dengan PNG sumber. `--check-only` spawner/BenuaWorld dan impor akhir bersih. Tidak menjalankan suite test atau Godot berjendela. Rasa tempur dan FPS perangkat belum diukur.
