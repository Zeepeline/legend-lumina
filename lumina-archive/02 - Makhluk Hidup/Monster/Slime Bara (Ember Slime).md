---
cssclasses:
  - "lumina-wide"
kategori: "Monster Liar"
id: "ember_slime"
elemen: "Api"
wilayah: "Gua Batu"
kelangkaan: 3
ukuran_sel: "24x24"
total_frame: 47
---

# Slime Bara (Ember Slime)

> [!entity-card] ★★★ · Monster Elemen Api (`res://data/enemies/ember_slime.tres`)
> ![[ember_slime_idle.gif]]
> _Gumpalan lendir magma hidup yang memercikkan bara panas saat terusik. Inti apinya menyala makin terang ketika bersiap menerjang atau menyemburkan bola bara._
>
> **Habitat Utama:** [[Gua Batu]] · **Tetesan Material:** [[Jeli Kenyal]], [[Gel Bara]], & [[Inti Bara]] · **Kelemahan:** [[Nova Es]]
> **Statistik Tempur:** `HP 68` · `ATK 17` · `DEF 4` · `32 EXP` · **Atlas:** `144×264 px` (`6×11` sel @ `24×24 px`, `0` `#000000`)

> [!archive-grid] Pratinjau Animasi Hidup 11 Baris (`24×24 px` @ 4× Nearest)
> - ![[ember_slime_idle.gif]]
>   **Idle (Diam Menyala)**
>   `Baris 0` · `4 frame` (`130 ms`)
> - ![[ember_slime_hop.gif]]
>   **Hop - Move (Lompat)**
>   `Baris 1` · `4 frame` (`110 ms`)
> - ![[ember_slime_turn.gif]]
>   **Turn (Berbalik)**
>   `Baris 2` · `2 frame` (`140 ms`)
> - ![[ember_slime_hurt.gif]]
>   **Hurt (Terpukul)**
>   `Baris 3` · `2 frame` (`120 ms`)
> - ![[ember_slime_charge.gif]]
>   **Enraged - Charge (Bara Membara)**
>   `Baris 4` · `4 frame` (`100 ms`)
> - ![[ember_slime_tackle.gif]]
>   **Tackle - Jump Attack (Terjang)**
>   `Baris 5` · `6 frame` (`95 ms`)
> - ![[ember_slime_shoot.gif]]
>   **Shoot (Tembak Bola Api)**
>   `Baris 6` · `5 frame` (`105 ms`)
> - ![[ember_slime_burst.gif]]
>   **Burst - AoE (Ledakan Bara)**
>   `Baris 7` · `6 frame` (`100 ms`)
> - ![[ember_slime_death.gif]]
>   **Death (Padam & Meleleh)**
>   `Baris 8` · `5 frame` (`130 ms`)
> - ![[ember_slime_orb.gif]]
>   **Projectile - Fire Orb**
>   `Baris 9` · `4 frame` (`95 ms`)
> - ![[ember_slime_fx.gif]]
>   **Effects (Debu & Cincin Api)**
>   `Baris 10` · `5 frame` (`100 ms`)

## Ikon Tetesan *Drop* & Hasil Olahan Slime Bara

> [!archive-grid] 3 Tingkat Drop + Produk Alkimia & Kuliner (`14×14 px` @ 4× Nearest)
> - ![[item_jelly.png]]
>   **[[Jeli Kenyal]]**
>   `Common Drop (42%)` · Bahan Dasar Ramuan
> - ![[item_ember_gel.png]]
>   **[[Gel Bara]]**
>   `Uncommon Drop (28%)` · Bahan Minyak Api, Kaldu, & Rune Hangat
> - ![[item_ember_core.png]]
>   **[[Inti Bara]]**
>   `Rare Drop (8%)` · Bahan Rune Bara & Lampu Toples
> - ![[item_fire_blade_oil.png]]
>   **[[Minyak Bilah Api]]**
>   `Hasil Alkimia` · +3 ATK, Tebasan *Burn* 60 dtk, & Cairkan Beku
> - ![[meal_ember_spice_broth.png]]
>   **[[Kaldu Bara Puncak]]**
>   `Hasil Kuliner` · +70 HP, Kebal Beku, & Pancing 135%

## Kontribusi ke Sistem Game (Anti "Samsak EXP")

