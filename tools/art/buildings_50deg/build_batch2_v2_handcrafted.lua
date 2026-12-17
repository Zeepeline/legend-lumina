-- ============================================================================
-- Legenda Lumina — Batch 2 V2 Hand-Crafted 50° Orthogonal Academy Buildings
-- Seluruh 9 bangunan Akademi Cahaya (kakademi.tscn) dibangun dari
-- KOMPONEN HAND-CRAFTED ASLI proyek (godot/assets/art/buildings/layered/)
-- meniru bentuk arsitektur nyata hasil riset Google:
--   1. bld_main       : Grand Academy Main Hall (acad_main 3 sayap + menara lonceng)
--   2. bld_library    : Medieval Monastic Library (perm_balai kubah oktagonal + jendela lancet)
--   3. bld_canteen    : Medieval Refectory Dining Hall (inn recolor biru-sabak + 2 cerobong)
--   4. bld_clinic     : Medieval Apothecary Cottage (dairy_house recolor + konter ramuan & herbal)
--   5. bld_forge      : Medieval Academy Blacksmith Smithy (kbw_blacksmith tungku api menyala)
--   6. bld_house      : Witchbrook Student Dorm Cottage (house_cottage recolor biru-sabak)
--   7. bld_lab        : Medieval Alchemist Tower-Workshop (asimetris + menara runcing)
--   8. bld_greenhouse : Victorian Botanical Conservatory (kubah & barrel-vault kaca + tanaman)
--   9. bld_lab_glass  : Victorian Glass Observatory Conservatory (kubah kaca + meja alkimia)
-- ============================================================================

local BASE = "/Users/herlambang/Documents/legend-lumina"
local LAYER_DIR = BASE .. "/godot/assets/art/buildings/layered"
local ACAD_DIR  = BASE .. "/godot/assets/art/academy"
local SRC_DIR   = BASE .. "/tools/art/buildings_50deg/academy"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch2_academy"

local function c(r, g, b, a) return Color{ r = r, g = g, b = b, a = a or 255 } end

local C = {
  CLEAR     = c(0, 0, 0, 0),
  OUT       = c(54, 5, 1),
  DARK_OUT  = c(34, 30, 42),
  IRON_D    = c(42, 54, 72),
  IRON_M    = c(70, 88, 112),
  IRON_L    = c(116, 138, 162),
  WALL      = c(230, 204, 167),
  WALL_SH   = c(214, 184, 146),
  WALL_HI   = c(254, 238, 216),
  WOOD_D2   = c(93, 34, 20),
  WOOD_D1   = c(103, 56, 39),
  WOOD_M1   = c(112, 70, 46),
  WOOD_M2   = c(157, 85, 50),
  WOOD_HI   = c(178, 138, 107),
  SLATE_D2  = c(31, 53, 72),
  SLATE_D1  = c(44, 85, 110),
  SLATE_M   = c(60, 110, 145),
  SLATE_L1  = c(87, 148, 184),
  SLATE_HI  = c(126, 187, 214),
  GLASS_D   = c(42, 92, 124),
  GLASS_M   = c(74, 148, 182),
  GLASS_L   = c(126, 198, 222),
  GLASS_HI  = c(198, 236, 246),
  GLASS_W   = c(238, 250, 255),
  LEAF_D    = c(44, 82, 34),
  LEAF_M    = c(76, 124, 54),
  LEAF_L    = c(124, 168, 86),
  FLOWER_P  = c(242, 168, 192),
  FLOWER_Y  = c(246, 214, 112),
  POT_M     = c(196, 85, 44),
  POT_L     = c(227, 145, 99),
  RED_M     = c(196, 56, 48),
  RED_L     = c(236, 118, 96),
  GOLD_D    = c(164, 104, 38),
  GOLD_M    = c(218, 154, 62),
  GOLD_HI   = c(248, 212, 118),
  CYAN_L    = c(102, 206, 220),
}

local function load_img(name) return Image{ fromFile = LAYER_DIR .. "/" .. name } end

local SRC = {
  arka_pf = load_img("house_arka_porch_floor.png"),
  arka_bd = load_img("house_arka_body.png"),
  arka_fr = load_img("house_arka_front_railing.png"),
  arka_rf = load_img("house_arka_roof.png"),

  cot_pf  = load_img("house_cottage_porch_floor.png"),
  cot_bd  = load_img("house_cottage_body.png"),
  cot_fr  = load_img("house_cottage_front_railing.png"),
  cot_rf  = load_img("house_cottage_roof.png"),

  inn_pf  = load_img("inn_porch_floor.png"),
  inn_bd  = load_img("inn_body.png"),
  inn_fr  = load_img("inn_front_railing.png"),
  inn_rf  = load_img("inn_roof.png"),

  acad_pf = load_img("acad_main_porch_floor.png"),
  acad_bd = load_img("acad_main_body.png"),
  acad_fr = load_img("acad_main_front_railing.png"),
  acad_rf = load_img("acad_main_roof.png"),

  bal_pf  = load_img("perm_balai_porch_floor.png"),
  bal_bd  = load_img("perm_balai_body.png"),
  bal_fr  = load_img("perm_balai_front_railing.png"),
  bal_rf  = load_img("perm_balai_roof.png"),

  cat_bd  = load_img("perm_cathedral_body.png"),
  cat_rf  = load_img("perm_cathedral_roof.png"),

  blk_pf  = load_img("kbw_blacksmith_porch_floor.png"),
  blk_bd  = load_img("kbw_blacksmith_body.png"),
  blk_rf  = load_img("kbw_blacksmith_roof.png"),

  wrh_pf  = load_img("kbw_warehouse_porch_floor.png"),
  wrh_bd  = load_img("kbw_warehouse_body.png"),
  wrh_rf  = load_img("kbw_warehouse_roof.png"),

  dai_pf  = load_img("dairy_house_porch_floor.png"),
  dai_bd  = load_img("dairy_house_body.png"),
  dai_fr  = load_img("dairy_house_front_railing.png"),
  dai_rf  = load_img("dairy_house_roof.png"),
}

