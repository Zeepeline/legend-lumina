-- ============================================================================
-- Legenda Lumina — Batch 3B Hand-Crafted 50° Orthogonal City Buildings (Pass 2 Polished)
-- Dibangun 100% dari KOMPONEN HAND-CRAFTED ASLI proyek (godot/assets/art/buildings/layered/)
-- tanpa resize / tanpa blur / 0 file .py:
--   1. wide_townhouse          (224x228) : Medieval Wide 2-Story Jetty Townhouse (Slate Roof)
--   2. corner_l_house          (216x232) : Medieval Cross-Gable L-Wing Townhouse (Terracotta)
--   3. industrial_row          (224x220) : Hanseatic Stone-Undercroft Row House (Kota Bawah)
--   4. city_service_inn        (234x256) : Medieval Compact Coaching Inn & Tavern
--   5. city_service_bakery     (224x224) : Medieval Half-Timbered Bakehouse & Bread Shop
--   6. city_service_apothecary (224x224) : Medieval Herbalist & Apothecary Storefront
-- ============================================================================

local BASE      = "/Users/herlambang/Documents/legend-lumina"
local LAYER_DIR = BASE .. "/godot/assets/art/buildings/layered"
local SRC_DIR   = BASE .. "/tools/art/buildings_50deg"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch3b"

local function c(r, g, b, a)
  return Color{ r = r, g = g, b = b, a = a or 255 }
end

local C = {
  CLEAR     = c(0, 0, 0, 0),
  OUT       = c(54, 5, 1),       -- #360501 outline utama Village
  DARK_OUT  = c(46, 30, 34),     -- #2e1e22
  WALL      = c(230, 204, 167),  -- #e6cca7
  WALL_SH   = c(214, 184, 146),  -- #d6b892
  WALL_HI   = c(254, 238, 216),  -- #feeed8
  WOOD_D2   = c(93, 34, 20),     -- #5d2214
  WOOD_D1   = c(103, 56, 39),    -- #673827
  WOOD_M1   = c(112, 70, 46),    -- #70462e
  WOOD_M2   = c(157, 85, 50),    -- #9d5532
  WOOD_L1   = c(160, 106, 81),   -- #a06a51
  WOOD_HI   = c(178, 138, 107),  -- #b28a6b
  ROOF_D2   = c(143, 48, 21),    -- #8f3015
  ROOF_D1   = c(169, 67, 34),    -- #a94322
  ROOF_M    = c(196, 85, 44),    -- #c4552c
  ROOF_L1   = c(213, 111, 77),   -- #d56f4d
  ROOF_HI   = c(227, 145, 99),   -- #e39163
  SLATE_D2  = c(31, 53, 72),
  SLATE_D1  = c(44, 85, 110),
  SLATE_M   = c(60, 110, 145),
  SLATE_L1  = c(87, 148, 184),
  SLATE_HI  = c(126, 187, 214),
  STONE_D   = c(74, 70, 72),
  STONE_G   = c(110, 104, 106),
  STONE_B   = c(116, 87, 74),
  STONE_L   = c(162, 152, 142),
  GLASS_D   = c(44, 85, 110),
  GLASS_M   = c(66, 134, 166),
  GLASS_L   = c(104, 180, 204),
  GLASS_HI  = c(146, 204, 216),
  LEAF_D    = c(61, 91, 30),
  LEAF_M    = c(90, 120, 52),
  LEAF_L    = c(125, 146, 85),
  GOLD_D    = c(172, 108, 36),
  GOLD_M    = c(213, 143, 58),
  GOLD_HI   = c(242, 198, 104),
  RED_D     = c(126, 36, 30),
  RED_M     = c(186, 62, 46),
  RED_L     = c(222, 104, 84),
  IRON_D    = c(58, 60, 68),
  IRON_M    = c(96, 100, 110),
  IRON_L    = c(140, 144, 154),
}

local function load_img(name)
  return Image{ fromFile = LAYER_DIR .. "/" .. name }
end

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

  dai_pf  = load_img("dairy_house_porch_floor.png"),
  dai_bd  = load_img("dairy_house_body.png"),
  dai_rf  = load_img("dairy_house_roof.png"),

  blk_rf  = load_img("kbw_blacksmith_roof.png"),

  wrh_pf  = load_img("kbw_warehouse_porch_floor.png"),
  wrh_bd  = load_img("kbw_warehouse_body.png"),
  wrh_rf  = load_img("kbw_warehouse_roof.png"),
}

local function px(img, x, y, col)
  if x >= 0 and y >= 0 and x < img.width and y < img.height then
    img:drawPixel(x, y, col)
  end
end

local function rect(img, x, y, w, h, col)
  for j = y, y + h - 1 do
    for i = x, x + w - 1 do px(img, i, j, col) end
  end
end

local function hline(img, x, y, w, col) rect(img, x, y, w, 1, col) end
local function vline(img, x, y, h, col) rect(img, x, y, 1, h, col) end

local function box(img, x, y, w, h, fill, out)
  rect(img, x, y, w, h, fill)
  hline(img, x, y, w, out); hline(img, x, y + h - 1, w, out)
  vline(img, x, y, h, out); vline(img, x + w - 1, y, h, out)
end

-- Salin sub-persegi panjang 1:1 (tanpa resize, murni piksel hand-crafted!)
local function blit(dst, src, sx, sy, sw, sh, dx, dy, flip_x, recolor_fn)
  for j = 0, sh - 1 do
    local src_y = sy + j
    local dst_y = dy + j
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
            if recolor_fn then
              r, g, b = recolor_fn(r, g, b, src_x, src_y)
            end
            dst:drawPixel(dst_x, dst_y, Color{ r = r, g = g, b = b, a = 255 })
          end
        end
      end
    end
  end
end

-- Ramp warna biru-sabak kota diskrit (5 nada tajam!)
local function to_slate_city(lum)
  if lum < 74 then return 31, 53, 72
  elseif lum < 102 then return 44, 85, 110
  elseif lum < 130 then return 60, 110, 145
  elseif lum < 162 then return 87, 148, 184
  else return 126, 187, 214
  end
end

-- Ramp biru-sabak gelap industri (Kota Bawah, 5 nada tajam!)
local function to_slate_industrial(lum)
  if lum < 74 then return 28, 42, 56
  elseif lum < 102 then return 42, 62, 82
  elseif lum < 130 then return 58, 82, 104
  elseif lum < 162 then return 82, 108, 130
  else return 112, 138, 158
  end
