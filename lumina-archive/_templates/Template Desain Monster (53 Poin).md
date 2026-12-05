---
kategori: "Desain Monster"
id: ""
spesies: ""
elemen: "Netral"
wilayah: ""
siklus_aktif: "Siang & Malam"
perilaku: "Territorial"
kelangkaan: 3
fase_game: "Early-Mid"
status_produksi: "Konsep"
---

# {{title}}

> [!entity-card] ★★★ · Konsep Desain Monster
> _Ringkasan 1–2 kalimat alasan monster ini hidup di Benua Lumina dan kontribusinya ke sistem permainan selain EXP._
>
> **Wilayah Utama:** [[]] · ** Drop Utama:** [[]] · **Varian Reusable:** `-`

---

## A. Keterkaitan dengan Sistem Game (Wajib Minimal 3 Sistem!)

- [ ] **1. Tempa & Ukiran Rune (`CraftLogic` / `ForgeRuneDatabase`):** Bahan drop dipakai untuk senjata/zirah/rune apa?
- [ ] **2. Alkimia & Kuliner (`CookingDatabase` / Racikan):** Apakah drop-nya menjadi bahan ramuan atau masakan ber-*buff* khusus?
- [ ] **3. Ekonomi, Hari Pasar, & Barter Kafilah:** Nilai jual material atau komoditas tukar kafilah?
- [ ] **4. Misi Warga, Komisi Serikat, & Cerita:** Masalah nyata apa yang ditimbulkan monster ini bagi warga desa/kota?
- [ ] **5. Ekologi Cuaca & Waktu (`WeatherOverlay` / `WorldHour`):** Reaksi terhadap hujan, malam gelap, obor Arka, atau air?
- [ ] **6. Counterplay Elemen & Jurus (`SkillDatabase`):** Interaksi taktis dengan jurus (`Bola Api`, `Nova Es`, `Racun`, `Cahaya Suci`) atau *parry/punish*?
- [ ] **7. Riset Bestiarium & Trofi Markas (`BestiaryDatabase` / `CollectionDatabase`):** Catatan pengetahuan atau pajangan rumah Arka?
- [ ] **8. Interaksi Non-Tempur / Lingkungan:** Apakah menerangi gua gelap, memakan umpan, pasif bila tidak diganggu, atau menjaga sumber daya tambang/herba?

---

## B. Master Mob Design Checklist (0/53)

> _Catatan: Tidak semua monster wajib memiliki seluruh 53 poin. Centang yang relevan untuk menentukan fokus desain sebelum membuat spritesheet & AI._

### 1. Identitas & Lore (0/6)
- [ ] Nama dan spesies monster:
- [ ] Asal-usul keberadaan monster:
- [ ] Alasan tinggal di region tersebut:
- [ ] Hubungan dengan penduduk desa/kota:
- [ ] Hubungan dengan monster lainnya:
- [ ] Peran dalam cerita utama atau side quest:

### 2. Habitat & Ekosistem (0/6)
- [ ] Region dan habitat alami:
- [ ] Waktu aktif (pagi, siang, malam):
- [ ] Kondisi cuaca yang memengaruhi spawn/wujud:
- [ ] Hidup sendiri atau berkelompok:
- [ ] Predator dan mangsa:
- [ ] Perilaku terhadap lingkungan sekitar:

### 3. Behavior & AI (0/6)
- [ ] Sifat dasar (*passive, neutral, territorial,* atau *aggressive*):
- [ ] Perilaku ketika tidak bertarung (*idle ecology*):
- [ ] Respons ketika melihat pemain (*telegraf / peringatan*):
- [ ] Respons ketika diserang:
- [ ] Respons ketika HP rendah (*kabur, mengamuk, memanggil kawan, meledak*):
- [ ] Interaksi dengan NPC dan monster lain:

### 4. Combat Design (0/7)
- [ ] Level dan tingkat kesulitan:
- [ ] Elemen dan *resistance*:
- [ ] Kelemahan monster (*elemen / tipe senjata / kondisi cuaca*):
- [ ] Pola serangan utama:
- [ ] *Special ability*:
- [ ] *Counterplay* yang tersedia bagi pemain (jendela `BALAS!`, pantulan, hindaran):
- [ ] Varian *elite* atau *boss*:

### 5. Loot & Ekonomi (0/8)
- [ ] *Common drop*:
- [ ] *Uncommon drop*:
- [ ] *Rare drop*:
- [ ] Kegunaan setiap material:
- [ ] *Crafting* dan *alchemy*:
- [ ] *Equipment upgrade* / *Rune*:
- [ ] Harga jual dan sumber pendapatan:
- [ ] Kebutuhan *quest* dan permintaan NPC:

### 6. Interaksi Non-Combat (0/6)
- [ ] Bisa dijinakkan atau tidak:
- [ ] Bisa diberi makanan/umpan atau tidak:
- [ ] Bisa dipelihara atau dijadikan *companion*:
- [ ] Bisa dimanfaatkan untuk *farming* / sumber daya alam:
- [ ] Bisa diteliti untuk *bestiary* (bonus pengetahuan setelah X amatan/kalah):
- [ ] Interaksi khusus berdasarkan *skill* / alat pemain:

### 7. Progression & Reusability (0/6)
- [ ] Relevansi pada *early, mid,* dan *late game*:
- [ ] *Regional variant*:
- [ ] *Elemental variant*:
- [ ] Evolusi atau *elite form*:
- [ ] *Reusable AI controller* (pola state machine yang bisa dipakai ulang):
- [ ] *Reusable animation archetype* (kerangka gerak yang bisa di-*recolor*/modifikasi):

### 8. Visual & Technical (0/8)
- [ ] Siluet dan identitas visual (terbaca jelas di `480×270`):
- [ ] Resolusi dan skala relatif terhadap Arka (`1:1`, `0` *mixels*, `0` `#000000`):
- [ ] Jumlah arah hadap (2 arah cermin / 4 arah / 8 arah `PixelKitRig`):
- [ ] Daftar animasi yang diperlukan:
- [ ] VFX dan SFX khas:
- [ ] Ukuran *hitbox* dan *hurtbox*:
- [ ] Metode produksi (*spritesheet* vs *rigging*):
- [ ] Estimasi kompleksitas produksi:
