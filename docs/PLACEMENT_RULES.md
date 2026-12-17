# Aturan Penempatan Objek & Aset (WAJIB untuk semua agent)

Dokumen ini ada karena agent sebelumnya menaruh objek sembarangan: api unggun di dekat alun-alun desa, sumur di tengah jalan, tumpukan kayu menutup pintu, batu di dalam air, dan gambar yang salah potong (potongan rumput dinamai "pohon", jalan pasir dinamai "sumur").

**Sebelum melapor selesai di proyek Godot 4.7.2, jalankan verifikasi headless:**

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --import --quit
/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/verify_narrative_and_buildings.gd
```

Kalau ada kegagalan atau anomali visual saat *Self-Review Gate* offline, perbaiki dulu sebelum diserahkan ke pemilik. Jangan menghapus atau melemahkan aturan verifikasi. *(Catatan: bagian §5–§6 di bawah menyimpan catatan aturan historis awal proyek; standar eksekusi aktif Godot 4.7.2 tertulis di §7.)*

---

## 1. Setiap objek harus punya alasan berada di situ

Sebelum menaruh objek, jawab: **siapa yang menaruhnya di dunia, dan kenapa di titik itu?**

- Api unggun ada di kemah, pos istirahat, atau alam liar, **bukan** di alun-alun desa atau kota.
- Sumur ada di halaman atau dekat rumah, **bukan** di tengah jalan.
- Tumpukan kayu ada di samping bengkel atau rumah, **tidak** menutup pintu.
- Peralatan kerja (lumpang, alat tenun, tungku) ada di dekat pemilik atau tempat kerjanya, misalnya di depan rumah pengrajin, bukan tersebar acak.
- Benda kota (tiang lampu gas, papan sasaran) tidak muncul di hutan, dan benda hutan (api unggun, tulang, jamur, akar) tidak muncul di permukiman.

## 2. Jangan menghalangi

| Larangan | Alasan |
| --- | --- |
| Objek di **jalan setapak** (`paths`) | Jalan adalah rute pemain, tidak boleh ada yang menghalangi. Taruh di **tepi** jalan (≥ setengah lebar jalan + 10 px dari porosnya). |
| Objek di **depan pintu** rumah (34 px ke bawah dari titik pintu) | Pemain tidak bisa masuk. |
| Objek di dekat **pintu keluar peta** (`exits`) | Pemain terjebak. |
| Objek **menimpa NPC** | NPC terkubur atau tak bisa diajak bicara. |
| Objek **bertumpuk** dengan objek lain | Terlihat rusak dan berkedip. |
| Objek **di dalam air** (`ponds`) | Kecuali benda air: teratai, perahu, dermaga, kerikil. |
| Objek di luar atau di tepi batas peta | Tidak terlihat atau tidak terjangkau. |

## 3. Kepadatan & ritme

- **Permukiman:** objek mengelompok per fungsi (pasar, bengkel, kebun), dengan ruang lega di antaranya. Alun-alun tetap lapang.
- **Alam:** objek interaktif jarang-jarang, sekitar 1 per layar, supaya terasa sebagai **penemuan**. Jangan menaruh 5 objek interaktif berdempetan.
- **Jangan menambah objek interaktif baru tanpa tempat yang masuk akal.** Kalau tidak yakin, usulkan dulu ke pemilik (lihat `docs/WORLD_DESIGN.md`).

## 4. Pengecualian yang disengaja

Kalau penempatan "melanggar" tapi memang disengaja oleh desain (misalnya air mancur di tengah alun-alun, pintu rumah pohon di batang pohon, atau batu yang melingkari pulau kuil di danau), beri tanda dengan **alasan yang jelas**:

```js
['fountain', 800, 640, { ok: 'air mancur di tengah alun-alun pasar' }]
```

Tanda `ok` tanpa alasan, atau dengan alasan terlalu pendek, akan ditolak pemeriksa.

## 5. Aset gambar

- **Periksa hasil potongan dengan mata sebelum dipakai.** Buat lembar kontak (perbesar 4×) dan pastikan isinya memang benda yang dimaksud. Gambar `well.png` dulu ternyata potongan jalan pasir, dan `treeWoodsBig.png` ternyata potongan rumput di air.
- Nama file harus sesuai isi gambar.
- Gambar yang salah potong dipindah ke `assets/raw/salah-potong/`, jangan dipakai.
- Setiap nama di `IMG_LIST` harus punya file di `assets/img/`, dan setiap `OBJ` yang memakai `i_<nama>` harus ada di `IMG_LIST` (pemeriksa mengecek keduanya).
- Objek gambar-kode: fungsi `art<Nama>()` dengan `mkC(w, h)`, lalu tekstur didaftarkan otomatis.
- Item baru: buat ikonnya di `ICONS_DEF` (`art/items.js`). Ikon cadangan otomatis hanya jaring pengaman.

## 6. Setelah menaruh objek

1. `node tools/check-layout.js` → 0 masalah.
2. Lihat screenshot area itu (tes Playwright atau browser), jangan hanya percaya angka koordinat.
3. Catat singkat di bagian Status `AGENTS.md`, maksimal 1 baris per fitur. Jangan menulis paragraf panjang.


## Area berpagar (kandang, kebun)

Area seperti `ranch` di data peta diperiksa `check-layout.js`: pagarnya tidak boleh menumpuk **gambar** objek (tinggi dibaca dari PNG asli), menutup jalan, atau berisi NPC/hewan. Contoh kesalahan nyata: kandang pertama menumpuk atap rumah dan pohon jeruk karena hanya kotak tabrakan yang dicek.

## Lampu jalan & cahaya malam

- Lampu jalan (`lamp`, `lampPost`, `city_lamp*`) berdiri di **tepi** jalan; pastikan tidak memblokir jalur pemain maupun titik pintu.
- Bangunan baru yang berjendela pada Godot 4.7.2 memakai kaca biru langit standar (`GLASS_HI #92ccd8` / `GLASS_L #5595a9`) sehingga **`NightLightFx`** mendeteksi jendela dan menyalakan pendar malam + gorden secara otomatis.

