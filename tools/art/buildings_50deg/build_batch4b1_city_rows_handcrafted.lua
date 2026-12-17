-- ============================================================================
-- Legenda Lumina — Batch 4B-1 Hand-Crafted 50° City Rowhouses (city_row_1..5)
-- & Peremajaan Kanopi + Papan Toko building_kit.png (0 .py, 100% Aseprite Lua)
--
-- Membangun 5 rumah deret kota 2-layer (80x112 px: Body + Roof terpisah)
-- menggunakan 1:1 kitbash genteng, lisplang, dan palet asli Village
-- (house_cottage & house_arka) + menggambar ulang 5 kanopi & 5 papan toko di
-- building_kit.png dengan outline hangat #360501 bebas gaya MS-Paint hitam.
-- ============================================================================

local BASE      = "/Users/herlambang/Documents/legend-lumina"
local LAYER_DIR = BASE .. "/godot/assets/art/buildings/layered"
local BLD_DIR   = BASE .. "/godot/assets/art/buildings"
local SRC_DIR   = BASE .. "/tools/art/buildings_50deg"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch4b1"

app.fs.makeAllDirectories(PROOF_DIR)

local function c(r, g, b, a)
  return Color{ r = r, g = g, b = b, a = a or 255 }
end

-- Palet resmi Village (house_arka & house_cottage)
local C = {
  CLEAR     = c(0, 0, 0, 0),
  OUT       = c(54, 5, 1),        -- #360501 outline utama Village
  OUT_SH    = c(46, 30, 34),      -- #2e1e22 outline batu/bayangan
  SHADOW    = c(46, 30, 34, 96),  -- bayangan tipis bawah atap/lantai

  -- Plester krem Village
  WALL_HI   = c(248, 236, 212),   -- #f8ecd4
  WALL      = c(232, 206, 170),   -- #e8ceaa
  WALL_SH   = c(208, 178, 140),   -- #d0b28c
  WALL_D    = c(180, 148, 112),   -- #b49470

  -- Bata hangat lantai 1
  BRICK_HI  = c(204, 134, 94),    -- #cc865e
  BRICK_M   = c(178, 104, 68),    -- #b26844
  BRICK_D   = c(144, 78, 48),     -- #904e30
  MORTAR    = c(218, 194, 162),   -- #dac2a2

  -- Batu krem / pondasi ashlar
  STONE_HI  = c(214, 204, 186),   -- #d6coba
  STONE_M   = c(174, 162, 146),   -- #aea292
  STONE_D   = c(130, 118, 106),   -- #82766a
  STONE_D2  = c(96, 86, 78),      -- #60564e

  -- Kayu half-timber & pintu Village
  WOOD_HI   = c(178, 132, 96),    -- #b28460
  WOOD_L    = c(154, 98, 62),     -- #9a623e
  WOOD_M    = c(124, 72, 44),     -- #7c482c
  WOOD_D1   = c(98, 52, 32),      -- #623420
  WOOD_D2   = c(76, 36, 22),      -- #4c2416

  -- Kaca biru langit Village (terdeteksi NightLightFx untuk nyala malam!)
  GLASS_HI  = c(146, 204, 216),   -- #92ccd8
  GLASS_L   = c(104, 180, 204),   -- #68b4cc
  GLASS_M   = c(68, 136, 168),    -- #4488a8
  GLASS_D   = c(44, 86, 112),     -- #2c5670

  -- Terakota atap (match house_cottage_roof)
  ROOF_HI   = c(227, 145, 99),
  ROOF_L    = c(213, 111, 77),
  ROOF_M    = c(196, 85, 44),
  ROOF_D1   = c(169, 67, 34),
  ROOF_D2   = c(143, 48, 21),

  -- Aksen bunga, daun, besi, lentera
  LEAF_L    = c(124, 152, 78),
  LEAF_D    = c(68, 98, 40),
  FLWR_R    = c(212, 84, 72),
  FLWR_Y    = c(242, 202, 104),
  IRON_L    = c(148, 152, 162),
  IRON_M    = c(98, 102, 112),
  IRON_D    = c(62, 64, 74),
  GOLD_HI   = c(246, 208, 112),
  GOLD_M    = c(210, 144, 54),
}

local function load_img(name)
  return Image{ fromFile = LAYER_DIR .. "/" .. name }
end

-- Sumber 1:1 hand-crafted asli Village
local COT_RF = load_img("house_cottage_roof.png")
local COT_BD = load_img("house_cottage_body.png")
local COT_PF = load_img("house_cottage_porch_floor.png")
local COT_FR = load_img("house_cottage_front_railing.png")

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
  hline(img, x, y, w, out)
  hline(img, x, y + h - 1, w, out)
  vline(img, x, y, h, out)
  vline(img, x + w - 1, y, h, out)
end

-- Salin piksel 1:1 (0 scaling!)
local function blit(dst, src, sx, sy, sw, sh, dx, dy, flip_x)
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
            dst:drawPixel(dst_x, dst_y, p)
          end
        end
      end
    end
  end
end

-- ===================== KOMPONEN HAND-CRAFTED 50° =====================

