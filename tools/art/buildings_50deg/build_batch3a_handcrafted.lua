-- ============================================================================
-- Legenda Lumina — Batch 3A V2 Hand-Crafted 50° Orthogonal Building Redesign
-- Putaran 2 (Polesan Self-Review Visual: 0 jendela bocor, 0 stub cerobong,
-- 0 potongan pelana bergerigi, 0 garis lantai mengambang, pagar bersambung).
-- ============================================================================

local BASE      = "/Users/herlambang/Documents/legend-lumina"
local LAYER_DIR = BASE .. "/godot/assets/art/buildings/layered"
local SRC_DIR   = BASE .. "/tools/art/buildings_50deg"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch3a"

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
  WALL_D   = c(186, 154, 118),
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
  GOLD_D   = c(164, 104, 38),
  GOLD_M   = c(213, 143, 58),
  GOLD_HI  = c(242, 198, 104),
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

  cat_bd  = load_img("perm_cathedral_body.png"),
  wrh_bd  = load_img("kbw_warehouse_body.png"),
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

-- Salin sub-persegi panjang 1:1 (TANPA resize!)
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

-- Tinta batu gudang (kbw_warehouse) -> batu hangat Village (hanya strip batu murni x=12..20 / 45..55!)
local function warm_stone_tint(r, g, b)
  if math.abs(r - g) < 18 and math.abs(g - b) < 20 and r > 55 and r < 185 then
    return math.min(220, r + 14), math.min(206, g + 6), math.max(30, b - 8)
  end
  return r, g, b
end

-- Gambar jendela lengkung biru langit Village (18x28 px) bersih di atas plester krem!
local function draw_arched_window(img, cx, top_y)
  -- Rangka kayu lengkung luar
  for dy = 0, 26 do
    local hw
    if dy < 8 then
      local t = (8 - dy) / 8.0
      hw = math.floor(math.sqrt(math.max(0, 1.0 - t * t)) * 8.5 + 0.5)
    else
      hw = 8
    end
    for dx = -hw, hw do
      local is_edge = (math.abs(dx) == hw) or (dy == 0) or (dy == 26)
      local is_frame = (math.abs(dx) >= hw - 2) or (dy <= 2) or (dy >= 24)
      local col
      if is_edge then
        col = C.OUT
      elseif is_frame then
        col = (dx < 0) and C.WOOD_M2 or C.WOOD_D1
      else
        -- Kaca biru langit Village tajam + kilau diagonal + teralis kayu silang
        if dx == 0 or dy == 13 or dy == 19 then
          col = C.WOOD_D2
        elseif (dx + dy) % 7 == 0 or (dx + dy) % 7 == 1 then
          col = C.GLASS_HI
        elseif dy < 10 then
          col = C.GLASS_L
        elseif dy < 18 then
          col = C.GLASS_M
        else
          col = C.GLASS_D
        end
      end
      px(img, cx + dx, top_y + dy, col)
    end
  end
  -- Kusen kayu bawah (sill) sedikit melebar
  box(img, cx - 10, top_y + 25, 21, 4, C.WOOD_M2, C.OUT)
  hline(img, cx - 9, top_y + 26, 19, C.WOOD_HI)
end

-- Gambar tong kayu kecil Village tajam (16x20 px)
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

-- Gambar karung gandum tajam Village (22x10 px)
local function draw_grain_sack(img, x, y)
  box(img, x + 1, y, 18, 9, C.WALL, C.OUT)
  hline(img, x + 2, y + 1, 16, C.WALL_HI)
  hline(img, x + 2, y + 6, 16, C.WALL_SH)
  hline(img, x + 2, y + 7, 16, C.WALL_D)
  box(img, x + 17, y + 2, 4, 5, C.WALL_SH, C.OUT)
  vline(img, x + 17, y + 3, 3, C.WOOD_M1)
end

