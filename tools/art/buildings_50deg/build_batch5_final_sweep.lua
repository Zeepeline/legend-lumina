-- ============================================================================
-- Legenda Lumina — Batch 5 Final Sweep: 50° Orthogonal City Fortification Set (Pass 2 Polished)
-- Dibangun 100% dari KOMPONEN HAND-CRAFTED ASLI proyek (godot/assets/art/buildings/layered/)
-- menyatu 1:1 dengan gatehouse Batch 1 V2 & patokan Village (0 resize, 0 blur, 0 .py):
--   1. sp_b_citywall_tower.png (108x176) : 50° Orthogonal Limestone Watchtower (bebas alas heksagon miring!)
--   2. sp_b_citywall_h.png     (112x116) : 50° Orthogonal Seamless Horizontal Curtain Wall
--   3. sp_b_citywall_v.png     (56x140)  : 50° Orthogonal Seamless Vertical Side Rampart
--   4. sp_b_citywall_l.png     (488x116) : 50° Orthogonal Left Gatehouse Flanking Wall
--   5. sp_b_citywall_r.png     (486x116) : 50° Orthogonal Right Gatehouse Flanking Wall
-- ============================================================================

local BASE      = "/Users/herlambang/Documents/legend-lumina"
local LAYER_DIR = BASE .. "/godot/assets/art/buildings/layered"
local BLD_DIR   = BASE .. "/godot/assets/art/buildings"
local SRC_DIR   = BASE .. "/tools/art/buildings_50deg"
local PROOF_DIR = BASE .. "/docs/previews/buildings_50deg_batch5"

local function c(r, g, b, a)
  return Color{ r = r, g = g, b = b, a = a or 255 }
end

local C = {
  CLEAR     = c(0, 0, 0, 0),
  OUT       = c(54, 5, 1),       -- #360501 outline utama Village
  DARK_OUT  = c(46, 30, 34),     -- #2e1e22
  WALL      = c(230, 204, 167),  -- #e6cca7 batu kapur hangat
  WALL_SH   = c(200, 174, 138),  -- bayangan batu kapur
  WALL_D    = c(154, 136, 114),  -- nat & sisi gelap kapur
  WALL_HI   = c(250, 236, 212),  -- sorotan atas merlon
  WOOD_D2   = c(93, 34, 20),     -- #5d2214
  WOOD_D1   = c(103, 56, 39),    -- #673827
  WOOD_M1   = c(124, 76, 48),    -- #7c4c30
  WOOD_M2   = c(157, 85, 50),    -- #9d5532
  WOOD_L1   = c(168, 110, 76),   -- #a86e4c
  WOOD_HI   = c(192, 144, 108),  -- #c0906c
  STONE_D   = c(74, 70, 72),     -- #4a4648
  STONE_G   = c(110, 104, 106),  -- #6e686a
  STONE_L   = c(162, 152, 142),  -- #a2988e
  GLASS_D   = c(44, 85, 110),
  GLASS_M   = c(66, 134, 166),
  GLASS_L   = c(104, 180, 204),
  GLASS_HI  = c(146, 204, 216),
}

local function load_layer(name)
  return Image{ fromFile = LAYER_DIR .. "/" .. name }
end

