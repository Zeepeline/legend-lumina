# Audit Keseimbangan Ekonomi, Senjata, & Bos — Legenda Lumina (Godot 4.7.2)

Dokumen ini merangkum audit & kalibrasi keseimbangan **T-30** pada mesin **Godot 4.7.2** (`godot/core/combat_math.gd`, `godot/core/craft_logic.gd`, `godot/data/{items,weapons,armors,enemies}/*.tres`).
Alat audit otomatis:

```bash
/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/audit_balance.gd
/Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tests/test_balance_economy.gd
```

---

## 1. Rumus Naik Level & Pertumbuhan Stat Pemain
Rumus EXP (`godot/core/combat_math.gd`):

$$\text{exp\_to\_next}(lv) = 20 + 15(lv - 1) + 4(lv - 1)^2$$

Setiap naik 1 level (`godot/autoload/game_state.gd`): `+12 Max HP`, `+4 Max MP`, `+5 Max Stamina`, `+2 ATK`, `+1 DEF`, `+1 MAG`, dan `+3 Poin Stat` bebas.

---

## 2. Cakupan 100% Sumber Material (Anti-Softlock)
Seluruh material yang dibutuhkan `CraftLogic` (16 resep + tempa `+1`–`+3`), `HomesteadDatabase` (4 pemugaran rumah termasuk `gallery_wing`), dan `CookingDatabase` kini memiliki sumber aktif (**0 softlock**):

| Material | Sumber Aktif | Catatan Kalibrasi T-30 |
|:---|:---|:---|
| `pelt` (*Bulu Hangat*) | `bat` (35%), `snake` (40%) — tersebar di 7 wilayah (`forest`, `deepwood`, `meadow`, `river`, `cave`, `swamp`, `snow`) | Menutup bug softlock lama (`0` sumber sebelumnya); membuka `gallery_wing`, 5 resep gear/jimat, & tempa zirah `+2`. |
| `honey` (*Madu Hutan*) | `bee` (45%) + `DestructibleProp` | Naik dari 25% → 45% agar memasak & meramu lancar. |
| `jelly` (*Jeli*) | `shroom` (30%), `frog` (40%) + `DestructibleProp` | Sumber awal konsisten di Hutan & Rawa. |
| `tusk` (*Taring Babi*) | `boar` (55%) | Sumber senjata besi/kapak di Hutan & Padang. |
| `ore` (*Bijih Besi*) | `golem` (70%), `slaver` (30%), `skel` (25%), `bandit_archer` (22%) | Tersebar di Gua, Hutan Dalam, & perkemahan bandit. |
| `shard` (*Pecahan Kristal*) | `golemi` (60%), `salam` (25%), `golemk` (100%), `kryos` (100%) | Sumber bahan tier akhir & peningkatan Labu Lumina. |
| `fish` (*Ikan Segar*) | `FishingSpot` (Danau, Sungai, Desa, Rawa) | Bahan `grilled_fish`, masakan hangat, & dapur rumah. |

---

## 3. Ekonomi Consumable & Resep Kerajinan
Seluruh resep bebas rugi nilai guna dan bebas *infinite gold exploit* (jual hasil ≤ beli semua bahan di toko):

| Item | Efek | Beli | Jual | Resep Kerajinan | Nilai Jual Bahan |
|:---|:---|:---:|:---:|:---|:---:|
| `bread_mila` | +45 HP | 14 G | 7 G | Toko Desa Lumina | — |
| `potion` | +40 HP | 15 G | 7 G | `3 jelly` | 9 G |
| `antidote` | +15 HP + Sembuh Status | 18 G | 9 G | `2 jelly + 1 honey` | 16 G |
| `honey` | +30 HP, +12 MP | 22 G | 10 G | Drop `bee` (45%) | — |
| `ether` | +25 MP | 24 G | 12 G | `1 shard + 2 jelly` | 18 G |
| `grilled_fish` | +75 HP, +20 MP | 42 G | 21 G | `1 fish + 1 honey` | 17 G |
| `hi_potion` | +120 HP | 46 G | 23 G | `2 potion + 1 honey` | 24 G |
| `pelt` | Material | 14 G | 7 G | Drop `bat` & `snake` | — |

### 3.1 Nilai Semua ItemData (T7)

