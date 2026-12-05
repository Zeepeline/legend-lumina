---
cssclasses:
  - "lumina-wide"
kategori: "Monster Liar"
id: "golem"
elemen: "Bumi"
wilayah: "Hutan Dalam"
hp: 95
atk: 22
kelangkaan: 4
ukuran_sel: "204x136"
total_frame: 62
---

# Golem

> [!entity-card] ★★★★ · Penjaga Konstruk Batu Rimba (`res://data/enemies/golem.tres`)
> ![[golem_idle.gif]]
> _Konstruk batu purba berselimut lumut rimba dengan inti rune bara menyala di dadanya dan skala tubuh raksasa `≈ 5×` badan pengelana. Menjaga reruntuhan tua dan celah akar [[Hutan Dalam]] dengan hantaman tinju berat, hentakan gempa AoE, serta lemparan bongkahan batu._
>
> **Habitat Utama:** [[Hutan Dalam]] (`GolemDw1` & `GolemDw2`) · **Tetesan Material:** [[Bijih Besi]] (`70%`) · **Kerabat Konstruk:** [[Golem Purba]] ([[Gua Batu]])
> **Statistik Tempur:** `HP 95` · `ATK 22` · `DEF 10` · `46 EXP` · **Atlas:** `1224×1904 px` (`6×14` sel @ `204×136 px`, badan `134×102 px` ≈ `5×` MC, `17` warna, `0` `#000000`)

> [!archive-grid] Pratinjau Animasi Hidup 14 Baris (`204×136 px` Native 1:1)
> - ![[golem_awaken.gif]]
>   **Awaken - Entrance (Bangun Menyusun Tubuh)**
>   `Baris 13` · `6 frame` (`155 ms`)
> - ![[golem_idle.gif]]
>   **Idle (Siaga Berdenyut)**
>   `Baris 0` · `4 frame` (`150 ms`)
> - ![[golem_walk.gif]]
>   **Walk - Move (Langkah Berat Mulus)**
>   `Baris 1` · `6 frame` (`114 ms`)
> - ![[golem_turn.gif]]
>   **Turn (Berbalik Badan)**
>   `Baris 2` · `2 frame` (`160 ms`)
> - ![[golem_hurt.gif]]
>   **Hurt (Terpukul)**
>   `Baris 3` · `2 frame` (`140 ms`)
> - ![[golem_charge.gif]]
>   **Charge - Power Up (Rune Menyala)**
>   `Baris 4` · `4 frame` (`120 ms`)
> - ![[golem_punch.gif]]
>   **Punch - Smash Attack (Hantaman Tinju)**
>   `Baris 5` · `6 frame` (`95 ms`)
> - ![[golem_slam.gif]]
>   **Ground Slam - Burst (Hentakan Gempa)**
>   `Baris 6` · `6 frame` (`105 ms`)
> - ![[golem_throw.gif]]
>   **Rock Throw (Lempar Bongkahan Batu)**
>   `Baris 7` · `5 frame` (`115 ms`)
> - ![[golem_death.gif]]
>   **Death (Runtuh Jadi Bebatuan)**
>   `Baris 8` · `6 frame` (`130 ms`)
> - ![[golem_boulder.gif]]
>   **Projectile - Boulder (Batu Berputar)**
>   `Baris 9` · `4 frame` (`100 ms`)
> - ![[golem_dust.gif]]
>   **Effects - Dust Puffs (Kepulan Debu)**
>   `Baris 10` · `3 frame` (`110 ms`)
> - ![[golem_debris.gif]]
>   **Effects - Debris (Serpihan Batu)**
>   `Baris 11` · `4 frame` (`105 ms`)
> - ![[golem_shockwave.gif]]
>   **Effects - Shockwave Burst (Gelombang Kejut)**
>   `Baris 12` · `4 frame` (`105 ms`)

## Tetesan Material (*Loot Drop*)

> [!archive-grid] Hasil Buruan Konstruk Rimba
> - ![[item_ore.png]]
>   **[[Bijih Besi]]**
>   `Peluang 70%` · Bahan Utama Tempa Senjata, Zirah, & Ukiran Rune

## Pola Serangan & Counterplay di Game