-- Pondasi batu dasar (y = 102..109) + anak tangga batu tipis
local function draw_foundation(img, x0, x1, y0, y1)
  rect(img, x0, y0, x1 - x0 + 1, y1 - y0 + 1, C.STONE_M)
  hline(img, x0, y0, x1 - x0 + 1, C.OUT)
  hline(img, x0 + 1, y0 + 1, x1 - x0 - 1, C.STONE_HI)
  hline(img, x0 + 1, y1 - 1, x1 - x0 - 1, C.STONE_D)
  hline(img, x0, y1, x1 - x0 + 1, C.OUT)
  -- Garis blok batu bergantian
  local mid_y = math.floor((y0 + y1) / 2)
  hline(img, x0 + 1, mid_y, x1 - x0 - 1, C.STONE_D2)
  for bx = x0 + 8, x1 - 4, 11 do
    vline(img, bx, y0 + 1, mid_y - y0 - 1, C.STONE_D2)
    px(img, bx + 1, y0 + 1, C.STONE_HI)
  end
  for bx = x0 + 4, x1 - 4, 11 do
    vline(img, bx, mid_y + 1, y1 - mid_y - 1, C.STONE_D2)
    px(img, bx + 1, mid_y + 1, C.STONE_HI)
  end
end

-- Dinding bata hangat lantai 1
local function draw_brick_wall(img, x0, x1, y0, y1)
  rect(img, x0, y0, x1 - x0 + 1, y1 - y0 + 1, C.BRICK_M)
  local row = 0
  for by = y0, y1, 5 do
    hline(img, x0, by, x1 - x0 + 1, C.BRICK_D)
    if by + 1 <= y1 then
      hline(img, x0, by + 1, x1 - x0 + 1, C.BRICK_HI)
    end
    local offset = (row % 2 == 0) and 0 or 5
    for bx = x0 + offset, x1, 10 do
      vline(img, bx, by, math.min(5, y1 - by + 1), C.BRICK_D)
      if bx + 1 <= x1 and by + 2 <= y1 then
        px(img, bx + 1, by + 2, C.BRICK_HI)
      end
    end
    row = row + 1
  end
end

-- Dinding batu krem ashlar lantai 1
local function draw_ashlar_wall(img, x0, x1, y0, y1)
  rect(img, x0, y0, x1 - x0 + 1, y1 - y0 + 1, C.WALL)
  local row = 0
  for by = y0, y1, 6 do
    hline(img, x0, by, x1 - x0 + 1, C.WALL_D)
    if by + 1 <= y1 then hline(img, x0, by + 1, x1 - x0 + 1, C.WALL_HI) end
    local offset = (row % 2 == 0) and 0 or 6
    for bx = x0 + offset, x1, 12 do
      vline(img, bx, by, math.min(6, y1 - by + 1), C.WALL_D)
      if (bx + row * 7) % 3 == 0 and bx + 2 <= x1 and by + 2 <= y1 then
        rect(img, bx + 1, by + 2, 4, 2, C.WALL_SH)
      end
    end
    row = row + 1
  end
end

-- Dinding papan kayu horizontal hangat lantai 1
local function draw_plank_wall(img, x0, x1, y0, y1)
  rect(img, x0, y0, x1 - x0 + 1, y1 - y0 + 1, C.WOOD_M)
  local idx = 0
  for by = y0, y1, 4 do
    hline(img, x0, by, x1 - x0 + 1, C.WOOD_D2)
    if by + 1 <= y1 then
      hline(img, x0, by + 1, x1 - x0 + 1, (idx % 2 == 0) and C.WOOD_L or C.WOOD_HI)
    end
    if by + 3 <= y1 then
      hline(img, x0, by + 3, x1 - x0 + 1, C.WOOD_D1)
    end
    idx = idx + 1
  end
end

-- Dinding plester + rangka half-timber lantai 2 (gaya identik house_cottage!)
local function draw_half_timber_floor2(img, x0, x1, y0, y1)
  rect(img, x0, y0, x1 - x0 + 1, y1 - y0 + 1, C.WALL)
  -- Tekstur plester ringan
  hline(img, x0 + 2, y0 + 3, x1 - x0 - 3, C.WALL_HI)
  hline(img, x0 + 2, y1 - 3, x1 - x0 - 3, C.WALL_SH)
  -- Balok tepi kiri, kanan, tengah, atas, bawah
  box(img, x0, y0, 4, y1 - y0 + 1, C.WOOD_D1, C.OUT)
  vline(img, x0 + 1, y0 + 1, y1 - y0 - 1, C.WOOD_M)
  box(img, x1 - 3, y0, 4, y1 - y0 + 1, C.WOOD_D1, C.OUT)
  vline(img, x1 - 2, y0 + 1, y1 - y0 - 1, C.WOOD_M)

  local cx = math.floor((x0 + x1) / 2) - 1
  box(img, cx, y0, 4, y1 - y0 + 1, C.WOOD_D1, C.OUT)
  vline(img, cx + 1, y0 + 1, y1 - y0 - 1, C.WOOD_M)

  -- Diagonal braces kecil sudut atas (khas house_cottage)
  for d = 0, 5 do
    px(img, x0 + 4 + d, y0 + 6 - d, C.WOOD_D1)
    px(img, x0 + 4 + d, y0 + 5 - d, C.OUT)
    px(img, x1 - 4 - d, y0 + 6 - d, C.WOOD_D1)
    px(img, x1 - 4 - d, y0 + 5 - d, C.OUT)
  end

  -- Balok pemisah lantai 1 & 2 (jetty overhang 1px)
  box(img, x0 - 1, y1 - 3, (x1 - x0 + 1) + 2, 4, C.WOOD_M, C.OUT)
  hline(img, x0, y1 - 2, x1 - x0 + 1, C.WOOD_HI)
