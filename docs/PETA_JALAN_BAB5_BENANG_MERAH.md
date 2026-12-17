# Peta Jalan Bab 5 & Matriks Konsekuensi 3 Benang Merah

> **Status Dokumen:** Kanon Teknis & Desain Aktif (Godot 4.7.2 — Okta-Quest 8/8)  
> **Cakupan:** Peta penuh percabangan **Okta-Quest 8 Graf `.quest`** (3 Benang Merah BM1 × BM2 × BM3 = **18 Profil Kondisi Benua Lumina** + 5 Misi Lanjutan Kota/Akademi/Istana/Balai Pemburu/Kuil = **18 Flag Cabang Kanonik** mencakup **15/15 Tokoh Pilar + Balai Tapak Senja + Kuil/Katedral**), proyeksi dampak ekonomi regional (`WorldEconomySim`, **16 flag ekonomi** / `6.664` uji nol-flip), reaksi **17/17 database (`306/306` slot)**, **5/5 UI (`22/22` sikap)**, serta **76/76 NPC `.dialogue` (`536` cabang reaksi, pure ASCII)**.  
> **Prinsip Cerita:** Politik abu-abu dan realistis — tidak ada pilihan "sempurna tanpa harga". Setiap keputusan menyelesaikan satu krisis sambil memicu konsekuensi ekonomi, ekologi, atau sosial di wilayah lain.

---

## 1. Kesiapan Teknis Okta-Quest 8/8 di Proyek

Seluruh infrastruktur naratif dan 8 graf misi telah terpasang dan lulus verifikasi headless 7-lapis (`godot/tools/verify_narrative_and_buildings.gd` -> `VERIFY_ALL_PASS`):

| Misi / Benang Merah | ID Quest & Berkas `.quest` | Berkas `.dialogue` Cabang | Gerbang `story_stage` | Struktur Graf |
| :--- | :--- | :--- | :---: | :--- |
| **#1 · BM1 — Pajak & Pangan** (*Karung Tak Bernomor*) | `bm1_karung_tak_bernomor` · `godot/data/quests_weaver/karung_tak_bernomor.quest` | `godot/data/dialogues/dm/quests/bm1_karung_tak_bernomor.dialogue` | `>= 17` | **42 node, 48 koneksi**, 3 petunjuk paralel (`Prapti`, `Prawira`, `Kota Bawah`), `SwitchNode` **3 cabang (A / B / C)** |
| **#2 · BM2 — Rantai Serpihan Kristal** (*Tapal di Jalan Sunyi*) | `bm2_rantai_kristal` · `godot/data/quests_weaver/tapal_jalan_sunyi.quest` | `godot/data/dialogues/dm/quests/bm2_tapal_jalan_sunyi.dialogue` | `>= 17` | **49 node, 55 koneksi**, 3 bukti paralel (`Draf Kontrak` Galih, `Jalan Tikus` Mahesa, `Buku Gerbang` Bratasena), `SwitchNode` **3 cabang (A / B / C)** |
| **#3 · BM3 — Rahasia Segel & Ekologi** (*Akar & Dermaga*) | `bm3_segel_ekologi` · `godot/data/quests_weaver/akar_dan_dermaga.quest` | `godot/data/dialogues/dm/quests/bm3_akar_dan_dermaga.dialogue` | `>= 15` | **41 node, 44 koneksi**, 2 bukti paralel (`Uji Sampel` Kinanti di `kakademi`, `Sidak Dermaga` Pandu & Soraya di `desa_pesisir`), `SwitchNode` **2 cabang (A / B)** |
| **#4 · Misi Kota** (*Nota di Balik Cap Kuningan*) | `bm_nota_cap_kuningan` · `godot/data/quests_weaver/nota_cap_kuningan.quest` | `godot/data/dialogues/dm/quests/bm_nota_cap_kuningan.dialogue` | `>= 17` | **39 node, 41 koneksi**, investigasi paralel Balai Dewan (`Widya`), Gerbang (`Bratasena`), & Pasar (`Prawira`), `SwitchNode` **2 cabang (A / B)** |
| **#5 · Misi Akademi–Istana** (*Buku Data Tandingan*) | `bm_buku_tandingan` · `godot/data/quests_weaver/buku_tandingan.quest` | `godot/data/dialogues/dm/quests/bm_buku_tandingan.dialogue` | `>= 17` | **42 node, 44 koneksi**, investigasi paralel sampel lentera (`Kinanti`, `Seno`) & catatan Benua Timur (`Soraya`, `Nirmala`, `Cakra`), `SwitchNode` **2 cabang (A / B)** |
| **#6 · Misi Istana** (*Beban Gerbang Sendaru*) | `bm_gerbang_sendaru` · `godot/data/quests_weaver/gerbang_sendaru.quest` | `godot/data/dialogues/dm/quests/bm_gerbang_sendaru.dialogue` | `>= 17` | **41 node, 43 koneksi**, investigasi paralel Garnisun & Neraca (`Gandewa`, `Dananjaya`) serta Istana & Peta (`Cakra`, `Ksatria Wira`), `SwitchNode` **2 cabang (A / B)** |
| **#7 · Misi Balai Pemburu** (*Sumpah Balai Tapak Senja*) | `bm_balai_tapak_senja` · `godot/data/quests_weaver/balai_tapak_senja.quest` | `godot/data/dialogues/dm/quests/bm_balai_tapak_senja.dialogue` | `>= 17` | **41 node, 43 koneksi**, jalur paralel (`Tantri+Lingga` vs `Dirga+Lintang`) + musyawarah `Ketua Baskara` & `Kapten Bratasena`, `SwitchNode` **2 cabang (A / B)** |
| **#8 · Misi Kuil & Katedral** (*Lentera Kuil di Atas Retakan*) | `bm_lentera_kuil_retakan` · `godot/data/quests_weaver/lentera_kuil_retakan.quest` | `godot/data/dialogues/dm/quests/bm_lentera_kuil_retakan.dialogue` | `>= 15` | **41 node, 43 koneksi**, jalur paralel (`Pendeta Elian + Pertapa Sura + Penjaga Nila` vs `Uskup Vaelen + Rektor Seno`), `SwitchNode` **2 cabang (A / B)** |

