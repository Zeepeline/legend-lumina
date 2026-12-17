-- ============================================================================
-- Legenda Lumina — Batch 4A V2 Hand-Crafted 50° Orthogonal City Basic & Carpenter
-- Putaran 2 (Polesan Self-Review Visual: 0 sisa kanopi biru, lantai 2 townhouse
-- 100% terbuka, 0 kotak sabak pada pelana warehouse, 0 potongan jendela di
-- belakang meja kerja carpenter, tangga sejajar presisi dengan setiap pintu!).
-- ============================================================================

local BASE      = "/Users/herlambang/Documents/legend-lumina"
local LAYER_DIR = BASE .. "/godot/assets/art/buildings/layered"
local SRC_DIR   = BASE .. "/tools/art/buildings_50deg"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch4a"

local function c(r, g, b, a)
  return Color{ r = r, g = g, b = b, a = a or 255 }
end

local C = {
  CLEAR    = c(0, 0, 0, 0),
  OUT      = c(54, 5, 1),        -- #360501 outline hangat Village
  DARK_OUT = c(46, 30, 34),      -- #2e1e22
  WALL_HI  = c(254, 238, 216),   -- #feeed8
  WALL     = c(230, 204, 167),   -- #e6cca7
  WALL_SH  = c(214, 184, 146),   -- #d6b892
  WOOD_D2  = c(93, 34, 20),      -- #5d2214
  WOOD_D1  = c(103, 56, 39),     -- #673827
  WOOD_M1  = c(112, 70, 46),     -- #70462e
  WOOD_M2  = c(157, 85, 50),     -- #9d5532
  WOOD_L1  = c(160, 106, 81),    -- #a06a51
  WOOD_HI  = c(178, 138, 107),   -- #b28a6b
  ROOF_D2  = c(143, 48, 21),     -- #8f3015
  ROOF_D1  = c(169, 67, 34),     -- #a94322
  ROOF_M   = c(196, 85, 44),     -- #c4552c
  ROOF_L1  = c(213, 111, 77),    -- #d56f4d
  ROOF_HI  = c(227, 145, 99),    -- #e39163
  STONE_D  = c(74, 70, 72),      -- #4a4648
  STONE_G  = c(110, 104, 106),   -- #6e686a
  STONE_B  = c(116, 87, 74),     -- #74574a
  STONE_L  = c(162, 152, 142),
  GLASS_D  = c(44, 85, 110),
  GLASS_M  = c(66, 134, 166),
  GLASS_L  = c(104, 180, 204),
  GLASS_HI = c(146, 204, 216),
  RED_D    = c(126, 36, 30),
  RED_M    = c(186, 62, 46),
  RED_L    = c(222, 102, 78),
  BLUE_M   = c(66, 122, 174),
  GOLD_D   = c(164, 104, 38),
  GOLD_M   = c(213, 143, 58),
  GOLD_HI  = c(242, 198, 104),
  HAY_D    = c(172, 116, 46),
  HAY_M    = c(216, 162, 72),
  HAY_HI   = c(244, 208, 116),
  IRON_D   = c(58, 60, 68),
  IRON_M   = c(96, 100, 110),
  IRON_L   = c(140, 144, 154),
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

  dai_bd  = load_img("dairy_house_body.png"),
  wrh_bd  = load_img("kbw_warehouse_body.png"),
  wrh_rf  = load_img("kbw_warehouse_roof.png"),
  crp_bd  = load_img("kbw_carpenter_body.png"),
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
            if recolor_fn then r, g, b = recolor_fn(r, g, b, src_x, src_y) end
            if r ~= nil then
              dst:drawPixel(dst_x, dst_y, Color{ r = r, g = g, b = b, a = 255 })
            end
          end
        end
      end
    end
  end
end

local function count_unique_colors(img)
  local seen = {}
  local n = 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      if app.pixelColor.rgbaA(p) > 128 then
        local key = app.pixelColor.rgbaR(p) * 65536 + app.pixelColor.rgbaG(p) * 256 + app.pixelColor.rgbaB(p)
        if not seen[key] then seen[key] = true; n = n + 1 end
      end
    end
  end
  return n
end

-- Atap genteng terakota lurus BERSIH 1:1 dari SRC.cot_rf (0 stub cerobong!)
local function build_clean_cot_roof(rf, w, roof_y)
  blit(rf, SRC.cot_rf, 1, 31, 18, 110, 2, roof_y + 3)
  local fill_x = 20
  while fill_x < w - 18 do
    local seg = math.min(82, (w - 18) - fill_x)
    blit(rf, SRC.cot_rf, 98, 31, seg, 110, fill_x, roof_y + 3)
    fill_x = fill_x + seg
  end
  blit(rf, SRC.cot_rf, 183, 31, 16, 110, w - 18, roof_y + 3)
  blit(rf, SRC.cot_rf, 1, 28, 18, 10, 2, roof_y)
  local rx = 20
  while rx < w - 18 do
    local seg = math.min(96, (w - 18) - rx)
    blit(rf, SRC.cot_rf, 20, 28, seg, 10, rx, roof_y)
    rx = rx + seg
  end
  blit(rf, SRC.cot_rf, 183, 28, 16, 10, w - 18, roof_y)
end

-- Teras batu kota datar 1:1 dari SRC.inn_pf + tangga batu di stair_x (lebar tangga 58px)
local function build_clean_stone_porch(pf, w, porch_y, stair_x)
  blit(pf, SRC.inn_pf, 19, 236, 10, 34, 12, porch_y)
  local px_cur = 22
  while px_cur < w - 22 do
    local seg = math.min(68, (w - 22) - px_cur)
    blit(pf, SRC.inn_pf, 28, 236, seg, 34, px_cur, porch_y)
    px_cur = px_cur + seg
  end
  blit(pf, SRC.inn_pf, 248, 236, 10, 34, w - 22, porch_y)
  if stair_x ~= nil then
    blit(pf, SRC.inn_pf, 110, 240, 58, 39, stair_x, porch_y + 4)
  end
end

-- Recolor kanopi biru dairy_house -> merah-terakota hangat (city_basic_shop)
local function blue_awning_to_red(r, g, b)
  if b > r + 14 and b > 70 then
    local lum = 0.299 * r + 0.587 * g + 0.114 * b
    if lum < 85 then return 126, 36, 30
    elseif lum < 125 then return 169, 52, 38
    elseif lum < 160 then return 196, 72, 48
    else return 224, 110, 82
    end
  end
  return r, g, b
end

-- Filter HANYA piksel terakota/kayu pelana tengah kbw_warehouse_roof (buang biru-sabak sekitarnya!)
local function wrh_gable_only(r, g, b)
  -- Biru-sabak kbw_warehouse_roof: b >= r + 4 (atau abu kebiruan dingin)
  if b >= r + 3 then return nil end
  if math.abs(r - g) < 12 and math.abs(g - b) < 12 and r > 40 and r < 140 then return nil end
  return r, g, b
end

local function draw_barrel(img, x, y)
  box(img, x + 2, y, 12, 20, C.WOOD_M2, C.OUT)
  box(img, x + 1, y + 3, 14, 14, C.WOOD_M2, C.OUT)
  rect(img, x + 3, y + 1, 10, 18, C.WOOD_M2)
  vline(img, x + 4, y + 2, 16, C.WOOD_HI)
  vline(img, x + 7, y + 2, 16, C.WOOD_D1)
  vline(img, x + 10, y + 2, 16, C.WOOD_D1)
  vline(img, x + 12, y + 2, 16, C.WOOD_D2)
  hline(img, x + 1, y + 5, 14, C.IRON_D); hline(img, x + 2, y + 6, 12, C.IRON_L)
  hline(img, x + 1, y + 13, 14, C.IRON_D); hline(img, x + 2, y + 14, 12, C.IRON_L)
  hline(img, x + 3, y + 1, 10, C.WOOD_HI)
  hline(img, x + 4, y + 2, 8, C.WOOD_L1)
end

local function draw_lumber_stack(img, x, y)
  for row = 0, 3 do
    local ry = y + 16 - row * 5
    local rw = 26 - row * 2
    local rx = x + row
    box(img, rx, ry, rw, 5, C.WOOD_M2, C.OUT)
    hline(img, rx + 1, ry + 1, rw - 2, C.WOOD_HI)
    box(img, rx + rw - 5, ry, 5, 5, C.WALL, C.OUT)
    px(img, rx + rw - 3, ry + 2, C.WOOD_D1)
  end
end

local function draw_small_window(img, x, y)
  box(img, x, y, 22, 20, C.WOOD_D1, C.OUT)
  box(img, x + 2, y + 2, 18, 16, C.GLASS_M, C.OUT)
  rect(img, x + 3, y + 3, 7, 6, C.GLASS_L)
  rect(img, x + 12, y + 3, 7, 6, C.GLASS_L)
  px(img, x + 4, y + 4, C.GLASS_HI); px(img, x + 5, y + 5, C.GLASS_HI)
  px(img, x + 13, y + 4, C.GLASS_HI); px(img, x + 14, y + 5, C.GLASS_HI)
  rect(img, x + 3, y + 11, 7, 6, C.GLASS_D)
  rect(img, x + 12, y + 11, 7, 6, C.GLASS_M)
  px(img, x + 13, y + 12, C.GLASS_L)
  vline(img, x + 10, y + 2, 16, C.WOOD_D2); vline(img, x + 11, y + 2, 16, C.WOOD_M2)
  hline(img, x + 2, y + 9, 18, C.WOOD_D2); hline(img, x + 2, y + 10, 18, C.WOOD_M2)
  box(img, x - 1, y - 1, 24, 3, C.WOOD_M2, C.OUT)
  box(img, x - 1, y + 18, 24, 3, C.WOOD_M2, C.OUT)
end

local audit_lines = {
  "Batch 4A V2 Hand-Crafted 50° Color & Integrity Audit (Pass 2)",
  "=============================================================",
}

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
  local line = string.format("%-22s (%dx%d) | composite=%3d colors | PF=%2d BD=%2d FR=%2d RF=%2d",
    name, w, h, c_comp, c_pf, c_bd, c_fr, c_rf)
  print(line)
  table.insert(audit_lines, line)

  spr:close()
  return comp
end

-- =========================================================================
-- 1. CITY_BASIC_SHOP (204x224) — Toko Kayu-Batu Kota berkanopi garis merah-krem
--    (Pass 2: kanopi 100% merah-krem bersih sampai ujung kanan, 0 sisa biru!)
-- =========================================================================
local comp_shop = make_4layer("city_basic_shop", 204, 224, function(pf, bd, fr, rf, w, h)
  build_clean_stone_porch(pf, w, 179, 24)

  -- Body (y=124..186):
  -- 1) Sisi kiri: sudut kiri + pintu kayu + lentera gantung 1:1 SRC.dai_bd
  blit(bd, SRC.dai_bd, 11, 140, 14, 62, 12, 124)
  blit(bd, SRC.dai_bd, 102, 140, 72, 62, 26, 124)
  -- 2) Sisi kanan: konter etalase + kanopi + sudut kanan UTUH 1:1 SRC.dai_bd (x=172..255, lebar 84px!)
  blit(bd, SRC.dai_bd, 172, 140, 84, 62, 98, 124, false, blue_awning_to_red)
  -- Sambung rapi tepi kanan sudut batu & tiang tanpa celah
  blit(bd, SRC.dai_bd, 244, 140, 12, 62, 178, 124, false, blue_awning_to_red)

  -- 3) Isi etalase toko umum (x=110..165, y=153..172)
  rect(bd, 110, 153, 55, 18, C.WOOD_D2)
  hline(bd, 110, 153, 55, C.OUT)
  box(bd, 113, 161, 16, 10, C.WOOD_M2, C.OUT)
  hline(bd, 114, 165, 14, C.WOOD_D1)
  for ax = 115, 125, 4 do
    box(bd, ax, 157, 4, 4, C.RED_M, C.OUT); px(bd, ax + 1, 158, C.RED_L)
  end
  box(bd, 132, 159, 12, 5, C.BLUE_M, C.OUT); hline(bd, 133, 160, 10, C.GLASS_L)
  box(bd, 131, 164, 14, 6, C.GOLD_M, C.OUT); hline(bd, 132, 165, 12, C.GOLD_HI)
  box(bd, 148, 158, 8, 12, C.ROOF_M, C.OUT); vline(bd, 150, 159, 9, C.ROOF_HI)
  box(bd, 149, 156, 6, 3, C.ROOF_L1, C.OUT)
  box(bd, 157, 161, 7, 9, C.WALL, C.OUT); hline(bd, 158, 162, 5, C.WALL_HI)

  -- Roof: Atap terakota BERSIH + dormer kiri + cerobong batu kanan
  build_clean_cot_roof(rf, w, 16)
  blit(rf, SRC.cot_rf, 31, 41, 56, 74, 24, 29)
  blit(rf, SRC.cot_rf, 124, 1, 36, 30, 144, 2)
end)

-- =========================================================================
-- 2. CITY_BASIC_TOWNHOUSE (196x252) — Rumah Bandar Kota 2 Lantai Ramping
--    (Pass 2: tinggi 252px sehingga Lantai 2 & Lantai 1 100% TERBUKA UTUH
--     di bawah cucuran atap y=126!)
-- =========================================================================
local comp_town = make_4layer("city_basic_townhouse", 196, 252, function(pf, bd, fr, rf, w, h)
  build_clean_stone_porch(pf, w, 207, 69)

  -- Body (Lantai 2: y=126..168, Lantai 1: y=168..214 — 100% terbuka di bawah eave y=126!)
  blit(bd, SRC.inn_bd, 14, 176, 68, 46, 12, 168)             -- Lantai 1 batu kiri + jendela bunga
  blit(bd, SRC.inn_bd, 195, 176, 68, 46, 116, 168)           -- Lantai 1 batu kanan + jendela bunga
  rect(bd, 76, 168, 44, 46, C.STONE_B)
  blit(bd, SRC.cot_bd, 108, 142, 46, 49, 75, 165)            -- Pintu kayu tengah
  -- Lantai 2 Fachwerk plester + jendela bunga penuh
  blit(bd, SRC.inn_bd, 14, 134, 68, 44, 12, 126)
  blit(bd, SRC.inn_bd, 195, 134, 68, 44, 116, 126)
  box(bd, 76, 128, 44, 40, C.WALL, C.WOOD_D1)
  hline(bd, 84, 142, 9, C.WALL_HI); hline(bd, 100, 152, 8, C.WALL_HI)
  -- Balok pemisah lantai 1 & 2 (jetty overhang) + tiang pembatas rapi
  box(bd, 11, 166, 174, 4, C.WOOD_M1, C.OUT); hline(bd, 12, 167, 172, C.WOOD_HI)
  box(bd, 74, 126, 4, 88, C.WOOD_D1, C.OUT)
  box(bd, 118, 126, 4, 88, C.WOOD_D1, C.OUT)
  hline(bd, 12, 214, 172, C.OUT)

  -- FrontRailing: pagar kayu simetris mengapit tangga batu tengah
  blit(fr, SRC.cot_fr, 20, 184, 52, 35, 13, 201)
  blit(fr, SRC.cot_fr, 98, 184, 8, 35, 62, 201)
  blit(fr, SRC.cot_fr, 20, 184, 52, 35, 131, 201, true)
  blit(fr, SRC.cot_fr, 98, 184, 8, 35, 126, 201, true)

  -- Roof: Atap terakota BERSIH (eave y=127) + dormer kanan + cerobong kiri
  build_clean_cot_roof(rf, w, 14)
  blit(rf, SRC.cot_rf, 31, 41, 56, 74, 114, 27)
  blit(rf, SRC.cot_rf, 124, 1, 36, 30, 22, 0)
end)