end

-- Jendela kaca biru langit Village (terdeteksi NightLightFx!)
local function draw_window(img, x, y, w, h, with_shutters, with_flowerbox)
  if with_shutters then
    -- Daun jendela kiri-kanan
    box(img, x - 5, y + 1, 5, h - 2, C.WOOD_M, C.OUT)
    vline(img, x - 3, y + 2, h - 4, C.WOOD_D1)
    px(img, x - 2, y + 3, C.IRON_M); px(img, x - 2, y + h - 4, C.IRON_M)

    box(img, x + w, y + 1, 5, h - 2, C.WOOD_M, C.OUT)
    vline(img, x + w + 2, y + 2, h - 4, C.WOOD_D1)
    px(img, x + w + 1, y + 3, C.IRON_M); px(img, x + w + 1, y + h - 4, C.IRON_M)
  end

  -- Kusen kayu luar
  box(img, x, y, w, h, C.WOOD_D1, C.OUT)
  -- Ambang atas & bawah
  box(img, x - 1, y - 1, w + 2, 3, C.WOOD_M, C.OUT)
  hline(img, x, y, w, C.WOOD_HI)

  -- Bidang kaca biru langit 4-pane
  local gx, gy, gw, gh = x + 2, y + 2, w - 4, h - 4
  rect(img, gx, gy, gw, gh, C.GLASS_M)
  rect(img, gx, gy, gw, 2, C.GLASS_D)
  rect(img, gx, gy + gh - 3, gw, 3, C.GLASS_L)
  -- Kilau diagonal kaca
  for k = 0, math.min(gw, gh) - 3 do
    px(img, gx + 1 + k, gy + gh - 2 - k, C.GLASS_HI)
  end
  if gw >= 8 then
    px(img, gx + 2, gy + 3, C.GLASS_HI)
    px(img, gx + gw - 3, gy + gh - 2, C.GLASS_HI)
  end
  -- Palang kayu tengah (+)
  local mx = gx + math.floor(gw / 2)
  local my = gy + math.floor(gh / 2)
  vline(img, mx, gy, gh, C.WOOD_D2)
  hline(img, gx, my, gw, C.WOOD_D2)

  if with_flowerbox then
    -- Kotak bunga khas Village
    box(img, x - 1, y + h - 2, w + 2, 5, C.WOOD_M, C.OUT)
    hline(img, x, y + h - 1, w, C.WOOD_L)
    for fx = x, x + w - 1 do
      px(img, fx, y + h - 3, ((fx % 2) == 0) and C.LEAF_L or C.LEAF_D)
      if (fx - x) % 3 == 1 then
        px(img, fx, y + h - 4, ((fx % 2) == 0) and C.FLWR_R or C.FLWR_Y)
      end
    end
  else
    box(img, x - 1, y + h - 2, w + 2, 3, C.WOOD_L, C.OUT)
  end
end

-- Pintu kayu kokoh bergaya house_cottage (18x24 px)
local function draw_door(img, x, y, w, h, is_double)
  -- Kusen kayu
  box(img, x, y, w, h, C.WOOD_D1, C.OUT)
  box(img, x - 1, y, w + 2, 3, C.WOOD_M, C.OUT)
  hline(img, x, y + 1, w, C.WOOD_HI)
  -- Papan pintu
  rect(img, x + 2, y + 3, w - 4, h - 4, C.WOOD_M)
  vline(img, x + 3, y + 3, h - 4, C.WOOD_L)
  vline(img, x + w - 4, y + 3, h - 4, C.WOOD_D1)
  if is_double then
    local mid = x + math.floor(w / 2)
    vline(img, mid, y + 3, h - 4, C.OUT)
    vline(img, mid - 1, y + 3, h - 4, C.WOOD_D1)
    vline(img, mid + 1, y + 3, h - 4, C.WOOD_L)
    -- 2 pegangan besi di tengah
    rect(img, mid - 3, y + 12, 2, 3, C.IRON_L)
    rect(img, mid + 2, y + 12, 2, 3, C.IRON_L)
  else
    -- 3 garis papan vertikal
    vline(img, x + 6, y + 3, h - 4, C.WOOD_D2)
    vline(img, x + 10, y + 3, h - 4, C.WOOD_D2)
    -- 2 engsel besi kiri + gagang cincin kanan
    rect(img, x + 2, y + 7, 5, 2, C.IRON_D)
    px(img, x + 3, y + 7, C.IRON_L)
    rect(img, x + 2, y + 17, 5, 2, C.IRON_D)
    px(img, x + 3, y + 17, C.IRON_L)
    box(img, x + w - 6, y + 11, 3, 4, C.IRON_L, C.OUT)
  end
  -- Anak tangga batu kecil di depan pintu
  box(img, x - 1, y + h - 2, w + 2, 3, C.STONE_HI, C.OUT)
  hline(img, x, y + h - 1, w, C.STONE_M)
