# Lumina Art Bible

Aturan gaya visual untuk game **Legenda Lumina**. Patokannya satu: gambar desa referensi dari pemilik proyek (lihat grup aset *Reference*). Setiap aset baru, baik digambar lewat kode, digenerate AI, maupun diambil dari paket lain, harus lolos aturan di halaman ini sebelum masuk ke game.

## 1. Rasa yang dikejar

Desa yang hangat, cerah, dan "empuk": seperti pagi musim semi. Kontrasnya lembut, warnanya jenuh tapi tidak neon, tidak ada hitam pekat. Monster boleh lucu atau sedikit seram, tapi tetap terlihat seperti mainan dari dunia yang sama.

## 2. Cahaya & bayangan

- **Cahaya selalu dari kiri-atas.** Sisi kiri/atas objek paling terang, sisi kanan/bawah paling gelap.
- **Bayangan bergeser ke biru-teal, sorotan bergeser ke kuning.** Jangan menggelapkan dengan hitam. Contoh daun: `leaf-shadow` (teal) → `leaf-base` → `leaf-highlight` (kuning-hijau).
- Setiap material punya 4–5 tingkat warna (lihat token): garis tepi, bayangan, dasar, terang, sorotan.
- **Bayangan di tanah mengikuti bentuk objeknya**: siluet objek dipipihkan jadi ±28% tingginya, dicondongkan ke kanan sejauh ±32% tingginya (cahaya dari kiri-atas), diburamkan ±2 px, warna `#0a2416` dengan transparansi ±36% (±55% di gua).
- Bayangan karakter & monster: elips bergradasi lembut, bukan elips bertepi keras.
- **Malam hari**: lapisan biru tua `#0a1238` ±68%, senja jingga `#40220c`. Lampu, jendela, tungku, wisp, dan bola api melubangi kegelapan plus pendar kuning `#ffc870`.

## 3. Garis tepi (outline)

- **Garis tepi berwarna, bukan hitam.** Warnanya adalah versi sangat gelap dari isi di sebelahnya: daun bergaris `leaf-outline`, atap bergaris `roof-outline`, kayu bergaris `wood-outline`.
- Tebal 1 piksel, di sisi luar siluet saja. Detail di dalam pakai perubahan warna, bukan garis.
- Di kode: fungsi `outline()` otomatis mengambil warna tetangga lalu menggelapkannya dengan `toneC(warna, -0.72)`.

## 4. Proporsi & ukuran

| Jenis | Ukuran di game | Catatan |
| --- | --- | --- |
| Karakter | frame 20×26 px | chibi 2 kepala: kepala ±13 px, badan 6 px, kaki 2 px |
| Rumah | ±99×131 px | atap oranye pelana menghadap depan, rangka kayu, kotak bunga |
| Pohon buah | ±60×74 px | kanopi bulat bergumpal + batang pendek |
| Pohon besar (rumah pohon) | 208×230 px | satu-satunya landmark sebesar ini di desa |
| Monster kecil | 14–20 px lebar | dibaca jelas dari siluet saja |
| Boss | monster dasar diperbesar 1.4–2.3× | tetap piksel tajam |
| Ikon UI / Item | 12×12 (HUD/status), 16×16 (jurus/menu/touch), 24×24 (item/senjata/zirah/jimat/masakan) | 0 semi-alpha, 1:1 Nearest, outline `#1d1519` (HUD) / `#2c170f` (koleksi); lihat `docs/RISET_IKON_LEGENDA_LUMINA.md` |

Skala acuan: objek dari gambar referensi dikecilkan **0,62×** agar karakter setinggi ±26 px cocok dengan rumah.

## 5. Tekstur

- **Daun:** gumpalan bulat bertumpuk (yang lebih bawah menutup yang atas), tiap gumpalan punya sisi terang kiri-atas dan tepi gelap di bawah. Tambah gumpalan kecil 2–3 px di dalamnya.
- **Jalan batu:** batu bulat tidak beraturan (pola voronoi 7 px), nat `stone-mortar`, sisi kiri-atas tiap batu lebih terang.
- **Rumput:** 4 tingkat `grass-1…4` diacak dengan noise lembut, ditaburi rumput liar "v" dan bunga 3 px (putih, kuning, merah muda, ungu).
- **Kayu:** papan vertikal dengan garis nat gelap tiap 4–5 px.

## 6. Karakter & animasi