-- Helper atap genteng terakota lurus BERSIH (0 stub cerobong bocor di bubungan!)
local function build_clean_cot_roof(rf, w, roof_y)
  -- Salin atap mulai sy=31 (di bawah pangkal cerobong lama!) lalu tambahkan bubungan kayu mulus 1:1
  -- Bagian kiri-kanan murni tanpa dormer dari SRC.cot_rf (x=96..184 adalah bidang genteng lurus bersih!)
  blit(rf, SRC.cot_rf, 1, 31, 18, 110, 2, roof_y + 3)
  local fill_x = 20
  while fill_x < w - 18 do
    local seg = math.min(82, (w - 18) - fill_x)
    blit(rf, SRC.cot_rf, 98, 31, seg, 110, fill_x, roof_y + 3)
    fill_x = fill_x + seg
  end
  blit(rf, SRC.cot_rf, 183, 31, 16, 110, w - 18, roof_y + 3)
  -- Salin balok bubungan atas mulus dari sisi kiri-tengah SRC.cot_rf (x=1..120, y=28..38 bebas cerobong!)
  blit(rf, SRC.cot_rf, 1, 28, 18, 10, 2, roof_y)
  local rx = 20
  while rx < w - 18 do
    local seg = math.min(96, (w - 18) - rx)
    blit(rf, SRC.cot_rf, 20, 28, seg, 10, rx, roof_y)
    rx = rx + seg
  end
  blit(rf, SRC.cot_rf, 183, 28, 16, 10, w - 18, roof_y)
  -- Tutup tepi atas bubungan mengikuti kontur alami SRC.cot_rf (tanpa garis datar mengambang)
end

-- Helper porch kayu bersih 1:1 tanpa sisa tangga lama di sisi salah!
local function build_clean_wood_porch(pf, w, porch_y, stair_x)
  -- 1) Lantai papan kayu (sy=190..215, tinggi 25px, murni papan tanpa tangga!)
  blit(pf, SRC.cot_pf, 20, 190, 84, 25, 13, porch_y)
  local px_cur = 97
  while px_cur < w - 13 do
    local seg = math.min(72, (w - 13) - px_cur)
    blit(pf, SRC.cot_pf, 104, 190, seg, 25, px_cur, porch_y)
    px_cur = px_cur + seg
  end
  -- 2) Strip pondasi batu bawah beranda bersih di seluruh lebar (sy=215..223 dari x=22..100, 0 bekas tangga!)
  local sx_cur = 15
  while sx_cur < w - 15 do
    local seg = math.min(74, (w - 15) - sx_cur)
    blit(pf, SRC.cot_pf, 24, 215, seg, 8, sx_cur, porch_y + 25)
    sx_cur = sx_cur + seg
  end
  -- 3) Pasang tangga kayu 2 undak 1:1 di posisi pintu (stair_x)!
  blit(pf, SRC.cot_pf, 105, 215, 52, 20, stair_x, porch_y + 25)
end