- **Total Okta-Quest (15/15 Tokoh Pilar + Balai Pemburu Tapak Senja + Kuil/Katedral):** **336 node, 361 koneksi, `validation_errors = 0`**, terhubung ke `LuminaQuestBridge` (sinkron `8/8` switch `VERDICT_EVENT_MAP`, prefiks `kuil_` + `balai_` + 10 prefiks lama, & `22/22` event bond `qw_bond_*` termasuk `npc_uskup_vaelen`), `LuminaQuestInventoryAdapter`, dan `LuminaQuestKillAdapter` (`godot/addons/quest_weaver/quest_registry.tres` & `quest_weaver_settings.tres` tersanitasi; lihat [`AUDIT_KESIAPAN_RUNTIME_HEXA_QUEST.md`](AUDIT_KESIAPAN_RUNTIME_HEXA_QUEST.md) & [`MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md`](MATRIKS_KONSEKUENSI_14_FLAG_HEXA_QUEST.md)).

---

## 2. Bedah Cabang, Flag Aktual, & Efek Langsung per Benang Merah

### 2.1 BM1 — Pajak & Pangan (*Karung Tak Bernomor*)
- **Flag Alur:** `ktb_started`, `ktb_ready_for_verdict`, `ktb_choice_selected`, `ktb_branch_choice`, `ktb_outcome`, `ktb_done`.
- **3 Cabang Keputusan:**
  - **BM1-A (Lapor Resmi ke Istana / Audit Pajak):** Flag `bm1_pajak_ditinjau_istana` (`ktb_scope_opsi_a`). Pajak `desa_pertanian` diaudit Istana dan praktik penimbunan tercatat; namun jangka pendek pengawasan gerbang ketat sehingga jalur informal ke `kbawah` terhambat.
  - **BM1-B (Kompromi Kuota Dewan & Serikat):** Flag `bm1_kuota_kompromi_aktif` (`ktb_scope_opsi_b`). Wakil Dewan Widya dan Saudagar Prawira menyepakati kuota pasokan berimbang; harga pangan kota stabil dan kuli pasar aman, tetapi margin petani tetap tertekan.
  - **BM1-C (Buka Jalur Pangan Langsung ke Kota Bawah):** Flag `bm1_jalur_pangan_terbuka` (`ktb_scope_opsi_c`). Bu Prapti dan Kang Jati mengalirkan gandum langsung ke Dapur Umum `kbawah`; rakyat bawah terselamatkan, tetapi Serikat & Istana memperketat razia pajak.

