---
kategori: "Monster Liar"
id: "shroom"
hp: 24
atk: 9
wilayah: "Hutan Lumina"
kelangkaan: 2
---

# Jamur Racun

> [!entity-card] ★★ · Monster Liar
> ![[shroom_idle.gif]]
> **Habitat Utama:** [[Hutan Lumina]]
> **Mode Visual:** Sprite Sheet (`esh_shroom.png`) · **Ukuran Siluet:** `16×17 px`
> **Kategori:** [[00 - Bestiarium & Fauna|Makhluk Hidup]]

> [!archive-grid] Pratinjau Animasi Hidup 6 Baris (`24×24 px` @ 4× Nearest · 10 Warna Elemen Air)
> - ![[shroom_idle.gif]]
>   **Idle (Bernapas & Jambul Air)**
>   `Baris 0` · `4 frame` (`150 ms`)
> - ![[shroom_move.gif]]
>   **Move (Lompat Maju)**
>   `Baris 1` · `4 frame` (`120 ms`)
> - ![[shroom_wind.gif]]
>   **Windup (Merunduk & Kumpul Air)**
>   `Baris 2` · `4 frame` (`115 ms`)
> - ![[shroom_atk.gif]]
>   **Attack - Aqua Rush (Seruduk Maju)**
>   `Baris 3` · `4 frame` (`95 ms`)
> - ![[shroom_hurt.gif]]
>   **Hurt (Terpental & Tetes Air)**
>   `Baris 4` · `2 frame` (`120 ms`)
> - ![[shroom_alert.gif]]
>   **Alert (Lompat Kaget `!`)**
>   `Baris 5` · `4 frame` (`115 ms`)

## Pola Perilaku & VFX Elemen Air

- **Desain Visual (`esh_shroom.png`):** Jamur elemen air bergaya *simple* pasangan [[Slime Bara (Ember Slime)]] — tepat **10 warna** (`#142642` outline navy, tudung biru-aqua berkilau + jambul tetesan air, batang embun pucat, `0` `#000000`, `0` semi-transparan; kisi `4×6` @ `24×24 px` = `96×144 px`).
- **Gerombolan 4 Jamur (`SHROOM_PACK_SIZE = 4`):** Setiap 1 titik spawn `shroom` otomatis memunculkan **4 jamur bergerombol rapat** di peta (`EnemyBase._spawn_shroom_pack_if_needed`); bos [[Ratu Jamur]] dikecualikan.
- **Serangan Seruduk Bergantian (*Aqua Rush*):** Ke-4 jamur berbagi koordinator giliran (`1 -> 2 -> 3 -> 4`, jeda ritmis `0,26 dtk`, kecepatan seruduk `lunge_speed = 180.0`). Saat 1 jamur merunduk dan menyeruduk, 3 jamur lain mengitari pemain sambil menjaga jarak. Jika pemegang giliran terpukul/gugur, giliran langsung diteruskan tanpa macet.
- **VFX Elemen Air (`SlashVfx.spawn_water_shroom_vfx`):**
  - `windup`: cincin riak air + 4 gelembung naik + *rim glow* biru-aqua.
  - `dash`: semprotan buih putih & tetesan air *Aqua Rush* di belakang saat meluncur maju.
  - `impact` / mati: ledakan cipratan air + cincin riak di tanah.
  - `step`: percikan air ringan di kaki saat melompat maju.

## Tetesan Material (*Loot Drop*)

> [!archive-grid] Hasil Buruan Monster
> - ![[item_jelly.png]]
>   **[[Jeli Kenyal]]**
>   `Peluang 35%` · Jatuh saat dikalahkan

## Statistik Pertarungan (`res://data/enemies/shroom.tres`)

| Atribut | Nilai |
| :--- | :--- |
| **HP Maksimum** | `24` |
| **Serangan (ATK)** | `9` |
| **Pertahanan (DEF)** | `2` |
| **Kecepatan Gerak** | `38.0` |
| **Pola AI (`ai_type`)** | `melee` |
| **Jarak Aggro / Serang** | `125.0 px` / `48.0 px` |
| **Hadiah EXP & Emas** | `10 EXP` · `3–6 Emas` |

---

## Catatan Desain

<!-- CATATAN_MULAI -->
_Tulis catatan ide, revisi aset, atau lore tambahan di sini (tidak akan tertimpa saat generator dijalankan ulang)._
<!-- CATATAN_AKHIR -->