---

## 7. Aturan Penempatan Bangunan 50° & Ornamen (Godot 4.7.2 — Aktif)

### 7.1 `LayeredBuilding` 4-Layer & `RoofFadeArea`
- **Root Origin:** Selalu berada di **dasar tengah (`bottom-center`)** bangunan (`offset = Vector2(-W/2, -H)` pada `Sprite2D` dengan `centered = false`).
- **Urutan Z & Y-Sort:** Root `Node2D` wajib `y_sort_enabled = true`. `PorchFloor` di `z_index = -1` (dapat diinjak pemain), `Body` dan `FrontRailing` bertipe `StaticBody2D` (Y-sorted terhadap Arka & NPC), sedangkan **`Roof` wajib `z_index = 7`** (selalu di atas Doll V2 `z=1..6` agar pemain/NPC yang melintas di belakang bangunan tidak muncul di atas atap).
- **`RoofFadeArea`:** `Area2D` dengan `collision_layer = 0`, `collision_mask = 2` (layer pemain), menutupi bidang atap di belakang dinding utama sehingga `Roof` memudar ke **`alpha = 0.32`** secara halus.
- **Bersihkan Override Peta Usang:** Saat meng-upgrade scene dari `building_prop.gd` (`StaticBody2D`) ke `LayeredBuilding` (`Node2D`), wajib hapus atribut `type="StaticBody2D"` dan `script = ExtResource("...building_prop.gd")` pada instansi bangunan di berkas peta `godot/maps/*.tscn` agar tipe node tidak bentrok.

### 7.2 `WindmillRotor` pada Kincir Angin (`windmill.tscn` & `layered_village_mill.tscn`)
- Pasang node **`WindmillRotor`** sebagai **anak langsung dari `Roof`** dengan `z_as_relative = true` dan `z_index = 1` (menghasilkan `z` efektif `8` di depan kubah atap terakota utuh). Dengan demikian baling-baling otomatis ikut memudar ke `0.32` saat pemain berjalan di belakang kincir.

### 7.3 Kanopi Walkable 2-Layer (`yard_pergola.tscn`)
- Struktur terbuka beratap kisi/sulur seperti **`yard_pergola`** memakai 2 layer (`Body` tiang + lantai batu + bangku belakang; `Roof` kisi kayu + mawar rambat di `z_index = 7`).
- Kolisi hanya dipasang pada bangku belakang (`BenchCol`) dan dua pilar samping (`PillarLeftCol`, `PillarRightCol`), menyisakan lantai tengah selebar `~60 px` yang **100% dapat dilewati pemain**, sementara `RoofFadeArea` memudarkan atap mawar ketika pemain masuk ke bawah atau melintas di belakang pergola.

### 7.4 Rumah Deret 2-Layer `ModularHouse` (`godot/systems/world/modular_house.gd`)
- Seluruh **62 instansi aktif** `modular_house.tscn` di 4 distrik Kota Lumina (`kpasar: 26`, `kbawah: 19`, `kpermukiman: 13`, `kgate: 4`) berderet rapat dengan jarak antar-pusat minimum **`56–80 px`** (`kpasar` paling rapat `56 px`).
- Karena itu, aset pengganti `city_row_1..5` **wajib berlebar `80 px` (`80×112 px`)** dengan kolisi tetap **`64×42 px` @ `(0, -23)`** agar tidak ada benturan jalan, pintu, atau koordinat save.
- Visual dipisah menjadi `BodyVisuals (z = 0)` dan `RoofVisuals (z = 7)`. Shader `roof_recolor.gdshader` (`roof_cutoff_y = 1.0`) dan `RoofFadeArea` (`alpha = 0.32`) hanya dikenakan pada `RoofVisuals`. Varian etalase (`city_row_4`, slot `base_variant = 8`) dilarang memiliki kanopi permanen agar tidak bertabrakan dengan `awning_color = 1..5`.

### 7.5 Ornamen Air Mancur & Kolam (`fountain`, `acad_fountain`, `star_pond`)
- **`fountain.png` (`84×85`, `offset (0, -42.5)`)** dan **`sp_b_acad_fountain.png` (`64×64`, `offset (0, -32)`)** harus menyelaraskan puncak pancuran, bibir mangkuk, dan pusat kolam dengan koordinat animasi **`FountainWaterRig`** (`godot/systems/world/fountain_water_rig.gd`).
- **`sp_b_star_pond.png` (`124×89`, `offset (0, -44.5)`)** di `river.tscn` menjaga kotak kolisi `110×52 @ (0, -28)` dan palet batu-sungai diskrit (`<= 40` warna, outline `#2e1e22`).
