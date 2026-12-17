# Audit Mutu Dialog Hexa-Quest & Misi Klasik (Siklus 27 + 32B)

Tanggal: 16 Desember 2026. Engine: Godot 4.7.2 `--headless` (0 live window, 0 `.py`, `run_tests.gd` tidak dijalankan).
Cakupan: 73 NPC `.dialogue` (`godot/data/dialogues/dm/*.dialogue`), 6 skrip misi (`dm/quests/*.dialogue`), 19 misi klasik (`godot/core/quest_database.gd`).
Semua angka berasal dari probe yang menginstansiasi `dialogue_box.tscn` asli (probe sementara sudah dihapus).

## 1. Kapasitas kotak dialog (Siklus 27)

| Ukuran | Nilai | Sumber |
| --- | --- | --- |
| Font BodyLabel | `fusion_pixel_10px_proportional_latin.ttf` ukuran 9 (bukan `lumina_pixel.fnt`) | `dialogue_box.tscn`, theme `default_font_size = 9` |
| Lebar bungkus teks | 330 px | `_body_wrap_width(true)` terukur di node asli |
| Baris per halaman | 2 | `_body_max_lines()` terukur |
| Kapasitas kira-kira | 70-75 karakter/baris, 140-150 karakter/halaman | ukuran font proporsional |
| Paginasi otomatis | ADA | `_set_dm_line` memanggil `_paginate_line()` lalu `paginate_text()` (TextParagraph, `BREAK_WORD_BOUND`), halaman bergantian lewat `_dm_subpages` |

Hasil 73 berkas, blok `~ dampak_pilihan`: 389 baris, 130 baris melewati 300 karakter (maks 398), tetapi maks 3 halaman per baris dan 0 halaman melebihi 2 baris. Karena paginasi aman, **tidak ada baris dialog yang dipecah**.

## 2. Skrip misi Hexa-Quest (6 berkas, Siklus 32B)

| Berkas | Judul `~` | Lompatan `=>` | Pembicara |
| --- | :---: | :---: | --- |
| `bm1_karung_tak_bernomor` | 11 | 25 | Bu Prapti, Pak Joko, Kang Jati, Pangeran Cakra, Ratu Wali Nirmala, Saudagar Prawira, Wakil Dewan Widya |
| `bm2_tapal_jalan_sunyi` | 11 | 25 | Juragan Mahesa, Galih, Kapten Bratasena, Saudagar Prawira |
| `bm3_akar_dan_dermaga` | 10 | 22 | Nimas, Kinanti, Nahkoda Pandu, Duta Soraya |
| `bm_buku_tandingan` | 10 | 22 | Kinanti, Rektor Seno, Duta Soraya, Ratu Wali Nirmala, Pangeran Cakra |
| `bm_gerbang_sendaru` | 9 | 20 | Ksatria Wira, Panglima Agung Gandewa, Bendahara Utama Dananjaya, Pangeran Cakra |
| `bm_nota_cap_kuningan` | 10 | 22 | Wakil Dewan Widya, Kapten Bratasena, Saudagar Prawira |

Hasil: 176 baris bicara, `compile_errors=0`, `load_errors=0`, 0 lompatan patah, 0 referensi `GameState.*` tak terdefinisi (tidak ada `has_flag`; yang dipakai `get_flag`, `set_flag`, `player_name`), semua nama pembicara ada di kanon 73 NPC, maks 3 halaman per baris, 0 baris di atas 4 halaman, 0 `kau`, 0 em/en-dash, 0 istilah lama, 0 hero-worship. Satu pencocokan semu `kau,` di `bm2` adalah kata "terjangkau,".

## 3. Misi klasik (19 misi, `quest_database.gd`)

114 baris (`offer_lines`, `progress_lines`, `turnin_lines`, `lore_note`): maks 2 halaman, maks 2 baris per halaman, 0 ID ganda, 0 `lore_note` kosong, semua `name_key`/`desc_key` terjemah, 0 `kau`, 0 dash, 0 istilah lama, 0 hero-worship. Tidak ada teks yang diubah.

## 4. Cacat nyata: pilihan jawaban (Button satu baris)

`_show_choices` membuat `Button` tanpa `autowrap`/`clip_text`, di dalam `ScrollContainer` dengan gulir horizontal nonaktif. Lebar panel pilihan mengikuti teks terpanjang dan hanya ada ruang sekitar 446 px (layar 480, margin kanan 34). Terukur pada 781 opsi di 79 berkas: 383 opsi lebih lebar dari 264 px (batas yang dimaksud kode), **37 opsi lebih lebar dari 440 px** (maks 714 px) sehingga tepi kiri panel keluar layar.

Perbaikan (hanya teks, makna dan syarat `[if ...]` tidak berubah): 37 opsi dipersingkat menjadi maks 84 karakter.
- NPC (7 berkas, tiap opsi ada di `~ start` dan `~ more`): `archivist`, `cathedral_priest`, `council_scribe`, `garrison_qm`, `guild_baskara`, `guild_tantri`, `wali_nirmala` (14 baris).
- Misi (6 berkas): `bm1` 2, `bm2` 4, `bm3` 4, `bm_buku_tandingan` 4, `bm_gerbang_sendaru` 5, `bm_nota_cap_kuningan` 4 (23 baris).

Setelah perbaikan: `>440px=0`, maks 440 px (`guild_lingga_greet:22`, tidak diubah). Saran untuk pemilik `.gd`: beri `autowrap_mode`/`clip_text` pada tombol pilihan di `dialogue_box.gd` agar 383 opsi berlebar 264-440 px juga rapi.

## 5. Temuan bahasa (73 NPC + 6 misi + 19 misi klasik)

0 `kau`, 0 em/en-dash, 0 `Desa Kincir`/`Desa Muara`/`Perawat Sari`/`Akademi Sihir`/`Distrik Bawah`/`budak`/`tanda cahaya`. Kata pahlawan/penyelamat hanya muncul sebagai negasi (`priest_greet`, `seno_greet`, `wali_nirmala_greet`: "bukan satu pahlawan/penyelamat").