-- =========================================================================
-- 3. CITY_BASIC_STABLE (204x214) — Kandang Kuda Kota 50° Ortogonal
-- =========================================================================
local comp_stable = make_4layer("city_basic_stable", 204, 214, function(pf, bd, fr, rf, w, h)
  build_clean_stone_porch(pf, w, 170, 22)

  -- Body (y=114..176):
  blit(bd, SRC.cot_bd, 11, 140, 14, 51, 12, 125)
  blit(bd, SRC.cot_bd, 106, 140, 50, 51, 26, 125)            -- Pintu ruang sadel kiri (x=26..76)
  blit(bd, SRC.cot_bd, 162, 140, 24, 51, 74, 125)
  rect(bd, 16, 114, 78, 14, C.WALL)
  box(bd, 14, 114, 5, 62, C.WOOD_M1, C.OUT); vline(bd, 15, 115, 60, C.WOOD_M2)
  box(bd, 90, 114, 5, 62, C.WOOD_M1, C.OUT); vline(bd, 91, 115, 60, C.WOOD_M2)
  -- Papan tapal kuda mungil di kanan pintu
  hline(bd, 76, 134, 14, C.OUT); hline(bd, 76, 135, 14, C.IRON_M)
  box(bd, 78, 136, 10, 11, C.WOOD_M2, C.OUT)
  vline(bd, 80, 138, 6, C.IRON_D); vline(bd, 85, 138, 6, C.IRON_D)
  hline(bd, 81, 143, 4, C.IRON_D); px(bd, 80, 138, C.IRON_L); px(bd, 85, 138, C.IRON_L)

  -- Sayap kanan: Kandang Kuda Terbuka berpalung jerami emas 50°
  rect(bd, 95, 116, 94, 60, C.WOOD_D2)
  for ix = 99, 184, 7 do
    vline(bd, ix, 118, 56, C.WOOD_D1)
    vline(bd, ix + 1, 118, 56, C.OUT)
  end
  box(bd, 94, 114, 98, 6, C.WOOD_M1, C.OUT); hline(bd, 95, 115, 96, C.WOOD_HI)
  box(bd, 187, 114, 5, 62, C.WOOD_M1, C.OUT); vline(bd, 188, 115, 60, C.WOOD_M2)
  for d = 0, 10 do
    px(bd, 95 + d, 120 + d, C.WOOD_M2); px(bd, 96 + d, 120 + d, C.OUT)
    px(bd, 186 - d, 120 + d, C.WOOD_M2); px(bd, 185 - d, 120 + d, C.OUT)
  end
  box(bd, 130, 128, 24, 14, C.DARK_OUT, C.OUT)
  for vx = 134, 150, 5 do vline(bd, vx, 129, 12, C.WOOD_M1) end
  for hx = 104, 182 do
    local wave = math.floor(math.sin((hx - 104) * 0.14) * 3 + math.cos((hx - 104) * 0.31) * 2)
    local top_h = 152 + wave
    px(bd, hx, top_h - 1, C.OUT)
    for hy = top_h, 163 do
      local col = (hy <= top_h + 2) and C.HAY_HI or (((hx + hy) % 5 == 0) and C.HAY_D or C.HAY_M)
      px(bd, hx, hy, col)
    end
  end
  box(bd, 101, 162, 84, 13, C.WOOD_M2, C.OUT)
  hline(bd, 102, 163, 82, C.WOOD_HI)
  hline(bd, 102, 168, 82, C.WOOD_D1)
  vline(bd, 128, 163, 11, C.WOOD_D1); vline(bd, 156, 163, 11, C.WOOD_D1)
  hline(bd, 12, 176, 180, C.OUT)

  -- Roof: Atap terakota BERSIH + ventilasi kisi loteng jerami
  build_clean_cot_roof(rf, w, 6)
  box(rf, 86, 56, 32, 24, C.WOOD_D1, C.OUT)
  box(rf, 89, 59, 26, 18, C.WOOD_D2, C.OUT)
  for ly = 62, 74, 4 do hline(rf, 91, ly, 22, C.WOOD_M2) end
  box(rf, 84, 53, 36, 4, C.WOOD_M2, C.OUT); hline(rf, 85, 54, 34, C.WOOD_HI)
end)

