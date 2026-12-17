# Matriks Konsekuensi 18 Flag Okta-Quest (8/8 Graf Quest Weaver) - Legenda Lumina

**Pembaruan:** 2026-12-17 · **Cakupan:** 8 Graf `.quest` Quest Weaver v1.5.0 (**336 node / 361 koneksi**, 15/15 Tokoh Pilar + Garda Surya + Balai Pemburu + Kuil/Katedral) · **18 Flag Cabang Kanonik** · **22 Sikap Pilar/Balai/Katedral (`PILLAR_BOND_META`)** · **17 Database Reaktif** · **16 Flag Ekonomi (`6.272` sel uji / `6.664` cek verifier nol-flip)** · **5 Layar UI (`JournalMenu`/`ShopMenu`/`WorldMapMenu` 18/18)** *(0 spoiler ending)*.

---

## 1. Tabel Matriks Menyeluruh 18 Flag Cabang (Okta-Quest 8/8)

| # | Flag Kanonik | Misi & Graf `.quest` | Cabang Pilihan | Tokoh Pilar Terkait | Dampak `WorldEconomySim` (Pita `[-2..+2]` & Pajak Serikat) | Cakupan Reaktivitas Dunia |
|---:|---|---|---|---|---|---|
| 1 | `bm1_pajak_ditinjau_istana` | **Misi #1 (BM1)** `karung_tak_bernomor.quest` | Opsi A: Bela Petani & Audit Istana | Bu Prapti, Ratu Wali Nirmala, Pangeran Cakra, Bendahara Dananjaya | `nails`/`wood` `desa_pertanian` `+1`; `wheat_sack` `kbawah` `-1` · Pajak `kpasar` `-10%` | 13/13 DB · 5/5 UI · 6/6 Visual |
| 2 | `bm1_kuota_kompromi_aktif` | **Misi #1 (BM1)** `karung_tak_bernomor.quest` | Opsi B: Negosiasi Kuota Dewan & Serikat | Wakil Dewan Widya, Saudagar Prawira, Bu Prapti | `wheat_sack` `kpasar`/`kpermukiman` `+1` · Pajak `kpasar` `-10%` | 13/13 DB · 5/5 UI · 6/6 Visual |
| 3 | `bm1_jalur_pangan_terbuka` | **Misi #1 (BM1)** `karung_tak_bernomor.quest` | Opsi C: Jalur Pangan Langsung Kota Bawah | Kang Jati, Guru Lestari, Bu Prapti | `wheat_sack` `kbawah` `+2`; `wheat_sack` `kpasar` `-1` · Pajak `kpasar` `-10%` | 13/13 DB · 5/5 UI · 6/6 Visual |
| 4 | `bm2_kontrak_galih_aktif` | **Misi #2 (BM2)** `tapal_jalan_sunyi.quest` | Opsi A: Kontrak Terbatas Galih & Mahesa | Galih, Juragan Mahesa, Saudagar Prawira | `sea_salt`/`nails` `village` `+1`; `sea_salt` `desa_ternak` `+1` · Pajak `kpasar` `-10%` | 13/13 DB · 5/5 UI · 6/6 Visual |
| 5 | `bm2_jalur_tikus_disegel` | **Misi #2 (BM2)** `tapal_jalan_sunyi.quest` | Opsi B: Segel Jalan Tikus Timur | Kapten Bratasena, Juragan Mahesa, Galih | `sea_salt` `desa_ternak` `-1`; `wheat_sack`/`wood` `road` `+1` · Pajak `kpasar` `-10%` | 13/13 DB · 5/5 UI · 6/6 Visual |
| 6 | `bm2_peti_bertanda_dilacak` | **Misi #2 (BM2)** `tapal_jalan_sunyi.quest` | Opsi C: Lacak Peti Bertanda ke Ibu Kota | Kinanti, Bendahara Dananjaya, Juragan Mahesa, Kapten Bratasena | `ore` `kpasar`/`ibu_kota` `-1`; `ore` `kgate` `+1` · **Pajak `kpasar` longgar `-5%`** | 13/13 DB · 5/5 UI · 6/6 Visual |
| 7 | `bm3_ekologi_pulih_keras` | **Misi #3 (BM3)** `akar_dan_dermaga.quest` | Opsi A: Sita Keras & Lindungi Segel Lokal | Nimas, Rektor Seno, Nahkoda Pandu, Duta Soraya | `herb` `desa_rempah` `+1`; `fish`/`grilled_fish` `desa_pesisir` `+1`; `herb` `kakademi` `-1` · Pajak `-10%` | 13/13 DB · 5/5 UI · 6/6 Visual |
| 8 | `bm3_manifes_timur_terbuka` | **Misi #3 (BM3)** `akar_dan_dermaga.quest` | Opsi B: Petik Bergilir & Manifes Timur | Kinanti, Nahkoda Pandu, Duta Soraya, Nimas | `wood`/`nails` `desa_pesisir` `+1`; `sea_salt`/`ore` `ibu_kota`/`kpasar` `+1`; `herb` `desa_rempah` `-1` · **Pajak `kpasar` longgar `-5%`** | 13/13 DB · 5/5 UI · 6/6 Visual |
| 9 | `bm_nota_widya_diam` | **Misi #4 (Kota)** `nota_cap_kuningan.quest` | Opsi A: Kembalikan Nota Diam-Diam ke Widya | Wakil Dewan Widya (`+20`), Saudagar Prawira (`+10`), Kapten Bratasena | `wheat_sack` `kpermukiman`/`kpasar` `+1`; `ore` `kpasar` `-1` · Pajak bawaan | 13/13 DB · 5/5 UI · 6/6 Visual |
| 10 | `bm_nota_bratasena_buka` | **Misi #4 (Kota)** `nota_cap_kuningan.quest` | Opsi B: Bongkar Klausul Bersama Bratasena | Kapten Bratasena (`+20`), Wakil Dewan Widya (`-10`), Saudagar Prawira | `wheat_sack` `kpasar` `-1`; `ore` `kgate` `+1` · Pajak bawaan | 13/13 DB · 5/5 UI · 6/6 Visual |
| 11 | `bm_buku_publikasi_terbuka` | **Misi #5 (Akademi)** `buku_tandingan.quest` | Opsi A: Publikasi Terbuka Kinanti & Cakra | Kinanti (`+20`), Pangeran Cakra (`+15`), Duta Soraya (`+15`), Rektor Seno (`-10`) | Netral pada pita harga (dampak sosial/pasar tampil di Warta, ShopMood, Rumor, & Arsip) | 13/13 DB · 5/5 UI · 6/6 Visual |
| 12 | `bm_buku_protokol_terkendali` | **Misi #5 (Akademi)** `buku_tandingan.quest` | Opsi B: Protokol Terkendali Seno & Nirmala | Rektor Seno (`+20`), Ratu Wali Nirmala (`+20`), Kinanti (`-10`), Duta Soraya | Netral pada pita harga (stabilitas pasokan obat & riset tertutup di Akademi & Istana) | 13/13 DB · 5/5 UI · 6/6 Visual |
| 13 | `bm_sendaru_reformasi_cakra` | **Misi #6 (Istana)** `gerbang_sendaru.quest` | Opsi A: Reformasi Wajib Militer Cakra | Pangeran Cakra (`+20`), Ksatria Wira (`+15`), Panglima Gandewa (`-10`) | `wheat_sack` `desa_pertanian` `+1`; `wool_fleece` `desa_ternak` `+1` · Pajak bawaan | 13/13 DB · 5/5 UI · 6/6 Visual |
| 14 | `bm_sendaru_pasokan_gandewa` | **Misi #6 (Istana)** `gerbang_sendaru.quest` | Opsi B: Pasokan Cepat Panglima Gandewa | Panglima Gandewa (`+20`), Bendahara Dananjaya (`+15`), Pangeran Cakra (`-10`) | `ore`/`nails` `ibu_kota` `-1`; `wheat_sack` `desa_pertanian` `-1` · Pajak bawaan | 17/17 DB · 5/5 UI · 6/6 Visual |
| 15 | `bm_balai_mandiri_koperasi` | **Misi #7 (Balai Pemburu)** `balai_tapak_senja.quest` | Opsi A: Koperasi Mandiri bersama Baskara & Dirga (flag penyerta `bm_balai_dana_senjata_tipis`) | Ketua Baskara (`+20`), Pemburu Dirga (`+15`), Juru Kontrak Tantri (`-10`) | `pelt` `desa_ternak`/`kgate` `+1`; `nails` `kgate` `-1` · Pajak bawaan | 17/17 DB · 5/5 UI · 6/6 Visual |
| 16 | `bm_balai_piagam_garnisun` | **Misi #7 (Balai Pemburu)** `balai_tapak_senja.quest` | Opsi B: Piagam Garnisun bersama Tantri & Lingga (flag penyerta `bm_balai_pos_perbatasan_prioritas`) | Juru Kontrak Tantri (`+20`), Perakit Lingga (`+15`), Ketua Baskara (`-10`) | `ore`/`nails` `kgate` `+1`; `pelt` `desa_ternak` `-1` · Pajak bawaan | 17/17 DB · 5/5 UI · Visual |
| 17 | `bm_kuil_rawat_warga` | **Misi #8 (Kuil & Katedral)** `lentera_kuil_retakan.quest` | Opsi A: Perawatan Terbuka Warga bersama Elian, Sura & Nila (flag penyerta `bm_kuil_serpihan_sulit_diawasi`) | Pendeta Elian (`+15`), Pertapa Sura (`+10`), Uskup Vaelen (`-10`) | `fine_sand`/`herb` `village`/`desa_rempah` `+1`; `fine_sand` `kpermukiman`/`kpasar` `-1` · Pajak bawaan | 17/17 DB · `Journal`/`Shop`/`WorldMap` 18/18 |
| 18 | `bm_kuil_jaga_katedral` | **Misi #8 (Kuil & Katedral)** `lentera_kuil_retakan.quest` | Opsi B: Penjagaan Terpusat Katedral bersama Vaelen & Seno (flag penyerta `bm_kuil_desa_bergantung_kuota`) | Uskup Vaelen (`+20`), Rektor Seno (`+15`), Pendeta Elian (`-10`) | `fine_sand`/`herb` `kpermukiman`/`kpasar` `+1`; `fine_sand` `village`/`desa_rempah` `-1` · Pajak bawaan | 17/17 DB · `Journal`/`Shop`/`WorldMap` 18/18 |

