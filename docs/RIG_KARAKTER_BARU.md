# Panduan Gambar Karakter Baru untuk Rig

Panduan ini supaya gambar karakter baru (NPC, musuh, dan lain-lain) bisa langsung **dipotong** dan dipasang ke rig
base model. Karakter jadi langsung bisa memakai semua animasi yang ada (diam, jalan, lari, kena pukul, ambil
barang, dan seterusnya) tanpa dibuatkan animasi baru.

Contoh tata letak: `docs/rig_template_8arah.png`. Kedelapan kotaknya berisi tokoh utama sebagai acuan
ukuran dan pose (kotak 6–8 = cermin kotak 2–4). Garis berwarnanya hanya panduan dan **tidak boleh ikut** di gambar hasil.

---

## 1. Tata letak lembar

| Aturan | Nilai |
|---|---|
| Ukuran gambar | **1024 × 576 px** (boleh sedikit beda, asal tetap 2 baris × 4 kolom yang rapi) |
| Latar | **Hijau polos `#00FF00`**: tanpa gradasi, bayangan, tanah, atau tulisan |
| Susunan | 2 baris × 4 kolom, **1 karakter per kotak**, berdiri di tengah kotak |
| Format | **PNG**. JPG boleh, tapi tepinya jadi kotor (piksel hijau tercampur) |

Urutan arah:

| Kotak | Baris 1 | | Kotak | Baris 2 |
|---|---|---|---|---|
| 1 | Depan (menghadap kamera) | | 5 | **Belakang** (punggung) |
| 2 | Serong depan **kiri** | | 6 | Serong depan kanan *(tidak dipakai)* |
| 3 | Samping **kiri** (wajah ke kiri layar) | | 7 | Samping kanan *(tidak dipakai)* |
| 4 | Serong belakang **kiri** | | 8 | Serong belakang kanan *(tidak dipakai)* |

Rig hanya memakai kotak **1–5**. Arah kanan didapat dengan mencerminkan arah kiri. Kotak 6–8 boleh tetap
digambar sebagai pembanding, tapi **arah kiri dan kanan jangan tertukar**. Pada gambar gadis bermantel
merah, kotak 3 justru menghadap kanan, jadi harus dibetulkan manual.

## 2. Ukuran piksel

- Gaya **pixel art** dengan **1 piksel karakter = 4 px gambar** (boleh 4–5 px, tapi sama di semua kotak).
  Jangan ada anti-aliasing atau tepi lembut.
- Tinggi karakter **42–54 piksel karakter** (sekitar 170–220 px di gambar). Tokoh utama 42.
- **Semua kotak sama tinggi dan sama skala.** Telapak kaki di semua kotak tepat di garis tanah yang sama.
- Garis tepi gelap 1 piksel di sekeliling karakter (seperti tokoh utama).

## 3. Pose: paling penting untuk dipotong

Pose berdiri netral, sama di semua arah:

1. **Kedua kaki menapak rata di tanah**, lurus, sedikit terbuka, dan **ada celah minimal 1 piksel di antara kaki**.
   Jangan pose melangkah atau satu kaki terangkat. Kaki yang terangkat akan terus terlihat melangkah walaupun
   karakternya sedang diam.
2. **Lengan menggantung lurus di samping badan** dengan **celah ±1 piksel** antara lengan dan badan (tampak depan,
   belakang, dan serong). Tangan terlihat jelas di ujung lengan, kira-kira **setinggi pinggul**.
3. **Panjang ruas mengikuti tokoh utama** (lihat garis di template):
   - pinggul (pangkal kaki) **±11 piksel** di atas tanah;
   - bahu **±22 piksel** di atas tanah;
   - siku kira-kira di tengah antara bahu dan tangan.
4. **Kepala jelas terpisah dari badan** oleh dagu atau leher.
5. **Tampak samping:** cukup satu lengan dan satu kaki yang terlihat, menempel rapi di sisi badan. Lengan dan
   kaki belakang dibuat otomatis dari salinan yang digelapkan.

## 4. Proporsi: mana yang bebas, mana yang terkunci

Animasi menyimpan posisi badan, bahu, dan pinggul dalam angka piksel tetap. Karena itu ada beberapa ukuran
yang harus sama dengan tokoh utama, sedangkan sisanya bebas.

