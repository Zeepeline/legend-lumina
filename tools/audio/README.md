# Desir pantai

`bake_desir_pantai.gd` membangun `godot/assets/audio/ambience/desir_pantai.wav`: noise tersaring dengan debur dan surut 4,5 detik, loop 9 detik, mono 22.050 Hz, PCM 16 bit. Sumber memakai RNG lokal berseed tetap. Sambungan diberi crossfade 50 ms. Jalankan secara headless dengan `--script` bila perlu membuat ulang; metadata impor WAV mempertahankan loop maju (`edit/loop_mode=2`).

`systems/world/coastal_shore.gd` memutar stream melalui bus Ambience. Volume mengikuti jarak pemain ke garis pantai berpasir: penuh pada jarak ≤48 px, memudar sampai 320 px. Headless Dummy tidak memanggil play. Audio sudah dibangun sebagai berkas sehingga tidak perlu menyintesis sampel saat pemain memasuki pesisir.

Verifikasi 11 Desember 2026: durasi impor 9 detik dan loop maju lulus; puncak sumber 0,3965 dan RMS 0,0818 (tidak clipping), beda sampel sambungan 0,00562. Fade dekat/jauh dan tidak adanya playback Dummy diperiksa melalui inspektor sementara headless. Kualitas dengar pada speaker perangkat belum diperiksa.
