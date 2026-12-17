# Papan Pengembangan Legenda Lumina

Tujuannya: tahu apa yang dikerjakan sekarang, apa yang perlu dicek, dan apa yang bisa menunggu.

**Alur:** Backlog → Dikerjakan → Siap dicek → Selesai. Ambil satu tiket dulu. Pindahkan ke **Siap dicek** setelah ada hasil yang bisa diperiksa; tandai **Selesai** setelah kriteria lolos. Jika terhambat, catat kendalanya dan langkah berikutnya di tiket.

## Tiket awal

| ID | Tiket | Status | Langkah berikutnya |
| --- | --- | --- | --- |
| LL-001 | Pastikan animasi Arka II yang baru dipakai saat menyerang | Siap dicek | Catatan proyek menyebut integrasi dan pemeriksaan headless sudah dilakukan. Masih perlu membedakan animasi lama dan baru pada build yang dipakai pemilik. |
| LL-002 | Tampilkan judul misi lengkap di HUD | Backlog | Periksa batas 22 karakter di `godot/ui/hud.gd` dan pemotongan di `godot/ui/hud.tscn`. Coba judul dua baris tanpa menabrak minimap. |

**Cek sebelum menutup tiket**

- **LL-001:** Dengan gaya Pedang Arka II dipilih, tiga serangan dasar dan pamungkas memakai gerakan yang sesuai dengan pratinjau. Jika tidak sama, catat gaya, build, dan langkah untuk mengulanginya.
- **LL-002:** Judul “Gerbang Seribu Lentera” terbaca utuh pada ukuran HUD yang didukung. Tombol misi tetap bisa dibuka, dan panel tidak menutupi minimap. Utamakan cek dari berkas atau headless; buka game untuk review visual hanya jika pemilik memintanya.

## Peta kode singkat

- `godot/ui/`: HUD, menu, dan layar pemain.
- `godot/systems/`: gameplay, karakter, dan dunia.
- `godot/core/` dan `godot/autoload/`: data game dan layanan bersama.
- `godot/assets/`: aset game. `godot/tests/`: pemeriksaan otomatis.

## Format tiket baru

**LL-XXX — Judul:** masalah atau hasil yang diinginkan.  
**Status:** Backlog, Dikerjakan, Siap dicek, atau Selesai.  
**Langkah berikutnya:** satu tindakan yang jelas.  
**Lolos kalau:** hasil yang bisa dilihat atau diuji.

Papan ini dipakai dulu di repo. Kalau nanti perlu pembagian tugas, komentar, atau riwayat per tiket, format bug, fitur, QA, dan aset sudah tersedia di [template issue](../.github/ISSUE_TEMPLATE/).
