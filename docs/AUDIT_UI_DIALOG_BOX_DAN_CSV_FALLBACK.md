# Audit UI Kotak Dialog (Panel Pilihan) & Fallback `lumina.csv` (Siklus 35A)

Tanggal: 16 Desember 2026. Godot 4.7.2 `--headless` (0 live window, 0 `.py`, `run_tests.gd` tidak dijalankan).
Pengukuran memakai instansiasi nyata `dialogue_box.tscn` pada viewport `480x270`.

## 1. Cacat akar: panel pilihan jawaban

Sebelum perbaikan, `_show_choices` di `godot/systems/dialogue/dialogue_box.gd` punya dua cacat:

1. Tombol satu baris tanpa `autowrap`, jadi lebar panel mengikuti teks terpanjang (terukur sampai 714 px, 37 opsi > 440 px). Perkiraan tinggi tombol dipatok 19 px.
2. Panel diposisikan lewat `reset_size()` setelah `visible = true`. `reset_size()` mengunci sudut kiri-atas, sehingga panel melebar ke KANAN dan ke BAWAH dari titik awal, bukan ke kiri/atas seperti maksud `GROW_DIRECTION_BEGIN`. Terukur: kiri panel di x=426, lebar 180 sampai 320 px, jadi tepi kanan 606-746 px (> 480) dan tepi bawah 203 px yang menimpa pelat nama/kotak dialog (puncak kotak dialog 189 px).

## 2. Perubahan (`dialogue_box.gd`, hanya `_show_choices` + 1 helper + 3 konstanta)

- `autowrap_mode = AUTOWRAP_WORD_SMART` pada tiap tombol; panel dibatasi `CHOICE_MIN_W = 160`, `CHOICE_MAX_W = 300`, ruang bilah gulir `CHOICE_SCROLLBAR_W = 8`.
- Lebar dan tinggi tombol dihitung dari font/gaya `Button` tema yang sebenarnya lewat `TextParagraph` (`_choice_text_height`, memakai teks berawalan `"▸ "` agar glyph cadangan ikut dihitung; baris tunggal kini 21 px seragam, tidak melompat saat fokus pindah).
- Panel ditempel eksplisit lewat offset: tepi kanan 34 px dari kanan layar, tepi bawah di atas kotak dialog (`PANEL_TOP_OFFSET - 18`), tinggi maks isi 134 px lalu gulir. `reset_size()` dihapus.
- Tidak berubah: potret, pelat nama, efek ketik, panah, penanda fokus `▸`, warna fokus, sinyal `pressed`.

## 3. Bukti (probe sementara, sudah dihapus)

| Kasus | Panel (x, y, lebar, tinggi) | Dalam layar 480x270 | Tinggi tombol kurang |
| --- | --- | :---: | :---: |
| 1 opsi 20 karakter | 266, 139, 180x39 | ya | 0 |
| 3 opsi pendek | 266, 93, 180x85 | ya | 0 |
| 1 opsi 65 karakter | 131, 139, 315x39 | ya | 0 |
| 1 opsi 120+ karakter (2 baris) | 126, 119, 320x59 | ya | 0 |
| 4 opsi campuran | 126, 50, 320x128 | ya | 0 |
| 6 opsi panjang (gulir) | 126, 30, 320x148 | ya | 0 |

Tepi kanan selalu 446 px dan tepi bawah 178 px (di atas kotak dialog 189 px). `fails=0`. `--check-only` pada `dialogue_box.gd` bersih, `--import --quit` exit 0.

## 4. Fallback `lumina.csv`

386 kunci (`dlg_` 241, `rune_` 41, `tavern_` 44, `home_` 16, `snow_poi_` 14, `meadow_poi_` 13, `board_` 12, `sign_` 4, `cave_poi_` 1) diukur lewat `_paginate_line` kotak dialog asli: maks 3 halaman, 0 kunci di atas 3 halaman, maks 2 baris per halaman. 0 em/en-dash, 0 `kau`, 0 `Desa Kincir`/`Desa Muara`/`Perawat Sari`/`Akademi Sihir`/`Distrik Bawah`/`budak`/`tanda cahaya`, 0 `pahlawan`/`sang terpilih`. `lumina.csv` dan `.tres` tidak diubah.

## 5. Sisa catatan

Pilihan pada `dm/*.dialogue` yang saya persingkat di Siklus 32B tetap berlaku (aman, makin pendek makin sedikit baris). Berkas baru `anggara_greet`, `raka_archer_greet`, `sardi_greet` ditangani agen lain.
