# Lumina AI Pixel Cleaner untuk Aseprite

Skrip pendamping (`lumina_ai_cleaner.lua`) untuk membersihkan variasi warna berlebihan dan *noise* pada gambar *generate AI* langsung di Aseprite (mendukung area seleksi parsial maupun 1 layer penuh, bisa di-undo `Cmd+Z`).

## Cara Memasang di Aseprite (3 Langkah)

1. Buka Aseprite lalu klik menu **`File -> Scripts -> Open Scripts Folder`**.
2. Salin berkas `tools/aseprite_plugins/lumina_ai_cleaner.lua` ke folder script Aseprite tersebut.
3. Kembali ke Aseprite, klik **`File -> Scripts -> Rescan Scripts Folder`**, lalu jalankan **`File -> Scripts -> lumina_ai_cleaner`**.

## Tips Pemakaian Cepat (Contoh Atap Genteng / Dinding AI)

- **Merapikan sebagian gambar saja (seperti genteng bagian kanan):**
  Buat seleksi (`M` / Lasso) di bagian yang masih kotor -> jalankan `lumina_ai_cleaner` -> pilih `Auto K-Means++ (N Warna)` (`Jumlah Warna = 6..12`), set **`Ratakan Bidang = 2 - Rapi Blok (Rekomendasi)`** (atau `3 - Super Rata` jika ingin sangat datar/cel-shaded) -> klik **Bersihkan**.
- **Supaya warna selalu konsisten dengan contoh rapi:**
  Gunakan *eyedropper* / `Create Palette from Current Sprite` dari sisi yang sudah rapi -> pilih mode **`Snap ke Palet Aseprite Aktif`**!
- **Jalur langsung di Godot:**
  Fitur yang sama (termasuk **`Rata Bidang`** `0..3` & proteksi sela gelap 1 px) juga tersedia di Godot Editor pada tab dock **`Pixel Cleaner`** (`addons/lumina_pixel_cleaner`) dengan pratinjau `Sebelum | Sesudah` hingga `8x`, strip palet warna, cadangan otomatis, & pemulihan 1 klik.
