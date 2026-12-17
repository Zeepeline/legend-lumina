# Siklus Pengembangan & Papan Kanban — Legenda Lumina

> Semua backlog, ide fitur baru, bug, QA, dan target rilis kini dipusatkan secara **live** di **GitHub Project #2 (Kanban Board)** agar dapat dipantau dan diperbarui dari **iPhone (GitHub Mobile)**, **MacBook Pro**, **Windows (`LAPTOP-SDND8B4S`)**, maupun **otomatis oleh agen AI**.

## Tautan Utama
- **Papan Kanban & Roadmap Aktif:** https://github.com/users/Zeepeline/projects/2
- **Daftar Issue & Milestone:** https://github.com/Zeepeline/legend-lumina/issues · https://github.com/Zeepeline/legend-lumina/milestones
- **Peta Fitur Terbangun (Inventory Lengkap):** [FEATURE_REGISTRY.md](FEATURE_REGISTRY.md)
- **Review Teknis Lintas-Agen:** [AGENT_REVIEW.md](AGENT_REVIEW.md)

---

## 1. Empat Milestone Target Rilis
1. **`Demo` (Vertical Slice — Fokus Saat Ini):** *Core loop* Desa Lumina → Hutan → Kota Lumina berjalan mulus end-to-end (tempur, rig, dialog, misi, HUD, save/load, 0 crash). Target induk: Issue `#18`.
2. **`Alpha` (Content Complete):** Seluruh wilayah, bangunan 4-layer, 31 NPC ramah, 4 kelas senjata, dan alur cerita lengkap terintegrasi.
3. **`Beta` (Polish, Balance & Android):** Kostum modular/transmog (`#14`), balancing tempur, audio/VFX lengkap, dan audit VRAM/kontrol sentuh Android (`#15`).
4. **`Kandidat Rilis`:** Build final PC/Mac & Android, regresi penuh, dan rilis.

---

## 2. Alur Kolom Kanban (`GitHub Project #2`)
`Backlog` → `Siap Dikerjakan` → `Sedang Dikerjakan` → `Review Visual` / `Pengujian` → `Selesai` *(atau `Terhambat` bila menunggu keputusan/dependensi)*.

- **Saat punya ide mendadak (dari iPhone/Mac/chat):**
  - Langsung buat Issue dengan label **`type:idea`** dan parkir di **`Backlog`** agar ide tidak hilang **tanpa** merusak fokus tiket aktif!
- **Saat mulai mengerjakan tiket:**
  - Ambil 1 tiket prioritas tertinggi (`P0` → `P1`) dari **`Siap Dikerjakan`**, pindahkan ke **`Sedang Dikerjakan`**.
- **Saat selesai implementasi:**
  - Pindahkan ke **`Review Visual`** (bila menyentuh aset/UI/peta) atau **`Pengujian`** (bila logika/sistem).
  - Cantumkan `Refs #XX` atau `Closes #XX` di pesan commit.
  - Perbarui baris terkait di [FEATURE_REGISTRY.md](FEATURE_REGISTRY.md).

---

## 3. Perintah Cepat `gh` CLI (Untuk Agen AI & Pemilik)

```bash
# Lihat isi papan Kanban saat ini
gh project item-list 2 --owner Zeepeline --limit 30

# Catat ide baru cepat ke Backlog
URL=$(gh issue create --title "[Ide]: Judul ide" --label "type:idea,area:world" --milestone "Alpha" --body "Deskripsi singkat & kriteria selesai")
gh project item-add 2 --owner Zeepeline --url "$URL"

# Lihat daftar tiket per milestone Demo
gh issue list --milestone "Demo" --state open
```

Template format issue untuk bug, fitur, QA, dan aset tersedia di [`.github/ISSUE_TEMPLATE/`](../.github/ISSUE_TEMPLATE/).