end

-- Recolor genteng terakota (house_cottage_roof) -> biru-sabak kota (menjaga kayu/dormer/kaca/outline!)
local function terracotta_to_slate(r, g, b)
  if r > 120 and (r - b) >= 48 and b < 110 and (r - g) >= 24 then
    local lum = 0.299 * r + 0.587 * g + 0.114 * b
    return to_slate_city(lum)
  end
  return r, g, b
end

-- Recolor genteng terakota -> biru-sabak gelap industri
local function terracotta_to_ind_slate(r, g, b)
  if r > 120 and (r - b) >= 48 and b < 110 and (r - g) >= 24 then
    local lum = 0.299 * r + 0.587 * g + 0.114 * b
    return to_slate_industrial(lum)
  end
  return r, g, b
end

-- Recolor kanopi biru dairy_house -> merah-terakota toko roti (menjaga krem & outline!)
local function awning_blue_to_red(r, g, b)
  if b > r + 14 and b > 75 then
    local lum = 0.299 * r + 0.587 * g + 0.114 * b
    if lum < 85 then return 126, 36, 30
    elseif lum < 125 then return 186, 62, 46
    else return 213, 111, 77
    end
  end
  return r, g, b
end

-- Recolor kanopi biru dairy_house -> hijau-lumut herbal apotek (menjaga krem & outline!)
local function awning_blue_to_green(r, g, b)
  if b > r + 14 and b > 75 then
    local lum = 0.299 * r + 0.587 * g + 0.114 * b
    if lum < 85 then return 61, 91, 30
    elseif lum < 125 then return 90, 120, 52
    else return 125, 146, 85
    end
  end
  return r, g, b
end

-- Cerahkan kaca jendela biru tua inn_body menjadi biru langit Village yang segar
local function brighten_window_glass(r, g, b)
  if b > r + 10 and b > 60 and r < 95 then
    local lum = 0.299 * r + 0.587 * g + 0.114 * b
    if lum < 68 then return 44, 85, 110
    elseif lum < 96 then return 66, 134, 166
    else return 104, 180, 204
    end
  end
  return r, g, b
end

-- Helper: isi dinding batu abu-abu MURNI dari kbw_warehouse_body (x=15..22 = 8 px murni tanpa jendela & tanpa tiang!)
local function fill_pure_grey_stone(img, x0, y0, w, h, recolor_fn)
  -- wrh_bd(15..22, 86..133) adalah 8x48 px batu abu-abu murni! Stagger setiap 8 px agar organik
  local x = x0
  local idx = 0
  while x < x0 + w do
    local sw = math.min(8, x0 + w - x)
    local sx = (idx % 2 == 0) and 15 or 131
    blit(img, SRC.wrh_bd, sx, 86, sw, math.min(48, h), x, y0, (idx % 3 == 1), recolor_fn)
    x = x + sw
    idx = idx + 1
  end
end

-- Helper: isi dinding bata hangat MURNI dari inn_body (x=17..30 = 14 px murni tanpa bingkai jendela!)
-- Menghindari bayangan pagar di y>=212 dengan mengambil y=178..211 lalu pondasi batu bawah y=212..223!
local function fill_pure_warm_brick(img, x0, y0, w, h)
  -- inn_bd(17..30, 178..211) = 14x34 px bata hangat murni; (246..259, 178..211) = 14x34 px variasi kanan!
  local x = x0
  local idx = 0
  while x < x0 + w do
    local sw = math.min(14, x0 + w - x)
    local sx = (idx % 2 == 0) and 17 or 246
    local h1 = math.min(34, h)
    blit(img, SRC.inn_bd, sx, 178, sw, h1, x, y0)
    if h > 34 then
      -- Baris bawah bata + pondasi batu bersih (cot_bd x=20..33, y=179..190 -> 12 px pondasi batu rapi!)
      local rem = h - 34
      blit(img, SRC.inn_bd, sx, 186, sw, math.min(rem, 6), x, y0 + 34)
      if rem > 6 then
        blit(img, SRC.cot_bd, 20, 181, sw, math.min(rem - 6, 10), x, y0 + 40)
      end
    end
    x = x + sw
    idx = idx + 1
  end
end

-- Helper: susun atap genteng 1:1 modular lebar 219 px (x=3..221) dari house_cottage_roof
-- BEBAS potongan cerobong & BEBAS celah bubungan tengah (periode genteng persis 11 px!)
local function build_cot_roof_224(rf, y_ridge, recolor_fn)
  -- 1) Bubungan atap 100% mulus rata dari segmen tengah datar cot_rf (x=48..116 bebas cerobong!)
  blit(rf, SRC.cot_rf, 1, 28, 48, 15, 3, y_ridge, false, recolor_fn)        -- ujung kiri & transisi mulus (x=3..50)
  blit(rf, SRC.cot_rf, 49, 28, 66, 15, 51, y_ridge, false, recolor_fn)      -- bubungan datar tengah kiri (x=51..116)
  blit(rf, SRC.cot_rf, 49, 28, 66, 15, 117, y_ridge, false, recolor_fn)     -- bubungan datar tengah kanan (x=117..182)
  blit(rf, SRC.cot_rf, 160, 28, 39, 15, 183, y_ridge, false, recolor_fn)    -- transisi & ujung kanan (x=183..221)

  -- 2) Bidang genteng 1:1 (y_ridge+15 .. y_ridge+95, bebas dormer & bebas seam!)
  local function stamp_shingles(sy, sh, dy)
    blit(rf, SRC.cot_rf, 1, sy, 15, sh, 3, dy, false, recolor_fn)       -- x=3..17
    blit(rf, SRC.cot_rf, 94, sy, 88, sh, 18, dy, false, recolor_fn)     -- x=18..105 (8 x 11px)
    blit(rf, SRC.cot_rf, 94, sy, 88, sh, 106, dy, false, recolor_fn)    -- x=106..193 (8 x 11px)
    blit(rf, SRC.cot_rf, 171, sy, 11, sh, 194, dy, false, recolor_fn)   -- x=194..204 (1 x 11px)
    blit(rf, SRC.cot_rf, 182, sy, 17, sh, 205, dy, false, recolor_fn)   -- x=205..221 (right bargeboard)
  end

  stamp_shingles(43, 51, y_ridge + 15)   -- y_ridge+15 .. y_ridge+65
  stamp_shingles(111, 30, y_ridge + 66)  -- y_ridge+66 .. y_ridge+95 (termasuk eave shadow bersih!)
