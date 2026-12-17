# Audit Layout UI Inti pada Viewport 480x270 & Zero-Drift (Siklus 45B)

Tanggal: 17 Desember 2026. Engine: Godot `4.7.2.stable --headless` (0 live window, 0 `.py`, `run_tests.gd` tidak dijalankan).
Metode: probe sementara (sudah dihapus) menginstansiasi seluruh layar UI inti lainnya di `godot/ui/` pada viewport nyata `480x270`, membuka seluruh tab/mode/resep/pelajaran, menunggu animasi selesai, lalu memeriksa `get_global_rect()`, overflow horizontal dalam `ScrollContainer`, pemotongan teks `Label`/`RichTextLabel`, serta teks em/en-dash, kata `kau`, dan istilah lama.

## 1. Cakupan & Pengukuran Aktual

Total **`6.640`** node `Control` terlihat diperiksa lintas 10 layar UI inti:

| Layar UI (`godot/ui/`) | Kondisi / Tab Diuji | Controls | Keluar `480x270` | Overflow / Terpotong | Pelanggaran Teks |
| --- | --- | ---: | :---: | :---: | :---: |
| `hud.tscn` / `hud.gd` | Default, `QuickBar` terbuka, kartu misi terbuka, banner bioma `kgate` | 196 | 0 | 0 | 0 |
| `inventory_menu.tscn` / `.gd` | 4 tab (`items`, `weapons`, `armors`, `charms`) berisi item, senjata, zirah, & seluruh jimat | 445 | 0 | 0 | 0 |
| `pause_menu.tscn` / `.gd` | Menu jeda & pengaturan (slot simpan, audio, kamera, sentuh, minimap) | 74 | 0 | 0 | 0 |
| `cooking_menu.gd` | Seluruh **16/16** resep (`CookingDatabase.all_meals()`) + buff aktif | 2.907 | 0 | 0 | 0 |
| `activity_menu.gd` | Seluruh **5/5** tab (`santai`, `harian`, `kerja`, `kerja2`, `jelajah`) | 110 | 0 | 0 | 0 |
| `wardrobe.gd` | Daftar tampilan karakter | 149 | 0 | 0 | 0 |
| `tutorial_dialog.gd` | Seluruh **6/6** pelajaran x 2 perangkat (`kb` & `touch`) | 375 | 0 | 0 | 0 |
| `title_screen.tscn` / `.gd` | Layar judul penuh | 22 | 0 | 0 | 0 |
| `touch_controls.tscn` / `.gd` | Kontrol sentuh terlihat | 10 | 0 | 0 | 0 |
| `shop_menu.tscn` / `.gd` | `desa_ternak_shop`, `kpasar`, `capital_market` + seleksi tiap item (cek `InspectDesc` & `InspectDelta`) | 2.352 | 0 | 0 | 0 |
| **Total** | **10 layar UI inti** | **6.640** | **0** | **0** | **0** |

## 2. Dua Bug Pemotongan Teks Nyata yang Ditemukan & Diperbaiki (`shop_menu`)

1. **`InspectDesc` terpotong 4 baris meski di dalam `ScrollContainer`:**
   - Akar masalah: `shop_menu.tscn` menetapkan `max_lines_visible = 4` pada `InspectDesc`. Di `shop_menu.gd`, `_wrap_inspect_desc_in_scroll()` sudah membungkus `InspectDesc` ke `InspectDescScroll` dan menghapus `clip_text` serta `text_overrun_behavior`, tetapi lupa menyetel `max_lines_visible = -1`. Akibatnya deskripsi panjang (seperti `wool_fleece` di `desa_ternak_shop`, 5 baris) tetap terpotong di baris ke-4.
   - Perbaikan: menambahkan `inspect_desc.max_lines_visible = -1` di `_wrap_inspect_desc_in_scroll()` (`godot/ui/shop_menu.gd`) dan menghapus batas `max_lines_visible = 4` + menyetel `text_overrun_behavior = 0` di `godot/ui/shop_menu.tscn`.
2. **`InspectDelta` memotong baris ke-3 bonus stat jimat tingkat tinggi:**
   - Akar masalah: `shop_menu.tscn` membatasi `InspectDelta` pada `max_lines_visible = 2`, sehingga bonus stat jimat `vanguard_crest` (`capital_market`) dan `swamp_amulet` (`kpasar`) yang membutuhkan 3 baris terpotong sebelum pemain membeli.
   - Perbaikan: menaikkan `InspectDelta.max_lines_visible` dari `2` menjadi `3` di `godot/ui/shop_menu.tscn` (aman karena `InspectDescScroll` di bawahnya bersifat `SIZE_EXPAND_FILL` dan dimensi panel luar `436x250` tidak berubah).

## 3. Audit Zero-Drift Bahasa pada UI Inti

- Teks tampil pada seluruh 10 layar (6.640 controls): **0** em-dash (`—`), **0** en-dash (`–`), **0** kata `kau`, **0** istilah lama (`Desa Kincir`, `Desa Muara`, `Perawat Sari`, `Akademi Sihir`, `Distrik Bawah`, `budak`, `tanda cahaya`).
- Pindai statis `godot/ui/*.gd` & `*.tscn`: seluruh em-dash/istilah lama yang tersisa hanya berada di baris komentar kode (`#`/`##`), **0** pada string tampil pemain.

## 4. Verifikasi Headless

- `--check-only` pada `godot/ui/shop_menu.gd`: `exit 0`.
- `--import --quit`: `exit 0`.
- Uji ulang probe `480x270`: `MEALS_IN_MENU=16 ALL_MEALS=16 LESSONS_TESTED=6`, `SUMMARY controls=6640 layout_findings=0 text_hits=0`, `PROBE_OTHER_UI_DONE`.
- `verify_narrative_and_buildings.gd`: `VERIFY_ALL_PASS (failures=0)`.