0. **Dormant & Awaken Entrance (`dormant` -> `awaken` — 6 frame):** Sebelum didekati, Golem tidur menyamar sebagai gundukan batu berlumut dengan mata dan rune padam. Begitu pemain memasuki radius deteksi, bongkahan batunya melayang menyusun tubuh raksasanya hingga inti rune dadanya menyala penuh disertai getaran tanah.
1. **Charge / Power Up (`wind` — 4 frame):** Rune oranye di dada menyala makin terang disertai pijakan batu bergetar sebelum memilih jurus berdasarkan jarak pemain.
2. **Punch / Smash Attack (`punch` — 6 frame):** Terjangan tinju kanan raksasa berbusur putih (*motion smear*) + kepulan `Dust Puffs` & `Debris` saat mendarat; pada jarak dekat bisa berlanjut kombo 2-pukulan dengan jendela hukuman **`BALAS!`**.
3. **Ground Slam / Burst (`slam` — 6 frame):** Mengangkat kedua lengan batu tinggi lalu menghantam tanah [[Hutan Dalam]], memicu cincin `Shockwave Burst` + lontaran `Debris` AoE radius `82 px` di sekelilingnya.
4. **Rock Throw (`throw` — 5 frame + `golem_rock`):** Mencabut bongkahan batu berlumut dari tanah hutan dan melemparkannya berputar lurus ke arah pemain ketika pemain menjaga jarak menengah.
5. **Death (`dead` — 6 frame):** Inti rune padam dan tubuh raksasanya runtuh menjadi gundukan batu berlumut sebelum menghilang.

## Perbandingan Sumber Konsep vs Atlas Piksel Bersih

![[stone_golem_comparison.png]]

## Spesifikasi Teknis Sprite Sheet (`tools/build_stone_golem.py`)

| Baris | Nama Aksi | Jumlah Frame | Ukuran Sel | Tempo Pratinjau |
| :--- | :--- | :--- | :--- | :--- |
| `13` | **Awaken - Entrance (Bangun Menyusun Tubuh)** | `6 frame` | `204×136 px` | `155 ms/frame` |
| `0` | **Idle (Siaga Berdenyut)** | `4 frame` | `204×136 px` | `150 ms/frame` |
| `1` | **Walk - Move (Langkah Berat Mulus)** | `6 frame` | `204×136 px` | `114 ms/frame` |
| `2` | **Turn (Berbalik Badan)** | `2 frame` | `204×136 px` | `160 ms/frame` |
| `3` | **Hurt (Terpukul)** | `2 frame` | `204×136 px` | `140 ms/frame` |
| `4` | **Charge - Power Up (Rune Menyala)** | `4 frame` | `204×136 px` | `120 ms/frame` |
| `5` | **Punch - Smash Attack (Hantaman Tinju)** | `6 frame` | `204×136 px` | `95 ms/frame` |
| `6` | **Ground Slam - Burst (Hentakan Gempa)** | `6 frame` | `204×136 px` | `105 ms/frame` |
| `7` | **Rock Throw (Lempar Bongkahan Batu)** | `5 frame` | `204×136 px` | `115 ms/frame` |
| `8` | **Death (Runtuh Jadi Bebatuan)** | `6 frame` | `204×136 px` | `130 ms/frame` |
| `9` | **Projectile - Boulder (Batu Berputar)** | `4 frame` | `204×136 px` | `100 ms/frame` |
| `10` | **Effects - Dust Puffs (Kepulan Debu)** | `3 frame` | `204×136 px` | `110 ms/frame` |
| `11` | **Effects - Debris (Serpihan Batu)** | `4 frame` | `204×136 px` | `105 ms/frame` |
| `12` | **Effects - Shockwave Burst (Gelombang Kejut)** | `4 frame` | `204×136 px` | `105 ms/frame` |

## Lembar Breakdown Penuh

![[stone_golem_breakdown.png]]

---

## Catatan Desain

<!-- CATATAN_MULAI -->
_Tulis catatan ide, revisi aset, atau lore tambahan di sini (tidak akan tertimpa saat generator dijalankan ulang)._
<!-- CATATAN_AKHIR -->