local SRC = {
  acad_pf = load_layer("acad_main_porch_floor.png"),
  cat_bd  = load_layer("perm_cathedral_body.png"),
  man_rf  = load_layer("perm_manor_roof.png"),
  gate_pf = load_layer("gatehouse_porch_floor.png"),
  gate_bd = load_layer("gatehouse_body.png"),
  gate_rf = load_layer("gatehouse_roof.png"),
  arka_pf = load_layer("house_arka_porch_floor.png"),
  arka_bd = load_layer("house_arka_body.png"),
  arka_fr = load_layer("house_arka_front_railing.png"),
  arka_rf = load_layer("house_arka_roof.png"),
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

-- Kuantisasi diskrit tekstur batu kapur 5 nada (serasi 100% dengan gatehouse Batch 1 V2)
local function limestone_tint(r, g, b)
  local lum = 0.299 * r + 0.587 * g + 0.114 * b
  if lum < 72 then return 134, 118, 98
  elseif lum < 108 then return 154, 136, 114
  elseif lum < 138 then return 188, 166, 136
  elseif lum < 168 then return 216, 194, 160
  else return 238, 216, 180
  end
end

-- Isi batu kapur 100% padat (0 celah transparan!) dari blok interior bersih acad_main_porch_floor
local function fill_limestone_crisp(img, x, y, ww, hh)
  rect(img, x, y, ww, hh, C.WALL)
  for py = 0, hh - 1, 22 do
    local sh = math.min(22, hh - py)
    local ox = ((math.floor(py / 22)) % 2) * 12
    for px_i = 0, ww - 1, 44 do
      local sw = math.min(44, ww - px_i)
      blit(img, SRC.acad_pf, 24 + ox, 266, sw, sh, x + px_i, y + py, false, limestone_tint)
    end
  end
end

-- Isi fondasi batu lumut 100% padat (0 celah transparan bawah!)
local function fill_moss_base(img, x, y, ww, hh)
  rect(img, x, y, ww, hh, C.STONE_D)
  for fx = 0, ww - 1, 36 do
    local sw = math.min(36, ww - fx)
    blit(img, SRC.cat_bd, 14, 195, sw, math.min(13, hh), x + fx, y)
  end
  hline(img, x, y, ww, C.OUT)
  hline(img, x, y + hh - 1, ww, C.OUT)
end

local function count_unique_colors(img)
  local seen, n = {}, 0
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local p = img:getPixel(x, y)
      if app.pixelColor.rgbaA(p) > 128 then
        local k = app.pixelColor.rgbaR(p)*65536 + app.pixelColor.rgbaG(p)*256 + app.pixelColor.rgbaB(p)
        if not seen[k] then seen[k] = true; n = n + 1 end
      end
    end
  end
  return n
end

local report = {}

local function save_asset(name, img, out_png)
  local spr = Sprite(img.width, img.height, ColorMode.RGB)
  spr.layers[1].name = "Fortification"
  spr:newCel(spr.layers[1], 1, img, Point(0, 0))
  spr:saveAs(SRC_DIR .. "/" .. name .. ".aseprite")
  img:saveAs(out_png)
  img:saveAs(PROOF_DIR .. "/" .. name .. "_new.png")
  local nc = count_unique_colors(img)
  local line = string.format("%-24s %dx%d | unique_colors=%2d (SHARP 50°)", name, img.width, img.height, nc)
  table.insert(report, line)
  print(line)
  spr:close()
end

-- =========================================================================
-- 1. SP_B_CITYWALL_TOWER (108x176) — 50° Orthogonal Limestone Watchtower
--    Saudara kembar menara gatehouse Batch 1 V2:
--    - Atap piramida biru-sabak berfinial emas 100% UTUH (perm_manor_roof 67x73, 0 patah/tangga!)
--    - Badan atas batu kapur + jendela gotik biru langit 100% TERLIHAT DI TENGAH!
--    - Galeri balkon kayu berpagar kokoh (y=99..115) tepat di bawah ambang jendela!
--    - Badan bawah batu kapur datar 50° + pilaster perm_cathedral + 2 celah panah + fondasi batu lumut!
-- =========================================================================
local img_tower = Image(108, 176, ColorMode.RGB)
img_tower:clear(C.CLEAR)
do
  -- 1) Badan menara menerus PENUH (x=17..90, w=74, y=68..174) agar 0 celah transparan di balik pagar balkon!
  fill_limestone_crisp(img_tower, 19, 68, 70, 94)
  blit(img_tower, SRC.cat_bd, 52, 152, 10, 56, 17, 106)
  blit(img_tower, SRC.cat_bd, 52, 152, 10, 56, 81, 106)
  blit(img_tower, SRC.cat_bd, 52, 152, 10, 40, 17, 68)
  blit(img_tower, SRC.cat_bd, 52, 152, 10, 40, 81, 68)
  fill_moss_base(img_tower, 17, 161, 74, 14)
  vline(img_tower, 17, 68, 107, C.OUT)
  vline(img_tower, 90, 68, 107, C.OUT)
  -- Bayangan jatuh balkon galeri
  hline(img_tower, 18, 117, 72, C.WALL_D)
  hline(img_tower, 18, 118, 72, C.WALL_D)
  -- 2 Celah panah benteng simetris di lantai bawah
  for _, ax in ipairs({ 36, 64 }) do
    box(img_tower, ax, 128, 8, 22, C.DARK_OUT, C.OUT)
    vline(img_tower, ax + 3, 130, 18, C.STONE_D)
    hline(img_tower, ax - 2, 136, 12, C.OUT)
    hline(img_tower, ax - 1, 137, 10, C.DARK_OUT)
  end

  -- 2) Jendela gotik lengkung biru langit DEAD-CENTER di ruang jaga (y=72..100, 100% bebas pagar!)
  -- cat_bd arch berada di x=28..41 (14 px), jadi blit(28..41 -> dx=47..60, tepat di tengah x=54!)
  blit(img_tower, SRC.cat_bd, 28, 160, 14, 30, 47, 72, false, function(r, g, b)
    if r > 160 and g < 110 and b < 110 then return 66, 134, 166 end
    return r, g, b
  end)

  -- 3) Balkon galeri kayu pengawas (x=10..97, y=99..117) tepat di bawah jendela ruang jaga!
  for kx = 17, 85, 11 do
    box(img_tower, kx, 114, 6, 5, C.WOOD_D1, C.OUT)
    vline(img_tower, kx + 2, 115, 3, C.WOOD_M2)
  end
  box(img_tower, 10, 110, 88, 5, C.WOOD_D1, C.OUT)
  hline(img_tower, 11, 111, 86, C.WOOD_HI)
  -- Latar lantai & bayangan di dalam balkon di sisi kiri/kanan luar dinding menara
  rect(img_tower, 12, 102, 6, 8, C.WOOD_D2)
  rect(img_tower, 90, 102, 6, 8, C.WOOD_D2)
  box(img_tower, 10, 99, 88, 4, C.WOOD_M2, C.OUT)
  hline(img_tower, 11, 100, 86, C.WOOD_HI)
  for px_i = 10, 93, 10 do
    box(img_tower, px_i, 99, 4, 13, C.WOOD_D1, C.OUT)
    vline(img_tower, px_i + 1, 100, 11, C.WOOD_M2)
  end
  box(img_tower, 94, 99, 4, 13, C.WOOD_D1, C.OUT)
  vline(img_tower, 95, 100, 11, C.WOOD_M2)

  -- 4) ATAP PIRAMIDA BIRU-SABAK SIMETRIS SEMPURNA ber-1 finial emas tunggal (puncak man_rf tepat di x=35..36!)
  -- Belahan kiri (man_rf x=4..35 = 32 px -> dx=22..53) + belahan kanan cermin (man_rf x=4..35 -> dx=54..85)
  -- lalu cap 1 finial emas tunggal utuh (man_rf x=33..39, y=48..58) tepat di tengah puncak (x=50..56)!
  blit(img_tower, SRC.man_rf, 4, 48, 32, 73, 22, 0, false)
  blit(img_tower, SRC.man_rf, 4, 48, 32, 73, 54, 0, true)
  -- Perluas sisi kiri & kanan 2 px (man_rf x=4..8) agar atap menutup lebar penuh x=20..87!
  blit(img_tower, SRC.man_rf, 4, 62, 4, 59, 19, 14, false)
  blit(img_tower, SRC.man_rf, 4, 62, 4, 59, 85, 14, true)
  -- Hapus puncak ganda lalu pasang SATU finial emas tunggal bersih di tengah x=50..56!
  rect(img_tower, 46, 0, 16, 12, C.CLEAR)
  blit(img_tower, SRC.man_rf, 31, 48, 12, 16, 48, 0, false)
  -- Eave kayu kokoh menghubungkan atap piramida ke ruang jaga (x=17..90, y=69..73)
  box(img_tower, 17, 69, 74, 5, C.WOOD_D1, C.OUT)
  hline(img_tower, 18, 70, 72, C.WOOD_M2)