-- =========================================================================
-- 4. CITY_BASIC_WAREHOUSE (196x214) — Gudang Kargo Batu-Kayu + Katrol
--    (Pass 2: 0 sisa kotak sabak di Roof, 0 stub biru-sabak di atas Body!)
-- =========================================================================
local comp_ware = make_4layer("city_basic_warehouse", 196, 214, function(pf, bd, fr, rf, w, h)
  build_clean_stone_porch(pf, w, 170, 69)

  -- Body (y=84..178): mulai sy=54 di sayap kiri/kanan (0 stub biru-sabak!), tengah sy=41 untuk puncak loteng katrol!
  blit(bd, SRC.wrh_bd, 6, 54, 56, 81, 12, 97)                -- kiri gudang bersih (y=97..178)
  blit(bd, SRC.wrh_bd, 94, 54, 56, 81, 128, 97)              -- kanan gudang bersih (y=97..178)
  blit(bd, SRC.wrh_bd, 58, 41, 40, 94, 78, 84)               -- tengah pintu ganda + jendela loteng + katrol!
  -- Sambung celah samping pintu dengan batu & papan MURNI (x=15..19 lebar 5px — 0 piksel jendela!)
  for ox = 66, 76, 5 do
    blit(bd, SRC.wrh_bd, 15, 54, math.min(5, 79 - ox), 81, ox, 97)
  end
  for ox = 118, 128, 5 do
    blit(bd, SRC.wrh_bd, 15, 54, math.min(5, 130 - ox), 81, ox, 97)
  end
  -- Bersihkan 2 stub kecil biru-sabak di samping puncak loteng (x=66..76 & x=120..128, y=82..97)
  rect(bd, 64, 82, 14, 15, C.CLEAR)
  rect(bd, 118, 82, 14, 15, C.CLEAR)
  hline(bd, 12, 178, 172, C.OUT)

  -- FrontRailing: 2 tong kargo kayu di ujung kiri & kanan teras
  draw_barrel(fr, 18, 174)
  draw_barrel(fr, 162, 174)

  -- Roof: Atap genteng terakota BERSIH + pelana katrol terakota MURNI (0 biru-sabak, 0 garis nyangkut!)
  build_clean_cot_roof(rf, w, 12)
  for dy = 0, 26 do
    local hw = math.floor(dy * 1.05)
    hline(rf, 98 - hw, 102 + dy, hw * 2 + 1, C.CLEAR)
  end
  blit(rf, SRC.wrh_rf, 52, 4, 52, 58, 72, 62, false, function(r, g, b, sx, sy)
    if math.abs(sx - 78) > math.floor(4 + (sy - 4) * 0.58) then return nil end
    return wrh_gable_only(r, g, b)
  end)
end)