end

-- Helper: stamp 1 dormer 1:1 dari house_cottage_roof (x=31..87, y=41..115 -> 57x75)
local function stamp_cot_dormer(rf, dx, dy, recolor_fn)
  blit(rf, SRC.cot_rf, 31, 41, 57, 75, dx, dy, false, recolor_fn)
end

-- Helper: buat teras batu kota datar lebar ~204 px (x=10..213) dari inn_porch_floor
local function build_city_porch_224(pf, y_top, stairs_x, recolor_fn)
  blit(pf, SRC.inn_pf, 14, 238, 72, 35, 10, y_top, false, recolor_fn)
  blit(pf, SRC.inn_pf, 22, 238, 64, 35, 82, y_top, false, recolor_fn)
  blit(pf, SRC.inn_pf, 190, 238, 72, 35, 142, y_top, false, recolor_fn)
  blit(pf, SRC.inn_pf, 109, 240, 59, 39, stairs_x, y_top + 2, false, recolor_fn)
end

-- Helper: buat Lantai 2 bersih tanpa diagonal cutout inn_bd!
local function build_clean_floor2(bd, x0, y0, w, h, with_flowers, plaster_col)
  local pcol = plaster_col or C.WALL
  -- Isi latar plester solid utuh
  rect(bd, x0 + 2, y0 + 2, w - 4, h - 4, pcol)
  -- Bayangan eave atas tipis
  hline(bd, x0 + 2, y0 + 1, w - 4, C.OUT)
  hline(bd, x0 + 2, y0 + 2, w - 4, C.WALL_SH)
  hline(bd, x0 + 2, y0 + 3, w - 4, C.WALL_SH)
  -- Aksen plester organik halus
  rect(bd, x0 + math.floor(w * 0.44), y0 + 12, 6, 1, C.WALL_HI)
  rect(bd, x0 + math.floor(w * 0.54), y0 + 24, 7, 1, C.WALL_SH)
  -- Tiang sudut kiri & kanan + balok diagonal sudut asli inn_bd (murni sudut x=13..33 & 242..262!)
  blit(bd, SRC.inn_bd, 13, 136, 20, 42, x0, y0)
  blit(bd, SRC.inn_bd, 243, 136, 20, 42, x0 + w - 20, y0)
  -- Jika plaster lebih redup (industrial_row), sesuaikan sudut kiri/kanan agar menyatu
  if plaster_col then
    for py = y0 + 2, y0 + h - 4 do
      for px_i = x0 + 4, x0 + w - 5 do
        local p = bd:getPixel(px_i, py)
        if app.pixelColor.rgbaA(p) > 128 then
          local r, g, b = app.pixelColor.rgbaR(p), app.pixelColor.rgbaG(p), app.pixelColor.rgbaB(p)
          if r > 220 and g > 194 and b > 155 then
            bd:drawPixel(px_i, py, pcol)
          end
        end
      end
    end
  end
  -- Garis tepi luar vertikal
  vline(bd, x0, y0, h, C.OUT)
  vline(bd, x0 + w - 1, y0, h, C.OUT)
  -- Bersihkan sisa garis tipis inn_bd tepat di atas balok jetty
  rect(bd, x0 + 5, y0 + h - 7, w - 10, 2, pcol)
  -- Balok horizontal pemisah lantai 1 & 2 (jetty overhang!)
  box(bd, x0, y0 + h - 5, w, 5, C.WOOD_D1, C.OUT)
  hline(bd, x0 + 1, y0 + h - 4, w - 2, C.WOOD_M2)

  if with_flowers then
    -- 2 jendela berdaun & kotak bunga bersih dari inn_bd (HANYA x=33..76 & x=200..243, bebas gable notch!)
    blit(bd, SRC.inn_bd, 33, 143, 44, 33, x0 + 20, y0 + 7, false, brighten_window_glass)
    blit(bd, SRC.inn_bd, 200, 143, 44, 33, x0 + w - 64, y0 + 7, false, brighten_window_glass)
  end
end

-- Helper: gambar tong kayu kokoh 50° (18x24 px) untuk industrial_row FrontRailing
local function draw_barrel(img, x, y)
  for dy = 0, 22 do
    local inset = 0
    if dy == 0 or dy == 22 then inset = 3
    elseif dy == 1 or dy == 2 or dy == 20 or dy == 21 then inset = 2
    elseif dy == 3 or dy == 4 or dy == 18 or dy == 19 then inset = 1
    end
    local x0 = x + inset
    local x1 = x + 17 - inset
    for cx = x0, x1 do
      if cx == x0 or cx == x1 or dy == 0 or dy == 22 then
        px(img, cx, y + dy, C.OUT)
      elseif dy <= 4 then
        if dy == 4 then px(img, cx, y + dy, C.OUT)
        elseif dy == 1 then px(img, cx, y + dy, C.WOOD_HI)
        else px(img, cx, y + dy, ((cx - x) % 4 == 0) and C.WOOD_D1 or C.WOOD_L1)
        end
      elseif dy == 7 or dy == 8 or dy == 16 or dy == 17 then
        local ic = (dy == 7 or dy == 16) and C.IRON_L or C.IRON_D
        if cx < x + 4 or cx > x + 13 then ic = C.IRON_D end
        px(img, cx, y + dy, ic)
      else
        local col = C.WOOD_M2
        if cx <= x0 + 2 then col = C.WOOD_D2
        elseif cx <= x0 + 4 then col = C.WOOD_D1
        elseif cx >= x1 - 2 then col = C.WOOD_D2
        elseif cx >= x1 - 4 then col = C.WOOD_M1
        elseif cx >= x + 6 and cx <= x + 9 then col = C.WOOD_HI
        end
        if (cx == x + 5 or cx == x + 9 or cx == x + 12) and dy > 4 and dy < 21 then
          col = C.WOOD_D2
        end
        px(img, cx, y + dy, col)
      end
    end
  end
  hline(img, x + 1, y + 9, 16, C.OUT)
  hline(img, x + 1, y + 18, 16, C.OUT)
end

