# Bahan khas mob kecil

Enam ikon 24×24 digambar langsung dengan Aseprite MCP pada grid 1 piksel; setiap `*.aseprite` adalah sumber PNG `godot/assets/art/ui/ic_item_<id>.png`. Tidak ada skrip generator aset Python. Pratinjau `*_preview.png` dipakai untuk self-review visual offline. Semua piksel yang tampak pada tekstur impor Godot identik dengan PNG, dan alpha hanya 0 atau 255. Warna pada piksel transparan di cache impor dapat berbeda tanpa tampil di game.

| Musuh | Bahan (ID) | Peluang per kematian |
| --- | --- | --- |
| Gumpal Pasir | Pasir Halus (`fine_sand`) | 55% |
| Bola Lumut | Spora Lumut (`moss_spore`) | 55% |
| Tetes Air | Inti Embun (`dewdrop_core`) | 55% |
| Kerikil Hidup | Serpih Batu (`pebble_shard`) | 55% |
| Puding Awan | Serat Awan (`cloud_fiber`) | 55% |

Drop memakai `ItemDatabase.roll_small_mob_material` dan jalur `EnemyDeadState` yang sama dengan drop lain: item langsung masuk tas, muncul notifikasi dan visual loot. Data musuh yang sedang dikerjakan agen lain tidak diubah. Peluang Slime Bara tetap menggunakan undian lamanya.

Satu resep baru di Jurnal → Kerajinan: **Ramuan Embun Lumut** = 1 Inti Embun + 2 Spora Lumut. Ramuan memulihkan 50 HP dan 18 MP; ikon botolnya tersedia dalam tas. Tiga bahan lain sudah bisa dikumpulkan dan dijual, tanpa resep tambahan pada tahap ini.

Inspektor sementara Godot headless memeriksa registrasi keenam item, enam ikon dan piksel tampak impor, lokalisasi, mapping lima drop, konsumsi bahan, pembuatan serta pemakaian ramuan, dan kematian Bola Lumut yang benar-benar memberi Spora Lumut. Tidak menjalankan suite test, membuat berkas tes repo, menulis save, atau membuka jendela Godot.