- Mata 2 px tinggi warna `eye` dengan **satu titik putih kilau** di atas; pipi `blush`.
- Rambut punya garis bayangan di bawah dan sorotan di atas.
- Frame per arah (bawah, atas, samping): 0 diam, 1 langkah A (badan naik 1 px), 2 langkah B, 3 serang (lengan maju). Arah kiri = cermin dari kanan.
- Gerak monster dibantu efek *squash & stretch*: memanjang saat melompat, memipih saat mendarat atau terkena pukulan.

## 7. UI

Tema global Godot 4.7.2 memakai `godot/ui/theme/lumina_theme.tres` (panel kayu + perkamen 9-slice, variasi `ParchmentPanel`, `SlotPanel`, `PlankPanel`, `TabOn`/`TabOff`) dengan font piksel tajam **`godot/assets/art/ui/lumina_pixel.fnt`** (ukuran 10/20 px + shadow, tanpa blur). Resolusi dasar layar `480×270` (jendela `1280×720`, filter Nearest + pixel snap).

## 8. Cek sebelum aset masuk game

1. Garis tepinya berwarna, bukan hitam?
2. Cahaya dari kiri-atas, bayangan kebiruan, sorotan kekuningan?
3. Warnanya bisa ditemukan (atau dekat) di token?
4. Ukurannya sesuai tabel di bagian 4?
5. Taruh di samping rumah pohon dan karakter Arka. Masih terasa dari dunia yang sama?

## 9. Template prompt untuk generate aset baru

Kalau membuat aset dengan AI generator gambar, pakai gambar referensi desa sebagai *style reference* (kalau alatnya mendukung), lalu awali prompt dengan blok gaya ini:

> cozy top-down 3/4 view pixel art, same style as the reference village image, bright spring palette, soft low-contrast shading, light from top-left, cool teal shadows and warm yellow highlights, 1px dark colored outlines (not black), chunky rounded leaf clusters, no anti-aliasing, plain flat light-green background, single isolated object, centered, no text

Lalu tambahkan objeknya, contoh:

- `…, a small stone well with a wooden roof and a bucket`
- `…, character sprite sheet of a young blacksmith, chibi 2-head proportion, 4 directions (down, up, left, right), 3 walking frames each, grid layout`
- `…, a cute red slime monster, 4 frames idle bounce animation in a row`

Tips: minta **satu objek di latar polos** supaya mudah dipotong, dan minta karakter dalam **grid lembar sprite** supaya animasinya bisa langsung dipakai.

---

## 10. Standar Bangunan 50° Ortogonal Patokan Village (Godot 4.7.2 — Kanon Aktif)

Seluruh bangunan permanen, rumah deret kota, tenda, dan ornamen arsitektur di **21 peta aktif Benua Lumina** wajib mengikuti **Patokan Emas Desa Lumina** (`house_arka` `295×277` & `house_cottage` `200×235`):

### 10.1 Proyeksi, Palet & Outline
- **Proyeksi 50° Ortogonal Tampak Depan Datar:** Dinding depan, kusen pintu, jendela, dan garis bubungan atap selalu **horizontal datar** (dilarang miring isometrik 30°/45°). Permukaan horizontal (teras, bibir sumur/kolam, atap pelana) tampak menukik ~50° dari atas.
- **Outline Hangat Diskrit (Bukan `#000000`):**
  - Kayu, plester, atap terakota, kanvas, dedaunan: **`#360501`** (`OUT`).
  - Batu gamping, kolam, air mancur, ornamen batu: **`#2e1e22`** (`DARK_OUT`).
- **Palet Tajam Terukur:** Target **`14–110` warna diskrit** per aset (0 anti-aliasing, 0 blur/gradasi ratusan-ribuan warna hasil resize). Kaca jendela memakai biru langit berkilau **`GLASS_HI #92ccd8` / `GLASS_L #5595a9`** agar otomatis menyala hangat pada malam hari melalui `NightLightFx`.

### 10.2 Arsitektur Layer Godot 4.7.2
1. **Bangunan 4-Layer (`LayeredBuilding` — `godot/systems/world/layered_building.gd`):**
   - `PorchFloor` (`z_index = -1`): lantai teras/tangga/apron yang dapat diinjak pemain.
   - `Body` (`StaticBody2D`, `z_index = 0`, Y-sorted): dinding utama, pintu, jendela, dan kolisi utama.
   - `FrontRailing` (`StaticBody2D`, `z_index = 3`, Y-sorted): pagar teras depan, peti, atau pasak tenda di depan kaki pemain.
   - `Roof` (`Sprite2D`, `z_index = 7` — selalu di atas Doll V2 `z=1..6`) + `RoofFadeArea` (`collision_mask = 2`, memudar halus ke **`alpha = 0.32`** saat pemain lewat belakang atau di bawah naungan).