-- =========================================================================
-- 5. CITY_SERVICE_CARPENTER (204x214) — Bengkel Tukang Kayu Kota 50°
--    (Pass 2: meja kerja 100% bersih tanpa potongan jendela di belakangnya,
--     tangga batu sejajar lurus di bawah pintu ganda bengkel!)
-- =========================================================================
local comp_carp = make_4layer("city_service_carpenter", 204, 214, function(pf, bd, fr, rf, w, h)
  -- Pintu ganda bengkel di x=60..92 -> tangga batu berpusat di x=46..104!
  build_clean_stone_porch(pf, w, 170, 46)

  -- Body (y=122..176):
  -- 1) Bagian kiri: dinding plester + jendela + pintu ganda bengkel 1:1 SRC.crp_bd (rata flush y=176!)
  blit(bd, SRC.crp_bd, 7, 68, 88, 44, 12, 134)
  rect(bd, 16, 122, 80, 14, C.WALL)
  box(bd, 12, 122, 86, 4, C.WOOD_M1, C.OUT); hline(bd, 13, 123, 84, C.WOOD_HI)
  -- 2) Bagian kanan: dinding papan kayu bengkel hangat + jendela biru + meja kerja BERSIH + tumpukan papan
  rect(bd, 98, 126, 92, 50, C.WOOD_M2)
  for px_w = 104, 186, 6 do
    vline(bd, px_w, 128, 46, C.WOOD_D1)
    vline(bd, px_w + 1, 128, 46, C.WOOD_HI)
  end
  box(bd, 96, 122, 96, 4, C.WOOD_M1, C.OUT); hline(bd, 97, 123, 94, C.WOOD_HI)
  box(bd, 96, 124, 5, 52, C.WOOD_M1, C.OUT)
  box(bd, 187, 124, 5, 52, C.WOOD_M1, C.OUT)
  blit(bd, SRC.crp_bd, 12, 102, 42, 12, 100, 164)
  blit(bd, SRC.crp_bd, 12, 102, 46, 12, 141, 164)
  -- Jendela bengkel biru langit bersih
  draw_small_window(bd, 116, 132)
  -- Meja kerja tukang kayu 1:1 MURNI dari SRC.crp_bd (mulai sy=100, tinggi 15px — 0 piksel dinding/jendela!)
  blit(bd, SRC.crp_bd, 99, 100, 41, 15, 107, 161)
  -- Tumpukan papan kayu potong rapi di sudut kanan
  draw_lumber_stack(bd, 154, 155)
  hline(bd, 12, 176, 180, C.OUT)

  -- Roof: Atap genteng terakota lurus BERSIH + cerobong batu di kiri
  build_clean_cot_roof(rf, w, 14)
  blit(rf, SRC.cot_rf, 124, 1, 36, 30, 24, 0)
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
local r1 = { ref_arka, ref_cot, comp_shop, comp_town }
local r2 = { comp_stable, comp_ware, comp_carp }

local function rm(items)
  local tw, mh = pad, 0
  for _, im in ipairs(items) do tw = tw + im.width + pad; if im.height > mh then mh = im.height end end
  return tw, mh
end

local w1, h1 = rm(r1); local w2, h2 = rm(r2)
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

local f = io.open(PROOF_DIR .. "/color_audit_batch4a.txt", "w")
if f then
  for _, l in ipairs(audit_lines) do f:write(l .. "\n") end
  f:close()
end

print("BATCH4A_V2_PASS2_OK")
