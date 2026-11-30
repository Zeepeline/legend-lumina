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
Ringkasan: 3 spawn, 2 portal, 5 interaktif, 244 elemen cerita/hidup.
- **Inkonsistensi Spawn Default**: `WorldLayout.spawn_default` (120.0, 610.0) berbeda jauh dari `SpawnPoint` `default` (120.0, 530.0) (80.0 px).
- **Dead-Zone Story/UX** (2/15 layar `480×270` kosong): (1,1 center=(720.0, 405.0)), (3,2 center=(1680.0, 675.0))

### Gerbang Kota Lumina (`kgate.tscn`)
Ringkasan: 3 spawn, 2 portal, 10 interaktif, 64 elemen cerita/hidup.
- **Dead-Zone Story/UX** (1/9 layar `480×270` kosong): (1,2 center=(720.0, 675.0))

### Ringkasan Kepadatan Story Wilayah Luar

| Wilayah | Ukuran (Layar 480×270) | NPC | Peti/Shrine/Spot | Musuh | Kepadatan Elemen/Layar |
| --- | --- | ---: | ---: | ---: | ---: |
| Desa Lumina | 1024x720 (4 layar) | 6 | 1 | 0 | 24.5 |
| Danau Cermin | 1408x992 (6 layar) | 2 | 2 | 4 | 19.7 |
| Padang Angin | 1440x1040 (9 layar) | 4 | 3 | 6 | 16.0 |
| Hutan Lumina | 1280x1200 (8 layar) | 1 | 5 | 13 | 19.9 |
| Hutan Dalam | 2400x1792 (30 layar) | 1 | 5 | 17 | 23.2 |
| Jalur Sungai Senja | 2592x992 (15 layar) | 1 | 4 | 6 | 16.3 |
| Rawa Senja | 1280x960 (6 layar) | 1 | 5 | 5 | 32.3 |
| Puncak Beku | 1280x1200 (8 layar) | 1 | 4 | 5 | 15.6 |
| Jalan Raya Lama | 896x2000 (7 layar) | 1 | 3 | 5 | 29.0 |
| Gerbang Kota Lumina | 1888x896 (9 layar) | 8 | 2 | 0 | 7.1 |
| Distrik Pasar Kota | 1600x1200 (12 layar) | 5 | 2 | 0 | 3.9 |
| Akademi Sihir Lumina | 1408x992 (6 layar) | 3 | 2 | 0 | 6.8 |
| Distrik Bawah Kota | 1200x992 (6 layar) | 4 | 2 | 0 | 9.0 |
| Distrik Permukiman Kota | 1408x992 (6 layar) | 3 | 1 | 0 | 8.2 |

## 2. Peta khusus dan interior

Tidak ada temuan spasial pada 2 peta khusus dan 8 interior.

## 3. Cakupan QuestDatabase

Semua misi berbasis penanda bos atau kunjungan memiliki target yang tersedia.

---
**Total temuan audit: 3**