### 2.2 BM2 — Rantai Serpihan Kristal (*Tapal di Jalan Sunyi & Tinta di Atas Kontrak*)
- **Flag Alur:** `bm2_started`, `bm2_clue_klausul`, `bm2_clue_jalan_tikus`, `bm2_clue_manifes`, `bm2_ready_for_verdict`, `bm2_verdict_selected`, `bm2_branch_choice`, `bm2_outcome`, `bm2_done`.
- **3 Cabang Keputusan:**
  - **BM2-A (Kontrak Terbatas Galih & Amankan Kuda Mahesa):** Flag `bm2_kontrak_galih_aktif`, `bm2_forest_scavengers_spawn` (`bm2_scope_opsi_a`). Stok kios desa pulih dan kandang `desa_ternak` selamat, tetapi pengumpul luar bermunculan di pinggiran hutan.
  - **BM2-B (Bongkar Klausul & Segel Jalan Tikus via Bratasena):** Flag `bm2_jalur_tikus_disegel`, `bm2_galih_fined` (`bm2_scope_opsi_b`). Penyelundupan kristal koridor timur dipotong tegas oleh Kapten Bratasena; hutan aman, tetapi Galih kena denda makelar dan `desa_ternak` diaudit ketat.
  - **BM2-C (Tandai Peti Gelap & Lacak Pemesan Istana):** Flag `bm2_peti_bertanda_dilacak`, `bm2_dananjaya_evidence` (`bm2_scope_opsi_c`, termasuk `KILL slaver x2`). Arka membongkar jejak kuota bayangan hingga meja Bendahara Dananjaya; Kinanti & Bratasena mendapat bukti strategis, namun preman Serikat membalas keras.

### 2.3 BM3 — Rahasia Segel & Ekologi (*Akar yang Terlalu Cepat Dipetik & Lentera di Ujung Dermaga*)
- **Flag Alur:** `bm3_started`, `bm3_clue_akademi`, `bm3_clue_timur`, `bm3_ready_for_verdict`, `bm3_verdict_selected`, `bm3_branch_choice`, `bm3_outcome`, `bm3_done`.
- **2 Cabang Keputusan:**
  - **BM3-A (Sita Keras & Lindungi Segel Lokal):** Flag `bm3_ekologi_pulih_keras`, `bm3_glass_supply_cut` (`bm3_scope_opsi_a`). Lereng `desa_rempah` & pendar teluk `desa_pesisir` pulih cepat karena kebocoran kristal lokal dihentikan; namun makelar memutus pasokan botol kaca & baja/obat Benua Timur menyusut.
  - **BM3-B (Jatah Bergilir, Obati Ibu Buruh, & Salin Manifes Timur):** Flag `bm3_manifes_timur_terbuka`, `bm3_serikat_warehouse_leaked` (`bm3_scope_opsi_b`, serah `2 herb`). Buruh miskin tertolong, gudang penimbunan Serikat terbongkar, dan Akademi mendapat data gejala Benua Timur; namun 2 peti kristal terlanjur berlayar dan pemulihan ekologi lebih lambat.

### 2.4 Lima Misi Lanjutan Okta-Quest (Melengkapi 15/15 Tokoh Pilar + Balai Pemburu + Kuil/Katedral & 18 Flag Cabang)
- **Misi #4 — *Nota di Balik Cap Kuningan* (`bm_nota_cap_kuningan`):**
  - **M4-A (`bm_nota_widya_diam`):** Kembalikan nota diam-diam ke Wakil Dewan Widya — gaji penjaga gerbang & subsidi gandum cair, tetapi 1 peti kristal bercap kuningan lolos.
  - **M4-B (`bm_nota_bratasena_buka`):** Bongkar klausul bersama Kapten Bratasena — peti gelap terhenti di gerbang & aturan tegak, tetapi Serikat Dagang Prawira membekukan pinjaman darurat Balai Dewan sementara.