local function px(img, x, y, col)
  if x >= 0 and y >= 0 and x < img.width and y < img.height then img:drawPixel(x, y, col) end
end
local function rect(img, x, y, w, h, col)
  for j = y, y + h - 1 do for i = x, x + w - 1 do px(img, i, j, col) end end
end
local function hline(img, x, y, w, col) rect(img, x, y, w, 1, col) end
local function vline(img, x, y, h, col) rect(img, x, y, 1, h, col) end
local function box(img, x, y, w, h, fill, out)
  rect(img, x, y, w, h, fill)
  hline(img, x, y, w, out); hline(img, x, y + h - 1, w, out)
  vline(img, x, y, h, out); vline(img, x + w - 1, y, h, out)
end

local function blit(dst, src, sx, sy, sw, sh, dx, dy, flip_x, recolor_fn)
  for j = 0, sh - 1 do
    local src_y, dst_y = sy + j, dy + j
    if src_y >= 0 and src_y < src.height and dst_y >= 0 and dst_y < dst.height then
      for i = 0, sw - 1 do
        local src_x = sx + (flip_x and (sw - 1 - i) or i)
        local dst_x = dx + i
        if src_x >= 0 and src_x < src.width and dst_x >= 0 and dst_x < dst.width then
          local p = src:getPixel(src_x, src_y)
          if app.pixelColor.rgbaA(p) > 128 then
            local r = app.pixelColor.rgbaR(p)
            local g = app.pixelColor.rgbaG(p)
            local b = app.pixelColor.rgbaB(p)
            if recolor_fn then r, g, b = recolor_fn(r, g, b, src_x, src_y) end
            dst:drawPixel(dst_x, dst_y, Color{ r = r, g = g, b = b, a = 255 })
          end
        end
      end
    end
  end
end

local function blit_all(dst, src, dx, dy, recolor_fn)
  blit(dst, src, 0, 0, src.width, src.height, dx, dy, false, recolor_fn)
end

-- Exact-palette slate blue ramp matching acad_main_roof.png!
local function to_slate_ramp(lum)
  if lum < 74 then return 34, 52, 92
  elseif lum < 102 then return 48, 76, 134
  elseif lum < 130 then return 64, 100, 168
  elseif lum < 162 then return 88, 126, 194
  else return 124, 162, 222
  end
end

-- Recolor genteng terakota (inn / house_cottage / dairy_house / kbw_blacksmith) -> biru-sabak Akademi
-- JAGA cerobong krem/batu, jendela dormer, kayu cokelat gelap, & outline tetap asli!
local function terracotta_to_slate(r, g, b)
  -- Terakota khas: r dominan tajam dibanding b (r - b >= 48) dan r > 125, namun bukan krem/kuning pucat (b < 115)
  if r > 120 and (r - b) >= 48 and b < 110 and (r - g) >= 24 then
    local lum = 0.299 * r + 0.587 * g + 0.114 * b
    return to_slate_ramp(lum)
  end
  return r, g, b
end

-- Recolor genteng emas-ochre (perm_balai_roof) -> biru-sabak Akademi, biarkan kubah tengah beraksen emas elegan!
local function gold_roof_to_slate(r, g, b, sx, sy)
  -- Biarkan puncak kubah oktagonal (x=54..98, y=38..84) tetap beraksen emas/batu hangat!
  if sx >= 55 and sx <= 97 and sy >= 38 and sy <= 98 then
    return r, g, b
  end
  -- Genteng emas: r > 110, g > 75, r - b >= 45
  if r > 100 and g > 65 and (r - b) >= 42 and b < 115 then
    local lum = 0.299 * r + 0.587 * g + 0.114 * b
    return to_slate_ramp(lum)
  end
  return r, g, b
end

