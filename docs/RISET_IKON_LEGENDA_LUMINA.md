# Riset Menyeluruh Ekosistem Ikon — Legenda Lumina (Godot 4.7.2)

> **Status Dokumen:** Laporan Riset & Standar Teknis-Visual (**Fase 1, 2, 3 Non-App, 4, & 4+ Selesai Dieksekusi** — total `99` aset ikon baru/redraw murni Aseprite, `0` semi-alpha global, `0` ikon Era-0 `<12 px` / `#060105`, `0` ikon `24×24` flat `<=6` warna atau outline non-standar, `IconRegistry` tunggal, 9/9 ikon status `12×12` termasuk badge status musuh `EnemyStatusVfx`, 16/16 masakan, 11 tab, 13 kartografi Peta Benua, bentuk aksesibel Minimap, 6-frame badge overhead NPC, 6 glyph input KB/Xbox/PS di HUD & 3 menu utama, & 4/4 `ic_combat_*` aktif; **App Icon Android/macOS sengaja dilewati sesuai arahan pemilik**)  
> **Tanggal:** 17 Desember 2026  
> **Cakupan:** (1) Audit & Standarisasi Ikon In-Game, (2) Best Practice Desain Ikon Pixel Art RPG `480×270`, (3) App Icon & Launcher Multi-Platform (Android & macOS), (4) Ikon Fungsional Khusus (Peta/Minimap, Status Buff/Debuff, Kontrol Sentuh/Gamepad, Tab & Badge Dunia).  
> **Pratinjau Interaktif:** [galeri_riset_ikon_lumina.html](previews/galeri_riset_ikon_lumina.html)

---

## Ringkasan Eksekutif

Berdasarkan pemindaian menyeluruh terhadap seluruh berkas PNG di `godot/assets/art/ui/` (`203` berkas) dan `godot/assets/icons/` (`2` berkas) serta referensi kode di seluruh `godot/ui/`, `godot/core/`, `godot/systems/`, `godot/data/`, `godot/project.godot`, dan `godot/export_presets.cfg`, ekosistem ikon **Legenda Lumina** telah tumbuh pesat hingga mencakup **154 aset ikon/strip** (`152` ikon in-game termasuk `ivory_hp_crest.png` & strip `npc_emotes.png` + `2` App Icon, di luar `51` berkas bingkai/chrome/atlas/font). Kualitas ikon terbaru hasil produksi Aseprite MCP (`ic_wpn_knight_greatsword`, `ic_class_*`, `ic_item_wheat_sack`, `ivory_hud/*`) **sudah sangat baik** (tajam, palet diskrit 9–13 warna, 0 anti-aliasing).

Namun, karena pertumbuhan fitur berlangsung dalam beberapa gelombang, ditemukan **8 masalah struktural utama** yang menurunkan kohesi visual, ketajaman piksel, dan kesiapan rilis lintas platform:

| Prioritas | Temuan Utama | Bukti Terukur |
| :---: | :--- | :--- |
| **P0** | **Cacat Crop Bocor Spritesheet pada `ic_item_carrot.png`** | Potongan wortel kedua tampak teriris di sisi kanan kanvas `24×24`; ukuran objek hanya `12×11 px`. |
| **P0** | **Ikon Vektor Anti-Aliased Blur Aktif di HUD Pixel Art** | `grimoire_ic_menu.png` (`48×42`, **64 warna**, **591 piksel semi-transparan**) masih dipakai tombol menu `hud.tscn`, kontras tajam dengan bingkai Ivory HUD. |
| **P0** | **17 Titik Distorsi Skala Non-Integer di Layar UI Aktif** | Ikon `24×24` diperas ke `14×14` (`0.583×`), `18×18` (`0.75×`), `22×22` (`0.917×`); `16×16` ke `10×10` (`0.625×`) & `12×12` (`0.75×`); `12×12` koin ke `7×7`, `8×10`, `9×9`. |
| **P0** | **App Icon Android & macOS Belum Memenuhi Standar Platform** | `export_presets.cfg` memasukkan `icon-512.png` opaque penuh sebagai `adaptive_foreground_432x432` tanpa layer `background`/`monochrome`; kanopi Pohon Induk melewati batas aman `66dp/108dp`. Preset macOS belum mengisi `application/icon` (`.icns`/`1024×1024`). |
| **P1** | **6 dari 16 Masakan Tidak Punya Ikon & Fallback Tidak Sinkron** | `berry_pine_trailmix`, `forest_mushroom_skewer`, `mint_dew_infusion`, `coastal_clam_chowder`, `village_harvest_stew`, `lumina_wheat_loaf` jatuh ke `ic_meal_hearty_stew` di `CookingMenu`, tetapi jatuh ke `ic_meal_camp_tea` di `HudOverlay`. |
| **P1** | **Perpecahan 5 Era Gaya Visual & Outline di Satu Game** | Outline terbelah: `#2c170f` (item/senjata), `#1d1519` (Ivory HUD), `#060105` (micro-HUD lama `6–12 px`), outline warna-warni (`#506775`, `#203618`, dll.), dan anti-aliased `#231c1a` (`grimoire_ic_*`). |
| **P1** | **Ketidakseimbangan Proporsi Tombol Sentuh & Aset Terputus** | Di `TouchControls`, tombol `HealButton (30×30)` memakai ikon `24×24` (`ic_item_potion`), sedangkan `AttackButton (40×40)` memakai `16×16` (`ic_sword_big`). Selain itu, **4 ikon `ic_combat_*.png` sudah selesai digambar tapi 0 referensi di kode**, dan **11 aset UI/ikon lama berstatus orphan**. |
| **P2** | **Kesenjangan Ikon Fungsional Khusus** | Status tempur (`burn`/`poison`/`freeze`) meminjam ikon jurus yang diperas ke `10×10`; penanda Peta Benua & Minimap 100% bentuk geometris prosedural; tab menu Tas/Jurnal/Toko & prompt `[E]`/`[A]` & badge NPC overhead masih berupa teks polos. |

---

## Bagian 1 — Audit Menyeluruh Ikon In-Game Saat Ini

### 1.1 Inventaris Lengkap Aset UI & Ikon (`205` PNG)

Seluruh berkas `.png.import` pada ikon UI dan App Icon sudah terkonfigurasi dengan benar (**`compress/mode=0` Lossless** dan **`mipmaps/generate=false`**), sehingga tidak ada blur akibat kompresi VRAM. Pemecahan inventaris berdasarkan kategori:

| Kategori | Jumlah | Ukuran Kanvas (px) | Rentang Warna | Semi-Alpha | Outline Dominan | Catatan Audit |
| :--- | :---: | :--- | :---: | :---: | :--- | :--- |
| `ic_item_*` (Barang & Bahan) | **35** | `24×24` | `4 – 14` | `0` | `#2c170f` (25), warna-warni (10) | 100% cocok dengan 35 `.tres` di `data/items/`; **1 cacat crop (`carrot`)**, **8 kerdil (`<=16 px`)**, **1 off-center (`fine_sand`)**. |
| `ic_wpn_*` (Senjata) | **14** | `24×24` | `4 – 14` | `0` | `#2c170f` | 100% cocok dengan 14 `.tres` di `data/weapons/`; 2 ikon Gen-1 datar (`starter_sword` 4 warna, `steel_sword` 5 warna). |
| `ic_arm_*` (Zirah & Jubah) | **10** | `24×24` | `4 – 13` | `0` | `#2c170f` | 100% cocok dengan 10 `.tres` di `data/armors/`; 3 ikon Gen-1 datar (`stone_armor` 4, `cloth_tunic` 5, `leather_vest` 5). |
| `ic_charm_*` (Jimat) | **9** | `24×24` | `6 – 13` | `0` | `#2c170f` | 100% cocok dengan 9 jimat `CharmDatabase`; kontras kualitas besar antara Gen-1 (`swamp_amulet` `11×17`) vs Aseprite baru (`star_signet` `20×22`). |
| `ic_meal_*` (Hidangan) | **10** | `24×24` | `5 – 10` | `0` | `#2c170f` | **Kurang 6 ikon** dari total 16 resep di `CookingDatabase`; `swamp_catfish_broth` hanya 5 warna. |
| `ic_class_*` (Emblem Kelas) | **3** | `24×24` | `12 – 13` | `0` | `#2c170f` | Kualitas tinggi (`knight`, `archer`, `archmage`); baru dipakai di `JournalMenu`. |
| `ic_combat_*` (Mekanik Tempur) | **4** | `24×24` | `8 – 10` | `0` | `#2c170f` | **0 referensi di seluruh kode game** (`arcane_nova`, `perfect_dodge`, `pierce_arrow`, `stagger`). |
| `ic_*` (Jurus, QuickBar, Micro-HUD) | **20** | `6×6` s.d. `16×16` (6 ukuran!) | `2 – 9` | `0` | `#2c170f` (12) / `#060105` (7) / `#f0c271` (1) | Campuran 2 era: `16×16` cukup baik, tetapi 8 ikon micro (`6×6`–`12×13`) usang; `ic_sun` tanpa outline; `ic_menu` orphan. |
| `ivory_hud/ic_*` + `hp_crest` (Ivory HUD & Title) | **11** | `12×12` (6), `16×16` (4), `18×18` (1) | `6 – 11` | `0` | `#1d1519` | Standar emas UI modern; belum ada `ic_hud_moon.png`; `ic_hud_hp.png` jadi orphan sejak `ivory_hp_crest.png`. |
| `grimoire_ic_*` (Grimoire Lama) | **4** | `20×20` (3), `48×42` (1) | `60 – 133` | **4/4** (`109–591 px`) | `#231c1a` (blur) | **Melanggar aturan pixel art.** 3 orphan (`heart`, `leaf`, `star`), 1 masih aktif di HUD (`grimoire_ic_menu.png`). |
| `combo/*.png` (Gaya & Jurus Kombo) | **31** | `48×48` | `14 – 118` | **2/31** | `#2d1a29` / `#542c1c` | `combo_pasang.png` (118 warna, **624 semi-alpha**) & `combo_sabit.png` (33 semi-alpha) perlu dibersihkan; diperas ke medali `26×26`. |
| `npc_emotes.png` (Strip Emote) | **1** (7 frame) | `105×15` (`15×15`/frame) | `12` | `0` | `#2c170f` | Tajam untuk 7 emosi harian (`hunger`..`home`), belum mencakup badge misi/toko. |
| `assets/icons/icon-*.png` (App Icon) | **2** | `192×192`, `512×512` | `101 – 107` | `0` | `#252a1c` | Rumah pohon utuh di atas latar datar; belum siap Adaptive Icon Android & `.icns` macOS. |
| *Chrome UI, Atlas, Font* | *51* | Beragam | — | — | — | 32 `ivory_hud` chrome + 19 chrome lama (`btn_round*.png`, `seal_close.png`, `ivory_btn_normal.png` orphan). |

### 1.2 Analisis 5 Era Visual yang Berbenturan

Ikon di Legenda Lumina saat ini tidak berasal dari satu kontrak visual tunggal, melainkan penumpukan **5 era produksi**:

1. **Era 0 — Micro-HUD Lama (`6×6`, `7×7`, `8×8`, `10×10`, `12×13`):** `ic_coin`, `ic_potion`, `ic_sun`, `ic_moon`, `ic_compass`, `ic_scroll`, `ic_lock`, `ic_menu`. Hanya `2–4` warna dengan outline nyaris hitam pekat `#060105` (atau bahkan tanpa outline gelap pada `ic_sun.png`). Masih aktif dipakai oleh `HudVectorIcon` (`godot/ui/hud_icon.gd`) tepat bersebelahan dengan ikon Ivory HUD modern!
2. **Era 1 — Wood-HUD Generasi 1 (`24×24` & `16×16` awal, `tools/hud_wood`):** `ic_wpn_starter_sword`, `ic_wpn_steel_sword`, `ic_arm_stone_armor`, `ic_arm_cloth_tunic`, `ic_arm_leather_vest`, `ic_charm_swamp_amulet`, `ic_meal_swamp_catfish_broth`, dll. Memakai outline `#2c170f`, tetapi **datar (`4–5` warna)**, kontras nilai lemah, dan minim sorotan material.
3. **Era 1.5 — Ekstraksi Prop/Tanaman (`24×24` Kerdil & Outline Berwarna):** `ic_item_carrot` (`12×11`, bocor potongan wortel kedua di kanan!), `ic_item_cabbage` (`14×11`), `ic_item_cloud_fiber` (`16×14`, outline `#506775` terlalu pucat di slot gelap), `ic_item_dewdrop_core` (`11×15`), `ic_item_fine_sand` (`16×10`, melorot 2 px ke bawah), `ic_item_moss_spore` (`16×13`), `ic_item_pebble_shard` (`12×16`), dan `ic_item_dew_moss_tonic` (`12×16`). Luas area objeknya kurang dari separuh ikon modern sehingga tampak "tenggelam" di grid Tas.
4. **Era 2 — Grimoire Painterly Anti-Aliased:** `grimoire_ic_{menu,heart,leaf,star}.png`. Digambar/di-export dengan anti-aliasing lembut (`60–133` warna, ratusan piksel semi-transparan). Tiga sudah tidak dipakai, tetapi `grimoire_ic_menu.png` masih menempel di tombol menu kiri-bawah HUD utama!
5. **Era 3 — Standar Emas Aseprite MCP & Ivory HUD (Terbaru):**
   - Aset `24×24` Aseprite (`ic_wpn_knight_greatsword`, `ic_wpn_archmage_staff`, `ic_arm_knight_plate_armor`, `ic_charm_star_signet`, `ic_class_*`, `ic_item_{wheat_sack,herb,wool_fleece,sea_salt,wild_berry,forest_mushroom,pine_cone_nut}`): mengisi `18–22 px` (`75–92%` kanvas), `9–14` warna diskrit tajam, cahaya konsisten kiri-atas, outline hangat `#2c170f`.
   - Aset Ivory HUD (`ivory_hud/ic_hud_*` `12×12`, `ic_title_*` `16×16`, `ivory_hp_crest` `18×18`): outline plum-charcoal `#1d1519`, emas tua bergradasi tajam, sangat serasi dengan bingkai batu-gading `StorybookStyleBox`.