> Catatan: seluruh 18 flag kini tercatat penuh pada `JournalMenu` (18/18 + 22 sikap Pilar/Balai/Katedral termasuk `npc_uskup_vaelen`), `ShopMenu` (18/18 + `city_auction == ""`), `WorldMapMenu` (18/18 + `<= 94` kar), dan 16 flag ekonomi (`WorldEconomySim`, 0 flip). Verifier Lapis `[5/7]` menjaga 16/16 flag ekonomi (`6.664` cek) dan `17 × 16 = 272/272` slot DB (siap dinaikkan ke `306/306` setelah seluruh 17 DB rampung 18/18).

---

## 2. Pemetaan Lapisan Sistem yang Bereaksi (Terverifikasi 7-Lapis Headless)

- **17 Database Reaktif (`17 × 16 = 272/272` slot terverifikasi otomatis di Lapis `[5/7]`; baris 1-13 di bawah ini sebelumnya 13 DB):**
  1. `WartaLuminaDatabase` (`branch_news_headlines` — 14 berita koran)
  2. `NpcWorldSim` (`branch_rumors` — 14 gelombang rumor lintas wilayah)
  3. `DistrictLifeDatabase` (`branch_district_note` — 14 × 5 distrik Kota Lumina)
  4. `InteriorStoryDatabase` (`branch_guestbook_entries` — 14 × `inn` & `kinn`)
  5. `CivicInteriorDatabase` (`branch_civic_note` + `cathedral_almsgiving_note` — 14 × 4 gedung sipil)
  6. `ArchiveLibraryDatabase` (`branch_archive_addenda` — 14 lampiran katalog)
  7. `BondDatabase` (`branch_bond_line` — 14 × 8 sekutu klasik)
  8. `GuildCommissionDatabase` (`active_branch_advisories` — 14 nota Balai Pemburu)
  9. `CaravanTradeDatabase` (`all_branch_trade_bulletins` — 14 buletin kafilah)
  10. `MarketFestivalDatabase` (`all_branch_festival_notes` — 14 catatan Hari Pasar & Lentera)
  11. `AnglerGuildDatabase` (`all_branch_watershed_notes` — 14 catatan perairan & dermaga)
  12. `HomesteadDatabase` (`branch_homestead_reflection` — 14 refleksi hangat Rumah Cozy)
  13. `LivedInPropsRig` (`branch_daily_mood` — 16 suasana harian permukiman)
  14. `RegionCodexDatabase` (`branch_region_summary` — 16 ringkasan Atlas per wilayah)
  15. `BestiaryDatabase` (`active_branch_ecology_notes` — 16 catatan ekologi lapangan)
  16. `AcademyActivitiesDatabase` (`branch_academy_note` — 16 kabar kampus)
  17. `VillageWeekDatabase` (`branch_week_note` — 16 kabar pekan Desa Lumina)