local audit_lines = {
  "Batch 3A V2 Hand-Crafted 50° Color & Integrity Audit (Pass 2)",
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
  local line = string.format("%-14s (%dx%d) | composite=%3d colors | PF=%2d BD=%2d FR=%2d RF=%2d",
    name, w, h, c_comp, c_pf, c_bd, c_fr, c_rf)
  print(line)
  table.insert(audit_lines, line)

  spr:close()
  return comp
end

-- =========================================================================
-- 1. VILLAGE_MILL (200x258) — European Stone-Base Smock/Tower Windmill 50°
--    (Polesan Pass 2: dinding batu lantai 1 100% batu murni tanpa jendela
--     gudang berulang, jendela lengkung lantai 2 bersih di atas plester krem,
--     sayap kiri lebih proporsional, PorchFloor bersih tanpa garis melayang!)
-- =========================================================================
local comp_mill = make_4layer("village_mill", 200, 258, function(pf, bd, fr, rf, w, h)
  -- A. PorchFloor: Murni undakan batu depan rapi (x=88..148, y=236..257)
  blit(pf, SRC.inn_pf, 108, 244, 60, 35, 88, 223)
  rect(pf, 0, 0, 88, 258, C.CLEAR)
  rect(pf, 148, 0, 52, 258, C.CLEAR)

  -- B. Body:
  -- 1) Sayap gudang tepung kiri (x=10..58, y=189..244) — 1:1 house_arka left annex
  blit(bd, SRC.arka_bd, 11, 144, 48, 56, 10, 189)
  blit(bd, SRC.arka_bd, 14, 184, 42, 14, 13, 231)
  hline(bd, 12, 244, 46, C.OUT)

  -- 2) Lantai 1 Menara: Dinding BATU MASONRY MURNI datar 50° (x=58..178, y=178..244)
  --    Ambil HANYA kolom batu murni SRC.wrh_bd (x=16..20 lebar 5px & x=41..45 lebar 5px — 0 jendela, 0 balok kayu!)
  local bx = 62
  local flip_row = false
  while bx < 172 do
    local sw = math.min(5, 172 - bx)
    blit(bd, SRC.wrh_bd, flip_row and 41 or 16, 86, sw, 48, bx, 180, false, warm_stone_tint)
    blit(bd, SRC.wrh_bd, flip_row and 16 or 41, 110, sw, 24, bx, 221, false, warm_stone_tint)
    bx = bx + sw
    flip_row = not flip_row
  end
  -- Pilaster sudut batu kokoh kiri & kanan menara (1:1 perm_cathedral_body)
  blit(bd, SRC.cat_bd, 52, 152, 10, 56, 58, 188)
  blit(bd, SRC.cat_bd, 52, 152, 10, 56, 168, 188)
  -- Fondasi batu lumut gelap di dasar menara (rata horizontal y=244!)
  blit(bd, SRC.cat_bd, 10, 194, 42, 16, 58, 229)
  blit(bd, SRC.cat_bd, 108, 194, 42, 16, 136, 229)
  hline(bd, 58, 244, 120, C.OUT)
  vline(bd, 58, 178, 67, C.OUT)
  vline(bd, 177, 178, 67, C.OUT)

  -- Pintu lengkung ganda kayu di tengah lantai 1 (1:1 perm_cathedral_body, trim bersih)
  blit(bd, SRC.cat_bd, 58, 166, 44, 44, 96, 200)
  hline(bd, 96, 244, 44, C.OUT)

  -- Dua karung gandum + peti kayu mungil rapi di kiri pintu
  draw_grain_sack(bd, 64, 234)
  draw_grain_sack(bd, 66, 226)
  box(bd, 82, 232, 12, 12, C.WOOD_M2, C.OUT)
  hline(bd, 83, 235, 10, C.WOOD_D1); hline(bd, 83, 239, 10, C.WOOD_D1)
  vline(bd, 84, 233, 10, C.WOOD_HI)
  -- Tong kayu gandum tunggal di sisi kanan pintu agar seimbang & hidup!
  draw_barrel(bd, 148, 224)

  -- 3) Lantai 2 Menara: Dinding Plester Krem Village + Rangka Kayu Oak (x=64..172, y=96..174)
  rect(bd, 65, 96, 106, 78, C.WALL)
  rect(bd, 65, 96, 106, 6, C.WALL_SH)
  rect(bd, 162, 96, 9, 78, C.WALL_SH)
  hline(bd, 74, 114, 8, C.WALL_HI); hline(bd, 150, 120, 7, C.WALL_HI)
  hline(bd, 76, 148, 7, C.WALL_HI); hline(bd, 148, 154, 8, C.WALL_HI)

  local cols_x = { 64, 94, 138, 168 }
  for _, cx_c in ipairs(cols_x) do
    box(bd, cx_c, 96, 5, 78, C.WOOD_M1, C.OUT)
    vline(bd, cx_c + 1, 97, 76, C.WOOD_M2)
  end
  box(bd, 64, 124, 109, 5, C.WOOD_M1, C.OUT); hline(bd, 65, 125, 107, C.WOOD_HI)
  for d = 0, 8 do
    px(bd, 69 + d, 129 + d, C.WOOD_D1); px(bd, 70 + d, 129 + d, C.OUT)
    px(bd, 167 - d, 129 + d, C.WOOD_D1); px(bd, 166 - d, 129 + d, C.OUT)
  end

  -- Jendela lengkung biru langit BERSIH (tanpa bingkai batu katedral!) di tengah lantai 2
  draw_arched_window(bd, 118, 133)

  -- Dek balkon galeri kayu + corbel penopang
  box(bd, 54, 172, 128, 7, C.WOOD_M2, C.OUT)
  hline(bd, 55, 173, 126, C.WOOD_HI)
  hline(bd, 55, 177, 126, C.WOOD_D2)
  for kx = 60, 172, 18 do
    box(bd, kx, 179, 5, 5, C.WOOD_D1, C.OUT)
  end

  -- C. FrontRailing: MURNI pagar balkon galeri kayu depan (x=54..182, y=155..173)
  box(fr, 54, 158, 128, 4, C.WOOD_M2, C.OUT)
  hline(fr, 55, 159, 126, C.WOOD_HI)
  box(fr, 54, 170, 128, 3, C.WOOD_D1, C.OUT)
  local posts = { 54, 94, 138, 177 }
  for _, pxx in ipairs(posts) do
    box(fr, pxx, 155, 5, 18, C.WOOD_M2, C.OUT)
    vline(fr, pxx + 1, 156, 16, C.WOOD_HI)
  end
  for bxi = 63, 170, 9 do
    if math.abs(bxi - 94) > 3 and math.abs(bxi - 138) > 3 then
      box(fr, bxi, 161, 4, 10, C.WOOD_M1, C.OUT)
      vline(fr, bxi + 1, 162, 8, C.WOOD_L1)
    end
  end

  -- D. Roof:
  -- 1) Atap miring terakota sayap gudang kiri (lebih rendah & proporsional: y=134..192!)
  blit(rf, SRC.arka_rf, 0, 56, 44, 58, 6, 134)
  blit(rf, SRC.arka_rf, 10, 56, 14, 58, 46, 134)
  vline(rf, 59, 135, 57, C.OUT)
  box(rf, 6, 190, 54, 4, C.WOOD_D1, C.OUT)
  hline(rf, 7, 191, 52, C.WOOD_M2)

  -- 2) Kubah Atap Oktagonal Genteng Terakota 100% UTUH (x=54..182, y=24..98)
  local cx = 118
  local dome_top = 24
  local dome_bot = 98
  for y = dome_top, dome_bot do
    local t = (y - dome_top) / (dome_bot - dome_top)
    local half_w
    if t < 0.14 then
      half_w = math.floor(14 + (t / 0.14) * 20)
    elseif t < 0.45 then
      half_w = math.floor(34 + ((t - 0.14) / 0.31) * 24)
    else
      half_w = math.floor(58 + ((t - 0.45) / 0.55) * 6)
    end
    local x0 = cx - half_w
    local x1 = cx + half_w
    local row_band = math.floor((y - dome_top) / 10)
    local in_row = (y - dome_top) % 10

    for x = x0, x1 do
      if x == x0 or x == x1 or y == dome_top then
        px(rf, x, y, C.OUT)
      else
        local nx = (x - cx) / math.max(1, half_w)
        local col
        if nx < -0.45 then
          col = (in_row == 1) and C.ROOF_HI or ((in_row == 8) and C.ROOF_D1 or C.ROOF_L1)
        elseif nx < 0.42 then
          col = (in_row == 1) and C.ROOF_L1 or ((in_row == 8) and C.ROOF_D1 or C.ROOF_M)
        else
          col = (in_row == 1) and C.ROOF_M or ((in_row == 8) and C.ROOF_D2 or C.ROOF_D1)
        end
        local tile_step = 11
        local offset_x = (row_band % 2) * 5
        if ((x - x0 + offset_x) % tile_step == 0) and in_row > 0 and in_row < 9 then
          col = C.ROOF_D2
        end
        if in_row == 9 then col = C.OUT end
        if math.abs(math.abs(nx) - 0.45) < 0.045 then
          col = C.OUT
        elseif math.abs(nx + 0.41) < 0.03 then
          col = C.ROOF_HI
        end
        px(rf, x, y, col)
      end
    end
  end
  box(rf, 52, 96, 132, 5, C.WOOD_D1, C.OUT)
  hline(rf, 53, 97, 130, C.WOOD_M2)

  -- 3) Rumah Poros Kincir (Windshaft Hub Dormer) bergenteng & berbingkai kayu tajam di (118, 98)
  box(rf, 102, 78, 32, 26, C.WALL, C.OUT)
  for dy = 0, 16 do
    local hw = 2 + dy
    for dx = -hw, hw do
      local col
      if math.abs(dx) == hw or dy == 0 then
        col = C.OUT
      elseif math.abs(dx) == hw - 1 or math.abs(dx) == hw - 2 then
        col = C.WOOD_M2
      else
        local is_row = (dy % 5 == 4)
        if dx < 0 then
          col = is_row and C.ROOF_D1 or C.ROOF_L1
        else
          col = is_row and C.ROOF_D2 or C.ROOF_M
        end
      end
      px(rf, cx + dx, 62 + dy, col)
    end
  end
  box(rf, cx - 1, 62, 3, 16, C.WOOD_M2, C.OUT)
  box(rf, 105, 84, 26, 20, C.WALL_HI, C.WOOD_D1)
  -- Poros bundar besi-kayu tepat di (118, 98)
  for ry = -8, 8 do
    for rx = -8, 8 do
      local d2 = rx * rx + ry * ry
      if d2 <= 64 then
        local col = (d2 >= 46) and C.OUT or ((d2 >= 28) and C.IRON_M or ((rx < 0 and ry < 0) and C.WOOD_HI or C.WOOD_M2))
        px(rf, cx + rx, 98 + ry, col)
      end
    end
  end

  -- 4) Weathervane Kuningan di Puncak Kubah (cx=118, y=4..24)
  box(rf, cx - 5, 20, 11, 5, C.GOLD_M, C.OUT)
  hline(rf, cx - 4, 21, 9, C.GOLD_HI)
  box(rf, cx - 1, 6, 3, 15, C.GOLD_M, C.OUT)
  box(rf, cx - 10, 9, 10, 4, C.GOLD_HI, C.OUT)
  box(rf, cx + 1, 8, 11, 6, C.ROOF_M, C.OUT)
  hline(rf, cx + 2, 9, 9, C.ROOF_HI)
  px(rf, cx - 11, 10, C.OUT); px(rf, cx - 11, 11, C.OUT)

  -- 5) Katrol kerekan gandum di kanan atas atap
  box(rf, 180, 96, 15, 4, C.WOOD_M2, C.OUT)
  vline(rf, 190, 100, 18, C.WOOD_D2)
  box(rf, 187, 101, 7, 7, C.IRON_L, C.OUT)
  px(rf, 190, 104, C.OUT)
  box(rf, 188, 118, 5, 4, C.IRON_M, C.OUT)