> **Catatan Ketidaksinkronan Dokumentasi:** `docs/ART_BIBLE.md` (Bagian 4, baris 34) masih menuliskan *"Ikon item: `14×14 px`, latar `ui-parchment`"*. Pada kenyataannya di Godot 4.7.2, standar aktif sudah berevolusi ke **`24×24 px`** di atas slot gelap `ivory_slot_inset.png` (`26×26 px` di `InventoryMenu`), dan `ART_BIBLE.md` belum memiliki bab standar ikon yang diperbarui.

### 1.3 Audit 17 Titik Distorsi Skala Non-Integer di Layar UI Aktif

Pada game pixel art dengan filter `Nearest`, menampilkan gambar `24×24` di kotak `18×18` atau `14×14` memaksa GPU membuang baris/kolom piksel secara tidak merata, menyebabkan garis miring pecah, outline terputus-putus, dan siluet miring. Berikut peta lengkap titik distorsi yang terdeteksi langsung di kode/scene:

| Lokasi Kode / Scene | Node / Elemen | Ukuran Asli | Ukuran Tampil | Rasio Skala | Masalah & Saran Perbaikan |
| :--- | :--- | :---: | :---: | :---: | :--- |
| `hud.tscn` | `MenuIcon` (`grimoire_ic_menu`) | `48×42` (AA) | `~14×14` di `18×18` | `~0.33×` | **Blur anti-aliased!** Ganti dengan `ic_hud_menu.png` pixel `12×12` / `16×16` 1:1. |
| `hud.tscn` | `StarIcon` (`ic_hud_mp`) | `12×12` | `8×8` | `0.667×` | Bintang MP terpotong asimetris. Naikkan container ke `12×12` (1:1). |
| `hud.tscn` | `QuestIcon` (`ic_scroll`) | `8×8` | `9×9` | `1.125×` | 1 baris & kolom dobel. Ganti ikon `12×12` Ivory 1:1. |
| `hud.gd:838` | `MealBuffPlank` (`ic_meal_*`) | `24×24` | `12×12` | `0.50×` | 75% detail masakan hilang. Gunakan chip `16×16` atau ikon status `12×12` khusus. |
| `hud.gd:838` | `AstroBuffChip` (`ic_holy`) | `16×16` | `12×12` | `0.75×` | Piksel terpangkas acak. Gunakan ikon status bintang `12×12` 1:1. |
| `hud.gd:975` | `StatusEffectIcon` (`ic_fire/venom/nova`) | `16×16` | `10×10` | `0.625×` | Api/racun/es hancur jadi bercak. Buat `ic_status_{burn,poison,freeze}.png` `12×12` 1:1! |
| `inventory_menu.tscn` | `GoldIcon` (`ic_hud_coin`) | `12×12` | `7×7` | `0.583×` | Koin jadi tidak bulat. Ubah ke `12×12` (1:1). |
| `inventory_menu.tscn` | `WeaponIcon` (`ic_wpn_*`) | `24×24` | `14×14` | `0.583×` | Bilah pedang diagonal putus-putus. Ubah ke `16×16` mini atau `24×24` (1:1) di slot perlengkapan. |
| `inventory_menu.tscn` | `ArmorIcon` & `CharmIcon` | `24×24` | `12×12` | `0.50×` | Detail zirah & permata hancur. Ubah slot kanan perlengkapan ke `24×24` (atau mini-icon `16×16`). |
| `inventory_menu.tscn` | `DetailIcon` | `24×24` | `22×22` | `0.917×` | Hanya kurang 2 px dari 1:1! Naikkan `custom_minimum_size` ke `24×24`. |
| `shop_menu.tscn` | `CoinIcon` (`ic_hud_coin`) | `12×12` | `8×10` | `0.67×0.83` | Rasio non-persegi! Ubah ke `12×12` (1:1). |
| `journal_menu.tscn` | `SummaryIcon` (`ic_hud_coin`) | `12×12` | `9×9` | `0.75×` | Distorsi non-integer. Ubah ke `12×12` (1:1). |
| `journal_menu.gd:1007` | Kartu `icon_box_size` tertentu | `24×24` | `22×22` / `28×28` | `0.92×` / `1.17×` | Seragamkan `icon_box_size` kartu ke `24×24` (1:1). |
| `cooking_menu.gd:339,749` | `_detail_icon` & ikon daftar | `24×24` | `18×18` | `0.75×` | **Seluruh 16 ikon hidangan di CookingMenu terdistorsi `0.75×`!** Ubah ke `24×24` (1:1). |
| `quest_offer_modal.gd:450` | `_sub_icon` (`ic_scroll`/`ic_holy`) | `8×8` / `16×16` | `12×12` | `1.5×` / `0.75×` | Gunakan satu set ikon `12×12` 1:1. |
| `quest_offer_modal.gd:562` | `_title_icon` (`ic_scroll`/`ic_book`/`ic_sword_big`) | `8×8` / `16×16` | `14×14` | `1.75×` / `0.875×` | Naikkan ke `16×16` 1:1 (dan ganti `ic_scroll` `8×8` ke `16×16`). |
| `combo_style_drawer.gd:9` | Tombol Medali (`combo/*.png`) | `48×48` | `26×26` (isi `~20×20`) | `~0.42×` | Pose tubuh Arka `48×48` terlalu padat saat diperkecil ke `~20×20`; pertimbangkan `24×24` khusus emblem atau crop kepala-aksi `24×24` 1:1. |

### 1.4 Celah Konten, Orphan, & Fragmentasi Arsitektur Kode

1. **6 Masakan Tanpa Ikon Khusus (`CookingDatabase` = 16 resep, `ic_meal_*` = 10 file):**
   - Belum dibuat: `berry_pine_trailmix`, `forest_mushroom_skewer`, `mint_dew_infusion`, `coastal_clam_chowder`, `village_harvest_stew`, `lumina_wheat_loaf`.
   - **Bug inkonsistensi fallback:** `CookingMenu` (`cooking_menu.gd:22`) memakai `ic_meal_hearty_stew.png`, sedangkan `HudOverlay` (`hud.gd:30`) memakai `ic_meal_camp_tea.png` sehingga ikon masakan di buku resep berbeda dengan ikon buff yang muncul di HUD!
2. **4 Ikon Tempur Sudah Ada tapi Tidak Terhubung (0 Referensi):**
   - `ic_combat_arcane_nova.png`, `ic_combat_perfect_dodge.png`, `ic_combat_pierce_arrow.png`, `ic_combat_stagger.png` (lengkap dengan master `.aseprite` di `tools/art/ui/`). Potensial langsung dipasang di `JournalMenu` (tab Jurus/Gaya), tutorial tempur, atau chip feedback HUD.