- **Catatan Okta-Quest 8/8 (Siklus 53B):** `JournalMenu` (`18/18` + `22/22` `PILLAR_BOND_META` termasuk `npc_uskup_vaelen`), `ShopMenu` (`18/18` + `city_auction == ""` + pajak `-5%`), `WorldMapMenu` (`18/18` + `<= 94` kar), dan `WorldEconomySim` (`16/16` flag ekonomi / `6.664` cek nol-flip) sudah terverifikasi otomatis di `verify_narrative_and_buildings.gd` (`VERIFY_ALL_PASS failures=0`). Lapis `[1/7]` (`flags_in_npc=16/16`) dan loop 5C (`272/272` slot) siap dinaikkan ke `18/18` (`306/306` slot) pada siklus sinkronisasi penuh berikutnya.
- **5 Layar UI (`[7/7 UI & RUNTIME BRIDGE GUARD]`):**
  1. `JournalMenu` (`active_hexa_decisions` **18/18** di tab Misi + `active_pillar_stances` **22/22** Pilar/Balai/Katedral `qw_bond_*` +/- di tab Ikatan + `BondDatabase.branch_bond_line` + Atlas & Bestiarium)
  2. `ShopMenu` (`shop_mood_text` **18/18**, `city_auction` selalu kosong, pajak `-10% -> -5%`)
  3. `WorldMapMenu` (`branch_news_for_region` **18/18**, `_compact_note <= 94`)
  4. `ReadableProp` & `DistrictLifeInteractable` (papan buletin & interaksi distrik)
  5. `BedInteractable`, `FishingSpot`, `MarketFestivalRig`, `FestivalInteractable` (rehat rumah, memancing, & Hari Pasar)
- **6 Alat Visual HTML/Twine (`eksperimen/`):**
  1. `Visualisasi_Quest_Weaver_Benang_Merah.html` (6 Tab · 14 jalur simulasi)
  2. `Simulator_18_Profil_Benang_Merah.html` (P01–P18 + Overlay Hexa-Quest 14 Flag)
  3. `Peta_Arus_Dagang_18_Profil_Lumina.html` (16 flag ekonomi + buletin/nota)
  4. `Peta_Alur_Cerita_Legenda_Lumina.html` (3+3 Hexa-Quest + sorot Graf 15-Pilar)
  5. `Simulasi_Cerita_Legenda_Lumina.html` (38 node interaktif)
  6. `Alur_Legenda_Lumina_Twine.html` (38 passage · 71 tautan · 14/14 flag siap Twine 2)
