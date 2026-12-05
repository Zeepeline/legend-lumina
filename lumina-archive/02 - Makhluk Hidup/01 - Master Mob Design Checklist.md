---
cssclasses:
  - "lumina-wide"
kategori: "Panduan Desain"
judul: "Master Mob Design Checklist"
---

Kembali ke [[00 - Bestiarium & Fauna|Bestiarium & Fauna]] · [[index|Beranda Arsip Lumina]]

> [!tip] Cara Pakai Cepat di Obsidian
> Saat membuat catatan monster baru di Obsidian, tekan **Insert Template** di bilah kiri lalu pilih **`Template Desain Monster (53 Poin)`** (tersimpan di folder `_templates/`). Contoh penerapannya bisa dilihat langsung di halaman [[Slime Bara (Ember Slime)]].

# Master Mob Design Checklist — Legenda Lumina

> **Aturan Wajib Sebelum Produksi Aset/AI Monster:**
> Sebelum menggambar *spritesheet*, *rigging*, animasi, atau menulis AI suatu mob baru, tentukan dulu perannya lewat checklist ini. Setiap monster di **Legenda Lumina** wajib punya alasan ekologis/naratif berada di wilayahnya dan berkontribusi ke sistem *gameplay* lain — **jangan pernah membuat monster yang hanya berguna sebagai kantong EXP**.

Tidak semua monster harus mengisi ke-53 poin; gunakan daftar ini untuk memilih fitur mana yang relevan dan mana yang sengaja tidak diperlukan.

---

## Bagian 1 — Hubungan Mob dengan Sistem Game (Minimal 3 Sistem)

Monster yang baik di *Legenda Lumina* harus menyambung ke beberapa sistem permainan sekaligus:

1. **Tempa, Zirah, & Ukiran Rune (`CraftLogic` / `ForgeRuneDatabase`)** — menjatuhkan inti/material spesifik untuk membuka senjata, zirah, atau ukiran *rune* elemen.
2. **Alkimia, Ramuan, & Kuliner (`CookingDatabase`)** — menyediakan bahan racikan obat atau masakan perapian ber-*buff* (mis. tahan dingin di Puncak Beku, penawar racun Rawa Senja).
3. **Ekonomi, Hari Pasar, & Barter Kafilah (`ShopMenu` / `CaravanTradeDatabase`)** — menjadi komoditas bernilai atau barang tukar khusus kafilah lintas wilayah.
4. **Misi Warga, Komisi Harian Serikat, & Cerita (`QuestDatabase` / `GuildCommissionDatabase`)** — berkaitan langsung dengan keluhan warga setempat (mis. mengganggu jalur kafilah, memakan tanaman kebun, menghuni tambang bijih).
5. **Cuaca, Siklus Siang-Malam, & Ekologi (`WeatherOverlay` / `WorldHour`)** — kemunculan atau kekuatannya bereaksi pada hujan, kabut malam, cahaya lentera, atau sumber air/mineral sekitar.
6. **Elemen, Jurus Arka, & Counterplay (`SkillDatabase` / `EnemyCombatFx`)** — memberi teka-teki taktis (kelemahan elemen `fire`/`nova`/`venom`/`holy`, pantulan proyektil, atau jendela serang balik `BALAS!`).
7. **Riset Bestiarium & Koleksi Markas (`BestiaryDatabase` / `CollectionDatabase`)** — melengkapi catatan peneliti/pemburu dan membuka trofi/pajangan di rumah Arka.
8. **Interaksi Non-Tempur & Lingkungan** — sifat teritorial/netral (tidak menyerang bila tak diusik), menerangi ruang gelap gua, menjaga urat tambang (`MiningNode`), atau dapat dialihkan dengan umpan.

---

## Bagian 2 — Master Mob Design Checklist (53 Poin)

### 1. Identitas & Lore (0/6)
- [ ] Nama dan spesies monster
- [ ] Asal-usul keberadaan monster
- [ ] Alasan tinggal di region tersebut
- [ ] Hubungan dengan penduduk desa/kota
- [ ] Hubungan dengan monster lainnya
- [ ] Peran dalam cerita utama atau side quest

### 2. Habitat & Ekosistem (0/6)
- [ ] Region dan habitat alami
- [ ] Waktu aktif: pagi, siang, malam
- [ ] Kondisi cuaca yang memengaruhi spawn
- [ ] Hidup sendiri atau berkelompok
- [ ] Predator dan mangsa
- [ ] Perilaku terhadap lingkungan

### 3. Behavior & AI (0/6)
- [ ] Passive, neutral, territorial, atau aggressive
- [ ] Perilaku ketika tidak bertarung
- [ ] Respons ketika melihat pemain
- [ ] Respons ketika diserang
- [ ] Respons ketika HP rendah
- [ ] Interaksi dengan NPC dan monster lain

### 4. Combat Design (0/7)
- [ ] Level dan tingkat kesulitan
- [ ] Elemen dan resistance
- [ ] Kelemahan monster
- [ ] Pola serangan utama
- [ ] Special ability
- [ ] Counterplay yang tersedia bagi pemain
- [ ] Elite atau boss variant

### 5. Loot & Ekonomi (0/8)
- [ ] Common drop
- [ ] Uncommon drop
- [ ] Rare drop
- [ ] Kegunaan setiap material
- [ ] Crafting dan alchemy
- [ ] Equipment upgrade
- [ ] Harga jual dan sumber pendapatan
- [ ] Kebutuhan quest dan NPC

### 6. Interaksi Non-Combat (0/6)
- [ ] Bisa dijinakkan atau tidak
- [ ] Bisa diberi makanan atau tidak
- [ ] Bisa dipelihara atau dijadikan companion
- [ ] Bisa dimanfaatkan untuk farming
- [ ] Bisa diteliti untuk bestiary
- [ ] Interaksi khusus berdasarkan skill pemain

### 7. Progression & Reusability (0/6)
- [ ] Relevansi pada early, mid, dan late game
- [ ] Regional variant
- [ ] Elemental variant
- [ ] Evolusi atau elite form
- [ ] Reusable AI controller
- [ ] Reusable animation archetype

### 8. Visual & Technical (0/8)
- [ ] Siluet dan identitas visual
- [ ] Resolusi dan skala relatif terhadap MC (`480×270`, `scale = 1.0`, bebas `#000000`)
- [ ] Jumlah arah hadap
- [ ] Daftar animasi yang diperlukan
- [ ] VFX dan SFX
- [ ] Hitbox dan hurtbox
- [ ] Spritesheet atau rigging
- [ ] Estimasi kompleksitas produksi

---

## Catatan Desain

<!-- CATATAN_MULAI -->
_Tulis catatan ide, revisi aset, atau lore tambahan di sini (tidak akan tertimpa saat generator dijalankan ulang)._
<!-- CATATAN_AKHIR -->
