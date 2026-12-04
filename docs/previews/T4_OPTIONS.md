# T4 — Opsi Feedback UI

Status: **preview saja**. Belum ada perubahan pada kode, scene, lokalisasi, atau aset game.

Ketiga mockup dirancang pada kanvas dasar **480×270**, lalu diekspor menjadi **1440×810 (3× nearest-neighbor)**. Latar memakai tangkapan layar Desa Lumina nyata; peti tambahan memakai aset game `int_chest.png` agar indikator NPC, peti, dan pintu dapat dibandingkan dalam adegan yang sama. HUD dasar, ikon jurus, kayu, perkamen, serta palet mengikuti UI yang sudah ada. Setiap gambar kini juga memuat panel kecil **SENTUH** di kanan bawah sebagai varian Android, menggunakan tombol aksi bundar dan ikon percakapan dari `touch_controls`.

## Opsi A — Lencana Ringkas

![Opsi A](t4_opsi_a.png)

- Interaksi: lencana bundar berikon di atas NPC, peti, dan pintu; target utama memakai aksen emas.
- Cooldown: tirai gelap dari atas slot dengan angka detik.
- Status: ikon kecil berjajar di kanan panel statistik; angka durasi berada pada bidang terpisah di bawah ikon agar tidak menimpa tepi ikon.
- Sentuh Android: tombol Aksi bundar berikon percakapan, tanpa tombol keyboard `E`.

**Kelebihan:** paling hemat ruang, dunia tetap terlihat luas, dan bentuk bundar mudah dibedakan dari panel HUD.

**Kekurangan:** pemain baru harus mempelajari arti ikon; angka status cukup kecil pada layar ponsel.

## Opsi B — Papan Tindakan

![Opsi B](t4_opsi_b.png)

- Interaksi: papan kayu berisi tombol dan kata kerja (`E BICARA`, `E BUKA`, `E MASUK`). Semua bingkai diperlebar agar teks memiliki padding minimal 2 px pada skala 1×; papan peti dan pintu dipisahkan 8 px.
- Cooldown: tirai gelap, angka detik besar, dan garis progres emas.
- Status: chip berikon, nama singkat, dan durasi di bawah panel statistik.
- Sentuh Android: panel terpisah mencontohkan `BICARA` melalui tombol Aksi bundar berikon, bukan huruf `E`.

**Kelebihan:** keterbacaan dan kemudahan belajar terbaik; jenis interaksi serta status tidak bergantung pada hafalan ikon.

**Kekurangan:** paling ramai, dapat menutupi objek kecil bila beberapa target berdekatan, dan membutuhkan ruang lebih banyak untuk terjemahan teks.

## Opsi C — Fokus Kontekstual

![Opsi C](t4_opsi_c.png)

- Interaksi: semua objek yang dapat dipakai mendapat wajik kecil, tetapi hanya target terdekat mendapat wajik emas dan label tindakan penuh.
- Cooldown: progres empat sisi menjaga ikon tetap terbaca; angka hanya muncul saat tersisa kurang dari satu detik.
- Status: ikon vertikal menempel pada panel statistik, dengan meter durasi 1 px tanpa angka tetap.
- Sentuh Android: target aktif tetap tunggal, sedangkan pemicunya memakai tombol Aksi bundar berikon percakapan.

**Kelebihan:** seimbang antara keterbacaan dan kebersihan layar, hierarki target paling jelas, serta cocok untuk PC maupun sentuh karena label hanya muncul pada sasaran aktif.

**Kekurangan:** meter status kurang presisi dibanding angka dan penanda pasif perlu animasi lembut agar tidak terlewat.

## Rekomendasi

Saya merekomendasikan **Opsi C — Fokus Kontekstual**. Pada resolusi 480×270, opsi ini memberi informasi lengkap tanpa tiga papan besar menutupi dunia. Saat implementasi disetujui, label target aktif dapat memakai `[E] BICARA` di PC/controller dan ikon tombol Aksi pada Android; ikon status sebaiknya tetap menyediakan nama serta sisa durasi melalui fokus, hover, atau tekan-tahan.

## Pemeriksaan R8

- Semua teks tindakan berada di dalam bingkai dengan padding minimal 2 px pada skala 1×; label `BICARA` Opsi C juga sudah diperlebar.
- Opsi B memberi jarak 8 px antara papan peti dan pintu; papan NPC berada pada baris terpisah sehingga tidak saling menempel.
- Angka status Opsi A berada dalam chip 9×11 px dengan padding 2 px di bawah ikon, bukan pada outline ikon.
- Ketiga opsi memiliki varian Android pada panel **SENTUH** dan tetap hanya berupa preview; tidak ada kode, scene, lokalisasi, atau aset game yang diubah.

## Pemeriksaan R10

- Teks `E BUKA`, `E MASUK`, dan `E BICARA` pada Opsi B memakai warna gelap `#3a2418` di atas latar krem utama `#ecceac`.
- Rasio kontras WCAG teks terhadap latar krem utama adalah **9,68:1**; terhadap strip krem tergelap `#e9b96e` tetap **8,05:1**, keduanya melampaui target minimum 4,5:1.
- Perubahan dibatasi pada piksel glif ketiga label di `t4_opsi_b.png`; Opsi A/C serta bagian gambar lain tidak diubah.
