# Gerakan Arka di game utama

Buka **☰ → Gerak** atau tekan **Y**. Pilih satu gerakan untuk memainkannya
pada Arka dengan pakaian yang sedang dipakai. Pilih **Berhenti** untuk
mengakhirinya. Tombol **Aksi** atau **E** juga mengakhiri gerakan berulang.

| Tab | Klip | Pemakaian |
| --- | ---: | --- |
| Santai | 8 | Duduk di bangku, bersila, mengayun kaki, membaca, menghangatkan tangan, bermain suling, peregangan dan bersandar. |
| Harian | 10 | Saat diam Arka bernapas, menoleh, meregang dan menggaruk kepala. Berjalan, berlari dan berhenti memakai pose peralihan. |
| Kerja | 6 | Menebang, menambang, menjawab dialog, memancing, menyiram dan mengambil barang. |
| Kegiatan | 8 | Mencangkul, menanam, memanen, memasak, makan, minum, membuka dan membawa peti. |
| Jelajah | 8 | Mengerem, berbalik, melompati pagar, naik ke tepian, mengendap, mendarat, meniti dan meluncur di dinding. |

## Interaksi

- Gunakan **Aksi** di bangku untuk beristirahat. Saat duduk, pilih membaca,
  mengayun kaki atau peregangan. Bergerak atau tekan **Aksi** untuk berdiri.
  Bangku yang muncul untuk memperagakan pose di tempat kosong tidak memulihkan tenaga.
- Pilih **Mengendap** atau **Meniti**, lalu gerakkan Arka untuk melangkah pelan.
  Meniti juga aktif otomatis saat berjalan di jembatan. Jarak deteksi musuh tetap sama.
- Hadap pagar kebun lalu tekan **Aksi** saat muncul petunjuk lompat.
  Ruang di sepanjang lintasan dan di tempat mendarat diperiksa kembali sebelum berpindah.
  Naik ke tepian mengikuti titik keluar dari air yang berlaku di peta.
- Gunakan interaksi dunia, tas, dan dapur untuk melakukan pekerjaan sungguhan.
  Memilih pose dari menu tidak menghasilkan atau mengurangi barang.
  Membawa peti dan meluncur di dinding memperagakan gerak di tempat.
  Suling menampilkan nada secara visual.

## Memperbarui atlas

Data klip berada di `godot/assets/rig_3d_v2/gerak/klip.gd`. Setiap klip punya
delapan baris arah. Jumlah kolom sama dengan jumlah frame per arah. Rig
memuat lapisan tubuh, wajah dan busana sesuai pilihan pemain. Mengganti
busana yang tersedia tidak memerlukan bake ulang.

Untuk membangun ulang semua lapisan dari sumber eksperimen, gunakan Node.js
dengan `@napi-rs/canvas` dan Godot 4.7.2. Jalankan dari akar proyek.
Ekspor properti memakai data titik tangan dan sumber panggung dari pratinjau
seri terkait. Perbarui data tersebut lebih dulu bila koreografi berubah.

```sh
export G=/Applications/Godot.app/Contents/MacOS/Godot
staging="$(mktemp -d)"
node eksperimen/pasang_gerak_arka.cjs "$staging" --bake
node eksperimen/pasang_gerak_arka.cjs "$staging" --properti
"$G" --headless --path godot --import --quit
```