-- Helper: papan gantung besi + ikon mungil (14x16 px)
local function draw_hanging_sign(img, x, y, kind)
  hline(img, x - 2, y, 16, C.OUT)
  hline(img, x - 1, y + 1, 14, C.IRON_L)
  px(img, x + 2, y + 2, C.OUT); px(img, x + 11, y + 2, C.OUT)
  box(img, x, y + 3, 14, 13, C.WOOD_D1, C.OUT)
  box(img, x + 2, y + 5, 10, 9, C.WALL_HI, C.WOOD_D2)
  if kind == "inn" then
    box(img, x + 4, y + 7, 5, 5, C.GOLD_M, C.OUT)
    hline(img, x + 5, y + 7, 3, C.GOLD_HI)
    vline(img, x + 9, y + 8, 3, C.OUT)
  elseif kind == "bakery" then
    rect(img, x + 4, y + 8, 6, 4, C.GOLD_M)
    hline(img, x + 5, y + 7, 4, C.GOLD_HI)
    px(img, x + 6, y + 9, C.ROOF_D1); px(img, x + 8, y + 9, C.ROOF_D1)
    hline(img, x + 4, y + 12, 6, C.OUT)
  elseif kind == "apothecary" then
    rect(img, x + 5, y + 9, 4, 3, C.STONE_G)
    px(img, x + 6, y + 7, C.LEAF_L); px(img, x + 7, y + 6, C.LEAF_L)
    px(img, x + 5, y + 8, C.LEAF_D); px(img, x + 8, y + 8, C.LEAF_D)
  end
end

-- Helper: pot tanaman herbal terakota rapi
local function draw_herb_pot(img, x, y)
  rect(img, x - 1, y - 6, 12, 5, C.LEAF_D)
  rect(img, x, y - 7, 10, 4, C.LEAF_M)
  px(img, x + 2, y - 7, C.LEAF_L); px(img, x + 7, y - 7, C.LEAF_L)
  px(img, x + 4, y - 8, C.LEAF_L); px(img, x + 6, y - 6, C.GOLD_HI)
  hline(img, x, y - 8, 10, C.OUT)
  box(img, x - 1, y - 1, 12, 3, C.ROOF_L1, C.OUT)
  box(img, x, y + 2, 10, 6, C.ROOF_M, C.OUT)
  vline(img, x + 1, y + 3, 4, C.ROOF_HI)
  vline(img, x + 8, y + 3, 4, C.ROOF_D2)
end

-- Helper: jendela bengkel/pekerja tanpa kotak bunga (kaca biru langit tajam + daun jendela kayu!)
local function draw_artisan_window(img, wx, wy)
  -- Daun jendela kiri & kanan dari inn_bd (tanpa kotak bunga!)
  blit(img, SRC.inn_bd, 33, 146, 10, 19, wx, wy + 2)
  blit(img, SRC.inn_bd, 66, 146, 10, 19, wx + 32, wy + 2)
  -- Kaca 4-kotak biru langit tajam dari kbw_warehouse_body (24x24 -> pangkas rapi 22x21!)
  blit(img, SRC.wrh_bd, 22, 96, 22, 22, wx + 10, wy)
  -- Ambang atas & bawah kayu rapi
  box(img, wx + 8, wy - 1, 26, 3, C.WOOD_D1, C.OUT)
  box(img, wx + 8, wy + 21, 26, 4, C.WOOD_D1, C.OUT)
  hline(img, wx + 9, wy + 22, 24, C.WOOD_M2)
end

-- Hitung jumlah warna RGB unik (alpha > 128) untuk Bukti Wajib #3
local function count_unique_colors(img)
  local seen = {}
  local n = 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      if app.pixelColor.rgbaA(p) > 128 then
        local key = app.pixelColor.rgbaR(p) * 65536 + app.pixelColor.rgbaG(p) * 256 + app.pixelColor.rgbaB(p)
        if not seen[key] then
          seen[key] = true
          n = n + 1
        end
      end
    end
  end
  return n
end

local color_report = {}

local function make_4layer(name, w, h, build_fn)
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
  imgs.PorchFloor:saveAs(LAYER_DIR .. "/" .. name .. "_porch_floor.png")
  imgs.Body:saveAs(LAYER_DIR .. "/" .. name .. "_body.png")
  imgs.FrontRailing:saveAs(LAYER_DIR .. "/" .. name .. "_front_railing.png")
  imgs.Roof:saveAs(LAYER_DIR .. "/" .. name .. "_roof.png")

  local comp = Image(w, h, ColorMode.RGB); comp:clear(C.CLEAR)
  for _, lyr in ipairs({ l_pf, l_bd, l_fr, l_rf }) do
    comp:drawImage(imgs[lyr.name], Point(0, 0))
  end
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

  local c_comp = count_unique_colors(comp)
  local c_pf   = count_unique_colors(imgs.PorchFloor)
  local c_bd   = count_unique_colors(imgs.Body)
  local c_fr   = count_unique_colors(imgs.FrontRailing)
  local c_rf   = count_unique_colors(imgs.Roof)
  local line = string.format("%-24s %dx%d | composite=%3d colors (PF=%2d BD=%2d FR=%2d RF=%2d)",
    name, w, h, c_comp, c_pf, c_bd, c_fr, c_rf)
  table.insert(color_report, line)
  print(line)

  spr:close()
  return comp
end

