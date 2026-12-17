# Bedah gerak empat pamungkas non-api Arka

[Buka pembanding interaktif](../eksperimen/Bedah_GIF_Arka.html) · [Animasi Arka yang sedang ditinjau](../eksperimen/Empat_Pamungkas.html)

Lima GIF pratinjau publik, 101 bingkai. Dua acuan pertama menjawab pertanyaan berbeda untuk Mata Topan. Waktu GIF dimulai pada 0 ms, nomor bingkai dimulai dari 1. Waktu kontak Arka berasal dari [kombo.json](../godot/core/kombo.json) dan dihitung dari awal tiap klip. Usulan di bawah belum diterapkan.

## Cara membaca data

Setiap GIF didekode dengan omggif. Bidang parsial dikomposisikan sesuai aturan penghapusan tiap bingkai. Durasi tersimpan dalam satuan seperseratus detik dan dikonversi ke milidetik. Angka piksel memakai ukuran GIF publik, bukan piksel dunia Godot. Untuk empat GIF Evil Raccoon!, pengukuran mengabaikan kotak logo di seperdelapan kanan bawah pada kedua sumbu. Tanda air lain tetap terlihat dan bisa memengaruhi hitungan warna. Nilai nol berarti warna terpilih tidak terdeteksi. Jangan membandingkan tinggi grafik antarsumber.

## Mata Topan · Cyclone Spin

