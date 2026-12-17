# Komet Senja · Bagaimana membuat pendaratan terasa berat

[Buka studi gerak luring](../eksperimen/Komet_Senja.html) · [Catatan sebelumnya tentang jangkauan serangan](RISET_VFX_ARKA.md)

Untuk menerapkan metode ini pada jurus lain, ikuti [panduan VFX Gerak Lumina](../.agents/skills/vfx-gerak-lumina/SKILL.md). Contoh permintaan untuk agen ada di bagian akhir panduan.

**Keputusan artistik yang diuji** — Biarkan pemain mengikuti dua jejak api dari kaki Arka sampai ke tanah. Ketika kaki berhenti, arah gerak api berbelok ke kiri dan kanan. Tanah masih bergerak setelah Arka kembali tegak. Perubahan arah dan perbedaan waktu berhenti itu yang memberi kesan ada tenaga berpindah dari tubuh ke tanah.

## Revisi api bergulung

[GIF acuan dari pemilik](https://i.pinimg.com/originals/85/91/58/8591584157161d0a007c8165676e35f1.gif) berukuran 272 × 272 dengan sembilan bingkai berdurasi 40 ms. Yang paling menonjol saat diperlambat adalah perubahan bentuk ruang kosong di bawah puncak api. Mula-mula bagian jingga masih menyatu dengan pangkal, lalu cekungannya makin dalam hingga tersisa dua lengkungan tipis.

Di versi **Api baru**, sembilan pose digambar ulang dengan kurva terpisah untuk bagian luar, arus panas, inti kuning dan gulungan yang lepas. Palet jingga dan kuning menjaga api tetap berbeda dari kilatan kontak. Di kiri, api menjalar rendah dan mereda lebih awal. Di kanan, api naik lebih tinggi. Kedua sisi berselisih tiga bingkai atau 120 ms dalam siklus. Pijar mengikuti siluet tiap bingkai.

**Terjun → Hantam → Pecah.** Ketiga fase memakai sembilan pose api yang sama. Saat Terjun, dua gulungan mengikuti kaki Arka. Pangkalnya mulai melebar 66 ms sebelum kontak. Saat Hantam, gulungan tertekan mendatar dan kilatan hangat menerangi tanah. Siklus api terus berjalan saat masuk ke Pecah, sehingga ujung jingga yang melengkung bisa terlepas dari inti kuning. Tombol fase yang menyala menunjukkan posisi klip.

Pilih **Detail api · 9 bingkai** di daftar lapisan untuk melihat satu siklus 360 ms. Dalam adegan tempur, centang **Ulangi benturan** lalu beralih antara **Sebelumnya** dan **Api baru** pada waktu klip yang sama. Respons tanah, pose tubuh, dan posisi musuh dibuat sama. Ini studi gambar ulang satu arah yang belum terpasang di Godot.

## Kenapa Komet perlu perlakuan sendiri

Di [sumber pose](../godot/assets/rig_3d_v2/arka_v35.gd), Arka berputar di udara, mencapai ketinggian 24 px pada bingkai 21 lalu mendarat pada bingkai 30. [Data kombo](../godot/core/kombo.json) menetapkan 33 ms per bingkai, benturan pada 990 ms dan radius 37 px. [Pembuat jejak](../eksperimen/arka_v35/jejak.lua) mengikuti dua kaki mulai bingkai 23. Ketika mendarat, Komet mendapat pola 17 percikan selama tujuh bingkai yang juga dipakai jurus area lain. Identitas gerak sudah kuat di udara. Di tanah, ciri khas itu menghilang terlalu cepat.

### Pengukuran atlas V3.5

Saya hitung piksel efek yang terlihat di bingkai 23–36 untuk delapan arah. Nomor bingkai mulai dari nol. Setiap piksel [lapisan depan](../godot/assets/rig_3d_v2/v3_jurus/arka_komet_depan.png) yang memiliki alfa di atas nol dihitung sekali. Piksel [lapisan belakang](../godot/assets/rig_3d_v2/v3_jurus/arka_komet_belakang.png) dihitung bila bebas dari tutupan [tubuh](../godot/assets/rig_3d_v2/v3_jurus/arka_komet.png) dan lapisan depan. Posisi tubuh dalam sel efek 104 × 96 mengikuti [lintasan](../godot/assets/rig_3d_v2/v3_jurus/lintasan.json), dengan offset bulat (12 + x, 14 + y − tinggi).

| Arah | Bingkai terluas | Waktu sebelum mendarat | Piksel saat terluas | Piksel saat mendarat |
| --- | ---: | ---: | ---: | ---: |
| Selatan | 27 | 99 ms | 76 | 22 |
| Barat daya | 25 | 165 ms | 103 | 32 |
| Barat | 26 | 132 ms | 132 | 42 |
| Barat laut | 27 | 99 ms | 106 | 40 |
| Utara | 24 | 198 ms | 73 | 36 |
| Timur laut | 24 | 198 ms | 138 | 46 |
| Timur | 25 | 165 ms | 127 | 64 |
| Tenggara | 27 | 99 ms | 106 | 38 |

Di arah tenggara, luas efek turun sekitar 64% saat kontak. Luas saja tidak mengukur kekuatan benturan. Satu kilatan kecil yang kontras bisa mengalahkan jejak panjang yang redup. Hitungan ini juga belum mencakup [cincin yang dipanggil Godot](../godot/systems/player/states/player_attack.gd), efek saat musuh terkena, atau getaran kamera. Karena itu, studi berikutnya menguji terang-gelap dan tempo secara terpisah.

## Apa yang dipelajari dari karya lain

| Sumber | Teknik yang menarik | Penerapan pada Arka |
| --- | --- | --- |
| [Jenny Liu membedah Ground Slam di 80 Level](https://80.lv/articles/powerful-impact-vfx-with-destruction-in-unreal-engine-5) | Liu mengatur saturasi adegan dan kontras garis gerak pada momen kontak. Ia menyipitkan mata untuk memeriksa pusat perhatian saat detail hilang. | Redupkan latar saat terjun, sisakan kontras tinggi di kaki, lalu periksa versi kecil dan hitam putih. Hindari kilatan putih selayar yang menyembunyikan pose. |
| [Rayane Saada membedah Fire Beam di 80 Level](https://80.lv/articles/using-unreal-engine-to-make-an-anime-inspired-stylized-fire-beam-vfx) | Tenaga terkumpul, lepas mendadak, lalu tiap bagian menyusut dengan tempo berbeda. Saada juga membayangkan bunyi untuk menilai ritme. | Desis menanjak mengikuti putaran, satu dentum saat mendarat, beberapa ketukan kecil saat batu turun. Ini panduan tempo untuk studi tanpa suara. |
| [Sprite Fusion · Explosion](https://www.spritefusion.com/pixel-art-vfx/explosion) | Satu ledakan menjelaskan beberapa bahan melalui kilatan, api yang mendingin, tanah terangkat dan jejak hangus. | Api meruncing dan pecah. Batu berputar, jatuh dan memantul. Debu bergulung lebih lambat. Cahaya pada retakan padam dari ujung. |
| [Sprite Fusion · Impact](https://www.spritefusion.com/pixel-art-vfx/impact) | Arah lontaran dan perubahan ketebalan aksen memperjelas arah kontak. | Untuk tinju, arahkan aksen pendek ke belakang sasaran. Pada Komet, arah gerak vertikal berubah menjadi semburan mendatar di permukaan. |
| [Riot Games · Kriteria VFX](https://www.riotgames.com/en/news/vfx-contest-league-valorant-2023) dan [keterbacaan saat bermain](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/) | Warna, nilai terang-gelap, bentuk dan waktu perlu mendukung informasi permainan. | Bedakan bagian dekoratif yang terbang jauh dari pusat bahaya di tanah. Musuh yang benar-benar terkena harus tetap terlihat di tengah efek. |

### Tiga contoh piksel yang diperiksa per bingkai

Saya merender contoh dari pustaka lokal dan mencocokkan urutannya dengan kode. Waktu berikut milik contoh tersebut. Komet memakai tempo yang lebih pendek agar arena segera bersih.

- [Critical Hit](../assets_local/vfx_library/pixelfx/src/fx/impacts/crit-hit.js) mencapai skala 1,3 pada 25 ms. Ketebalan turun menjadi 72% pada 58 ms dan 30% pada 92 ms. Aksen inti berakhir pada 125 ms, sementara percikan masih bergerak. Ini cara membuat satu pukulan terasa cepat tanpa memotong seluruh ekornya.
- [Ground Slam](../assets_local/vfx_library/pixelfx/src/fx/impacts/ground-slam.js) memberi cahaya putih 140 ms, cahaya hangat 600 ms, dan umur batu 1,9–2,7 detik. Saat cahaya melemah, bayangan dan pantulan batu masih menjelaskan posisi lantai.
- [Meteor](../assets_local/vfx_library/pixelfx/src/fx/fire/meteor.js) menghantam pada 0,62 detik. Pada sampel 0,67 detik pusatnya putih, sekitar 1–1,33 detik api berganti asap, dan pada 2 detik bekas benturan masih tersisa. Perubahan bahan membuat waktu terasa berlalu meski pusat ledakan tetap di tempat.

## Eksperimen Komet Senja

Semua waktu di bawah relatif terhadap kontak. Pada kecepatan 1×, pemutar menahan kontak sekitar 75 ms untuk menyimulasikan kedua musuh terkena. Jam klip berhenti selama jeda. [Musuh di game](../godot/systems/enemies/enemy_base.gd) sudah memicu jeda dan getaran saat menerima serangan berat. Gunakan pemicu yang ada jika studi diterapkan.

| Waktu klip | Hal yang perlu terbaca | Keputusan visual |
| --- | --- | --- |
| −505 sampai −205 ms | Kaki berputar di atas tanah | Ikuti riwayat posisi dua ujung kaki. Jauhkan bayangan dari tubuh sesuai tinggi lompatan. |
| −205 sampai 0 ms | Arka menukik | Ujung jingga melengkung ke atas dan pangkal melebar menjelang kontak. Cahaya hangat tumbuh di tanah sementara latar hutan meredup. |
| 0 sampai +33 ms | Kedua musuh menerima benturan yang sama | Gulungan api memendek. Cahaya memantul sebentar di tanah dan pada kedua musuh saat mereka terpental. |
| +33 sampai +165 ms | Tenaga menyebar setelah kaki berhenti | Sapuan rendah di kiri dan gulungan tinggi di kanan membuka ruang di tengah. Pecahan melewati belakang tubuh, bayangannya tertinggal di tanah. |
| +165 sampai +415 ms | Api kehilangan panas | Inti kuning mengecil, gulungan jingga lepas, dan asap yang tadinya terkena cahaya dari bawah menjadi ungu kecokelatan. |
| +415 sampai +850 ms | Arena kembali terbaca | Batu memantul, beberapa bara naik, retakan menggelap dan bekas hangus memudar. |

**Pemilihan siluet.** Semburan tegak bersaing dengan kepala dan arah jatuh Arka. Semburan datar terlihat seperti sapuan sepanjang tanah. Versi pertama membelah ke samping dengan ujung runcing yang kembali melengkung ke atas. Revisi memakai gulungan membulat sesuai GIF acuan. Pada iterasi awal, pecahan menutup muka Arka dan asap menelan musuh di belakang. Urutan gambar diubah supaya wajah dan kedua sasaran tetap terbaca.

**Pemeriksaan hitam putih.** Pada kanvas 208 × 124 arah tenggara versi Api baru, saya menghitung piksel sangat terang dengan ambang sederhana 0,2126R + 0,7152G + 0,0722B > 220 pada kanal 8 bit. Dari 13 sampel antara −264 dan +660 ms, angka tertinggi ada saat kontak. Ada 178 piksel pada −33 ms, **977 saat kontak**, 445 pada +99 ms, 123 pada +264 ms dan 13 pada +396 ms. Kilatan memuncak lebih awal daripada lebar semburan api. Hitungan ini mencakup seluruh adegan termasuk musuh, sehingga tidak bisa dibandingkan langsung dengan luas alfa atlas di atas.

## Batas studi dan syarat sebelum masuk game

Studi memakai satu arah, satu latar hutan dan dua Bola Lumut yang diasumsikan terkena. Tombol **Atlas** menampilkan lapisan tubuh dan efek V3.5 dalam adegan pembanding yang sama. Ketiga pilihan menyimulasikan reaksi musuh. Pemutar ini tidak menjalankan logika Godot, audio, angka damage, HUD, atau pemeriksaan tabrakan. Gerakan tubuh tetap memakai atlas proyek.

1. Periksa di 480 × 270 dengan HUD, lalu di panel pratinjau yang lebih kecil. Jika dua sasaran menyatu dengan api, kurangi kepadatan bara dan cahaya pantul lebih dulu.
2. Periksa delapan arah di rumput terang dan gua gelap. Efek tanah harus tetap di titik benturan ketika Arka bergerak lagi. Sesuaikan warna debu dengan permukaan.
3. Coba satu musuh di luar jangkauan. Ujung api dekoratif dalam studi melewati radius 37 px sehingga belum layak menjadi penanda jangkauan. Batasi daerah terang di tanah dan nyalakan reaksi hanya pada sasaran yang menerima damage.
4. Coba serangan berikutnya saat sisa debu masih ada. Turunkan kontras sisa debu jika menutupi aksi baru. Ukur biaya efek di Android sebelum memilih jumlah lapisan.
5. Pertahankan watak tiap jurus. Untuk Mata Topan, uji daun yang terseret arus lalu terlepas searah putaran. Untuk Gerhana, uji cahaya tepi yang tertarik ke dalam dan pusat yang sesaat menjadi gelap. Keduanya masih hipotesis desain.
