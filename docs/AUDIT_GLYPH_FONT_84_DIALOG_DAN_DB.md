# Audit Glyph Font & Karakter Tersembunyi — 84 Berkas `.dialogue`, `core/`, `ui/`, & `systems/world/` (Siklus 52C + 53C)

Tanggal: 17 Desember 2026. Engine: Godot `4.7.2.stable --headless` (0 live window, 0 `.py`, `run_tests.gd` tidak dijalankan).
Acuan font: `godot/assets/art/ui/lumina_pixel.fnt` (`92` glyph, termasuk non-ASCII `·` `U+00B7`, `×` `U+00D7`, `—` `U+2014`, `•` `U+2022`, `…` `U+2026`) dan `godot/assets/art/ui/fonts/fusion_pixel_10px_proportional_latin.ttf` (`default_font` tema `lumina_theme.tres`).

## 1. Hasil Pindai Penuh 84 Berkas `.dialogue` (`76` NPC + `8` Okta-Quest)

| Metrik Audit | Hasil | Keterangan |
| --- | :---: | --- |
| Total berkas `.dialogue` (`dm/` + `dm/quests/`) | **`84`** | Termasuk #8 `bm_lentera_kuil_retakan.dialogue` |
| Error kompilasi `DMCompiler` / pemuatan `ResourceLoader` | **`0` / `0`** | Lulus 100% |
| Karakter non-ASCII (`>= U+0080`: `—`, `–`, `…`, `→`, `←`, `“”‘’`, `•`, `·`, NBSP) | **`0`** | **100% pure ASCII** di seluruh 84 berkas |
| Karakter di luar `fusion_pixel_10px_proportional_latin.ttf` | **`0`** | Lulus 100% |
| Karakter di luar `lumina_pixel.fnt` pada teks tampil pemain | **`0`** | 723 temuan mentah seluruhnya token sintaks DM (`~` judul, `{`/`}` interpolasi `{{GameState.player_name}}`) yang tidak tampil |
| Spasi ganda / whitespace aneh | **`0`** | Bersih |
| Pemeriksaan bahasa #8 `bm_lentera_kuil_retakan.dialogue` | **`0`** | 0 `kau`, 0 istilah lama, 0 hero-worship, opsi terpanjang **`72` kar** (`<= 78`) |
| Total opsi pilihan lintas 84 berkas | **`805`** | Maks **`86` kar** (`ksatria_wira_greet.dialogue:18`), **11** opsi di rentang `79..86` kar (aman penuh oleh `AUTOWRAP_WORD_SMART` + `CHOICE_MAX_W=300` pada `dialogue_box.gd` hasil Siklus 35A) |

## 2. Pembersihan `godot/ui/*.gd` (`33` Berkas, Siklus 53C)

| Berkas & Baris | Perubahan / Keputusan | Verifikasi |
| --- | --- | --- |
| `godot/ui/world_map.gd:887` | Mengganti `"%s → %s · Muatan: %s"` -> `"%s -> %s · Muatan: %s"` (seluruh karakter kini ada di `lumina_pixel.fnt`; `18/18` flag `WORLD_MAP_EXTRA_BRANCH_NOTES` tetap utuh) | `--check-only` exit `0` |
| `godot/ui/hud.gd:602` | Menyeragamkan elipsis Unicode `…` -> `"..."` ASCII (`max_len - 3`) di `_compact_badge_title` | `--check-only` exit `0` |
| `godot/ui/touch_controls.gd:92-93` | Menyeragamkan elipsis Unicode `…` -> `"..."` ASCII (`substr(0, 9).strip_edges() + "..."`) agar tetap `<= 12` kar | `--check-only` exit `0` |
| `godot/ui/tutorial_lessons.gd:115` | **Dibiarkan utuh (terbukti aman):** instansiasi runtime `tutorial_dialog.gd` membuktikan seluruh `Label` (termasuk `_footer`) memakai `fusion_pixel_10px_proportional_latin.ttf` dengan `has_char` = `true` untuk `○`, `□`, `△`, `×` (`ps_glyphs_supported=true`) | Probe runtime lulus |
| `godot/ui/debug_menu.gd:136` | Menu dev internal (`"MODE DEVELOPER [F3 / ~]"`, bukan teks pemain reguler) — dibiarkan utuh | Tercatat |

Status pasca-perbaikan `godot/ui/*.gd` (`33` berkas): **`dash_ellip=0`**, **`not_ttf=0`**, **`0` glyph hilang `lumina_pixel.fnt` pada teks pemain reguler** (non-ASCII yang dipakai hanyalah `·` `182×`, `×` `5×`, `•` `3×` yang semuanya didukung 92 glyph `lumina_pixel.fnt`).

## 3. Pindai Read-Only `godot/core/*.gd` (`44` Berkas) & `godot/systems/world/*.gd` (`102` Berkas)

Tidak ada berkas di `godot/core/` maupun `godot/systems/world/` yang diubah pada siklus ini.

| Direktori | Berkas | Em/En-Dash & Elipsis `…` | Hilang di `fusion_pixel` | Glyph Tampil Hilang di `lumina_pixel.fnt` | Non-ASCII Didukung `lumina_pixel.fnt` |
| --- | :---: | :---: | :---: | :---: | --- |
| `godot/core/*.gd` | 44 | **0** | **0** | **0** *(128 `{`/`}` hanya placeholder `{player}`)* | `·`, `×`, `•` |
| `godot/systems/world/*.gd` | 102 | **0** | **0** | **0** *(10 hit mentah hanya teknis non-tampil: `@` kunci cache `building_ground_polish.gd:547`, `night_light_fx.gd:224`; `^`/`\`/`$` RegEx `world_encounter_spawner.gd:965`)* | `·` (`47×`), `•` (`2×`) |

## 4. Kesimpulan & Verifikasi Akhir

Total **`84` `.dialogue` + `179` skrip GDScript (`44` `core/` + `33` `ui/` + `102` `systems/world/`) = `263` berkas** kini memiliki **`0` em-dash, `0` en-dash, `0` elipsis Unicode `…`, `0` kutip melengkung, `0` glyph hilang `fusion_pixel`, dan `0` glyph tampil hilang `lumina_pixel.fnt`** pada teks pemain reguler. Skrip probe scratch sudah dihapus bersih dan `verify_narrative_and_buildings.gd` lulus `VERIFY_ALL_PASS (failures=0)`.