end

-- Etalase toko bersih (untuk city_row_4 — TANPA kanopi permanen!)
local function draw_shopfront_window(img, x, y, w, h)
  box(img, x, y, w, h, C.WOOD_D1, C.OUT)
  box(img, x - 1, y - 1, w + 2, 3, C.WOOD_M, C.OUT)
  hline(img, x, y, w, C.WOOD_HI)
  -- Kaca etalase 3-panel lebar
  local gx, gy, gw, gh = x + 2, y + 2, w - 4, h - 6
  rect(img, gx, gy, gw, gh, C.GLASS_M)
  rect(img, gx, gy, gw, 2, C.GLASS_D)
  rect(img, gx, gy + gh - 3, gw, 3, C.GLASS_L)
  for k = 0, gh - 3 do
    px(img, gx + 2 + k, gy + gh - 2 - k, C.GLASS_HI)
    px(img, gx + 12 + k, gy + gh - 2 - k, C.GLASS_HI)
  end
  -- 2 sekat vertikal (3 kaca)
  local s1 = gx + math.floor(gw / 3)
  local s2 = gx + math.floor(2 * gw / 3)
  vline(img, s1, gy, gh, C.WOOD_D2)
  vline(img, s2, gy, gh, C.WOOD_D2)
  -- Meja pajang kayu di bawah etalase
  box(img, x - 1, y + h - 4, w + 2, 5, C.WOOD_M, C.OUT)
  hline(img, x, y + h - 3, w, C.WOOD_HI)
  hline(img, x, y + h - 1, w, C.WOOD_D1)
end

-- Lentera dinding mungil
local function draw_wall_lantern(img, x, y)
  box(img, x, y, 5, 6, C.GOLD_HI, C.OUT)
  px(img, x + 2, y + 2, C.WALL_HI)
  px(img, x + 2, y + 4, C.GOLD_M)
  hline(img, x - 1, y, 7, C.IRON_D)
  hline(img, x, y + 5, 5, C.IRON_D)
end

-- Tong kayu mini di samping pintu
local function draw_mini_barrel(img, x, y)
  box(img, x, y, 9, 11, C.WOOD_M, C.OUT)
  vline(img, x + 2, y + 1, 9, C.WOOD_L)
  vline(img, x + 6, y + 1, 9, C.WOOD_D1)
  hline(img, x + 1, y + 3, 7, C.IRON_D)
  hline(img, x + 1, y + 7, 7, C.IRON_D)
  px(img, x + 2, y + 3, C.IRON_L)
  px(img, x + 2, y + 7, C.IRON_L)
end

-- Cerobong batu bersih (warna batu netral agar tidak tercat roof_recolor.gdshader!)
local function draw_chimney(img, x, y, w, h)
  box(img, x + 1, y + 4, w - 2, h - 4, C.STONE_M, C.OUT)
  for cy = y + 7, y + h - 2, 3 do
    hline(img, x + 2, cy, w - 4, C.STONE_D2)
    px(img, x + 3, cy - 1, C.STONE_HI)
  end
  -- Topi cerobong
  box(img, x, y, w, 5, C.STONE_HI, C.OUT)
  hline(img, x + 1, y + 1, w - 2, C.WALL_HI)
  hline(img, x + 1, y + 3, w - 2, C.STONE_D)
  -- Lubang asap atas
  rect(img, x + 3, y + 1, w - 6, 2, C.OUT_SH)
end

-- Atap dasar 50° 1:1 KITBASH genteng dari house_cottage_roof.png!
local function draw_base_roof_50deg(img, y_top, y_bot)
  local x0, x1 = 1, 78
  local w = x1 - x0 + 1
  local shingle_h = y_bot - (y_top + 6)

  -- 1. Salin 1:1 genteng terakota hand-crafted dari house_cottage_roof (x=96..168, y=46..126)
  blit(img, COT_RF, 96, 46, 70, shingle_h, 5, y_top + 6, false)

  -- 2. Garis gelap dasar genteng + lis atap bawah
  hline(img, x0 + 2, y_bot - 2, w - 4, C.ROOF_D2)
  hline(img, x0 + 1, y_bot - 1, w - 2, C.WOOD_D2)
  hline(img, x0, y_bot, w, C.OUT)

  -- 3. Lisplang kayu vertikal kiri & kanan (match house_cottage_roof)
  box(img, x0, y_top + 5, 4, y_bot - (y_top + 5) + 1, C.WOOD_M, C.OUT)
  vline(img, x0 + 1, y_top + 6, y_bot - (y_top + 6), C.WOOD_HI)
  box(img, x1 - 3, y_top + 5, 4, y_bot - (y_top + 5) + 1, C.WOOD_M, C.OUT)
  vline(img, x1 - 2, y_top + 6, y_bot - (y_top + 6), C.WOOD_HI)

  -- 4. Balok bubungan atas (ridge beam)
  box(img, x0, y_top, w, 6, C.WOOD_M, C.OUT)
  hline(img, x0 + 1, y_top + 1, w - 2, C.WOOD_HI)
  hline(img, x0 + 1, y_top + 4, w - 2, C.WOOD_D1)
end

