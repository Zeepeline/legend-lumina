# Audit Zero-Drift 4 Skrip Sutradara Cerita (`godot/systems/story/`)

> **Tanggal Audit:** 17 Desember 2026 (Siklus 46C · Godot 4.7.2 Headless)  
> **Cakupan Berkas (`6.908` baris total):**
> 1. `godot/systems/story/prologue_arrival.gd` (`367` baris)
> 2. `godot/systems/story/logging_day.gd` (`629` baris)
> 3. `godot/systems/story/village_week.gd` (`731` baris)
> 4. `godot/systems/story/story_manager.gd` (`5.181` baris)
>
> **Batasan Ketat:** Hanya memperbaiki teks *player-facing* & komentar yang melanggar standar zero-drift/font piksel/kontrol sentuh. **0 perubahan** pada logika *cutscene*, *timing*, flag internal/save, posisi *spawn*, maupun mekanik permainan.

---

## 1. Ringkasan Hasil Pindai Awal vs Pasca-Perbaikan

| Berkas | Baris | Em/En-Dash | Elipsis Unicode (`…`) | Kata `kau` | Istilah Lama / Hero-Worship | `[E]` Hardcoded di Notif/Waypoint | `print(` / Autoload Telanjang / Untyped `var` | Status |
| :--- | :-: | :-: | :-: | :-: | :-: | :-: | :-: | :--- |
| `prologue_arrival.gd` | 367 | `0` | `0` | `0` | `0` | `0` | `0` | **Bersih (0 edit)** |
| `logging_day.gd` | 629 | `0` | `0` | `0` | `0` | `1 -> 0` | `0` | **Diperbaiki** |
| `village_week.gd` | 731 | `0` | `0` | `0` | `0` | `0` | `0` | **Bersih (0 edit)** |
| `story_manager.gd` | 5.181 | `1 (komentar) -> 0` | `1 -> 0` | `0` | `0` | `7 -> 0` | `0` | **Diperbaiki** |

*(Catatan penting: kemunculan `[E]` pada properti `prompt_key` milik `Interactable` di `village_week.gd` & `story_manager.gd` **sengaja dipertahankan** karena seluruh `prompt_key` otomatis diteruskan ke `HudOverlay.device_prompt(tr(_prompt_key), _device)` di `godot/ui/hud.gd:1512` yang mengganti `[E]` menjadi `[A]` pada kontroler dan menghapusnya pada layar sentuh.)*

---

## 2. Daftar Perbaikan Presisi yang Diterapkan

### 2.1 `godot/systems/story/story_manager.gd`
1. **Helper Dinamis `_action_hint()`:** menambahkan `static func _action_hint() -> String` (`"Tombol Aksi"` saat `GameStateStore.ref.is_touch_enabled()` aktif, `"[E]"` pada mode papan ketik) selaras dengan pola yang sudah digunakan di baris 504, 638, 1021, dan 1057.
2. **Elipsis Unicode `…` (`U+2026`) -> `...` ASCII (Baris 469):** mengganti `"…dingin. Ada kepingan kuningan kusam nyangkut di sakuku... Nanti saja. Ambil ranting itu dulu."` menjadi `"...dingin. ..."` agar 100% aman dirender oleh `lumina_pixel.fnt`.
3. **7 `[E]` Hardcoded pada Notifikasi & Waypoint Tooltip** (keduanya tidak melalui `HudOverlay.device_prompt()` sehingga sebelumnya menampilkan `[E]` mentah di Android/touch):
   - Baris 1480 (`_resume_ch1a_hunt` -> `_point_waypoint_to_world`)
   - Baris 1722 (notifikasi Roti Hangat / Malam Hari 1)
   - Baris 1760 (notifikasi Malam Hari 2)
   - Baris 1940 & 1943 (waypoint & notifikasi Boneka Latihan Hari ke-2)
   - Baris 2382 & 2384 (waypoint & notifikasi Jejak Asing pasca berburu Hari ke-3)
   Seluruhnya kini memakai `_action_hint()`.
4. **Komentar Bagian Bab 3 (Baris 3216):** mengganti 1 em-dash (`—`) pada komentar header menjadi `-` agar seluruh berkas 0 em-dash.

### 2.2 `godot/systems/story/logging_day.gd`
1. **1 `[E]` Hardcoded pada Waypoint Bu Rina (Baris 81):** `"Dekati konter Bu Rina & tekan [E]"` diperbarui menjadi `"Dekati konter Bu Rina & tekan %s" % StoryManager._action_hint()` sehingga adaptif bagi pemain Android/touch.

---

## 3. Hasil Verifikasi Headless Godot 4.7.2

- **`--headless --path godot --check-only --script`** pada seluruh 4 berkas (`prologue_arrival.gd`, `logging_day.gd`, `village_week.gd`, `story_manager.gd`): **`CHECK_ONLY PASS=4 FAIL=0`** (exit `0`).
- **Probe Headless `probe_siklus46c.gd`** (uji `StoryManager._action_hint()` pada mode `touch=off` & `touch=on`, plus audit penuh `em_dash=0`, `en_dash=0`, `ellipsis_unicode=0`, `kau=0`, `banned=0`, & `hardcoded_e_notif_waypoint=0` di ke-4 berkas): **`PROBE_SIKLUS46C_DONE files=4 lines=6908 checks=197 failures=0`** (skrip probe sementara dihapus pasca verifikasi).