3. **11 Aset UI/Ikon Lama Orphan (Bebas Direklamasi untuk Hemat `.pck`):**
   - Ikon (5): `grimoire_ic_heart.png`, `grimoire_ic_leaf.png`, `grimoire_ic_star.png`, `ic_menu.png`, `ivory_hud/ic_hud_hp.png`.
   - Chrome lama (6): `btn_round.png`, `btn_round_p.png`, `btn_round_big.png`, `btn_round_big_p.png`, `seal_close.png`, `ivory_hud/ivory_btn_normal.png`.
   - *(Catatan: `lumina_pixel.png` bukan orphan karena dipakai atlas font `lumina_pixel.fnt`.)*
4. **Arsitektur Resolusi Ikon Terpecah di 6 Tempat:**
   - 0% berkas `.tres` (`items/`, `weapons/`, `armors/`) menyimpan field `icon`.
   - Lookup ikon tersebar di `InventoryMenu.icon_for()`, `CookingMenu.MEAL_ICONS`, `HudOverlay._resolve_meal_icon()`, `SpellBar.ICONS`, `HudVectorIcon.TEX`, `JournalMenu` (`CLASS_*_ICON_TEX`), dan `homestead_gallery` (`WEAPON_ICON_PATHS`/`ARMOR_ICON_PATHS`).
   - **Rekomendasi Arsitektur:** Sentralisasi ke satu autoload/static helper **`IconRegistry`** (`godot/core/icon_registry.gd`) dengan API seragam `IconRegistry.for_item(id)`, `for_meal(id)`, `for_skill(id)`, `for_status(id)`, `for_class(id)`, `for_hud(key)` agar 0 duplikasi path, 0 mismatch fallback, dan mudah diaudit otomatis via skrip headless.

---

## Bagian 2 — Best Practice Desain Ikon Pixel Art RPG (`480×270`, Ivory HUD, PC & Android)

### 2.1 Matematika Resolusi & Tangga Ukuran Kanonis 3 Tingkat

Viewport dasar Legenda Lumina adalah **`480×270 px`** (rasio 16:9). Pada target perangkat nyata:
- **PC/Mac HD (`1280×720`)**: skala efektif `2.67×` (`24 px` -> `64 px` layar; `16 px` -> `43 px`; `12 px` -> `32 px`).
- **PC/Mac Full HD (`1920×1080`)**: skala efektif `4.0×` (`24 px` -> `96 px`; `16 px` -> `64 px`; `12 px` -> `48 px`).
- **Android 6.1–6.7" (`2400×1080`, `expand`)**: tinggi `270 px` terentang penuh ke `1080 px` (`4.0×`), sehingga **1 px game ≈ `1.33 dp`** pada layar ~400 dpi. Artinya:
  - Ikon `24×24` ≈ `32 dp` visual di dalam slot sentuh `26–36 px` (`35–48 dp`).
  - Ikon `16×16` ≈ `21 dp` visual — batas nyaman untuk jurus & tombol aksi sekunder.
  - Ikon `12×12` ≈ `16 dp` visual — batas minimum mutlak agar siluet ikon HUD/status tetap terbaca di bawah sinar matahari pada ponsel! Ikon `6×6`–`8×8` (`8–10 dp`) **terlalu kecil dan tidak terbaca** di Android.

Berdasarkan praktik terbaik RPG piksel modern (*Stardew Valley*, *Sea of Stars*, *Chained Echoes*, *Fields of Mistria*, *Eastward*) dan keterbatasan ruang `480×270`, Legenda Lumina sebaiknya mengunci **Tangga Ukuran Kanonis 3 Tingkat** (dan menghentikan semua ukuran ganjil `6×6`, `7×7`, `8×8`, `10×10`, `12×13`, `20×20`, `48×42`):

| Tier | Kanvas Baku | Area Isi Objek (BBox) | Margin Aman | Warna Diskrit | Penggunaan Wajib (1:1 Nearest) |
| :---: | :---: | :---: | :---: | :---: | :--- |
| **Tier S** | **`12×12 px`** | `10×10` – `12×12 px` | `0–1 px` | `5 – 8` warna | Ikon HUD inline (`coin`, `sun`, `moon`, `potion`, `mp`, `sta`, `menu`), chip **Status Buff/Debuff**, **Tab Menu**, **Marker Peta Benua**, **Keycap/Gamepad Glyph** mini. |
| **Tier M** | **`16×16 px`** | `12×12` – `14×14 px` | `1–2 px` | `6 – 10` warna | **SpellBar** (5 jurus), **QuickBar** menu, **Title Screen** tombol utama, tombol **TouchControls sekunder** (`30×30`: Roll, Skill, Heal, Interact), ikon header modal. |
| **Tier L** | **`24×24 px`** | `18×18` – `22×22 px` | `1–3 px` | `8 – 14` warna | **Inventory/Shop/Craft/Cooking** (Item, Senjata, Zirah, Jimat, Hidangan), **Emblem Kelas**, **Ikon Mekanik Tempur (`ic_combat_*`)**, & **AttackButton TouchControls (`40×40`)**. |

*(Pengecualian terukur: Medali khusus seperti `ivory_hp_crest` `18×18`, strip `npc_emotes` `15×15`/frame, dan potret `22×22` V2 yang berdiri di slot khusus 1:1.)*

### 2.2 Kontrak Outline, Palet, & Latar Ganda (Ivory Dark vs Perkamen)

Ikon Legenda Lumina harus tampil tajam di **dua latar yang kontras**:
1. **Slot Gelap Ivory (`ivory_slot_inset.png`, isi `#21191f` – `#2b2128`)** — dipakai di Grid Tas, SpellBar, HUD Buff Chip.
2. **Kertas Perkamen Hangat (`#f3e6cb` – `#e6d4b1`)** — dipakai di kartu Jurnal, Buku Resep, Toko, dan Modal Misi.

**Aturan Desain Wajib (*Lumina Icon Style Guide*):**
1. **Satu Warna Outline Induk Terpadu:**
   - Hindari `#000000` / `#060105` (terlalu keras) dan hindari outline warna pudar seperti `#506775` / `#49332e` (hilang kontras di perkamen & slot gelap).
   - **Standar Rekomendasi:**
     - **Ikon UI/HUD/Status/Tab/Glyph (`12×12` & `16×16`):** kunci outline **`#1d1519`** (Plum-Charcoal Ivory — 100% menyatu dengan `StorybookStyleBox` dan `ivory_hud/*`).
     - **Ikon Koleksi/Item/Equipment/Meal (`24×24`):** kunci outline **`#2c170f`** (Warm Espresso — mayoritas 75+ ikon sudah memakai warna ini, sangat hangat di atas perkamen). *(Atau bila ingin penyatuan total jangka panjang, geser `#2c170f` ke `#221518` agar hanya berjarak 5 nilai luminance dari `#1d1519`.)*
   - **Aturan Anti-Tenggelam di Slot Gelap (`#21191f`):** Untuk benda bermaterial gelap (zirah besi gelap, arang, jubah bayangan, panci hitam), WAJIB memberi **rim highlight 1 px** pada tepi dalam kiri-atas (warna logam/kain terang) agar siluetnya tidak larut ke dalam slot `#21191f`.
