---
name: vfx-gerak-lumina
description: Buat atau poles pratinjau VFX tempur pixel art dengan metode Komet Senja. Gunakan saat efek jurus perlu mengikuti pose, menyambung antarfase, memperjelas benturan, atau menerjemahkan acuan gerak menjadi siluet piksel yang bisa dibandingkan bingkai demi bingkai.
---

# VFX Gerak Lumina

Mulai dari pertanyaan visual yang ingin dijawab pemilik. Untuk Komet Senja, pertanyaannya adalah apakah pemain bisa mengikuti api yang sama dari kaki Arka sampai gulungannya lepas di tanah.

## Pelajari contoh yang bisa diputar

Di proyek Legenda Lumina, buka `eksperimen/Komet_Senja.html` dan baca `docs/BEDAH_VFX_KOMET.md`. Dalam paket portabel, contoh mandiri ada di `references/Komet_Senja.html` relatif terhadap skill. Berkas HTML memuat kode Canvas 2D dan atlas. Cari nama fungsi langsung agar data gambar base64 di baris panjang tidak memenuhi konteks.

1. Jeda di **Terjun**, **Hantam**, lalu **Pecah**. Pada tiap waktu, tukar **Sebelumnya** dan **Api baru**. Perhatikan ruang kosong di bawah ujung jingga dan posisi pangkal kuning.
2. Lihat **Detail api · 9 bingkai**. Geser satu pose tiap 40 ms. Amati kapan tepi menyatu, mulai cekung, lalu lepas menjadi pulau kecil.
3. Pilih **Api saja**, lalu **Semua lapisan**. Putar **Ulangi benturan** pada 0,25× untuk mencari lompatan bentuk. Putar lagi pada 1× untuk menilai tenaga benturan.

## Terapkan pada jurus yang diminta

1. **Ukur gerak asli.** Cari atlas tubuh, lintasan, durasi per pose dan waktu kontak. Tetapkan kontak sebagai 0 ms. Pilih titik pangkal yang terlihat pada tubuh atau di tanah. Catat apa yang bergerak sebelum dan sesudah kontak. Pertahankan pose dan waktu serangan selama perbandingan VFX.
2. **Pilih fase acuan.** Bila pemilik menyukai satu fase, rekam cirinya secara spesifik. Untuk Pecah, cirinya adalah pangkal kuning padat, puncak jingga membulat, cekungan yang membuka, dan serpihan melengkung yang lepas. Tulis ciri mana yang tetap dan mana yang berubah mengikuti gerak. Pertahankan identitas bahan pada jurus lain. Misalnya untuk air, pelajari bibir gelombang, rongga di bawahnya, dan bentuk tetesan.
3. **Gambar perubahan siluet.** Rancang pose kunci untuk bentuk luar, bagian tengah, inti terang, dan potongan yang terlepas. Periksa bentuk pada ukuran piksel akhir sebelum menambah cahaya. Jika efek terasa seperti stiker membesar, ubah kontur dan ruang kosong pada pose berikutnya. Dalam contoh, `poses`, `crowns` dan `capArt` menyimpan kurva serta rincian tiap pose. `drawFireTile` merendernya sekali untuk dipakai ulang.
4. **Sambungkan fase lewat waktu.** Gunakan satu jam klip untuk memilih pose efek. Selama di udara, kunci pangkal pada anggota tubuh dan gunakan riwayat posisi untuk menentukan lengkungan. Mendekati kontak, arahkan bentuk menuju lebar dan posisi awal efek tanah. Begitu menapak, kunci efek tanah di lokasi kontak meski tokoh sudah bergerak. Pertahankan indeks animasi saat berganti fungsi gambar. Lihat `flamePose`, `airFire` dan `fireFlow`.
5. **Pisahkan ritme.** Tempatkan puncak cahaya di kontak. Biarkan bentuk melebar sesudahnya, lalu sisakan bahan yang lebih lambat seperti debu atau batu yang memantul. Beri kedua sisi tinggi, fase dan lama hidup yang berbeda bila gerak mendukungnya. Di `frame`, periksa urutan gambar agar muka, kaki dan sasaran tetap terbaca. Bedakan efek lingkungan dari reaksi musuh yang benar-benar terkena.
6. **Buat pembanding luring.** Simpan eksplorasi baru secara terpisah. Gunakan waktu, pose, latar, posisi target dan pola acak yang sama saat berpindah versi. Sediakan jeda, geser waktu, kecepatan lambat, tombol fase, serta pemisahan efek utama dan cahaya. Jika tugas hanya studi visual, pertahankan kode game dan aset sumber.