-- Dormer pelana 50° tajam di atas atap (dengan kaca biru langit & lis krem)
local function draw_dormer(img, cx, y_peak, w_base)
  local half = math.floor(w_base / 2)
  local y_eave = y_peak + half
  local box_h = 14

  -- Dinding plester dormer (warna plester krem -> bebas recolor shader!)
  box(img, cx - half + 2, y_eave - 2, w_base - 4, box_h, C.WALL, C.OUT)
  hline(img, cx - half + 3, y_eave + box_h - 4, w_base - 6, C.WALL_SH)

  -- Segitiga atap dormer (terakota tajam -> ikut recolor selaras atap!)
  for dy = 0, half do
    local lx = cx - dy
    local rx = cx + dy
    for xx = lx, rx do
      local is_edge = (xx == lx or xx == rx)
      local is_inner_gable = (dy >= 4 and xx > lx + 2 and xx < rx - 2)
      if is_edge then
        px(img, xx, y_peak + dy, C.OUT)
      elseif is_inner_gable then
        px(img, xx, y_peak + dy, C.WALL_HI)
      else
        local col = (xx < cx) and C.ROOF_L or C.ROOF_M
        if (dy % 3 == 0) then col = C.ROOF_D1 end
        px(img, xx, y_peak + dy, col)
      end
    end
  end
  -- Garis tepi segitiga plester dalam
  for dy = 3, half do
    px(img, cx - dy + 2, y_peak + dy, C.OUT)
    px(img, cx + dy - 2, y_peak + dy, C.OUT)
  end

  -- Jendela kecil biru langit di dormer
  draw_window(img, cx - 5, y_eave, 11, 10, false, false)
end

-- Pelana depan besar (Front-Gable untuk city_row_2)
local function draw_front_gable_roof(img, cx, y_peak, y_bot)
  -- Atap belakang dasar
  draw_base_roof_50deg(img, y_peak + 8, y_bot)
  -- Segitiga pelana depan
  local half = 24
  for dy = 0, half do
    local y = y_peak + dy
    if y <= y_bot then
      local lx = cx - dy
      local rx = cx + dy
      for xx = lx, rx do
        local is_out = (xx == lx or xx == rx)
        local is_roof_rim = (xx <= lx + 3 or xx >= rx - 3)
        if is_out then
          px(img, xx, y, C.OUT)
        elseif is_roof_rim then
          local col = (xx < cx) and C.ROOF_HI or C.ROOF_M
          if dy % 4 == 0 then col = C.ROOF_D1 end
          px(img, xx, y, col)
        else
          px(img, xx, y, (dy < 8) and C.WALL_HI or C.WALL)
        end
      end
      if dy >= 4 then
        px(img, lx + 4, y, C.OUT)
        px(img, rx - 4, y, C.OUT)
      end
    end
  end
  -- Rangka kayu horizontal & vertikal di dalam pelana depan
  box(img, cx - half + 4, y_peak + half - 1, (half - 4) * 2 + 1, 11, C.WALL, C.OUT)
  vline(img, cx - 10, y_peak + 14, 20, C.WOOD_D1)
  vline(img, cx + 10, y_peak + 14, 20, C.WOOD_D1)
  hline(img, cx - half + 4, y_peak + half + 9, (half - 4) * 2 + 1, C.OUT)
  -- Jendela loteng di tengah pelana
  draw_window(img, cx - 6, y_peak + 17, 13, 12, false, false)
end