-- =========================================================================
-- 1. WIDE_TOWNHOUSE (224x228) — Medieval Wide 2-Story Jetty Townhouse
-- =========================================================================
local comp_wide = make_4layer("wide_townhouse", 224, 228, function(pf, bd, fr, rf, w, h)
  -- PorchFloor: teras batu kota datar + tangga batu tengah (x=83..141, y=188..227)
  build_city_porch_224(pf, 186, 83)

  -- Body Lantai 2 (y=105..148, 100% utuh bebas diagonal cutout!)
  build_clean_floor2(bd, 12, 105, 200, 44, true, nil)
  -- Tiang vertikal tengah mengapit panel plester lantai 2
  box(bd, 84, 106, 5, 40, C.WOOD_D1, C.OUT); vline(bd, 86, 107, 38, C.WOOD_M2)
  box(bd, 135, 106, 5, 40, C.WOOD_D1, C.OUT); vline(bd, 137, 107, 38, C.WOOD_M2)

  -- Body Lantai 1 (y=149..193): bata hangat murni + 2 jendela bunga + pintu kayu tengah!
  fill_pure_warm_brick(bd, 14, 149, 196, 44)
  vline(bd, 14, 149, 44, C.OUT); vline(bd, 209, 149, 44, C.OUT)
  hline(bd, 14, 149, 196, C.OUT)
  -- 2 jendela bunga lantai 1 (sejajar jendela lantai 2!)
  blit(bd, SRC.inn_bd, 33, 182, 44, 36, 32, 152, false, brighten_window_glass)
  blit(bd, SRC.inn_bd, 200, 182, 44, 36, 148, 152, false, brighten_window_glass)
  -- Pintu kayu tengah berengsel besi 1:1 (house_cottage_body)
  blit(bd, SRC.cot_bd, 108, 148, 45, 43, 90, 151)
  hline(bd, 14, 193, 196, C.OUT)

  -- FrontRailing: pagar kayu kiri & kanan mengapit tangga tengah (bukaan x=84..140)
  blit(fr, SRC.inn_fr, 21, 209, 64, 50, 16, 160)
  blit(fr, SRC.inn_fr, 103, 236, 6, 23, 78, 187)
  blit(fr, SRC.inn_fr, 192, 209, 64, 50, 144, 160)
  blit(fr, SRC.inn_fr, 168, 236, 6, 23, 140, 187)

  -- Roof: genteng biru-sabak kota 1:1 BERSIH (0 stub cerobong!) + 2 dormer simetris + cerobong kiri!
  build_cot_roof_224(rf, 16, terracotta_to_slate)
  stamp_cot_dormer(rf, 30, 25, terracotta_to_slate)
  stamp_cot_dormer(rf, 137, 25, terracotta_to_slate)
  blit(rf, SRC.inn_rf, 37, 0, 34, 37, 20, 0)
end)

-- =========================================================================
-- 2. CORNER_L_HOUSE (216x232) — Medieval Cross-Gable L-Wing Townhouse
-- =========================================================================
local comp_corner = make_4layer("corner_l_house", 216, 232, function(pf, bd, fr, rf, w, h)
  -- PorchFloor: HANYA di ceruk sayap kiri (x=8..102, y=190..231) + tangga depan pintu kiri
  blit(pf, SRC.inn_pf, 14, 238, 44, 35, 8, 190)
  blit(pf, SRC.inn_pf, 48, 238, 52, 35, 50, 190)
  blit(pf, SRC.inn_pf, 109, 240, 59, 39, 28, 192)
  vline(pf, 101, 190, 35, C.OUT)

  -- Body Sayap Kiri (mundur, x=10..101, y=126..213 -> 100% utuh bebas diagonal cutout!)
  -- Lantai 2 kiri: plester utuh + balok sudut kiri + 1 jendela kotak bunga bersih!
  rect(bd, 12, 127, 88, 40, C.WALL)
  hline(bd, 12, 126, 88, C.OUT); hline(bd, 12, 127, 88, C.WALL_SH); hline(bd, 12, 128, 88, C.WALL_SH)
  blit(bd, SRC.inn_bd, 13, 136, 20, 42, 10, 126)
  blit(bd, SRC.inn_bd, 33, 143, 44, 33, 33, 133, false, brighten_window_glass)
  box(bd, 10, 165, 90, 5, C.WOOD_D1, C.OUT); hline(bd, 11, 166, 88, C.WOOD_M2)
  -- Lantai 1 kiri: bata hangat murni + pintu kayu tunggal berengsel besi!
  fill_pure_warm_brick(bd, 12, 170, 88, 43)
  vline(bd, 12, 170, 43, C.OUT)
  blit(bd, SRC.cot_bd, 108, 148, 45, 43, 34, 171)
  hline(bd, 12, 213, 88, C.OUT)

  -- Body Sayap Kanan (MAJU ke depan, x=98..198, y=95..226 -> persis 1:1 inn_bd center gable!)
  blit(bd, SRC.inn_bd, 88, 105, 101, 132, 98, 95, false, brighten_window_glass)
  -- Ganti pintu ganda lantai 1 sayap kanan (x=114..182, y=181..225) dengan bata murni + jendela kotak bunga!
  fill_pure_warm_brick(bd, 113, 181, 70, 44)
  blit(bd, SRC.inn_bd, 33, 182, 44, 36, 127, 184, false, brighten_window_glass)
  hline(bd, 102, 225, 93, C.OUT)

  -- FrontRailing: pagar pendek HANYA mengapit tangga ceruk kiri (x=14..32 & x=82..100), 0 piksel di sayap kanan!
  blit(fr, SRC.inn_fr, 21, 209, 20, 50, 14, 166)
  blit(fr, SRC.inn_fr, 103, 236, 6, 23, 28, 193)
  blit(fr, SRC.inn_fr, 168, 236, 18, 23, 82, 193)
  blit(fr, SRC.inn_fr, 249, 236, 6, 23, 94, 193)

  -- Roof: 1:1 inn_rf pada dy=-10 (SEJAJAR SEMPURNA dengan pelana sayap kanan!)
  blit(rf, SRC.inn_rf, 0, 35, 96, 102, 0, 25)
  blit(rf, SRC.inn_rf, 252, 35, 24, 102, 191, 25)
  blit(rf, SRC.inn_rf, 73, 35, 131, 114, 83, 25)
  blit(rf, SRC.inn_rf, 205, 0, 34, 37, 166, 0)
end)