2. **Rumah Deret Kota 2-Layer (`ModularHouse` — `godot/systems/world/modular_house.gd`):**
   - Digunakan oleh **62 instansi** rumah deret rapat di 4 distrik Kota Lumina (`kpasar`, `kbawah`, `kpermukiman`, `kgate`).
   - Kanvas seragam **`80×112 px`** (`city_row_1..5_{body,roof}.png`), dipisahkan menjadi `BodyVisuals (z = 0)` dan `RoofVisuals (z = 7)` sehingga `roof_recolor.gdshader` (`roof_cutoff_y = 1.0`) dan `RoofFadeArea` (`alpha = 0.32`) bekerja **eksklusif pada atap** tanpa membocorkan warna ke dinding/kayu.

### 10.3 Aturan Produksi & 3 Bukti Wajib (`AGENTS.md` #0, #8, #9, #10)
- **Dilarang membuat file `.py`** untuk men-generate atau mengedit aset, dan **dilarang me-resize/menempelkan piksel gambar referensi** ke hasil akhir.
- Semua bangunan dibangun lewat **Aseprite Lua** (`tools/art/buildings_50deg/*.lua`) dengan **kitbash 1:1** dari komponen hand-crafted `godot/assets/art/buildings/layered/` + piksel manual bersih, disimpan sebagai master `.aseprite`.
- Sebelum diserahkan, setiap batch wajib melampirkan **3 Bukti Wajib** di `docs/previews/buildings_50deg_<batch>/`:
  1. **Perbandingan 1:1 sejajar lantai** berdampingan dengan `house_arka` / `house_cottage`.
  2. **Lembar setiap layer terpisah** (`PorchFloor`, `Body`, `FrontRailing`, `Roof` — 0 piksel bocor antar-layer).
  3. **Audit warna diskrit (`analyze_colors`)** untuk menjamin ketajaman palet (bukan hasil resize).
- Wajib lulus **Self-Review Gate visual offline** (`read_file` langsung pada PNG hasil, 0 live window Godot `opengl3`).

### 10.4 Status Redesign Bangunan 50° (Batch 1 – Batch 4B)
| Batch | Cakupan Aset | Jumlah | Lokasi Bukti Visual |
| :--- | :--- | :---: | :--- |
| **Patokan Village** | `house_arka`, `house_cottage`, `village_well`, `village_barn`, `village_ranch` | Inti | `godot/assets/art/buildings/layered/` |
| **Batch 1 V2** | `gatehouse`, `gar_hall`, `gar_barracks`, `gar_barracks2`, `barak_bayaran`, `garden_shed`, dll. | 8 aset | `docs/previews/buildings_50deg_batch1/` |
| **Batch 2 V2** | Kompleks Akademi Cahaya (`bld_main` s.d. `bld_lab_glass`) | 9 aset | `docs/previews/buildings_50deg_batch2_academy/` |
| **Batch 3A** | Pedesaan (`village_mill` + rotor, `house_a`, `house_b`, `house_c`) | 4 aset | `docs/previews/buildings_50deg_batch3a/` |
| **Batch 3B** | Kota Lumina (`wide_townhouse`, `corner_l_house`, `industrial_row`, `city_service_{inn,bakery,apothecary}` + 3 `_flip`) | 6 (+3) aset | `docs/previews/buildings_50deg_batch3b/` |
| **Batch 4A** | Kota Basic & Carpenter (`city_basic_{shop,townhouse,stable,warehouse}`, `city_service_carpenter`) | 5 aset | `docs/previews/buildings_50deg_batch4a/` |
| **Batch 4B-1** | 5 Rumah Deret 2-Layer `city_row_1..5` (`80×112`) + `building_kit.png` + refaktor `modular_house.gd` (62 instansi) | 5 + kit | `docs/previews/buildings_50deg_batch4b1/` |
| **Batch 4B-2** | 4 Ornamen (`fountain` `84×85`, `acad_fountain` `64×64`, `star_pond` `124×89`, `yard_pergola` 2-layer) + `camp_tent` 4-layer | 5 aset | `docs/previews/buildings_50deg_batch4b/` |

Poster komparasi 1:1 seluruh **32 bangunan utama** tersedia di `docs/previews/buildings_50deg_master_showcase.png` dan galeri inspektor interaktif di `eksperimen/Galeri_Bangunan_50deg_Lumina.html`.