end
save_asset("sp_b_citywall_tower", img_tower, BLD_DIR .. "/sp_b_citywall_tower.png")

-- =========================================================================
-- 2. SP_B_CITYWALL_H (112x116) — 50° Orthogonal Seamless Horizontal Wall
-- =========================================================================
local function draw_wall_h_segment(img, ox, w)
  -- 1) Parapet belakang (merlon atas, period 28 px)
  rect(img, ox, 12, w, 9, C.WALL_D)
  hline(img, ox, 12, w, C.OUT)
  for mx = 0, w - 1, 28 do
    local mw = math.min(18, w - mx)
    if mw >= 10 then
      box(img, ox + mx + 2, 1, mw, 16, C.WALL, C.OUT)
      hline(img, ox + mx + 3, 2, mw - 2, C.WALL_HI)
      hline(img, ox + mx + 3, 3, mw - 2, C.WALL_HI)
      hline(img, ox + mx + 3, 15, mw - 2, C.WALL_SH)
      hline(img, ox + mx + 3, 8, mw - 2, C.WALL_D)
      px(img, ox + mx + 10, 5, C.WALL_D); px(img, ox + mx + 7, 12, C.WALL_D)
    end
  end

  -- 2) Jalur ronda papan kayu di atas tembok (y=18..34)
  rect(img, ox, 18, w, 16, C.WOOD_M2)
  hline(img, ox, 18, w, C.OUT)
  hline(img, ox, 19, w, C.WOOD_D2)
  for px_i = ox, ox + w - 1, 8 do
    vline(img, px_i, 19, 15, C.WOOD_D1)
    if px_i + 2 < ox + w then vline(img, px_i + 2, 20, 13, C.WOOD_L1) end
    if px_i + 4 < ox + w then px(img, px_i + 4, 22, C.WOOD_D2); px(img, px_i + 4, 30, C.WOOD_D2) end
  end

  -- 3) Parapet batu depan (y=34..47) + merlon depan staggered 14 px
  rect(img, ox, 34, w, 14, C.WALL_SH)
  hline(img, ox, 34, w, C.OUT)
  hline(img, ox, 35, w, C.WALL_HI)
  hline(img, ox, 40, w, C.WALL_D)
  for bx = ox, ox + w - 1, 14 do
    vline(img, bx, 35, 5, C.WALL_D)
    if bx + 7 < ox + w then vline(img, bx + 7, 41, 6, C.WALL_D) end
  end
  for mx = 14, w - 1, 28 do
    local mw = math.min(16, w - mx)
    if mw >= 8 then
      box(img, ox + mx, 27, mw, 12, C.WALL, C.OUT)
      hline(img, ox + mx + 1, 28, mw - 2, C.WALL_HI)
      hline(img, ox + mx + 1, 33, mw - 2, C.WALL_D)
    end
  end

  -- 4) Sabuk galeri kayu & konsol penyangga (y=47..63)
  box(img, ox, 47, w, 11, C.WOOD_M1, C.OUT)
  hline(img, ox, 48, w, C.WOOD_HI)
  hline(img, ox, 56, w, C.WOOD_D2)
  for px_i = ox, ox + w - 1, 7 do
    vline(img, px_i, 49, 8, C.WOOD_D2)
    if px_i + 2 < ox + w then vline(img, px_i + 2, 49, 6, C.WOOD_M2) end
  end
  rect(img, ox, 58, w, 6, C.STONE_D)
  hline(img, ox, 58, w, C.OUT)
  for kx = ox + 4, ox + w - 6, 14 do
    box(img, kx, 58, 6, 6, C.WOOD_D1, C.OUT)
    vline(img, kx + 2, 59, 4, C.WOOD_M2)
  end

  -- 5) Tembok batu kapur utama 100% padat (y=64..102) + pilaster simetris (period 56 px, seamless tiling!)
  fill_limestone_crisp(img, ox, 64, w, 39)
  hline(img, ox, 64, w, C.WALL_D)
  for bx = ox + 23, ox + w - 10, 56 do
    blit(img, SRC.cat_bd, 52, 152, 10, 40, bx, 63)
    vline(img, bx, 64, 39, C.OUT); vline(img, bx + 9, 64, 39, C.OUT)
  end

  -- 6) Fondasi batu lumut 100% padat (y=102..115)
  fill_moss_base(img, ox, 102, w, 14)