-- ===================== BUILDER 5 VARIAN CITY ROW =====================
local function build_city_row(variant_idx)
  local W, H = 80, 112
  local body = Image(W, H, ColorMode.RGBA)
  local roof = Image(W, H, ColorMode.RGBA)

  -- Tembok samping & lantai 1 dasar (x = 4..75, y = 74..109)
  local bx0, bx1 = 4, 75
  local f1_y0, f1_y1 = 74, 102
  local f2_y0, f2_y1 = 48, 74

  if variant_idx == 1 then
    -- city_row_1 (bv=5): Ruko Bata-Plester Klasik
    draw_brick_wall(body, bx0, bx1, f1_y0, f1_y1)
    draw_foundation(body, bx0, bx1, 102, 109)
    draw_half_timber_floor2(body, 3, 76, f2_y0, f2_y1)
    -- Garis luar lantai 1
    vline(body, bx0, f1_y0, 36, C.OUT); vline(body, bx1, f1_y0, 36, C.OUT)
    -- Pintu kiri + jendela bunga kanan
    draw_door(body, 11, 85, 18, 25, false)
    draw_window(body, 43, 81, 18, 15, true, true)
    -- Lantai 2: 2 jendela simetris
    draw_window(body, 12, 54, 16, 13, false, true)
    draw_window(body, 52, 54, 16, 13, false, true)
    -- Roof: pelana lurus + cerobong kiri
    draw_chimney(roof, 12, 3, 14, 15)
    draw_base_roof_50deg(roof, 14, 50)

  elseif variant_idx == 2 then
    -- city_row_2 (bv=6): Rumah Pelana Depan (Front-Gable, bebas dinding kosong!)
    draw_ashlar_wall(body, bx0, bx1, f1_y0, f1_y1)
    draw_foundation(body, bx0, bx1, 102, 109)
    draw_half_timber_floor2(body, 3, 76, f2_y0, f2_y1)
    vline(body, bx0, f1_y0, 36, C.OUT); vline(body, bx1, f1_y0, 36, C.OUT)
    -- Pintu ganda tengah + 2 lentera + 2 jendela sempit
    draw_door(body, 29, 85, 22, 25, true)
    draw_wall_lantern(body, 22, 88)
    draw_wall_lantern(body, 53, 88)
    draw_window(body, 9, 82, 11, 14, false, true)
    draw_window(body, 60, 82, 11, 14, false, true)
    -- Lantai 2: 2 jendela berdaun
    draw_window(body, 12, 54, 15, 13, false, false)
    draw_window(body, 53, 54, 15, 13, false, false)
    -- Roof: pelana depan + cerobong kanan
    draw_chimney(roof, 58, 4, 13, 16)
    draw_front_gable_roof(roof, 40, 8, 50)

  elseif variant_idx == 3 then
    -- city_row_3 (bv=7): Rumah Dormer Kanan (pintu kanan — ritme bolak-balik!)
    draw_brick_wall(body, bx0, bx1, f1_y0, f1_y1)
    draw_foundation(body, bx0, bx1, 102, 109)
    draw_half_timber_floor2(body, 3, 76, f2_y0, f2_y1)
    vline(body, bx0, f1_y0, 36, C.OUT); vline(body, bx1, f1_y0, 36, C.OUT)
    -- Jendela bunga kiri + pintu lengkung kanan
    draw_window(body, 16, 81, 18, 15, true, true)
    draw_door(body, 50, 85, 18, 25, false)
    -- Lantai 2: 2 jendela biru langit
    draw_window(body, 12, 54, 16, 13, false, false)
    draw_window(body, 52, 54, 16, 13, false, true)
    -- Roof: dormer kanan + cerobong kiri
    draw_chimney(roof, 11, 3, 14, 15)
    draw_base_roof_50deg(roof, 14, 50)
    draw_dormer(roof, 56, 20, 22)

  elseif variant_idx == 4 then
    -- city_row_4 (bv=8): Ruko Etalase Pasar (TANPA kanopi permanen -> 0 bug kanopi ganda!)
    draw_ashlar_wall(body, bx0, bx1, f1_y0, f1_y1)
    draw_foundation(body, bx0, bx1, 102, 109)
    draw_half_timber_floor2(body, 3, 76, f2_y0, f2_y1)
    vline(body, bx0, f1_y0, 36, C.OUT); vline(body, bx1, f1_y0, 36, C.OUT)
    -- Pintu kiri + etalase toko lebar kanan (bebas awning!)
    draw_door(body, 9, 85, 18, 25, false)
    draw_shopfront_window(body, 34, 80, 34, 20)
    -- Lantai 2: 2 jendela
    draw_window(body, 12, 54, 16, 13, false, true)
    draw_window(body, 52, 54, 16, 13, false, false)
    -- Roof: dormer kiri + cerobong kanan
    draw_chimney(roof, 55, 3, 14, 15)
    draw_base_roof_50deg(roof, 14, 50)
    draw_dormer(roof, 24, 20, 22)

  else
    -- city_row_5 (bv=9): Rumah Papan Kayu Pekerja (kbawah & kpasar)
    draw_plank_wall(body, bx0, bx1, f1_y0, f1_y1)
    draw_foundation(body, bx0, bx1, 102, 109)
    draw_half_timber_floor2(body, 3, 76, f2_y0, f2_y1)
    vline(body, bx0, f1_y0, 36, C.OUT); vline(body, bx1, f1_y0, 36, C.OUT)
    -- Pintu tengah + jendela kiri + tong mini & jendela kanan
    draw_door(body, 31, 85, 18, 25, false)
    draw_window(body, 10, 81, 14, 13, false, false)
    draw_window(body, 56, 81, 14, 12, false, false)
    draw_mini_barrel(body, 58, 97)
    -- Lantai 2: 2 jendela bunga
    draw_window(body, 12, 54, 16, 13, false, true)
    draw_window(body, 52, 54, 16, 13, false, true)
    -- Roof: pelana lurus + cerobong kiri
    draw_chimney(roof, 14, 3, 14, 15)
    draw_base_roof_50deg(roof, 14, 50)
  end

  -- Bayangan halus di bawah tepi atap pada body (y = 50..52)
  hline(body, 4, 50, 72, C.WALL_D)

  -- Simpan master .aseprite (2 layer: Body & Roof) + ekspor PNG
  local spr = Sprite(W, H, ColorMode.RGB)
  local l_body = spr.layers[1]
  l_body.name = "Body"
  spr:newCel(l_body, 1, body)
  local l_roof = spr:newLayer()
  l_roof.name = "Roof"
  spr:newCel(l_roof, 1, roof)
  spr:saveAs(SRC_DIR .. "/city_row_" .. variant_idx .. ".aseprite")

  body:saveAs(LAYER_DIR .. "/city_row_" .. variant_idx .. "_body.png")
  roof:saveAs(LAYER_DIR .. "/city_row_" .. variant_idx .. "_roof.png")
  spr:close()

  return body, roof
end

