---
title: "Arsip Ensiklopedia Legenda Lumina"
cssclasses:
  - "lumina-wide"
---

# Arsip Ensiklopedia Legenda Lumina

Selamat datang di **Arsip Resmi Legenda Lumina** — pusat dokumentasi *lore*, statistik, penghuni dunia, dan galeri aset *pixel-art* bergaya **Genshin Impact Archive** yang terhubung penuh lewat `[[Wikilink]]`.

> [!archive-grid] Pintu Utama Arsip (463 PNG · 15 Makhluk · 38 Rig Karakter · 16 Wilayah)
> - ![[nav_equip.png]]
>   **[[00 - Katalog Perlengkapan & Jurus|Perlengkapan & Jurus]]**
>   `6 Senjata · 4 Zirah · 5 Jurus · 6 Rune`
> - ![[enemy_golemi.png]]
>   **[[00 - Bestiarium & Fauna|Makhluk Hidup]]**
>   `15 Monster & Bos · 6 Ikan · [[01 - Master Mob Design Checklist|Checklist 53 Poin]]`
> - ![[rig_outlander_m_v7.png]]
>   **[[00 - Direktori Tokoh & Warga|Tokoh & Warga]]**
>   `Arka · 18 Tokoh Kunci · 38 Skin Rig`
> - ![[nav_items.png]]
>   **[[00 - Katalog Barang, Masakan, & Tempa|Barang & Kuliner]]**
>   `16 Item · 10 Resep Masakan`
> - ![[nav_world.png]]
>   **[[00 - Atlas Benua Lumina|Geografi Benua Lumina]]**
>   `16 Wilayah & Distrik Kota`
> - ![[nav_art.png]]
>   **[[00 - Indeks Galeri Aset|Galeri Aset Visual]]**
>   `463 Aset PNG + 19 Audio`

## Cara Pakai Cepat di Obsidian & Quartz 4

1. **Buka di Obsidian:** Klik **Open folder as vault** → pilih folder `lumina-archive` di dalam repositori ini. Tema *pixel-art* tajam & kartu bergaya Genshin otomatis aktif!
2. **Lihat Peta Jaringan Dunia (*Graph View*):** Tekan `Cmd + G` di Obsidian — setiap Wilayah, Monster, Tokoh, Item, dan Resep sudah diberi kode warna otomatis dan saling terhubung!
3. **Sinkronisasi Otomatis (< 2 detik):** Setiap kali selesai menambah aset/item/monster baru di Godot, jalankan:
   ```bash
   python3 tools/build_obsidian_archive.py
   ```
   *(Catatan manual yang kamu tulis di bagian **Catatan Desain** pada tiap halaman aman dan tidak akan pernah ditimpa).*
4. **Publish Gratis ke Web dengan Quartz 4 (Opsional Kapan Saja):**
   ```bash
   npx quartz create   # arahkan content folder ke ./lumina-archive
   npx quartz build --serve
   ```