Mengacu pada [[01 - Master Mob Design Checklist|Master Mob Design Checklist]], **Slime Bara** dirancang menyambung langsung ke **6 sistem gameplay**:
1. **Penerangan & Ekologi Gua Gelap (`PointLight2D`):** Memancarkan cahaya hangat alami di lorong gelap [[Gua Batu]], membantu navigasi pemain tanpa obor sekaligus menandai keberadaan urat [[Bijih Besi]].
2. **Tempa & Ukiran Rune (`CraftLogic` / `ForgeRuneDatabase`):** Menjatuhkan [[Jeli Kenyal]] hangat & serpihan terak untuk racikan ramuan serta bahan tempa pesanan [[Pak Besi (PakBesi)|Pak Besi]] dan [[Pandai Besi Kota (PandaiBesiKota)|Pandai Besi Kota]].
3. **Teka-Teki Elemen & Cuaca (`SkillDatabase` / `WeatherOverlay`):** Kebal/menyerap [[Bola Api]], tetapi api intinya **langsung padam & terkena bonus kerusakan +stun singkat** bila dihantam [[Nova Es]] atau digiring ke genangan air gua!
4. **Misi Warga & Komisi Serikat:** Penambang di [[Kota Bawah]] dan [[Pak Besi (PakBesi)|Pak Besi]] membutuhkan inti panasnya untuk menyalakan tungku tempa bersuhu tinggi, namun kewalahan saat kawanan Slime Bara menempel dan melelehkan rel tambang.
5. **Kuliner Penghangat (`CookingDatabase`):** Lendir hangatnya menjadi katalis perapian untuk memasak bekal tahan beku sebelum mendaki [[Puncak Beku]].
6. **Arketipe Animasi Reusable (`7. Progression & Reusability`):** Kerangka 11 baris `24×24 px` ini dapat langsung dipakai ulang untuk varian bioma **Frost Slime** di [[Puncak Beku]] dan **Venom Slime** di [[Rawa Senja]].

## Penerapan Mob Design Checklist pada Slime Bara

### 1. Identitas & Lore
- [x] **Nama & spesies:** Slime Bara (*Ember Slime* — keluarga *Elemental Ooze*).
- [x] **Asal-usul:** Endapan getah mineral yang menyerap residu panas perut bumi & serpihan [[Pecahan Kristal]] di bawah akar benua.
- [x] **Alasan tinggal di region:** Menyukai celah batu bersuhu hangat & kaya urat [[Bijih Besi]] di dalam [[Gua Batu]].
- [x] **Hubungan dengan penduduk:** Dicari [[Pak Besi (PakBesi)|Pak Besi]] & [[Pandai Besi Kota (PandaiBesiKota)|Pandai Besi Kota]] sebagai bahan bakar tungku, tapi ditakuti penambang karena merusak perkakas kayu.
- [x] **Hubungan dengan monster lain:** Hidup berdampingan secara simbiotik dengan [[Golem]] (memakan kerak bijih di tubuh Golem).
- [ ] **Peran side quest:** Komisi pengumpulan bara tungku untuk pandai besi & pembersihan jalur tambang.

### 2. Habitat & Ekosistem
- [x] **Region & habitat alami:** Lorong dalam [[Gua Batu]] (dekat urat bijih dan retakan hangat, menjauhi tetesan air).
- [x] **Waktu aktif:** Sepanjang hari di dalam gua; di mulut gua hanya keluar saat malam dingin.
- [x] **Kondisi cuaca:** Tidak muncul di area luar saat hujan deras (bara melemah terkena air).
- [x] **Kelompok:** Berkelompok kecil (2–3 ekor) mengelilingi bongkahan batu hangat.
- [x] **Perilaku lingkungan:** Menerangi radius kecil lantai gua dan sesekali mendekati urat tambang `MiningNode`.

### 3. Behavior & AI
- [x] **Sifat dasar:** *Territorial* — melompat santai selama pemain menjaga jarak, baru menyala marah (`Enraged`) jika didekati atau urat bijih di dekatnya dipukul.
- [x] **Perilaku non-tempur:** `Idle` bernapas menyala & `Hop` pendek mengelilingi batu tambang.
- [x] **Respons melihat pemain:** Memainkan `Turn` menghadap pemain + telegraf percikan api (`Enraged / Charge`).
- [x] **Respons diserang:** Memantul mundur (`Hurt`) lalu membalas dengan `Tackle` atau mundur menembakkan `Fire Orb` (`Shoot`).
- [x] **Respons HP rendah (≤ 30%):** Masuk mode `Burst / AoE` (mengembangkan tubuh lalu melepaskan cincin api di sekelilingnya, diikuti jeda lelah).