2. **Arah Cahaya & Hue-Shifting (Selaras `ART_BIBLE.md`):**
   - Cahaya mutlak dari **kiri-atas**. Bayangan bergeser ke arah sejuk (biru/ungu/teal gelap), sorotan bergeser ke arah hangat (kuning gading/krem).
   - Maksimal **3–4 tingkat nilai per material** (bayangan -> dasar -> terang -> sorotan spekular 1–2 px). Dilarang *pillow shading* (terang di tengah, gelap melingkari seluruh tepi secara simetris).
3. **Orientasi & Siluet Karikatur (*Black-Fill Silhouette Test*):**
   - **Senjata melee & tongkat (`ic_wpn_*`):** seragam diagonal **45° dari kiri-bawah (gagang) ke kanan-atas (ujung bilah/kepala)**; perbesar pelindung tangan (*crossguard*) & pangkal (*pommel*) agar langsung dibedakan dari tongkat.
   - **Busur (`hunter_bow`, `wind_longbow`):** sisakan *negative space* minimal `2–3 px` antara kayu busur dan tali busur.
   - **Botol & Ramuan:** bedakan siluet wadah berdasarkan fungsi — *Potion* (labu bulat klasik), *Hi-Potion* (labu berkaki/emas), *Ether* (botol kristal bersudut/tinggi), *Antidote* (botol bundar kecil bercabang), *Oil/Tonic* (botol persegi/leher lebar). Jangan hanya mewarnai ulang siluet botol yang sama!
   - **Bahan Mentah vs Hidangan Jadi:** bahan mentah selalu polos tanpa wadah; hidangan jadi selalu memakai mangkuk/piring/tusuk sate/cangkir + 1–2 piksel uap/kilau hangat agar langsung terbaca bedanya dalam sekejap.
4. **Aturan Anti-Distorsi Godot 4.7.2:**
   - Wajib `texture_filter = TEXTURE_FILTER_NEAREST`.
   - `TextureRect`: jika ukuran node sama dengan aset, gunakan `stretch_mode = STRETCH_KEEP_CENTERED` (`3`) atau `STRETCH_KEEP_ASPECT_CENTERED` (`5`) dengan `custom_minimum_size` **tepat `1×` atau `2×` ukuran asli**.
   - `Button`: matikan `expand_icon = false` (bawaan) agar ikon tampil tajam `1:1`; bila tombol harus lebih kecil, ganti aset ikonnya ke Tier yang tepat (`12×12` atau `16×16`), **jangan** memaksa `24×24` dengan `expand_icon = true`.

---

## Bagian 3 — Riset Ikon Aplikasi / Launcher (Android, macOS, & Identitas Brand)

### 3.1 Audit Kondisi Saat Ini

Berdasarkan pemeriksaan `godot/project.godot`, `godot/export_presets.cfg`, dan inspeksi visual langsung pada `godot/assets/icons/icon-512.png` (`512×512`, `101` warna) & `icon-192.png` (`192×192`, `107` warna):

1. **Android (`export_presets.cfg` baris 39–40):**
   - `launcher_icons/main_192x192="res://assets/icons/icon-192.png"` (untuk Android lama < API 26).
   - `launcher_icons/adaptive_foreground_432x432="res://assets/icons/icon-512.png"` — **SALAH FORMAT!** Layer *foreground* seharusnya berukuran `432×432 px` dengan latar **transparan**, bukan gambar kotak `512×512` opaque penuh!
   - `launcher_icons/adaptive_background_432x432` — **KOSONG!** Tanpa layer latar terpisah, efek paralaks OS Android rusak dan transisi masker tidak bersih.
   - `launcher_icons/adaptive_monochrome_432x432` — **KOSONG!** Pada Android 13–16 (*Material You Themed Icons*), ikon Legenda Lumina tidak akan mengikuti tema warna pengguna dan terlihat "asing" di layar beranda.
   - **Risiko Pemotongan Safe Zone (`66dp / 108dp`):** Pada kanvas `108dp` (`432 px`), hanya lingkaran tengah berdiameter **`66dp` (`264 px`, yaitu radius `30.5%` dari sisi atau margin aman `19.4%` di tiap tepi)** yang dijamin tidak terpotong oleh masker OEM (lingkaran Pixel, squircle Samsung, tetes air, kotak membulat). Pada `icon-512.png` saat ini, puncak kanopi Pohon Induk berada di **`y ≈ 9.4%`** dari tepi atas dan tangga kanan di **`x ≈ 68%` / `y ≈ 84%`** — artinya **bagian atas kanopi dan tepi bawah tangga PASTI terpotong** oleh masker lingkaran Android!
2. **macOS (`export_presets.cfg` baris 44–45):**
   - Preset macOS **belum mengatur `application/icon`**, sehingga jatuh ke `project.godot` `config/icon="res://assets/icons/icon-512.png"` (`512×512`).
   - Standar modern Apple macOS (Big Sur s.d. macOS 15/26) mewajibkan master **`1024×1024 px`** (diekspor sebagai `.icns` multi-resolusi `16..1024 px` atau PNG `1024×1024` dengan margin squircle ~`100 px` per sisi — atau kotak penuh tanpa pre-mask jika mengandalkan *Icon Composer* / masker sistem modern) agar tampil tajam di layar Retina 5K, Spotlight, dan Dock tanpa tampak terlalu besar/kotak keras dibanding aplikasi Mac lain.

### 3.2 Matriks Spesifikasi Aset App Icon Lintas Platform

| Platform / Target | Berkas yang Dibutuhkan | Ukuran (px) | Aturan Safe Zone & Latar |
| :--- | :--- | :---: | :--- |
| **Android Adaptive Foreground** | `godot/assets/icons/android_fg_432.png` | `432×432` | **Latar transparan.** Objek utama wajib 100% di dalam lingkaran pusat **`264×264 px`** (`66dp/108dp`), dengan detail penting nyaman di `240×240 px`. Tanpa *drop shadow* bawaan. |
| **Android Adaptive Background** | `godot/assets/icons/android_bg_432.png` | `432×432` | **100% opaque (tanpa alpha).** Gradien langit senja/pagi hangat + cahaya halus atau tekstur batu-emas Lumina; boleh memenuhi tepi penuh. |
| **Android Adaptive Monochrome** | `godot/assets/icons/android_mono_432.png` | `432×432` | Siluet 1-warna putih murni (`#ffffff`) berlatar transparan di dalam lingkaran `264×264 px` (untuk *Android 13+ Themed Icons*). |
| **Android Legacy & Play Store** | `icon-192.png`, `play_store_512.png` | `192×192`, `512×512` | Persegi penuh **tanpa sudut membulat buatan** (Google Play & launcher memotong otomatis). |
| **macOS App Bundle** | `godot/assets/icons/lumina_macos.icns` (dari master `1024×1024`) | `16, 32, 64, 128, 256, 512, 1024` | Master `1024×1024 px` sRGB, pixel art di-upscale **integer bersih** (mis. `64×64` × `16` = `1024×1024` atau `128×128` × `8` = `1024×1024`, Nearest) dengan ruang napas squircle rapi (`824×824` isi inti bila pre-shaped `.icns`). |
| **Godot Project / Windows** | `icon-512.png` + `lumina_win.ico` | `512×512` / `16..256` | Konsisten dengan desain master `1024×1024`. |