end

local img_wall_h = Image(112, 116, ColorMode.RGB)
img_wall_h:clear(C.CLEAR)
draw_wall_h_segment(img_wall_h, 0, 112)
save_asset("sp_b_citywall_h", img_wall_h, BLD_DIR .. "/sp_b_citywall_h.png")

-- =========================================================================
-- 3. SP_B_CITYWALL_V (56x140) — 50° Orthogonal Seamless Vertical Side Wall
-- =========================================================================
local img_wall_v = Image(56, 140, ColorMode.RGB)
img_wall_v:clear(C.CLEAR)
do
  rect(img_wall_v, 12, 0, 32, 116, C.WOOD_M2)
  vline(img_wall_v, 13, 0, 116, C.WOOD_D2)
  vline(img_wall_v, 14, 0, 116, C.WOOD_D1)
  for py = 0, 112, 14 do
    hline(img_wall_v, 12, py, 32, C.WOOD_D2)
    hline(img_wall_v, 15, py + 2, 27, C.WOOD_L1)
    hline(img_wall_v, 18, py + 7, 12, C.WOOD_M1)
    px(img_wall_v, 16, py + 4, C.WOOD_D2); px(img_wall_v, 39, py + 4, C.WOOD_D2)
    px(img_wall_v, 16, py + 11, C.WOOD_D2); px(img_wall_v, 39, py + 11, C.WOOD_D2)
  end

  for _, sx in ipairs({ 0, 44 }) do
    rect(img_wall_v, sx, 0, 12, 116, C.WALL_D)
    vline(img_wall_v, sx, 0, 116, C.OUT)
    vline(img_wall_v, sx + 11, 0, 116, C.OUT)
    for py = 0, 100, 20 do
      box(img_wall_v, sx, py, 12, 12, C.WALL, C.OUT)
      hline(img_wall_v, sx + 1, py + 1, 10, C.WALL_HI)
      hline(img_wall_v, sx + 1, py + 2, 10, C.WALL_HI)
      hline(img_wall_v, sx + 1, py + 10, 10, C.WALL_SH)
      rect(img_wall_v, sx + 1, py + 12, 10, 8, C.STONE_L)
      hline(img_wall_v, sx + 1, py + 12, 10, C.WALL_D)
      hline(img_wall_v, sx + 1, py + 16, 10, C.STONE_G)
    end
  end

  box(img_wall_v, 0, 114, 56, 6, C.WOOD_D1, C.OUT)
  hline(img_wall_v, 1, 115, 54, C.WOOD_HI)
  fill_limestone_crisp(img_wall_v, 1, 120, 54, 12)
  fill_moss_base(img_wall_v, 0, 131, 56, 9)
  vline(img_wall_v, 0, 120, 20, C.OUT); vline(img_wall_v, 55, 120, 20, C.OUT)