-- =========================================================================
-- 3. INDUSTRIAL_ROW (224x220) — Hanseatic Stone-Undercroft Row House
-- =========================================================================
local comp_ind = make_4layer("industrial_row", 224, 220, function(pf, bd, fr, rf, w, h)
  local function cool_stone(r, g, b)
    if r > 80 and g > 70 and (r - b) > 10 then
      local avg = math.floor(r * 0.45 + g * 0.40 + b * 0.15)
      return math.min(255, avg + 4), math.min(255, avg + 2), math.min(255, avg + 6)
    end
    return r, g, b
  end

  -- PorchFloor: teras batu sejuk Kota Bawah + tangga kiri-tengah tepat di depan pintu ganda!
  build_city_porch_224(pf, 178, 52, cool_stone)

  -- Body Lantai 1 (y=138..186): batu abu-abu MURNI (0 strip jendela bocor!) + pintu ganda + jendela bengkel lebar
  fill_pure_grey_stone(bd, 14, 138, 196, 48, nil)
  blit(bd, SRC.wrh_bd, 7, 86, 8, 48, 12, 138)
  blit(bd, SRC.wrh_bd, 139, 86, 8, 48, 204, 138)
  -- Pintu ganda besi berat 1:1 (kbw_warehouse) di x=61..101
  blit(bd, SRC.wrh_bd, 58, 92, 41, 43, 61, 143)
  -- Jendela bengkel lebar 2x2 kaca biru langit di kanan (x=136..186, y=150..174)
  blit(bd, SRC.wrh_bd, 21, 96, 24, 24, 136, 150)
  blit(bd, SRC.wrh_bd, 21, 96, 24, 24, 162, 150)
  box(bd, 135, 149, 52, 3, C.WOOD_D1, C.OUT)
  box(bd, 135, 172, 52, 3, C.WOOD_D1, C.OUT)
  box(bd, 159, 151, 4, 22, C.WOOD_D1, C.OUT)
  hline(bd, 14, 186, 196, C.OUT)

  -- Body Lantai 2 (y=96..139): plester agak redup pekerja + balok berat + 3 jendela TANPA kotak bunga!
  build_clean_floor2(bd, 12, 96, 200, 44, false, c(218, 192, 157))
  -- Tiang vertikal pemisah 3 bay lantai 2
  box(bd, 77, 97, 5, 39, C.WOOD_D1, C.OUT); vline(bd, 79, 98, 37, C.WOOD_M2)
  box(bd, 142, 97, 5, 39, C.WOOD_D1, C.OUT); vline(bd, 144, 98, 37, C.WOOD_M2)
  -- 3 jendela pekerja berdaun kayu & kaca biru langit (0 kotak bunga!)
  draw_artisan_window(bd, 26, 108)
  draw_artisan_window(bd, 91, 108)
  draw_artisan_window(bd, 156, 108)

  -- FrontRailing: 2 tong kayu kokoh di ujung kiri & kanan teras (ter-YSort bersih!)
  draw_barrel(fr, 16, 192)
  draw_barrel(fr, 190, 192)

  -- Roof: atap panjang biru-sabak gelap industri 1:1 BERSIH + balok katrol kerekan (timber hoist) di cucuran tengah + 2 cerobong!
  build_cot_roof_224(rf, 10, terracotta_to_ind_slate)
  -- Balok katrol kerekan & kait besi kecil menggantung bersih di cucuran eave tengah (x=106..118, y=94..108)
  box(rf, 108, 92, 8, 10, C.WOOD_M1, C.OUT)
  vline(rf, 110, 93, 8, C.WOOD_HI)
  box(rf, 110, 101, 4, 4, C.IRON_M, C.OUT)
  px(rf, 111, 105, C.OUT); px(rf, 112, 105, C.IRON_L)
  px(rf, 110, 106, C.OUT); px(rf, 111, 106, C.IRON_L); px(rf, 112, 106, C.OUT)
  -- 2 cerobong batu pekerja kiri & kanan (1:1 dari inn_rf)
  blit(rf, SRC.inn_rf, 37, 0, 34, 34, 24, 0)
  blit(rf, SRC.inn_rf, 205, 0, 34, 34, 166, 0)
end)

-- =========================================================================
-- 4. CITY_SERVICE_INN (234x256) — Medieval Compact Coaching Inn & Tavern
-- =========================================================================
local comp_inn = make_4layer("city_service_inn", 234, 256, function(pf, bd, fr, rf, w, h)
  -- PorchFloor: kompaksi rapi 1:1 (potong pada garis nat batu agar mulus!)
  blit(pf, SRC.inn_pf, 14, 224, 32, 49, 13, 202)
  blit(pf, SRC.inn_pf, 66, 224, 22, 49, 45, 202)
  blit(pf, SRC.inn_pf, 88, 224, 101, 55, 67, 202)
  blit(pf, SRC.inn_pf, 189, 224, 22, 49, 168, 202)
  blit(pf, SRC.inn_pf, 232, 224, 31, 49, 190, 202)

  -- Body: pelana tengah 100% UTUH + sayap kiri-kanan kompak bersih!
  blit(bd, SRC.inn_bd, 13, 136, 12, 88, 12, 120, false, brighten_window_glass)
  blit(bd, SRC.inn_bd, 28, 136, 52, 88, 20, 120, false, brighten_window_glass)
  blit(bd, SRC.inn_bd, 196, 136, 52, 88, 162, 120, false, brighten_window_glass)
  blit(bd, SRC.inn_bd, 251, 136, 12, 88, 210, 120, false, brighten_window_glass)
  blit(bd, SRC.inn_bd, 88, 105, 101, 132, 67, 89, false, brighten_window_glass)
  -- Papan gantung kedai/penginapan (ikon cangkir emas) di tiang kanan pintu!
  draw_hanging_sign(bd, 154, 180, "inn")

  -- FrontRailing (kompak 1 bay per sisi)
  blit(fr, SRC.inn_fr, 21, 209, 26, 50, 17, 188)
  blit(fr, SRC.inn_fr, 67, 209, 22, 50, 43, 188)
  blit(fr, SRC.inn_fr, 103, 236, 6, 23, 63, 215)
  blit(fr, SRC.inn_fr, 168, 236, 6, 23, 165, 215)
  blit(fr, SRC.inn_fr, 188, 209, 22, 50, 170, 188)
  blit(fr, SRC.inn_fr, 231, 209, 25, 50, 192, 188)

  -- Roof: kompaksi persis 22 px (2 kolom genteng utuh!) kiri & kanan + 2 cerobong!
  blit(rf, SRC.inn_rf, 0, 26, 22, 114, 0, 10)
  blit(rf, SRC.inn_rf, 44, 26, 32, 114, 22, 10)
  blit(rf, SRC.inn_rf, 202, 26, 32, 114, 180, 10)
  blit(rf, SRC.inn_rf, 256, 26, 21, 114, 212, 10)
  blit(rf, SRC.inn_rf, 73, 26, 131, 123, 52, 10)
  blit(rf, SRC.inn_rf, 37, 0, 34, 34, 16, 0)
  blit(rf, SRC.inn_rf, 205, 0, 34, 34, 184, 0)
end)

