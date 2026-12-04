# Laporan Audit Lingkungan, Story & UX — Legenda Lumina

Metrik yang diaudit:
- **Sightline Frame Awal (`480×270`)**: apakah ada NPC/portal/peti/landmark terlihat saat tiba di titik spawn.
- **Konflik Portal vs Interaksi (`< 40 px`)**: risiko pemain tidak sengaja pindah map saat ingin berinteraksi.
- **Zona Aman NPC vs Musuh (`< 120 px`)**: risiko pemain diserang saat berbicara dengan NPC.
- **Validasi Spawn**: konsistensi `WorldLayout.spawn_default` vs `SpawnPoint` `default` serta cek jatuh di petak air (`GroundWater` & `GroundTerrain` non-jembatan).
- **Kedekatan Prop/Pohon ke NPC/Peti (`< 24 px`)**: risiko visual tertutup atau jalur sempit.
- **Dead-Zone (`480×270`) & Kepadatan Story**: layar kosong atau kepadatan `< 2.5` elemen/layar.
- **Cakupan `QuestDatabase`**: verifikasi target flag bos/musuh & path map di seluruh quest.

## 1. Wilayah Luar (WorldLayout)

### Ringkasan Kepadatan Story Wilayah Luar

| Wilayah | Ukuran (Layar 480×270) | NPC | Peti/Spot | Musuh | Kepadatan Elemen/Layar |
| --- | --- | ---: | ---: | ---: | ---: |
| Desa Lumina | 1024x720 (4 layar) | 12 | 1 | 0 | 17.8 |
| Danau Cermin | 1408x992 (6 layar) | 2 | 2 | 4 | 18.2 |
| Padang Angin | 1440x1040 (9 layar) | 4 | 4 | 6 | 15.8 |
| Hutan Lumina | 1280x1200 (8 layar) | 1 | 7 | 9 | 18.1 |
| Hutan Dalam | 2400x1792 (30 layar) | 1 | 9 | 21 | 23.9 |
| Jalur Sungai Senja | 2592x992 (15 layar) | 1 | 5 | 6 | 18.4 |
| Rawa Senja | 1280x960 (6 layar) | 1 | 7 | 5 | 28.3 |
| Puncak Beku | 1280x1200 (8 layar) | 1 | 6 | 5 | 19.4 |
| Jalan Raya Lama | 896x2000 (7 layar) | 1 | 3 | 5 | 28.7 |
| Gerbang Kota Lumina | 1888x896 (9 layar) | 12 | 1 | 0 | 10.0 |
| Distrik Pasar Kota | 1600x1200 (12 layar) | 10 | 1 | 0 | 10.5 |
| Akademi Sihir Lumina | 1408x992 (6 layar) | 15 | 1 | 0 | 15.3 |
| Distrik Bawah Kota | 1200x992 (6 layar) | 9 | 1 | 0 | 13.3 |
| Distrik Permukiman Kota | 1408x992 (6 layar) | 8 | 1 | 0 | 16.5 |

## 2. Peta khusus dan interior

Tidak ada temuan spasial pada 2 peta khusus dan 13 interior.

## 3. Cakupan QuestDatabase

Semua misi berbasis penanda bos, runtime, atau kunjungan memiliki target yang tersedia.

---
**Total temuan audit: 0**