### 3.3 Tiga Pilihan Arah Konsep App Icon Legenda Lumina

- **Opsi A (Direkomendasikan) — *Pohon Induk Lumina & Lentera Bintang (Pixel Art Master `64×64` -> Integer Upscale)*:**
  Mempertahankan simbol paling ikonik dari `icon-512.png` (Rumah Pohon Induk Desa Lumina), tetapi **dikomposisi ulang khusus untuk ikon**: Pohon Induk dipusatkan nyaman di lingkaran `66dp` (dengan margin atas-bawah lega `21%`), diperkaya pancaran cahaya kuning hangat dari jendela/lentera + bintang 4-ujung Lumina di puncak langit biru-fajar, serta latar langit-bukit terpisah penuh di `android_bg_432.png`. Keunggulan: langsung mudah dikenali di ukuran sekecil `32×32 px`, otentik dengan *art direction* pixel art game, dan siluet pohonnya sangat kuat untuk versi `monochrome` Android 13+!
- **Opsi B — *Medalion Crest Lumina (Ivory & Aged Gold)*:**
  Mengadaptasi `title_crest_lumina.png` + bilah pedang & kristal cahaya di dalam perisai plum-emas `#1d1519` / `#e8c675`. Sangat elegan dan serasi dengan Ivory HUD, tetapi agak generik dibanding ratusan ikon RPG fantasi lain di Play Store.
- **Opsi C — *Siluet Arka Menatap Pohon Induk*:**
  Narasi kuat (petualangan), namun terlalu ramai detail saat diperkecil ke ukuran `48×48` di laci aplikasi Android.

---

## Bagian 4 — Riset Ikon Fungsional Khusus

### 4.1 Status Efek Tempur & Buff (`StatusEffects` & `HudOverlay`)

**Kondisi Saat Ini:**
- `StatusEffects` (`godot/core/status_effects.gd`) mendefinisikan 3 debuff tempur (`poison`, `freeze`, `burn`), sementara pemain juga memiliki buff aktif (`meal`, `rested`, `astro`, `fire_blade_oil`, `dew_moss_tonic`).
- Di `hud.gd`, debuff meminjam ikon jurus `16×16` (`ic_fire`, `ic_venom`, `ic_nova`) lalu diperas ke **`10×10` (`0.625×`)** di sebelah teks `"RACUN 6s"`, dan buff `meal` (`24×24`) / `astro` (`16×16`) diperas ke **`12×12`**.
- Di atas kepala musuh (`enemy_base.gd`), status tempur hanya terlihat lewat tint warna sprite — belum ada ikon status mini.

**Standar Rekomendasi (Shape + Color Coding, `12×12 px` 1:1):**
1. **Bahasa Bentuk Wajib (Aksesibel Buta Warna):**
   - **Buff (Positif):** bingkai/bentuk **bulat atau perisai membulat**, nada hijau zamrud / emas hangat / biru langit, arah motif **menghadap ke atas**.
   - **Debuff (Negatif):** bingkai/bentuk **segitiga terbalik / wajik tajam / bergerigi**, nada merah-jingga / ungu-toksik / sian-es tajam, arah motif **menghadap ke bawah atau retak**.
2. **Usulan Set Kanonis `ic_status_*.png` (`12×12 px`, outline `#1d1519`, 6–8 warna, tampil 1:1 tanpa scaling):**
   - Debuff: `ic_status_burn.png` (lidah api jingga di bingkai bergerigi), `ic_status_poison.png` (tetes toksik hijau-ungu), `ic_status_freeze.png` (kristal salju tajam biru-es), `ic_status_stagger.png` (bintang retak emas — atau integrasikan `ic_combat_stagger.png` di HUD bos).
   - Buff: `ic_status_meal.png` (mangkuk hangat beruap — ganti downscale `24→12`!), `ic_status_rested.png` (bintang-bulan nyaman), `ic_status_astro.png` (bintang 4-ujung emas murni `12×12`), `ic_status_blade_oil.png` (bilah menyala api), `ic_status_ward.png` (perisai embun/ketahanan).
3. **Timer Overlay:** Daripada memanjangkan pill teks `"RACUN 6s · BAKAR 4s"` yang memakan lebar HUD `480×270`, gunakan chip `16×16` (`12×12` ikon 1:1 + sapuan *clock-wipe* atau angka detik mungil `5–6 px` di sudut kanan-bawah).

### 4.2 Penanda Peta Benua & Minimap (`WorldMapCanvas` & `MinimapHud`)

**Kondisi Saat Ini:**
- `MinimapHud` (`56×56 px`, `minimap_hud.gd:872-912`): semua marker digambar prosedural — POI/peti = kotak sian `2×2`, portal = kotak biru `2×2`, NPC = kotak emas/hijau `2×2`, musuh = kotak merah `2×2`, bos/pin/wayfinder = wajik `5×5`. Karena 4 kategori memakai bentuk kotak `2×2` yang identik, pembedaan **100% bergantung warna** (sulit bagi pemain buta warna merah-hijau / biru-sian).
- `WorldMapCanvas` (`world_map_canvas.gd:1300-1578`): 6 Landmark (`draw_rect` kotak krem), 4 jenis POI (`shrine` wajik, `camp` kotak oranye `5×5`, `runestone` kotak vertikal `5×6`, `ritual` lingkaran `2.8 px`), pin kustom (bendera poligon), emas gugur (wajik), serta 7 armada niaga & suar pantai (`BoatRescueBeacon`) semuanya digambar prosedural. Hanya potret NPC yang memakai tekstur (`V2Portrait`).

**Standar Rekomendasi (Atlas Ikon Kartografi Pixel Art):**
1. **Minimap (`56×56 px`) — Mikro-Siluet `5×5` s.d. `7×7`:**
   Tetap ringan agar tidak memenuhi kanvas `56×56`, tetapi bedakan **bentuknya**:
   - Pemain: panah arah putih-emas (`5×5`, sudah bagus).
   - Portal/Pintu: lengkungan gerbang mini (`5×5`, bukan kotak sama seperti peti).
   - Peti/POI: silang/plus kecil `+` (`5×5` sian-emas).
   - NPC Kunci: bintang/tanda `!` mini (`5×5` emas).
   - Musuh: titik bulat `3×3` merah; Bos: mahkota/tengkorak `7×7` merah-emas.