- **Misi #5 — *Buku Data Tandingan* (`bm_buku_tandingan`):**
  - **M5-A (`bm_buku_publikasi_terbuka`):** Publikasi terbuka bersama Kinanti & Pangeran Cakra — data paku segel & tukar catatan Benua Timur transparan bagi peneliti dan warga Kota Bawah, tetapi memicu kepanikan belanja sementara di Pasar Raya.
  - **M5-B (`bm_buku_protokol_terkendali`):** Protokol terkendali bersama Rektor Seno & Ratu Wali Nirmala — ketertiban pasar terjaga & riset gabungan berjalan senyap, tetapi warga bawah dibiarkan gelap dan Kinanti memantau mandiri.
- **Misi #6 — *Beban Gerbang Sendaru* (`bm_gerbang_sendaru`):**
  - **M6-A (`bm_sendaru_reformasi_cakra`):** Reformasi wajib militer sukarela & audit barak Pangeran Cakra — lima desa bebas tarik paksa & transparansi anggaran berjalan, tetapi kesiapan barak Benteng Sendaru sempat menipis.
  - **M6-B (`bm_sendaru_pasokan_gandewa`):** Pasokan cepat & pengerahan Garda Surya Panglima Agung Gandewa — pertahanan Benteng Sendaru kokoh, tetapi tekanan ransum & cukai desa tetap berat.
- **Misi #7 — *Sumpah Balai Tapak Senja* (`bm_balai_tapak_senja`):**
  - **M7-A (`bm_balai_mandiri_koperasi` + `bm_balai_dana_senjata_tipis`):** Balai Pemburu tetap mandiri lewat iuran koperasi lima desa & kafilah bersama Ketua Baskara & Dirga — panggilan monster desa tetap didahulukan, tetapi dana bengkel & senjata menipis (bond Baskara `+20`, Dirga `+15`, Tantri `-10`).
  - **M7-B (`bm_balai_piagam_garnisun` + `bm_balai_pos_perbatasan_prioritas`):** Balai meneken Piagam Garnisun bersama Tantri, Lingga, & Kapten Bratasena — pasokan baja, gaji rutin, & barak terjamin, tetapi pengamanan pos perbatasan menggeser antrean panggilan desa terpencil (bond Tantri `+20`, Lingga `+15`, Baskara `-10`).
- **Misi #8 — *Lentera Kuil di Atas Retakan* (`bm_lentera_kuil_retakan`):**
  - **M8-A (`bm_kuil_rawat_warga` + `bm_kuil_serpihan_sulit_diawasi`):** Pendeta Elian, Pertapa Sura, & Penjaga Nila membagikan panduan perawatan lentera & pembacaan tanda paku segel secara terbuka ke perajin lima desa — desa-desa kian mandiri merawat pelitanya sendiri tanpa menunggu kuota kota, tetapi Katedral & Akademi mencemaskan kebocoran serpihan kristal ke pemburu liar (bond `PendetaElian` `+15`, `PertapaSura` `+10`, `npc_uskup_vaelen` `-10`).
  - **M8-B (`bm_kuil_jaga_katedral` + `bm_kuil_desa_bergantung_kuota`):** Uskup Vaelen & Rektor Seno memusatkan stok serpihan cadangan & jadwal kalibrasi di bawah Katedral Cahaya & Akademi — lentera Kota Lumina menyala stabil dan penjarah serpihan menjauh, tetapi lima desa luar makin bergantung pada jadwal kurir kuota kota (bond `npc_uskup_vaelen` `+20`, `npc_seno` `+15`, `PendetaElian` `-10`).

---

## 3. Matriks 18 Profil Kondisi Benua Lumina (BM1 × BM2 × BM3)

Kombinasi **3 cabang BM1 × 3 cabang BM2 × 2 cabang BM3** menghasilkan **18 profil keadaan Benua Lumina** yang memengaruhi peta politik, harga komoditas `WorldEconomySim`, dan komposisi sekutu menjelang akhir kampanye:

| Profil | Kombinasi | Julukan Kondisi Benua | Efek Ekonomi Proyeksi (`WorldEconomySim`) | Keseimbangan Faksi & Sekutu Utama |
| :---: | :---: | :--- | :--- | :--- |
| **P01** | `1A · 2A · 3A` | *Ketertiban Istana Pragmatis* | `wheat_sack` desa pulih (+1), `herb` pulih (+1), `nails`/`ore` ketat (-1 di desa) | Istana & Nimas kuat; `kbawah` tertekan; pengumpul liar aktif di hutan |
| **P02** | `1A · 2A · 3B` | *Audit Terbuka & Dagang Timur* | `wheat_sack` stabil, `sea_salt`/`ore` lancar, `herb` tipis (-1) sementara | Istana, Akademi (data timur), & Prawira seimbang; ekologi pulih lambat |
| **P03** | `1A · 2B · 3A` | *Hukum Besi & Segel Terjaga* | `kpasar` pajak/razia ketat, `ore`/`nails` mahal (-1), `herb` & `fish` pulih (+1) | Bratasena, Nirmala, & Nimas solid; Galih & Mahesa terpukul; `kbawah` dingin |
| **P04** | `1A · 2B · 3B` | *Reformasi Hukum & Arsip Terbuka* | `wheat_sack` tertib, jalur gelap mati, gudang `kpasar` terbuka (`wheat_sack` +1 kota) | Bratasena, Cakra, & Kinanti koalisi reformasi; Serikat & Dananjaya terdesak |
| **P05** | `1A · 2C · 3A` | *Bongkar Istana & Perisai Lokal* | Harga `ore` & botol kaca naik (`glass_supply_cut`), `herb` subur (+1) | Cakra, Bratasena, & Nimas kuat; Dananjaya & Soraya menegang tajam |
| **P06** | `1A · 2C · 3B` | *Skandal Neraca & Manifes Penuh* | Monopoli `kpasar` goyah (pungutan Serikat melemah), pasokan timur masih masuk | **Bukti politik terlengkap** (Kinanti + Cakra + Bratasena); Serikat murka |
| **P07** | `1B · 2A · 3A` | *Stabilitas Dagang & Ekologi Ketat* | `wheat_sack` kota stabil (0), `wool_fleece` & `herb` naik (+1), kaca langka | Widya, Prawira, & Nimas puas; petani merasa margin tipis; hutan rawan liar |
| **P08** | `1B · 2A · 3B` | *Kompromi Pasar Penuh* | Seluruh 11 `TRADE_COMMODITIES` paling lancar & harga terendah | Prawira, Widya, Galih, Mahesa, & Soraya ramah; Akademi & ekologi cemas |
| **P09** | `1B · 2B · 3A` | *Kota Tertib & Perbatasan Bersih* | `wheat_sack` kota aman, penyelundupan berhenti, `herb`/`fish` pulih (+1) | Widya, Bratasena, & Nimas sejalan; `desa_ternak` & Galih butuh pemulihan |
| **P10** | `1B · 2B · 3B` | *Pasar Terkendali & Data Timur* | `wheat_sack` & `sea_salt` seimbang, stok gudang Serikat tersingkap | Widya, Bratasena, & Kinanti stabil; Seno mendapat data gejala Benua Timur |
| **P11** | `1B · 2C · 3A` | *Negosiasi Kota & Tekanan Istana* | `kpasar` stabil, namun kuota bayangan Dananjaya terbongkar; kaca & obat timur tipis | Widya & Bratasena berdaulat atas kota; Dananjaya & Gandewa curiga |
| **P12** | `1B · 2C · 3B` | *Keseimbangan Sipil & Transparansi* | Harga pangan stabil + gudang penimbunan terbuka + bukti kas Istana lengkap | Koalisi sipil luas (Widya + Kinanti + Cakra + Pandu); Dananjaya & Prawira terjepit |
| **P13** | `1C · 2A · 3A` | *Solidaritas Rakyat & Pelindung Alam* | `kbawah` `wheat_sack` (+2!), `herb` pulih (+1), razia gerbang naikkan harga `kpasar` | Prapti, Jati, Nimas, & Mahesa sangat loyal; Istana & Serikat memusuhi jalur bawah |
| **P14** | `1C · 2A · 3B` | *Jaringan Bawah & Pelabuhan Hidup* | `kbawah` & `desa_pesisir` makmur, `sea_salt`/`wheat_sack` melimpah, `herb` tipis | Jati, Prapti, Pandu, Galih, & Soraya dekat; Bratasena & Akademi khawatir segel |
| **P15** | `1C · 2B · 3A` | *Rakyat Bersih & Penjaga Segel* | `kbawah` kenyang (+2 `wheat_sack`), hutan & rempah pulih penuh, `ore` ketat | Prapti, Jati, Nimas, & Bratasena saling menghormati; Serikat kehilangan cengkeraman |
| **P16** | `1C · 2B · 3B` | *Gotong Royong & Manifes Terbuka* | `kbawah` terjamin + gudang Serikat terbongkar, `desa_ternak` diaudit | Jati, Prapti, Kinanti, & Pandu solid; Galih & Mahesa tertekan |
| **P17** | `1C · 2C · 3A` | *Pemberontakan Sunyi & Perisai Benua* | Pangan rakyat kuat & segel lokal aman; pasokan logam/obat Istana-Timur turun drastis | **Koalisi akar rumput + pengawas** (Prapti + Jati + Nimas + Bratasena); Istana tegang |
| **P18** | `1C · 2C · 3B` | *Kebenaran Rakyat Lintas Benua* | `kbawah` kenyang, gudang Serikat terbuka, kas Istana & manifes timur terkuak semua | Jati, Prapti, Kinanti, Cakra, & Pandu bersatu; ekologi butuh kerja ekstra di bab akhir |