-- Kuantisasi lembut opsional? TIDAK perlu blur — hanya buat 4 layer & ekspor 1:1 tajam!
local function make_acad(name, w, h, build_fn)
  local spr = Sprite(w, h, ColorMode.RGB)
  local l_pf = spr.layers[1]; l_pf.name = "PorchFloor"
  local l_bd = spr:newLayer(); l_bd.name = "Body"
  local l_fr = spr:newLayer(); l_fr.name = "FrontRailing"
  local l_rf = spr:newLayer(); l_rf.name = "Roof"

  local imgs = {}
  for _, lyr in ipairs({ l_pf, l_bd, l_fr, l_rf }) do
    local im = Image(w, h, ColorMode.RGB); im:clear(C.CLEAR)
    imgs[lyr.name] = im
  end
  build_fn(imgs.PorchFloor, imgs.Body, imgs.FrontRailing, imgs.Roof, w, h)
  for _, lyr in ipairs({ l_pf, l_bd, l_fr, l_rf }) do
    spr:newCel(lyr, 1, imgs[lyr.name], Point(0, 0))
  end

  spr:saveAs(SRC_DIR .. "/" .. name .. ".aseprite")

  local comp = Image(w, h, ColorMode.RGB); comp:clear(C.CLEAR)
  for _, lyr in ipairs({ l_pf, l_bd, l_fr, l_rf }) do
    comp:drawImage(imgs[lyr.name], Point(0, 0))
  end
  comp:saveAs(ACAD_DIR .. "/" .. name .. ".png")
  comp:saveAs(PROOF_DIR .. "/" .. name .. "_composite.png")

  local sheet = Image(w * 4 + 30, h + 20, ColorMode.RGB)
  sheet:clear(c(240, 235, 224))
  for idx, k in ipairs({ "PorchFloor", "Body", "FrontRailing", "Roof" }) do
    local ox = 6 + (idx - 1) * (w + 6)
    rect(sheet, ox - 1, 9, w + 2, h + 2, C.WALL_SH)
    rect(sheet, ox, 10, w, h, c(228, 222, 210))
    sheet:drawImage(imgs[k], Point(ox, 10))
  end
  sheet:saveAs(PROOF_DIR .. "/" .. name .. "_4layers.png")
  spr:close()
  return comp
end

-- =========================================================================
-- 1. BLD_MAIN (325x315) — Grand Academy Main Hall
--    Langsung dari aset master 4-layer hand-crafted acad_main_* proyek!
-- =========================================================================
local c_main = make_acad("bld_main", 325, 315, function(pf, bd, fr, rf)
  blit_all(pf, SRC.acad_pf, 0, 0)
  blit_all(bd, SRC.acad_bd, 0, 0)
  blit_all(fr, SRC.acad_fr, 0, 0)
  blit_all(rf, SRC.acad_rf, 0, 0)
end)

-- =========================================================================
-- 2. BLD_LIBRARY (168x216) — Medieval Monastic Library / Archive
--    Bentuk hasil riset Google: Perpustakaan kuno berkubah oktagonal di tengah
--    atap, jendela gotik lancet tinggi, & mawar kaca di pelana depan!
--    Dibangun dari perm_balai hand-crafted dengan atap di-recolor biru-sabak
--    Akademi (kubah oktagonal tetap beraksen emas kuningan elegan!).
-- =========================================================================
local c_lib = make_acad("bld_library", 168, 216, function(pf, bd, fr, rf)
  blit_all(pf, SRC.bal_pf, 8, 0)
  blit_all(bd, SRC.bal_bd, 8, 0)
  -- Tanpa pagar depan tambahan agar undakan batu perpustakaan tampak terbuka elegan
  blit_all(rf, SRC.bal_rf, 8, 0, gold_roof_to_slate)
end)

-- =========================================================================
-- 3. BLD_CANTEEN (277x279) — Medieval Refectory / Dining Hall
--    Bentuk hasil riset Google: Aula makan mahasiswa lebar & hangat ber-2
--    cerobong batu dapur besar, beranda batu terbuka, jendela kotak bunga!
-- =========================================================================
local c_cant = make_acad("bld_canteen", 277, 279, function(pf, bd, fr, rf)
  blit_all(pf, SRC.inn_pf, 0, 0)
  blit_all(bd, SRC.inn_bd, 0, 0)
  -- Beranda batu terbuka (tanpa pagar) agar siluet langsung berbeda dari bld_main & ramah untuk aula makan!
  blit_all(rf, SRC.inn_rf, 0, 0, function(r, g, b, sx, sy)
    if sy < 42 then return r, g, b end
    return terracotta_to_slate(r, g, b)
  end)
end)