-- ===================== UPGRADE BUILDING_KIT.PNG (KANOPI & PAPAN TOKO) =====================
local function upgrade_building_kit()
  local kit_path = BLD_DIR .. "/building_kit.png"
  local kit = Image{ fromFile = kit_path }

  -- 5 warna kanopi 50° hangat (Red, Blue, Green, Orange, Purple) di y=128..143 (row 8)
  local awning_pals = {
    { hi = c(206, 82, 62),  mid = c(174, 54, 42),  sh = c(128, 34, 28) }, -- RED_WHITE
    { hi = c(96, 144, 188), mid = c(62, 102, 146), sh = c(42, 68, 104) }, -- BLUE_WHITE
    { hi = c(108, 156, 84), mid = c(74, 118, 56),  sh = c(48, 82, 38) },  -- GREEN_WHITE
    { hi = c(224, 148, 66), mid = c(192, 108, 42), sh = c(144, 72, 26) }, -- ORANGE_WHITE
    { hi = c(154, 102, 168),mid = c(116, 68, 130), sh = c(80, 44, 94) },  -- PURPLE_WHITE
  }
  local cream_hi = c(248, 238, 218)
  local cream_m  = c(228, 212, 184)
  local cream_sh = c(188, 168, 138)

  for idx = 0, 4 do
    local ox = idx * 16
    local oy = 128
    rect(kit, ox, oy, 16, 16, C.CLEAR)
    local pal = awning_pals[idx + 1]
    -- Palang kayu atas (y = oy+2..oy+3)
    hline(kit, ox, oy + 2, 16, C.OUT)
    hline(kit, ox, oy + 3, 16, C.WOOD_L)
    -- Kain bergaris miring 50° (y = oy+4..oy+11)
    for y = 0, 7 do
      for x = 0, 15 do
        local is_col = (math.floor(x / 4) % 2 == 0)
        local col
        if y == 0 then col = is_col and pal.hi or cream_hi
        elseif y <= 4 then col = is_col and pal.mid or cream_m
        elseif y <= 6 then col = is_col and pal.sh or cream_sh
        else col = C.OUT end
        px(kit, ox + x, oy + 4 + y, col)
      end
    end
    -- Pinggir bawah bergelombang (scalloped fringe)
    for x = 0, 15 do
      local mod = x % 4
      if mod == 1 or mod == 2 then
        local is_col = (math.floor(x / 4) % 2 == 0)
        px(kit, ox + x, oy + 11, is_col and pal.sh or cream_sh)
        px(kit, ox + x, oy + 12, C.OUT)
      end
    end
  end

  -- 5 Papan Toko gantung (y = 144..159, row 9): TAVERN, WEAPON, POTION, MAGIC, CLINIC
  for sc = 0, 4 do
    local ox = sc * 16
    local oy = 144
    rect(kit, ox, oy, 16, 16, C.CLEAR)
    -- Braket besi gantung atas
    hline(kit, ox + 1, oy + 1, 14, C.OUT)
    hline(kit, ox + 2, oy + 2, 12, C.IRON_M)
    px(kit, ox + 4, oy + 3, C.IRON_D); px(kit, ox + 11, oy + 3, C.IRON_D)
    -- Papan kayu berbingkai #360501
    box(kit, ox + 1, oy + 3, 14, 12, C.WOOD_M, C.OUT)
    box(kit, ox + 2, oy + 4, 12, 10, C.WALL, C.WOOD_D1)
    -- Paku sudut
    px(kit, ox + 2, oy + 4, C.IRON_D); px(kit, ox + 13, oy + 4, C.IRON_D)
    px(kit, ox + 2, oy + 13, C.IRON_D); px(kit, ox + 13, oy + 13, C.IRON_D)

    if sc == 0 then
      -- TAVERN: Gelas bir/teh berbusa emas
      box(kit, ox + 5, oy + 6, 6, 7, C.GOLD_M, C.OUT)
      rect(kit, ox + 6, oy + 6, 4, 2, C.WALL_HI)
      vline(kit, ox + 11, oy + 7, 4, C.OUT)
    elseif sc == 1 then
      -- WEAPON: Bilah pedang diagonal baja + hulu emas
      for k = 0, 5 do
        px(kit, ox + 10 - k, oy + 6 + k, C.IRON_L)
        px(kit, ox + 11 - k, oy + 6 + k, C.IRON_D)
      end
      hline(kit, ox + 4, oy + 11, 5, C.GOLD_M)
      px(kit, ox + 5, oy + 12, C.WOOD_D2)
    elseif sc == 2 then
      -- POTION: Labu ramuan merah bulat
      box(kit, ox + 5, oy + 8, 6, 5, C.FLWR_R, C.OUT)
      px(kit, ox + 6, oy + 9, C.WALL_HI)
      box(kit, ox + 6, oy + 6, 4, 3, C.GLASS_HI, C.OUT)
    elseif sc == 3 then
      -- MAGIC: Kristal biru bersinar
      px(kit, ox + 7, oy + 5, C.OUT); px(kit, ox + 8, oy + 5, C.OUT)
      rect(kit, ox + 6, oy + 6, 4, 6, C.GLASS_L)
      rect(kit, ox + 7, oy + 6, 2, 5, C.GLASS_HI)
      vline(kit, ox + 5, oy + 7, 4, C.OUT); vline(kit, ox + 10, oy + 7, 4, C.OUT)
      hline(kit, ox + 6, oy + 12, 4, C.OUT)
    else
      -- CLINIC: Palang merah di papan krem bersih
      rect(kit, ox + 7, oy + 6, 2, 6, C.FLWR_R)
      rect(kit, ox + 5, oy + 8, 6, 2, C.FLWR_R)
    end
  end

  kit:saveAs(kit_path)
  return kit