---

## 4. Matriks Sikap 15 Tokoh Pilar Terhadap Cabang BM1–BM3

Keterangan: **`++`** (sangat mendukung / bond naik), **`+`** (menghormati/menerima), **`~`** (netral/terbelah), **`-`** (tegang/menentang).

| Tokoh Pilar | Wilayah | BM1-A (Audit Istana) | BM1-B (Kompromi) | BM1-C (Jalur Bawah) | BM2-A (Kontrak Galih) | BM2-B (Segel Tikus) | BM2-C (Lacak Peti) | BM3-A (Sita Keras) | BM3-B (Bergilir+Manifes) |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Galih** | `village` | `~` | `+` | `~` | **`++`** | `-` | `~` | `-` | `+` |
| **Bu Prapti** | `desa_pertanian` | `+` | `~` | **`++`** | `~` | `+` | `+` | `+` | `+` |
| **Nimas** | `desa_rempah` | `~` | `~` | `+` | `-` | `+` | `+` | **`++`** | `+` |
| **Juragan Mahesa** | `desa_ternak` | `~` | `+` | `~` | **`++`** | `-` | `~` | `~` | `+` |
| **Nahkoda Pandu** | `desa_pesisir` | `~` | `~` | `+` | `~` | `~` | `+` | `~` | **`++`** |
| **Wakil Dewan Widya** | `kpermukiman` | `+` | **`++`** | `-` | `~` | `+` | `+` | `~` | `+` |
| **Saudagar Prawira** | `kpasar` | `-` | **`++`** | `-` | **`++`** | `-` | `-` | `-` | `~` |
| **Rektor Seno** | `kakademi` | `~` | `+` | `~` | `-` | `+` | `~` | **`++`** | `+` |
| **Kang Jati** | `kbawah` | `-` | `~` | **`++`** | `~` | `~` | `+` | `~` | **`++`** |
| **Kinanti** | `kakademi` | `+` | `~` | `+` | `-` | `+` | **`++`** | `+` | **`++`** |
| **Ratu Wali Nirmala** | `ibu_kota` | **`++`** | `+` | `-` | `~` | `+` | `~` | `+` | `~` |
| **Panglima Gandewa** | `ibu_kota` | `+` | `+` | `-` | `~` | **`++`** | `~` | `~` | `-` |
| **Bendahara Dananjaya** | `ibu_kota` | `-` | **`++`** | `-` | `+` | `-` | `-` | `-` | `~` |
| **Pangeran Cakra** | `ibu_kota` | **`++`** | `~` | `+` | `-` | `+` | **`++`** | `+` | **`++`** |
| **Duta Soraya** | `ibu_kota` | `~` | `+` | `~` | `+` | `-` | `~` | `-` | **`++`** |

---

## 5. Rancangan Kaitan Flag Benang Merah ke `WorldEconomySim` & Runtime

Saat fase gameplay Bab 5 mengaktifkan dampak ekonomi penuh, seluruh flag dari Trilogi `.quest` memetakan langsung ke mekanik `godot/core/world_economy_sim.gd` tanpa melanggar aturan anti-eksploitasi (`nol-flip lokal`, batas pita `[-2..+2]`):

