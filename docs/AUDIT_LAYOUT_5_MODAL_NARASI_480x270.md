# Audit Layout 5 Modal UI Narasi pada Viewport 480x270 (Siklus 37D)

Tanggal: 16 Desember 2026. Godot 4.7.2 `--headless` (0 live window, 0 `.py`, `run_tests.gd` tidak dijalankan).
Metode: probe sementara (sudah dihapus) menginstansiasi modal asli pada `root.size = 480x270`, membuka tiap mode, menunggu animasi buka selesai, lalu memeriksa semua `Control` yang terlihat (`get_global_rect()`).

## 1. Aturan pemeriksaan

- Di luar `ScrollContainer`: rect harus di dalam `0..480` x `0..270`.
- Di dalam `ScrollContainer` bergulir horizontal mati: tepi kanan anak tidak boleh melewati tepi kanan area gulir (gulir vertikal sah).
- `Label` tanpa `autowrap`, `clip_text`, atau elipsis: lebar teks tidak boleh melebihi lebar rect.
- `Label` ber-`autowrap` dengan `clip_text`/`max_lines_visible`/elipsis: jumlah baris dibandingkan tinggi rect.
- `RichTextLabel` tanpa gulir/`fit_content`: tinggi isi tidak boleh melebihi rect.

## 2. Skenario dan cakupan

Tiga kondisi: baseline 0 flag, stres 6 flag Hexa-Quest aktif (+ sikap Tokoh Pilar `qw_bond_*` bergantian +20 / -10), stres 14 flag penuh (+ sikap yang sama); `story_stage = 18` agar kafilah tersedia.

| Modal | Mode yang dibuka | Controls diperiksa |
| --- | --- | ---: |
| `QuestOfferModal` (kode) | 4 papan (`board_village`, `board_city`, `board_market`, `board_dewan`), 19 tawaran misi, papan Gelanggang | 5.367 |
| `CaravanModal` (kode) | asal `village`, `kgate`, `kpasar`, `river` x tab Rute/Dagang | 4.157 |
| `shop_menu.tscn` | `village_market`, `kpasar` (pajak -5%), `city_auction`, `smith` x tab Beli/Jual | 1.571 |
| `world_map.tscn` | peta terbuka + inspektor ke-21 wilayah satu per satu | 2.337 |
| `journal_menu.tscn` | 5 tab (Cerita, Misi, Jurus, Kerajinan, Bestiarium) | 7.934 |
| Total | 3 kondisi per mode, tanpa satu pun gagal buka | 21.366 |

## 3. Hasil

- Keluar layar `0..480` x `0..270`: **0**. Overflow horizontal di area gulir: **0**. Label tanpa wrap lebih lebar dari rect: **0**. `RichTextLabel` terpotong: **0**. Modal tidak ada yang gagal dibuka.
- Satu-satunya temuan probe (20 kemunculan, semuanya di `QuestOfferModal` mode papan, ketiga kondisi) adalah label Warta yang sengaja dibatasi `max_lines_visible = 2` dengan elipsis (`_rebuild_board`, `quest_offer_modal.gd` baris ~1255-1305): judul berita (`hl_lbl`, 8 px) dan catatan niaga (`WartaTradeNote`). Ini BUKAN bocor layout; tetapi teksnya lebih panjang dari 2 baris di lajur Warta yang sempit:

| Papan | Label | Baris dibutuhkan | Baris tampil |
| --- | --- | :---: | :---: |
| `board_village`, `board_dewan`, `board_city`, `board_market` | judul berita, tiap kondisi | 5 (6 flag/14 flag: "Edisi ..." 5) | 2 |
| Keempat papan | `WartaTradeNote` (Arus Niaga) | 3 (0 flag) / 4 (14 flag) | 2 |

Keputusan: **tidak ada kode yang diubah**. Batas 2 baris adalah pilihan desain eksplisit penulis modal, area Warta berada di dalam `ScrollContainer`, dan instruksi menuntut baseline 0 flag tetap identik. Bila pemilik ingin judul berita terbaca utuh, perubahan aman dan terisolasi: naikkan `hl_lbl.max_lines_visible` ke 5 dan `tn_lbl.max_lines_visible` ke 4 (area Warta menggulir secara vertikal, dimensi luar 436x250 tidak berubah).

## 4. Kesimpulan

Kelima modal bersih pada 480x270 untuk 0, 6, dan 14 flag dengan sikap Tokoh Pilar penuh. Tidak ada em/en-dash di teks yang diperiksa (sumber teksnya sudah lolos `verify_narrative_and_buildings.gd`). Batas pemeriksaan: probe mengukur batas/overflow, bukan tumpang tindih visual antarkartu di satu kolom.

## 5. Verifikasi Regresi Okta-Quest 18/18 Flag & 22 Sikap (Siklus 55B)

Tanggal: 17 Desember 2026. Kondisi uji diperluas ke **Okta-Quest 8/8**: baseline `0flag`, `kuil_only` (`bm_kuil_rawat_warga` & `bm_kuil_jaga_katedral`), dan stres **`18flag` aktif serentak + `22/22` sikap `qw_bond_*`** (termasuk `npc_uskup_vaelen`, bergantian `+20` / `-10`), ditambah uji langsung `bm_lentera_kuil_retakan.dialogue` pada `dialogue_box.tscn` di viewport `480x270`. Probe sementara sudah dihapus.

| Komponen / Modal | Cakupan Uji Regresi (Okta-Quest 18/18) | Controls / Item | Keluar `480x270` | Overflow / Elipsis | Glyph Hilang |
| --- | --- | ---: | :---: | :---: | :---: |
| `dialogue_box.tscn` + `bm_lentera_kuil_retakan.dialogue` | 25 baris (`max_pages=2`, `max_wrap=2`) + 3 grup pilihan (9 opsi: `320x82`, `320x138`, `320x115`, tepi kanan `446`, bawah `178`) | 25 baris / 9 opsi | 0 | 0 | 0 |
| `QuestOfferModal` | 4 papan x 3 kondisi (`hl_lbl` 8 baris, `tn_lbl` 4 baris, 18 Warta Lumina) | 2.304 | 0 | 0 | 0 |
| `CaravanModal` | 4 asal x 2 tab (`travel`/`trade`) x 3 kondisi (18 buletin) | 4.157 | 0 | 0 | 0 |
| `shop_menu.tscn` | 7 lapak (`village_market`, `kpasar`, `desa_rempah`, `desa_ternak`, `academy`, `capital`, `city_auction == ""`) + seleksi item (`InspectDesc`/`InspectDelta`) | 3.837 | 0 | 0 | 0 |
| `world_map.tscn` | 21 wilayah x 3 kondisi (`18/18` flag, rute `"->"` bebas `→`) | 2.337 | 0 | 0 | 0 |
| `journal_menu.tscn` | 5 tab x 3 kondisi (`j0=0`, `j18=18/18`, `stances=22/22`, `npc_uskup_vaelen=true`, `gen_role=0`) | 8.295 | 0 | 0 | 0 |
| **Total 5 Modal Narasi** | **0flag + kuil_only + 18flag/22 sikap** | **20.930** | **0** | **0** | **0** |

Status akhir: `OKTA_SUMMARY controls=20930 layout_findings=0 glyph_hits=0 hard_fails=0`, `M8_CHOICES_DONE groups=3 total_opts=9 bad=0` — **100% lolos tanpa regresi**.