## Angka contoh Komet Senja

Gunakan angka ini untuk mereproduksi contoh. Ukur ulang jika jurus, bahan, atau kecepatan berubah.

| Bagian | Pilihan dalam contoh |
| --- | --- |
| Tubuh | 33 ms per pose, kontak pada indeks 30 atau 990 ms dari awal. Pratinjau tenggara berukuran 208 × 124 px. |
| Api | 9 pose × 40 ms = 360 ms. Kiri maju 3 pose atau 120 ms. Jeda kontak simulasi menahan jam klip selama 75 ms pada 1×. |
| Warna | `roll` menyaring alfa di bawah 120/255 dan memilih empat warna isi, dari `#ff9200`, `#ffb400`, `#ffd500` hingga `#fffa0c`. Pijar digambar terpisah. |
| Peralihan | Pangkal membuka selama 66 ms terakhir di udara. Saat kontak api tertekan, lalu melebar ke dua sisi selama 82 ms. Cahaya kontak mereda selama 104 ms. |
| Pemeriksaan | Bandingkan −89, −33, −1, 0, +33, +99 dan +176 ms. Periksa juga akhir sisa efek dan sambungan pose terakhir ke pertama. |

Rumus dalam contoh memakai waktu relatif bertanda. Pembulatan ke bawah menjaga frame sebelum kontak tetap di pose sebelumnya. Modulo ganda menjaga indeks positif selama Terjun.

```js
function poseApi(ms, sisiKiri) {
  const indeks = 7 + Math.floor(ms / 40) + (sisiKiri ? 3 : 0)
  return ((indeks % 9) + 9) % 9
}
```

## Tinjau sebelum menunjukkan hasil

- Jika bentuk berubah mendadak di kontak, bandingkan dua bingkai terakhir di udara dan dua pertama di tanah tanpa pijar. Cek posisi pangkal, indeks pose, arah, dan lebar.
- Jika semua bagian sama terang, periksa versi hitam putih pada ukuran permainan. Kurangi pijar dan jumlah bara lebih dulu. Hitungan piksel terang membantu membandingkan versi dengan latar identik, tetapi keterbacaan tokoh tetap dinilai secara visual.
- Jika jurus terasa ringan, pisahkan waktu berhentinya kaki dari waktu berhentinya api dan puing. Jika terasa mengambang, cek bayangan di tanah dan posisi pangkal terhadap telapak.
- Laporkan sudut yang benar-benar ditinjau, bagian simulasi, dan status integrasi. Contoh ini hanya menampilkan tenggara dan dua sasaran yang diasumsikan terkena. Lebar api dekoratif melampaui radius 37 px sehingga tidak bisa langsung dijadikan penanda jangkauan.

## Contoh permintaan

> Gunakan $vfx-gerak-lumina untuk memoles [nama jurus]. Jadikan [fase atau acuan] patokan bentuk dan warna. Pertahankan pose tubuh dan waktu kontak. Buat pratinjau luring dengan versi lama dan baru pada waktu yang sama. Tinjau sambungan sebelum, saat, dan sesudah kontak pada 0,25× dan 1×. Tunjukkan hasilnya beserta hal yang belum diuji. Biarkan game utama tetap utuh.
