# Laporan Audit Lingkungan, Story & UX — Legenda Lumina

Metrik yang diaudit:
- **Sightline Frame Awal (`480×270`)**: apakah ada NPC/portal/peti/landmark terlihat saat tiba di titik spawn.
- **Konflik Portal vs Interaksi (`< 40 px`)**: risiko pemain tidak sengaja pindah map saat ingin berinteraksi.
- **Zona Aman NPC vs Musuh (`< 120 px`)**: risiko pemain diserang saat berbicara dengan NPC.
- **Validasi Spawn**: konsistensi `WorldLayout.spawn_default` vs `SpawnPoint` `default` serta cek jatuh di petak air (`GroundWater`).
- **Kedekatan Prop/Pohon ke NPC/Peti (`< 24 px`)**: risiko visual tertutup atau jalur sempit.
- **Dead-Zone (`480×270`) & Kepadatan Story**: layar kosong atau kepadatan `< 2.5` elemen/layar.
- **Cakupan `QuestDatabase`**: verifikasi target flag bos/musuh & path map di seluruh quest.

## 1. Wilayah Luar (WorldLayout)

### Jalur Sungai Senja (`river.tscn`)
Ringkasan: 3 spawn, 2 portal, 5 interaktif, 112 elemen cerita/hidup.
- **Inkonsistensi Spawn Default**: `WorldLayout.spawn_default` (120.0, 610.0) berbeda jauh dari `SpawnPoint` `default` (120.0, 530.0) (80.0 px).
- **Dead-Zone Story/UX** (4/15 layar `480×270` kosong): (1,1 center=(720.0, 405.0)), (2,1 center=(1200.0, 405.0)), (3,2 center=(1680.0, 675.0)), (4,2 center=(2160.0, 675.0))

### Puncak Beku (`snow.tscn`)
Ringkasan: 2 spawn, 1 portal, 5 interaktif, 52 elemen cerita/hidup.
- **Dead-Zone Story/UX** (1/8 layar `480×270` kosong): (1,1 center=(720.0, 405.0))

### Akademi Sihir Lumina (`kakademi.tscn`)
Ringkasan: 3 spawn, 2 portal, 17 interaktif, 82 elemen cerita/hidup.
- **Risiko Tertutup/Sempit** (20.1 px): `MuridAkademi11` (180.0, 460.0) sangat dekat dengan `AcadDormW` (171.0, 442.0).

### Distrik Bawah Kota (`kbawah.tscn`)
Ringkasan: 3 spawn, 2 portal, 6 interaktif, 70 elemen cerita/hidup.
- **Risiko Tertutup/Sempit** (22.4 px): `KBawahChest1` (145.0, 705.0) sangat dekat dengan `WorkTent` (165.0, 715.0).

### Distrik Permukiman Kota (`kpermukiman.tscn`)
Ringkasan: 2 spawn, 1 portal, 4 interaktif, 78 elemen cerita/hidup.
- **Risiko Tertutup/Sempit** (21.2 px): `PetugasDewan` (335.0, 370.0) sangat dekat dengan `BalaiDewan` (350.0, 385.0).

### Ringkasan Kepadatan Story Wilayah Luar

| Wilayah | Ukuran (Layar 480×270) | NPC | Peti/Shrine/Spot | Musuh | Kepadatan Elemen/Layar |
| --- | --- | ---: | ---: | ---: | ---: |
| Desa Lumina | 1024x720 (4 layar) | 6 | 1 | 0 | 15.5 |
| Danau Cermin | 1408x992 (6 layar) | 2 | 2 | 4 | 8.5 |
| Padang Angin | 1440x1040 (9 layar) | 4 | 3 | 6 | 7.9 |
| Hutan Lumina | 1280x1200 (8 layar) | 1 | 5 | 13 | 10.5 |
| Hutan Dalam | 2400x1792 (30 layar) | 1 | 5 | 17 | 10.7 |
| Jalur Sungai Senja | 2592x992 (15 layar) | 1 | 4 | 6 | 7.5 |
| Rawa Senja | 1280x960 (6 layar) | 1 | 5 | 5 | 12.8 |
| Puncak Beku | 1280x1200 (8 layar) | 1 | 4 | 5 | 6.5 |
| Jalan Raya Lama | 896x2000 (7 layar) | 1 | 3 | 5 | 12.9 |
| Gerbang Kota Lumina | 1888x896 (9 layar) | 8 | 2 | 0 | 8.2 |
| Distrik Pasar Kota | 1600x1200 (12 layar) | 5 | 2 | 0 | 8.8 |
| Akademi Sihir Lumina | 1408x992 (6 layar) | 15 | 2 | 0 | 13.7 |
| Distrik Bawah Kota | 1200x992 (6 layar) | 4 | 2 | 0 | 11.7 |
| Distrik Permukiman Kota | 1408x992 (6 layar) | 3 | 1 | 0 | 13.0 |

## 2. Peta khusus dan interior

Tidak ada temuan spasial pada 2 peta khusus dan 8 interior.

## 3. Cakupan QuestDatabase

Semua misi berbasis penanda bos atau kunjungan memiliki target yang tersedia.

---
**Total temuan audit: 6**
