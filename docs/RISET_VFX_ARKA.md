# Riset VFX tempur dan HUD Arka V3.5

**Prioritas pertama adalah memastikan pemain bisa melihat siapa yang terkena jurus dan kapan.** Pertahankan tata letak HUD yang sudah dipilih. Sisakan kontras paling tinggi untuk peristiwa penting di arena.

[Buka studi interaktif tiga pamungkas](../eksperimen/Studi_VFX_Arka.html) · [Buka konsep HUD sebelumnya](../eksperimen/Pratinjau_HUD_Gaya.html)

## Temuan di proyek

- [Konsep HUD HTML](../eksperimen/Pratinjau_HUD_Gaya.html) memanggil `spawnHit` untuk semua musuh setiap kali pamungkas punya radius. Serangan terarah selalu memilih musuh pertama. Angka hit mengikuti nomor tahap kombo. Ini bisa memberi kesan bahwa setiap serangan pasti mengenai sasaran.
- [Game utama](../godot/systems/player/player.gd) memakai lingkaran dengan pusat 10 px di atas kaki. [Musuh standar](../godot/systems/enemies/enemy_base.tscn) juga memakai pusat 10 px di atas kaki dan radius 12 px. Untuk pasangan ini selisih vertikal kedua pusat sama dengan selisih posisi kaki. Musuh yang lebih besar atau berbeda bentuk perlu diperiksa dengan bentuk tabrakannya sendiri.
- [Status serangan](../godot/systems/player/states/player_attack.gd) menahan pusat AoE di lokasi benturan. [Hitbox](../godot/systems/combat/hitbox.gd) mencatat sasaran yang sudah terkena. Saat menampilkan dampak pada musuh, gunakan konfirmasi dari [penerima damage](../godot/systems/enemies/enemy_base.gd). Nomor tap tetap berguna sebagai penanda tahap.
- [Cincin arena](../godot/systems/combat/slash_vfx.gd) berkembang dari 22% sampai 102% radius dalam 280 ms dengan tinggi 70% lebar. [Pratinjau Godot](../godot/ui/combo_move_preview.gd) menggambar elips setinggi 62% lebar selama 340 ms. Elips memberi kesan perspektif pada debu. Sebagai penanda jangkauan, elips itu mengecilkan jarak yang terbaca di atas dan bawah Arka.
- [Mesin kombo](../godot/systems/combat/mesin_kombo.gd) menutup benturan setelah tiga bingkai klip. Misalnya, Mata Topan mulai mengenai sasaran pada 800 ms dan aktif sekitar 96 ms dalam waktu animasi. Menunggu cincin membesar sampai 280 ms untuk menunjukkan batas dapat menyesatkan.

## Referensi dan keputusan artistik

| Referensi | Penerapan untuk Lumina |
| --- | --- |
| [Riot Games — Clarity in League](https://www.leagueoflegends.com/en-us/news/dev/clarity-in-league/) | Selaraskan siluet efek dengan area yang bisa mengenai sasaran. Buat pamungkas lebih mudah dikenali daripada serangan biasa, bahkan dalam tampilan tanpa warna. |
| [SLYNYRD — Top Down Character Attack Animation](https://www.slynyrd.com/blog/2025/5/23/pixelblog-56-top-down-character-attack-animation) | Tampilkan jejak saat anggota badan melintas paling cepat. Biarkan pose akhir terbaca bersih. Bandingkan arah samping dengan arah serong karena panjang jejak di layar berubah. |
| [Mariel Cartwright — Animation Bootcamp, GDC, hlm. 23](https://media.gdcvault.com/GDC2014/Presentations/Cartwright_Muriel_Animation_Bootcamp_Fluid.pdf#page=23) | Manfaatkan jeda sesaat ketika serangan mengenai sasaran. Game sudah memanggil HitStop pada musuh. Periksa sinkronisasi sebelum menambah jeda atau getar. |
| [Game Developer — Designing HUDs for peripheral vision](https://www.gamedeveloper.com/design/perceiving-without-looking-designing-huds-for-peripheral-vision) | Pakai satu perubahan bentuk dan terang yang mudah terbaca di tepi layar. Hindari beberapa medali berdenyut bersamaan saat fokus ada di arena. |

## Tiga gerak khas untuk diuji

Waktu dihitung dari awal klip pamungkas, tanpa jeda benturan, berdasarkan [kombo.json](../godot/core/kombo.json). Bentuk di bawah adalah usulan desain.

| Jurus | Mulai kena | Radius | Bentuk utama |
| --- | ---: | ---: | --- |
| Mata Topan | 800 ms | 34 px | Empat alur angin pendek menyusul arah putaran kaki. Sisakan ruang kosong di tengah pusaran. |
| Gerhana Kembar | 1.296 ms | 40 px | Dua pasang busur biru dan ungu bergerak berlawanan arah. Pertemuan busur menandai hentakan. |
| Komet Senja | 990 ms | 37 px | Garis jatuh mengikuti kedua kaki. Saat menapak, pecahan menyebar radial lalu turun ke tanah. |

## Cara membaca studi

Kedua sisi menggunakan atlas, jam animasi, serta penempatan sasaran yang sama. Sisi kiri menyederhanakan perilaku konsep HTML sebelumnya. Sisi kanan memperlihatkan usulan. Nyalakan **Lihat batas tabrakan** untuk memeriksa bentuk fisik. Garis putus-putus berada di pusat benturan. Efek lantai diproyeksikan ke posisi kaki.

Tiga sasaran diam memiliki jarak sekitar 30, 50 dan 68 px. Dalam contoh ini dua lingkaran bersentuhan ketika jarak pusat tidak melebihi jumlah radius. Jamur pada 50 px ikut terkena Gerhana Kembar (40 + 12 = 52 px) dan luput dari Komet Senja (37 + 12 = 49 px) maupun Mata Topan (34 + 12 = 46 px). Ini simulasi geometri dengan satu arah hadap. Angka nyawa, gerak mundur dan kilatan hanya ilustrasi. Pengujian fisika langsung di Godot belum dilakukan.

## Urutan pengerjaan yang disarankan

1. Sinkronkan area, sasaran, dan konfirmasi hit. Pertahankan jejak ayunan saat serangan meleset. Hanya munculkan kilatan tubuh, pengurangan nyawa dan percikan kontak setelah damage diterima.
2. Coba penanda batas tipis 140 ms menjelang benturan dan kilatan lokal 64 ms saat kena. Angka ini titik awal eksperimen. Pertahankan penanda di titik benturan meskipun Arka sudah bergerak.
3. Pisahkan tiga indikator di HUD. Berlian menandai tap, medali menyala sekali ketika pamungkas benar-benar bisa dipakai, penghitung hit bertambah saat sasaran terkena. Bandingkan keterbacaan dengan efek dimatikan dan saat beberapa musuh bertumpuk.
4. Periksa satu jurus dahulu di delapan arah, latar rumput terang dan gua gelap, pada resolusi dasar 480 × 270. Pastikan serangan yang meleset tidak memberi konfirmasi palsu dan setiap musuh hanya bereaksi sekali per benturan.