end
save_asset("sp_b_citywall_v", img_wall_v, BLD_DIR .. "/sp_b_citywall_v.png")

-- =========================================================================
-- 4 & 5. SP_B_CITYWALL_L (488x116) & SP_B_CITYWALL_R (486x116)
-- =========================================================================
local img_wall_l = Image(488, 116, ColorMode.RGB)
img_wall_l:clear(C.CLEAR)
draw_wall_h_segment(img_wall_l, 0, 488)
vline(img_wall_l, 0, 1, 115, C.OUT); vline(img_wall_l, 487, 1, 115, C.OUT)
save_asset("sp_b_citywall_l", img_wall_l, BLD_DIR .. "/sp_b_citywall_l.png")

local img_wall_r = Image(486, 116, ColorMode.RGB)
img_wall_r:clear(C.CLEAR)
draw_wall_h_segment(img_wall_r, 0, 486)
vline(img_wall_r, 0, 1, 115, C.OUT); vline(img_wall_r, 485, 1, 115, C.OUT)
save_asset("sp_b_citywall_r", img_wall_r, BLD_DIR .. "/sp_b_citywall_r.png")

-- =========================================================================
-- BUKTI WAJIB #1: Perbandingan 1:1 Berdampingan (Tower + Wall H + Gatehouse + House Arka)
-- =========================================================================
local function composite_of(pf, bd, fr, rf)
  local out = Image(pf.width, pf.height, ColorMode.RGB); out:clear(C.CLEAR)
  out:drawImage(pf, Point(0, 0)); out:drawImage(bd, Point(0, 0))
  if fr then out:drawImage(fr, Point(0, 0)) end
  out:drawImage(rf, Point(0, 0))
  return out