1. **Modulator `_supply_delta` Berbasis Flag Dunia:**
   - `bm1_jalur_pangan_terbuka` -> `kbawah.wheat_sack` `+1` (meredakan defisit pangan Kota Bawah), sementara `kpasar.wheat_sack` `-1` sementara akibat razia.
   - `bm1_kuota_kompromi_aktif` -> menstabilkan `kpasar.wheat_sack` & `kpermukiman.wheat_sack` ke `0` (Netral).
   - `bm1_pajak_ditinjau_istana` -> `desa_pertanian.nails` & `wood` naik `+1` (keringanan beban lumbung).
   - `bm2_kontrak_galih_aktif` -> `village.sea_salt` & `nails` naik `+1` (stok kios Bu Sari pulih).
   - `bm2_jalur_tikus_disegel` -> `desa_ternak.sea_salt` `-1` sementara saat audit, tetapi rute `road` lebih aman (`CARAVAN_STOCK_ADD_NORMAL` penuh).
   - `bm3_ekologi_pulih_keras` -> `desa_rempah.herb` bertahan `+2` (Surplus penuh) & `desa_pesisir.fish` `+2`, sedangkan `kakademi.herb` / botol kaca sempat `-1` (`bm3_glass_supply_cut`).
   - `bm3_serikat_warehouse_leaked` -> menonaktifkan separuh beban `KPASAR_GUILD_TAX_MULT` (`0.90` -> `0.95`) pada komoditas pangan `kpasar`.
   - **8 Modulator Ekonomi Misi #4, #6, #7, & #8 (total 16 flag ekonomi, `6.664` uji anti-flip lulus):** `bm_nota_widya_diam` (`wheat_sack` `kpermukiman`/`kpasar` `+1`, `ore` `kpasar` `-1`), `bm_nota_bratasena_buka` (`wheat_sack` `kpasar` `-1`, `ore` `kgate` `+1`), `bm_sendaru_reformasi_cakra` (`wheat_sack` `desa_pertanian` `+1`, `wool_fleece` `desa_ternak` `+1`), `bm_sendaru_pasokan_gandewa` (`ore`/`nails` `ibu_kota` `-1`, `wheat_sack` `desa_pertanian` `-1`), `bm_balai_mandiri_koperasi` (`pelt` `desa_ternak`/`kgate` `+1`, `nails` `kgate` `-1`), `bm_balai_piagam_garnisun` (`ore`/`nails` `kgate` `+1`, `pelt` `desa_ternak` `-1`), `bm_kuil_rawat_warga` (`fine_sand`/`herb` `village`/`desa_rempah` `+1`, `fine_sand` `kpermukiman`/`kpasar` `-1`), `bm_kuil_jaga_katedral` (`fine_sand`/`herb` `kpermukiman`/`kpasar` `+1`, `fine_sand` `village`/`desa_rempah` `-1`).
2. **Integrasi Runtime Non-Breaking & Cakupan 17/17 DB + 76/76 NPC:**
   - **Reaktivitas Penuh 18 Flag:** Seluruh **17/17 database dunia** (`306/306` slot reaktif), **3 sistem ambient** (bark 18/18 = `72` balon, patroli 14/14, pelintas 18/18), **5/5 layar UI** (`22/22` sikap Pilar/Balai/Katedral termasuk `Uskup Vaelen`), serta **76/76 NPC `.dialogue`** (`536` cabang `~ dampak_pilihan`, [`PETA_REAKSI_DIALOG_14_FLAG.md`](PETA_REAKSI_DIALOG_14_FLAG.md)) telah bereaksi terhadap 18 flag Okta-Quest.
   - **Standby Aman:** Selama plugin `Quest Weaver` belum diaktifkan di `project.godot`, seluruh dialog Bab 5 di `godot/data/dialogues/dm/*.dialogue` tetap dapat dijalankan dan membaca `GameState.flags` standar secara langsung.
   - **Mode Aktif (`LuminaQuestBridge`):** Saat `Quest Weaver` diaktifkan, `LuminaQuestBridge` menyinkronkan seluruh `8/8` switch & seluruh flag via `lumina_set_flag`, mencatat event bond 22 Tokoh Pilar, Balai, & Katedral di `qw_bond_*` (tampil di `JournalMenu`), menyerahkan item/gold/EXP via `LuminaQuestInventoryAdapter`, melacak musuh via `LuminaQuestKillAdapter`, serta menyimpan progres lewat kunci opsional `"quest_weaver"` di `SaveService` (v5).