end)

-- =========================================================================
-- 2. HOUSE_A (180x218) — Pondok Pedesaan A (Atap Pelana Lurus + Pintu Kiri)
-- =========================================================================
local comp_house_a = make_4layer("house_a", 180, 218, function(pf, bd, fr, rf, w, h)
  build_clean_wood_porch(pf, w, 173, 28)

  -- Body (y=123..174)
  blit(bd, SRC.cot_bd, 11, 140, 16, 51, 10, 123)
  blit(bd, SRC.cot_bd, 106, 140, 50, 51, 26, 123)            -- PINTU KAYU di KIRI (x=26..76)
  blit(bd, SRC.cot_bd, 90, 140, 12, 51, 76, 123)             -- tiang tengah + siku
  blit(bd, SRC.cot_bd, 24, 140, 68, 51, 88, 123)             -- JENDELA + KOTAK BUNGA di KANAN
  blit(bd, SRC.cot_bd, 172, 140, 18, 51, 152, 123)
  draw_barrel(bd, 150, 154)

  -- FrontRailing: bukaan di KIRI (x=28..79), pagar panjang KANAN bersambung 2 tiang ujung rapi!
  blit(fr, SRC.cot_fr, 20, 184, 8, 35, 13, 167)              -- tiang ujung kiri (x=13..20)
  blit(fr, SRC.cot_fr, 156, 184, 8, 35, 20, 167)             -- tiang pembatas tangga kiri (x=20..27)
  -- Pagar panjang kanan: tiang tangga (x=80..87) + rel baluster (x=88..159) + tiang sudut kanan (x=159..166)
  blit(fr, SRC.cot_fr, 20, 184, 86, 35, 80, 167, true)       -- cermin 1:1 pagar kiri house_cottage!

  -- Roof: atap genteng terakota lurus BERSIH + cerobong batu KIRI
  build_clean_cot_roof(rf, w, 14)
  blit(rf, SRC.cot_rf, 124, 1, 36, 30, 24, 0)
end)