end

local ref_arka = composite_of(SRC.arka_pf, SRC.arka_bd, SRC.arka_fr, SRC.arka_rf)
local ref_gate = composite_of(SRC.gate_pf, SRC.gate_bd, nil, SRC.gate_rf)

local pad = 16
local row1_w = pad + ref_arka.width + pad + img_wall_v.width + pad + img_tower.width + img_wall_h.width + ref_gate.width + img_wall_h.width + img_tower.width + pad
local row1_h = math.max(ref_arka.height, ref_gate.height)
local cmp = Image(row1_w, row1_h + pad * 2, ColorMode.RGB)
cmp:clear(c(122, 152, 88))

local cx = pad
cmp:drawImage(ref_arka, Point(cx, pad + row1_h - ref_arka.height))
cx = cx + ref_arka.width + pad
cmp:drawImage(img_wall_v, Point(cx, pad + row1_h - img_wall_v.height))
cx = cx + img_wall_v.width + pad
local ground_y = pad + row1_h
cmp:drawImage(img_tower, Point(cx, ground_y - img_tower.height))
cx = cx + img_tower.width
cmp:drawImage(img_wall_h, Point(cx, ground_y - img_wall_h.height - 6))
cx = cx + img_wall_h.width
cmp:drawImage(ref_gate, Point(cx, ground_y - ref_gate.height))
cx = cx + ref_gate.width
cmp:drawImage(img_wall_h, Point(cx, ground_y - img_wall_h.height - 6))
cx = cx + img_wall_h.width
cmp:drawImage(img_tower, Point(cx, ground_y - img_tower.height))

cmp:saveAs(PROOF_DIR .. "/comparison_1to1_fortifications_vs_gatehouse.png")

local f = io.open(PROOF_DIR .. "/color_analysis.txt", "w")
if f then
  f:write("Legenda Lumina — Batch 5 Final Sweep (City Fortifications) Color Analysis\n")
  f:write("=========================================================================\n")
  for _, line in ipairs(report) do
    f:write(line .. "\n")
  end
  f:close()
end

print("BATCH5_FINAL_SWEEP_PASS2_OK")