end

-- ===================== KOMPOSIT & 3 BUKTI WAJIB =====================
local function count_unique_colors(img)
  local seen = {}
  local n = 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      if app.pixelColor.rgbaA(p) > 0 then
        local key = p
        if not seen[key] then
          seen[key] = true
          n = n + 1
        end
      end
    end
  end
  return n
end

local function composite_two(body, roof)
  local out = Image(body.width, body.height, ColorMode.RGBA)
  blit(out, body, 0, 0, body.width, body.height, 0, 0, false)
  blit(out, roof, 0, 0, roof.width, roof.height, 0, 0, false)
  return out
end

local bodies, roofs, comps = {}, {}, {}
for i = 1, 5 do
  bodies[i], roofs[i] = build_city_row(i)
  comps[i] = composite_two(bodies[i], roofs[i])
  comps[i]:saveAs(PROOF_DIR .. "/city_row_" .. i .. "_composite.png")
end

local kit_img = upgrade_building_kit()

-- Bukti #1: comparison_1to1_vs_village.png (house_cottage asli + 5 city_row berderet + 1 contoh dengan awning & papan!)
local cot_comp = Image(COT_BD.width, COT_BD.height, ColorMode.RGBA)
blit(cot_comp, COT_PF, 0, 0, COT_PF.width, COT_PF.height, 0, 0, false)
blit(cot_comp, COT_BD, 0, 0, COT_BD.width, COT_BD.height, 0, 0, false)
blit(cot_comp, COT_FR, 0, 0, COT_FR.width, COT_FR.height, 0, 0, false)
blit(cot_comp, COT_RF, 0, 0, COT_RF.width, COT_RF.height, 0, 0, false)

local cmp_w = 200 + 20 + (5 * 88) + 20 + 88 + 20
local cmp_h = 248
local cmp = Image(cmp_w, cmp_h, ColorMode.RGBA)
rect(cmp, 0, 0, cmp_w, cmp_h, c(108, 152, 76)) -- latar rumput Village
-- Garis lantai bersama (y = 228)
local floor_y = 228
-- Patokan house_cottage (kaki bangunan sekitar y=190 di kanvas 235)
blit(cmp, cot_comp, 0, 0, cot_comp.width, cot_comp.height, 10, floor_y - 190, false)
-- 5 city_row_1..5 sejajar lantai
for i = 1, 5 do
  local dx = 224 + (i - 1) * 86
  blit(cmp, comps[i], 0, 0, 80, 112, dx, floor_y - 110, false)
end
-- Contoh city_row_4 dengan kanopi merah-putih & papan ramuan dari building_kit.png (bebas kanopi ganda!)
local demo_x = 224 + 5 * 86 + 14
blit(cmp, comps[4], 0, 0, 80, 112, demo_x, floor_y - 110, false)
for a = 0, 2 do
  blit(cmp, kit_img, 0, 128, 16, 16, demo_x + 16 + a * 16, floor_y - 40, false)
end
blit(cmp, kit_img, 32, 144, 16, 16, demo_x + 68, floor_y - 42, false)
cmp:saveAs(PROOF_DIR .. "/comparison_1to1_vs_village.png")

-- Bukti #2: city_rows_2layers.png (Baris 1: Body, Baris 2: Roof, Baris 3: Composite)
local lay_w = 16 + 5 * 90
local lay_h = 16 + 3 * 120
local lay = Image(lay_w, lay_h, ColorMode.RGBA)
rect(lay, 0, 0, lay_w, lay_h, c(40, 44, 56))
for i = 1, 5 do
  local x = 12 + (i - 1) * 90
  blit(lay, bodies[i], 0, 0, 80, 112, x, 10, false)
  blit(lay, roofs[i],  0, 0, 80, 112, x, 130, false)
  blit(lay, comps[i],  0, 0, 80, 112, x, 250, false)
end
lay:saveAs(PROOF_DIR .. "/city_rows_2layers.png")

-- Bukti #3: color_audit_batch4b1.txt
local lines = {
  "Batch 4B-1 Hand-Crafted 50° City Rowhouses (80x112 2-Layer) & building_kit Audit",
  "================================================================================"
}
for i = 1, 5 do
  local bc = count_unique_colors(bodies[i])
  local rc = count_unique_colors(roofs[i])
  local cc = count_unique_colors(comps[i])
  table.insert(lines, string.format("city_row_%d (80x112) | composite=%2d colors | Body=%2d | Roof=%2d", i, cc, bc, rc))
end
table.insert(lines, string.format("building_kit.png (256x256) | total=%d colors (awnings + signs upgraded to #360501)", count_unique_colors(kit_img)))

local f = io.open(PROOF_DIR .. "/color_audit_batch4b1.txt", "w")
f:write(table.concat(lines, "\n") .. "\n")
f:close()
print("BATCH4B1_ASEPRITE_DONE")