-- =========================================================================
-- 4. BLD_CLINIC (266x247) — Medieval Apothecary & Healer Cottage
--    Bentuk hasil riset Google: Pondok apotek half-timbered asimetris dengan
--    jendela kotak bunga + konter berkanopi berisi botol ramuan & herbal!
-- =========================================================================
local c_clinic = make_acad("bld_clinic", 266, 247, function(pf, bd, fr, rf)
  blit_all(pf, SRC.dai_pf, 0, 0)
  blit_all(bd, SRC.dai_bd, 0, 0)

  -- 1) Ganti dua kaleng susu kiri HANYA di bawah kusen jendela (y >= 179!) agar jendela kayu tetap 100% UTUH!
  for sx = 34, 80, 10 do
    blit(bd, SRC.dai_bd, 94, 179, 10, 16, sx, 179)
    blit(bd, SRC.dai_bd, 94, 194, 10, 12, sx, 194)
  end
  -- Pot-pot herbal hijau-bunga rapi di bawah jendela apotek
  local function draw_herb_pot(img, x, y)
    rect(img, x - 1, y - 7, 12, 6, C.LEAF_D)
    rect(img, x, y - 8, 10, 5, C.LEAF_M)
    px(img, x + 2, y - 7, C.LEAF_L); px(img, x + 7, y - 8, C.LEAF_L)
    px(img, x + 3, y - 6, C.FLOWER_P); px(img, x + 6, y - 5, C.FLOWER_Y)
    hline(img, x, y - 9, 10, C.OUT)
    box(img, x - 1, y - 1, 12, 3, C.POT_L, C.OUT)
    box(img, x, y + 2, 10, 7, C.POT_M, C.OUT)
    vline(img, x + 1, y + 3, 5, C.POT_L)
  end
  draw_herb_pot(bd, 46, 194)
  draw_herb_pot(bd, 64, 195)

  -- 2) Ganti isi rak konter kanan (x=182..236, y=168..187) dari botol susu & keju jadi botol ramuan warna-warni & mortar!
  rect(bd, 182, 169, 54, 18, C.WOOD_D2)
  hline(bd, 182, 169, 54, C.OUT)
  -- 4 botol ramuan kaca (merah HP, hijau herbal, biru MP, kuning tonik) + mortar batu kecil
  local potions = {
    { x = 186, col = C.RED_M,   hi = C.RED_L },
    { x = 197, col = C.LEAF_M,  hi = C.LEAF_L },
    { x = 208, col = C.SLATE_L1,hi = C.CYAN_L },
    { x = 219, col = C.GOLD_M,  hi = C.GOLD_HI },
  }
  for _, pt in ipairs(potions) do
    box(bd, pt.x + 2, 171, 4, 4, C.WALL_HI, C.OUT)      -- leher & sumbat botol
    box(bd, pt.x, 175, 8, 11, pt.col, C.OUT)             -- badan ramuan
    vline(bd, pt.x + 2, 177, 7, pt.hi)                   -- kilau kaca
    px(bd, pt.x + 3, 172, C.WOOD_M2)                     -- gabus tutup
  end
  -- Mangkuk mortar & alu herbal di kanan konter
  box(bd, 229, 179, 6, 7, C.WALL_SH, C.OUT)
  hline(bd, 230, 180, 4, C.WALL_HI)
  px(bd, 233, 177, C.WALL_HI); px(bd, 234, 176, C.WALL_SH)

  -- 3) Atap biru-sabak dari dairy_house_roof + GANTI kepala sapi di dormer (x=118..148, y=80..108) jadi PLAKAT PALANG APOTEK!
  blit_all(rf, SRC.dai_rf, 0, 0, function(r, g, b, sx, sy)
    if sy < 32 then return r, g, b end -- jaga cerobong batu hangat
    return terracotta_to_slate(r, g, b)
  end)
  -- Bersihkan isi jendela dormer (x=119..147, y=82..108) dengan papan krem & palang penyembuh merah
  box(rf, 119, 82, 28, 26, C.WOOD_D1, C.OUT)
  box(rf, 122, 85, 22, 20, C.WALL_HI, C.OUT)
  rect(rf, 130, 88, 6, 14, C.RED_M)
  rect(rf, 126, 92, 14, 6, C.RED_M)
  vline(rf, 131, 89, 12, C.RED_L)
  hline(rf, 127, 93, 12, C.RED_L)
end)

-- =========================================================================
-- 5. BLD_FORGE (168x168) — Medieval Academy Blacksmith Smithy
--    Bentuk hasil riset Google: Bengkel pandai besi 1 lantai kokoh dengan
--    TUNGKU BATU API MENYALA TERANG & CEROBONG RAKSASA!
--    Langsung dari kbw_blacksmith hand-crafted dengan atap biru-sabak Akademi!
-- =========================================================================
local c_forge = make_acad("bld_forge", 168, 168, function(pf, bd, fr, rf)
  blit_all(pf, SRC.blk_pf, 0, 0)
  blit_all(bd, SRC.blk_bd, 0, 0)
  blit_all(rf, SRC.blk_rf, 0, 0, function(r, g, b, sx, sy)
    -- Jaga cerobong bata kiri (x < 44, y < 62) tetap warna bata hangat asli!
    if sx < 44 and sy < 62 then return r, g, b end
    -- Tangkap juga genteng terakota gelap sisi bayangan kanan pada kbw_blacksmith_roof
    if (sy < 60 or sy >= 78) and r > 94 and (r - b) >= 34 and b < 95 and (r - g) >= 18 then
      local lum = 0.299 * r + 0.587 * g + 0.114 * b
      return to_slate_ramp(lum)
    end
    return terracotta_to_slate(r, g, b)
  end)
end)