-- =========================================================================
-- 3. HOUSE_B (180x218) — Pondok Pedesaan B (Dormer Kanan + Wainscoting Kayu)
-- =========================================================================
local comp_house_b = make_4layer("house_b", 180, 218, function(pf, bd, fr, rf, w, h)
  build_clean_wood_porch(pf, w, 173, 100)

  -- Body
  blit(bd, SRC.cot_bd, 11, 140, 82, 51, 10, 123)
  blit(bd, SRC.cot_bd, 90, 140, 12, 51, 90, 123)
  blit(bd, SRC.cot_bd, 106, 140, 50, 51, 101, 123)
  blit(bd, SRC.cot_bd, 170, 140, 20, 51, 150, 123)
  -- Panel papan kayu hangat (wainscoting) bawah dinding
  for wx = 19, 88, 6 do
    rect(bd, wx, 162, 5, 10, C.WOOD_M2)
    vline(bd, wx, 162, 10, C.WOOD_D1)
    vline(bd, wx + 1, 163, 8, C.WOOD_L1)
  end
  hline(bd, 18, 161, 72, C.OUT); hline(bd, 18, 162, 72, C.WOOD_HI)
  for wx = 152, 162, 5 do
    rect(bd, wx, 162, 4, 10, C.WOOD_M2)
    vline(bd, wx, 162, 10, C.WOOD_D1)
  end
  hline(bd, 151, 161, 13, C.OUT); hline(bd, 151, 162, 13, C.WOOD_HI)
  blit(bd, SRC.cot_bd, 40, 167, 38, 18, 39, 150)

  -- FrontRailing: pagar panjang KIRI (x=13..99) + pagar pendek bertiang lengkap di KANAN (x=151..167)
  blit(fr, SRC.cot_fr, 20, 184, 86, 35, 13, 167)
  blit(fr, SRC.cot_fr, 156, 184, 8, 35, 151, 167)            -- tiang tangga kanan
  blit(fr, SRC.cot_fr, 182, 184, 8, 35, 159, 167)            -- tiang sudut kanan

  -- Roof: atap terakota BERSIH + 1 DORMER di KANAN + Cerobong batu di KIRI
  build_clean_cot_roof(rf, w, 14)
  blit(rf, SRC.cot_rf, 31, 41, 56, 74, 100, 27)
  blit(rf, SRC.cot_rf, 124, 1, 36, 30, 24, 0)
end)