-- =========================================================================
-- 5. CITY_SERVICE_BAKERY (224x224) — Medieval Half-Timbered Bakehouse & Bread Shop
-- =========================================================================
local comp_bakery = make_4layer("city_service_bakery", 224, 224, function(pf, bd, fr, rf, w, h)
  -- PorchFloor: teras batu kota terbuka + tangga depan pintu kiri
  build_city_porch_224(pf, 184, 30)

  -- Body Lantai 2 (y=103..146, 100% utuh bebas diagonal cutout!)
  build_clean_floor2(bd, 12, 103, 200, 44, true, nil)

  -- Body Lantai 1 (y=147..192): bata hangat murni + pintu kayu + papan roti + etalase roti berkanopi MERAH-KREM!
  fill_pure_warm_brick(bd, 14, 147, 196, 45)
  vline(bd, 14, 147, 45, C.OUT); vline(bd, 209, 147, 45, C.OUT)
  hline(bd, 14, 147, 196, C.OUT)
  -- Pintu kayu tunggal berengsel besi
  blit(bd, SRC.cot_bd, 108, 148, 45, 43, 36, 149)
  -- Papan gantung kecil toko roti di antara pintu dan etalase
  draw_hanging_sign(bd, 93, 152, "bakery")

  -- Etalase & kanopi garis MERAH-KREM 1:1 dari dairy_house_body (0 sisa botol susu!)
  blit(bd, SRC.dai_bd, 170, 152, 80, 16, 118, 146, false, awning_blue_to_red) -- kanopi garis y=146..161
  blit(bd, SRC.dai_bd, 170, 174, 80, 16, 118, 170) -- bibir meja konter & sisi kayu
  blit(bd, SRC.dai_bd, 170, 195, 80, 9, 118, 185)  -- papan depan bawah konter
  -- Tiang penyangga kayu kiri & kanan etalase menyambung mulus dari kanopi ke dasar konter!
  box(bd, 120, 161, 5, 31, C.WOOD_D1, C.OUT); vline(bd, 122, 162, 29, C.WOOD_M2)
  box(bd, 189, 161, 5, 31, C.WOOD_D1, C.OUT); vline(bd, 191, 162, 29, C.WOOD_M2)
  -- Bersihkan 100% ruang interior etalase dari y=162..181 (tepat di bawah rumbai kanopi!)
  rect(bd, 125, 162, 64, 20, C.WOOD_D2)
  hline(bd, 125, 162, 64, C.OUT)
  -- Rak kayu belakang etalase (menyimpan nampan roti atas!)
  hline(bd, 126, 170, 62, C.WOOD_D1); hline(bd, 126, 171, 62, C.OUT)
  -- 3 roti mini panggang di rak atas
  for _, rx in ipairs({ 132, 148, 166 }) do
    rect(bd, rx, 166, 9, 4, C.GOLD_M); hline(bd, rx + 1, 165, 7, C.GOLD_HI)
    hline(bd, rx, 170, 9, C.OUT); vline(bd, rx - 1, 166, 4, C.OUT); vline(bd, rx + 9, 166, 4, C.OUT)
  end
  -- Pajangan utama di meja depan etalase (y=173..181):
  -- 1) Roti bundar crusty #1 (kiri)
  rect(bd, 130, 174, 13, 7, C.GOLD_M); hline(bd, 132, 173, 9, C.GOLD_HI); hline(bd, 131, 175, 11, C.GOLD_HI)
  px(bd, 134, 175, C.ROOF_D1); px(bd, 138, 175, C.ROOF_D1)
  hline(bd, 130, 181, 13, C.OUT); vline(bd, 129, 175, 6, C.OUT); vline(bd, 143, 175, 6, C.OUT)
  -- 2) Roti bundar crusty #2 (tengah-kiri)
  rect(bd, 146, 175, 11, 6, C.GOLD_M); hline(bd, 148, 174, 7, C.GOLD_HI)
  px(bd, 150, 176, C.ROOF_D1); px(bd, 153, 176, C.ROOF_D1)
  hline(bd, 146, 181, 11, C.OUT); vline(bd, 145, 176, 5, C.OUT); vline(bd, 157, 176, 5, C.OUT)
  -- 3) Keranjang baguette (tengah-kanan)
  box(bd, 160, 176, 11, 6, C.WOOD_M2, C.OUT); hline(bd, 161, 178, 9, C.WOOD_D1)
  for _, bx in ipairs({ 161, 164, 167 }) do
    vline(bd, bx, 171, 6, C.GOLD_HI); vline(bd, bx + 1, 171, 6, C.GOLD_M)
    px(bd, bx, 170, C.OUT); px(bd, bx + 1, 170, C.OUT)
  end
  -- 4) Pai hangat keemasan (kanan)
  rect(bd, 174, 176, 11, 5, C.ROOF_L1); hline(bd, 175, 175, 9, C.GOLD_HI)
  px(bd, 177, 176, C.RED_M); px(bd, 181, 176, C.RED_M)
  hline(bd, 174, 181, 11, C.OUT); vline(bd, 173, 177, 4, C.OUT); vline(bd, 185, 177, 4, C.OUT)
  hline(bd, 14, 192, 196, C.OUT)

  -- Roof: atap terakota hangat 1:1 BERSIH + dormer KIRI + CEROBONG OVEN BATA TEBAL KANAN!
  build_cot_roof_224(rf, 16, nil)
  stamp_cot_dormer(rf, 28, 25, nil)
  blit(rf, SRC.blk_rf, 17, 4, 27, 57, 166, 0)
end)

