# Pengelolaan Proyek Legenda Lumina

GitHub Issues dan GitHub Projects adalah sumber kebenaran untuk pekerjaan pengembangan. Dokumen desain tetap berada di `docs/`, sedangkan setiap pekerjaan yang dapat diselesaikan harus memiliki tiket.

## Alur Board

Gunakan satu GitHub Project bernama **Legenda Lumina Development** dengan status berikut:

1. **Backlog** — ide atau pekerjaan yang belum diprioritaskan.
2. **Siap Dikerjakan** — cakupan, dependensi, dan kriteria selesai sudah jelas.
3. **Sedang Dikerjakan** — sudah memiliki pemilik dan tidak sedang dipegang agen lain.
4. **Review Visual** — menunggu pemeriksaan visual atau persetujuan pemilik.
5. **Pengujian** — implementasi selesai dan sedang diverifikasi.
6. **Terhambat** — membutuhkan keputusan, aset, izin, atau perubahan eksternal.
7. **Selesai** — kriteria selesai, tes, dan review sudah terpenuhi.

## Field Project

| Field | Nilai |
|---|---|
| Jenis | Bug, Fitur, Aset, Peta, Cerita, Polish, Tooling |
| Area | Combat, UI/UX, Dunia, NPC/Musuh, Cerita, Audio, Rig, Data/Save, QA |
| Prioritas | P0, P1, P2, P3 |
| Effort | XS, S, M, L, XL |
| Target | Backlog, Demo, Alpha, Beta, Kandidat Rilis |
| Perlu Review Visual | Ya, Tidak |

## Label Repository

Pertahankan label bawaan `bug` dan `enhancement`, lalu tambahkan:

- Jenis: `type:asset`, `type:qa`, `type:tech-debt`, `type:documentation`.
- Area: `area:combat`, `area:ui-ux`, `area:world`, `area:story`, `area:audio`, `area:rig`, `area:save-data`, `area:tooling`.
- Platform: `platform:android`, `platform:pc-mac`, `platform:all`.
- Proses: `needs:owner-decision`, `needs:visual-review`, `blocked`, `regression`.

## Aturan Tiket

- Satu tiket harus menghasilkan satu perubahan yang dapat diverifikasi.
- Tiket wajib memiliki tujuan, cakupan, kriteria selesai, dependensi, dan bukti bila berupa bug/QA.
- Gambar referensi pemilik dilampirkan atau ditautkan pada tiket aset; hasil wajib mempertahankan rasio, bentuk, ukuran relatif, susunan, dan kepadatannya.
- Temuan di `docs/AGENT_REVIEW.md` dapat memiliki tiket GitHub, tetapi status review internal tetap diperbarui sampai diverifikasi.
- Informasi rahasia cerita tidak boleh disalin ke tiket atau board.

## Aturan Pengerjaan Agen

1. Pilih tiket berstatus **Siap Dikerjakan**.
2. Tetapkan pemilik, pindahkan ke **Sedang Dikerjakan**, lalu catat file yang dipegang di `docs/AGENT_REVIEW.md`.
3. Gunakan nama branch `issue-<nomor>-<ringkas>` bila bekerja melalui branch.
4. Cantumkan `Refs #<nomor>` pada commit sementara dan `Closes #<nomor>` pada pull request final.
5. Perubahan visual masuk **Review Visual** sebelum **Pengujian**.
6. Tutup tiket hanya setelah kriteria selesai, tes, dokumentasi, dan self-review terpenuhi.

## Milestone

Gunakan milestone untuk target besar, bukan sebagai status harian:

- **Demo** — alur awal dapat dimainkan dan representatif secara visual.
- **Alpha** — seluruh sistem dan konten utama tersedia.
- **Beta** — fokus stabilitas, balancing, UX, dan Android.
- **Kandidat Rilis** — hanya bug rilis, lisensi, performa, dan packaging.

## Otomatisasi yang Disarankan

- Issue/PR baru yang cocok otomatis masuk project.
- Item baru mendapat status **Backlog**.
- Issue yang mulai dikerjakan berpindah ke **Sedang Dikerjakan**.
- PR yang dibuka berpindah ke **Pengujian** atau **Review Visual** bila berlabel `needs:visual-review`.
- Issue yang ditutup atau PR yang digabung menjadi **Selesai**.
- Item **Selesai** diarsipkan otomatis setelah 30 hari.

Konfigurasi field, label, milestone, dan workflow remote dilakukan setelah akun GitHub proyek terhubung. Berkas di `.github/ISSUE_TEMPLATE/` dan `.github/pull_request_template.md` tetap menjadi konfigurasi versi-terkontrol untuk kualitas tiket dan pull request.