### 4. Combat Design
- [x] **Tingkat kesulitan:** *Early–Mid Game* (tingkat ancaman menengah di [[Gua Batu]]).
- [x] **Elemen & resistance:** Elemen **Api** (tahan `50%` terhadap [[Bola Api]], kebal status *Burn*).
- [x] **Kelemahan:** Sangat lemah terhadap [[Nova Es]] (`1.5×` kerusakan + memadamkan mode *Enraged*) dan genangan air gua.
- [x] **Pola serangan utama:** `Tackle / Jump Attack` jarak dekat (6 frame) & `Shoot` proyektil `Fire Orb` jarak menengah (5 frame).
- [x] **Special ability:** `Burst / AoE` cincin gelombang bara (`Baris 7` + `Baris 10` *Effects*).
- [x] **Counterplay pemain:** Guling hindar (`Roll`) saat telegraf `Charge` 4 frame, lalu serang balik di jendela pemulihan `BALAS!` seusai `Burst`/`Tackle`.
- [ ] **Elite / boss variant:** *Magma Core Slime* (ukuran lebih besar, membelah diri saat mati).

### 5. Loot & Ekonomi (3 Tingkat Multi-Sink — Aktif di Game!)
- [x] **Common drop (42%):** [[Jeli Kenyal]] — pengikat racikan [[Ramuan]], [[Minyak Bilah Api]], `Eter`, [[Ramuan Penawar]], masakan kenyal, & pelapis peredam `Rune Pelindung`.
- [x] **Uncommon drop (28%):** [[Gel Bara]] — bahan racikan [[Minyak Bilah Api]] (+3 ATK & status *Burn* 60 dtk + pencair *Beku*), sup penghangat [[Kaldu Bara Puncak]] (Kebal Beku + Pancing 135% di [[Puncak Beku]]), ukiran zirah **Rune Hangat** (Kebal Beku), & komoditas barter kafilah.
- [x] **Rare drop (8%):** [[Inti Bara]] — bahan ukiran senjata **Rune Bara** di meja tempa (kombo ke-3 menyulut status *Burn*) serta perakitan **Lampu Toples Bara** di Rumah Arka (+25 Stamina & *upgrade* permanen radius lentera gua/malam `TorchLight` `1.30×`).
- [x] **Permintaan NPC & Kafilah:** Barter Sulingan Tungku di pos kafilah Jalan Raya (`2 Jeli + 1 Bijih -> Gel Bara`) & Bekal Ekspedisi Salju di Gerbang/Pasar Kota (`2 Gel Bara -> Ramuan Besar`).

### 8. Visual & Technical (Siap Pakai!)
- [x] **Siluet & identitas:** Tetesan membulat bermata terang dengan jambul lidah api hidup di puncak kepala.
- [x] **Resolusi & skala:** Sel `24×24 px` (`scale = 1.0`, tinggi siluet `~18–21 px` proporsional di kaki Arka `40 px`).
- [x] **Arah hadap:** 2 arah horizontal (cermin `flip_h`) + animasi `Turn` 2 frame yang mulus.
- [x] **Daftar animasi:** Lengkap **11 baris / 47 frame** (termasuk proyektil & VFX cincin api/asap sendiri!).
- [x] **Kepatuhan Art Bible:** Palet terkunci `12` warna hangat, alpha biner tajam, **`0` piksel `#000000`**.

## Spesifikasi Teknis Sprite Sheet (`tools/build_ember_slime.py`)

| Baris | Nama Aksi | Jumlah Frame | Ukuran Sel | Tempo Pratinjau |
| :--- | :--- | :--- | :--- | :--- |
| `0` | **Idle (Diam Menyala)** | `4 frame` | `24×24 px` | `130 ms/frame` |
| `1` | **Hop - Move (Lompat)** | `4 frame` | `24×24 px` | `110 ms/frame` |
| `2` | **Turn (Berbalik)** | `2 frame` | `24×24 px` | `140 ms/frame` |
| `3` | **Hurt (Terpukul)** | `2 frame` | `24×24 px` | `120 ms/frame` |
| `4` | **Enraged - Charge (Bara Membara)** | `4 frame` | `24×24 px` | `100 ms/frame` |
| `5` | **Tackle - Jump Attack (Terjang)** | `6 frame` | `24×24 px` | `95 ms/frame` |
| `6` | **Shoot (Tembak Bola Api)** | `5 frame` | `24×24 px` | `105 ms/frame` |
| `7` | **Burst - AoE (Ledakan Bara)** | `6 frame` | `24×24 px` | `100 ms/frame` |
| `8` | **Death (Padam & Meleleh)** | `5 frame` | `24×24 px` | `130 ms/frame` |
| `9` | **Projectile - Fire Orb** | `4 frame` | `24×24 px` | `95 ms/frame` |
| `10` | **Effects (Debu & Cincin Api)** | `5 frame` | `24×24 px` | `100 ms/frame` |

## Lembar Breakdown Penuh

![[ember_slime_breakdown.png]]

---

## Catatan Desain

<!-- CATATAN_MULAI -->
_Tulis catatan ide, revisi aset, atau lore tambahan di sini (tidak akan tertimpa saat generator dijalankan ulang)._
<!-- CATATAN_AKHIR -->