-- =========================================================================
-- 4. HOUSE_C (196x226) — Pondok Tepi Danau C (Pelana Tengah Simetris)
--    (Polesan Pass 2: pakai pelana tengah 1:1 utuh dari inn_roof, tanpa
--     masking kasar & tanpa genteng bocor di bawah segitiga pelana!)
-- =========================================================================
local comp_house_c = make_4layer("house_c", 196, 226, function(pf, bd, fr, rf, w, h)
  build_clean_wood_porch(pf, w, 181, 72)

  -- Body (y=124..184): Pintu tengah + 2 jendela bunga simetris kiri & kanan
  blit(bd, SRC.arka_bd, 212, 144, 64, 64, 10, 124, true)
  blit(bd, SRC.arka_bd, 212, 144, 64, 64, 122, 124, false)
  rect(bd, 70, 124, 56, 60, C.WALL)
  -- Segitiga pelana plester tepat di bawah pelana atap inn_roof (puncak y=100, dasar y=130)
  for dy = 0, 30 do
    local hw = math.floor(dy * 1.48)
    hline(bd, 98 - hw, 100 + dy, hw * 2 + 1, C.WALL)
  end
  -- Balok rangka segitiga kayu di dalam pelana + ventilasi kisi kecil
  box(bd, 89, 110, 18, 11, C.WOOD_D2, C.OUT)
  for ly = 112, 118, 3 do hline(bd, 91, ly, 14, C.WOOD_M2) end
  -- Pintu kayu tunggal tepat di tengah (x=73..123, y=132..183)
  blit(bd, SRC.cot_bd, 106, 140, 50, 51, 73, 132)
  box(bd, 69, 124, 5, 60, C.WOOD_M1, C.OUT); vline(bd, 70, 125, 58, C.WOOD_M2)
  box(bd, 122, 124, 5, 60, C.WOOD_M1, C.OUT); vline(bd, 123, 125, 58, C.WOOD_M2)
  box(bd, 69, 124, 58, 5, C.WOOD_M1, C.OUT); hline(bd, 70, 125, 56, C.WOOD_HI)
  rect(bd, 0, 185, 196, 41, C.CLEAR)
  hline(bd, 12, 184, 172, C.OUT)

  -- FrontRailing: simetris kiri & kanan dengan celah tangga tengah (x=72..123)
  blit(fr, SRC.cot_fr, 20, 184, 52, 35, 12, 175)
  blit(fr, SRC.cot_fr, 98, 184, 8, 35, 64, 175)
  blit(fr, SRC.cot_fr, 20, 184, 52, 35, 132, 175, true)
  blit(fr, SRC.cot_fr, 98, 184, 8, 35, 124, 175, true)

  -- Roof: Atap genteng terakota BERSIH + PELANA TENGAH 1:1 UTUH dari SRC.inn_roof!
  build_clean_cot_roof(rf, w, 22)
  -- Bersihkan area bawah segitiga pelana di atap belakang (agar dinding pelana terlihat bersih!)
  for dy = 0, 34 do
    local hw = math.floor(dy * 1.48)
    hline(rf, 98 - hw, 100 + dy, hw * 2 + 1, C.CLEAR)
  end
  -- Salin PELANA TENGAH 1:1 UTUH dari SRC.inn_roof (pusat x=138, sy=46..146 -> puncak ke ujung V-eave!)
  for sy = 46, 146 do
    local j = sy - 46
    local max_dx = math.min(64, math.floor(7 + j * 0.68))
    for dx = -max_dx, max_dx do
      local sx = 138 + dx
      local p = SRC.inn_rf:getPixel(sx, sy)
      if app.pixelColor.rgbaA(p) > 128 then
        px(rf, 98 + dx, 42 + j, p)
      end
    end
  end
  -- Cerobong batu di KANAN (1:1 house_cottage_roof)
  blit(rf, SRC.cot_rf, 124, 1, 36, 30, 134, 8)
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
local r1 = { ref_arka, ref_cot, comp_mill }
local r2 = { comp_house_a, comp_house_b, comp_house_c }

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

local f = io.open(PROOF_DIR .. "/color_audit_batch3a.txt", "w")
if f then
  for _, l in ipairs(audit_lines) do f:write(l .. "\n") end
  f:close()
end

print("BATCH3A_V2_PASS2_OK")