-- =========================================================================
-- 6. BLD_HOUSE (200x220) — Witchbrook Student Dormitory Cottage
--    Langsung dari patokan Village house_cottage hand-crafted dengan atap
--    di-recolor presisi ke biru-sabak Akademi + beranda batu kampus rapi!
-- =========================================================================
local c_house = make_acad("bld_house", 200, 220, function(pf, bd, fr, rf)
  -- Beranda batu kampus dari acad_main_porch_floor (disesuaikan lebar cottage)
  blit(pf, SRC.acad_pf, 14, 276, 86, 36, 12, 182)
  blit(pf, SRC.acad_pf, 126, 276, 48, 36, 76, 182)
  blit(pf, SRC.acad_pf, 224, 276, 86, 36, 102, 182)

  blit_all(bd, SRC.cot_bd, 0, 0)
  blit_all(rf, SRC.cot_rf, 0, 0, function(r, g, b, sx, sy)
    if sy < 30 then return r, g, b end -- jaga cerobong batu hangat
    return terracotta_to_slate(r, g, b)
  end)
end)

-- =========================================================================
-- 7. BLD_LAB (216x228) — Medieval Alchemist Tower-Workshop (ASIMETRIS!)
--    Bentuk hasil riset Google: Bengkel alkimia batu-kayu di kiri menyambung
--    dengan MENARA RUNCING OBSERVASI ALKIMIA di kanan!
--    Komponen asli: kbw_warehouse (kiri, atap biru-sabak) + menara runcing
--    perm_cathedral_roof & badan batu jendela gotik perm_cathedral_body (kanan)!
-- =========================================================================
local c_lab = make_acad("bld_lab", 216, 228, function(pf, bd, fr, rf)
  -- PorchFloor: lantai batu sepanjang sayap bengkel + dasar menara
  blit(pf, SRC.wrh_pf, 6, 121, 144, 36, 8, 186)
  blit(pf, SRC.acad_pf, 236, 276, 68, 36, 138, 186)

  -- Body Sayap Kiri: bengkel batu-kayu dari kbw_warehouse_body (x=8..154)
  blit(bd, SRC.wrh_bd, 7, 41, 140, 94, 10, 108)
  -- Bersihkan katrol di jendela atas tengah & ganti jendela rapi
  blit(bd, SRC.wrh_bd, 12, 62, 32, 22, 62, 130)
  blit(bd, SRC.wrh_bd, 21, 96, 24, 24, 66, 123)

  -- Body Sayap Kanan: Menara batu ramping (x=144..204, y=104..202)
  -- Pakai tekstur batu kapur & pilaster asli perm_cathedral + 2 jendela gotik biru!
  for py = 0, 84, 24 do
    local sh = math.min(24, 86 - py)
    blit(bd, SRC.acad_pf, 18, 263, 52, sh, 148, 108 + py, false, function(r, g, b)
      return math.min(244, math.floor(r * 1.14 + 12)),
             math.min(230, math.floor(g * 1.12 + 10)),
             math.min(202, math.floor(b * 1.08 + 4))
    end)
  end
  blit(bd, SRC.cat_bd, 52, 152, 10, 52, 144, 146)
  blit(bd, SRC.cat_bd, 52, 152, 10, 52, 194, 146)
  blit(bd, SRC.cat_bd, 52, 152, 10, 44, 144, 104)
  blit(bd, SRC.cat_bd, 52, 152, 10, 44, 194, 104)
  blit(bd, SRC.cat_bd, 10, 194, 42, 16, 144, 188)
  blit(bd, SRC.cat_bd, 128, 194, 22, 16, 182, 188)
  vline(bd, 144, 104, 100, C.OUT); vline(bd, 203, 104, 100, C.OUT)
  box(bd, 142, 148, 64, 5, C.WOOD_M1, C.OUT)
  -- Jendela gotik atas & bawah di menara alkimia (biru-sian berkilau!)
  local function recolor_gothic(r, g, b)
    if r > 160 and g < 110 and b < 110 then return 74, 148, 182 end
    return r, g, b
  end
  blit(bd, SRC.cat_bd, 20, 160, 22, 34, 163, 112, false, recolor_gothic)
  blit(bd, SRC.cat_bd, 20, 160, 22, 34, 163, 156, false, recolor_gothic)

  -- Roof Sayap Kiri: atap biru-sabak kbw_warehouse_roof (pelana tengah di-recolor biru-sabak juga!)
  blit(rf, SRC.wrh_rf, 5, 4, 145, 62, 8, 70, false, terracotta_to_slate)
  -- Cerobong batu uap alkimia di kiri atap
  blit(rf, SRC.cot_rf, 124, 1, 36, 30, 24, 48)

  -- Roof Sayap Kanan: MENARA KERUCUT RUNCING BIRU-SABAK ASLI perm_cathedral_roof!
  -- (x=54..106, y=58..122 adalah spire kerucut batu sabak + ruang lonceng, TANPA salib!)
  blit(rf, SRC.cat_rf, 50, 58, 60, 62, 144, 48)
  -- Tutup dasar menara kerucut dengan eave rapi
  box(rf, 140, 104, 68, 6, C.WOOD_D1, C.OUT)
  hline(rf, 141, 105, 66, C.WOOD_M2)
  -- Puncak bola kuningan astrolab alkimia (bukan salib gereja!)
  vline(rf, 174, 30, 20, C.OUT)
  vline(rf, 173, 30, 20, C.GOLD_M)
  box(rf, 170, 32, 8, 8, C.GOLD_M, C.OUT)
  rect(rf, 172, 34, 3, 3, C.GOLD_HI)
  hline(rf, 166, 36, 16, C.GOLD_D)
end)

