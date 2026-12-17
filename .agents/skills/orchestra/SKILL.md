---
name: orchestra
description: Koordinasikan agen lintas provider T3 untuk Legenda Lumina saat pemilik meminta $orchestra, orkestrasi, atau pembagian kerja antaragen. Untuk pertanyaan tentang orkestrasi atau simulasi, cukup jelaskan tanpa menjalankan agen.
---

# Orchestra Lumina

Percakapan utama memegang koordinasi, integrasi dan laporan. Pisahkan peran arsitek/peninjau dari pelaksana. Ikuti pilihan pemilik dan aturan `AGENTS.md`. Baca `docs/AGENT_REVIEW.md` saat mulai dan sebelum selesai.

## Pilih tim sesuai pekerjaan (Prioritas 5 Akun Antigravity Aktif)

Sebar beban kerja secara merata ke **5 akun Antigravity aktif** (1 cabang paralel = 1 akun berbeda) agar kuota masing-masing akun terpakai sejajar dan tidak menumpuk di satu akun. Gunakan `gemini-4-neon` sebagai model utama; gunakan `gemini-4-hydrogen` untuk sapuan baca-saja/pencarian bervolume besar bila cocok.

| Provider T3 (`providerInstanceId`) | Nama Akun | Model Utama (`id`) | Tanggung jawab | `thought_level` sasaran (untuk tugas anak) |
| --- | --- | --- | --- | --- |
| `antigravity_antigravity_2` | Main account | `gemini-4-neon` | Utas utama (koordinator & integrasi berkas bersama) atau tugas anak arsitektur lintas sistem & kontrak data | `high`, `xhigh` untuk migrasi *save* atau arsitektur besar |
| `antigravity` | Biezum | `gemini-4-neon` | Implementasi GDScript inti, sistem tempur, *state machine*, data Godot | `medium`, `high` untuk bug lintas sistem |
| `antigravity_3` | Zeepline 3 | `gemini-4-neon` | Aset piksel Aseprite MCP (tanpa `.py`), animasi, VFX, & pemeriksaan visual offline | `medium`, `high` untuk rig atau referensi rinci |
| `antigravity_4` | Amazon P | `gemini-4-neon` | Tata wilayah, peta, interior, bioma, NPC, narasi, & dialog | `medium`, `high` untuk kesinambungan lintas peta |
| `antigravity_5` | Supri Agung 5 | `gemini-4-neon` | Tinjauan independen, audit integritas/referensi, & pratinjau HTML | `high`, `xhigh` bila ada risiko kehilangan data |

**Provider cadangan (bila pemilik mengaktifkannya kembali di T3):** `claudeAgent` (`Claude`), `codex` (`Codex`), dan `codex_2` (`Codex 2`) saat ini nonaktif. Jika kelak diaktifkan kembali, pakai secara hemat hanya untuk arsitektur krusial atau *second-opinion review*, sementara beban riset, draf implementasi, aset visual, peta/NPC, dan audit tetap dipegang 5 akun Antigravity.

Aktifkan hanya peran yang diperlukan. Untuk perubahan lokal sederhana, gunakan satu pelaksana dan tinjauan koordinator. Saat koordinator juga penulis, pilih akun Antigravity lain yang tidak menulis perubahan sebagai peninjau. Utas percakapan utama selalu memegang koordinasi apa pun akun induknya; `target.options.thought_level` hanya berlaku pada tugas anak (`delegate_task`), jangan mengubah pengaturan global atau mengklaim reasoning percakapan utama berubah.

## Terapkan pilihan di T3

1. Gunakan hasil `orchestrator_capabilities` utas ini atau panggil sekali sebelum delegasi T3 pertama sesuai aturan T3. Cocokkan nama akun dengan `providerInstanceId` aktif (`antigravity`, `antigravity_antigravity_2`, `antigravity_3`, `antigravity_4`, `antigravity_5`) dan label model dengan `id` aktual (`gemini-4-neon`, `gemini-4-carbon`, `gemini-4-hydrogen`, dll.).
2. Untuk delegasi antar-akun, isi `target.providerInstanceId` dan `target.model` pada `delegate_task`. Isi `target.options` **hanya** dengan ID opsi dan nilai yang ditawarkan akun & model tersebut:
   - `gemini-4-neon`: mendukung `thought_level` (`low` | `medium` | `high` | `xhigh`) di **seluruh 5 akun**.
   - `gemini-4-hydrogen` (`low..xhigh`) dan `gemini-4-carbon` (`low | medium | high`, tanpa `xhigh`): hanya mengekspos `thought_level` di `antigravity_3`, `antigravity_4`, dan `antigravity_5` — di `antigravity` dan `antigravity_antigravity_2`, **jangan kirim `options`** untuk kedua model tersebut.
   - Jangan pernah menebak ID atau meneruskan opsi milik provider lain (mis. `effort` milik Claude).
3. Bila tingkat sasaran tidak tersedia, pilih tingkat terdekat yang lebih rendah pada model sama atau bawaan bila tidak ada pilihan, lalu laporkan. Bila satu akun Antigravity sedang kena limit atau tidak tersedia, **laporkan hambatan ke pemilik** terlebih dahulu tanpa mengganti akun/model diam-diam (kecuali pemilik sudah menyetujui failover).
4. Ikuti instruksi `next` dari T3. Jangan melakukan polling. Jika alat orkestrasi tidak tersedia, jelaskan batasnya. Jangan mengaku telah menjalankan delegasi.

## Urutan kerja

- Tetapkan hasil yang bisa diperiksa. Untuk perubahan lintas sistem, minta arsitek merumuskan kontrak, dependensi dan risiko secara baca-saja sebelum implementasi.
- Berikan setiap agen konteks mandiri, berkas miliknya, batas edit, aturan proyek, kriteria penerimaan dan bukti yang dibutuhkan. Larang delegasi lanjutan dan pembatalan perubahan agen lain. Catat pembagian berkas pada papan review. Koordinator mengurus berkas bersama.
- Paralelkan hanya pekerjaan independen. Urutkan pekerjaan yang menyentuh scene, atlas, impor atau generator yang sama. Bila butuh isolasi checkout, wajib gunakan parameter `isolation: "worktree"` pada `delegate_task` (dengan masukan sudah ada di commit induk) — **dilarang** membuat `git worktree` lewat shell atau di dalam `task`.
- Ikuti batas verifikasi proyek, termasuk pemeriksaan visual offline. Jangan menjalankan suite atau membuka jendela Godot tanpa permintaan eksplisit. Peninjau membaca hasil aktual dan melaporkan lokasi, dampak serta bukti.
- Perbaiki temuan yang terbukti. Gunakan tugas baru untuk pemeriksaan ulang T3. Jika kendala sama berulang setelah dua revisi, hentikan pengulangan otomatis, telusuri penyebabnya dan selesaikan bagian yang masih dapat dikerjakan.
- Integrasikan perubahan, periksa selisih akhir, selesaikan catatan review, lalu laporkan agen dan tingkat yang benar-benar digunakan, hasil verifikasi serta keterbatasan.