| Bagian | Status | Keterangan |
|---|---|---|
| Ukuran & bentuk kepala/wajah | **Bebas** | Kepala besar (chibi), sanggul, topi tinggi: posisi kepala diukur otomatis. Batasnya ±30 px tinggi kepala. |
| Lebar badan (kurus/gemuk) | **Bebas** | Posisi bahu dan pinggul kiri-kanan diukur dari gambar. |
| Tebal lengan/kaki, besar tangan/sepatu | **Bebas** | Tangan besar justru lebih terbaca. |
| Letak siku & panjang lengan bawah | **Bebas** | Diatur per arah di `config.json`. Lengan sangat panjang bisa menyentuh tanah saat jongkok. |
| Tinggi pinggul (panjang kaki) | **Terkunci ±11 px** | Kaki lebih pendek akan melayang, kaki lebih panjang akan tenggelam saat jalan/lari. |
| Tinggi bahu | **Terkunci ±22 px** | Kalau beda, lengan menempel di tempat yang salah (leher atau perut). |
| Jumlah anggota badan | **2 lengan + 2 kaki** | Hewan, monster berkaki empat, atau makhluk tanpa kaki butuh rig lain. |

Karakter yang **sengaja tidak proporsional** (kepala raksasa, badan gemuk, tangan besar) aman selama tinggi
pinggul dan bahunya sama. Karakter yang **lebih pendek atau lebih tinggi secara keseluruhan** (anak kecil
pendek, raksasa, kurcaci) belum bisa memakai template ini apa adanya, kecuali rig dibuat mengikuti tinggi
pinggul dan bahu per karakter (lihat catatan teknis di bawah).

> Catatan teknis: supaya tinggi pinggul/bahu bisa berbeda per karakter, jalur animasi `Torso/Arm*|Leg*:position`
> harus diubah jadi selisih terhadap posisi dasar (mis. properti `pose_offset` di `RigLimb`), dan posisi dasar
> diambil dari `rig.json` per karakter. Animasinya tetap satu set.

## 5. Pakaian dan aksesori

- **Boleh:** rambut sanggul atau kuncir, pita, topi, mantel atau rok **asal ujungnya di atas lutut**, sehingga
  kaki terlihat minimal ±8 piksel.
- **Hindari** (susah dipotong dan rusak saat bergerak):
  - jubah, rok, atau mantel sampai mata kaki: kaki jadi tidak terlihat;
  - jubah atau syal panjang yang menutupi lengan;
  - rambut panjang yang jatuh menutupi bahu atau lengan;
  - tas, senjata, atau barang di tangan. Barang dipasang terpisah nanti;
  - bayangan di bawah kaki, efek cahaya, atau tulisan;
  - **warna hijau neon/lime cerah (`#00FF00` atau mirip)** pada baju, rambut, mata, atau aksesori karena akan ikut terpotong bersama latar hijau (hijau tua/olive gelap masih aman).
- Detail kecil (kancing, noda, tambalan) tidak masalah karena tetap ikut terpotong apa adanya.

## 6. Prompt siap salin untuk AI gambar

Ganti bagian `[...]` lalu lampirkan `docs/rig_template_8arah.png` sebagai contoh tata letak:

```
Pixel art character turnaround sheet, 8 directions, 2 rows x 4 columns on a 1024x576 canvas,
flat pure green #00FF00 background, no shadow, no ground, no text, no guide lines.
Row 1: front view, front-left 3/4 view (looking toward the LEFT edge of the image), left side view (looking toward the LEFT edge of the image), back-left 3/4 view (looking toward the LEFT edge of the image).
Row 2: back view, front-right 3/4 view (looking toward the RIGHT edge), right side view (looking toward the RIGHT edge), back-right 3/4 view (looking toward the RIGHT edge).
Same character in every cell: [deskripsi karakter, mis. "a young girl with a brown hair bun tied with a
red ribbon, red buttoned coat ending above the knees, dark leggings, brown boots"].
Chunky top-down RPG pixel art, crisp pixels, each art pixel = 4x4 screen pixels, no anti-aliasing,
1-pixel dark outline, character about 44 pixels tall (about 180 px on the canvas), same scale and same
ground line in every cell.
Neutral standing pose: both feet flat on the ground, legs straight with a small gap between them,
arms hanging straight down beside the body with a small gap between arms and torso, hands visible at hip
height. No walking pose, no raised foot, no items in hands, nothing covering the arms or legs.
Strict pixel art rules: one consistent pixel size everywhere, no mixels (no smaller or half pixels),
no anti-aliasing, no blur, no dithering, no gradients; flat colors with at most 3 shades per material
(light, base, shadow); light comes from the top-left; a clean 1-pixel dark outline around the whole
silhouette with no gaps and no double lines; limited palette of about 16-24 colors.
Match the style and proportions of the attached reference character.
```

Kalau hasilnya belum sesuai, cukup minta ulang dengan menyebut aturan yang dilanggar, misalnya:
*"feet must be flat on the ground"* atau *"left side view must face left"*.

## 7. Supaya konsisten, tanpa mixel, dan garis tepinya rapi

**Yang perlu dijaga saat generate:**