-- =========================================================================
-- 6. CITY_SERVICE_APOTHECARY (224x224) — Medieval Herbalist & Apothecary Storefront
-- =========================================================================
local comp_apoth = make_4layer("city_service_apothecary", 224, 224, function(pf, bd, fr, rf, w, h)
  -- PorchFloor: teras batu kota terbuka + tangga depan pintu kiri
  build_city_porch_224(pf, 184, 30)

  -- Body Lantai 2 (y=103..146, 100% utuh bebas diagonal cutout!)
  build_clean_floor2(bd, 12, 103, 200, 44, true, nil)

  -- Body Lantai 1 (y=147..192): batu kota abu-hangat MURNI (0 strip jendela bocor!)
  local function warm_city_stone(r, g, b)
    if r > 65 and g > 65 and b > 65 and math.abs(r - b) < 25 then
      return math.min(255, r + 10), math.min(255, g + 5), math.max(0, b - 4)
    end
    return r, g, b
  end
  fill_pure_grey_stone(bd, 14, 147, 196, 45, warm_city_stone)
  vline(bd, 14, 147, 45, C.OUT); vline(bd, 209, 147, 45, C.OUT)
  hline(bd, 14, 147, 196, C.OUT)

  -- Pintu masuk kayu tunggal berengsel besi
  blit(bd, SRC.cot_bd, 108, 148, 45, 43, 38, 149)
  -- Pot tanaman herbal terakota rapi di sisi kiri pintu
  draw_herb_pot(bd, 20, 184)
  -- Papan gantung kecil herbal/lumpang di tiang antara pintu & etalase
  draw_hanging_sign(bd, 94, 152, "apothecary")

  -- Etalase & kanopi garis HIJAU-LUMUT & KREM 1:1 dari dairy_house_body (0 sisa botol susu!)
  blit(bd, SRC.dai_bd, 170, 152, 80, 16, 118, 146, false, awning_blue_to_green)
  blit(bd, SRC.dai_bd, 170, 174, 80, 16, 118, 170)
  blit(bd, SRC.dai_bd, 170, 195, 80, 9, 118, 185)
  -- Tiang penyangga kayu kiri & kanan etalase menyambung mulus dari kanopi ke dasar konter!
  box(bd, 120, 161, 5, 31, C.WOOD_D1, C.OUT); vline(bd, 122, 162, 29, C.WOOD_M2)
  box(bd, 189, 161, 5, 31, C.WOOD_D1, C.OUT); vline(bd, 191, 162, 29, C.WOOD_M2)
  -- Bersihkan 100% interior etalase y=162..181
  rect(bd, 125, 162, 64, 20, C.WOOD_D2)
  hline(bd, 125, 162, 64, C.OUT)
  -- Ikatan daun herbal kering gantung rapi tepat di bawah rumbai kanopi (y=163..169)
  for _, hx in ipairs({ 131, 146, 162, 178 }) do
    px(bd, hx + 1, 163, C.WOOD_HI)
    rect(bd, hx, 164, 4, 4, C.LEAF_D)
    px(bd, hx + 1, 165, C.LEAF_L); px(bd, hx + 2, 166, C.LEAF_M)
    px(bd, hx + 1, 168, C.OUT); px(bd, hx + 2, 168, C.OUT)
  end
  -- Guci keramik apotek (albarello krem-biru)
  box(bd, 128, 174, 8, 8, C.WALL_HI, C.OUT)
  hline(bd, 129, 177, 6, C.SLATE_M); hline(bd, 129, 175, 6, C.WOOD_M2)
  -- 3 Botol ramuan kaca nada Village alami (merah ruby, hijau herbal, biru safir)
  local vials = {
    { x = 139, col = C.RED_M,   hi = C.RED_L },
    { x = 149, col = C.LEAF_M,  hi = C.LEAF_L },
    { x = 159, col = C.SLATE_M, hi = C.GLASS_HI },
  }
  for _, v in ipairs(vials) do
    box(bd, v.x + 2, 172, 4, 3, C.WALL_HI, C.OUT)
    px(bd, v.x + 3, 172, C.WOOD_M2)
    box(bd, v.x, 175, 8, 7, v.col, C.OUT)
    vline(bd, v.x + 2, 176, 4, v.hi)
  end
  -- Mangkuk lumpang & alu batu
  box(bd, 170, 177, 7, 5, C.STONE_L, C.OUT)
  hline(bd, 171, 178, 5, C.WALL_HI)
  px(bd, 174, 175, C.STONE_L); px(bd, 175, 174, C.WALL_HI)
  -- Pot daun obat kecil kanan
  rect(bd, 180, 174, 6, 3, C.LEAF_L); px(bd, 182, 173, C.LEAF_D)
  box(bd, 180, 177, 6, 5, C.ROOF_M, C.OUT)
  hline(bd, 14, 192, 196, C.OUT)

  -- Roof: atap terakota hangat-cokelat 1:1 BERSIH + dormer KANAN + cerobong peracikan KIRI!
  local function warm_chestnut_roof(r, g, b)
    if r > 120 and (r - b) >= 48 and b < 110 and (r - g) >= 24 then
      return math.max(0, r - 12), math.max(0, g - 6), b
    end
    return r, g, b
  end
  build_cot_roof_224(rf, 16, warm_chestnut_roof)
  stamp_cot_dormer(rf, 137, 25, warm_chestnut_roof)
  blit(rf, SRC.inn_rf, 37, 0, 34, 37, 22, 0)
end)

-- =========================================================================
-- BUKTI WAJIB #1: Perbandingan 1:1 Berdampingan vs Patokan Village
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
local r1 = { ref_arka, ref_cot, comp_wide, comp_corner }
local r2 = { comp_ind, comp_inn, comp_bakery, comp_apoth }

local function row_metrics(items)
  local tw, mh = pad, 0
  for _, im in ipairs(items) do
    tw = tw + im.width + pad
    if im.height > mh then mh = im.height end
  end
  return tw, mh
end

local w1, h1 = row_metrics(r1)
local w2, h2 = row_metrics(r2)
local cw = math.max(w1, w2)
local ch = pad + h1 + pad + h2 + pad
local cmp = Image(cw, ch, ColorMode.RGB)
cmp:clear(c(122, 152, 88))

local function place_row(items, ry, rh)
  local cx = pad
  for _, im in ipairs(items) do
    cmp:drawImage(im, Point(cx, ry + rh - im.height))
    cx = cx + im.width + pad
  end
end

place_row(r1, pad, h1)
place_row(r2, pad + h1 + pad, h2)
cmp:saveAs(PROOF_DIR .. "/comparison_1to1_vs_village.png")

-- Simpan Bukti Wajib #3 (laporan warna diskrit per bangunan)
local f = io.open(PROOF_DIR .. "/color_analysis.txt", "w")
if f then
  f:write("Legenda Lumina — Batch 3B City Buildings Discrete Color Analysis\n")
  f:write("================================================================\n")
  f:write(string.format("%-24s %dx%d | composite=%3d colors (GOLD STANDARD)\n",
    "ref_house_arka", ref_arka.width, ref_arka.height, count_unique_colors(ref_arka)))
  f:write(string.format("%-24s %dx%d | composite=%3d colors (GOLD STANDARD)\n",
    "ref_house_cottage", ref_cot.width, ref_cot.height, count_unique_colors(ref_cot)))
  f:write("----------------------------------------------------------------\n")
  for _, line in ipairs(color_report) do
    f:write(line .. "\n")
  end
  f:close()
end

print("BATCH3B_CITY_HANDCRAFTED_PASS2_OK")