-- =========================================================================
-- 8 & 9. BLD_GREENHOUSE & BLD_LAB_GLASS (168x188)
--    Victorian Botanical Conservatory & Glass Observatory Conservatory!
--    Bentuk hasil riset Google: BUKAN KOTAK!
--    - Atap kaca melengkung (barrel-vault) kiri-kanan
--    - Kubah/rotunda kaca melengkung tinggi di tengah berfinial besi/emas
--    - Pondasi batu lumut organik asli perm_cathedral + jalan batu acad_main
--    - Isi transparan berkarakter: tanaman pot & pakis rimbun (greenhouse)
--      vs meja kaca & labu penelitian biru-emas (lab_glass, 0 kristal melayang!)
-- =========================================================================
local function build_victorian_conservatory(name, is_observatory)
  return make_acad(name, 168, 188, function(pf, bd, fr, rf, w, h)
    -- PorchFloor: lantai batu kampus rapi
    blit(pf, SRC.acad_pf, 14, 276, 76, 34, 14, 152)
    blit(pf, SRC.acad_pf, 222, 276, 76, 34, 78, 152)
    blit(pf, SRC.acad_pf, 134, 284, 56, 30, 56, 156)

    -- Body (y=96..164): dinding kaca penuh di atas pondasi batu organik perm_cathedral!
    local bx, bw = 18, 132
    -- 1) Isi interior kaca (gradasi langit biru lembut + kilau diagonal)
    for py = 98, 148 do
      for px_i = bx + 2, bx + bw - 3 do
        local d = (px_i + py) % 18
        local col = (py < 114) and C.GLASS_M or C.GLASS_D
        if d == 0 or d == 1 then col = C.GLASS_HI
        elseif d == 2 or d == 3 then col = C.GLASS_L
        end
        px(bd, px_i, py, col)
      end
    end

    if not is_observatory then
      -- GREENHOUSE: Tanaman pakis rimbun, bunga warna-warni, & pot terakota di balik kaca!
      for _, gx in ipairs({ 26, 44, 110, 128 }) do
        -- Semak tanaman hijau rimbun di dalam kaca
        rect(bd, gx - 4, 118, 16, 18, C.LEAF_D)
        rect(bd, gx - 2, 114, 12, 18, C.LEAF_M)
        rect(bd, gx, 112, 8, 8, C.LEAF_L)
        px(bd, gx + 1, 116, C.FLOWER_P); px(bd, gx + 6, 120, C.FLOWER_Y)
        px(bd, gx + 3, 124, C.LEAF_L); px(bd, gx - 1, 126, C.LEAF_L)
        -- Pot terakota di dalam rumah kaca
        box(bd, gx - 1, 134, 10, 8, C.POT_M, C.DARK_OUT)
        hline(bd, gx, 135, 8, C.POT_L)
      end
      -- Kilau kaca tipis di depan tanaman (efek kaca transparan asli!)
      for py = 100, 142 do
        for px_i = bx + 4, bx + bw - 5 do
          if (px_i + py) % 22 == 0 then px(bd, px_i, py, C.GLASS_W) end
        end
      end
    else
      -- LAB_GLASS: Meja kayu & labu/bejana penelitian kaca biru-emas di balik kaca!
      box(bd, 24, 132, 36, 12, C.WOOD_D1, C.DARK_OUT)
      box(bd, 108, 132, 36, 12, C.WOOD_D1, C.DARK_OUT)
      hline(bd, 25, 133, 34, C.WOOD_M2); hline(bd, 109, 133, 34, C.WOOD_M2)
      -- Labu ukur & bola gelas kaca di atas meja
      for _, lx in ipairs({ 30, 44, 116, 130 }) do
        box(bd, lx, 122, 7, 10, C.CYAN_L, C.DARK_OUT)
        vline(bd, lx + 2, 124, 6, C.GLASS_W)
        box(bd, lx + 2, 118, 3, 4, C.GOLD_HI, C.DARK_OUT)
      end
      for py = 100, 142 do
        for px_i = bx + 4, bx + bw - 5 do
          if (px_i + py) % 20 == 0 then px(bd, px_i, py, C.GLASS_W) end
        end
      end
    end

    -- 2) Pondasi batu lumut gelap asli perm_cathedral (y=146..162)
    blit(bd, SRC.cat_bd, 10, 194, 44, 16, 18, 146)
    blit(bd, SRC.cat_bd, 10, 194, 44, 16, 62, 146)
    blit(bd, SRC.cat_bd, 106, 194, 44, 16, 106, 146)

    -- 3) Rangka besi tempa / kayu gelap Victorian (vertikal & busur kecil atas)
    local frame_col = is_observatory and C.IRON_M or C.IRON_D
    local frame_hi  = is_observatory and C.IRON_L or C.IRON_M
    for _, mx in ipairs({ 18, 40, 62, 102, 124, 146 }) do
      box(bd, mx, 96, 4, 66, frame_col, C.OUT)
      vline(bd, mx + 1, 97, 64, frame_hi)
    end
    box(bd, 16, 94, 136, 5, frame_col, C.OUT); hline(bd, 17, 95, 134, frame_hi)
    box(bd, 18, 116, 132, 3, frame_col, C.OUT)

    -- 4) Pintu kaca-kayu ganda lengkung di tengah (x=66..102, y=114..162)
    box(bd, 66, 114, 36, 48, C.WOOD_M1, C.OUT)
    box(bd, 69, 117, 14, 24, C.GLASS_L, C.OUT)
    box(bd, 85, 117, 14, 24, C.GLASS_L, C.OUT)
    -- Kilau diagonal di kaca pintu
    for k = 0, 10 do
      px(bd, 71 + k, 130 - k, C.GLASS_W)
      px(bd, 87 + k, 130 - k, C.GLASS_W)
    end
    box(bd, 69, 143, 14, 17, C.WOOD_M2, C.OUT)
    box(bd, 85, 143, 14, 17, C.WOOD_M2, C.OUT)
    px(bd, 80, 146, C.GOLD_HI); px(bd, 87, 146, C.GOLD_HI)

    -- Roof: ATAP KACA MELENGKUNG (BARREL-VAULT KIRI-KANAN + KUBAH/ROTUNDA TINGGI TENGAH!)
    -- A. Sayap Kiri & Kanan: Barrel-Vault Glass Roof (melengkung lembut di tepi atas!)
    local r_top = 56
    local r_bot = 98
    for x = 14, 153 do
      -- Tepi melengkung lembut di kiri (x=14..24) dan kanan (x=143..153)
      local drop = 0
      if x < 24 then drop = math.floor(((24 - x) / 10)^2 * 10)
      elseif x > 143 then drop = math.floor(((x - 143) / 10)^2 * 10)
      end
      local y0 = r_top + drop
      px(rf, x, y0, C.OUT); px(rf, x, y0 + 1, frame_hi)
      for py = y0 + 2, r_bot - 1 do
        local col = (py < y0 + 14) and C.GLASS_L or ((py < y0 + 28) and C.GLASS_M or C.GLASS_D)
        local d = (x + py) % 16
        if d == 0 or d == 1 then col = C.GLASS_W
        elseif d == 2 then col = C.GLASS_HI
        elseif (not is_observatory) and py > r_bot - 16 and ((x * 5 + py * 3) % 11 < 3) then
          col = C.LEAF_M
        end
        px(rf, x, py, col)
      end
      px(rf, x, r_bot, C.OUT)
    end
    -- Rusuk lengkung besi tempa vertikal pada atap barrel-vault
    for _, rx_i in ipairs({ 18, 36, 54, 114, 132, 148 }) do
      vline(rf, rx_i - 1, r_top + 2, r_bot - r_top - 2, C.OUT)
      vline(rf, rx_i,     r_top + 2, r_bot - r_top - 2, frame_col)
      vline(rf, rx_i + 1, r_top + 2, r_bot - r_top - 2, frame_hi)
      vline(rf, rx_i + 2, r_top + 2, r_bot - r_top - 2, C.OUT)
    end
    -- Balok purlin horizontal & cresting besi hias di puncak
    box(rf, 16, r_top + 16, 136, 3, frame_col, C.OUT)
    box(rf, 14, r_bot - 4, 140, 5, frame_col, C.OUT); hline(rf, 15, r_bot - 3, 138, frame_hi)
    for cx_f = 26, 52, 6 do vline(rf, cx_f, r_top - 3, 4, C.OUT); px(rf, cx_f, r_top - 3, frame_hi) end
    for cx_f = 116, 142, 6 do vline(rf, cx_f, r_top - 3, 4, C.OUT); px(rf, cx_f, r_top - 3, frame_hi) end

    -- B. KUBAH / ROTUNDA KACA TENGAH MELENGKUNG TINGGI (x=54..114, y=22..96)!
    local dcx = 84
    local drx = is_observatory and 34 or 30
    local dry = is_observatory and 46 or 38
    local dbase = 66
    -- Bagian drum bawah rotunda (dinding kaca vertikal di atas atap)
    for py = dbase, r_bot - 4 do
      for px_i = dcx - drx, dcx + drx do
        local edge = (px_i == dcx - drx or px_i == dcx + drx)
        if edge then px(rf, px_i, py, C.OUT)
        else
          local col = C.GLASS_M
          if (px_i + py) % 14 <= 1 then col = C.GLASS_W
          elseif (px_i + py) % 14 == 2 then col = C.GLASS_HI
          end
          px(rf, px_i, py, col)
        end
      end
    end
    -- Kubah kaca melengkung setengah elips!
    for py = dbase - dry, dbase do
      local ny = (dbase - py) / dry
      if ny >= 0 and ny <= 1.0 then
        local span = math.floor(math.sqrt(math.max(0, 1.0 - ny * ny)) * drx)
        for dx = -span, span do
          local px_i = dcx + dx
          local is_out = (math.abs(dx) >= span - 1) or (py == dbase - dry)
          if is_out then
            px(rf, px_i, py, C.OUT)
          else
            -- Shading kubah 3D: sisi kiri lebih terang berkilau, sisi kanan biru kaca lebih dalam
            local col = (dx < 0) and C.GLASS_L or C.GLASS_M
            if dx < -math.floor(span * 0.35) and ny > 0.25 then col = C.GLASS_HI end
            if dx > math.floor(span * 0.45) then col = C.GLASS_D end
            -- Kilau refleksi melengkung
            if math.abs(dx + math.floor(span * 0.45)) <= 1 and ny > 0.25 and ny < 0.82 then col = C.GLASS_W end
            px(rf, px_i, py, col)
          end
        end
      end
    end
    -- Rusuk melengkung besi tempa pada kubah (5 rusuk simetris membentuk kubah Victorian asli!)
    for _, frac in ipairs({ -0.62, -0.30, 0.0, 0.30, 0.62 }) do
      for py = dbase - dry + 2, r_bot - 4 do
        local ny = math.max(0, (dbase - py) / dry)
        local span = (py < dbase) and math.floor(math.sqrt(math.max(0, 1.0 - ny * ny)) * drx) or drx
        local rx_rib = dcx + math.floor(frac * span)
        px(rf, rx_rib - 1, py, C.OUT)
        px(rf, rx_rib, py, (frac <= 0) and frame_hi or frame_col)
        px(rf, rx_rib + 1, py, C.OUT)
      end
    end
    -- Cincin horizontal kubah
    for _, hy in ipairs({ dbase - math.floor(dry * 0.48), dbase, dbase + 14 }) do
      local ny = math.max(0, (dbase - hy) / dry)
      local span = (hy < dbase) and math.floor(math.sqrt(math.max(0, 1.0 - ny * ny)) * drx) or drx
      box(rf, dcx - span, hy, span * 2 + 1, 3, frame_col, C.OUT)
      hline(rf, dcx - span + 1, hy + 1, span * 2 - 1, is_observatory and C.GOLD_M or frame_hi)
    end
    -- Puncak finial kubah (besi tempa untuk greenhouse, bola astrolab emas untuk observatory!)
    local top_y = dbase - dry
    if is_observatory then
      box(rf, dcx - 5, top_y - 4, 11, 5, C.GOLD_M, C.OUT)
      vline(rf, dcx, top_y - 16, 13, C.OUT)
      vline(rf, dcx - 1, top_y - 16, 13, C.GOLD_HI)
      box(rf, dcx - 4, top_y - 14, 9, 8, C.GOLD_M, C.OUT)
      rect(rf, dcx - 2, top_y - 12, 3, 3, C.GOLD_HI)
    else
      box(rf, dcx - 5, top_y - 3, 11, 4, frame_col, C.OUT)
      vline(rf, dcx, top_y - 12, 10, C.OUT)
      vline(rf, dcx - 1, top_y - 11, 9, frame_hi)
      box(rf, dcx - 2, top_y - 10, 5, 4, frame_hi, C.OUT)
    end
  end)
