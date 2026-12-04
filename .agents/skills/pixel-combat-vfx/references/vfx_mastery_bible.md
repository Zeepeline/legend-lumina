# Pixel-Art VFX Mastery Bible (Multi-Source Reference)

Dokumen referensi permanen untuk skill `pixel-combat-vfx`. Disintesis dari bedah langsung tutorial visual **Saint11** (`Wind.gif`, `Fire.gif`, `Explosion.gif`, `Water.gif`, `Impact.gif`), **SLYNYRD Pixelblog**, dan prinsip **Real-Time 2D Pixel VFX**.

---

## 1. Pilar Universal Real-Time 2D Pixel VFX

1. **Timing (Detak Jantung VFX):**
   - **Anticipation (1–3 frame):** piksel memadat/menarik ke dalam atau berkedip singkat sebelum ledakan/serangan.
   - **Climax / Impact Hold:** frame terbesar & paling terang ditahan sedikit lebih lama (1–2 frame ekstra) agar otak pemain menangkap dampaknya.
   - **Cut Out In-Betweens:** hilangkan frame antara *anticipation* dan *impact* agar gerakan terasa meledak/cepat, lalu ganti celahnya dengan *motion blur / smear*.
   - **Non-Linear Spacing:** akselerasi sangat cepat saat keluar (jarak lebar), melambat saat partikel kehilangan momentum (*ease-out*).
2. **Shape Language (Bahasa Bentuk):**
   - **Tajam / Bergerigi (Segitiga, Zig-zag, Spikes):** damage, kecepatan, petir, kritikal, tebasan.
   - **Bulat / Menggembung (Bubbles, Puffs):** asap, ledakan api bervolume, penyembuhan, perisai, air.
   - **Kurva S & Busur (S-Curves, Arcs):** aliran api, angin, ayunan pedang, sihir.
3. **Dissipation (Cara Energi Padam):**
   - **Dilarang *alpha fade* polos** yang membuat piksel kabur.
   - Gunakan **erosi/pecah tepi (*pixel scattering*)**: tepi luar terpecah menjadi serpihan kecil yang melayang lalu menyusut ke `1 px`.
   - **Burn-Down Palette (Color Stepping):** warna turun menuju nada lebih gelap/dingin saat energi habis (mis. Putih → Kuning → Oranye → Merah Tua → Abu-abu Arang).

---

## 2. Resep per Elemen (Hasil Bedah Visual Saint11)

### A. Impact & Pukulan (`Impact.gif`)
- **Anatomi 5 Tahap:** `Idle` → `Anticipation` → `Motion (Smear)` → `Overshoot` → `Rest`.
- **Exaggeration:** gabungkan *motion blur/smear*, partikel asap, *shrapnel/debris* yang terpengaruh gravitasi, pantulan target (*bounce*), dan *camera shake*.
- **Freeze Time (Hitstop):** jeda 1 frame tepat saat/sebelum benturan — jangan terlalu lama, khusus untuk benturan berat/kritikal.

### B. Explosion / Ledakan (`Explosion.gif`)
Animasikan dalam **4 layer terpisah** dengan urutan waktu berbeda:
1. **Contrast Flash (Frame 1):** lingkaran gelap/kontras singkat *sebelum* putih agar frame berikutnya terasa jauh lebih silau.
2. **White Flash (Frame 2):** siluet putih murni + garis cahaya/shrapnel tipis.
3. **Sharp Blast (Frame 3):** bentuk bintang/ledakan bersudut **tajam** (hindari *noise* acak).
4. **Fire & Smoke Bubbles (Frame 4+):** api ledakan berbentuk **gelembung-gelembung (*bubbles*)** dengan pusat paling terang & panas; **api padam cepat**, sedangkan **asap gelap pudar pelan** sambil terpecah ke luar.

### C. Fire / Api (`Fire.gif`)
- **Bentuk Dasar:** fokus pada **aliran (*flow*)** memakai **kurva S / gelombang (*wavy S-shapes*)**.
- **Struktur 2 Bagian:** **Base** (berubah bentuk tapi volume tetap, warna paling terang di bawah) + **Particles** (lidah api kecil yang terlepas dari base dan meruncing tajam di ujung atas sebelum padam).
- **Kecepatan & Loop:** kecepatan api paling tinggi di bagian tengah; untuk loop mulus, mulai gelombang baru setiap 2–3 frame, dan di frame terakhir lanjutkan seolah frame pertama adalah frame berikutnya.
- **Ember & Sparks:** bara berkedip (*flicker*) dengan gerakan kecil; percikan melesat cepat.

### D. Wind / Angin (`Wind.gif`)
- **Tornado / Pusaran Besar:** tumpukan cakram berputar (*spinning disks*) yang selalu berputar ke arah yang sama, bentuk luar zig-zag, debu keluar dari bawah.
- **Aura Angin Melingkar Karakter (*Rising Spiral*):**
  - **Windup (Frame 0–1):** karakter merunduk, **belum ada VFX**.
  - **Burst (Frame 2–3):** sabit lebar **bergerigi di sisi dalam (*jagged inner edge*)** meledak dari bawah kaki ke samping.
  - **Rising Spiral (Frame 4–5):** pita menipis tajam dan naik melingkar ke atas kepala + pusaran kecil kedua di bawah kaki.
  - **2 Warna Kedalaman:** belakang badan = abu-biru gelap (`#5A6988`), depan badan = abu-biru terang (`#C8D8E6`) + inti putih (`#FFFFFF`).
  - **Breakup (Frame 6–8):** pecah jadi 3–4 serpihan melengkung lalu hilang.

### E. Water / Air (`Water.gif`)
- **2 Layer Permukaan:** layer bawah bergeser konstan ke samping; layer atas berupa lingkaran/riak yang berubah ukuran maksimal `1 px` per frame (hindari loncatan besar).
- **Riak & Busa:** animasikan riak kecil sebagai satu kesatuan (jangan dipecah); busa di kaki air terjun dianimasikan seperti partikel asap; gelembung bawah air naik sambil bergoyang acak horizontal.