2. **Peta Benua (`WorldMapCanvas`) — Atlas `map_markers_12.png` (`12×12 px` per ikon, outline `#1d1519`):**
   - `marker_village` (atap rumah), `marker_city` (menara gerbang), `marker_camp` (api unggun), `marker_shrine` (kristal bercahaya), `marker_runestone` (batu prasasti), `marker_cave` (mulut gua), `marker_cart` (gerobak kafilah), `marker_boat` (perahu layar/dayung), `marker_beacon_alert` (suar darurat `!` merah-emas), `marker_pin` (bendera merah), `marker_lost_gold` (kantong emas bercahaya), `marker_quest_main` (wajik bintang emas), `marker_quest_side` (seru perak-biru).
   - Keuntungan: Peta Benua langsung terasa seperti **peta fantasi kartu/atlas profesional** (*Octopath Traveler* / *Sea of Stars*), jauh lebih mudah dibaca tanpa harus membaca legenda teks, dan 100% aksesibel buta warna.

### 4.3 Kontrol Sentuh & Glyph Input (Keyboard / Gamepad)

**Kondisi Saat Ini:**
- **TouchControls (`touch_controls.tscn` & `touch_controls.gd`):**
  - `AttackButton` = `40×40 px` (≈ `53 dp` di Android, lulus target sentuh >= `48 dp`!) tetapi ikonnya `ic_sword_big.png` **`16×16`** dan statis (tetap pedang meski Arka memegang Busur atau Tongkat Sihir!).
  - `RollButton`, `SkillButton`, `HealButton`, `InteractButton` = `30×30 px` (≈ `40 dp` — sedikit di bawah rekomendasi ideal `44–48 dp`; pertimbangkan naik ke `32×32 px` atau perluas hitbox sentuh +2 px di tiap sisi).
  - **Anomali besar:** `HealButton (30×30)` memakai `ic_item_potion.png` (**`24×24`**), sementara `AttackButton (40×40)` memakai **`16×16`**! Akibatnya ikon botol obat terlihat lebih besar dan lebih mencolok daripada tombol serang utama!
- **Prompt Keyboard & Controller (`hud.gd:1512`, `inventory_menu.tscn:322`, `shop_menu.tscn:105`):**
  - Seluruh petunjuk kontrol masih berupa string teks mentah `[E]`, `[A]`, `[Q/E]`, `[W/S]`, `[Esc]`. `HudOverlay.device_prompt()` hanya mengganti `[E]` -> `[A]` saat gamepad aktif (belum membedakan PlayStation `✕`/`◯`/`△`/`□`, Xbox `A`/`B`/`X`/`Y`, dan Nintendo `B`/`A`/`Y`/`X`).

**Standar Rekomendasi:**
1. **Hierarki Ikon TouchControls yang Benar:**
   - **`AttackButton (40×40)` -> ikon `24×24` dinamis** mengikuti tipe senjata aktif: `ic_touch_atk_sword.png`, `ic_touch_atk_greatsword.png`, `ic_touch_atk_bow.png`, `ic_touch_atk_staff.png` (semuanya `24×24`, outline `#1d1519`, kontras tinggi di atas tombol merah `ivory_touch_attack.png`).
   - **Tombol Sekunder (`30×30` / `32×32`) -> seragam `16×16`:** buat `ic_touch_heal_16.png` (`16×16`, 1:1) menggantikan `ic_item_potion.png` (`24×24`), serta poles `ic_roll`, `ic_talk` (adaptif: gelembung bicara / tangan petik / peti / pintu sesuai konteks interaksi!), dan 5 `ic_skill` agar semuanya beroutline `#1d1519` tajam.
2. **Atlas Glyph Input `input_glyphs_12.png` (`12×12` & `16×12` untuk tombol lebar seperti `Esc`/`Tab`/`LB`/`RB`):**
   - 3 baris keluarga tombol: (a) **Keycap Ivory** (`E`, `Q`, `Tab`, `Esc`, `Shift`, `Space`, `1–5`, `WASD`), (b) **Xbox Colored/Ivory** (`A` hijau, `B` merah, `X` biru, `Y` kuning, `LB`/`RB`/`LT`/`RT`), (c) **PlayStation** (`×`, `○`, `□`, `△`, `L1`/`R1`/`L2`/`R2`).
   - Dirender sebaris di `PromptPanel` & footer menu (`RichTextLabel` `[img]` atau komponen `InputGlyphBadge`), langsung mendeteksi nama perangkat dari `Input.get_joy_name(0)`.

### 4.4 Ikon Tab Menu, QuickBar, & Penanda Overhead NPC

**Kondisi Saat Ini:**
- **Tab Menu (`InventoryMenu`, `JournalMenu`, `ShopMenu`, `ActivityMenu`):** 100% tab masih hanya teks (`Barang`, `Senjata`, `Zirah`, `Jimat`; `Kisah`, `Misi`, `Jurus`, `Kerajinan`, `Bestiari`; `Beli`, `Jual`).
- **QuickBar (`hud.tscn:493-545`):** memakai 6 ikon `16×16` (`ic_book`, `ic_bag`, `ic_holy`, `ic_roll`, `ic_map`, `ic_gear`) dengan `expand_icon = true` di tombol `84×20` (berpotensi terkompresi vertikal jika margin tombol > 2 px) — dan `ic_roll` (ikon guling tempur!) dipakai ulang sebagai ikon tab **Aktivitas**, yang semantiknya kurang tepat!
- **Badge Overhead NPC (`npc.gd:2810`):** `_role_badge` saat ini adalah node `Label` teks (`"!"`, `"?"`, `"i"`) di dalam pill StyleBox, bukan ikon piksel.

**Standar Rekomendasi:**
1. **Set Ikon Tab Mini (`12×12 px`, outline `#1d1519`, 1:1):**
   - Tas: `ic_tab_items` (kantong), `ic_tab_weapons` (pedang), `ic_tab_armors` (perisai), `ic_tab_charms` (cincin/bintang).
   - Jurnal: `ic_tab_story` (buku), `ic_tab_quests` (gulungan), `ic_tab_skills` (kilat/bintang), `ic_tab_craft` (palu-paron), `ic_tab_bestiary` (tengkorak/jejak monster).
   - Toko & Aktivitas: `ic_tab_buy` (koin masuk), `ic_tab_sell` (kantong koin), `ic_quick_activity` (`16×16`, pancing/kompas petualang menggantikan `ic_roll` di QuickBar!).
2. **Spritesheet Badge Overhead Dunia (`world_npc_badges.png`, `12×12 px` × 6 frame):**
   - `!` Emas (Misi Utama tersedia), `?` Emas (Misi siap serah), `!` Perak/Biru (Misi Sampingan / Warta), Kantong Koin (Pedagang/Toko), Palu (Pandai Besi / Tempa), Gerobak (Pos Kafilah). Jauh lebih ikonik di atas karakter V2 dibanding huruf teks `Label`!

---

## Bagian 5 — Peta Jalan Eksekusi & Gerbang Kualitas (*Icon QC Gate*)

### 5.1 Roadmap 4 Fase (Siap Eksekusi Bertahap)