end

local c_green = build_victorian_conservatory("bld_greenhouse", false)
local c_labg  = build_victorian_conservatory("bld_lab_glass",  true)

-- =========================================================================
-- BUKTI WAJIB #1: Perbandingan 1:1 Akademi V2 vs Patokan Village
-- =========================================================================
local function composite_of(pf, bd, fr, rf)
  local out = Image(pf.width, pf.height, ColorMode.RGB); out:clear(C.CLEAR)
  out:drawImage(pf, Point(0, 0)); out:drawImage(bd, Point(0, 0))
  out:drawImage(fr, Point(0, 0)); out:drawImage(rf, Point(0, 0))
  return out
end

local ref_arka = composite_of(SRC.arka_pf, SRC.arka_bd, SRC.arka_fr, SRC.arka_rf)
local ref_cot  = composite_of(SRC.cot_pf,  SRC.cot_bd,  SRC.cot_fr,  SRC.cot_rf)

local pad = 16
local r1 = { ref_arka, ref_cot, c_main }
local r2 = { c_lib, c_cant, c_clinic, c_house }
local r3 = { c_forge, c_lab, c_green, c_labg }

local function rm(items)
  local tw, mh = pad, 0
  for _, im in ipairs(items) do tw = tw + im.width + pad; if im.height > mh then mh = im.height end end
  return tw, mh
end

local w1, h1 = rm(r1); local w2, h2 = rm(r2); local w3, h3 = rm(r3)
local cw = math.max(w1, w2, w3)
local ch = pad + h1 + pad + h2 + pad + h3 + pad
local cmp = Image(cw, ch, ColorMode.RGB)
cmp:clear(c(122, 152, 88))

local function place_row(items, ry, rh)
  local cx = pad
  for _, im in ipairs(items) do cmp:drawImage(im, Point(cx, ry + rh - im.height)); cx = cx + im.width + pad end
end
place_row(r1, pad, h1)
place_row(r2, pad + h1 + pad, h2)
place_row(r3, pad + h1 + pad + h2 + pad, h3)
cmp:saveAs(PROOF_DIR .. "/comparison_1to1_academy_vs_village.png")
print("BATCH2_V2_HANDCRAFTED_OK")