Tabel ini menyalin nilai langsung dari seluruh `godot/data/items/*.tres`. Nilai `0` dipertahankan apa adanya; harga beli `0` berarti item tidak dijual sebagai barang toko biasa.

| ID item | `heal_amount` | `mp_amount` | `price` | `sell_price` |
|:---|---:|---:|---:|---:|
| `antidote` | 15 | 0 | 18 | 9 |
| `bread_mila` | 45 | 0 | 14 | 7 |
| `ether` | 0 | 25 | 24 | 12 |
| `fish` | 25 | 0 | 14 | 7 |
| `grilled_fish` | 75 | 20 | 42 | 21 |
| `hi_potion` | 120 | 0 | 46 | 23 |
| `honey` | 30 | 12 | 22 | 10 |
| `jelly` | 0 | 0 | 0 | 3 |
| `ore` | 0 | 0 | 0 | 9 |
| `pelt` | 0 | 0 | 14 | 7 |
| `potion` | 40 | 0 | 15 | 7 |
| `shard` | 0 | 0 | 0 | 12 |
| `tusk` | 0 | 0 | 0 | 7 |

---

## 4. Kurva DPS & Identitas 6 Senjata
Evaluasi dasar pada Lv 5 (`base_atk = 18`, target `DEF = 6`, rata-rata kombo 3-hit `1.367×`):

| Senjata | Harga | Avg Hit (+0) | DPS (+0) | DPS (+3) | Dmg/Stamina | Identitas |
|:---|---:|---:|---:|---:|---:|:---|
| `starter_sword` | 0 G | 28.4 | 88.8 | 132.9 | 4.06 | Pedang awal seimbang |
| `iron_sword` | 60 G | 36.4 | 117.3 | 166.0 | 5.20 | Ayunan cepat hemat stamina |
| `iron_spear` | 75 G | 41.0 | 120.6 | 167.0 | 5.47 | Jangkauan terpanjang (`26 px`) + kritis `14%` |
| `steel_sword` | 140 G | 49.2 | 164.0 | 219.1 | 6.15 | DPS berkelanjutan cepat (`0.30s`) |
| `battle_axe` | 190 G | **73.8** | 167.8 | 215.0 | 6.71 | *Burst* & *knockback* tertinggi (`185`, kritis `20%`) |
| `crystal_sword` | 320 G | 67.6 | **233.1** | **296.1** | **8.45** | Senjata legendaris +4 MAG & atribut Suci |

---

## 5. Kurva Monotonik 7 Bos Bab 1–6 & Mob Puncak
Seluruh mob non-bos (`golemi`: `HP 155, ATK 27, DEF 12`; `salam`: `HP 92, ATK 23, DEF 8`) kini tegas di bawah Bos Bab 5 (`witch`: `ATK 30, DEF 13`).

| Bos | Bab | Rekomendasi | HP | ATK | DEF | EXP | Emas | Drop (100%) | HTK | HTD (Normal / Santai) |
|:---|:---:|:---|---:|---:|---:|---:|---:|:---|---:|---:|
| `squeen` | Bab 1–2 | Lv 3 · Pedang Awal | 170 | 15 | 4 | 75 | 45–60 G | `hi_potion` | 6.4 | 10.3 / 15.9 |
| `gsnake` | Bab 2 | Lv 4 · Pedang Besi | 230 | 18 | 6 | 105 | 65–85 G | `hi_potion` | 6.1 | 11.2 / 17.3 |
| `slaver_captain` | Bab 3 | Lv 5 · Tombak Besi +1 | 320 | 22 | 8 | 160 | 95–130 G | `hi_potion` | 6.2 | 10.8 / 16.7 |
| `golemk` | Bab 3–4 | Lv 7 · Pedang Baja +1 | 450 | 25 | 11 | 230 | 145–175 G | `shard` | 6.6 | 12.6 / 19.4 |
| `samurai` | Bab 4 | Lv 8 · Pedang Baja +2 | 520 | 27 | 11 | 310 | 180–230 G | `hi_potion` | 6.6 | 13.6 / 20.9 |
| `witch` | Bab 5 | Lv 10 · Kapak Perang +2 | 620 | 30 | 13 | 420 | 240–280 G | `ether` | 5.0 | 13.7 / 21.0 |
| `kryos` | Bab 6 | Lv 12 · Pedang Kristal +3 | 860 | 34 | 15 | 680 | 360–420 G | `shard` | 6.8 | 15.2 / 23.4 |