| Fase | Prioritas | Ruang Lingkup Pekerjaan | Status & Dampak Utama |
| :--- | :---: | :--- | :--- |
| **Fase 1: Higienitas & Perbaikan P0** | **P0** | (1) Gambar ulang `ic_item_carrot.png` di Aseprite; (2) Ganti `grimoire_ic_menu.png` blur dengan `ivory_hud/ic_hud_menu.png` (`12×12`); (3) Buat `ivory_hud/ic_hud_moon.png` (`12×12`) & pensiunkan `HudVectorIcon` `6–7 px`; (4) Perbaiki 17 titik non-integer scaling ke `1:1`; (5) Hapus 14 orphan lama & bersihkan semi-alpha `combo_pasang.png` / `combo_sabit.png`. | **SELESAI** — Seluruh HUD & menu **100% piksel tajam (0 semi-alpha)**. |
| **Fase 2: Kelengkapan Konten & `IconRegistry`** | **P1** | (1) Buat 6 ikon `ic_meal_*.png` (`24×24`, lengkap 16/16); (2) Bangun **`godot/core/icon_registry.gd`** + sinkronkan fallback; (3) Seimbangkan `TouchControls` (Attack `24×24` adaptif 4 senjata + `ic_touch_heal_16.png` `16×16`) + `ic_quick_activity.png` (`16×16`). | **SELESAI** — 0 ikon hilang, 0 duplikasi path, tombol sentuh seimbang. |
| **Fase 3 (Non-App): Penyatuan Era Gen-1 & `ic_combat_*`** | **P2** | (1) Redraw **14 ikon `24×24` kerdil/Gen-1 datar** (`cabbage`, `cloud_fiber`, `dewdrop_core`, `dew_moss_tonic`, `fine_sand`, `moss_spore`, `pebble_shard`, `starter_sword`, `steel_sword`, `cloth_tunic`, `leather_vest`, `stone_armor`, `swamp_catfish_broth`, `swamp_amulet`) ke standar Era 3 (`18–22 px` bbox, `8–12` warna, outline `#2c170f`); (2) Integrasikan **4/4 `ic_combat_*`** ke bagian *Teknik Tempur Inti* di `JournalMenu` (`24×24` 1:1); (3) Delegasikan `InventoryMenu.icon_for()` ke `IconRegistry`; (4) Perbarui `docs/ART_BIBLE.md`. *(Paket App Icon Android/macOS ditunda sesuai arahan pemilik.)* | **SELESAI (Non-App)** — Seluruh grid Tas, Zirah, Senjata, Jimat, & Masakan seragam Era 3; `0` ikon `ic_combat_*` yatim. |
| **Fase 4: Ikon Fungsional Khusus** | **P3** | (1) Set `ic_status_*.png` (`12×12`, buff bulat vs debuff bergerigi) + `ic_hud_scroll.png`; (2) **11 ikon tab menu `12×12`** (`tabs/ic_tab_*.png`) terpasang di `InventoryMenu`, `JournalMenu`, & `ShopMenu`; (3) **13 ikon kartografi `12×12`** (`map/map_*.png`) terpasang 1:1 di `WorldMapCanvas` + bentuk aksesibel buta warna (`+`, `∩`, `◆`, kotak 3×3) di `MinimapHud`; (4) Spritesheet overhead NPC **`world_npc_badges.png`** (`72×12`, 6 frame) menggantikan teks `Label` di `NpcActor`; (5) **6 glyph input `12×12`/`16×12`** (`ivory_hud/ic_{key_e,pad_a,pad_cross,key_q,key_tab,key_esc}.png`) terpasang di `HudOverlay` `PromptPanel` adaptif Keyboard/Xbox/PlayStation. | **SELESAI** — Peningkatan besar keterbacaan UX, aksesibilitas buta warna, & *polish* JRPG komersial di `480×270`. |
| **Fase 4+: Pelengkap Total Ikon In-Game** | **P3** | (1) **4 ikon status baru `12×12`** (`ic_status_{stagger,rested,blade_oil,ward}.png`) terpasang di `HudOverlay` (`RestedBuffChip`, `BladeOilBuffChip`, `WardBuffChip`) & badge status musuh `12×12` 1:1 di `EnemyStatusVfx` / `EnemyBase` (goyah, bakar, racun, beku); (2) **Redraw 14 sisa ikon `24×24` Era-1 & outline non-standar** (`iron_chainmail`, `iron_spear`, `mila_ribbon`, `bread_mila`, `ember_gel`, `grilled_fish`, `honey`, `jelly`, `pelt`, `wood`, `ember_spice_broth`, `honey_fish`, `coastal_clam`, `river_mint`); (3) **Redraw 13 ikon inti UI/Jurus/Era-0** (`ic_{bag,book,gear,map,talk,fire,venom,nova,lock,scroll,potion}` `16×16` & `ic_{compass,coin}` `12×12`, 0 sisa `#060105` / `<12 px`); (4) **Glyph `Q`/`E`/`TAB`/`ESC`** terpasang 1:1 pada `HintGlyphRow` di `InventoryMenu`, `JournalMenu`, & `ShopMenu` (+ shortcut `KEY_TAB`). | **SELESAI** — **0 ikon Era-0**, **0 `24×24` flat/outline belang**, **0 semi-alpha** across seluruh ekosistem ikon in-game. |

### 5.2 Daftar Cek Wajib Sebelum Ikon Baru Masuk Game (*Icon QC Gate*)

Setiap ikon baru yang dibuat di Aseprite MCP (`tools/art/ui/*.aseprite` -> `godot/assets/art/ui/*.png`) wajib lulus 7 syarat berikut sebelum digabung:

1. **Kanvas Kanonis:** Hanya `12×12`, `16×16`, atau `24×24 px` (kecuali App Icon / Emote / Medali khusus).
2. **Proporsi & Pusat Optik:** Fill ratio `75–92%` (`18–22 px` di `24×24`, `12–14 px` di `16×16`, `10–12 px` di `12×12`), penyimpangan pusat `< 1.5 px`.
3. **0 Semi-Alpha & Palet Tajam:** `analyze_colors` Aseprite MCP wajib menunjukkan **0 piksel semi-transparan** (`alpha` hanya `0` atau `255`) dan jumlah warna sesuai Tier (`5–8` / `6–10` / `8–14`).
4. **Outline Konsisten:** `#1d1519` (HUD/UI/Status/Tab/Peta/Glyph) atau `#2c170f` (Item/Senjata/Zirah/Jimat/Hidangan); 0 outline `#000000` atau warna abu pudar; objek gelap wajib punya rim highlight kiri-atas 1 px.
5. **Uji Siluet & Nilai (Black-Fill + Grayscale):** Bentuk terbaca instan dalam siluet hitam solid dan kontras terang-gelap tetap jelas dalam skala abu-abu di atas slot `#21191f` **dan** perkamen `#f3e6cb`.
6. **Render 1:1 Tanpa Skala Pecahan:** Terpasang di `TextureRect` / `Button` pada ukuran tepat `1×` (atau `2×` integer) dengan `TEXTURE_FILTER_NEAREST`, `Lossless`, `Mipmaps Off`.
7. **Terdaftar di Sumber Tunggal & `.import` Terverifikasi:** Jalankan `--headless --path godot --import --quit` dan cek visual offline (Self-Review Gate).