[Evil Raccoon! di itch.io](https://evil-raccoon.itch.io/pixel-skill-vfx-64-wind) · [GIF asli](https://img.itch.zone/aW1hZ2UvNTI5MDcyNS8zMjMxNjQxMS5naWY=/original/IpZpEH.gif) · 256 × 256 px · 16 bingkai · 1250 ms

Dua potong angin merapat selama 350 ms. Dalam satu pergantian, rentang terang melonjak dari 92 ke 228 px. Debu bertahan setelah angin hilang.

**Usulan untuk Arka** — Kunci dua sapuan pendek pada kaki. Buka celah lebar di depan lutut dan lebarkan arus saat putaran mencapai kontak. Sisakan debu setelahnya. Patokan kontak pada klip Arka adalah 800 ms.

Rentang horizontal piksel #A4DDDB dan #EBEDE9. Lebar mengukur jarak kedua ujung, termasuk ruang kosong di tengah.

| Bingkai | Awal (ms) | Durasi (ms) | Bentang angin terang (px) | Fase | Perubahan yang terlihat |
|---:|---:|---:|---:|---|---|
| 1 | 0 | 100 | 180 | Kumpul | Dua potong angin muncul berjauhan. Belum ada garis yang menghubungkan keduanya. |
| 2 | 100 | 50 | 100 | Kumpul | Keduanya ditarik ke tengah. Celah di sisi depan dan belakang masih terbuka. |
| 3 | 150 | 100 | 99 | Kumpul | Busur kiri menipis. Tepi dingin muncul di sisi kanan dan lubang tengah tetap terbaca. |
| 4 | 250 | 100 | 92 | Kumpul | Lingkaran kecil menegang. Lebar dua warna terang tinggal 92 px sebelum membuka. |
| 5 | 350 | 50 | 228 | Sapu | Dalam satu pergantian pose, bentang terang melebar menjadi 228 px. Daun hijau tertinggal di dalam. |
| 6 | 400 | 50 | 228 | Sapu | Sisi paling tebal beralih ke depan kanan. Debu cokelat mulai terlihat di bawahnya. |
| 7 | 450 | 50 | 220 | Sapu | Sapuan dekat membentuk bibir putih yang lebar. Ujung belakang sudah menipis. |
| 8 | 500 | 50 | 228 | Sapu | Beban putih berpindah ke samping. Lubang di depan membuka dan debu terpisah menjadi gumpalan. |
| 9 | 550 | 50 | 228 | Sapu | Bibir depan kembali tebal, sementara bagian belakang lebih pendek. Daun terangkat di atas lintasan. |
| 10 | 600 | 100 | 211 | Lepas | Kedua sabit memipih. Tepi bawah lebih panjang daripada sisa garis di belakang. |
| 11 | 700 | 50 | 203 | Lepas | Busur mulai putus di kanan dan kiri. Butiran tanah masih menandai batas sapuan. |
| 12 | 750 | 100 | 228 | Lepas | Angin tinggal dua ujung di tepi. Bentang masih lebar meski tinggi warna terang hanya 16 px. |
| 13 | 850 | 100 | 0 | Sisa | Warna terang angin hilang. Debu kiri dan kanan bertahan terpisah di dekat tanah. |
| 14 | 950 | 50 | 0 | Sisa | Gumpalan debu mengecil dan terpisah menjadi bintik. Daun tetap lebih tinggi. |
| 15 | 1000 | 100 | 0 | Sisa | Beberapa garis tanah yang pendek tertinggal di kiri bawah. Bagian tengah sudah kosong. |
| 16 | 1100 | 150 | 0 | Sisa | Hanya sisa hijau di sudut. Jeda akhir 150 ms memberi ruang sebelum putaran berikutnya. |

## Mata Topan · Tornado

[Evil Raccoon! di itch.io](https://evil-raccoon.itch.io/pixel-skill-vfx-64-wind) · [GIF asli](https://img.itch.zone/aW1hZ2UvNTI5MDcyNS8zMjMxNjM4MS5naWY=/original/1T0%2Fd4.gif) · 256 × 256 px · 25 bingkai · 1700 ms

Pusaran naik dari bawah lalu melampaui tinggi yang dipertahankan. Rentang terang turun dari 240 ke 204 px setelah puncak awal.

**Usulan untuk Arka** — Pakai bagian naik saat kaki Arka terangkat. Pertahankan pangkal di tanah, sisakan ruang untuk wajah dan pakai sapuan mendatar dari acuan pertama untuk kontak. Patokan kontak pada klip Arka adalah 800 ms.

Rentang vertikal piksel #A4DDDB dan #EBEDE9. Saat garis berubah warna, ukuran bisa nol meskipun daun dan debu masih ada.

| Bingkai | Awal (ms) | Durasi (ms) | Tinggi angin terang (px) | Fase | Perubahan yang terlihat |
|---:|---:|---:|---:|---|---|
| 1 | 0 | 100 | 0 | Dasar | Daun kecil mendahului pusaran. Sebagian besar bidang masih kosong. |
| 2 | 100 | 50 | 8 | Dasar | Gumpalan terang dan debu muncul di bawah, dekat sumbu corong. |
| 3 | 150 | 100 | 48 | Naik | Putaran pertama naik pendek. Bagian bawah sempit dan ujung atasnya terbuka. |
| 4 | 250 | 50 | 84 | Naik | Satu tingkat baru muncul di atas lilitan bawah. Celah antarlapis masih besar. |
| 5 | 300 | 50 | 120 | Naik | Pita atas melebar ke samping. Debu di kaki corong mulai terbelah. |
| 6 | 350 | 50 | 156 | Naik | Puncak naik lagi. Pita biru gelap mulai mengisi jarak antara garis putih. |
| 7 | 400 | 50 | 192 | Naik | Mulut corong membuka lebih lebar. Daun ikut beredar pada beberapa ketinggian. |
| 8 | 450 | 50 | 240 | Lebih tinggi | Rentang vertikal warna angin mencapai 240 px. Mulut gelap mendekati batas atas. |
| 9 | 500 | 100 | 204 | Putar | Puncak kembali turun. Rentang terang menetap pada 204 px dan dasar tetap sempit. |
| 10 | 600 | 50 | 204 | Putar | Tepi putih berpindah sisi. Garis yang terputus memperlihatkan bagian dalam corong. |
| 11 | 650 | 50 | 204 | Putar | Bagian tengah menebal di satu sisi. Daun bergerak di luar kontur utama. |
| 12 | 700 | 100 | 204 | Putar | Bibir atas menonjol ke samping. Lilitan di bawahnya tetap sempit selama pose 100 ms. |
| 13 | 800 | 50 | 204 | Putar | Potongan putih menyeberang di depan. Bagian gelap di atas mempertahankan kedalaman. |
| 14 | 850 | 50 | 204 | Putar | Satu pita lebar di tengah mengambil alih perhatian dari bibir atas. |
| 15 | 900 | 50 | 204 | Putar | Tepi terang di bawah kembali menonjol. Jarak antarpita berubah sepanjang badan corong. |
| 16 | 950 | 50 | 204 | Putar | Bagian atas menyempit sesaat. Daun terpencar sementara titik bawah tetap di tempat. |
| 17 | 1000 | 100 | 204 | Putar | Ruang di tengah membuka lagi. Garis terang tampak bergeser antartingkat selama 100 ms. |
| 18 | 1100 | 50 | 212 | Putar | Puncak terdorong sedikit lebih tinggi. Beberapa ujung keluar dari siluet utama. |
| 19 | 1150 | 100 | 228 | Putar | Rentang terang naik ke 228 px. Daun berhamburan melewati sisi atas. |
| 20 | 1250 | 50 | 204 | Lepas | Dasar corong memutih dan melebar. Pusaran atas masih terbaca. |
| 21 | 1300 | 50 | 204 | Lepas | Kaki pusaran berubah menjadi gumpalan mendatar. Lapisan atas mulai renggang. |
| 22 | 1350 | 100 | 164 | Lepas | Corong terbuka dari bawah. Pita memanjang ke samping dan pecah jadi garis terpisah. |
| 23 | 1450 | 50 | 0 | Sisa | Lengkungan menjadi deret garis putus-putus. Warna terang yang dilacak sudah hilang. |
| 24 | 1500 | 100 | 0 | Sisa | Ruas memendek dan berubah menjadi bintik. Daun jatuh lebih lambat. |
| 25 | 1600 | 100 | 0 | Sisa | Satu daun hijau tertinggal di bawah. Tidak ada lagi pusat angin. |

## Gerhana Kembar · Black Hole

[Evil Raccoon! di itch.io](https://evil-raccoon.itch.io/pixel-skill-vfx-64-gravity) · [GIF asli](https://img.itch.zone/aW1hZ2UvNTM1MjI3NC8zMjE5MTUwMi5naWY=/original/ObpoPu.gif) · 512 × 512 px · 33 bingkai · 2500 ms

Cincin melintas di depan dan di belakang inti. Setelah orbit runtuh, bingkai 27 menahan ruang hampir kosong selama 150 ms. Kilatan berikutnya hanya 50 ms.

**Usulan untuk Arka** — Biarkan busur biru dan ungu saling menutup saat Arka berputar. Kecilkan keduanya menjelang kaki menapak. Kilatkan pusat di kontak dan lubangi lagi di pose berikutnya. Patokan kontak pada klip Arka adalah 1296 ms.

Jumlah piksel #09090F dan #08080E, termasuk puing berwarna sama. Ini indikator massa gelap di seluruh adegan.

| Bingkai | Awal (ms) | Durasi (ms) | Piksel gelap (px) | Fase | Perubahan yang terlihat |
|---:|---:|---:|---:|---|---|
| 1 | 0 | 150 | 0 | Titik | Satu titik terang kecil ditahan 150 ms. Ruang kosong memberi skala untuk pertumbuhan berikutnya. |
| 2 | 150 | 50 | 247 | Inti | Titik membentuk lubang gelap kecil dengan pinggir ungu tipis. |
| 3 | 200 | 100 | 2177 | Inti | Pusat hitam melebar. Terang tetap terkumpul di batas luar. |
| 4 | 300 | 100 | 8123 | Inti | Cakram membesar lagi dan titik kecil mulai muncul di sekitarnya. |
| 5 | 400 | 50 | 17795 | Inti | Siluet gelap mendominasi. Tepi atas lebih terang daripada sisi bawah. |
| 6 | 450 | 50 | 25815 | Inti | Diameter gelap mencapai 184 px. Ini ukuran terbesar sebelum orbit muncul. |
| 7 | 500 | 50 | 21250 | Inti | Inti menyusut sedikit menjadi 168 px. Ruang untuk lintasan di luar mulai terbuka. |
| 8 | 550 | 50 | 21091 | Orbit | Cincin miring muncul sekaligus. Ruas belakang hilang di balik inti, ruas depan melintas di bawahnya. |
| 9 | 600 | 50 | 17097 | Orbit | Bagian depan berwarna keemasan dan semakin tebal. Ruas belakang masih tipis. |
| 10 | 650 | 200 | 16905 | Orbit | Cincin menjadi putih dan ditahan 200 ms. Ini pose terlama dalam GIF. |
| 11 | 850 | 50 | 17865 | Orbit | Bagian depan kembali ke warna hangat. Potongan kecil mulai mendekat dari tepi. |
| 12 | 900 | 50 | 17865 | Orbit | Sorot putih bergeser menyusuri pita depan sementara ukuran inti tetap. |
| 13 | 950 | 100 | 18505 | Orbit | Puing gelap menonjol di sisi kiri. Lengkungan tetap miring saat puing mulai mengitari pusat. |
| 14 | 1050 | 50 | 18441 | Orbit | Puing bergeser ke sisi atas. Sorot depan memanjang menuju kanan. |
| 15 | 1100 | 100 | 18185 | Orbit | Ada celah gelap kecil di garis terang yang melintas di depan inti. |
| 16 | 1200 | 50 | 17609 | Orbit | Bagian terang terkumpul kembali di sisi kiri, dengan bayangan tebal di bawah lintasan. |
| 17 | 1250 | 50 | 17417 | Orbit | Kilau kecil muncul di atas cakram. Garis luar di kiri tetap terlihat lewat celah. |
| 18 | 1300 | 100 | 16905 | Orbit | Kilau atas menguat. Perbedaan panjang ruas depan dan belakang memperjelas kedalaman. |
| 19 | 1400 | 50 | 17097 | Orbit | Kilau bergeser sedikit sementara pita depan tetap utuh. |
| 20 | 1450 | 100 | 17097 | Orbit | Kilau meredup. Pusat gelap bertahan stabil sehingga gerakan kecil di tepi lebih terbaca. |
| 21 | 1550 | 50 | 17097 | Orbit | Sisa puing tampak jauh dari inti, dengan satu sorot pendek di pita depan. |
| 22 | 1600 | 50 | 17033 | Orbit | Pose orbit penuh terakhir. Terang masih terpusat pada garis melintang. |
| 23 | 1650 | 100 | 16870 | Runtuh | Pinggir cakram memutih. Cincin mulai menyempit dari kedua ujungnya. |
| 24 | 1750 | 50 | 15210 | Runtuh | Orbit memendek tajam dan garis tepi menyala. Pusat hitam masih cukup lebar. |
| 25 | 1800 | 50 | 901 | Runtuh | Inti mendadak menjadi simpul kecil. Jejak puing mengarah ke pusat. |
| 26 | 1850 | 50 | 0 | Runtuh | Simpul menyusut menjadi titik ungu gelap. Ruang sekeliling hampir kosong. |
| 27 | 1900 | 150 | 2175 | Tahan | Cincin hitam tipis mengelilingi titik ungu selama 150 ms sebelum ledakan. |
| 28 | 2050 | 50 | 0 | Hantam | Bintang putih padat muncul hanya 50 ms. Empat ujung menembus tepi bundar. |
| 29 | 2100 | 50 | 1344 | Pecah | Pusat putih langsung berlubang. Dinding luar yang tebal mendorong puing ke samping. |
| 30 | 2150 | 50 | 1408 | Pecah | Cincin membesar dan menipis. Dua pecahan besar terpisah makin jauh. |
| 31 | 2200 | 100 | 1408 | Pecah | Gelombang hampir memenuhi bidang. Pusat kembali kosong dan tepi mulai rapuh. |
| 32 | 2300 | 50 | 1408 | Sisa | Cincin terputus menjadi fragmen ungu yang berjauhan, menyisakan dua puing. |
| 33 | 2350 | 150 | 0 | Sisa | Hanya serpih, dua puing dan titik pusat yang tersisa selama 150 ms. |

## Sabit Fajar · Gilded Crescent

[Evil Raccoon! di itch.io](https://evil-raccoon.itch.io/pixel-skill-vfx-64-gold) · [GIF asli](https://img.itch.zone/aW1hZ2UvNTM4ODM5Ny8zMjQzNTUyMC5naWY=/original/p598FP.gif) · 512 × 512 px · 16 bingkai · 1050 ms

Cahaya mula-mula terlihat dari tepi. Sabit menebal saat berputar, kemudian retak di bagian lebar. Pecahannya masih mengikuti lengkung asal.

**Usulan untuk Arka** — Buka satu sabit dari ujung kaki yang naik. Taruh kilau singkat di sisi cekung ketika kena. Pertahankan jalur lengkung saat kepingannya lepas. Patokan kontak pada klip Arka adalah 540 ms.

Jumlah piksel #E8B830, #FFE066 dan #FFF8D0, termasuk kilau dan remah. Bayangan perunggu tidak dihitung.

| Bingkai | Awal (ms) | Durasi (ms) | Piksel emas terang (px) | Fase | Perubahan yang terlihat |
|---:|---:|---:|---:|---|---|
| 1 | 0 | 100 | 2774 | Kumpul | Percikan emas muncul di sisi luar. Tengah masih kosong. |
| 2 | 100 | 50 | 3469 | Kumpul | Garis pendek berlari ke tengah. Satu garis vertikal tipis menjadi poros. |
| 3 | 150 | 50 | 2265 | Tepi | Garis berubah menjadi bilah cahaya sempit dengan bintang di tengah. |
| 4 | 200 | 50 | 5167 | Buka | Garis melengkung ke kanan dan menebal. Cekungan kiri mulai terlihat. |
| 5 | 250 | 50 | 10612 | Buka | Sabit mencapai bentuk padat dengan perut perunggu dan pinggir kuning terang. |
| 6 | 300 | 100 | 9989 | Putar | Cekungan menghadap kiri atas. Jejak cokelat tertinggal di dalam saat sorot melewati sisi bawah. |
| 7 | 400 | 50 | 11469 | Putar | Cekungan berbalik ke kanan atas. Bagian kiri menebal dan bagian kanan memanjang ke ujung tipis. |
| 8 | 450 | 50 | 13938 | Putar | Sabit tegak membuka ke kanan. Bayangan emas tua tertinggal di kiri. |
| 9 | 500 | 50 | 14744 | Putar | Punggung sabit melintas di atas. Luas tiga warna emas terang mencapai puncak. |
| 10 | 550 | 50 | 12777 | Putar | Bentuk memutar lagi ke kanan, cekungan menghadap kiri bawah. Jejak tua berada di bawah punggung. |
| 11 | 600 | 50 | 10631 | Retak | Sabit kembali tegak. Bintang kecil muncul di cekungan dan garis retak memotong bagian tebal. |
| 12 | 650 | 50 | 13115 | Retak | Bintang membesar. Ruas atas dan bawah mulai terpisah dengan celah gelap yang jelas. |
| 13 | 700 | 100 | 11166 | Pecah | Pecahan menjauh sepanjang bekas kurva. Ruas paling lebar masih berada di sisi kanan. |
| 14 | 800 | 50 | 5397 | Pecah | Celah membesar. Kilau pusat mengecil dan potongan luar mulai berputar sendiri. |
| 15 | 850 | 100 | 1647 | Sisa | Potongan menyusut menjadi keping kecil. Bagian tengah hampir kosong. |
| 16 | 950 | 100 | 89 | Sisa | Beberapa titik terakhir masih menandai posisi serpihan besar pada bingkai sebelumnya. |

## Sanca Emas · Attack

[manyufan233 di itch.io](https://manyufan233.itch.io/animated-pixel-snake-monster) · [GIF asli](https://img.itch.zone/aW1hZ2UvMTUzODU5My84OTc1MTY1LmdpZg==/original/8g9cij.gif) · 320 × 320 px · 11 bingkai · 1100 ms

Batas kanan bertahan di 190 px selama lima pose. Dua pose terakhir mendorongnya ke 265 lalu 295 px. Mulut sudah menyempit saat jangkauan terjauh tercapai.

**Usulan untuk Arka** — Tarik kepala aura mendekati bahu selama ancang-ancang. Buka rahang saat kepalan melesat, lalu rapatkan saat mencapai sasaran. Rancang pemulihan sendiri karena GIF berakhir di posisi panjang. Patokan kontak pada klip Arka adalah 896 ms.

Batas kanan piksel tak transparan, dihitung dari kiri. Diagram memperlihatkan kotak tubuh, posisi tanda biru di kepala dan kotak mulut merah. Garis putus menunjukkan lintasan tanda biru.

| Bingkai | Awal (ms) | Durasi (ms) | Batas kanan tubuh (px) | Fase | Perubahan yang terlihat |
|---:|---:|---:|---:|---|---|
| 1 | 0 | 100 | 230 | Siap | Kepala menghadap kanan. Ekor memanjang ke kiri sebagai penyeimbang. |
| 2 | 100 | 100 | 230 | Siap | Kepala turun sedikit dan bergeser ke kiri. Ekor masih memegang lebar pose awal. |
| 3 | 200 | 100 | 230 | Siap | Kepala turun sekali lagi. Kurva bawah merapat sebelum tubuh ditarik ke belakang. |
| 4 | 300 | 100 | 200 | Tarik | Kepala bergerak tajam ke kiri atas. Ekor menggulung ke dalam dan tubuh memendek. |
| 5 | 400 | 100 | 190 | Tarik | Kepala mencapai posisi tertinggi. Tubuh menjadi paling sempit, hanya 125 px. |
| 6 | 500 | 100 | 190 | Tahan | Kepala turun sedikit ke belakang. Bentuk leher dan badan menyerupai huruf S yang rapat. |
| 7 | 600 | 100 | 190 | Tahan | Mata turun beberapa piksel. Mulut tetap kecil dan tubuh bawah hampir diam. |
| 8 | 700 | 100 | 190 | Tahan | Mata sedikit melebar. Siluet luar tetap tertahan sehingga mata mudah diikuti. |
| 9 | 800 | 100 | 190 | Tahan | Pose rapat terakhir. Batas kanan tetap pada 190 px selama lima bingkai berturut-turut. |
| 10 | 900 | 100 | 265 | Patuk | Kepala meloncat ke kanan dan mulut membuka lebar. Batas kanan melaju 75 px dalam satu pergantian. |
| 11 | 1000 | 100 | 295 | Patuk | Tubuh memanjang lagi 30 px ke kanan dan rahang menyempit. GIF berhenti di ujung sergapan. |

## Batas penerapan

Gunakan perubahan kontur dan perbandingan durasi sebagai acuan. Pertahankan pose dan waktu kontak asli Arka. Kelima contoh tidak memuat seluruh rangkaian gerak Arka. Pratinjau sumber dan diagram disediakan untuk analisis. Tidak ada aset GIF yang dipasang ke dalam game.