1. **Satu karakter = satu lembar.** Kedelapan arah harus lahir dalam satu gambar yang sama, jangan digabung
   dari beberapa gambar. Kalau digabung, ukuran, warna, dan proporsinya hampir pasti meleset.
2. **Selalu lampirkan dua gambar:** `docs/rig_template_8arah.png` (tata letak & ukuran) dan satu karakter
   yang sudah ada di game (gaya). Minta *"match the pixel size, outline and shading style of the reference"*.
3. **Simpan sebagai PNG, bukan JPG.** Kompresi JPG menambah ratusan warna noda (gambar gadis merah tadi ±870
   warna, padahal aslinya ±25).
4. **Jangan diperbesar atau diperkecil** sebelum dikirim. Kirim apa adanya dari AI gambar.
5. **Kalau hasilnya buram atau berpiksel tidak rata, generate ulang**, jangan diperbaiki dengan filter.
6. Tambahkan kalimat ini ke prompt di bagian 6:

```
Strict pixel art rules: one consistent pixel size everywhere, no mixels (no smaller or half pixels),
no anti-aliasing, no blur, no dithering, no gradients; flat colors with at most 3 shades per material
(light, base, shadow); light comes from the top-left; a clean 1-pixel dark outline around the whole
silhouette with no gaps and no double lines; limited palette of about 16-24 colors.
```

**Yang dirapikan otomatis oleh alat potong** (`tools/rig/cut_character.py`), jadi tidak perlu diedit manual:
- grid piksel dicari otomatis, dan tiap piksel diambil dari tengahnya, jadi tepi lembut dan anti-aliasing hilang;
- `"tidy": 45` di `config.json`: warna yang hampir sama digabung (noda JPEG dan gradasi halus hilang, warna
  kecil seperti mata tetap ada), mixel atau bintik tunggal diratakan, dan piksel yatim dibuang;
- **garis tepi luar dibuang lalu digambar ulang oleh shader rig:** 1 piksel dengan warna seragam di semua
  karakter dan semua pose. Jadi garis tepi luar dari AI tidak perlu sempurna. Yang penting siluetnya rapi
  dan bagian dalamnya (wajah, kancing, lipatan) jelas.

Yang **tidak bisa** dirapikan otomatis, sehingga tetap harus benar dari AI gambar:
- pose (kaki terangkat, lengan menempel ke badan);
- arah yang tertukar;
- ukuran yang beda antar kotak;
- detail wajah yang rusak.

## 8. Daftar cek sebelum dikirim

- [ ] Latar hijau polos, tanpa bayangan atau tulisan
- [ ] Kotak 1–5 sesuai urutan, dan kotak 3 menghadap **kiri**
- [ ] Semua kotak sama tinggi, telapak kaki di garis yang sama
- [ ] Kaki menapak rata, tidak ada kaki terangkat
- [ ] Lengan menggantung dengan celah dari badan, dan tangan terlihat
- [ ] Ujung baju di atas lutut, tidak ada yang menutupi lengan
- [ ] Piksel tajam (bukan buram), garis tepi gelap 1 piksel
- [ ] Disimpan sebagai PNG, tidak diperbesar atau diperkecil

## 9. Setelah gambar jadi (bagian teknis, dikerjakan AI/developer)

1. Simpan gambar ke `tools/rig/chars/<nama>/ref.png`.
2. Buat `tools/rig/chars/<nama>/config.json`. Contohnya ada di `tools/rig/chars/girl_red/config.json`.
   Kotak sprite per arah untuk tata letak standar di atas:
   `S` = `[0,256,0,288]`, `SW` = `[256,512,0,288]`, `W` = `[512,768,0,288]`, `NW` = `[768,1024,0,288]`,
   `N` = `[0,256,288,576]`. Setelah itu tentukan batas potong kepala, lengan, kaki, dan baris siku dari grid
   piksel aslinya.
3. Jalankan `python3 tools/rig/cut_character.py <nama> && python3 tools/rig/bake_rig_parts.py --char <nama>`.
4. Pasang di rig dengan `skin = "<nama>"` dan `controlled = false` (NPC). Tambahkan `weapon = "sword"` bila karakter/NPC tersebut memakai kombo pedang & VFX tebasan.
5. Cek di macOS dengan:
   `RIG_SKIN=<nama> RIG_OUT=/tmp/gt/x /Applications/Godot.app/Contents/MacOS/Godot --path godot --rendering-driver opengl3 --script res://tests/_probe_rig_anim.gd`
   *(atau awali dengan `xvfb-run -s "-screen 0 1280x720x24"` di Linux)*, bandingkan pose diam dengan gambar aslinya, lalu periksa jalan, lari, kena pukul, dan ambil barang.
